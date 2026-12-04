'use strict';
// check_landing_fit.js - does the landing page of PTL-PORTAL fit the browser window? (CR-01, decision D-100)
//
// Usage:
//   node tools/test/check_landing_fit.js --measure <label>    measure and write ~/.cache/ptl-test/landing-<label>.json (T01)
//   node tools/test/check_landing_fit.js --check <label>      measure and apply the pass rules (added in T07)
//
// Temporary users ZZCR1_RAHUL, ZZCR1_PRIYA, ZZCR1_AMIT (the helper also creates a fourth, unused): roles copied from the sample users, one random
// password in ~/.cache/ptl-test/pw (never printed). For every user the page is measured twice: without history (a new user) and
// with history (8 different menu pages of the imported applications opened first, as in the CR-01 measurement of 2026-12-03). The users, their activity rows
// and the password file are removed also after an error. Nothing else in the database changes.
//
// Measured per viewport: overflow = scrollHeight - innerHeight (0 = the page fits), the page height, horizontal overflow, the
// height and top of the five regions, whether the Quick access and Menus regions scroll inside and how many elements inside
// them are scroll containers.
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const CACHE = path.join(os.homedir(), '.cache', 'ptl-test');
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(CACHE, 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');

// Window sizes in CSS px (the size of the browser viewport). FIT: inside the planned fit mode (961 px wide, 600 px high or more).
const FIT = [
  [1366, 650], [1366, 768], [1366, 620], [1440, 780], [1440, 900], [1536, 730], [1280, 600], [1920, 950], [1920, 1080]
];
const EXTRA = [[1024, 768]];                       // wider than 960 px: fit mode, "no page scroll" at its height
const NARROW = [[360, 800], [400, 800], [768, 800]]; // stacked layout: must stay as before CR-01
const SOURCES = ['RAHUL', 'PRIYA', 'AMIT'];
const REGIONS = { hdr: '.ptl-r-hdr', greet: '.ptl-r-greet', strip: '.ptl-r-strip', qa: '.ptl-r-qa', menu: '.ptl-r-menu' };
const HISTORY_PAGES = 8;

// a short network error of the test machine (name resolution, timeout) must not end a long measurement: ask again, up to 4 times
async function nav(page, url) {
  for (let attempt = 1; ; attempt++) {
    try { return await page.goto(url, { waitUntil: 'networkidle2' }); }
    catch (e) {
      if (attempt >= 4 || !/ERR_NAME_NOT_RESOLVED|ERR_NETWORK|ERR_CONNECTION|Timeout/i.test(String(e.message))) { throw e; }
      await new Promise((r) => setTimeout(r, 4000 * attempt));
    }
  }
}

function arg(name) { const i = process.argv.indexOf(name); return i >= 0 ? process.argv[i + 1] : null; }

async function signIn(page, portal, name, password) {
  await nav(page, base + portal + '/login');
  await page.type('input[name="P9999_USERNAME"]', name);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([
    page.waitForNavigation({ waitUntil: 'networkidle2' }),
    page.click('button.t-Button--hot, button[type=submit]')
  ]);
}

// runs in the page
function measureInPage(regions) {
  const de = document.documentElement;
  const out = {
    innerWidth: window.innerWidth,
    innerHeight: window.innerHeight,
    pageHeight: Math.max(de.scrollHeight, document.body.scrollHeight),
    overflow: Math.max(de.scrollHeight, document.body.scrollHeight) - window.innerHeight,
    hOverflow: de.scrollWidth - de.clientWidth,
    regions: {}
  };
  for (const [key, sel] of Object.entries(regions)) {
    const el = document.querySelector(sel);
    if (!el) { out.regions[key] = null; continue; }
    const r = el.getBoundingClientRect();
    let scrollers = 0;
    for (const d of el.querySelectorAll('*')) {
      const oy = getComputedStyle(d).overflowY;
      if ((oy === 'auto' || oy === 'scroll') && d.scrollHeight > d.clientHeight + 1) { scrollers++; }
    }
    const own = getComputedStyle(el).overflowY;
    out.regions[key] = {
      top: Math.round(r.top + window.scrollY),
      height: Math.round(r.height),
      bottom: Math.round(r.bottom + window.scrollY),
      scrollsInside: (own === 'auto' || own === 'scroll') && el.scrollHeight > el.clientHeight + 1,
      innerScrollers: scrollers
    };
  }
  return out;
}

async function measureAll(page, home, list, tag) {
  const res = {};
  for (const [w, h] of list) {
    await page.setViewport({ width: w, height: h });
    await nav(page, home);
    await new Promise((r) => setTimeout(r, 400));
    res[w + 'x' + h] = await page.evaluate(measureInPage, REGIONS);
  }
  return res;
}

async function main() {
  const mode = process.argv.includes('--check') ? 'check' : 'measure';
  const label = arg('--measure') || arg('--check');
  if (!label) { console.log('usage: node tools/test/check_landing_fit.js --measure <label> | --check <label>'); process.exit(2); }
  if (mode === 'check') { console.log('--check is added in task T07'); process.exit(2); }

  const portal = (await apps.aliases()).portal;
  const created = await users.createAll('CR1');
  const password = users.readPassword(created.pwFile);
  const byName = {};
  created.users.forEach((u) => { byName[u.source] = u.name; });
  const cleanup = async () => {
    try { await users.removeAll('CR1'); } catch (e) { console.log('cleanup error: ' + String(e.message).slice(0, 120)); }
    users.shredPassword(created.pwFile);
  };
  for (const sig of ['SIGINT', 'SIGTERM']) { process.on(sig, () => { cleanup().finally(() => process.exit(2)); }); }

  const result = { label, date: new Date().toISOString(), viewports: { fit: FIT, extra: EXTRA, narrow: NARROW }, users: {} };
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  let failed = null;
  try {
    for (const src of SOURCES) {
      const ctx = await browser.createBrowserContext();
      const page = await ctx.newPage();
      page.setDefaultNavigationTimeout(120000);
      page.setDefaultTimeout(120000);
      await page.setViewport({ width: 1366, height: 768 });
      await signIn(page, portal, byName[src], password);
      const home = page.url();
      const entry = { noHistory: {}, history: {}, tiles: 0, visited: 0 };
      entry.tiles = await page.$$eval('#ptl-track .tile', (e) => e.length);
      const all = FIT.concat(EXTRA, NARROW);
      entry.noHistory = await measureAll(page, home, all, 'no history');
      // history: the first 8 different menu pages of the user's applications
      await page.setViewport({ width: 1366, height: 768 });
      await nav(page, home);
      // only pages of imported applications (pretty URLs /r/); the other portal applications are not built (f?p= links)
      const hrefs = await page.$$eval('.mpb .mgrid a[href]', (l) => Array.from(new Set(l.map((e) => e.href).filter((h) => h.includes('/ords/r/')))));
      for (const h of hrefs.slice(0, HISTORY_PAGES)) {
        await nav(page, h);
        entry.visited++;
      }
      entry.history = await measureAll(page, home, all, 'history');
      result.users[src] = entry;
      await ctx.close();
      console.log('measured ' + src + ': ' + entry.tiles + ' tiles, ' + entry.visited + ' pages visited');
    }
  } catch (e) {
    failed = e;
  } finally {
    await browser.close();
    await cleanup();
  }
  if (failed) { console.log('FAIL check_landing_fit: ' + String(failed.message).slice(0, 200)); process.exit(1); }

  const file = path.join(CACHE, 'landing-' + label + '.json');
  fs.writeFileSync(file, JSON.stringify(result, null, 1), { mode: 0o600 });
  console.log('written ' + file);
  const keys = FIT.concat(EXTRA, NARROW).map(([w, h]) => w + 'x' + h);
  console.log('\noverflow (px beyond the window; 0 = fits) / page height');
  console.log('user history  ' + keys.join('  '));
  for (const src of SOURCES) {
    for (const state of ['noHistory', 'history']) {
      console.log(src.padEnd(6) + ' ' + state.padEnd(9) + keys.map((k) => String(result.users[src][state][k].overflow + '/' + result.users[src][state][k].pageHeight).padStart(k.length + 2)).join(''));
    }
  }
  console.log('\nregion heights at 1366x768 (header, greeting, strip, Quick access, Menus)');
  for (const src of SOURCES) {
    for (const state of ['noHistory', 'history']) {
      const r = result.users[src][state]['1366x768'].regions;
      console.log(src.padEnd(6) + ' ' + state.padEnd(9) + ['hdr', 'greet', 'strip', 'qa', 'menu'].map((k) => k + '=' + (r[k] ? r[k].height : '-')).join(' '));
    }
  }
}

main().catch((e) => { console.log('FAIL check_landing_fit: ' + String(e.message).slice(0, 200)); process.exit(1); });
