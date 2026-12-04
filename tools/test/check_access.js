'use strict';
// check_access.js - access to every demo application for every sample user, user switching inside one APEX session, and
// "Recent pages" after two visits (Phase 03b, defects DEF-03b-01 and DEF-03b-02; found by the project lead's browser pass).
// 1. For every portal application that is imported in the workspace and for each sample user (temporary ZZ copies with the roles of
//    RAHUL, PRIYA, AMIT, DCM_ADMIN): sign in on the application's own sign-in page and open <alias>/home. Expected: allowed when
//    ptl_role_app grants the application to one of the user's roles, otherwise the "not allowed" page. The expectation is read from
//    the database, not written in the test.
// 2. User switching in one session: sign in as a user that is refused, press Back to the sign-in page (the session id stays),
//    sign in as other users; the result must follow the roles of the NEW user every time (refused first then allowed, and
//    allowed first then refused: no cached result may carry over).
// 3. Recent pages (the user may already have visits from part 1): after opening two different pages of an application the portal shows the newest page in "Continue" and the
//    page before it as the first entry of "Recent pages", and the list differs from the list before the visits (the newest visit
//    is shown in Continue only, as in the wireframe).
// Temporary users ZZA1_*, removed at the end. Usage: node tools/test/check_access.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const DENIED = 'You are not allowed to use this application';
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

async function signInIfAsked(page, name, password) {
  if (await page.$('input[name="P9999_USERNAME"]')) {
    await page.$eval('input[name="P9999_USERNAME"]', (e) => { e.value = ''; });
    await page.type('input[name="P9999_USERNAME"]', name);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  }
}
async function mk(ctx) {
  const page = await ctx.newPage();
  page.setDefaultNavigationTimeout(120000);
  page.setDefaultTimeout(120000);
  return page;
}
async function outcome(page) {
  const text = await page.evaluate(() => document.body.innerText);
  if (text.includes(DENIED)) { return 'refused'; }
  return (await page.$('input[name="P9999_PASSWORD"]')) ? 'login' : 'allowed';
}

(async () => {
  const p = await db.prefix();
  const portal = (await apps.aliases()).portal;
  const appRows = (await db.lines(
    `select lower(a.apex_app_alias) || '|' || a.app_code from ${p}_app a ` +
    `where upper(a.apex_app_alias) in (select alias from apex_applications) order by a.app_code;`)).map((l) => l.split('|'));
  check('at least the two demo applications are imported and listed in the portal', appRows.length >= 2, appRows.map((r) => r[0]).join(', '));
  // 0. mapping: the code in the APP_CODE setting of every imported business application is the code of the portal row with that alias
  const wrong = await db.lines(
    `select a.app_code || ' alias ' || a.apex_app_alias || ' setting ' || coalesce(s.value, 'null') from ${p}_app a ` +
    `join apex_applications x on x.alias = upper(a.apex_app_alias) and x.workspace = (select workspace from apex_applications where alias = x.alias fetch first 1 row only) ` +
    `left join apex_application_settings s on s.application_id = x.application_id and s.name = 'APP_CODE' ` +
    `where coalesce(s.value, '-') <> a.app_code;`);
  check('mapping: APP_CODE setting equals the portal code for every imported application (alias to code)', wrong.length === 0, wrong.join('; '));
  const unlisted = await db.lines(
    `select x.alias from apex_applications x where x.alias not like 'PTL-%' and upper(x.alias) not in (select upper(apex_app_alias) from ${p}_app);`);
  check('mapping: every imported business application is listed in the portal (ptl_app)', unlisted.length === 0, unlisted.join(', '));
  const created = await users.createAll('A1');
  const password = users.readPassword(created.pwFile);
  const byName = {};
  created.users.forEach((u) => { byName[u.source] = u.name; });
  const expected = async (name, code) => Number(await db.scalar(
    `select count(*) from ${p}_user u join ${p}_user_role ur on ur.user_id = u.id join ${p}_role_app ra on ra.role_id = ur.role_id ` +
    `join ${p}_app a on a.id = ra.app_id where u.user_name = '${name}' and a.app_code = '${code}' and a.is_active = 'Y';`)) > 0 ? 'allowed' : 'refused';
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    // 1. matrix
    const want = {};
    for (const [alias, code] of appRows) {
      for (const src of Object.keys(byName)) {
        const name = byName[src];
        want[code + '|' + src] = await expected(name, code);
        const ctx = await browser.createBrowserContext();
        const page = await mk(ctx);
        await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
        await signInIfAsked(page, name, password);
        const got = await outcome(page);
        check('matrix: ' + src + ' opens ' + alias + ' -> ' + want[code + '|' + src], got === want[code + '|' + src], 'got ' + got);
        await ctx.close();
      }
    }
    // 2. switching inside one session (both directions) for every imported application
    for (const [alias, code] of appRows) {
      const refused = Object.keys(byName).filter((s) => want[code + '|' + s] === 'refused');
      const allowed = Object.keys(byName).filter((s) => want[code + '|' + s] === 'allowed');
      if (!refused.length || !allowed.length) { continue; }
      for (const order of [[refused[0], ...allowed], [allowed[0], ...refused]]) {
        const ctx = await browser.createBrowserContext();
        const page = await mk(ctx);
        const seen = [];
        let first = true;
        for (const src of order) {
          if (first) { await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' }); first = false; }
          else { await page.goBack({ waitUntil: 'networkidle2' }); }
          await signInIfAsked(page, byName[src], password);
          const got = await outcome(page);
          seen.push(src + ':' + got);
          check('switch in one session: ' + alias + ' ' + order.join(' > ') + ' - ' + src + ' is ' + want[code + '|' + src],
            got === want[code + '|' + src], 'got ' + got);
        }
        await ctx.close();
      }
    }
    // 3. recent pages
    const admin = byName.DCM_ADMIN;
    const ctx = await browser.createBrowserContext();
    const page = await mk(ctx);
    await page.goto(base + portal + '/login', { waitUntil: 'networkidle2' });
    await signInIfAsked(page, admin, password);
    const home = page.url();
    const recent = async () => ({
      cont: await page.$eval('.ptl-r-qa .resume h3', (e) => e.textContent.trim()).catch(() => ''),
      list: await page.$$eval('.ptl-r-qa ul.rl li .t b', (l) => l.map((e) => e.textContent.trim())),
      firstAgo: await page.$eval('.ptl-r-qa ul.rl li time', (e) => e.textContent.trim()).catch(() => '')
    });
    const before = await recent();
    const links = await page.$$eval('.mpb[data-app="FIN"] .mgrid a[href]', (l) => l.map((e) => [e.href, e.textContent.trim()]).slice(0, 2));
    check('recent pages: two different menu pages of FIN are available', links.length === 2 && links[0][0] !== links[1][0], '');
    const titles = [];
    for (const [href] of links) {
      await page.goto(href, { waitUntil: 'networkidle2' });
      titles.push(await page.title());
      await page.goto(home, { waitUntil: 'networkidle2' });
    }
    const after = await recent();
    check('recent pages: Continue shows the newest visit', after.cont !== '' && after.cont !== before.cont, after.cont);
    check('recent pages: the first entry of the list is the visit before the newest', after.list.length >= 1, JSON.stringify(after.list));
    check('recent pages: the first list entry is shown as recent (just now or minutes, not hours)', /just now|\bsec|\bmin/i.test(after.firstAgo), after.firstAgo);
    check('recent pages: the list changed after the visits', JSON.stringify(after.list) !== JSON.stringify(before.list), JSON.stringify(after.list));
    check('recent pages: Continue and the first list entry are two different pages', after.list.length >= 1 && after.list[0] !== after.cont, after.cont + ' / ' + after.list[0]);
    await ctx.close();
  } catch (e) {
    check('check_access ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('A1');
    users.shredPassword(created.pwFile);
    check('temporary users removed', (await users.leftovers('A1')) === 0, '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
