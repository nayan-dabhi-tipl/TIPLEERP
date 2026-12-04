'use strict';
// measure_authz.js - doubt D8 (Phase 03c T04): what does it cost to evaluate the authorization schemes on every page view
// instead of once per session, and what changes when a role is taken away during a session?
// 1. Timing: a temporary copy of DCM_ADMIN signs in to the portal; after 5 warm-up views it opens the portal home 50 times and
//    a FIN menu page 50 times. The server time of exactly these views is read from apex_workspace_activity_log (elapsed_time
//    of this session, from the start time of the measured views; page renders only, not the CSS application processes the
//    page calls): median and 95th percentile in ms, per page.
// 2. --revoke: a temporary copy of a user who may use FIN signs in and opens a FIN page (allowed); then every role of that
//    temporary user is removed in ptl_user_role; the next FIN page is opened in the same session. Result: "allowed" (the
//    schemes are evaluated once per session) or "refused" (evaluated on every page view).
// Usage: node tools/test/measure_authz.js --label <mode> [--revoke]    writes ~/.cache/ptl-test/authz-<label>.json
// Temporary users ZZD8_*, removed at the end (also after an error). The label only names the result (per-session, per-view).
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');
const sess = require('./lib/session');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const CACHE = path.join(os.homedir(), '.cache', 'ptl-test');
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(CACHE, 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const arg = (n) => { const i = process.argv.indexOf(n); return i >= 0 ? process.argv[i + 1] : null; };
const WARM = 5;
const VIEWS = 50;

async function signIn(page, name, password) {
  await page.waitForSelector('input[name="P9999_USERNAME"]');
  await page.type('input[name="P9999_USERNAME"]', name);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
}
async function outcome(page) {
  const t = await page.evaluate(() => document.body.innerText);
  if (/not allowed to use this application/i.test(t)) { return 'refused'; }
  return (await page.$('input[name="P9999_PASSWORD"]')) ? 'login' : 'allowed';
}
const pct = (arr, p) => { const s = [...arr].sort((a, b) => a - b); return s.length ? s[Math.min(s.length - 1, Math.ceil(p * s.length) - 1)] : null; };

(async () => {
  const label = arg('--label');
  if (!label) { console.log('usage: node tools/test/measure_authz.js --label <mode> [--revoke]'); process.exit(2); }
  const p = await db.prefix();
  const a = await apps.aliases();
  const finPage = (await db.scalar(
    `select lower(m.apex_page_alias) from ${p}_menu m join ${p}_app x on x.id = m.app_id ` +
    `join apex_application_pages ap on ap.page_alias = upper(m.apex_page_alias) ` +
    `and ap.application_id = (select application_id from apex_applications where alias = upper(x.apex_app_alias)) ` +
    `where x.app_code = 'FIN' and m.is_active = 'Y' and upper(m.apex_page_alias) <> 'HOME' order by m.display_seq fetch first 1 row only;`) || '').trim();
  const portalApp = await sess.appId(a.portal);
  const finApp = await sess.appId(a.fin);
  const created = await users.createAll('D8');
  const password = users.readPassword(created.pwFile);
  const by = {};
  created.users.forEach((u) => { by[u.source] = u.name; });
  const result = { label, date: new Date().toISOString(), views: VIEWS, pages: {}, revoke: null };
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    const ctx = await browser.createBrowserContext();
    const page = await ctx.newPage();
    page.setDefaultNavigationTimeout(120000);
    page.setDefaultTimeout(120000);
    await page.goto(base + a.portal + '/login', { waitUntil: 'networkidle2' });
    await signIn(page, by.DCM_ADMIN, password);
    const sid = await sess.sessionId(page);
    const homeUrl = base + a.portal + '/home?session=' + sid;
    const finUrl = base + a.fin + '/' + finPage + '?session=' + sid;
    for (let i = 0; i < WARM; i++) { await page.goto(homeUrl, { waitUntil: 'load' }); await page.goto(finUrl, { waitUntil: 'load' }); }
    const fromUtc = await db.scalar("select to_char(sys_extract_utc(systimestamp), 'YYYY-MM-DD HH24:MI:SS.FF3') from dual;");
    for (let i = 0; i < VIEWS; i++) { await page.goto(homeUrl, { waitUntil: 'load' }); }
    for (let i = 0; i < VIEWS; i++) { await page.goto(finUrl, { waitUntil: 'load' }); }
    check('the FIN page opened for the administrator copy', (await outcome(page)) === 'allowed');
    await new Promise((r) => setTimeout(r, 3000));
    for (const [key, app] of [['portal home', portalApp], ['FIN ' + finPage, finApp]]) {
      const ms = (await db.lines(
        `select round(elapsed_time * 1000, 2) from apex_workspace_activity_log where apex_session_id = ${sid} ` +
        `and application_id = ${app} and view_date >= to_timestamp('${fromUtc}', 'YYYY-MM-DD HH24:MI:SS.FF3') ` +
        `and page_view_type = 'Rendering' and request_value is null;`)).map(Number).filter((n) => !Number.isNaN(n));
      result.pages[key] = { n: ms.length, median: pct(ms, 0.5), p95: pct(ms, 0.95), min: Math.min(...ms), max: Math.max(...ms) };
      console.log('TIME ' + label + ' ' + key + ': n=' + ms.length + ' median=' + result.pages[key].median + ' ms p95=' + result.pages[key].p95 + ' ms');
    }
    await ctx.close();
    if (process.argv.includes('--revoke')) {
      const ctx2 = await browser.createBrowserContext();
      const p2 = await ctx2.newPage();
      p2.setDefaultNavigationTimeout(120000);
      p2.setDefaultTimeout(120000);
      await p2.goto(base + a.fin + '/home', { waitUntil: 'networkidle2' });
      await signIn(p2, by.RAHUL, password);
      const before = await outcome(p2);
      const sid2 = await sess.sessionId(p2);
      await db.run(`delete from ${p}_user_role where user_id = (select id from ${p}_user where user_name = '${by.RAHUL}');\ncommit;`);
      await p2.goto(base + a.fin + '/' + finPage + '?session=' + sid2, { waitUntil: 'networkidle2' });
      const after = await outcome(p2);
      result.revoke = { user: 'copy of RAHUL', before, after };
      console.log('REVOKE ' + label + ': before the revocation ' + before + ', next page after it ' + after);
      check('revocation: the user may use FIN before the revocation', before === 'allowed', before);
      await ctx2.close();
    }
  } catch (e) {
    check('measure_authz ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('D8');
    users.shredPassword(created.pwFile);
    check('temporary users removed', (await users.leftovers('D8')) === 0);
  }
  fs.writeFileSync(path.join(CACHE, 'authz-' + label + '.json'), JSON.stringify(result, null, 1), { mode: 0o600 });
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();

let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }
