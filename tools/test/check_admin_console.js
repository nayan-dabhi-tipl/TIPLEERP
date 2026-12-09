'use strict';
// check_admin_console.js - smoke test of the Admin Console PTL-ADMIN (module-v1 STEP 5). Two temporary users are made:
// ZZAC_1 holds the ERP administrator role, ZZAC_2 holds no role (one random password in ~/.cache/ptl-test, never
// printed). Checks:
//   - the portal shows the Admin Console tile to the administrator and not to the other user;
//   - every console page (normal and dialog, opened in create mode) loads with one h1 or a dialog title, no APEX error,
//     no Content-Security-Policy violation, no JavaScript error and axe 0 (WCAG 2.1 A/AA);
//   - the user without the administrator role is refused.
// Rows of the copies are removed at the end (counts rule: run inside tools/test/counts.sh snapshot / compare).
//   - with --crud (STEP 6): an application without an APEX application, a menu and a user are created through the console
//     dialogs (codes ZZAC_...), the change log has the three creations, the portal sends the new tile and menu to its
//     Coming soon page; then all their rows are removed.
// Usage: node tools/test/check_admin_console.js [--width 360] [--crud] [--debug]
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const WIDTH = process.argv.includes('--width') ? Number(process.argv[process.argv.indexOf('--width') + 1]) : 1366;
const ADMIN_ROLE = 'ERP_ADMIN';
const CONSOLE = 'ptl-admin';
const DENIED = 'You are not allowed to use this application';
const PAGES = ['home', 'branding', 'themes', 'theme-customizer', 'applications', 'application', 'menus', 'menu', 'menu-sync',
  'categories', 'category', 'roles', 'role', 'users', 'user', 'parameters', 'parameter', 'features', 'feature', 'hooks',
  'hook', 'change-log'];
// dialog pages are opened through a link on their list page (page access protection needs the checksum)
const DIALOG_PARENT = { application: 'applications', menu: 'menus', category: 'categories', role: 'roles', user: 'users',
  parameter: 'parameters', feature: 'features', hook: 'hooks' };
const DEBUG = process.argv.includes('--debug');
const CRUD = process.argv.includes('--crud') || process.argv.includes('--crud-only');
const CRUD_ONLY = process.argv.includes('--crud-only');   // debugging: skip the page loop
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function scratchFile(name) {
  return execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), 'file', name], { encoding: 'utf8' }).trim();
}

// rows made through the console by --crud (codes ZZAC_..., aliases ZZAC-...) and their change log rows
async function removeConsoleRows() {
  await db.run(`delete from ptl_change_log where business_key like 'ZZAC%' or changed_by like 'ZZAC%';\n` +
    `delete from ptl_role_app where role_id in (select id from ptl_role where role_code like 'ZZAC%') ` +
    `or app_id in (select id from ptl_app where app_code like 'ZZAC%');\n` +
    `delete from ptl_user_role where role_id in (select id from ptl_role where role_code like 'ZZAC%') ` +
    `or user_id in (select id from ptl_user where user_name like 'ZZAC\\_U%' escape '\\');\n` +
    `delete from ptl_user_pref where app_id in (select id from ptl_app where app_code like 'ZZAC%');\n` +
    `delete from ptl_activity_log where app_id in (select id from ptl_app where app_code like 'ZZAC%');\n` +
    `delete from ptl_menu where menu_code like 'ZZAC%';\ndelete from ptl_app where app_code like 'ZZAC%';\n` +
    `delete from ptl_role where role_code like 'ZZAC%';\n` +
    `delete from ptl_user where user_name like 'ZZAC\\_U%' escape '\\';\ncommit;`);
}

// opens the dialog of the "Add ..." button of a list page, sets the items, presses Save and waits until the dialog closed
async function createInDialog(page, listUrl, addLabel, dialogAlias, values) {
  await page.goto(listUrl, { waitUntil: 'networkidle2' });
  const buttons = await page.$$('button');
  for (const b of buttons) {
    if ((await b.evaluate((e) => e.textContent.trim())) === addLabel) { await b.click(); break; }
  }
  const sel = 'iframe[src*="/' + CONSOLE + '/' + dialogAlias + '"]';
  const handle = await page.waitForSelector(sel, { timeout: 30000 });
  const frame = await handle.contentFrame();
  // wait until the dialog page is fully initialised (items and their widgets), otherwise a value or the click can be lost
  await frame.waitForFunction((v) => window.apex && apex.item && document.readyState === 'complete'
    && apex.jQuery && apex.jQuery.isReady && Object.keys(v).every((k) => apex.item(k).node), { timeout: 30000 }, values);
  await new Promise((r) => setTimeout(r, 1000));
  await frame.evaluate((v) => { Object.keys(v).forEach((k) => apex.item(k).setValue(v[k])); }, values);
  const save = () => frame.evaluate(() => Array.from(document.querySelectorAll('button'))
    .find((b) => b.textContent.trim() === 'Save').click()).catch(() => null);
  const gone = (t) => page.waitForFunction((s2) => !document.querySelector(s2), { timeout: t }, sel).then(() => true).catch(() => false);
  await save();
  let closed = await gone(20000);
  if (!closed) { await save(); closed = await gone(20000); }   // one retry: a click before the page was ready is lost
  // when the dialog stays open, report its error messages (page notification and inline item errors)
  const message = closed ? '' : await frame.evaluate(() => Array.from(document.querySelectorAll(
    '#APEX_ERROR_MESSAGE, .t-Alert--danger, .a-Form-error, .t-Form-error, .apex-page-error'))
    .map((e) => e.innerText.replace(/\s+/g, ' ').trim()).filter((t) => t).join(' | ').slice(0, 400)).catch(() => '');
  if (!closed && DEBUG) {
    const items = await frame.evaluate((v) => Object.keys(v).map((k) => k + '=' + apex.item(k).getValue()).join(' '), values)
      .catch((e) => String(e));
    console.log('DEBUG ' + dialogAlias + ': ' + items);
    await handle.screenshot({ path: '/tmp/claude-1000/s/194769956270/scratchpad/dialog-' + dialogAlias + '.png' }).catch(() => null);
  }
  return { closed, message };
}

async function removeCopies() {
  const ids = "(select id from ptl_user where user_name like 'ZZAC\\_%' escape '\\')";
  await db.run(`delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_user_theme_pref where user_name like 'ZZAC\\_%' escape '\\';\n` +
    `delete from ptl_user_role where user_id in ${ids};\ndelete from ptl_user where user_name like 'ZZAC\\_%' escape '\\';\ncommit;`);
}

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  return r.violations.map((v) => v.id + '(' + v.nodes.length + (DEBUG ? ' ' + v.nodes.slice(0, 2).map((n) => n.target.join(' ') + ' ' + n.html.slice(0, 160)).join(' | ') : '') + ')');
}

async function signIn(browser, user, password, portal) {
  const ctx = await browser.createBrowserContext();
  const page = await ctx.newPage();
  page.setDefaultNavigationTimeout(120000);
  await page.setViewport({ width: WIDTH, height: 800 });
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
  // a browser dialog (for example "leave page with unsaved changes") is accepted and reported
  page.on('dialog', async (d) => { errors.push('dialog: ' + d.type() + ' ' + d.message().slice(0, 80) + ' at ' + page.url().split('?')[0]); await d.accept(); });
  page.on('console', (m) => { if (/Content.Security.Policy/i.test(m.text())) { errors.push('CSP: ' + m.text().slice(0, 120)); } });
  await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
  await page.type('input[name="P9999_USERNAME"]', user);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  return { ctx, page, errors, sid: new URL(page.url()).searchParams.get('session') };
}

(async () => {
  const portal = (await apps.aliases()).portal.toLowerCase();
  await removeCopies();
  const pwFile = scratchFile('pw_admin');
  const password = 'Tp' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  for (const [u, role] of [['ZZAC_1', ADMIN_ROLE], ['ZZAC_2', null]]) {
    await db.run(`insert into ptl_user (user_name, full_name) values ('${u}', 'Test ${u}');\n` +
      (role ? `insert into ptl_user_role (user_id, role_id) select u.id, r.id from ptl_user u cross join ptl_role r ` +
        `where u.user_name = '${u}' and r.role_code = '${role}';\n` : '') +
      `begin ptl_auth_pkg.set_password(p_username => '${u}', p_new_password => '${password}'); end;\n/\n` +
      `update ptl_user set must_change_password = 'N' where user_name = '${u}';\ncommit;`);
  }
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    // administrator
    const a = await signIn(browser, 'ZZAC_1', password, portal);
    check('administrator signs in to the portal', !!a.sid, '');
    const tile = await a.page.evaluate((c) => Array.from(document.querySelectorAll('a[href]'))
      .some((e) => new RegExp('/r/[^/]+/' + c + '/', 'i').test(e.href)), CONSOLE);
    check('portal shows the Admin Console tile to the administrator', tile, '');
    for (const alias of (CRUD_ONLY ? [] : PAGES)) {
      let url = base + CONSOLE + '/' + alias + '?session=' + a.sid;
      if (DIALOG_PARENT[alias]) {
        await a.page.goto(base + CONSOLE + '/' + DIALOG_PARENT[alias] + '?session=' + a.sid, { waitUntil: 'networkidle2' });
        if (await a.page.$('select#P40_APP')) {
          // the menus page lists the menus of one application: choose the first one and press Show
          const v1 = await a.page.$eval('select#P40_APP', (e) => (Array.from(e.options).find((o) => o.value) || {}).value);
          await a.page.select('select#P40_APP', v1);
          await Promise.all([a.page.waitForNavigation({ waitUntil: 'networkidle2', timeout: 30000 }).catch(() => null), a.page.evaluate(() => Array.from(document.querySelectorAll('button'))
            .find((b) => b.textContent.trim() === 'Show').click())]);
          await a.page.waitForFunction(() => /a-dialog-open/.test(document.body.innerHTML), { timeout: 30000 }).catch(() => null);
          if (DEBUG) { console.log('--- menus filter: ' + v1 + ' ' + a.page.url().replace(/session=\d+/, 's') + ' ' + (await a.page.evaluate(() => document.body.innerText.replace(/\s+/g, ' ').slice(-500)))); }
        }
        // a link of the report (a-dialog-open action), else the dialog opened by the Add button (iframe src)
        const html = decodeURIComponent((await a.page.content()).replace(/&amp;/g, '&').replace(/\\u0026/g, '&')
          .replace(/\\u002[fF]/g, '/'));
        const m = html.match(new RegExp('/' + CONSOLE + '/' + alias + '\\?[^\'"\\\\ <>]*?dialogCs=[^\'"\\\\ <>&]+', 'i'));
        if (m) {
          url = base.replace(/\/$/, '') + m[0].replace(/^.*?(\/ptl-admin\/)/i, '$1');
        } else {
          const add = await a.page.$$('button');
          let src = null;
          for (const btn of add) {
            if (/^\s*(Add|Register) /.test(await btn.evaluate((e) => e.textContent))) {
              await btn.click();
              await a.page.waitForSelector('iframe[src*="/' + CONSOLE + '/' + alias + '"]', { timeout: 20000 }).catch(() => null);
              src = await a.page.evaluate((s2) => { const f = document.querySelector(s2); return f ? f.src : null; },
                'iframe[src*="/' + CONSOLE + '/' + alias + '"]');
              break;
            }
          }
          if (!src) { check('console dialog ' + alias + ' can be opened from page ' + DIALOG_PARENT[alias], false, ''); continue; }
          url = src;
        }
      }
      a.errors.length = 0;
      await a.page.goto(url, { waitUntil: 'networkidle2' });
      const f = await a.page.evaluate((t) => ({
        h1: Array.from(document.querySelectorAll('h1:not(.u-vh), .t-Dialog-page h2')).map((e) => e.textContent.trim()).filter((x) => x),
        denied: document.body.innerText.includes(t),
        apexError: !!document.querySelector('.t-Alert--danger .t-Alert-body, #t_Alert_Notification .htmldbStdErr, .a-Notification--error')
          || /Error processing|cannot be rendered|Bad Request/i.test(document.body.innerText),
        login: !!document.querySelector('input[name="P9999_USERNAME"]'),
        fields: document.querySelectorAll('.t-Form-fieldContainer').length
      }), DENIED);
      const v = await axe(a.page);
      if (DEBUG) {
        console.log('--- ' + alias + ': ' + JSON.stringify(await a.page.evaluate(() => ({
          heads: Array.from(document.querySelectorAll('h1,h2')).slice(0, 4).map((e) => e.tagName + ':' + e.className + ':' + e.textContent.trim().slice(0, 30)),
          alert: Array.from(document.querySelectorAll('.t-Alert--danger, .a-Notification--error, .htmldbStdErr')).map((e) => e.outerHTML.slice(0, 200)),
          links: Array.from(document.querySelectorAll('a[href]')).map((e) => e.getAttribute('href')).filter((h) => /ptl-admin/i.test(h) && !/session=\d+$/.test(h)).slice(0, 2),
          axe: [],
          lab: Array.from(document.querySelectorAll('input,select,textarea')).filter((e) => e.type !== 'hidden' && !e.labels?.length && !e.getAttribute('aria-label')).map((e) => e.id).slice(0, 4)
        }))));
      }
      // a dialog shows its title in the parent page: there the check is one form field or more
      const heading = DIALOG_PARENT[alias] ? f.fields > 0 : f.h1.length >= 1;
      const ok = !f.denied && !f.apexError && !f.login && heading && v.length === 0 && a.errors.length === 0;
      check('console page ' + alias + ' loads clean (h1 or dialog form, no error, CSP, JS, axe 0)', ok,
        ok ? '' : JSON.stringify({ h1: f.h1, denied: f.denied, err: f.apexError, login: f.login, axe: v, js: a.errors.slice(0, 2) }));
    }
    if (CRUD) {
      // STEP 6: a test application (no APEX application yet), a menu and a user, made through the console
      await removeConsoleRows();
      const r1 = await createInDialog(a.page, base + CONSOLE + '/applications?session=' + a.sid, 'Add application', 'application',
        { P31_APP_CODE: 'ZZAC_APP', P31_APP_NAME: 'ZZAC test application', P31_APEX_APP_ALIAS: 'ZZAC-APP',
          P31_HOME_PAGE_ALIAS: 'HOME', P31_ICON_CLASS: 'fa-cube', P31_COLOR_HEX: '#000000', P31_DISPLAY_SEQ: '990', P31_IS_ACTIVE: 'Y' });
      const app = await db.scalar("select count(*) from ptl_app where app_code = 'ZZAC_APP' and apex_app_alias = 'ZZAC-APP';");
      check('console creates an application without an APEX application (ZZAC_APP)', r1.closed && app === '1', r1.message);
      const cat = await db.scalar('select min(category_code) keep (dense_rank first order by display_seq) from ptl_menu_category;');
      await a.page.goto(base + CONSOLE + '/menus?session=' + a.sid, { waitUntil: 'networkidle2' });
      await a.page.select('select#P40_APP', 'ZZAC_APP');
      await Promise.all([a.page.waitForNavigation({ waitUntil: 'networkidle2', timeout: 30000 }).catch(() => null),
        a.page.evaluate(() => Array.from(document.querySelectorAll('button')).find((b) => b.textContent.trim() === 'Show').click())]);
      const r2 = await createInDialog(a.page, a.page.url(), 'Add menu', 'menu',
        { P41_MENU_CODE: 'ZZAC_MENU', P41_MENU_NAME: 'ZZAC test menu', P41_CATEGORY_CODE: cat, P41_APEX_PAGE_ALIAS: 'ZZAC-PAGE',
          P41_ICON_CLASS: 'fa-file', P41_DISPLAY_SEQ: '10', P41_IS_ACTIVE: 'Y' });
      const menu = await db.scalar("select count(*) from ptl_menu m join ptl_app a on a.id = m.app_id " +
        "where m.menu_code = 'ZZAC_MENU' and a.app_code = 'ZZAC_APP';");
      check('console creates a menu linked to a page that is not built yet (ZZAC_MENU)', r2.closed && menu === '1', r2.message);
      const r3 = await createInDialog(a.page, base + CONSOLE + '/users?session=' + a.sid, 'Add user', 'user',
        { P71_USER_NAME: 'ZZAC_U1', P71_FULL_NAME: 'ZZAC test user', P71_IS_ACTIVE: 'Y' });
      const usr = await db.scalar("select count(*) from ptl_user where user_name = 'ZZAC_U1' and password_hash is null;");
      check('console creates a user (ZZAC_U1, no password)', r3.closed && usr === '1', r3.message);
      const logged = await db.scalar("select count(distinct table_name) from ptl_change_log where business_key in " +
        "('ZZAC_APP', 'ZZAC_APP/ZZAC_MENU', 'ZZAC_U1') and changed_by = 'ZZAC_1' and action_code = 'CREATE';");
      check('the three creations are in the change log by the administrator', logged === '3', logged);
      // the new application's tile and menu open the portal's Coming soon page (grant it to the administrator copy)
      await db.run("insert into ptl_role (role_code, role_name) values ('ZZAC_ROLE', 'ZZAC test role');\n" +
        "insert into ptl_role_app (role_id, app_id) select r.id, a.id from ptl_role r cross join ptl_app a " +
        "where r.role_code = 'ZZAC_ROLE' and a.app_code = 'ZZAC_APP';\n" +
        "insert into ptl_user_role (user_id, role_id) select u.id, r.id from ptl_user u cross join ptl_role r " +
        "where u.user_name = 'ZZAC_1' and r.role_code = 'ZZAC_ROLE';\ncommit;");
      await a.page.goto(base + portal + '/home?session=' + a.sid, { waitUntil: 'networkidle2' });
      const soonUrls = await a.page.evaluate(() => Array.from(document.querySelectorAll('a[href*="coming-soon"]'))
        .map((e) => e.href).filter((h) => /request=ZZAC-APP/i.test(h)));
      check('portal links the new application and its menu to the portal Coming soon page', soonUrls.length >= 2, String(soonUrls.length));
      if (soonUrls.length) {
        await a.page.goto(soonUrls.find((h) => /ZZAC_MENU/.test(h)) || soonUrls[0], { waitUntil: 'networkidle2' });
        const h1 = await a.page.evaluate(() => Array.from(document.querySelectorAll('h1')).map((e) => e.textContent.trim()));
        const v = await axe(a.page);
        check('Coming soon page shows the menu name as its only h1, axe 0', h1.length === 1 && h1[0] === 'ZZAC test menu'
          && v.length === 0, JSON.stringify(h1) + ' ' + v.join(','));
      }
      await removeConsoleRows();
      check('console test rows removed', (await db.scalar("select count(*) from ptl_app where app_code like 'ZZAC%';")) === '0', '');
    }
    await a.ctx.close();
    // user without the administrator role
    const b = await signIn(browser, 'ZZAC_2', password, portal);
    const tile2 = await b.page.evaluate((c) => Array.from(document.querySelectorAll('a[href]'))
      .some((e) => new RegExp('/r/[^/]+/' + c + '/', 'i').test(e.href)), CONSOLE);
    check('portal hides the Admin Console tile from a user without the administrator role', !tile2, '');
    await b.page.goto(base + CONSOLE + '/home?session=' + b.sid, { waitUntil: 'networkidle2' });
    const denied = await b.page.evaluate((t) => document.body.innerText.includes(t) ||
      /not authori[sz]ed|access denied/i.test(document.body.innerText), DENIED);
    check('the console refuses a user without the administrator role', denied, '');
    await b.ctx.close();
  } catch (e) {
    check('check_admin_console ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    if (CRUD) { await removeConsoleRows(); }
    await removeCopies();
    execFileSync('shred', ['-u', pwFile]);
    check('temporary users removed', (await db.scalar("select count(*) from ptl_user where user_name like 'ZZAC\\_%' escape '\\';")) === '0', '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
