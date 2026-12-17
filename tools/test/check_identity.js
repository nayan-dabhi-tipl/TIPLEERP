'use strict';
// check_identity.js - the identity seam works in a real sign-in (Phase 03b T31): after login the master computation
// ptl-user-name has set the item PTL_USER_NAME of the session to the portal user. Signs in as a temporary copy of the
// administrator, reads the item from the APEX session state in the portal and, after following a menu link, in the finance
// sample application (shared session). Phase 03c T07: the e-mail as login is refused cleanly until Phase 03e builds
// e-mail matching (D-122). Usage: node tools/test/check_identity.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');

const results = [];
function check(name, ok, detail) {
  results.push({ check: name, result: ok ? 'PASS' : 'FAIL', detail: detail || '' });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : ''));
}
function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) { u = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim(); }
  return u.endsWith('/') ? u : u + '/';
}

// reads the item in the session of the browser: attach to it (apex_session.attach), read, detach
async function itemValue(appAlias, session) {
  const out = await db.scalar(
    `set serveroutput on size unlimited\n` +
    `declare\n   l_app number;\nbegin\n` +
    `   select a.application_id into l_app from apex_applications a where a.alias = upper('${appAlias}')\n` +
    `      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');\n` +
    `   apex_session.attach(p_app_id => l_app, p_page_id => 1, p_session_id => ${Number(session)});\n` +
    `   dbms_output.put_line('ITEM=' || v('PTL_USER_NAME'));\n` +
    `   apex_session.detach;\nend;\n/`);
  const m = /ITEM=(.*)/.exec(out || '');
  return m ? m[1].trim() : '';
}

async function main() {
  const base = baseUrl();
  const al = await apps.aliases();
  const runId = String(Date.now()).slice(-6);
  let pwFile = null;
  let browser = null;
  try {
    const made = await users.createAll(runId);
    pwFile = made.pwFile;
    const password = users.readPassword(pwFile);
    const admin = made.users.find((u) => u.source === 'DCM_ADMIN').name;
    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
    const page = await browser.newPage();
    await page.goto(base + al.portal + '/login', { waitUntil: 'networkidle2' });
    await page.type('input[name="P9999_USERNAME"]', admin);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const session = await page.evaluate(() => (window.apex && apex.env && apex.env.APP_SESSION) || null);
    check('signed in, session id found', session !== null, 'session ' + session);
    const inPortal = await itemValue(al.portal, session);
    check('portal: PTL_USER_NAME = the portal user', inPortal === admin, inPortal);
    const link = await page.$(`.mpb[data-app="FIN"] .mgrid a[href]`);
    if (link) {
      await page.goto(await link.evaluate((e) => e.href), { waitUntil: 'networkidle2' });
      const sessionFin = await page.evaluate(() => (window.apex && apex.env && apex.env.APP_SESSION) || null);
      const inFin = await itemValue(al.fin, sessionFin);
      check('finance sample application: same session, PTL_USER_NAME empty or the portal user (fallback is the session identity)',
        String(sessionFin) === String(session) && (inFin === '' || inFin === admin), 'session ' + sessionFin + ', item "' + inFin + '"');
    } else {
      check('finance menu link present', false, 'no FIN panel for the administrator');
    }
    // e-mail as login (Phase 03c T07, spike AU-S3, D-122): the own-table sign-in matches the user NAME only today; matching by
    // e-mail (post-authentication step with apex_custom_auth.set_user to ptl_user.user_name) is built in Phase 03e. Until then
    // a sign-in with the e-mail is refused with the one general message, opens no session and writes no error row.
    // Phase 03e turns this case around: then the e-mail signs in AS the matched user (APP_USER = PTL_USER_NAME = user name).
    const email = 'zz' + runId + '.admin@zz-probe.invalid';
    await db.run(`update ${await db.prefix()}_user set email = '${email}' where user_name = '${admin}';\ncommit;`);
    const errorsBefore = Number(await db.scalar(`select count(*) from ${await db.prefix()}_error_log;`));
    const ctx2 = await browser.createBrowserContext();
    const p2 = await ctx2.newPage();
    await p2.goto(base + al.portal + '/login', { waitUntil: 'networkidle2' });
    await p2.type('input[name="P9999_USERNAME"]', email);
    await p2.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([p2.waitForNavigation({ waitUntil: 'networkidle2' }), p2.click('button.t-Button--hot, button[type=submit]')]);
    const stillLogin = (await p2.$('input[name="P9999_PASSWORD"]')) !== null;
    const message = await p2.evaluate(() => document.body.innerText).then((t) => /Invalid username or password/i.test(t));
    check('e-mail as login (not offered until Phase 03e): refused with the general message', stillLogin && message, 'sign-in page ' + stillLogin + ', message ' + message);
    const asEmail = Number(await db.scalar(`select count(*) from apex_workspace_sessions where user_name = upper('${email}');`));
    check('e-mail as login: no session carries the e-mail as its identity', asEmail === 0, 'sessions ' + asEmail);
    const errorsAfter = Number(await db.scalar(`select count(*) from ${await db.prefix()}_error_log;`));
    check('e-mail as login: no new row in the error log', errorsAfter === errorsBefore, errorsBefore + ' -> ' + errorsAfter);
    await ctx2.close();
  } catch (e) {
    check('check_identity ran without an exception', false, String(e.message).replace(/Tp\d{6}[A-Za-z]+/g, '***').slice(0, 200));
  } finally {
    if (browser) { await browser.close(); }
    try { await users.removeAll(runId); } catch (e) { check('cleanup of temporary users', false, e.message); }
    check('temporary users removed', (await users.leftovers(runId).catch(() => -1)) === 0, '');
    if (pwFile) { users.shredPassword(pwFile); }
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL');
  process.exit(failed ? 1 : 0);
}
main();
