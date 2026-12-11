'use strict';
// check_logos.js - company and application logos in the pages (module-v2b). Usage:
//   node tools/test/check_logos.js [--shots <dir>]
// Puts generated test pictures into the empty brand slots HEADER_LOGO and HEADER_LOGO_DARK and gives two applications of
// the client a logo (the first LIGHT + DARK, the second LIGHT only), signs in as a temporary ZZLG_ user with the roles of
// a demo user, and checks: the portal header logo (alt = company name, width/height reserved), the tiles of the two
// applications show their logo and the others their icon, the portal search shows the logo, light/dark switching
// (the dark picture in dark mode, the white plate without a dark picture), the in-app header, home page, switcher and
// in-app search; axe 0 on the portal and the application home; no JavaScript error. Everything is removed afterwards
// (slots restored exactly, test logo rows deleted, the ZZLG_ user and its rows deleted): compare a counts snapshot.
// A slot or an application that already holds a client logo is never touched (the check is then skipped).
const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const apps = require('./lib/apps');
const brand = require('./lib/brand');

const args = process.argv.slice(2);
const SHOTS = args.includes('--shots') ? args[args.indexOf('--shots') + 1] : null;
const CLIENT = process.env.PTL_CLIENT_PREFIX || 'DCM';
const USER = 'ZZLG_1';
const results = [];

function check(name, ok, detail) {
  results.push({ name, ok });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail && !ok ? ' - ' + String(detail).slice(0, 400) : ''));
}

function baseUrl() {
  let u = process.env.PTL_BASE_URL;
  if (!u) { u = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim(); }
  return u.endsWith('/') ? u : u + '/';
}

async function removeUser() {
  const ids = `(select id from ptl_user where user_name = '${USER}')`;
  await db.run(`delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_user_theme_pref where user_name = '${USER}';\n` +
    `delete from ptl_user_role where user_id in ${ids};\ndelete from ptl_user where user_name = '${USER}';\ncommit;`);
}

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  return r.violations.map((v) => v.id + ':' + v.nodes.length);
}

// facts of the logo pictures matching a selector: loaded, visible, alt, reserved size
function pics(page, selector) {
  return page.$$eval(selector, (list) => list.map((i) => ({
    cls: i.className, alt: i.getAttribute('alt'), loaded: i.complete && i.naturalWidth > 0,
    shown: getComputedStyle(i).display !== 'none' && i.getBoundingClientRect().width > 0,
    sized: i.hasAttribute('width') && i.hasAttribute('height'), plate: getComputedStyle(i).backgroundColor
  })));
}

async function setMode(page, mode) {
  await page.evaluate((m) => document.documentElement.setAttribute('data-ptl-mode', m), mode);
}

async function main() {
  const base = baseUrl();
  const portal = (await apps.aliases()).portal.toLowerCase();
  const company = (await db.scalar(`select param_value from ptl_config_param where param_code = 'COMPANY_NAME';`) || '').trim();
  // the demo user with the most granted, built applications of the client
  const pick = (await db.lines(
    `select u.id || '|' || count(distinct a.app_code) from ptl_user u join ptl_user_role ur on ur.user_id = u.id ` +
    `join ptl_role_app ra on ra.role_id = ur.role_id join ptl_app a on a.id = ra.app_id ` +
    `join apex_applications x on x.alias = upper(a.apex_app_alias) ` +
    `where u.is_active = 'Y' and a.is_active = 'Y' and u.user_name not like 'ZZ%' and a.app_code like '${CLIENT}\\_%' escape '\\' ` +
    `group by u.id order by count(distinct a.app_code) desc fetch first 1 rows only;`))[0];
  if (!pick) { check('a demo user with client applications exists', false); return finish(); }
  const sourceId = Number(pick.split('|')[0]);
  const granted = (await db.lines(
    `select a.app_code || '|' || lower(a.apex_app_alias) || '|' || a.app_name from ptl_app a ` +
    `join apex_applications x on x.alias = upper(a.apex_app_alias) ` +
    `where a.is_active = 'Y' and a.app_code like '${CLIENT}\\_%' escape '\\' and a.id in (select ra.app_id from ptl_role_app ra ` +
    `join ptl_user_role ur on ur.role_id = ra.role_id where ur.user_id = ${sourceId}) order by a.display_seq;`)).map((l) => l.split('|'));
  const candidates = [];
  for (const g of granted) { if (!(await brand.hasAppLogo(g[0]))) { candidates.push(g); } if (candidates.length === 2) { break; } }
  if (candidates.length < 2) { check('two client applications without a logo', false, candidates.length); return finish(); }
  const [appA, appB] = candidates;
  let slotL = null;
  let slotD = null;
  try { slotL = await brand.saveSlot('HEADER_LOGO'); slotD = await brand.saveSlot('HEADER_LOGO_DARK'); } catch (e) {
    console.log('SKIP company logo: ' + e.message);
  }
  const pwFile = path.join(os.homedir(), '.cache', 'ptl-test', 'pw_logos');
  const password = 'Tl' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  let browser = null;
  const cleanup = async () => {
    await brand.removeTestAppLogos([appA[0], appB[0]]).catch((e) => console.log('cleanup app logos: ' + e.message));
    if (slotL) { await brand.restoreSlot(slotL).catch((e) => console.log('cleanup slot: ' + e.message)); }
    if (slotD) { await brand.restoreSlot(slotD).catch((e) => console.log('cleanup slot: ' + e.message)); }
    await removeUser().catch((e) => console.log('cleanup user: ' + e.message));
    try { fs.unlinkSync(pwFile); } catch (e) { /* gone */ }
  };
  for (const sig of ['SIGTERM', 'SIGINT']) { process.on(sig, () => { cleanup().finally(() => process.exit(2)); }); }
  if (SHOTS) { fs.mkdirSync(SHOTS, { recursive: true }); }
  try {
    await removeUser();
    await db.run(`insert into ptl_user (user_name, full_name, designation, unit_name) select '${USER}', u.full_name, ` +
      `u.designation, u.unit_name from ptl_user u where u.id = ${sourceId};\n` +
      `insert into ptl_user_role (user_id, role_id) select c.id, ur.role_id from ptl_user c join ptl_user_role ur ` +
      `on ur.user_id = ${sourceId} where c.user_name = '${USER}';\n` +
      `begin ptl_auth_pkg.set_password(p_username => '${USER}', p_new_password => '${fs.readFileSync(pwFile, 'utf8')}'); end;\n/\n` +
      // a saved menu choice (as check_theme_coverage.js): the application opens without the modal first-visit menu
      // dialog, which would take the focus from the in-app search (the dialog itself is tested by check_menu_shell.js)
      `insert into ptl_user_pref (user_id, app_id, position_code, display_code) select u.id, null, 'TOP', 'ICON_LABEL' ` +
      `from ptl_user u where u.user_name = '${USER}';\n` +
      `update ptl_user set must_change_password = 'N' where user_name = '${USER}';\ncommit;`);
    if (slotL && slotD) {
      await brand.setSlot('HEADER_LOGO', brand.testLogo(false), 'image/png', 'zz-test-logo.png', 160, 40);
      await brand.setSlot('HEADER_LOGO_DARK', brand.testLogo(true), 'image/png', 'zz-test-logo-dark.png', 160, 40);
    }
    await brand.setAppLogo(appA[0], 'LIGHT', brand.testAppLogo(false), 'image/png', 'zz-test-app.png', 64, 64);
    await brand.setAppLogo(appA[0], 'DARK', brand.testAppLogo(true), 'image/png', 'zz-test-app-dark.png', 64, 64);
    await brand.setAppLogo(appB[0], 'LIGHT', brand.testAppLogo(false), 'image/png', 'zz-test-app.png', 64, 64);

    browser = await puppeteer.launch({ executablePath: process.env.PTL_CHROME || '/usr/bin/google-chrome', headless: true,
      args: ['--no-sandbox', '--disable-gpu'] });
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(120000);
    await page.setViewport({ width: 1366, height: 768 });
    const errors = [];
    page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 160)));
    // sign-in page: the company logo in the brand panel
    await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
    if (slotL) {
      const sp = await pics(page, '.lgb img.ptl-logo-l');
      check('sign-in page shows the company logo (loaded, size reserved, alt = company name)',
        sp.length === 1 && sp[0].loaded && sp[0].sized && sp[0].alt === company, JSON.stringify(sp));
    }
    await page.type('input[name="P9999_USERNAME"]', USER);
    await page.type('input[name="P9999_PASSWORD"]', fs.readFileSync(pwFile, 'utf8'));
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const sid = new URL(page.url()).searchParams.get('session');
    check('signs in to the portal', !!sid, page.url());
    // portal header
    if (slotL) {
      await setMode(page, 'light');
      let hp = await pics(page, '.hdr img.ptl-logo-l, .hdr img.ptl-logo-d');
      const light = hp.find((p) => /ptl-logo-l/.test(p.cls));
      const dark = hp.find((p) => /ptl-logo-d/.test(p.cls));
      check('portal header: light logo shown in light mode, alt = company name, size reserved',
        light && light.loaded && light.shown && light.alt === company && light.sized && dark && !dark.shown, JSON.stringify(hp));
      await setMode(page, 'dark');
      await page.evaluate(() => new Promise((r) => setTimeout(r, 800)));
      hp = await pics(page, '.hdr img.ptl-logo-l, .hdr img.ptl-logo-d');
      const l2 = hp.find((p) => /ptl-logo-l/.test(p.cls));
      const d2 = hp.find((p) => /ptl-logo-d/.test(p.cls));
      check('portal header: dark logo shown in dark mode, light one hidden', d2 && d2.shown && d2.loaded && l2 && !l2.shown, JSON.stringify(hp));
      await setMode(page, 'light');
    }
    // tiles
    const tiles = await page.$$eval('.tile[data-app]', (list) => list.map((t) => ({
      app: t.getAttribute('data-app'), logo: !!t.querySelector('.aic.has-logo img'), icon: !!t.querySelector('.aic .fa'),
      loaded: Array.from(t.querySelectorAll('.aic img')).filter((i) => getComputedStyle(i).display !== 'none').every((i) => i.complete && i.naturalWidth > 0),
      alt: (t.querySelector('.aic img') || { getAttribute: () => null }).getAttribute('alt')
    })));
    const tA = tiles.find((t) => t.app === appA[0]);
    const tB = tiles.find((t) => t.app === appB[0]);
    const others = tiles.filter((t) => t.app !== appA[0] && t.app !== appB[0]);
    check(`portal tile of ${appA[0]} shows its logo (decorative alt, loaded)`, tA && tA.logo && !tA.icon && tA.loaded && tA.alt === '', JSON.stringify(tA));
    check(`portal tile of ${appB[0]} shows its logo`, tB && tB.logo && tB.loaded, JSON.stringify(tB));
    check('the other tiles still show their icon', others.length > 0 && others.every((t) => t.icon && !t.logo), JSON.stringify(others.slice(0, 3)));
    await setMode(page, 'dark');
    const plate = await page.$$eval(`.tile[data-app="${appB[0]}"] .aic`, (l) => l.map((e) => getComputedStyle(e).backgroundColor));
    check(`dark mode: ${appB[0]} (no dark logo) stands on a white plate`, plate[0] === 'rgb(255, 255, 255)', plate[0]);
    const darkA = await pics(page, `.tile[data-app="${appA[0]}"] .aic img`);
    check(`dark mode: ${appA[0]} shows its dark logo`, darkA.some((p) => /ptl-logo-d/.test(p.cls) && p.shown) && darkA.every((p) => /ptl-logo-d/.test(p.cls) || !p.shown), JSON.stringify(darkA));
    await setMode(page, 'light');
    let v = await axe(page);
    check('portal with logos: axe 0', v.length === 0, v.join(','));
    if (SHOTS) {
      const tile = await page.$(`.tile[data-app="${appA[0]}"]`);
      if (tile) { await tile.evaluate((e) => e.scrollIntoView({ block: 'center', inline: 'center' })); }
      await page.screenshot({ path: path.join(SHOTS, 'portal-tile-logo-1366.png') });
    }
    // portal search: the logo of the application in the result
    const term = await page.$eval(`.mpb[data-app="${appA[0]}"] .mi span:not(.i):not(.go)`, (e) => e.textContent.trim()).catch(() => null);
    if (term) {
      await page.click('#ptl-search').catch(() => null);
      await page.type('#ptl-search', term.slice(0, 6));
      await page.waitForSelector('#ptl-sres a', { timeout: 5000 }).catch(() => null);
      const res = await page.$$eval('#ptl-sres a', (l) => l.map((a) => ({ cls: a.className, img: !!a.querySelector('.aic img') })));
      check('portal search shows the logo of the application', res.some((r) => r.cls.includes('ptl-app-' + appA[0]) && r.img), JSON.stringify(res.slice(0, 3)));
      await page.keyboard.press('Escape');
    } else {
      check(`portal search: a menu of ${appA[0]} to search for`, false);
    }
    // application home
    await page.goto(base + appA[1] + '/home?session=' + sid, { waitUntil: 'networkidle2' });
    const mark = await pics(page, '.t-Header img.ptl-app-mark');
    check(`${appA[0]} header shows the application logo (decorative alt, size reserved)`,
      mark.some((p) => p.shown && p.loaded && p.alt === '' && p.sized), JSON.stringify(mark));
    const home = await pics(page, 'img.ptl-home-logo');
    check(`${appA[0]} home page heading shows the logo`, home.some((p) => p.shown && p.loaded), JSON.stringify(home));
    const sw = await page.$$eval('#ptl-sw-list img.ptl-amenu-icon', (l) => l.length);
    check('application switcher lists the logos', sw >= 2, sw);
    v = await axe(page);
    check(`${appA[0]} home with logos: axe 0`, v.length === 0, v.join(','));
    if (SHOTS) { await page.screenshot({ path: path.join(SHOTS, 'app-header-logo-1366.png') }); }
    const input = await page.$('.ptl-asearch input');
    const ajax = [];   // the Ajax answers during the in-app search (shown only when the check fails)
    page.on('response', async (r) => {
      if (r.url().includes('ajax') || r.request().method() === 'POST') {
        const body = await r.text().catch(() => '');
        ajax.push(r.status() + ' ' + body.slice(0, 60).replace(/\s+/g, ' '));
      }
    });
    if (input) {
      const mterm = await page.$eval('.ptl-amenu-nav a', (a) => a.textContent.trim()).catch(() => null);
      await input.click();
      await input.type((mterm || appA[2]).slice(0, 5));
      await page.waitForSelector('#ptl-asearch-list li a', { timeout: 5000 }).catch(() => null);
      const sres = await page.$$eval('#ptl-asearch-list li a', (l) => l.map((a) => !!a.querySelector('.ptl-asearch-logo img')));
      const listText = await page.$eval('#ptl-asearch-list', (u) => (u.hidden ? 'hidden: ' : '') + u.textContent.trim().slice(0, 80))
        .catch(() => 'no list');
      const state = await page.evaluate(() => {
        const i = document.querySelector('.ptl-asearch-input');
        const r = i ? i.getBoundingClientRect() : null;
        return { value: i && i.value, focus: (document.activeElement || {}).id || (document.activeElement || {}).tagName,
          box: r && [Math.round(r.x), Math.round(r.y), Math.round(r.width), Math.round(r.height)],
          apex: !!(window.apex && window.apex.server && window.apex.server.process) };
      });
      check('in-app search results show the application logo', sres.length > 0 && sres.some((x) => x),
        JSON.stringify({ term: (mterm || appA[2]).slice(0, 5), hits: sres.slice(0, 4), list: listText, ajax, state }));
    } else {
      console.log('SKIP in-app search: the application menu of this user has no search');
    }
    check('no JavaScript error', errors.length === 0, errors.join(' | '));
  } finally {
    if (browser) { await browser.close(); }
    await cleanup();
  }
  const left = Number(await db.scalar(`select count(*) from ptl_user where user_name like 'ZZLG\\_%' escape '\\';`));
  check('cleanup: no ZZLG_ user left', left === 0, left);
  return finish();
}

function finish() {
  const fail = results.filter((r) => !r.ok).length;
  console.log(`SUMMARY check_logos: ${results.length - fail} PASS, ${fail} FAIL`);
  process.exit(fail ? 1 : 0);
}

main().catch((e) => { console.error('ERROR', e.message); process.exit(1); });
