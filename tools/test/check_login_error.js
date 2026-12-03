'use strict';
// check_login_error.js - a wrong password or an unknown user shows the one sign-in message on every sign-in page and does
// not reveal which of the two was wrong (Phase 03b T33). Usage: node tools/test/check_login_error.js
// Uses a temporary copy of a sample user for the wrong-password case (its failed-login counter is removed with it).
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const users = require('./lib/users');
const apps = require('./lib/apps');

const MESSAGE = 'Invalid username or password.';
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

async function attempt(browser, url, name, password) {
  const ctx = await browser.createBrowserContext();
  const page = await ctx.newPage();
  await page.goto(url, { waitUntil: 'networkidle2' });
  await page.type('input[name="P9999_USERNAME"]', name);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  const text = await page.evaluate(() => document.body.innerText);
  const stayed = /login/i.test(page.url()) || (await page.$('input[name="P9999_PASSWORD"]')) !== null;
  await ctx.close();
  return { text, stayed };
}

async function main() {
  const base = baseUrl();
  const al = await apps.aliases();
  const runId = String(Date.now()).slice(-6);
  let pwFile = null;
  let browser = null;
  try {
    const made = await users.createAll(runId);
    pwFile = made.pwFile;
    const real = made.users[0].name;
    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
    for (const a of [al.master, al.portal, al.fin, al.inv].filter(Boolean)) {
      const url = base + a + '/login';
      const wrong = await attempt(browser, url, real, 'Wrong-Password-1');
      const unknown = await attempt(browser, url, 'ZZ_NO_SUCH_USER_' + runId, 'Wrong-Password-1');
      check(a + ': wrong password shows the one message and stays on the sign-in page', wrong.stayed && wrong.text.includes(MESSAGE), '');
      check(a + ': unknown user shows the same message', unknown.stayed && unknown.text.includes(MESSAGE), '');
    }
  } catch (e) {
    check('check_login_error ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    if (browser) { await browser.close(); }
    try { await users.removeAll(runId); } catch (e) { check('cleanup of temporary users', false, e.message); }
    check('temporary users removed', (await users.leftovers(runId).catch(() => -1)) === 0, '');
    if (pwFile) { users.shredPassword(pwFile); }
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL');
  process.exit(failed ? 1 : 0);
}
main();
