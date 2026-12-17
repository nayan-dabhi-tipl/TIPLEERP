'use strict';
// check_menu_shell.js - Phase 04 full (module-v2 PART D): the application menu of the business applications.
// Works on the demo state (no sample user needed): a temporary copy ZZMN_1 of the active user who holds a client access
// role and may use the most applications (same roles, one random password in ~/.cache/ptl-test, never printed). Checks:
//   MN-01..03 first visit: the dialog opens by itself, Esc does not close it, axe 0 with the dialog open, Skip saves the
//             default for all applications and the dialog does not come back;
//   MN-04..06 TOP: a category opens with a click and closes with Esc (focus back), the switcher lists every granted
//             application with the current one marked, the search ("/" focuses it) finds a menu of another application
//             and Enter opens it;
//   MN-07..08 Customize menu from the user menu: LEFT + ICON for this application only (another application keeps the
//             all-applications choice); the breadcrumb of a menu page shows the category;
//   MN-09     Reset menu preferences from the user menu: confirm, every row removed, the first-visit dialog again;
//   MN-10..11 CR-03 deep linking: a menu page URL without a session leads through the sign-in back to that page; an
//             application the user may not use is refused after the sign-in;
//   MN-12     matrix: every theme of the switcher (light, and dark for the design-profile themes) x 3 positions x 3 styles
//             on a menu page: the menu is shown, the Universal Theme navigation is hidden, the menu does not cover the
//             content, the style is applied (icon-only hides the names, label-only hides the icons), no sideways
//             scrolling, axe 0, no JavaScript error. Screenshots go to the scratch folder (--shots <dir>).
// Rows of the copy are removed at the end (counts rule: run inside tools/test/counts.sh snapshot / compare).
// Usage: node tools/test/check_menu_shell.js [--client DCM] [--shots <dir>] [--quick]  (--quick: only DCM and ADVANCE)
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
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8')
  .split('\n')[0]).trim().replace(/\/?$/, '/');
const arg = (name) => (process.argv.includes(name) ? process.argv[process.argv.indexOf(name) + 1] : null);
const CLIENT = (arg('--client') || 'DCM').toUpperCase();
const SHOTS = arg('--shots');
const QUICK = process.argv.includes('--quick');
const COPY = 'ZZMN_1';
let fails = 0;
function check(name, ok, detail) {
  if (!ok) { fails++; }
  console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : ''));
}

function scratchFile(name) {
  return execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), 'file', name], { encoding: 'utf8' }).trim();
}

async function removeCopy() {
  const ids = `(select id from ptl_user where user_name = '${COPY}')`;
  await db.run(`delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_user_theme_pref where user_name = '${COPY}';\ndelete from ptl_user_role where user_id in ${ids};\n` +
    `delete from ptl_user where user_name = '${COPY}';\ncommit;`);
}

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document,
    { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  return r.violations.map((v) => v.id + '(' + v.nodes.length + ')');
}

const prefRows = async (scope) => Number(await db.scalar(`select count(*) from ptl_user_pref p join ptl_user u ` +
  `on u.id = p.user_id where u.user_name = '${COPY}'` + (scope === 'ALL' ? ' and p.app_id is null' : '') +
  (scope === 'APP' ? ' and p.app_id is not null' : '') + ';'));

async function signIn(page, password) {
  await page.type('input[name="P9999_USERNAME"]', COPY);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }),
    page.click('button.t-Button--hot, button[type=submit]')]);
}

async function dialogState(page) {
  return page.evaluate(() => {
    const d = document.getElementById('ptl-mdlg');
    return d ? { open: d.open, first: d.classList.contains('is-first'),
      title: d.querySelector('.ptl-mdlg-title').textContent } : null;
  });
}

async function openUserMenuEntry(page, label) {
  await page.click('.t-NavigationBar-item.has-username button, .t-NavigationBar-item.has-username .t-Button');
  await page.waitForSelector('.a-Menu.is-expanded, .a-Menu:not([style*="display: none"])', { timeout: 5000 })
    .catch(() => null);
  const clicked = await page.evaluate((text) => {
    const item = Array.from(document.querySelectorAll('.a-Menu a, .a-Menu .a-Menu-label'))
      .find((e) => e.textContent.trim() === text);
    if (item) { item.click(); }
    return !!item;
  }, label);
  return clicked;
}

(async () => {
  const portal = (await apps.aliases()).portal.toLowerCase();
  const like = `'${CLIENT}\\_ACCESS\\_%' escape '\\'`;
  const source = await db.scalar(
    `select u.id from ptl_user u join ptl_user_role ur on ur.user_id = u.id join ptl_role r on r.id = ur.role_id ` +
    `left join ptl_role_app ra on ra.role_id = ur.role_id where u.is_active = 'Y' and u.user_name not like 'ZZ%' ` +
    `and exists (select 1 from ptl_user_role x join ptl_role y on y.id = x.role_id where x.user_id = u.id ` +
    `and y.role_code like ${like}) group by u.id order by count(distinct ra.app_id) desc, u.id fetch first 1 row only;`);
  check('a demo user to copy found', !!source, '');
  if (!source) { process.exit(1); }
  await removeCopy();
  const pwFile = scratchFile('pw_menu');
  const password = 'Tp' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64')
    .replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  await db.run(`insert into ptl_user (user_name, full_name, designation, unit_name) select '${COPY}', u.full_name, ` +
    `u.designation, u.unit_name from ptl_user u where u.id = ${Number(source)};\n` +
    `insert into ptl_user_role (user_id, role_id) select c.id, ur.role_id from ptl_user c join ptl_user_role ur ` +
    `on ur.user_id = ${Number(source)} where c.user_name = '${COPY}';\n` +
    `begin ptl_auth_pkg.set_password(p_username => '${COPY}', p_new_password => '${password}'); end;\n/\n` +
    `update ptl_user set must_change_password = 'N' where user_name = '${COPY}';\ncommit;`);
  // granted client applications that are imported, in portal order
  const granted = (await db.lines(
    `select distinct lower(a.apex_app_alias) || '|' || a.app_code || '|' || a.display_seq from ptl_app a ` +
    `join ptl_role_app ra on ra.app_id = a.id join ptl_user_role ur on ur.role_id = ra.role_id ` +
    `join ptl_user u on u.id = ur.user_id join apex_applications x on x.alias = upper(a.apex_app_alias) ` +
    `where u.user_name = '${COPY}' and a.is_active = 'Y' and a.app_code like '${CLIENT}\\_%' escape '\\';`))
    .map((l) => l.split('|')).sort((a, b) => Number(a[2]) - Number(b[2]));
  const notGranted = (await db.lines(
    `select lower(a.apex_app_alias) from ptl_app a join apex_applications x on x.alias = upper(a.apex_app_alias) ` +
    `where a.is_active = 'Y' and a.app_code like '${CLIENT}\\_%' escape '\\' and a.app_code not in (select a2.app_code ` +
    `from ptl_app a2 join ptl_role_app ra on ra.app_id = a2.id join ptl_user_role ur on ur.role_id = ra.role_id ` +
    `join ptl_user u on u.id = ur.user_id where u.user_name = '${COPY}');`));
  check('the copy may use at least two imported applications', granted.length >= 2, granted.length + ' application(s)');
  const [appA, codeA] = granted[0];
  const [appB] = granted[1];
  // the first menu entry of application A: its own page when the application has it, otherwise its Coming soon page
  const menuA = (await db.lines(
    `select coalesce((select lower(p.page_alias) from apex_application_pages p join apex_applications x ` +
    `on x.application_id = p.application_id where x.alias = upper(a.apex_app_alias) ` +
    `and upper(p.page_alias) = upper(m.apex_page_alias)), 'coming-soon?request=' || m.menu_code) || '|' || ` +
    `m.menu_name || '|' || c.category_name from ptl_menu m join ptl_app a on a.id = m.app_id ` +
    `join ptl_menu_category c on c.category_code = m.category_code where a.app_code = '${codeA}' ` +
    `and m.is_active = 'Y' order by c.display_seq, m.display_seq fetch first 1 row only;`))[0];
  const pageA = menuA ? menuA.split('|') : ['home', '', ''];
  // the menu page is opened through the menu's own link (a Coming soon URL carries a session state checksum)
  const openMenuA = async (page, sid) => {
    await page.goto(base + appA + '/home?session=' + sid, { waitUntil: 'networkidle2' });
    const href = await page.evaluate((name) => {
      const a = Array.from(document.querySelectorAll('.ptl-amenu-sub a[href]'))
        .find((e) => e.textContent.trim() === name);
      return a ? a.href : null;
    }, pageA[1]);
    if (href) { await page.goto(href, { waitUntil: 'networkidle2' }); }
  };
  // a menu of application B for the search
  const menuB = (await db.lines(`select m.menu_name from ptl_menu m join ptl_app a on a.id = m.app_id where ` +
    `lower(a.apex_app_alias) = '${appB}' and m.is_active = 'Y' order by m.display_seq fetch first 1 row only;`))[0];

  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true,
    args: ['--no-sandbox', '--disable-gpu'] });
  const errors = [];
  try {
    // ---------------------------------------------------------------- MN-10 CR-03 deep link (fresh browser context)
    let ctx = await browser.createBrowserContext();
    let page = await ctx.newPage();
    page.setDefaultNavigationTimeout(120000);
    await page.setViewport({ width: 1366, height: 768 });
    page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
    await page.goto(base + appA + '/' + pageA[0], { waitUntil: 'networkidle2' });
    const atLogin = !!(await page.$('input[name="P9999_USERNAME"]'));
    await signIn(page, password);
    const landedUrl = new URL(page.url());
    const landed = landedUrl.pathname.toLowerCase() + (landedUrl.searchParams.get('request')
      ? '?request=' + landedUrl.searchParams.get('request') : '');
    check('MN-10 CR-03 a menu page URL without a session leads through the sign-in back to that page',
      atLogin && landed.toLowerCase().endsWith('/' + appA + '/' + pageA[0].toLowerCase()), landed);
    const sid = new URL(page.url()).searchParams.get('session');

    // ---------------------------------------------------------------- MN-01..03 first visit
    await page.goto(base + appA + '/home?session=' + sid, { waitUntil: 'networkidle2' });
    let d = await dialogState(page);
    check('MN-01 first visit: the menu dialog opens by itself', !!d && d.open && d.first, JSON.stringify(d));
    await page.keyboard.press('Escape');
    d = await dialogState(page);
    let v = await axe(page);
    check('MN-02 Esc does not close the first-visit dialog; axe 0 with the dialog open', !!d && d.open && v.length === 0,
      v.join(','));
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('#ptl-mdlg .ptl-mdlg-skip')]);
    d = await dialogState(page);
    check('MN-03 Skip saves the default for all applications and the dialog does not come back',
      !!d && !d.open && (await prefRows('ALL')) === 1 && (await prefRows()) === 1, JSON.stringify(d));

    // ---------------------------------------------------------------- MN-04..06 TOP behaviour
    const pos = await page.evaluate(() => document.querySelector('.ptl-amenu').className);
    const catOk = await page.evaluate(() => {
      const b = document.querySelector('.ptl-amenu-catbtn');
      if (!b) { return 'no category button'; }
      b.click();
      const list = document.getElementById(b.getAttribute('aria-controls'));
      const opened = !list.hidden && b.getAttribute('aria-expanded') === 'true' && list.getBoundingClientRect().height > 0;
      b.focus();
      document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
      return opened && list.hidden && document.activeElement === b ? 'ok' : 'opened=' + opened + ' hidden=' + list.hidden;
    });
    check('MN-04 TOP: a category opens with a click and closes with Esc, focus back on its button',
      /ptl-pos-top/.test(pos) && catOk === 'ok', pos + ' ' + catOk);
    const sw = await page.evaluate(() => {
      document.querySelector('.ptl-sw-btn').click();
      const links = Array.from(document.querySelectorAll('#ptl-sw-list a'));
      return { n: links.length, current: links.filter((a) => a.getAttribute('aria-current') === 'true').length,
        visible: !document.getElementById('ptl-sw-list').hidden };
    });
    check('MN-05 the switcher lists every granted application, the current one marked',
      sw.visible && sw.n >= granted.length && sw.current === 1, JSON.stringify(sw));
    await page.keyboard.press('Escape');
    await page.click('h1');
    await page.keyboard.press('/');
    const focused = await page.evaluate(() => document.activeElement && document.activeElement.id);
    let found = false;
    if (menuB) {
      await page.keyboard.type(menuB.slice(0, Math.min(6, menuB.length)));
      await page.waitForFunction(() => {
        const l = document.getElementById('ptl-asearch-list');
        return l && !l.hidden && l.querySelector('a');
      }, { timeout: 15000 }).catch(() => null);
      found = await page.evaluate((name) => Array.from(document.querySelectorAll('#ptl-asearch-list a b'))
        .some((b) => b.textContent === name), menuB);
      const target = await page.evaluate((name) => {
        const a = Array.from(document.querySelectorAll('#ptl-asearch-list a')).find((x) => x.querySelector('b')
          .textContent === name);
        return a ? a.href : null;
      }, menuB);
      // move to the result and open it with Enter
      const steps = await page.evaluate((name) => Array.from(document.querySelectorAll('#ptl-asearch-list a b'))
        .findIndex((b) => b.textContent === name), menuB);
      for (let i = 0; i <= steps; i++) { await page.keyboard.press('ArrowDown'); }
      await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.keyboard.press('Enter')]);
      found = found && !!target && new URL(page.url()).pathname.toLowerCase().includes('/' + appB + '/');
    }
    check('MN-06 "/" focuses the search; a menu of another application is found and Enter opens it',
      focused === 'ptl-asearch-input' && found, 'focus=' + focused + ' url=' + new URL(page.url()).pathname);

    // ---------------------------------------------------------------- MN-07..08 Customize menu from the user menu
    await page.goto(base + appA + '/home?session=' + sid, { waitUntil: 'networkidle2' });
    const opened = await openUserMenuEntry(page, 'Customize menu');
    await page.waitForFunction(() => document.getElementById('ptl-mdlg').open, { timeout: 5000 }).catch(() => null);
    d = await dialogState(page);
    const cancelVisible = await page.evaluate(() => !document.querySelector('.ptl-mdlg-cancel').hidden);
    await page.click('#ptl-mdlg input[name="ptlMenuPos"][value="LEFT"]');
    await page.click('#ptl-mdlg input[name="ptlMenuDisp"][value="ICON"]');
    await page.evaluate(() => { const c = document.querySelector('#ptl-mdlg input[name="ptlMenuAll"]'); c.checked = false; });
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('#ptl-mdlg .ptl-mdlg-apply')]);
    const clsA = await page.evaluate(() => document.querySelector('.ptl-amenu').className);
    await page.goto(base + appB + '/home?session=' + sid, { waitUntil: 'networkidle2' });
    const clsB = await page.evaluate(() => document.querySelector('.ptl-amenu').className);
    check('MN-07 Customize menu (user menu): LEFT + icon only for this application; another keeps the all-apps choice',
      opened && !!d && d.open && !d.first && cancelVisible && /ptl-pos-left/.test(clsA) && /ptl-disp-icon/.test(clsA)
      && /ptl-pos-top/.test(clsB) && (await prefRows('APP')) === 1, clsA + ' / ' + clsB);
    await openMenuA(page, sid);
    const crumbs = await page.evaluate(() => Array.from(document.querySelectorAll('.ptl-crumbs .t-Breadcrumb-label'))
      .map((e) => e.textContent.trim()));
    check('MN-08 the breadcrumb of a menu page shows Home > Application > Category > Page',
      !menuA || (crumbs.length === 4 && crumbs[2] === pageA[2]), JSON.stringify(crumbs) + ' ' + page.url().replace(/session=\d+/, '')
      + ' h1=' + (await page.evaluate(() => (document.querySelector('h1') || {}).textContent)));

    // ---------------------------------------------------------------- MN-09 Reset menu preferences
    await openUserMenuEntry(page, 'Reset menu preferences');
    await page.waitForSelector('.ui-dialog .js-confirmBtn, .ui-dialog button.ui-button--hot', { timeout: 5000 })
      .catch(() => null);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }).catch(() => null),
      page.click('.ui-dialog .js-confirmBtn, .ui-dialog button.ui-button--hot').catch(() => null)]);
    d = await dialogState(page);
    check('MN-09 Reset menu preferences: every row removed and the first-visit dialog opens again',
      (await prefRows()) === 0 && !!d && d.open && d.first, JSON.stringify(d));

    // ---------------------------------------------------------------- MN-11 an application that is not granted
    if (notGranted.length) {
      await page.goto(base + notGranted[0] + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      const denied = await page.evaluate(() => document.body.innerText.includes('You are not allowed to use this application'));
      check('MN-11 a deep link into an application the user may not use is refused', denied, notGranted[0]);
    } else {
      check('MN-11 a deep link into an application the user may not use is refused (every application granted)', true, '');
    }
    await ctx.close();

    // ---------------------------------------------------------------- MN-12 matrix themes x positions x styles
    ctx = await browser.createBrowserContext();
    page = await ctx.newPage();
    page.setDefaultNavigationTimeout(120000);
    await page.setViewport({ width: 1366, height: 768 });
    page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
    await page.goto(base + appA + '/home', { waitUntil: 'networkidle2' });
    await signIn(page, password);
    const sid2 = new URL(page.url()).searchParams.get('session');
    const allowed = (await db.scalar(`select ptl_config_pkg.get_text('THEME_ALLOWED_CODES') from dual;`) || '')
      .split(',').map((s) => s.trim()).filter((s) => s);
    const themes = (await db.lines(`select t.theme_code || '|' || case when t.design_profile_code is null then 'N' ` +
      `else 'Y' end from ptl_theme t where t.is_active = 'Y' order by t.display_seq;`)).map((l) => l.split('|'))
      .filter((t) => !allowed.length || allowed.includes(t[0])).filter((t) => !QUICK || ['DCM', 'ADVANCE'].includes(t[0]));
    const variants = [];
    themes.forEach(([code, premium]) => {
      variants.push([code, 'LIGHT']);
      if (premium === 'Y') { variants.push([code, 'DARK']); }
    });
    const bad = [];
    let combos = 0;
    for (const [theme, mode] of variants) {
      await db.run(`merge into ptl_user_theme_pref p using (select '${COPY}' u from dual) s on (p.user_name = s.u) ` +
        `when matched then update set p.theme_code = '${theme}', p.mode_code = '${mode}' when not matched then insert ` +
        `(user_name, theme_code, mode_code) values (s.u, '${theme}', '${mode}');\ncommit;`);
      for (const position of ['TOP', 'LEFT', 'RIGHT']) {
        for (const display of ['ICON_LABEL', 'LABEL', 'ICON']) {
          combos++;
          await db.run(`begin ptl_portal_pkg.save_menu_pref(p_user_name => '${COPY}', p_app_code => '${codeA}', ` +
            `p_position_code => '${position}', p_display_code => '${display}', p_apply_to_all => 'Y'); end;\n/\ncommit;`);
          const before = errors.length;
          await openMenuA(page, sid2);
          const g = await page.evaluate(() => {
            const r = (e) => (e ? e.getBoundingClientRect() : null);
            const block = document.querySelector('.ptl-amenu');
            const nav = r(document.querySelector('.ptl-amenu-nav'));
            const utNav = document.querySelector('.t-Body-nav');
            const content = r(document.querySelector('.t-Body-content .t-Region, .t-Body-content .ptl-soon, ' +
              '.t-Body-content h1, .t-Body-content'));
            const texts = Array.from(document.querySelectorAll('.ptl-amenu-list > li > a .ptl-amenu-text, ' +
              '.ptl-amenu-cathead .ptl-amenu-text, .ptl-amenu-catbtn .ptl-amenu-text')).map((e) => r(e).width);
            const icons = Array.from(document.querySelectorAll('.ptl-amenu-list > li > a .ptl-amenu-icon'))
              .map((e) => r(e).width);
            return { cls: block ? block.className : '', nav, content,
              utHidden: !utNav || getComputedStyle(utNav).display === 'none' || r(utNav).width === 0,
              texts, icons, sideways: document.scrollingElement.scrollWidth > window.innerWidth + 1,
              attrs: [document.documentElement.getAttribute('data-ptl-theme'),
                document.documentElement.getAttribute('data-ptl-mode')].join('/') };
          });
          const tag = theme + '/' + mode + ' ' + position + '/' + display;
          const problems = [];
          if (!g.cls.includes('ptl-pos-' + position.toLowerCase())) { problems.push('class ' + g.cls); }
          if (!g.nav || g.nav.width < 40 || g.nav.height < 30) { problems.push('menu not shown'); }
          if (g.nav && position !== 'TOP' && (g.nav.height < 400 || g.nav.top > 140)) {
            problems.push('side column ' + Math.round(g.nav.top) + '/' + Math.round(g.nav.height));
          }
          if (g.nav && position === 'TOP' && g.nav.width < 900) { problems.push('top bar ' + Math.round(g.nav.width)); }
          if (!g.utHidden) { problems.push('UT navigation visible'); }
          if (g.nav && g.content) {
            if (position === 'LEFT' && g.nav.right > g.content.left + 1) { problems.push('covers content (left)'); }
            if (position === 'RIGHT' && g.nav.left < g.content.right - 1) { problems.push('covers content (right)'); }
            if (position === 'TOP' && g.nav.bottom > g.content.top + 1) { problems.push('covers content (top)'); }
          }
          if (display === 'ICON' && g.texts.some((w) => w > 1)) { problems.push('names visible in icon-only'); }
          if (display !== 'ICON' && g.texts.some((w) => w <= 1)) { problems.push('names hidden'); }
          if (display === 'LABEL' && g.icons.some((w) => w > 0)) { problems.push('icons visible in label-only'); }
          if (display !== 'LABEL' && g.icons.some((w) => w === 0)) { problems.push('icons hidden'); }
          if (g.sideways) { problems.push('sideways scrolling'); }
          if (g.attrs !== theme + '/' + mode.toLowerCase()) { problems.push('theme ' + g.attrs); }
          v = await axe(page);
          if (v.length) { problems.push('axe ' + v.join(',')); }
          if (errors.length > before) { problems.push('js ' + errors.slice(before).join(';')); }
          if (SHOTS) {
            fs.mkdirSync(SHOTS, { recursive: true });
            await page.screenshot({ path: path.join(SHOTS, `${theme}-${mode}-${position}-${display}.png`.toLowerCase()) });
          }
          if (problems.length) { bad.push(tag + ': ' + problems.join(', ')); }
        }
      }
    }
    check('MN-12 every position and style works in every theme (' + combos + ' combinations of ' + variants.length
      + ' theme variants)', bad.length === 0, bad.slice(0, 4).join(' | '));
    await ctx.close();
  } catch (e) {
    check('check_menu_shell ran without an exception', false, String(e.stack || e.message).slice(0, 300));
  } finally {
    await browser.close();
    await removeCopy();
    execFileSync('shred', ['-u', pwFile]);
    check('temporary copy removed', (await db.scalar(`select count(*) from ptl_user where user_name = '${COPY}';`))
      === '0', '');
  }
  check('no JavaScript error', errors.length === 0, errors.slice(0, 2).join('; '));
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
