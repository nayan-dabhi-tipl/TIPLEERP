'use strict';
// check_starter.js - the core starter application PTL-STARTER (Phase 03c T11, D-128): dictionary and browser checks.
// 1. Dictionary: the starter is imported (alias PTL-STARTER); its authentication scheme, authorization scheme and application
//    items are subscribed and none needs a refresh; PTL_STARTER_VERSION equals the starter manifest; it has no ptl_app row
//    (it is granted to nobody); every imported application has an id of tools/apex_allowed_ids.txt (no stray application).
// 2. Browser: the starter's sign-in page has axe 0, no CSP event, the security headers (Content-Security-Policy without
//    'unsafe-inline') and no inline code; every sample user (temporary ZZ copies) who signs in to the starter is refused
//    ("You are not allowed to use this application"), because no role is granted the starter.
// Temporary users ZZST_*, removed at the end. Usage: node tools/test/check_starter.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const users = require('./lib/users');

const ROOT = path.join(__dirname, '..', '..');
const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const ALIAS = 'ptl-starter';
const DENIED = 'You are not allowed to use this application';
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function allowedIds() {
  const ids = new Set();
  for (const raw of fs.readFileSync(path.join(ROOT, 'tools', 'apex_allowed_ids.txt'), 'utf8').split('\n')) {
    const l = raw.replace(/#.*/, '').trim();
    if (!l) { continue; }
    const [a, b] = l.split('-').map(Number);
    for (let i = a; i <= (b || a); i++) { ids.add(i); }
  }
  return ids;
}

(async () => {
  const p = await db.prefix();
  const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, 'core', 'apex', 'ptl-starter', 'starter-manifest.json'), 'utf8'));
  // 1. dictionary
  const app = (await db.scalar(`select application_id from apex_applications where alias = 'PTL-STARTER';`) || '').trim();
  check('dictionary: the starter PTL-STARTER is imported', /^\d+$/.test(app), 'id ' + app);
  if (/^\d+$/.test(app)) {
    const notSub = await db.lines(
      `select 'authentication ' || authentication_scheme_name from apex_application_auth where application_id = ${app} and is_subscribed <> 'Yes' ` +
      `union all select 'authorization ' || authorization_scheme_name from apex_application_authorization where application_id = ${app} and is_subscribed <> 'Yes' ` +
      `union all select 'item ' || item_name from apex_application_items where application_id = ${app} and is_subscribed <> 'Yes';`);
    check('dictionary: authentication, authorization and application items of the starter are subscribed', notSub.length === 0, notSub.join(', '));
    const refresh = Number(await db.scalar(
      `select (select count(*) from apex_application_auth where application_id = ${app} and subscription_needs_refresh = 'Yes') + ` +
      `(select count(*) from apex_application_authorization where application_id = ${app} and subscription_needs_refresh = 'Yes') + ` +
      `(select count(*) from apex_application_items where application_id = ${app} and subscription_needs_refresh = 'Yes') from dual;`));
    check('dictionary: no subscribed component of the starter needs a refresh', refresh === 0, refresh + ' need a refresh');
    const ver = (await db.scalar(`select value from apex_application_settings where application_id = ${app} and name = 'PTL_STARTER_VERSION';`) || '').trim();
    check('dictionary: PTL_STARTER_VERSION equals the manifest (' + manifest.starter_version + ')', ver === manifest.starter_version, 'got ' + ver);
  }
  const reg = Number(await db.scalar(`select count(*) from ${p}_app where upper(apex_app_alias) = 'PTL-STARTER';`));
  check('the starter has no portal row (ptl_app): it is granted to nobody', reg === 0, reg + ' row(s)');
  const allowed = allowedIds();
  const stray = (await db.lines(`select application_id || ' ' || alias from apex_applications order by 1;`))
    .filter((l) => !allowed.has(Number(l.split(' ')[0])));
  check('every imported application has an allowed id (no stray application)', stray.length === 0, stray.join(', '));

  // 2. browser
  const created = await users.createAll('ST');
  const password = users.readPassword(created.pwFile);
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    let first = true;
    for (const u of created.users) {
      const ctx = await browser.createBrowserContext();
      const page = await ctx.newPage();
      page.setDefaultNavigationTimeout(120000);
      const errors = [];
      page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
      await page.evaluateOnNewDocument(() => {
        window.__csp = [];
        document.addEventListener('securitypolicyviolation', (e) => { window.__csp.push(e.violatedDirective + ' ' + (e.blockedURI || '')); });
      });
      const resp = await page.goto(base + ALIAS + '/home', { waitUntil: 'networkidle2' });
      const onLogin = (await page.$('input[name="P9999_PASSWORD"]')) !== null;
      check(u.source + ': the starter asks for sign-in', onLogin, page.url().replace(/session=\d+/, 'session=N'));
      if (first) {
        const csp = (resp.headers()['content-security-policy'] || '');
        check('sign-in page: Content-Security-Policy header without unsafe-inline', csp.length > 0 && !/unsafe-inline/.test(csp), csp.slice(0, 60));
        check('sign-in page: title from APP_NAME', (await page.title()) === 'PTL Starter - Log In', await page.title());
        // the HTML as the server sent it (the live DOM gets style attributes from Universal Theme's own scripts); same rule as
        // the smoke suite
        const res = await page.evaluate(async (url) => {
          const html = await (await fetch(url, { credentials: 'same-origin' })).text();
          return {
            style: (html.match(/<style[\s>]/gi) || []).length,
            attr: (html.match(/\sstyle\s*=/gi) || []).length,
            handler: (html.match(/\son[a-z]+\s*=\s*["']/gi) || []).length,
            scripts: (html.match(/<script(?![^>]*\bnonce=)(?![^>]*\bsrc=)(?![^>]*type=["']application\/json)[^>]*>/gi) || []).length
          };
        }, page.url());
        check('sign-in page: server HTML has no style tag or attribute, handler or script without nonce',
          res.style + res.attr + res.handler + res.scripts === 0, JSON.stringify(res));
        await page.evaluate(axeSource);
        const v = await page.evaluate(() => window.axe.run().then((r) => r.violations.map((x) => x.id)));
        check('sign-in page: axe-core 0 violations', v.length === 0, v.join(','));
        first = false;
      }
      if (onLogin) {
        await page.type('input[name="P9999_USERNAME"]', u.name);
        await page.type('input[name="P9999_PASSWORD"]', password);
        await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
        const text = await page.evaluate(() => document.body.innerText);
        check(u.source + ': signed in, the starter is refused (granted to nobody)', text.includes(DENIED), text.slice(0, 80).replace(/\s+/g, ' '));
      }
      const csp = await page.evaluate(() => window.__csp || []);
      check(u.source + ': no CSP violation event and no page error', csp.length === 0 && errors.length === 0, csp.concat(errors).slice(0, 2).join('; '));
      await ctx.close();
    }
  } catch (e) {
    check('check_starter ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('ST');
    users.shredPassword(created.pwFile);
    check('temporary users removed', (await users.leftovers('ST')) === 0, '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
