'use strict';
// check_meta.js - the meta description of the four sign-in pages and of the portal landing page comes from the
// company name parameter and is escaped (Phase 03b T24, hardcoding H-02).
// Usage: node tools/test/check_meta.js [--label x]
// 1. reads the description of the sign-in pages of PTL-MASTER, PTL-PORTAL and the two demo applications (no session) and
//    of the landing page (temporary administrator copy); each must contain the company name read from the database;
// 2. sets COMPANY_NAME to a hostile text through ptl_config_pkg, waits until the pages show it (the config cache of a
//    database session lives CONFIG_CACHE_SECONDS) and checks that the text is escaped (no raw tag in the head);
// 3. restores the parameter row exactly (value, row_version, audit columns; the audit trigger is disabled for the
//    restore and enabled again) so that the row-count rule holds (compare the snapshot afterwards).
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');

const HOSTILE = 'A"><script>alert(1)</script>&';
const results = [];

function check(name, ok, detail) {
  results.push({ check: name, result: ok ? 'PASS' : 'FAIL', detail: detail || '' });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : ''));
}

function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) {
    u = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim();
  }
  return u.endsWith('/') ? u : u + '/';
}

// raw attribute text as sent by the server
function rawDescription(html) {
  const m = html.match(/<meta name="description" content="([^"]*)"/i);
  return m ? m[1] : null;
}

// the text a browser reads from the attribute (numeric and the five named entities decoded)
function description(html) {
  const raw = rawDescription(html);
  if (raw === null) { return null; }
  return raw
    .replace(/&#x([0-9a-fA-F]+);/g, (m, h) => String.fromCodePoint(parseInt(h, 16)))
    .replace(/&#(\d+);/g, (m, d) => String.fromCodePoint(parseInt(d, 10)))
    .replace(/&quot;/g, '"').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
}

function head(html) {
  const i = html.toLowerCase().indexOf('</head>');
  return i > 0 ? html.slice(0, i) : html.slice(0, 20000);
}

async function fetchText(page, url) {
  return page.evaluate(async (u) => (await fetch(u, { credentials: 'same-origin' })).text(), url);
}

async function main() {
  const p = await db.prefix();
  const base = baseUrl();
  const runId = String(Date.now()).slice(-6);
  const company = await db.scalar(`select param_value from ${p}_config_param where param_code = 'COMPANY_NAME';`);
  const saved = await db.scalar(
    `select row_version || '|' || updated_by || '|' || to_char(updated_at, 'YYYY-MM-DD HH24:MI:SS.FF6') ` +
    `from ${p}_config_param where param_code = 'COMPANY_NAME';`);
  const [rowVersion, updatedBy, updatedAt] = saved.split('|');
  const aliases = (await db.lines(
    `select lower(alias) from apex_applications where workspace = 'TIPLERP' and application_id in (1100, 1101, 1110, 1112) ` +
    `order by application_id;`)).map((a) => a.trim());
  let pwFile = null;
  let browser = null;
  let changed = false;
  const restore = async () => {
    if (!changed) { return; }
    changed = false;
    const orig = company.replace(/'/g, "''");
    await db.run(
      `begin\n` +
      `   execute immediate 'alter trigger ${p}_config_param_biu disable';\n` +
      `   update ${p}_config_param set param_value = '${orig}', row_version = ${rowVersion}, updated_by = '${updatedBy.replace(/'/g, "''")}',\n` +
      `          updated_at = to_timestamp('${updatedAt}', 'YYYY-MM-DD HH24:MI:SS.FF6') where param_code = 'COMPANY_NAME';\n` +
      `   execute immediate 'alter trigger ${p}_config_param_biu enable';\n` +
      `   commit;\n` +
      `exception when others then\n` +
      `   begin execute immediate 'alter trigger ${p}_config_param_biu enable'; exception when others then null; end;\n` +
      `   raise;\n` +
      `end;\n/`);
    await db.run(`begin ${p}_config_pkg.refresh_cache; end;\n/`);
  };
  for (const sig of ['SIGTERM', 'SIGINT']) {
    process.on(sig, () => { restore().finally(() => { users.removeAll(runId).finally(() => process.exit(2)); }); });
  }
  try {
    const made = await users.createAll(runId);
    pwFile = made.pwFile;
    const password = users.readPassword(pwFile);
    const admin = made.users.find((u) => u.source === 'DCM_ADMIN').name;
    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true, args: ['--no-sandbox'] });
    const page = await browser.newPage();
    await page.goto(base + 'ptl-portal/login', { waitUntil: 'networkidle2' });

    const logins = {};
    for (const a of aliases) {
      await page.goto(base + a + '/login', { waitUntil: 'networkidle2' });
      logins[a] = await fetchText(page, page.url());
      const d = description(logins[a]);
      check('sign-in ' + a + ': description contains the company name from the data', d !== null && d.includes(company), d);
    }
    await page.goto(base + 'ptl-portal/login', { waitUntil: 'networkidle2' });
    await page.type('input[name="P9999_USERNAME"]', admin);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const homeUrl = page.url();
    const home = await fetchText(page, homeUrl);
    const hd = description(home);
    check('landing: description contains the company name from the data', hd !== null && hd.includes(company), hd);

    // hostile company name
    changed = true;
    await db.run(`begin ${p}_config_pkg.set_value(p_param_code => 'COMPANY_NAME', p_param_value => q'~${HOSTILE}~'); commit; end;\n/`);
    let h2 = null;
    let l2 = null;
    for (let i = 0; i < 16; i++) {
      h2 = await fetchText(page, homeUrl);
      const d = description(h2) || '';
      if (d.includes('alert(1)')) { break; }
      await new Promise((r) => setTimeout(r, 5000));
    }
    const d2 = description(h2) || '';
    const r2 = rawDescription(h2) || '';
    check('landing: hostile company name is text in the description, escaped in the HTML',
      d2.includes(HOSTILE) && !r2.includes('<') && !r2.includes('"'), r2);
    check('landing: no raw script tag from the company name in the head', !head(h2).includes('<script>alert(1)'), '');
    for (const a of aliases) {
      await page.goto(base + a + '/login', { waitUntil: 'networkidle2' });
      l2 = await fetchText(page, page.url());
      const d = description(l2) || '';
      const good = (html) => (description(html) || '').includes(HOSTILE) && !(rawDescription(html) || '').includes('<')
        && !(rawDescription(html) || '').includes('"') && !head(html).includes('<script>alert(1)');
      let ok = good(l2);
      for (let i = 0; i < 14 && !ok; i++) {
        await new Promise((r) => setTimeout(r, 5000));
        l2 = await fetchText(page, page.url());
        ok = good(l2);
      }
      check('sign-in ' + a + ': hostile company name escaped', ok, rawDescription(l2));
    }
  } catch (e) {
    check('check_meta ran without an exception', false, String(e.message).replace(/Tp\d{6}[A-Za-z]+/g, '***').slice(0, 200));
  } finally {
    if (browser) { await browser.close(); }
    try {
      await restore();
      const now = await db.scalar(`select param_value from ${p}_config_param where param_code = 'COMPANY_NAME';`);
      check('company name restored', now === company, now);
    } catch (e) {
      check('company name restored', false, e.message);
    }
    try { await users.removeAll(runId); } catch (e) { check('cleanup of temporary users', false, e.message); }
    const left = await users.leftovers(runId).catch(() => -1);
    check('temporary users removed', left === 0, 'left=' + left);
    if (pwFile) { users.shredPassword(pwFile); }
  }
  const failed = results.filter((r) => r.result === 'FAIL').length;
  console.log('SUMMARY ' + (results.length - failed) + ' PASS, ' + failed + ' FAIL');
  process.exit(failed ? 1 : 0);
}

main();
