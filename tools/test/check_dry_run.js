'use strict';
// check_dry_run.js - browser checks of the dry run (demo-ready T06) with the generated ZZ- applications of the test client zz:
// ZZ_DR_ALL sees all of them on the portal and every application opens with the shell (h1 = name, one card and one left menu
// entry per menu of the database); a card without a page opens Coming soon; ZZ_DR_ONE sees exactly 3 applications and is refused
// by a fourth; axe 0 and no CSP event or console error. Users and password come from tools/test/dry_run_apps.py load.
// Usage: node tools/test/check_dry_run.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const DENIED = 'You are not allowed to use this application';
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  return r.violations.map((v) => v.id);
}

async function open(browser, user, password, alias) {
  const ctx = await browser.createBrowserContext();
  const page = await ctx.newPage();
  page.setDefaultNavigationTimeout(120000);
  await page.setViewport({ width: 1366, height: 768 });
  const errors = [];
  page.on('console', (m) => { if (m.type() === 'error') { errors.push(m.text().slice(0, 120)); } });
  page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
  await page.evaluateOnNewDocument(() => {
    window.__csp = [];
    document.addEventListener('securitypolicyviolation', (e) => { window.__csp.push(e.violatedDirective); });
  });
  await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
  await page.type('input[name="P9999_USERNAME"]', user);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  return { ctx, page, errors, sid: new URL(page.url()).searchParams.get('session') };
}

async function facts(page) {
  await page.evaluate(() => { if (document.getElementById('t_TreeNav')) { window.apex.jQuery('#t_TreeNav').treeView('expandAll'); } });
  return page.evaluate(() => ({
    h1: Array.from(document.querySelectorAll('h1')).map((e) => e.textContent.trim()),
    cards: Array.from(document.querySelectorAll('.ptl-home .t-Card')).map((c) => [(c.querySelector('.t-Card-title') || {}).textContent || '',
      (c.querySelector('a') || {}).href || '']),
    nav: Array.from(document.querySelectorAll('#t_TreeNav a')).map((a) => a.textContent.trim()),
    denied: document.body.innerText.includes('You are not allowed to use this application'),
    csp: window.__csp || []
  }));
}

(async () => {
  const password = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'pw_dryrun'), 'utf8').trim();
  const portal = (await apps.aliases()).portal.toLowerCase();
  const rows = (await db.lines(
    "select lower(a.apex_app_alias) || '|' || a.app_name || '|' || (select count(*) from ptl_menu m where m.app_id = a.id and m.is_active = 'Y') " +
    "from ptl_app a where a.app_code like 'ZZ\\_%' escape '\\' and a.is_active = 'Y' " +
    "and upper(a.apex_app_alias) in (select alias from apex_applications) order by a.display_seq;")).map((l) => l.split('|'));
  check('30 generated applications are imported and registered', rows.length === 30, rows.length + '');
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    // ZZ_DR_ALL: every application
    let s = await open(browser, 'ZZ_DR_ALL', password, rows[0][0]);
    let bad = [];
    for (const [alias, name, menus] of rows) {
      await s.page.goto(base + alias + '/home?session=' + s.sid, { waitUntil: 'networkidle2' });
      const f = await facts(s.page);
      const ok = f.h1.length === 1 && f.h1[0] === name && f.cards.length === Number(menus) &&
        f.cards.every((c) => f.nav.includes(c[0].trim())) && !f.denied;
      if (!ok) { bad.push(alias + ' h1=' + JSON.stringify(f.h1) + ' cards=' + f.cards.length + '/' + menus); }
    }
    check('ZZ_DR_ALL: every application opens with h1 = name, one card and one left menu entry per menu', bad.length === 0, bad.slice(0, 3).join('; '));
    // Coming soon from a card of the first application
    await s.page.goto(base + rows[0][0] + '/home?session=' + s.sid, { waitUntil: 'networkidle2' });
    let f = await facts(s.page);
    let v = await axe(s.page);
    check('ZZ_DR_ALL: application home axe 0', v.length === 0, v.join(','));
    await s.page.goto(f.cards[0][1], { waitUntil: 'networkidle2' });
    const soon = await s.page.evaluate(() => ({ h1: (document.querySelector('.ptl-soon h1') || {}).textContent || '',
      text: (document.querySelector('.ptl-soon-text') || {}).textContent || '' }));
    check('ZZ_DR_ALL: a card opens Coming soon with the menu name', /\/coming-soon\b/.test(s.page.url()) && soon.h1.trim() === f.cards[0][0].trim() &&
      soon.text.includes('under development'), soon.h1);
    v = await axe(s.page);
    check('ZZ_DR_ALL: Coming soon axe 0', v.length === 0, v.join(','));
    await s.page.goto(base + portal + '/home?session=' + s.sid, { waitUntil: 'networkidle2' });
    let seen = await s.page.evaluate(() => [...new Set(Array.from(document.querySelectorAll('a[href]')).map((a) => a.href)
      .map((h) => (h.match(/\/r\/[^/]+\/(zz-[^/]+)\//i) || [])[1]).filter((x) => x).map((x) => x.toLowerCase()))]);
    check('ZZ_DR_ALL: the portal links all 30 applications', seen.length === 30, seen.length + '');
    f = await facts(s.page);
    check('ZZ_DR_ALL: no CSP event and no console error', f.csp.length === 0 && s.errors.length === 0, f.csp.concat(s.errors).slice(0, 2).join('; '));
    await s.ctx.close();
    // ZZ_DR_ONE: three applications, refused by a fourth
    s = await open(browser, 'ZZ_DR_ONE', password, rows[0][0]);
    f = await facts(s.page);
    check('ZZ_DR_ONE: a granted application opens', f.h1[0] === rows[0][1] && !f.denied, JSON.stringify(f.h1));
    await s.page.goto(base + portal + '/home?session=' + s.sid, { waitUntil: 'networkidle2' });
    seen = await s.page.evaluate(() => [...new Set(Array.from(document.querySelectorAll('a[href]')).map((a) => a.href)
      .map((h) => (h.match(/\/r\/[^/]+\/(zz-[^/]+)\//i) || [])[1]).filter((x) => x).map((x) => x.toLowerCase()))]);
    check('ZZ_DR_ONE: the portal links exactly the 3 granted applications', seen.length === 3 &&
      rows.slice(0, 3).every((r) => seen.includes(r[0])), JSON.stringify(seen));
    await s.page.goto(base + rows[3][0] + '/home?session=' + s.sid, { waitUntil: 'networkidle2' });
    f = await facts(s.page);
    check('ZZ_DR_ONE: a fourth application is refused', f.denied && f.cards.length === 0, rows[3][0]);
    await s.ctx.close();
  } catch (e) {
    check('check_dry_run ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
