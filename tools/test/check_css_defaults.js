'use strict';
// check_css_defaults.js - the default theme of the static css is only a fallback (Phase 03b T26, hardcoding H-05).
// On the sign-in pages of the portal, the master and DEMO-FIN: (1) normal load: the custom property --ptl-hd is the value
// of the database theme (token HEADER_BG); (2) with the request of the database theme (application process PTL_THEME_CSS)
// blocked: --ptl-hd is the default generated from the core seed and the header panel uses it. Usage: node tools/test/check_css_defaults.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');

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
function seedDefault(code) {
  const seed = fs.readFileSync(path.join(__dirname, '..', '..', 'core', 'database', 'data', 'ptl_theme_token_data.sql'), 'utf8');
  const m = seed.match(new RegExp("'" + code + "' as token_code[\\s\\S]*?'(#[0-9a-fA-F]{6})' as token_value"));
  return m ? m[1].toLowerCase() : null;
}
function hexToRgb(h) {
  return 'rgb(' + [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16)).join(', ') + ')';
}

async function probe(browser, url, blockTheme) {
  // a fresh browser context for every probe: a stylesheet kept in the memory cache of an earlier page would bypass the block
  const context = await browser.createBrowserContext();
  const page = await context.newPage();
  await page.setRequestInterception(true);
  page.on('request', (r) => { if (blockTheme && r.url().includes('PTL_THEME_CSS')) { r.abort(); } else { r.continue(); } });
  await page.goto(url, { waitUntil: 'networkidle2' });
  const r = await page.evaluate(() => ({
    hd: getComputedStyle(document.documentElement).getPropertyValue('--ptl-hd').trim().toLowerCase(),
    panel: (() => { const e = document.querySelector('.lgb'); return e ? getComputedStyle(e).backgroundColor : null; })()
  }));
  await context.close();
  return r;
}

async function main() {
  const p = await db.prefix();
  const base = baseUrl();
  const live = (await db.scalar(`select lower(token_value) from ${p}_theme_token where token_code = 'HEADER_BG';`)).trim();
  const dflt = seedDefault('HEADER_BG');
  check('default HEADER_BG read from the core seed', dflt !== null && dflt !== live, dflt + ' (live ' + live + ')');
  const aliases = (await db.lines(`select lower(alias) from apex_applications where workspace = 'TIPLERP' and application_id in (1100, 1101, 1110) order by application_id;`)).map((a) => a.trim());
  const browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
  try {
    for (const a of aliases) {
      const url = base + a + '/login';
      const n = await probe(browser, url, false);
      check(a + ': with the database theme --ptl-hd is the database value', n.hd === live, n.hd);
      check(a + ': sign-in panel uses the database colour', n.panel === hexToRgb(live), n.panel);
      const b = await probe(browser, url, true);
      check(a + ': without the database theme --ptl-hd is the generated default', b.hd === dflt, b.hd);
      check(a + ': sign-in panel uses the default colour', b.panel === hexToRgb(dflt), b.panel);
    }
  } catch (e) {
    check('check_css_defaults ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL');
  process.exit(failed ? 1 : 0);
}
main();
