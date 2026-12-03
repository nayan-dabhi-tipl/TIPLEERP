'use strict';
// check_identity.js - the identity seam works in a real sign-in (Phase 03b T31): after login the master computation
// ptl-user-name has set the item PTL_USER_NAME of the session to the portal user. Signs in as a temporary copy of the
// administrator, reads the item from the APEX session state in the portal and, after following a menu link, in the finance
// sample application (shared session). Usage: node tools/test/check_identity.js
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
