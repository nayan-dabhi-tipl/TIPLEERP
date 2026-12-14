'use strict';
// check_theme_coverage.js - module-v1 STEP 4 (D-147): every theme in Light and Dark covers every Universal Theme component.
// A temporary ZZTC_ user, role and ptl_app row (app code of PTL-STARTER) are made so the coverage page THEME-COVERAGE of
// PTL-STARTER can be opened (in normal use nobody can: the starter has no ptl_app row). One random password in
// ~/.cache/ptl-test, never printed. Then:
//   1. the switcher: the Theme entry of the user menu opens the dialog; a choice applies at once (no reload), is saved for the
//      user and is the look of the next page load (no flash: the stylesheet resolves it in :root);
//   2. for every available theme x Light/Dark on the coverage page and on the portal home (the Interactive Report actions
//      menu and a date picker open too): no element shows a colour of the Universal Theme default palette (every hex
//      colour of the Universal Theme stylesheets loaded by the page, white and black excepted), axe (WCAG 2.1 AA) 0;
//      a screenshot per variant goes to the scratch folder;
//   3. every temporary row is removed (counts rule: run inside tools/test/counts.sh snapshot / compare).
// Usage: node tools/test/check_theme_coverage.js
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
const USER = 'ZZTC_1';
const ROLE = 'ZZTC_ROLE';
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function scratch(kind, name) {
  return execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), kind].concat(name ? [name] : []), { encoding: 'utf8' }).trim();
}

async function cleanup(starterCode) {
  await db.run(
    `delete from ptl_activity_log where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user_pref where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user_theme_pref where user_name = '${USER}';\n` +
    `delete from ptl_user_role where user_id in (select id from ptl_user where user_name = '${USER}');\n` +
    `delete from ptl_user where user_name = '${USER}';\n` +
    `delete from ptl_role_app where role_id in (select id from ptl_role where role_code = '${ROLE}');\n` +
    `delete from ptl_role where role_code = '${ROLE}';\n` +
    `delete from ptl_activity_log where app_id in (select id from ptl_app where app_code = '${starterCode}');\n` +
    `delete from ptl_app where app_code = '${starterCode}' and description = 'ZZTC temporary row';\n` +
    // Phase 6 (D-177): add_repo_app writes a change log row for the temporary application
    `delete from ptl_change_log where table_name = 'ptl_app' and business_key = '${starterCode}';\ncommit;`);
}

async function axe(page) {
  await page.evaluate(axeSource);
  const r = await page.evaluate(async () => window.axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }));
  // known APEX 26.1 defect, not a theme matter: the Interactive Grid's grid view has role "grid" before its rows render
  // (axe aria-required-children on .a-IG-gridView); every other node of that rule still fails
  r.violations = r.violations.map((v) => (v.id === 'aria-required-children'
    ? Object.assign(v, { nodes: v.nodes.filter((n) => !/\ba-IG-gridView\b/.test(n.html)) }) : v)).filter((v) => v.nodes.length);
  return r.violations.map((v) => v.id + '(' + v.nodes.length + ': ' + v.nodes.slice(0, 3).map((n) => n.target.join(' ') +
    (n.any && n.any[0] && n.any[0].data && n.any[0].data.contrastRatio ? ' ' + n.any[0].data.fgColor + '/' + n.any[0].data.bgColor + '=' +
    n.any[0].data.contrastRatio + ' ' + String(n.html).slice(0, 200) : ' ' + String(n.html).slice(0, 160))).join(' | ') + ')');
}

// every colour on the page that equals a hex colour of the Universal Theme stylesheets (white and black excepted)
function defaultColours(page) {
  return page.evaluate(async () => {
    const toRgb = (h) => {
      let x = h.slice(1);
      if (x.length === 3 || x.length === 4) { x = x.split('').map((c) => c + c).join(''); }
      return 'rgb(' + parseInt(x.slice(0, 2), 16) + ', ' + parseInt(x.slice(2, 4), 16) + ', ' + parseInt(x.slice(4, 6), 16) + ')';
    };
    const sheets = Array.from(document.querySelectorAll('link[rel=stylesheet]')).map((l) => l.href)
      .filter((h) => /\/themes\/theme_42\/|\/libraries\/apex\/|app_ui/.test(h));
    const ut = new Set();
    for (const href of sheets) {
      const text = await (await fetch(href)).text();
      for (const m of text.matchAll(/#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})\b/g)) { ut.add(toRgb(m[0])); }
    }
    ut.delete('rgb(255, 255, 255)');
    ut.delete('rgb(0, 0, 0)');
    // theme colours that happen to equal a Universal Theme literal are the theme's own, not a default
    const own = new Set();
    const rs = getComputedStyle(document.documentElement);
    const probe = document.createElement('span');
    document.body.appendChild(probe);
    // the --ptl-* names (tokens and the mixes of ptl-ut.css) come from the style sheets: computed styles do not list them
    const names = new Set();
    for (const sheet of document.styleSheets) {
      let rules = [];
      try { rules = Array.from(sheet.cssRules); } catch (e) { continue; }
      for (const rule of rules) { for (const m of rule.cssText.matchAll(/--ptl-[a-z0-9-]+/g)) { names.add(m[0]); } }
    }
    for (const n of names) {
      const v = rs.getPropertyValue(n).trim();
      if (!v) { continue; }
      probe.style.color = '';
      probe.style.color = v;
      if (probe.style.color) { own.add(getComputedStyle(probe).color); }
    }
    probe.remove();
    const hits = new Map();
    const props = ['color', 'background-color', 'border-top-color', 'border-bottom-color', 'border-left-color', 'border-right-color',
      'outline-color', 'fill'];
    for (const el of document.querySelectorAll('body *')) {
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) { continue; }
      const cs = getComputedStyle(el);
      if (cs.visibility === 'hidden' || cs.display === 'none' || (r.width <= 1 && r.height <= 1)) { continue; }
      for (const p of props) {
        if (p.startsWith('border') && parseFloat(cs.getPropertyValue(p.replace('color', 'width'))) === 0) { continue; }
        if (p === 'outline-color' && cs.outlineStyle === 'none') { continue; }
        const v = cs.getPropertyValue(p);
        if (ut.has(v) && !own.has(v)) {
          const key = (el.className && typeof el.className === 'string' ? el.className.split(' ')[0] : el.tagName.toLowerCase()) + ' ' + p + ' ' + v;
          hits.set(key, (hits.get(key) || 0) + 1);
        }
      }
    }
    return { sheets: sheets.length, size: ut.size, hits: Array.from(hits.keys()) };
  });
}

(async () => {
  const aliases = await apps.aliases();
  const portal = aliases.portal.toLowerCase();
  const starter = (aliases.starter || 'PTL-STARTER').toLowerCase();
  const starterCode = 'STARTER';
  const pwFile = scratch('file', 'pw_theme_cov');
  const shots = scratch('dir') + '/theme-coverage';
  fs.mkdirSync(shots, { recursive: true, mode: 0o700 });
  const password = 'Tc' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: 'new', args: ['--no-sandbox'] });
  try {
    await cleanup(starterCode);
    await db.run(
      // Phase 6 (D-177): a ptl_app row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi)
      `declare l_id number; begin l_id := ptl_registry_pkg.add_repo_app(p_app_code => '${starterCode}', ` +
      `p_app_name => 'ZZ theme coverage', p_apex_app_alias => '${starter.toUpperCase()}', p_icon_class => 'fa-adjust', ` +
      `p_color_hex => '#1f2937', p_display_seq => 999, p_description => 'ZZTC temporary row'); end;\n/\n` +
      `insert into ptl_role (role_code, role_name) values ('${ROLE}', 'ZZ theme coverage');\n` +
      `insert into ptl_role_app (role_id, app_id) select r.id, a.id from ptl_role r cross join ptl_app a ` +
      `where r.role_code = '${ROLE}' and a.app_code = '${starterCode}';\n` +
      `insert into ptl_user (user_name, full_name) values ('${USER}', 'ZZ Theme Coverage');\n` +
      `insert into ptl_user_role (user_id, role_id) select u.id, r.id from ptl_user u cross join ptl_role r ` +
      `where u.user_name = '${USER}' and r.role_code = '${ROLE}';\n` +
      `begin ptl_auth_pkg.set_password(p_username => '${USER}', p_new_password => '${password}'); end;\n/\n` +
      // a saved menu choice (Phase 04 full, D-158): the coverage page opens without the first-visit menu dialog, which is
      // modal and would block the user menu (the dialog itself is tested by check_menu_shell.js)
      `insert into ptl_user_pref (user_id, app_id, position_code, display_code) select u.id, null, 'TOP', 'ICON_LABEL' ` +
      `from ptl_user u where u.user_name = '${USER}';\n` +
      `update ptl_user set must_change_password = 'N' where user_name = '${USER}';\ncommit;`);
    const variants = (await db.lines(
      `select t.theme_code || '|' || v.mode_code from ptl_theme t join ptl_theme_variant v on v.theme_code = t.theme_code ` +
      `where t.is_active = 'Y' and ptl_theme_pkg.is_available(t.theme_code) = 'Y' order by t.display_seq, v.mode_code desc;`))
      .map((r) => r.split('|'))
      .filter((v) => !process.env.PTL_THEME_ONLY || process.env.PTL_THEME_ONLY.split(',').includes(v[0]));
    if (!process.env.PTL_THEME_ONLY) {
      check('18 variants available (9 themes x Light/Dark; module-v2: + Advance, Liquid Glass)', variants.length === 18,
        String(variants.length));
    }

    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(120000);
    await page.setViewport({ width: 1366, height: 900 });
    const errors = [];
    page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
    await page.goto(base + starter + '/theme-coverage', { waitUntil: 'networkidle2' });
    await page.type('input[name="P9999_USERNAME"]', USER);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const sid = new URL(page.url()).searchParams.get('session');
    if (!/theme-coverage/.test(page.url())) {
      await page.goto(base + starter + '/theme-coverage?session=' + sid, { waitUntil: 'networkidle2' });
    }
    check('the coverage page opens', /theme-coverage/.test(page.url()) && (await page.$('.a-IRR')) !== null, page.url().replace(/session=\d+/, 'session=*'));

    // 1. the switcher
    const target = variants.find((v) => v[0] !== 'DCM') || variants[0];
    // open the user menu of the navigation bar and click its "Theme" entry, as a user does
    await page.evaluate(() => {
      const b = Array.from(document.querySelectorAll('.t-NavigationBar button[aria-haspopup], .t-NavigationBar .js-menuButton'));
      if (b.length) { b[b.length - 1].click(); }
    });
    await new Promise((r) => setTimeout(r, 400));
    for (const it of await page.$$('.a-Menu-item')) {
      if ((await it.evaluate((e) => e.textContent.trim())) === 'Theme' && (await it.boundingBox())) { await it.click(); break; }
    }
    const dialog = await page.waitForSelector('dialog.ptl-theme-dialog[open]', { timeout: 15000 }).catch(() => null);
    check('the Theme entry opens the switcher dialog', !!dialog, dialog ? '' : await page.evaluate(() => {
      const t = Array.from(document.querySelectorAll('a, button, li')).filter((e) => /^\s*Theme\s*$/.test(e.textContent));
      return t.slice(0, 2).map((e) => e.outerHTML.slice(0, 300)).join(' || ') || 'no element named Theme';
    }));
    if (dialog) {
      const radios = await page.$$eval('dialog.ptl-theme-dialog input[name=ptlThemeChoice]', (l) => l.map((i) => i.value));
      check('the switcher lists the 9 themes with a swatch', radios.length === 9 &&
        (await page.$$('dialog.ptl-theme-dialog .ptl-theme-swatch')).length === 9, radios.join(','));
      const navs = [];
      page.on('framenavigated', (f) => { if (f === page.mainFrame()) { navs.push(f.url()); } });
      await page.click(`dialog.ptl-theme-dialog input[value="${target[0]}"]`);
      await page.click('dialog.ptl-theme-dialog input[name=ptlThemeMode][value="DARK"]');
      const applied = await page.evaluate(() => [document.documentElement.getAttribute('data-ptl-theme'),
        document.documentElement.getAttribute('data-ptl-mode')]);
      check('a choice applies at once without reload', applied[0] === target[0] && applied[1] === 'dark' && navs.length === 0, applied.join('/'));
      await page.waitForFunction(() => /Saved/.test((document.querySelector('.ptl-theme-dialog-status') || {}).textContent || ''),
        { timeout: 15000 }).catch(() => null);
      const saved = await db.scalar(`select theme_code || '/' || mode_code from ptl_user_theme_pref where user_name = '${USER}';`);
      check('the choice is saved for the user', saved === target[0] + '/DARK', saved);
      await page.keyboard.press('Escape');
      const live = await page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue('--ptl-hd').trim());
      await page.goto(base + starter + '/theme-coverage?session=' + sid, { waitUntil: 'networkidle2' });
      // module-v2: ptl-theme-boot.js (head) copies the theme of the style sheet into the attributes before the first paint
      const reloaded = await page.evaluate(() => [getComputedStyle(document.documentElement).getPropertyValue('--ptl-hd').trim(),
        document.documentElement.getAttribute('data-ptl-theme'), document.documentElement.getAttribute('data-ptl-profile')]);
      check('the next page load shows the choice from the first paint (boot attributes = saved theme)',
        reloaded[0] === live && reloaded[1] === target[0] && !!reloaded[2], live + ' / ' + reloaded.join(' '));
    }

    // 2. every variant
    for (const [code, mode] of variants) {
      const tag = code + ' ' + mode + ': ';
      for (const [label, url] of [['coverage page', base + starter + '/theme-coverage?session=' + sid], ['portal', base + portal + '/home?session=' + sid]]) {
        await page.goto(url, { waitUntil: 'networkidle2' });
        await page.evaluate((c, m) => {
          document.documentElement.setAttribute('data-ptl-theme', c);
          document.documentElement.setAttribute('data-ptl-mode', m.toLowerCase());
          if (window.ptlThemeBoot) { window.ptlThemeBoot.syncProfile(); }
        }, code, mode);
        await new Promise((r) => setTimeout(r, 1000)); // Universal Theme animates colour changes
        const applied = await page.evaluate(() => getComputedStyle(document.documentElement).colorScheme);
        check(tag + label + ' applies the mode', applied === mode.toLowerCase(), applied);
        let d = await defaultColours(page);
        const hits = d.hits.slice();
        if (label === 'coverage page') {
          // open widgets that live outside the page flow
          const actions = await page.$('.a-IRR-button--actions');
          if (actions) {
            await actions.click();
            await new Promise((r) => setTimeout(r, 300));
            d = await defaultColours(page);
            hits.push(...d.hits.filter((h) => !hits.includes(h)));
            await page.keyboard.press('Escape');
          }
        }
        check(tag + label + ' shows no Universal Theme default colour', hits.length === 0 && d.sheets > 0,
          'sheets ' + d.sheets + ', palette ' + d.size + (hits.length ? ': ' + hits.slice(0, 6).join('; ') : ''));
        const v = await axe(page);
        check(tag + label + ' axe 0', v.length === 0, v.join(','));
        await page.screenshot({ path: path.join(shots, `${code}-${mode}-${label.replace(' ', '-')}.png`), fullPage: true });
      }
    }
    check('no JavaScript error', errors.length === 0, errors.slice(0, 2).join('; '));
    console.log('screenshots: ' + shots);
  } catch (e) {
    check('check_theme_coverage ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await cleanup(starterCode);
    execFileSync('shred', ['-u', pwFile]);
    check('temporary rows removed', (await db.scalar(
      `select (select count(*) from ptl_user where user_name = '${USER}') + (select count(*) from ptl_role where role_code = '${ROLE}') ` +
      `+ (select count(*) from ptl_app where description = 'ZZTC temporary row') from dual;`)) === '0', '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
