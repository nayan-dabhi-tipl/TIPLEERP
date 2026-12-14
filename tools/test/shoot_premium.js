'use strict';
// shoot_premium.js - headless screenshots of the themes (module-v2 PART B and E). Read-only for the product: it makes one
// temporary user ZZPS_ADMIN (profile and roles copied from DEMO_ADMIN, random password in ~/.cache/ptl-test, never
// printed), a temporary role ZZPS_ROLE and a temporary ptl_app row for the starter's coverage page (a page with every
// report type), sets the user's theme choice in ptl_user_theme_pref (so every page paints the theme from the first byte, as
// for a real user), takes the screenshots and removes every row it made, also after an error.
// Usage: node tools/test/shoot_premium.js --set classic|premium|phone [--out DIR] [--themes A,B]
//   classic  DCM Light and Dark, Midnight Indigo Light: landing, app home, coverage page at 1366x768 (the before/after proof
//            that the classic themes do not change; compare with tools/test/compare_shots.py)
//   premium  Advance and Liquid Glass, Dark and Light, 1366x768 and 1920x1080: sign-in, landing, app home, report page,
//            modal dialog, user menu open, Admin Console theme page
//   phone    every available theme, Dark, 390 x 844: landing
// Each shot also writes <name>.json with the box of the greeting (time of day; masked by compare_shots.py).
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8')
  .split('\n')[0]).trim().replace(/\/?$/, '/');
const USER = 'ZZPS_ADMIN';
const SOURCE = 'DEMO_ADMIN';
const ROLE = 'ZZPS_ROLE';
const STARTER_CODE = 'STARTER';
const MARK = 'ZZPS temporary row';

const args = process.argv.slice(2);
const opt = (name, dflt) => { const i = args.indexOf('--' + name); return i >= 0 ? args[i + 1] : dflt; };
const set = opt('set', 'classic');
const out = path.resolve(opt('out', path.join(__dirname, '..', '..', 'docs', 'phases', 'module-v1', 'premium-themes')));
const onlyThemes = opt('themes', '');
let fails = 0;
function note(ok, text) { if (!ok) { fails++; } console.log((ok ? 'OK   ' : 'FAIL ') + text); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function scratch(kind, name) {
  return execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), kind].concat(name ? [name] : []),
    { encoding: 'utf8' }).trim();
}

async function cleanup() {
  await db.run(
    `delete from ptl_activity_log where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user_pref where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user_theme_pref where user_name = '${USER}';\n` +
    `delete from ptl_user_role where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user where user_name = '${USER}';\n` +
    `delete from ptl_role_app where role_id in (select id from ptl_role where role_code = '${ROLE}');\n` +
    `delete from ptl_role where role_code = '${ROLE}';\n` +
    `delete from ptl_activity_log where app_id in (select id from ptl_app where description = '${MARK}');\n` +
    `delete from ptl_app where app_code = '${STARTER_CODE}' and description = '${MARK}';\n` +
    // Phase 6 (D-177): add_repo_app writes a change log row for the temporary application
    `delete from ptl_change_log where table_name = 'ptl_app' and business_key = '${STARTER_CODE}';\ncommit;`);
}

async function setup(password, starterAlias) {
  await cleanup();
  await db.run(
    `insert into ptl_user (user_name, full_name, email, designation, unit_name)\n` +
    `select '${USER}', 'Asha Verma', null, u.designation, u.unit_name from ptl_user u where u.user_name = '${SOURCE}';\n` +
    `insert into ptl_user_role (user_id, role_id) select nu.id, ur.role_id from ptl_user nu\n` +
    `  join ptl_user su on su.user_name = '${SOURCE}' join ptl_user_role ur on ur.user_id = su.id\n` +
    ` where nu.user_name = '${USER}';\n` +
    // Phase 6 (D-177): a ptl_app row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi)
    `declare l_id number; begin l_id := ptl_registry_pkg.add_repo_app(p_app_code => '${STARTER_CODE}', ` +
    `p_app_name => 'Component gallery', p_apex_app_alias => '${starterAlias.toUpperCase()}', p_icon_class => 'fa-table', ` +
    `p_color_hex => '#1f2937', p_display_seq => 999, p_description => '${MARK}'); end;\n/\n` +
    `insert into ptl_role (role_code, role_name) values ('${ROLE}', 'ZZ screenshots');\n` +
    `insert into ptl_role_app (role_id, app_id) select r.id, a.id from ptl_role r cross join ptl_app a ` +
    `where r.role_code = '${ROLE}' and a.app_code = '${STARTER_CODE}';\n` +
    `insert into ptl_user_role (user_id, role_id) select u.id, r.id from ptl_user u cross join ptl_role r ` +
    `where u.user_name = '${USER}' and r.role_code = '${ROLE}';\n` +
    `begin ptl_auth_pkg.set_password(p_username => '${USER}', p_new_password => '${password}'); end;\n/\n` +
    // a saved menu choice (Phase 04 full): the application pages open without the first-visit dialog
    `insert into ptl_user_pref (user_id, app_id, position_code, display_code) select u.id, null, 'TOP', 'ICON_LABEL' ` +
    `from ptl_user u where u.user_name = '${USER}';\n` +
    `update ptl_user set must_change_password = 'N' where user_name = '${USER}';\ncommit;`);
}

async function setTheme(code, mode) {
  await db.run(
    `merge into ptl_user_theme_pref t using (select '${USER}' u, '${code}' c, '${mode}' m from dual) s\n` +
    `   on (t.user_name = s.u) when matched then update set t.theme_code = s.c, t.mode_code = s.m\n` +
    ` when not matched then insert (user_name, theme_code, mode_code) values (s.u, s.c, s.m);\ncommit;`);
}

async function shot(page, name, extra) {
  fs.mkdirSync(out, { recursive: true });
  await sleep(900); // Universal Theme and the profile animate colour changes
  const meta = await page.evaluate(() => {
    const g = document.querySelector('.greet h1');
    const r = g ? g.getBoundingClientRect() : null;
    const h = document.documentElement;
    return {
      greeting: r ? [Math.floor(r.left), Math.floor(r.top), Math.ceil(r.right), Math.ceil(r.bottom)] : null,
      theme: h.getAttribute('data-ptl-theme'), mode: h.getAttribute('data-ptl-mode'),
      profile: h.getAttribute('data-ptl-profile'), scheme: getComputedStyle(h).colorScheme
    };
  });
  const file = path.join(out, name + '.png');
  await page.screenshot({ path: file, fullPage: false });
  fs.writeFileSync(path.join(out, name + '.json'), JSON.stringify(Object.assign(meta, extra || {}), null, 1));
  console.log('shot ' + path.relative(process.cwd(), file) + ' (' + [meta.theme, meta.mode, meta.profile].join('/') + ')');
}

async function signIn(page, url, password) {
  await page.goto(url, { waitUntil: 'networkidle2' });
  await page.type('input[name="P9999_USERNAME"]', USER);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  return new URL(page.url()).searchParams.get('session');
}

(async () => {
  const aliases = await apps.aliases();
  const portal = aliases.portal.toLowerCase();
  const starter = (aliases.starter || 'PTL-STARTER').toLowerCase();
  const admin = 'ptl-admin';
  const appHome = (await db.scalar(
    `select lower(a.apex_app_alias) from ptl_app a join ptl_role_app ra on ra.app_id = a.id join ptl_user_role ur on ur.role_id = ` +
    `ra.role_id join ptl_user u on u.id = ur.user_id where u.user_name = '${SOURCE}' and a.is_active = 'Y' and ` +
    `a.apex_app_alias like 'DCM-%' order by a.display_seq fetch first 1 row only;`)) || 'dcm-idea';
  const pwFile = scratch('file', 'pw_shoot');
  const password = 'Ps' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: 'new', args: ['--no-sandbox', '--font-render-hinting=none'] });
  const errors = [];
  try {
    await setup(password, starter);
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(120000);
    page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 160)));
    await page.setViewport({ width: 1366, height: 768 });
    const sid = await signIn(page, base + portal + '/home', password);
    note(!!sid, 'signed in as the temporary user');
    const url = (alias, pageAlias) => base + alias + '/' + pageAlias + '?session=' + sid;

    if (set === 'classic') {
      for (const [code, mode] of [['DCM', 'LIGHT'], ['DCM', 'DARK'], ['MIDNIGHT_INDIGO', 'LIGHT']]) {
        await setTheme(code, mode);
        const tag = code.toLowerCase() + '-' + mode.toLowerCase();
        await page.goto(url(portal, 'home'), { waitUntil: 'networkidle2' });
        await shot(page, 'classic-' + tag + '-landing-1366');
        await page.goto(url(appHome, 'home'), { waitUntil: 'networkidle2' });
        await shot(page, 'classic-' + tag + '-app-home-1366');
        await page.goto(url(starter, 'theme-coverage'), { waitUntil: 'networkidle2' });
        await shot(page, 'classic-' + tag + '-report-1366');
      }
    }

    if (set === 'premium') {
      const themes = (onlyThemes || 'ADVANCE,LIQUID_GLASS').split(',');
      for (const code of themes) {
        for (const mode of ['DARK', 'LIGHT']) {
          await setTheme(code, mode);
          for (const [w, h] of [[1366, 768], [1920, 1080]]) {
            await page.setViewport({ width: w, height: h });
            const tag = (code === 'LIQUID_GLASS' ? 'liquid' : code.toLowerCase()) + '-' + mode.toLowerCase();
            const sfx = '-' + w;
            // sign-in page: no user yet, so the company default theme paints first; the switcher's attributes then
            // show the theme exactly as the switcher would (a separate browser context without the session)
            const ctx = await browser.createBrowserContext();
            const anon = await ctx.newPage();
            await anon.setViewport({ width: w, height: h });
            await anon.goto(base + portal + '/login', { waitUntil: 'networkidle2' });
            await anon.evaluate((c, m) => {
              document.documentElement.setAttribute('data-ptl-theme', c);
              document.documentElement.setAttribute('data-ptl-mode', m);
              if (window.ptlThemeBoot) { window.ptlThemeBoot.sync(); }
            }, code, mode.toLowerCase());
            await shot(anon, tag + '-signin' + sfx);
            await ctx.close();
            await page.goto(url(portal, 'home'), { waitUntil: 'networkidle2' });
            await shot(page, tag + '-landing' + sfx);
            await page.goto(url(appHome, 'home'), { waitUntil: 'networkidle2' });
            await shot(page, tag + '-app-home' + sfx);
            // the user menu of the application header
            const opened = await page.evaluate(() => {
              const b = Array.from(document.querySelectorAll('.t-NavigationBar button[aria-haspopup], .t-NavigationBar .js-menuButton'));
              if (b.length) { b[b.length - 1].click(); return true; }
              return false;
            });
            await sleep(400);
            if (opened) { await shot(page, tag + '-user-menu' + sfx); }
            await page.keyboard.press('Escape');
            await page.goto(url(starter, 'theme-coverage'), { waitUntil: 'networkidle2' });
            await shot(page, tag + '-report' + sfx);
            await page.goto(url(admin, 'themes'), { waitUntil: 'networkidle2' });
            await shot(page, tag + '-admin-themes' + sfx);
            // a modal dialog: the edit dialog of the first application in the console list
            await page.goto(url(admin, 'applications'), { waitUntil: 'networkidle2' });
            const link = await page.$('.a-IRR-table a[href*="application"], .a-IRR-table td a');
            if (link) {
              await link.click();
              await page.waitForSelector('.ui-dialog iframe', { timeout: 20000 }).catch(() => null);
              const frame = await (await page.$('.ui-dialog iframe'))?.contentFrame();
              if (frame) { await frame.waitForSelector('body', { timeout: 20000 }).catch(() => null); }
              await sleep(1200);
              await shot(page, tag + '-dialog' + sfx);
            } else {
              note(false, tag + ': no application link for the dialog shot');
            }
          }
        }
      }
    }

    if (set === 'phone') {
      const themes = onlyThemes ? onlyThemes.split(',') : await db.lines(
        `select t.theme_code from ptl_theme t where t.is_active = 'Y' and ptl_theme_pkg.is_available(t.theme_code) = 'Y' ` +
        `order by t.display_seq;`);
      await page.setViewport({ width: 390, height: 844, isMobile: true, hasTouch: true, deviceScaleFactor: 2 });
      for (const code of themes) {
        await setTheme(code, 'DARK');
        await page.goto(url(portal, 'home'), { waitUntil: 'networkidle2' });
        await shot(page, 'phone-' + code.toLowerCase().replace('_', '-') + '-dark-landing-390');
      }
    }
    note(errors.length === 0, 'no JavaScript error' + (errors.length ? ': ' + errors.slice(0, 3).join(' | ') : ''));
  } catch (e) {
    note(false, 'shoot_premium ran without an exception: ' + String(e.message).slice(0, 300));
  } finally {
    await browser.close();
    await cleanup();
    execFileSync('shred', ['-u', pwFile]);
    const left = await db.scalar(
      `select (select count(*) from ptl_user where user_name = '${USER}') + (select count(*) from ptl_role where role_code = '${ROLE}')` +
      ` + (select count(*) from ptl_app where description = '${MARK}') from dual;`);
    note(left === '0', 'temporary rows removed');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all OK'));
  process.exit(fails ? 1 : 0);
})();
