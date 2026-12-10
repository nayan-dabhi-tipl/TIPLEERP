'use strict';
// check_demo.js - the demo of every demo user (demo-ready T11). For every active user who holds a client access role
// (<CLIENT>_ACCESS_..., default client DCM) a temporary copy ZZDM_<n> with the same roles and profile is made (one random
// password in ~/.cache/ptl-test, never printed; the real users and their passwords are not used). Per copy:
//   - the portal links exactly the active applications the roles grant (no more, no less);
//   - every granted application opens with the shell: h1 = application name, one card per active menu entry;
//   - every menu entry opens its page or the Coming soon page of its application with the menu name as h1;
//   - an active application that is not granted is refused;
//   - the Admin Console tile is shown exactly to the copies that hold the administrator role;
//   - Sign out ends the session (the old session URL shows the sign-in page).
// Users are labelled by their access role, never by name. Rows of the copies are removed at the end (counts rule: run
// inside tools/test/counts.sh snapshot / compare). Usage: node tools/test/check_demo.js [--client DCM] [--quick]
// --quick (module-v2b test strategy): only the first demo user, the first granted application and its first menu entry,
// then Sign out - the quick demo check after a small step; the full check runs after each part.
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const CLIENT = (process.argv.includes('--client') ? process.argv[process.argv.indexOf('--client') + 1] : 'DCM').toUpperCase();
const DENIED = 'You are not allowed to use this application';
const QUICK = process.argv.includes('--quick');
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function scratchFile(name) {
  return execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), 'file', name], { encoding: 'utf8' }).trim();
}

async function removeCopies() {
  const ids = "(select id from ptl_user where user_name like 'ZZDM\\_%' escape '\\')";
  await db.run(`delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_user_theme_pref where user_name like 'ZZDM\\_%' escape '\\';\n` +
    `delete from ptl_user_role where user_id in ${ids};\ndelete from ptl_user where user_name like 'ZZDM\\_%' escape '\\';\ncommit;`);
}

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  return r.violations.map((v) => v.id);
}

function linkedApps(page) {
  return page.evaluate(() => [...new Set(Array.from(document.querySelectorAll('a[href]')).map((a) => a.href)
    .map((h) => (h.match(/\/r\/[^/]+\/([a-z0-9-]+)\//i) || [])[1]).filter((x) => x).map((x) => x.toLowerCase()))]);
}

(async () => {
  const portal = (await apps.aliases()).portal.toLowerCase();
  const like = `'${CLIENT}\\_ACCESS\\_%' escape '\\'`;
  // demo users: active users with a client access role; label = their (first) access role
  const demo = (await db.lines(
    `select min(r.role_code) || '|' || u.id from ptl_user u join ptl_user_role ur on ur.user_id = u.id ` +
    `join ptl_role r on r.id = ur.role_id where u.is_active = 'Y' and r.role_code like ${like} group by u.id order by min(r.role_code), u.id;`))
    .map((l) => l.split('|'));
  check('demo users found (users with a ' + CLIENT + ' access role)', demo.length > 0, demo.length + ' user(s)');
  if (QUICK) { demo.splice(1); }
  const clientApps = (await db.lines(
    `select lower(a.apex_app_alias) || '|' || a.app_code || '|' || a.app_name from ptl_app a where a.is_active = 'Y' ` +
    `and a.app_code like '${CLIENT}\\_%' escape '\\' order by a.display_seq;`)).map((l) => l.split('|'));
  await removeCopies();
  const pwFile = scratchFile('pw_demo');
  const password = 'Tp' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    for (let n = 0; n < demo.length; n++) {
      const [label, uid] = demo[n];
      const copy = 'ZZDM_' + (n + 1);
      const tag = label + ' (user ' + (n + 1) + '): ';
      await db.run(`insert into ptl_user (user_name, full_name, designation, unit_name) select '${copy}', u.full_name, ` +
        `u.designation, u.unit_name from ptl_user u where u.id = ${Number(uid)};\n` +
        `insert into ptl_user_role (user_id, role_id) select c.id, ur.role_id from ptl_user c join ptl_user_role ur ` +
        `on ur.user_id = ${Number(uid)} where c.user_name = '${copy}';\n` +
        `begin ptl_auth_pkg.set_password(p_username => '${copy}', p_new_password => '${password}'); end;\n/\n` +
        `update ptl_user set must_change_password = 'N' where user_name = '${copy}';\ncommit;`);
      const granted = (await db.lines(
        `select distinct lower(a.apex_app_alias) from ptl_app a join ptl_role_app ra on ra.app_id = a.id ` +
        `join ptl_user_role ur on ur.role_id = ra.role_id join ptl_user u on u.id = ur.user_id ` +
        `where u.user_name = '${copy}' and a.is_active = 'Y' order by 1;`));
      const ctx = await browser.createBrowserContext();
      const page = await ctx.newPage();
      page.setDefaultNavigationTimeout(120000);
      await page.setViewport({ width: 1366, height: 768 });
      const errors = [];
      page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
      await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
      await page.type('input[name="P9999_USERNAME"]', copy);
      await page.type('input[name="P9999_PASSWORD"]', password);
      await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
      const sid = new URL(page.url()).searchParams.get('session');
      check(tag + 'signs in to the portal', new URL(page.url()).pathname.toLowerCase().endsWith('/' + portal + '/home') && !!sid, '');
      const linkedAll = await linkedApps(page);
      const isAdmin = (await db.scalar(`select ptl_portal_pkg.is_admin(p_user_name => '${copy}') from dual;`)) === 'Y';
      check(tag + (isAdmin ? 'the portal shows the Admin Console tile (administrator)' : 'the portal shows no Admin Console tile'),
        linkedAll.includes('ptl-admin') === isAdmin, '');
      const linked = linkedAll.filter((a) => a !== portal && a !== 'ptl-admin');
      const missing = granted.filter((a) => !linked.includes(a));
      const extra = linked.filter((a) => !granted.includes(a));
      check(tag + 'the portal links exactly the ' + granted.length + ' granted applications', !missing.length && !extra.length,
        (missing.length ? 'missing ' + missing.slice(0, 3).join(',') : '') + (extra.length ? ' extra ' + extra.slice(0, 3).join(',') : ''));
      let v = await axe(page);
      check(tag + 'portal axe 0', v.length === 0, v.join(','));
      const badApps = [];
      const badMenus = [];
      let menuTotal = 0;
      for (const [alias, code, name] of clientApps.filter((a) => granted.includes(a[0])).slice(0, QUICK ? 1 : undefined)) {
        await page.goto(base + alias + '/home?session=' + sid, { waitUntil: 'networkidle2' });
        const f = await page.evaluate(() => ({
          h1: Array.from(document.querySelectorAll('h1')).map((e) => e.textContent.trim()),
          cards: Array.from(document.querySelectorAll('.ptl-home .t-Card')).map((c) => [((c.querySelector('.t-Card-title') || {}).textContent || '').trim(),
            (c.querySelector('a') || {}).href || '']),
          denied: document.body.innerText.includes('You are not allowed to use this application')
        }));
        const menus = Number(await db.scalar(`select count(*) from ptl_menu m join ptl_app a on a.id = m.app_id ` +
          `where a.app_code = '${code}' and m.is_active = 'Y';`));
        if (f.denied || f.h1.length !== 1 || f.h1[0] !== name || f.cards.length !== menus) {
          badApps.push(alias + ' h1=' + JSON.stringify(f.h1) + ' cards ' + f.cards.length + '/' + menus);
          continue;
        }
        for (const [menuName, href] of f.cards.slice(0, QUICK ? 1 : undefined)) {
          menuTotal++;
          await page.goto(href, { waitUntil: 'networkidle2' });
          const h1 = await page.evaluate(() => Array.from(document.querySelectorAll('h1')).map((e) => e.textContent.trim()));
          const soon = /\/coming-soon\b/.test(page.url());
          if (h1.length !== 1 || (soon && h1[0] !== menuName) || new URL(page.url()).searchParams.get('session') !== sid) {
            badMenus.push(alias + ': ' + menuName + ' -> ' + JSON.stringify(h1));
          }
        }
      }
      check(tag + 'every granted application opens with h1 = name and one card per menu', badApps.length === 0, badApps.slice(0, 2).join('; '));
      check(tag + 'every menu entry (' + menuTotal + ') opens its page or Coming soon with the menu name', badMenus.length === 0,
        badMenus.slice(0, 2).join('; '));
      if (granted.length) {
        await page.goto(base + granted[0] + '/home?session=' + sid, { waitUntil: 'networkidle2' });
        v = await axe(page);
        check(tag + 'application home axe 0', v.length === 0, v.join(','));
      }
      const notGranted = clientApps.map((a) => a[0]).filter((a) => !granted.includes(a));
      if (notGranted.length) {
        await page.goto(base + notGranted[0] + '/home?session=' + sid, { waitUntil: 'networkidle2' });
        const denied = await page.evaluate((t) => document.body.innerText.includes(t), DENIED);
        check(tag + 'an application that is not granted is refused', denied, notGranted[0]);
      } else {
        check(tag + 'an application that is not granted is refused (user has every application: nothing to refuse)', true, '');
      }
      // sign out ends the session
      await page.goto(base + portal + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      const out = await page.evaluate(() => { const a = Array.from(document.querySelectorAll('a[href]')).find((e) => /sign out/i.test(e.textContent)); return a ? a.href : null; });
      if (out) {
        await page.goto(out, { waitUntil: 'networkidle2' });
        await page.goto(base + portal + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      }
      const signedOut = !!out && !!(await page.$('input[name="P9999_USERNAME"]'));
      check(tag + 'Sign out ends the session', signedOut, '');
      check(tag + 'no JavaScript error', errors.length === 0, errors.slice(0, 2).join('; '));
      await ctx.close();
    }
  } catch (e) {
    check('check_demo ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await removeCopies();
    execFileSync('shred', ['-u', pwFile]);
    check('temporary copies removed', (await db.scalar("select count(*) from ptl_user where user_name like 'ZZDM\\_%' escape '\\';")) === '0', '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
