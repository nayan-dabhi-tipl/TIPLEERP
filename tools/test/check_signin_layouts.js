'use strict';
// check_signin_layouts.js - the five sign-in layouts (module-v2b) in every design profile and mode, desktop and phone.
// Usage: node tools/test/check_signin_layouts.js [--quick] [--shots <dir>]
//   --quick   only 1366 px and the three screenshot combinations (DCM light, Advance dark, Liquid Glass light)
//   --shots   saves screenshots of the three combinations (1366x768 and 390 px wide) into <dir> (never into git)
// For every layout x theme/mode x viewport the sign-in page of the portal must: show the chosen layout, follow the theme
// and mode, have no horizontal overflow, show the form inside the page, start the keyboard in the username (focus or first Tab), have 0 axe
// violations, raise no JavaScript error and no CSP violation; on a phone the brand is above the form in one column.
// HERO and SIDE_PANEL are checked again with an uploaded test picture: the picture is shown, the text is white on a
// scrim of at least 0.6, and without a picture the hero ink on the hero gradient has a contrast of 4.5 or more.
// The parameters SIGNIN_LAYOUT_CODE, DEFAULT_THEME_CODE, DEFAULT_THEME_MODE and CONFIG_CACHE_SECONDS and the brand slot
// SIGNIN_BACKGROUND are restored EXACTLY afterwards (also after an error): compare a counts snapshot after the run.
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const params = require('./lib/params');
const brand = require('./lib/brand');

const args = process.argv.slice(2);
const QUICK = args.includes('--quick');
const SHOTS = args.includes('--shots') ? args[args.indexOf('--shots') + 1] : null;
const LAYOUTS = ['SPLIT', 'CENTERED_CARD', 'HERO', 'SIDE_PANEL', 'MINIMAL_CORPORATE'];
const SHOT_COMBOS = [['DCM', 'LIGHT'], ['ADVANCE', 'DARK'], ['LIQUID_GLASS', 'LIGHT']];
const ALL_COMBOS = [['DCM', 'LIGHT'], ['DCM', 'DARK'], ['ADVANCE', 'LIGHT'], ['ADVANCE', 'DARK'],
  ['LIQUID_GLASS', 'LIGHT'], ['LIQUID_GLASS', 'DARK']];
const COMBOS = QUICK ? SHOT_COMBOS : ALL_COMBOS;
const VIEWPORTS = QUICK ? [{ width: 1366, height: 768 }] : [{ width: 1366, height: 768 }, { width: 1920, height: 1080 },
  { width: 390, height: 844 }, { width: 360, height: 740 }];
const PARAMS = ['SIGNIN_LAYOUT_CODE', 'DEFAULT_THEME_CODE', 'DEFAULT_THEME_MODE', 'CONFIG_CACHE_SECONDS'];
const results = [];

function check(name, ok, detail) {
  results.push({ name, ok });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail && !ok ? ' - ' + String(detail).slice(0, 200) : ''));
}

function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) { u = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim(); }
  return u.endsWith('/') ? u : u + '/';
}

function q(text) { return String(text).replace(/'/g, "''"); }

// direct update (the audit trigger runs, row_version moves; params.restore puts the row back exactly)
async function setParam(code, value) {
  const p = await db.prefix();
  await db.run(`update ${p}_config_param set param_value = '${q(value)}' where param_code = '${q(code)}';\ncommit;`);
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// reloads until the page shows the wanted layout, theme and mode (config cache of the database sessions)
async function openWhen(page, url, layout, theme, mode, maxMs) {
  const until = Date.now() + maxMs;
  let state = null;
  for (;;) {
    // a slow network step is retried once (test strategy)
    await page.goto(url, { waitUntil: 'networkidle2' }).catch(() => page.goto(url, { waitUntil: 'networkidle2' }));
    state = await page.evaluate(() => ({
      layout: (document.querySelector('.lgb[data-ptl-signin]') || { dataset: {} }).dataset.ptlSignin || null,
      theme: document.documentElement.getAttribute('data-ptl-theme'),
      mode: document.documentElement.getAttribute('data-ptl-mode')
    }));
    if (state.layout === layout && state.theme === theme) { return state; }
    if (Date.now() > until) { return state; }
    await sleep(3000);
  }
}

function lum(rgb) {
  const c = rgb.map((v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); });
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
function ratio(a, b) { const x = lum(a); const y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); }

async function inspect(page, vp) {
  return page.evaluate((w) => {
    // computed colours come as rgb(r, g, b) or, for color-mix, as color(srgb r g b) with channels from 0 to 1
    const rgb = (s) => {
      const m = String(s).match(/[\d.]+/g);
      if (!m) { return null; }
      const k = /^color\(srgb/.test(String(s)) ? 255 : 1;
      return m.slice(0, 3).map((v) => Math.round(Number(v) * k));
    };
    // resolves a colour expression through a probe element (color-mix and variables included)
    const probe = document.createElement('i');
    document.body.appendChild(probe);
    const col = (expr) => { probe.style.color = ''; probe.style.color = expr; return rgb(getComputedStyle(probe).color); };
    const lgb = document.querySelector('.lgb');
    const form = document.querySelector('.ptl-lg-form');
    const user = document.getElementById('P9999_USERNAME');
    const btn = form ? form.querySelector('.t-Button--hot') : null;
    const fr = form ? form.getBoundingClientRect() : null;
    const lr = lgb ? lgb.getBoundingClientRect() : null;
    const ur = user ? user.getBoundingClientRect() : null;
    const br = btn ? btn.getBoundingClientRect() : null;
    const bg = document.querySelector('.lgb .lgbg');
    const after = lgb ? getComputedStyle(lgb, '::after') : null;
    const h1 = document.querySelector('.lgb h1');
    const out = {
      overflow: document.documentElement.scrollWidth - window.innerWidth,
      formVisible: !!(fr && fr.width > 200 && ur && ur.width > 150 && br && br.width > 100 && ur.left >= 0 && ur.right <= w),
      brandAbove: !!(fr && lr && lr.top <= fr.top && fr.left < 40),
      formTop: fr ? Math.round(fr.top) : null,
      bgShown: !!(bg && getComputedStyle(bg).display !== 'none' && bg.complete && bg.naturalWidth > 0),
      scrim: after ? after.backgroundImage : '',
      h1Color: h1 ? rgb(getComputedStyle(h1).color) : null,
      hero: col('var(--ptl-hero)'),
      heroEnd: col('color-mix(in srgb, var(--ptl-hero) 78%, var(--ptl-hd))'),
      heroHi: col('color-mix(in srgb, var(--ptl-acc) 22%, var(--ptl-hero))'),
      heroInk: col('var(--ptl-heroink)'),
      lgbBg: lgb ? getComputedStyle(lgb).backgroundImage : ''
    };
    probe.remove();
    return out;
  }, vp.width);
}

async function main() {
  const base = baseUrl();
  const url = base + 'ptl-portal/login';
  const saved = {};
  for (const c of PARAMS) { saved[c] = await params.save(c); }
  const slot = await brand.saveSlot('SIGNIN_BACKGROUND');
  let changed = false;
  let pictured = false;
  let browser = null;
  const restoreAll = async () => {
    if (pictured) { pictured = false; await brand.restoreSlot(slot); }
    if (changed) { changed = false; for (const c of PARAMS) { await params.restore(saved[c]); } }
  };
  for (const sig of ['SIGTERM', 'SIGINT']) { process.on(sig, () => { restoreAll().finally(() => process.exit(2)); }); }
  if (SHOTS) { fs.mkdirSync(SHOTS, { recursive: true }); }
  try {
    changed = true;
    await setParam('CONFIG_CACHE_SECONDS', '1');
    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true,
      args: ['--no-sandbox', '--disable-gpu'] });
    let first = true;
    for (const withPicture of [false, true]) {
      if (withPicture) {
        pictured = true;
        await brand.setSlot('SIGNIN_BACKGROUND', brand.testBackground(), 'image/png', 'zz-test-background.png', 1200, 800);
      }
      for (const [theme, mode] of COMBOS) {
        await setParam('DEFAULT_THEME_CODE', theme);
        await setParam('DEFAULT_THEME_MODE', mode);
        const layouts = withPicture ? ['HERO', 'SIDE_PANEL'] : LAYOUTS;
        for (const layout of layouts) {
          await setParam('SIGNIN_LAYOUT_CODE', layout);
          const shoot = SHOTS && SHOT_COMBOS.some(([t, m]) => t === theme && m === mode);
          const vps = withPicture ? [VIEWPORTS[0], { width: 390, height: 844 }] : VIEWPORTS;
          for (const vp of vps) {
            const tag = `${layout} ${theme} ${mode} ${vp.width}${withPicture ? ' picture' : ''}`;
            const ctx = await browser.createBrowserContext();
            const page = await ctx.newPage();
            page.setDefaultNavigationTimeout(120000);
            const errors = [];
            page.on('pageerror', (e) => errors.push('js: ' + e.message));
            page.on('console', (m) => { if (m.type() === 'error' && /Content Security Policy|Refused/.test(m.text())) { errors.push('csp: ' + m.text()); } });
            await page.setViewport(vp);
            const st = await openWhen(page, url, layout, theme, mode, first ? 90000 : 30000);
            first = false;
            check(`${tag}: layout and theme in effect`, st.layout === layout && st.theme === theme, JSON.stringify(st));
            const info = await inspect(page, vp);
            check(`${tag}: no horizontal overflow`, info.overflow <= 1, 'overflow ' + info.overflow);
            check(`${tag}: form inside the page`, info.formVisible);
            if (vp.width <= 760) { check(`${tag}: phone - brand above the form in one column`, info.brandAbove, JSON.stringify(info)); }
            // the page puts the cursor into the username; otherwise the first Tab must reach it
            let focus = await page.evaluate(() => document.activeElement && document.activeElement.id);
            if (focus !== 'P9999_USERNAME') {
              await page.keyboard.press('Tab');
              focus = await page.evaluate(() => document.activeElement && document.activeElement.id);
            }
            check(`${tag}: keyboard starts in the username`, focus === 'P9999_USERNAME', focus);
            if (vp.width >= 1366 && (layout === 'HERO' || layout === 'SIDE_PANEL')) {
              if (withPicture) {
                const white = info.h1Color && info.h1Color.every((v) => v >= 250);
                const alpha = (info.scrim.match(/rgba?\(0, 0, 0, ([\d.]+)\)/g) || []).map((s) => Number(s.match(/([\d.]+)\)$/)[1]));
                check(`${tag}: picture shown, white text on a scrim of at least 0.6`,
                  info.bgShown && white && alpha.length > 0 && Math.min(...alpha) >= 0.6, JSON.stringify({ bg: info.bgShown, h1: info.h1Color, alpha }));
              } else {
                const worst = Math.min(ratio(info.heroInk, info.hero), ratio(info.heroInk, info.heroEnd), ratio(info.heroInk, info.heroHi));
                check(`${tag}: gradient - hero ink contrast ${worst.toFixed(2)} >= 4.5`, worst >= 4.5,
                  JSON.stringify({ ink: info.heroInk, hero: info.hero, end: info.heroEnd, hi: info.heroHi }));
              }
            }
            await page.evaluate(axeSource);
            const axe = await page.evaluate(async () => {
              if (!window.axe) { return { error: 'axe not loaded (CSP)' }; }
              const r = await window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'best-practice'] });
              return { v: r.violations.map((x) => x.id + ':' + x.nodes.length) };
            });
            check(`${tag}: axe 0 violations`, axe.v && axe.v.length === 0, JSON.stringify(axe));
            check(`${tag}: no JavaScript error, no CSP violation`, errors.length === 0, errors.join(' | '));
            if (shoot && (vp.width === 1366 || vp.width === 390)) {
              const name = `${layout.toLowerCase()}-${theme.toLowerCase()}-${mode.toLowerCase()}-${vp.width}${withPicture ? '-picture' : ''}.png`;
              await page.screenshot({ path: path.join(SHOTS, name), fullPage: vp.width < 760 });
            }
            await ctx.close();
          }
        }
      }
    }
  } finally {
    if (browser) { await browser.close(); }
    await restoreAll();
  }
  const fail = results.filter((r) => !r.ok).length;
  console.log(`SUMMARY check_signin_layouts: ${results.length - fail} PASS, ${fail} FAIL`);
  process.exit(fail ? 1 : 0);
}

main().catch((e) => { console.error('ERROR', e.message); process.exit(1); });
