'use strict';
// check_landing_fit.js - does the landing page of PTL-PORTAL fit the browser window? (CR-01, decision D-100)
//
// Usage:
//   node tools/test/check_landing_fit.js --measure <label>    measure and write ~/.cache/ptl-test/landing-<label>.json (T01)
//   node tools/test/check_landing_fit.js --check <label> [--baseline <b>]   measure, compare with the baseline `before` (or <b>), apply
//                                                            the pass rules and the behaviour checks of the two scroll areas (T07)
//   node tools/test/check_landing_fit.js --selftest           the comparison rules on made-up numbers (no browser, no database)
// The greeting heading depends on the time of day; the stacked comparison takes out only the height difference of that heading when
// its text AND its number of lines differ from the baseline's, by whole lines (see greetingShift; baselines measured from Phase 03c
// T01 on record the heading, the refreshed `before` included). Everything else is compared strictly (4 px).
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
  // the greeting heading depends on the time of day ("Good morning / afternoon / evening, <name>"); its text, height and number of
  // rendered lines are recorded so that the stacked comparison can tell a wrapped heading from a layout change (Phase 03c T01)
  const h1 = document.querySelector('.greet h1');
  if (h1) {
    const range = document.createRange();
    range.selectNodeContents(h1);
    const tops = new Set(Array.from(range.getClientRects()).filter((r) => r.width > 0).map((r) => Math.round(r.top)));
    out.greetH1 = { text: h1.textContent.trim(), height: Math.round(h1.getBoundingClientRect().height), lines: tops.size };
  } else {
    out.greetH1 = null;
  }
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
let baselineLabel = 'before';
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

// The height (px) of the greeting heading that the stacked comparison takes out (Phase 03c T01). It is not 0 only when
//   - both runs recorded the heading (an old baseline without it gives 0: compared strictly),
//   - its TEXT differs (another time of day; the same text gives 0: compared strictly),
//   - its number of rendered LINES differs (the other text wraps differently), and
//   - the height difference equals the line difference times the line height of the baseline (within 2 px), so that a heading that
//     grew for another reason (font size, padding, a layout change) is still a FAIL.
function greetingShift(a, b) {
  if (!a || !b || a.text === b.text || !a.lines || !b.lines || a.lines === b.lines) { return 0; }
  const diff = a.height - b.height;
  const expected = (a.lines - b.lines) * (b.height / b.lines);
  return Math.abs(diff - expected) <= 2 ? diff : 0;
}

// one stacked viewport against the baseline: every region top and height and the page height within 4 px, no horizontal overflow;
// only the greeting heading shift of greetingShift() is taken out (from the greeting height, every later top and the page height)
function stackedDiff(a, b) {
  const bad = [];
  if (a.hOverflow !== 0) { bad.push('horizontal overflow ' + a.hOverflow); }
  const shift = greetingShift(a.greetH1, b.greetH1);
  const note = shift !== 0 ? ' (greeting heading "' + a.greetH1.text + '" ' + a.greetH1.lines + ' line(s) ' + a.greetH1.height +
    ' px vs "' + b.greetH1.text + '" ' + b.greetH1.lines + ' line(s) ' + b.greetH1.height + ' px taken out)' : '';
  const after = { hdr: 0, greet: 0, strip: shift, qa: shift, menu: shift };
  for (const key of ['hdr', 'greet', 'strip', 'qa', 'menu']) {
    const top = a.regions[key].top - after[key];
    const height = a.regions[key].height - (key === 'greet' ? shift : 0);
    if (Math.abs(top - b.regions[key].top) > 4) { bad.push(key + ' top ' + top + ' (was ' + b.regions[key].top + ')'); }
    if (Math.abs(height - b.regions[key].height) > 4) { bad.push(key + ' height ' + height + ' (was ' + b.regions[key].height + ')'); }
  }
  if (Math.abs(a.pageHeight - shift - b.pageHeight) > 4) { bad.push('page height ' + (a.pageHeight - shift) + ' (was ' + b.pageHeight + ')'); }
  return { bad, shift, note };
}

// --selftest: the comparison rules on made-up numbers (no browser, no database)
function selftest() {
  const vp = (h1, greetH, extra) => {
    const g = greetH; const e = extra || 0;
    return {
      hOverflow: 0, pageHeight: 1700 + g + e, greetH1: h1,
      regions: { hdr: { top: 0, height: 58 }, greet: { top: 58, height: g }, strip: { top: 58 + g, height: 237 + e },
        qa: { top: 295 + g + e, height: 300 }, menu: { top: 595 + g + e, height: 900 } }
    };
  };
  const aft2 = { text: 'Good afternoon, Rahul Sharma', height: 58, lines: 2 };
  const eve1 = { text: 'Good evening, Rahul Sharma', height: 29, lines: 1 };
  const eve1big = { text: 'Good evening, Rahul Sharma', height: 40, lines: 1 };
  const eve2big = { text: 'Good evening, Rahul Sharma', height: 80, lines: 2 };
  const cases = [
    ['same text, same layout: PASS', vp(aft2, 138), vp(aft2, 138), true, 0],
    ['other time of day, heading wraps to one line less: PASS, 29 px taken out', vp(eve1, 109), vp(aft2, 138), true, -29],
    ['same text but heading 29 px lower: FAIL', vp({ ...aft2, height: 29, lines: 1 }, 109), vp(aft2, 138), false, 0],
    ['old baseline without heading record: strict, FAIL', vp(eve1, 109), vp(null, 138), false, 0],
    ['other text, same line count, heading grew 11 px: FAIL', vp(eve1big, 120), vp({ ...eve1, text: 'Good morning, Rahul Sharma' }, 109), false, 0],
    ['other text, line count differs but height not whole lines: FAIL', vp(eve2big, 160), vp({ ...eve1, text: 'Good morning, Rahul Sharma' }, 109), false, 0],
    ['other time of day but strip 10 px taller: FAIL', vp(eve1, 109, 10), vp(aft2, 138), false, -29]
  ];
  for (const [name, a, b, pass, shift] of cases) {
    const r = stackedDiff(a, b);
    check('selftest: ' + name, (r.bad.length === 0) === pass && r.shift === shift, 'shift ' + r.shift + ', ' + (r.bad.join('; ') || 'no difference'));
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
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
        // greeting + strip at most 192 px: 190 in CR-01, 192 since the project lead's STEP 1 change of module-v1 (D-154)
        if (st.bottom - g.top > 192) { bad.push('top band ' + (st.bottom - g.top)); }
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
        const r = stackedDiff(result.users[src][state][k], baseline.users[src][state][k]);
        check('stacked equals baseline ' + baselineLabel + ': ' + src + ' ' + state + ' ' + k + r.note, r.bad.length === 0, r.bad.join('; '));
      }
    }
  }
}

async function main() {
  const mode = process.argv.includes('--check') ? 'check' : 'measure';
  const label = arg('--measure') || arg('--check');
  if (!label) { console.log('usage: node tools/test/check_landing_fit.js --measure <label> | --check <label> [--baseline <b>] | --selftest'); process.exit(2); }
  let baseline = null;
  if (mode === 'check') {
    baselineLabel = arg('--baseline') || 'before';
    // a check writes landing-<label>.json: it must never overwrite its own baseline
    if (label === baselineLabel) { console.log('FAIL --check ' + label + ' would overwrite its baseline; use another label'); process.exit(2); }
    const bf = path.join(CACHE, 'landing-' + baselineLabel + '.json');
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
      // only pages of imported applications (pretty URLs /r/); menus of applications not built open the portal's Coming soon
      // page (module-v1 STEP 5c, D-150), which is not a visit: skipped
      const hrefs = await page.$$eval('.mpb .mgrid a[href]', (l) => Array.from(new Set(l.map((e) => e.href).filter((h) => h.includes('/ords/r/') && !/\/coming-soon([?#]|$)/.test(new URL(h).pathname)))));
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

if (process.argv.includes('--selftest')) { selftest(); }
main().catch((e) => { console.log('FAIL check_landing_fit: ' + String(e.message).slice(0, 200)); process.exit(1); });
