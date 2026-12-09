'use strict';
// run_smoke.js - suite S: headless browser smoke test of the portal for temporary users.
// Usage: node tools/test/run_smoke.js [--selfcheck] [--out <file.json>]
// Base URL: env PTL_BASE_URL (for example https://<host>/ords/r/<workspace>/) or the first line of
// ~/.cache/ptl-test/base_url. The portal alias is read from the parameter PORTAL_APP_ALIAS unless
// PTL_PORTAL_ALIAS is set (no application id is written in the tools). No password is printed or logged.
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');
const sess = require('./lib/session');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
// the fit-mode layout of CR-01 (D-111) at 1366x768, no history: header 58, greeting 56, strip 126, Quick access and Menus 508 each.
// (Before CR-01: 58 / 100 / 203 / 301 / 460.) The measured values are in docs/phases/cr-01-one-screen-landing/test-results.md.
// module-v1 STEP 1: the project lead's own App Builder change (greeting 56 -> 50, tiles 104 -> 120 px high) gives greeting 50,
// strip 142, Quick access and Menus 498 each; the total is unchanged (690) and the page still does not scroll (D-154).
const HEIGHTS = [['.ptl-r-hdr', 58], ['.ptl-r-greet', 50], ['.ptl-r-strip', 142], ['.ptl-r-qa', 498], ['.ptl-r-menu', 498]];
const HEIGHT_TOLERANCE = 4;
const results = [];

function check(name, ok, detail) {
  results.push({ check: name, result: ok ? 'PASS' : 'FAIL', detail: detail || '' });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : ''));
}

async function launch() {
  return puppeteer.launch({
    executablePath: CHROME,
    headless: true,
    args: ['--no-sandbox', '--disable-gpu', '--disable-dev-shm-usage']
  });
}

function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) {
    const f = path.join(os.homedir(), '.cache', 'ptl-test', 'base_url');
    if (fs.existsSync(f)) { u = fs.readFileSync(f, 'utf8').split('\n')[0].trim(); }
  }
  if (!u) { throw new Error('PTL_BASE_URL is not set and ~/.cache/ptl-test/base_url does not exist'); }
  return u.endsWith('/') ? u : u + '/';
}

async function selfcheck() {
  const browser = await launch();
  try {
    const page = await browser.newPage();
    await page.setContent('<!doctype html><html lang="en"><head><title>selfcheck</title></head><body><main><h1>ok</h1></main></body></html>');
    const text = await page.$eval('h1', (e) => e.textContent);
    const version = await browser.version();
    await page.evaluate(axeSource);
    const axe = await page.evaluate(() => window.axe.run().then((r) => r.violations.length));
    check('selfcheck chrome starts', text === 'ok', version);
    check('selfcheck axe-core runs', axe === 0, axe + ' violations');
  } finally {
    await browser.close();
  }
  check('selfcheck chrome closed', true, '');
}

function watch(page, label, bucket) {
  page.on('console', (m) => { if (m.type() === 'error') { bucket.push(label + ' console: ' + m.text().slice(0, 160)); } });
  page.on('pageerror', (e) => bucket.push(label + ' pageerror: ' + String(e.message).slice(0, 160)));
}

async function installCspListener(page) {
  await page.evaluateOnNewDocument(() => {
    window.__csp = [];
    document.addEventListener('securitypolicyviolation', (e) => {
      window.__csp.push(e.violatedDirective + ' ' + (e.blockedURI || ''));
    });
  });
}

async function pageChecks(page, label, withAxe) {
  const csp = await page.evaluate(() => window.__csp || []);
  check(label + ': no CSP violation event', csp.length === 0, csp.slice(0, 2).join('; '));
  const res = await page.evaluate(async (u) => {
    const html = await (await fetch(u, { credentials: 'same-origin' })).text();
    return {
      style: (html.match(/<style[\s>]/gi) || []).length,
      attr: (html.match(/\sstyle\s*=/gi) || []).length,
      handler: (html.match(/\son[a-z]+\s*=\s*["']/gi) || []).length,
      scripts: (html.match(/<script(?![^>]*\bnonce=)(?![^>]*\bsrc=)(?![^>]*type=["']application\/json)[^>]*>/gi) || []).length
    };
  }, page.url());
  check(label + ': server HTML has no style tag or attribute, handler or script without nonce',
    res.style + res.attr + res.handler + res.scripts === 0, JSON.stringify(res));
  if (withAxe) {
    await page.evaluate(axeSource);
    const v = await page.evaluate(() => window.axe.run().then((r) => r.violations.map((x) => x.id)));
    check(label + ': axe-core 0 violations', v.length === 0, v.join(','));
  }
}

async function signIn(page, base, portal, name, password) {
  await page.goto(base + portal + '/login', { waitUntil: 'networkidle2' });
  await page.type('input[name="P9999_USERNAME"]', name);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([
    page.waitForNavigation({ waitUntil: 'networkidle2' }),
    page.click('button.t-Button--hot, button[type=submit]')
  ]);
}

async function runUser(browser, base, portal, u, password, p) {
  const label = u.source;
  const errors = [];
  const page = await browser.newPage();
  await page.setViewport({ width: 1366, height: 768 });
  watch(page, label, errors);
  await installCspListener(page);
  await signIn(page, base, portal, u.name, password);
  const expected = Number(await db.scalar(
    `select count(distinct ra.app_id) from ${p}_user u join ${p}_user_role ur on ur.user_id = u.id ` +
    `join ${p}_role_app ra on ra.role_id = ur.role_id join ${p}_app a on a.id = ra.app_id ` +
    `where u.user_name = '${u.name}' and a.is_active = 'Y';`));
  // the Admin Console tile (module-v1 STEP 5e) is not an application of ptl_app: shown exactly to ERP administrators
  const tiles = await page.$$eval('#ptl-track .tile:not(.ptl-admin-tile)', (e) => e.length);
  check(label + ': tile count equals database (' + expected + ')', tiles === expected, 'tiles=' + tiles);
  const isAdmin = (await db.scalar(`select ptl_portal_pkg.is_admin(p_user_name => '${u.name}') from dual;`)) === 'Y';
  const consoleTile = (await page.$('#ptl-track .tile.ptl-admin-tile')) !== null;
  check(label + ': Admin Console tile ' + (isAdmin ? 'shown (administrator)' : 'not shown'), consoleTile === isAdmin, '');
  const greeting = await page.$eval('.ptl-r-greet h1', (e) => e.textContent.trim()).catch(() => '');
  check(label + ': greeting present', greeting.length > 0, '');
  check(label + ': Quick access present', (await page.$('.ptl-r-qa')) !== null, '');
  const h = {};
  for (const [sel] of HEIGHTS) {
    h[sel] = await page.$eval(sel, (e) => Math.round(e.getBoundingClientRect().height)).catch(() => -1);
  }
  if (label === 'DCM_ADMIN') {
    const bad = HEIGHTS.filter(([sel, want]) => Math.abs(h[sel] - want) > HEIGHT_TOLERANCE).map(([sel]) => sel + '=' + h[sel]);
    check(label + ': region heights at 1366x768, no history (fit-mode layout)', bad.length === 0, bad.length ? bad.join(' ') : JSON.stringify(h));
    const overflow = await page.evaluate(() => Math.max(document.documentElement.scrollHeight, document.body.scrollHeight) - window.innerHeight);
    check(label + ': the landing page does not scroll at 1366x768 (CR-01)', overflow === 0, 'overflow ' + overflow);
  }
  if (tiles > 1) {
    const all = await page.$$('#ptl-track .tile');
    const code = await all[1].evaluate((e) => e.getAttribute('data-app'));
    await all[1].hover();
    await page.waitForFunction((c) => {
      const t = document.querySelector('#ptl-track .tile.on');
      return t && t.getAttribute('data-app') === c;
    }, { timeout: 4000 }, code)
      .then(() => check(label + ': hover a tile switches the panel', true, code))
      .catch(() => check(label + ': hover a tile switches the panel', false, code));
  }
  await pageChecks(page, label + ' landing', label === 'DCM_ADMIN');
  for (const app of ['FIN', 'INV']) {
    const alias = await db.scalar(`select apex_app_alias from ${p}_app where app_code = '${app}';`);
    if (!alias) { continue; }
    const link = await page.$(`.mpb[data-app="${app}"] .mgrid a[href]`);
    if (!link) {
      check(label + ': ' + app + ' not granted, no menu shown', (await page.$(`.mpb[data-app="${app}"]`)) === null, '');
      continue;
    }
    const href = await link.evaluate((e) => e.href);
    await page.goto(href, { waitUntil: 'networkidle2' });
    check(label + ': open a ' + app + ' menu page', !/login/i.test(page.url()), '');
    await pageChecks(page, label + ' ' + app, label === 'DCM_ADMIN');
    await page.goBack({ waitUntil: 'networkidle2' });
  }
  const sid = await sess.sessionId(page);
  await page.click('#ptl-hav').catch(() => {});
  const out = await page.$$('#ptl-ump a.umi');
  if (out.length) {
    await Promise.all([
      page.waitForNavigation({ waitUntil: 'networkidle2' }),
      out[out.length - 1].click()
    ]);
  }
  await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
  // the browser shows the sign-in page AND the session no longer exists on the server (Phase 03c T08a, DEF-03c-02)
  const gone = !(await sess.exists(sid));
  check(label + ': sign out ends the session (browser and server)',
    gone && (/login/i.test(page.url()) || (await page.$('input[name="P9999_PASSWORD"]')) !== null), gone ? '' : 'session row left');
  check(label + ': no browser console error', errors.length === 0, errors.slice(0, 2).join('; '));
  await page.close();
}

async function smoke() {
  const base = baseUrl();
  const p = await db.prefix();
  const portal = (process.env.PTL_PORTAL_ALIAS || (await apps.aliases()).portal).toLowerCase();
  const runId = String(Date.now()).slice(-6);
  let pwFile = null;
  let browser = null;
  try {
    const made = await users.createAll(runId);
    pwFile = made.pwFile;
    const password = users.readPassword(pwFile);
    browser = await launch();
    for (const u of made.users) { await runUser(browser, base, portal, u, password, p); }
  } catch (e) {
    check('suite S ran without an exception', false, String(e.message).replace(/Tp\d{6}[A-Za-z]+/g, '***'));
  } finally {
    if (browser) { await browser.close(); }
    try { await users.removeAll(runId); } catch (e) { check('cleanup of temporary users', false, e.message); }
    const left = await users.leftovers(runId).catch(() => -1);
    check('temporary users removed', left === 0, 'left=' + left);
    if (pwFile) { users.shredPassword(pwFile); }
  }
}

(async () => {
  const args = process.argv.slice(2);
  const outIx = args.indexOf('--out');
  const labIx = args.indexOf('--label');
  const label = labIx >= 0 ? args[labIx + 1].replace(/[^A-Za-z0-9_-]/g, '') : '';
  const outFile = outIx >= 0 ? args[outIx + 1]
    : path.join(os.homedir(), '.cache', 'ptl-test', label ? 'smoke-' + label + '.json' : 'smoke-result.json');
  try {
    if (args.includes('--selfcheck')) { await selfcheck(); } else { await smoke(); }
  } catch (e) {
    check('run', false, String(e.message).slice(0, 200));
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  fs.writeFileSync(outFile, JSON.stringify({ when: new Date().toISOString(), failed, results }, null, 2), { mode: 0o600 });
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL (' + outFile + ')');
  process.exit(failed ? 1 : 0);
})();
