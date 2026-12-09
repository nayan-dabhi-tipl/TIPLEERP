'use strict';
// check_landing_axe.js - axe-core on the landing page in the states that CR-01 introduced (Phase CR-01, T08):
//   1366x650 as loaded, with Quick access scrolled, with the Quick access area focused, with the Menus list focused (at 1280x600 and
//   an application whose list overflows), at 1920x1080 and in the 200% zoom viewport 683x325 (the normal scrolling layout).
// Rules include scrollable-region-focusable. Also reports console errors and Content-Security-Policy events of the page.
// Temporary user ZZCR2_RAHUL with history (8 pages), removed at the end. Usage: node tools/test/check_landing_axe.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
let fails = 0;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

async function nav(page, url) {
  for (let attempt = 1; ; attempt++) {
    try { return await page.goto(url, { waitUntil: 'networkidle2' }); } catch (e) {
      if (attempt >= 4 || !/ERR_NAME_NOT_RESOLVED|ERR_NETWORK|ERR_CONNECTION|Timeout/i.test(String(e.message))) { throw e; }
      await sleep(4000 * attempt);
    }
  }
}

async function axe(page) {
  await page.evaluate(axeSource);
  return page.evaluate(() => window.axe.run(document, { resultTypes: ['violations'] }).then((r) => r.violations.map((v) => v.id + ' (' + v.nodes.length + ')')));
}

(async () => {
  const portal = (await apps.aliases()).portal;
  const created = await users.createAll('CR2');
  const password = users.readPassword(created.pwFile);
  const name = created.users.find((u) => u.source === 'RAHUL').name;
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  const problems = [];
  try {
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(120000);
    page.setDefaultTimeout(120000);
    page.on('console', (m) => { if (m.type() === 'error') { problems.push('console: ' + m.text().slice(0, 140)); } });
    page.on('pageerror', (e) => problems.push('pageerror: ' + String(e.message).slice(0, 140)));
    await page.evaluateOnNewDocument(() => {
      window.__csp = [];
      document.addEventListener('securitypolicyviolation', (e) => { window.__csp.push(e.violatedDirective + ' ' + (e.blockedURI || '')); });
    });
    await page.setViewport({ width: 1366, height: 650 });
    await nav(page, base + portal + '/login');
    await page.type('input[name="P9999_USERNAME"]', name);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const home = page.url();
    const hrefs = await page.$$eval('.mpb .mgrid a[href]', (l) => Array.from(new Set(l.map((e) => e.href).filter((h) => h.includes('/ords/r/') && !/\/coming-soon([?#]|$)/.test(new URL(h).pathname)))));
    for (const h of hrefs.slice(0, 8)) { await nav(page, h); }

    const states = [];
    states.push(['1366x650 as loaded', 1366, 650, async () => {}]);
    states.push(['1366x650 Quick access scrolled', 1366, 650, async () => { await page.evaluate(() => { document.querySelector('.ptl-r-qa .qa').scrollTop = 150; }); }]);
    states.push(['1366x650 Quick access focused', 1366, 650, async () => { await page.focus('.ptl-r-qa .qa'); }]);
    states.push(['1280x600 Menus list focused', 1280, 600, async () => { await page.focus('.ptl-r-menu .mpb:not([hidden]) .mgrid'); }]);
    states.push(['1920x1080 as loaded', 1920, 1080, async () => {}]);
    states.push(['683x325 (200% zoom) as loaded', 683, 325, async () => {}]);
    states.push(['360x800 phone as loaded', 360, 800, async () => {}]);
    for (const [label, w, h, prepare] of states) {
      await page.setViewport({ width: w, height: h });
      await nav(page, home);
      await sleep(300);
      await prepare();
      const v = await axe(page);
      check('axe 0 violations: ' + label, v.length === 0, v.join(', '));
    }
    const csp = await page.evaluate(() => window.__csp);
    check('no Content-Security-Policy event on the landing page in any state', csp.length === 0, csp.join(' | '));
    check('no console error on the landing page in any state', problems.length === 0, problems.slice(0, 2).join(' | '));
  } catch (e) {
    check('check_landing_axe ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('CR2');
    users.shredPassword(created.pwFile);
    check('temporary users removed', (await users.leftovers('CR2')) === 0, '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
