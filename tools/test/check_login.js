'use strict';
// check_login.js - the sign-in brand panel texts of the portal come from the parameters PORTAL_TITLE, LOGIN_HEADLINE and
// LOGIN_TEXT and are escaped (Phase 03b T25, hardcoding H-03). Usage: node tools/test/check_login.js
// 1. reads the three values from the database and checks the sign-in page of the portal shows them;
// 2. sets hostile values through ptl_config_pkg, waits until the page shows them (config cache of the database session)
//    and checks they are escaped; 3. restores the three rows exactly (lib/params.js) - compare a counts snapshot after.
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const params = require('./lib/params');

const CODES = ['PORTAL_TITLE', 'LOGIN_HEADLINE', 'LOGIN_TEXT'];
const HOSTILE = { PORTAL_TITLE: 'T<i>"t"</i>&', LOGIN_HEADLINE: 'H<b>"h"</b>&', LOGIN_TEXT: 'X<script>alert(1)</script>"x"&' };
const results = [];

function check(name, ok, detail) {
  results.push({ check: name, result: ok ? 'PASS' : 'FAIL', detail: detail || '' });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + String(detail).slice(0, 160) : ''));
}

function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) { u = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim(); }
  return u.endsWith('/') ? u : u + '/';
}

function decode(raw) {
  return raw.replace(/&#x([0-9a-fA-F]+);/g, (m, h) => String.fromCodePoint(parseInt(h, 16)))
    .replace(/&#(\d+);/g, (m, d) => String.fromCodePoint(parseInt(d, 10)))
    .replace(/&quot;/g, '"').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
}

// raw inner html of the three texts of the brand panel
function texts(html) {
  const sub = html.match(/<span class="lgsub">([\s\S]*?)<\/span>/);
  const h1 = html.match(/<div class="lgb[^"]*"[^>]*>[\s\S]*?<h1>([\s\S]*?)<\/h1><p>([\s\S]*?)<\/p>/);
  return sub && h1 ? { PORTAL_TITLE: sub[1], LOGIN_HEADLINE: h1[1], LOGIN_TEXT: h1[2] } : null;
}

async function fetchLogin(page, url) {
  return page.evaluate(async (u) => (await fetch(u, { credentials: 'same-origin' })).text(), url);
}

async function main() {
  const base = baseUrl();
  const loginUrl = base + 'ptl-portal/login';
  const saved = {};
  for (const c of CODES) { saved[c] = await params.save(c); }
  let changed = false;
  let browser = null;
  const restoreAll = async () => {
    if (!changed) { return; }
    changed = false;
    for (const c of CODES) { await params.restore(saved[c]); }
  };
  for (const sig of ['SIGTERM', 'SIGINT']) {
    process.on(sig, () => { restoreAll().finally(() => process.exit(2)); });
  }
  try {
    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
    const page = await browser.newPage();
    await page.goto(loginUrl, { waitUntil: 'networkidle2' });
    const html = await fetchLogin(page, page.url());
    const t = texts(html);
    check('sign-in page shows the three texts', t !== null, t ? '' : 'brand panel not found');
    for (const c of CODES) {
      check('sign-in ' + c + ' equals the parameter', t !== null && decode(t[c]) === saved[c].value, t && t[c]);
    }
    changed = true;
    for (const c of CODES) { await params.set(c, HOSTILE[c]); }
    let h = null;
    let t2 = null;
    for (let i = 0; i < 16; i++) {
      h = await fetchLogin(page, page.url());
      t2 = texts(h);
      if (t2 && CODES.every((c) => decode(t2[c]) === HOSTILE[c])) { break; }
      await new Promise((r) => setTimeout(r, 5000));
    }
    for (const c of CODES) {
      const raw = t2 ? t2[c] : '';
      check('hostile ' + c + ' shown as text, escaped in the HTML', t2 !== null && decode(raw) === HOSTILE[c] && !raw.includes('<') && !raw.includes('"'), raw);
    }
    check('no raw tag from the parameters in the page', h !== null && !h.includes('<script>alert(1)') && !h.includes('<b>"h"') && !h.includes('<i>"t"'), '');
  } catch (e) {
    check('check_login ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    if (browser) { await browser.close(); }
    try {
      await restoreAll();
      const ok = [];
      for (const c of CODES) { ok.push((await params.save(c)).value === saved[c].value); }
      check('parameters restored', ok.every(Boolean), ok.join(','));
    } catch (e) {
      check('parameters restored', false, e.message);
    }
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL');
  process.exit(failed ? 1 : 0);
}

main();
