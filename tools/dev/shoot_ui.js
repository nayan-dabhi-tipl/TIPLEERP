'use strict';
// shoot_ui.js - screenshots for the visual self-review of a layout change (Phase 11). Read-only for the product: it opens
// pages and dialogs, it never submits a form except the sign-in of its own temporary user.
//   node tools/dev/shoot_ui.js setup                 makes the temporary user ZZUI_ADMIN (profile and roles of DEMO_ADMIN)
//   node tools/dev/shoot_ui.js shoot [options]       takes the screenshots
//   node tools/dev/shoot_ui.js cleanup               removes the user and every row of it
// Options: --out DIR  --pages a,b (names of PAGES, or "all", "core")  --widths 390,768,1366,1920
//          --themes DCM:light,ADVANCE:dark,APEX:<static id> (an APEX style is saved as the user's choice, a TIPL theme is only
//          set in the browser)  --local 1 (the css and js of core/assets are used instead of the deployed files: preview of a
//          change before the import; --ui 1 also adds ptl-ui.css and ptl-ui.js to pages that do not link them yet)  --full 1 (whole page instead of the window)  --report 1 (prints overflow findings)
//          --html 1 (saves the markup next to the picture)
// The random password of the user lives only in ~/.cache/ptl-test/pw_ui (mode 600) and is never printed.
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const puppeteer = require('../test/node_modules/puppeteer-core');
const db = require('../test/lib/db');

const ROOT = path.join(__dirname, '..', '..');
const USER = 'ZZUI_ADMIN';
const SOURCE = 'DEMO_ADMIN';
const base = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim().replace(/\/?$/, '/');
const pwFile = path.join(os.homedir(), '.cache', 'ptl-test', 'pw_ui');
const argv = process.argv.slice(2);
const opt = (n, d) => { const i = argv.indexOf('--' + n); return i >= 0 ? argv[i + 1] : d; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// name: [application, page alias, action]; action: {dlg: selector} opens a dialog first, {click: selector} a menu
const A = 'ptl-admin', P = 'portal', D = 'dcm-idea';
const editLink = '.a-IRR-table td a';
const PAGES = {
  'portal-home': [P, 'home'],
  'portal-profile': [P, 'home', { click: '#usrbtn, .ptl-usr button, .usr button, header button[aria-haspopup]' }],
  'portal-theme': [P, 'home', { click: '#ptl-hav', then: '[data-ptl-theme-open]' }],
  'app-drawer': [D, 'home', { click: '.ptl-drawer-btn', max: 960 }],
  'adm-drawer': [A, 'users', { click: '#t_Button_navControl', max: 960 }],
  'portal-password': [P, 'change_password'],
  'portal-soon': [P, 'coming-soon'],
  'app-home': [D, 'home'],
  'app-soon': [D, 'coming-soon'],
  'app-password': [D, 'change_password'],
  'adm-home': [A, 'home'],
  'adm-usermenu': [A, 'home', { click: '.t-NavigationBar-item.has-username button, .t-NavigationBar .js-menuButton' }],
  'app-usermenu': [D, 'home', { click: '.t-NavigationBar-item.has-username button, .t-NavigationBar .js-menuButton' }],
  'adm-branding': [A, 'branding'],
  'adm-signin': [A, 'sign-in'],
  'adm-signin-dlg': [A, 'sign-in', { dlg: '.a-CardView-button' }],
  'adm-themes': [A, 'themes'],
  'adm-customizer': [A, 'theme-customizer'],
  'adm-apps': [A, 'applications'],
  'adm-app': [A, 'applications', { go: editLink }],
  'adm-register': [A, 'register-app'],
  'adm-menus': [A, 'menus'],
  'adm-menu-dlg': [A, 'menus', { dlg: editLink }],
  'adm-sync': [A, 'menu-sync'],
  'adm-categories': [A, 'categories'],
  'adm-category-dlg': [A, 'categories', { dlg: editLink }],
  'adm-roles': [A, 'roles'],
  'adm-role-dlg': [A, 'roles', { dlg: editLink }],
  'adm-users': [A, 'users'],
  'adm-user-dlg': [A, 'users', { dlg: editLink }],
  'adm-user-access': [A, 'user-app-access'],
  'adm-app-users': [A, 'users-of-my-app'],
  'adm-app-user-dlg': [A, 'users-of-my-app', { dlg: editLink }],
  'adm-app-settings': [A, 'app-settings'],
  'adm-signin-log': [A, 'signin-log'],
  'adm-params': [A, 'parameters'],
  'adm-param-dlg': [A, 'parameters', { dlg: editLink }],
  'adm-env': [A, 'environment'],
  'adm-env-dlg': [A, 'environment', { dlg: editLink }],
  'adm-health': [A, 'health-check'],
  'adm-features': [A, 'features'],
  'adm-feature-dlg': [A, 'features', { dlg: editLink }],
  'adm-hooks': [A, 'hooks'],
  'adm-hook-dlg': [A, 'hooks', { dlg: editLink }],
  'adm-changelog': [A, 'change-log'],
  'adm-password': [A, 'change_password'],
  'login-portal': [P, 'login', { anon: true }],
  'login-admin': [A, 'login', { anon: true }],
  'login-starter': ['ptl-starter', 'login', { anon: true }],
  'login-app': [D, 'login', { anon: true }],
  'error-page': [P, 'no-such-page', { anon: true }]
};
const CORE = ['portal-home', 'app-home', 'adm-home', 'adm-branding', 'adm-apps', 'adm-app', 'adm-register', 'adm-users', 'adm-user-dlg', 'login-portal'];

async function cleanup() {
  const ids = `(select id from ptl_user where user_name = '${USER}')`;
  await db.run(
    `delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_app_user where user_id in ${ids};\n` +
    `delete from ptl_user_custom_theme where user_name = '${USER}';\ndelete from ptl_user_theme_pref where user_name = '${USER}';\n` +
    `delete from ptl_signin_log where upper(user_name_typed) = '${USER}';\n` +
    `delete from ptl_user_role where user_id in ${ids};\ndelete from ptl_user where user_name = '${USER}';\ncommit;`);
  if (fs.existsSync(pwFile)) { execFileSync('shred', ['-u', pwFile]); }
  console.log('left: ' + await db.scalar(`select (select count(*) from ptl_user where user_name = '${USER}') + ` +
    `(select count(*) from ptl_signin_log where upper(user_name_typed) = '${USER}') + ` +
    `(select count(*) from ptl_user_theme_pref where user_name = '${USER}') from dual;`));
}

async function setup() {
  await cleanup();
  const password = 'Ui' + crypto.randomInt(100000, 999999) + '-' + crypto.randomBytes(12).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  await db.run(
    `insert into ptl_user (user_name, full_name, email, designation, unit_name) select '${USER}', 'Asha Verma', null, ` +
    `u.designation, u.unit_name from ptl_user u where u.user_name = '${SOURCE}';\n` +
    `insert into ptl_user_role (user_id, role_id) select nu.id, ur.role_id from ptl_user nu join ptl_user su on ` +
    `su.user_name = '${SOURCE}' join ptl_user_role ur on ur.user_id = su.id where nu.user_name = '${USER}';\n` +
    `begin ptl_auth_pkg.set_password(p_username => '${USER}', p_new_password => '${password}'); end;\n/\n` +
    `insert into ptl_user_pref (user_id, app_id, position_code, display_code) select u.id, null, 'LEFT', 'ICON_LABEL' ` +
    `from ptl_user u where u.user_name = '${USER}';\n` +
    `update ptl_user set must_change_password = 'N' where user_name = '${USER}';\ncommit;`);
  console.log('temporary user ready');
}

async function saveTheme(apexStyle) {
  await db.run(`delete from ptl_user_theme_pref where user_name = '${USER}';\n` + (apexStyle
    ? `insert into ptl_user_theme_pref (user_name, theme_code, mode_code, apex_style_code) values ('${USER}', 'DCM', 'LIGHT', '${apexStyle}');\n` : '') + 'commit;');
}

// local preview: the deployed ptl css/js are answered from core/assets
function localFile(url) {
  const m = /\/(ptl-[a-z-]+|portal)\.(?:\d+\.\d+\.\d+\.min\.)?(css|js)(\?|$)/.exec(url);
  if (!m) { return null; }
  const f = path.join(ROOT, 'core', 'assets', m[2], m[1] + '.' + m[2]);
  return fs.existsSync(f) && m[1] !== 'ptl-material-color' ? { file: f, type: m[2] === 'css' ? 'text/css' : 'application/javascript' } : null;
}
async function localMode(page) {
  if (opt('local', '0') !== '1') { return; }

  await page.setBypassServiceWorker(true);
  await page.setRequestInterception(true);
  page.on('request', (r) => {
    const l = localFile(r.url());
    if (!l) { return r.continue(); }
    let body = fs.readFileSync(l.file, 'utf8');
    // a page that does not link ptl-ui yet (before the import) gets it with the file it has to stand next to
    if (opt('ui', '0') === '1') {
      const ui = (t) => fs.readFileSync(path.join(ROOT, 'core', 'assets', t, 'ptl-ui.' + t), 'utf8');
      if (l.file.endsWith('ptl-design.css')) { body = ui('css') + body; }
      if (l.file.endsWith('ptl-theme-switcher.js')) { body += '\n;' + ui('js'); }
    }
    // fonts are relative to the deployed file, so they keep working
    return r.respond({ status: 200, contentType: l.type + '; charset=utf-8', headers: { 'Cache-Control': 'no-store' }, body });
  });
}

async function applyTheme(page, theme, mode) {
  for (const f of page.frames()) {
    await f.evaluate((t, m) => {
      const h = document.documentElement;
      h.removeAttribute('data-ptl-src');
      h.setAttribute('data-ptl-theme', t); h.setAttribute('data-ptl-mode', m);
      if (window.ptlThemeBoot) { window.ptlThemeBoot.sync(); }
    }, theme, mode).catch(() => null);
  }
}

// what a person would see as broken: content wider than the window, text cut by its own box
const FINDINGS = () => {
  const out = [];
  const w = document.documentElement.clientWidth;
  if (document.documentElement.scrollWidth > w + 1) { out.push('page scrolls sideways ' + document.documentElement.scrollWidth + '>' + w); }
  const scrollable = (e) => { for (let p = e.parentElement; p; p = p.parentElement) { if (/auto|scroll|hidden/.test(getComputedStyle(p).overflowX)) { return true; } } return false; };
  document.querySelectorAll('body *').forEach((e) => {
    const r = e.getBoundingClientRect();
    if (r.width && r.right > w + 2 && r.left < w && !scrollable(e) && getComputedStyle(e).position !== 'fixed') { out.push('past the edge: ' + e.tagName + '.' + String(e.className).slice(0, 50)); }
  });
  document.querySelectorAll('button, a.t-Button').forEach((b) => {
    if (b.offsetParent && !(b.textContent.trim() || b.getAttribute('aria-label') || b.title || b.getAttribute('aria-labelledby'))) { out.push('no name: ' + b.className.slice(0, 60)); }
  });
  return out.slice(0, 6);
};

async function shoot() {
  const out = path.resolve(opt('out', path.join(os.homedir(), 'ptl-screenshots', 'phase-11', 'tmp')));
  fs.mkdirSync(out, { recursive: true });
  let names = opt('pages', 'core');
  names = names === 'all' ? Object.keys(PAGES) : names === 'core' ? CORE : names.split(',');
  const widths = opt('widths', '1366').split(',').map(Number);
  const themes = opt('themes', 'DCM:light').split(',').map((t) => t.split(':'));
  const portal = (await db.scalar("select lower(param_value) from ptl_config_param where param_code = 'PORTAL_APP_ALIAS';")) || 'ptl-portal';
  const browser = await puppeteer.launch({ executablePath: '/usr/bin/google-chrome', headless: 'new', args: ['--no-sandbox', '--font-render-hinting=none'] });
  try {
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(120000);
    page.on('dialog', (d) => d.accept());
    page.on('pageerror', (e) => console.log('JS ERROR ' + String(e.message).slice(0, 140)));
    await localMode(page);
    await page.setViewport({ width: 1366, height: 768 });
    let sid = '';
    if (names.some((n) => !(PAGES[n][2] || {}).anon)) {
      await page.goto(base + portal + '/home', { waitUntil: 'networkidle2' });
      await page.type('input[name="P9999_USERNAME"]', USER);
      await page.type('input[name="P9999_PASSWORD"]', fs.readFileSync(pwFile, 'utf8'));
      await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
      sid = new URL(page.url()).searchParams.get('session');
      console.log('signed in: ' + (sid ? 'yes' : 'NO'));
    }
    const ctx = await browser.createBrowserContext();
    const anon = await ctx.newPage();
    anon.setDefaultNavigationTimeout(120000);
    await localMode(anon);
    for (const [theme, mode] of themes) {
      const apex = theme === 'APEX';
      if (sid) { await saveTheme(apex ? mode : null); }
      for (const name of names) {
        const [app, alias, act = {}] = PAGES[name];
        if (act.anon && apex) { continue; }
        const pg = act.anon ? anon : page;
        for (const w of widths) {
          if (act.max && w > act.max) { continue; }
          const file = [name, theme.toLowerCase().replace('_', '-'), mode.toLowerCase().replace(/[^a-z0-9]+/g, '-'), w].join('-') + '.png';
          try {
            const phone = w < 700;
            await pg.setViewport({ width: w, height: phone ? 844 : w < 1000 ? 1024 : w > 1500 ? 1080 : 768, isMobile: phone, hasTouch: phone, deviceScaleFactor: phone ? 2 : 1 });
            await pg.goto(base + (app === P ? portal : app) + '/' + alias + (act.anon ? '' : '?session=' + sid), { waitUntil: 'networkidle2' });
            if (act.go) {
              await pg.waitForSelector(act.go, { timeout: 15000 });
              await Promise.all([pg.waitForNavigation({ waitUntil: 'networkidle2' }), pg.evaluate((s) => document.querySelector(s).click(), act.go)]);
            }
            if (!apex) { await applyTheme(pg, theme, mode); }
            let target = pg;
            if (act.dlg) {
              await pg.waitForSelector(act.dlg, { timeout: 15000 });
              await pg.evaluate((s) => document.querySelector(s).click(), act.dlg);
              const h = await pg.waitForSelector('.ui-dialog iframe', { timeout: 20000 });
              const fr = await h.contentFrame();
              await fr.waitForSelector('#wwvFlowForm', { timeout: 20000 });
              await sleep(1200);
              if (!apex) { await applyTheme(pg, theme, mode); }
              target = fr;
            }
            if (act.click) {
              await pg.evaluate((s) => { const b = Array.from(document.querySelectorAll(s)).filter((e) => e.offsetParent); if (b.length) { b[b.length - 1].click(); } }, act.click);
            }
            if (act.then) {
              await sleep(500);
              await pg.evaluate((s) => { const b = document.querySelector(s); if (b) { b.click(); } }, act.then);
            }
            if (opt('pre', '')) { await pg.evaluate(opt('pre', '')); }
            await sleep(700);
            await pg.screenshot({ path: path.join(out, file), fullPage: opt('full', '0') === '1' && !act.dlg });
            if (opt('html', '0') === '1') { fs.writeFileSync(path.join(out, file + '.html'), await target.evaluate(() => document.documentElement.outerHTML)); }
            const f = opt('report', '0') === '1' ? await target.evaluate(FINDINGS) : [];
            if (opt('eval', '')) { console.log(JSON.stringify(await target.evaluate(opt('eval', '')), null, 1)); }
            console.log('shot ' + file + (f.length ? '\n   ! ' + f.join('\n   ! ') : ''));
          } catch (e) { console.log('FAILED ' + file + ' ' + String(e.message).slice(0, 160)); }
        }
      }
    }
    if (sid) { await saveTheme(null); }
  } finally { await browser.close(); }
}

({ setup, cleanup, shoot }[argv[0]] || (() => { console.log('usage: setup | shoot | cleanup'); return Promise.resolve(); }))()
  .catch((e) => { console.error(e.message); process.exit(1); });
