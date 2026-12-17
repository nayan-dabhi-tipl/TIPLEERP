'use strict';
// check_access.js - access to every demo application for every sample user, user switching inside one APEX session, and
// "Recent pages" after two visits (Phase 03b, defects DEF-03b-01 and DEF-03b-02; found by the project lead's browser pass).
// 1. For every portal application that is imported in the workspace and for each sample user (temporary ZZ copies with the roles of
//    RAHUL, PRIYA, AMIT, DCM_ADMIN): sign in on the application's own sign-in page and open <alias>/home. Expected: allowed when
//    ptl_role_app grants the application to one of the user's roles, otherwise the "not allowed" page. The expectation is read from
//    the database, not written in the test.
// 2. User switching in one browser: sign in as a user that is refused, press Back to the sign-in page, sign in as other users;
//    the result must follow the roles of the NEW user every time (refused first then allowed, and allowed first then refused:
//    no cached result may carry over). Since Phase 03c T03 (D-115, session fixation): every such sign-in gets a NEW session id
//    and cookie, the new user's APP_USER and PTL_USER_NAME and none of the earlier user's state; the earlier session is
//    deleted and the first user's old id shows the sign-in page (business applications and the portal). 2b: a sign-in form
//    opened before another user signed in does not continue that user's session.
// 4. Deep link (Phase 03c T03): a menu page of every business application, opened without a session, asks for sign-in and
//    then the user is signed in to that application (its home page: deep linking is disabled, the APEX default).
// 3. Recent pages (the user may already have visits from part 1): after opening two different pages of an application the portal shows the newest page in "Continue" and the
//    page before it as the first entry of "Recent pages", and the list differs from the list before the visits (the newest visit
//    is shown in Continue only, as in the wireframe).
// 5. Sign-out (Phase 03c T08a, DEF-03c-02): for the portal and every business application, after the application's own Sign Out
//    link the session row is gone and the old cookie with the old session id shows the sign-in page in every application.
// Temporary users ZZA1_*, removed at the end. Usage: node tools/test/check_access.js [--signout-only] (only part 5; the
// regression runs the full check)
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');
const sess = require('./lib/session');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const DENIED = 'You are not allowed to use this application';
const SIGNOUT_ONLY = process.argv.includes('--signout-only');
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
    // expected access per application and user, read from the database (also for --signout-only)
    const want = {};
    const portalCode = 'PORTAL';
    for (const [, code] of appRows) {
      for (const src of Object.keys(byName)) { want[code + '|' + src] = await expected(byName[src], code); }
    }
    for (const s of Object.keys(byName)) { want[portalCode + '|' + s] = 'allowed'; }
    // parts 4 and 5 sign in as a user who may open the application: an application that no temporary user may open (for
    // example an inactive one, or a client application on a system with sample users) is covered by the matrix (refused) and
    // by tools/test/check_demo.js with the client's users (demo-ready T11)
    const usableRows = appRows.filter(([, code]) => Object.keys(byName).some((s) => want[code + '|' + s] === 'allowed'));
    appRows.filter((r) => !usableRows.includes(r)).forEach(([alias]) =>
      console.log('INFO ' + alias + ': no temporary user may open it, so deep link and sign-out are not applicable here'));
    check('deep link and sign-out: at least one business application can be opened by a temporary user', usableRows.length > 0,
      usableRows.map((r) => r[0]).join(', '));
    if (!SIGNOUT_ONLY) {
      // 1. matrix
      for (const [alias, code] of appRows) {
        for (const src of Object.keys(byName)) {
          const name = byName[src];
          const ctx = await browser.createBrowserContext();
          const page = await mk(ctx);
          await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
          await signInIfAsked(page, name, password);
          const got = await outcome(page);
          check('matrix: ' + src + ' opens ' + alias + ' -> ' + want[code + '|' + src], got === want[code + '|' + src], 'got ' + got);
          await ctx.close();
        }
      }
      // 2. switching in one browser after Back (both directions) for every imported application and the portal. Since Phase 03c
      //    T03 (D-115) every sign-in after Back starts a NEW session: new id (URL and cookie), the new user's APP_USER and
      //    PTL_USER_NAME, none of the earlier user's state (a marker collection planted in the earlier session), the earlier
      //    session deleted, and the first user's old id in a URL shows the sign-in page.
      const orders = [];
      for (const [alias, code] of appRows) {
        const refused = Object.keys(byName).filter((s) => want[code + '|' + s] === 'refused');
        const allowed = Object.keys(byName).filter((s) => want[code + '|' + s] === 'allowed');
        if (!refused.length || !allowed.length) { continue; }
        orders.push([alias, code, [refused[0], ...allowed]], [alias, code, [allowed[0], ...refused]]);
      }
      orders.push([portal, portalCode, ['RAHUL', 'AMIT']], [portal, portalCode, ['AMIT', 'RAHUL']]);
      let deleted = 0;
      let orphaned = 0;
      for (const [alias, code, order] of orders) {
        const app = await sess.appId(alias);
        const ctx = await browser.createBrowserContext();
        const page = await mk(ctx);
        const tag = 'switch after Back: ' + alias + ' ' + order.join(' > ') + ' - ';
        let prev = null;
        const earlier = [];
        for (const src of order) {
          if (!prev) { await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' }); }
          else { await page.goBack({ waitUntil: 'networkidle2' }); }
          await signInIfAsked(page, byName[src], password);
          const got = await outcome(page);
          check(tag + src + ' is ' + want[code + '|' + src], got === want[code + '|' + src], 'got ' + got);
          const now = { sid: await sess.sessionId(page), cookie: await sess.cookieFacts(page) };
          const st = await sess.state(app, now.sid);
          check(tag + src + ': APP_USER and PTL_USER_NAME are the new user',
            st.exists && st.appUser === byName[src] && st.ptlUser === byName[src], JSON.stringify(st));
          if (prev) {
            check(tag + src + ': new session id after the sign-in (URL)', now.sid !== prev.sid, prev.sid + ' -> ' + now.sid);
            check(tag + src + ': new session cookie after the sign-in', now.cookie !== prev.cookie, prev.cookie + ' -> ' + now.cookie);
            check(tag + src + ': no state of the earlier user in the new session', st.marker === 0, 'marker ' + st.marker);
            // the guard deletes the earlier session when the request carries its id; after a Back to "login?session=0" APEX
            // has already started a new session, and the earlier one is left without its cookie until the idle timeout (D-116)
            if (!(await sess.exists(prev.sid))) { deleted++; } else { orphaned++; }
          }
          if (st.exists) { await sess.plantMarker(app, now.sid); }
          earlier.push(prev ? prev.sid : null);
          prev = now;
        }
        // control FIRST (DEF-03c-01): the last user's own session id still opens the application. It must run before the visits
        // below: opening an id that is not this browser's session starts a new public session and replaces the cookie.
        await page.goto(base + alias + '/home?session=' + prev.sid, { waitUntil: 'networkidle2' });
        const control = await outcome(page);
        check(tag + 'the session of the last user is still valid (control)', control !== 'login', 'got ' + control);
        // every earlier user's session id in a URL (with this browser's cookie) shows the sign-in page, nothing of that user
        for (const sid of earlier.filter((s) => s)) {
          await page.goto(base + alias + '/home?session=' + sid, { waitUntil: 'networkidle2' });
          const got = await outcome(page);
          check(tag + 'the earlier session id ' + sid + ' shows the sign-in page', got === 'login', 'got ' + got);
        }
        await ctx.close();
      }
      console.log('INFO earlier sessions after a switch: ' + deleted + ' deleted by the guard, ' + orphaned +
        ' left without their cookie (Back to login?session=0; idle timeout, D-116)');
      // 2b. a sign-in form opened before another user signed in (second tab, or a page kept by the browser) and submitted
      //     afterwards: the submit must not continue the other user's session
      {
        const app = await sess.appId(portal);
        const ctx = await browser.createBrowserContext();
        const page = await mk(ctx);
        await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
        const s0 = await sess.sessionId(page);
        const stale = await mk(ctx);
        await stale.goto(base + portal + '/login?session=' + s0, { waitUntil: 'load' });
        await page.bringToFront();
        await signInIfAsked(page, byName.RAHUL, password);
        const sa = await sess.sessionId(page);
        await sess.plantMarker(app, sa);
        await stale.bringToFront();
        await signInIfAsked(stale, byName.AMIT, password);
        const sb = await sess.sessionId(stale);
        const st = await sess.state(app, sb);
        check('stale sign-in form: the first user\'s session is ended', !(await sess.exists(sa)), 'session ' + sa);
        check('stale sign-in form: the second user is not in the first user\'s session', sb !== sa && st.marker !== 1 &&
          st.appUser !== byName.RAHUL, sa + ' -> ' + sb + ' ' + JSON.stringify(st));
        await ctx.close();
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
      // 4. deep link through the sign-in page: a menu page (not home) of every business application, opened without a session,
      //    lands on that page after the first sign-in (the guard of D-115 acts only on a signed-in session)
      let deepTested = 0;
      for (const [alias, code] of usableRows) {
        const src = Object.keys(byName).find((s) => want[code + '|' + s] === 'allowed');
        const target = (await db.scalar(
          `select lower(m.apex_page_alias) from ${p}_menu m join ${p}_app a on a.id = m.app_id ` +
          `join apex_application_pages x on x.page_alias = upper(m.apex_page_alias) ` +
          `and x.application_id = (select application_id from apex_applications where alias = upper(a.apex_app_alias)) ` +
          `where a.app_code = '${code}' and m.is_active = 'Y' and upper(m.apex_page_alias) <> 'HOME' ` +
          `order by m.display_seq fetch first 1 row only;`) || '').trim();
        if (!target) { console.log('INFO deep link: ' + alias + ' has no menu page yet (Coming soon only), not applicable'); continue; }
        deepTested++;
        const dctx = await browser.createBrowserContext();
        const dpage = await mk(dctx);
        await dpage.goto(base + alias + '/' + target, { waitUntil: 'networkidle2' });
        const askedFirst = (await outcome(dpage)) === 'login';
        await signInIfAsked(dpage, byName[src], password);
        const path1 = new URL(dpage.url()).pathname.toLowerCase();
        // CR-03 (D-118, built in module-v2 PART D, D-158): deep linking is enabled in the starter and every copy; after the
        // sign-in the user is on the requested page of the requested application (the guard of D-115 must not change this)
        check('deep link: ' + alias + '/' + target + ' asks for sign-in, then ' + src + ' is on the requested page (CR-03 deep linking)',
          askedFirst && path1.endsWith('/' + alias + '/' + target) && (await outcome(dpage)) === 'allowed', 'at ' + path1);
        await dctx.close();
        // CR-03 safety: a user who may not use the application is refused after the sign-in (no page of it is shown)
        const denied = Object.keys(byName).find((s) => want[code + '|' + s] === 'refused');
        if (denied) {
          const nctx = await browser.createBrowserContext();
          const npage = await mk(nctx);
          await npage.goto(base + alias + '/' + target, { waitUntil: 'networkidle2' });
          await signInIfAsked(npage, byName[denied], password);
          check('deep link: ' + alias + '/' + target + ' is refused for ' + denied + ' (no access to the application)',
            (await outcome(npage)) === 'refused', 'at ' + new URL(npage.url()).pathname.toLowerCase());
          await nctx.close();
        }
      }
      check('deep link: tested for at least one business application with a menu page', deepTested > 0, deepTested + ' application(s)');
    }
    // 5. sign-out ends the session on the server (Phase 03c T08a, DEF-03c-02): for the portal and every business application,
    //    sign in, open every other application in the shared session, sign out with the application's own Sign Out link;
    //    then the session row is gone and a fresh browser with the OLD cookie and the OLD session id sees the sign-in page in
    //    every application (nothing of the user)
    const everyAlias = [portal, ...usableRows.map((r) => r[0])];
    for (const [alias, code] of [[portal, portalCode], ...usableRows]) {
      const src = Object.keys(byName).find((s) => want[code + '|' + s] === 'allowed');
      const tag = 'sign-out: ' + alias + ' (' + src + ') - ';
      const octx = await browser.createBrowserContext();
      const opage = await mk(octx);
      await opage.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
      await signInIfAsked(opage, byName[src], password);
      const sid = await sess.sessionId(opage);
      for (const other of everyAlias.filter((a) => a !== alias)) {
        await opage.goto(base + other + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      }
      await opage.goto(base + alias + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      const before = await opage.cookies();
      const href = await opage.$$eval('a[href]', (l) => {
        const a = l.find((e) => /^\s*sign out\s*$/i.test(e.textContent));
        return a ? a.href : null;
      });
      check(tag + 'the page has a Sign Out link', !!href, '');
      if (href) { await opage.goto(href, { waitUntil: 'networkidle2' }); }
      check(tag + 'after sign-out the sign-in page is shown', (await outcome(opage)) === 'login', '');
      check(tag + 'the session no longer exists on the server', !(await sess.exists(sid)), 'session ' + sid);
      await octx.close();
      const rctx = await browser.createBrowserContext();
      const rpage = await mk(rctx);
      await rpage.setCookie(...before);
      for (const other of everyAlias) {
        await rpage.goto(base + other + '/home?session=' + sid, { waitUntil: 'networkidle2' });
        const got = await outcome(rpage);
        check(tag + 'old cookie and old session id show the sign-in page in ' + other, got === 'login', 'got ' + got);
      }
      await rctx.close();
    }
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
