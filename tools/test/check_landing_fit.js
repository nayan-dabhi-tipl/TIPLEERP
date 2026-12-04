'use strict';
// check_landing_fit.js - does the landing page of PTL-PORTAL fit the browser window? (CR-01, decision D-100)
//
// Usage:
//   node tools/test/check_landing_fit.js --measure <label>    measure and write ~/.cache/ptl-test/landing-<label>.json (T01)
//   node tools/test/check_landing_fit.js --check <label>      measure, compare with the baseline `before`, apply the pass rules and
//                                                            the behaviour checks of the two scroll areas (T07)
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
    regions: {},
    main: (() => { const m = document.querySelector('main'); return m ? { scrollHeight: m.scrollHeight, clientHeight: m.clientHeight } : null; })(),
    areas: {}
  };
  const area = (sel) => {
    const el = document.querySelector(sel);
    if (!el) { return null; }
    return { overflowY: getComputedStyle(el).overflowY, clientHeight: el.clientHeight, scrollHeight: el.scrollHeight, tabindex: el.getAttribute('tabindex'), label: el.getAttribute('aria-label') };
  };
  out.areas.qa = area('.ptl-r-qa .qa');
  out.areas.menu = area('.ptl-r-menu .mpb:not([hidden]) .mgrid');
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


const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

// Tab until the focus is on an element that matches sel (at most 120 presses); returns the focused element's facts
async function tabTo(page, sel) {
  for (let i = 0; i < 120; i++) {
    await page.keyboard.press('Tab');
    const hit = await page.evaluate((s2) => {
      const a = document.activeElement;
      if (!a || !a.matches(s2)) { return null; }
      const cs = getComputedStyle(a);
      return { outlineWidth: parseFloat(cs.outlineWidth), outlineStyle: cs.outlineStyle, scrollable: a.scrollHeight > a.clientHeight + 1 };
    }, sel);
    if (hit) { return Object.assign({ presses: i + 1 }, hit); }
  }
  return null;
}

async function behaviour(page, home) {
  // keyboard: both areas can be reached with Tab, have a visible focus ring and scroll with PageDown
  await page.setViewport({ width: 1366, height: 650 });
  await nav(page, home);
  await sleep(300);
  for (const [name, sel] of [['Quick access', '.ptl-r-qa .qa'], ['Menus list', '.ptl-r-menu .mpb:not([hidden]) .mgrid']]) {
    await nav(page, home);
    await page.evaluate(() => document.activeElement && document.activeElement.blur());
    const hit = await tabTo(page, sel);
    check('keyboard: Tab reaches the ' + name + ' area', !!hit, hit ? hit.presses + ' presses' : 'not reached');
    if (hit) {
      check('keyboard: the ' + name + ' area shows a focus ring (outline at least 2 px)', hit.outlineStyle !== 'none' && hit.outlineWidth >= 2, hit.outlineStyle + ' ' + hit.outlineWidth + 'px');
      if (hit.scrollable) {
        const before = await page.evaluate((s2) => document.querySelector(s2).scrollTop, sel);
        await page.keyboard.press('PageDown');
        await sleep(300);
        const after = await page.evaluate((s2) => document.querySelector(s2).scrollTop, sel);
        check('keyboard: PageDown scrolls the ' + name + ' area', after > before, before + ' to ' + after);
      } else {
        check('keyboard: the ' + name + ' area has nothing to scroll here (content fits)', true, 'skipped PageDown');
      }
    }
  }
  // 200% zoom on a 1366x650 window = a viewport of 683x325 CSS px: the normal scrolling page, nothing scrolls inside
  await page.setViewport({ width: 683, height: 325 });
  await nav(page, home);
  await sleep(300);
  const z = await page.evaluate(() => {
    const de = document.documentElement;
    const qa = document.querySelector('.ptl-r-qa .qa');
    const before = window.scrollY;
    window.scrollTo(0, 400);
    return {
      bodyOverflow: getComputedStyle(document.body).overflowY,
      pageScrolls: de.scrollHeight > window.innerHeight + 1,
      moved: window.scrollY > before,
      qaOverflow: qa ? getComputedStyle(qa).overflowY : null,
      mainOverflow: getComputedStyle(document.querySelector('main')).overflowY
    };
  });
  check('zoom 200% (683x325): the page itself scrolls', z.pageScrolls && z.moved && z.bodyOverflow !== 'hidden' && z.mainOverflow !== 'hidden', JSON.stringify(z));
  check('zoom 200%: Quick access does not scroll inside (normal layout)', z.qaOverflow !== 'auto', 'overflow-y ' + z.qaOverflow);
  // panel switch: the menu list of an application starts at the top when it is shown again. Smallest fit-mode window, and the
  // first application whose list really overflows (a list that fits cannot be scrolled)
  await page.setViewport({ width: 1280, height: 600 });
  await nav(page, home);
  await sleep(300);
  const tiles = await page.$$('#ptl-track .tile');
  let pick = -1;
  for (let i = 0; i < tiles.length && pick < 0; i++) {
    await tiles[i].hover();
    await sleep(350);
    const over = await page.evaluate(() => { const g = document.querySelector('.mpb:not([hidden]) .mgrid'); return g.scrollHeight - g.clientHeight; });
    if (over >= 40) { pick = i; }
  }
  if (pick < 0 || tiles.length < 2) {
    check('panel switch: an application whose menu list overflows at 1280x600 exists (needed for this check)', false, 'none of ' + tiles.length + ' lists overflows');
  } else {
    // keyboard: the focused menu list of this application scrolls with PageDown
    await page.focus('.mpb:not([hidden]) .mgrid');
    const k0 = await page.evaluate(() => document.querySelector('.mpb:not([hidden]) .mgrid').scrollTop);
    await page.keyboard.press('PageDown');
    await sleep(300);
    const k1 = await page.evaluate(() => document.querySelector('.mpb:not([hidden]) .mgrid').scrollTop);
    check('keyboard: PageDown scrolls a Menus list that overflows (1280x600)', k1 > k0, k0 + ' to ' + k1);
    await page.evaluate(() => { document.querySelector('.mpb:not([hidden]) .mgrid').scrollTop = 0; });
    const other = pick === 0 ? 1 : 0;
    const codeA = await page.$eval('.mpb:not([hidden])', (e) => e.getAttribute('data-app'));
    const scrolled = await page.evaluate(() => { const g = document.querySelector('.mpb:not([hidden]) .mgrid'); g.scrollTop = 150; return g.scrollTop; });
    await tiles[other].hover();
    await page.waitForFunction((c) => document.querySelector('.mpb:not([hidden])').getAttribute('data-app') !== c, { timeout: 4000 }, codeA).catch(() => {});
    await tiles[pick].hover();
    await page.waitForFunction((c) => document.querySelector('.mpb:not([hidden])').getAttribute('data-app') === c, { timeout: 4000 }, codeA).catch(() => {});
    await sleep(200);
    const top = await page.evaluate(() => document.querySelector('.mpb:not([hidden]) .mgrid').scrollTop);
    check('panel switch: the menu list was scrolled before (' + scrolled + ' px) and starts at the top again after switching back', scrolled > 0 && top === 0, 'scrollTop ' + top);
  }
  await page.setViewport({ width: 1366, height: 650 });
  // live refresh keeps the scroll position of Quick access
  await nav(page, home);
  await sleep(5600);
  const pos = await page.evaluate(() => { const q = document.querySelector('.ptl-r-qa .qa'); q.scrollTop = 150; q.setAttribute('data-old', '1'); return q.scrollTop; });
  await page.evaluate(() => window.dispatchEvent(new Event('focus')));
  await page.waitForFunction(() => !document.querySelector('.ptl-r-qa .qa[data-old]'), { timeout: 20000 }).catch(() => {});
  const swapped = await page.evaluate(() => !document.querySelector('.ptl-r-qa .qa[data-old]'));
  const kept = await page.evaluate(() => document.querySelector('.ptl-r-qa .qa').scrollTop);
  check('live refresh: Quick access was replaced and keeps its scroll position (' + pos + ' px)', swapped && pos > 0 && Math.abs(kept - pos) <= 2, 'swapped ' + swapped + ', scrollTop ' + kept);
  // a click on a "Most used" row selects its application and must not move the page (only if the build has such rows)
  const mu = await page.evaluate(() => {
    const row = document.querySelectorAll('.mu [data-prev]')[0];
    if (!row) { return null; }
    row.click();
    return Math.max(window.scrollY, document.documentElement.scrollTop, document.body.scrollTop);
  });
  if (mu === null) { console.log('INFO Most used rows have no data-prev in this build (plain links): the select-on-click path is not in use, nothing to check'); }
  else { check('Most used click: the page does not scroll', mu === 0, 'page scroll ' + mu); }
}

function rules(result, baseline) {
  const fitKeys = FIT.concat(EXTRA).map(([w, h]) => w + 'x' + h);
  for (const src of SOURCES) {
    for (const [state, text] of [['noHistory', 'no history'], ['history', 'history']]) {
      const m = result.users[src][state];
      for (const k of fitKeys) {
        const v = m[k];
        const who = src + ' ' + text + ' ' + k;
        const g = v.regions.greet; const st = v.regions.strip; const hd = v.regions.hdr;
        const bad = [];
        if (v.overflow !== 0) { bad.push('page overflow ' + v.overflow); }
        if (v.hOverflow !== 0) { bad.push('horizontal overflow ' + v.hOverflow); }
        if (v.main && v.main.scrollHeight > v.main.clientHeight + 1) { bad.push('content hidden in main ' + (v.main.scrollHeight - v.main.clientHeight)); }
        if (hd.height !== 58) { bad.push('header ' + hd.height); }
        if (st.bottom - g.top > 190) { bad.push('top band ' + (st.bottom - g.top)); }
        for (const [key, area] of [['qa', v.areas.qa], ['menu', v.areas.menu]]) {
          const rg = v.regions[key];
          if (!area) { bad.push(key + ' area missing'); continue; }
          if (rg.bottom > v.innerHeight) { bad.push(key + ' region ends below the window (' + rg.bottom + ')'); }
          if (area.clientHeight < 240) { bad.push(key + ' area ' + area.clientHeight + ' px < 240'); }
          if (area.overflowY !== 'auto') { bad.push(key + ' area overflow-y ' + area.overflowY); }
          if (area.tabindex !== '0') { bad.push(key + ' area not focusable'); }
        }
        if (v.areas.menu && !(v.areas.menu.label || '').startsWith('Menus of ')) { bad.push('menu area has no name'); }
        check('fit: ' + who, bad.length === 0, bad.join('; ') || ('qa ' + v.areas.qa.clientHeight + ' / ' + v.areas.qa.scrollHeight + ', menus ' + v.areas.menu.clientHeight + ' / ' + v.areas.menu.scrollHeight));
      }
    }
  }
  // stacked layout equals the baseline
  for (const src of SOURCES) {
    for (const state of ['noHistory', 'history']) {
      for (const [w, h] of NARROW) {
        const k = w + 'x' + h;
        const a = result.users[src][state][k];
        const b = baseline.users[src][state][k];
        const bad = [];
        if (a.hOverflow !== 0) { bad.push('horizontal overflow ' + a.hOverflow); }
        for (const key of ['hdr', 'greet', 'strip', 'qa', 'menu']) {
          if (Math.abs(a.regions[key].top - b.regions[key].top) > 4) { bad.push(key + ' top ' + a.regions[key].top + ' (was ' + b.regions[key].top + ')'); }
          if (Math.abs(a.regions[key].height - b.regions[key].height) > 4) { bad.push(key + ' height ' + a.regions[key].height + ' (was ' + b.regions[key].height + ')'); }
        }
        if (Math.abs(a.pageHeight - b.pageHeight) > 4) { bad.push('page height ' + a.pageHeight + ' (was ' + b.pageHeight + ')'); }
        check('stacked equals baseline: ' + src + ' ' + state + ' ' + k, bad.length === 0, bad.join('; '));
      }
    }
  }
}

async function main() {
  const mode = process.argv.includes('--check') ? 'check' : 'measure';
  const label = arg('--measure') || arg('--check');
  if (!label) { console.log('usage: node tools/test/check_landing_fit.js --measure <label> | --check <label>'); process.exit(2); }
  let baseline = null;
  if (mode === 'check') {
    const bf = path.join(CACHE, 'landing-before.json');
    if (!fs.existsSync(bf)) { console.log('FAIL no baseline file ' + bf + ' (run --measure before on the unchanged build)'); process.exit(2); }
    baseline = JSON.parse(fs.readFileSync(bf, 'utf8'));
  }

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
      const only = process.argv.includes('--only-behaviour');   // quick run of the behaviour checks only (for the user RAHUL)
      if (only && src !== 'RAHUL') { await ctx.close(); continue; }
      entry.noHistory = only ? {} : await measureAll(page, home, all, 'no history');
      // history: the first 8 different menu pages of the user's applications
      await page.setViewport({ width: 1366, height: 768 });
      await nav(page, home);
      // only pages of imported applications (pretty URLs /r/); the other portal applications are not built (f?p= links)
      const hrefs = await page.$$eval('.mpb .mgrid a[href]', (l) => Array.from(new Set(l.map((e) => e.href).filter((h) => h.includes('/ords/r/')))));
      for (const h of hrefs.slice(0, HISTORY_PAGES)) {
        await nav(page, h);
        entry.visited++;
      }
      entry.history = only ? {} : await measureAll(page, home, all, 'history');
      result.users[src] = entry;
      if (mode === 'check' && src === 'RAHUL') { await behaviour(page, home); }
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
  if (mode === 'check') {
    if (!process.argv.includes('--only-behaviour')) { rules(result, baseline); }
    console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
    process.exit(fails ? 1 : 0);
  }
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
