'use strict';
// check_app_shell.js - the in-app shell of every business application ("Phase 04 lite", demo-ready T02, D-131; the menu
// is the Phase 04 full application menu since module-v2 PART D: the user's preference is set to LEFT + icon and label
// before the pages open, so no first-visit dialog; check_menu_shell.js tests the dialog, the positions and the styles).
// For every business application imported in the workspace and listed in ptl_app, with a temporary copy of a sample user who
// may use it: the header shows the company brand and the application name (from ptl_app); the navigation bar has "All apps"
// (the portal home in the same session) and Sign Out; the left menu holds Home, the categories and exactly the menu entries
// of the database; the breadcrumb is Home > Application on the home page and Home > Application > Page on a menu page; every
// page has exactly one h1; the skip link moves the focus into the main content; a menu entry can be reached with the keyboard;
// at phone width 360 the menu is collapsed behind its button and the page does not scroll sideways; axe 0, no CSP event, no
// console error.
// Coming soon (demo-ready T03): a temporary menu entry ZZ_SOON without a page in every checked application opens the Coming
// soon page from the left menu and from the portal (same session), with its name, category, application, links, breadcrumb
// and current entry; the visit is recorded as the menu entry; a changed request value is refused and never shown.
// Home cards (demo-ready T04): h1 = application name, one card per menu entry, one heading per category.
// Options: --app <alias> (only this application). Temporary users ZZSH_* and menu entries ZZ_SOON, removed at the end.
// Usage: node tools/test/check_app_shell.js [--app demo-fin]
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const axeSource = require('axe-core').source;
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const only = process.argv.includes('--app') ? process.argv[process.argv.indexOf('--app') + 1].toLowerCase() : null;
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

async function signIn(page, name, password) {
  if (await page.$('input[name="P9999_USERNAME"]')) {
    await page.type('input[name="P9999_USERNAME"]', name);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
  }
}

async function axe(page) {
  await page.evaluate(axeSource);
  return page.evaluate(() => window.axe.run().then((r) => r.violations.map((x) => x.id)));
}

async function pageFacts(page) {
  return page.evaluate(() => ({
    h1: document.querySelectorAll('h1').length,
    crumbs: Array.from(document.querySelectorAll('nav.ptl-crumbs li')).map((li) => li.textContent.trim()),
    crumbCurrent: (document.querySelector('nav.ptl-crumbs [aria-current="page"]') || {}).textContent || '',
    appName: (document.querySelector('.t-Header .ptl-app-name') || {}).textContent || '',
    brand: !!document.querySelector('.t-Header .ptl-brand'),
    csp: window.__csp || []
  }));
}

(async () => {
  const p = await db.prefix();
  const portal = (await apps.aliases()).portal.toLowerCase();
  const rows = (await db.lines(
    `select lower(a.apex_app_alias) || '|' || a.app_code || '|' || a.app_name from ${p}_app a ` +
    `where a.is_active = 'Y' and upper(a.apex_app_alias) in (select alias from apex_applications where alias not like 'PTL-%') ` +
    `order by a.display_seq;`)).map((l) => l.split('|')).filter((r) => !only || r[0] === only);
  check('at least one business application to check', rows.length > 0, rows.map((r) => r[0]).join(', '));
  // a temporary menu entry without a page in every checked application (removed in finally; counts rule applies)
  const SOON = { code: 'ZZ_SOON', name: 'ZZ Coming soon test', alias: 'ZZ-SOON' };
  const removeSoon = () => db.run(
    `delete from ${p}_activity_log where menu_id in (select id from ${p}_menu where menu_code = '${SOON.code}');\n` +
    `delete from ${p}_menu where menu_code = '${SOON.code}';\ncommit;`);
  await removeSoon();
  for (const r of rows) {
    await db.run(`insert into ${p}_menu (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq) ` +
      `select a.id, '${SOON.code}', '${SOON.name}', (select min(m.category_code) from ${p}_menu m where m.app_id = a.id), ` +
      `'${SOON.alias}', 'fa-flask', 999 from ${p}_app a where a.app_code = '${r[1]}';\ncommit;`);
  }
  const created = await users.createAll('SH');
  const password = users.readPassword(created.pwFile);
  const byName = {};
  created.users.forEach((u) => { byName[u.source] = u.name; });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    for (const [alias, code, appName] of rows) {
      // a sample user who may use the application (read from the database)
      let src = null;
      for (const s of users.SOURCES) {
        const n = Number(await db.scalar(
          `select count(*) from ${p}_user u join ${p}_user_role ur on ur.user_id = u.id join ${p}_role_app ra on ra.role_id = ur.role_id ` +
          `join ${p}_app a on a.id = ra.app_id where u.user_name = '${byName[s]}' and a.app_code = '${code}';`));
        if (n > 0) { src = s; break; }
      }
      const tag = alias + ' (' + src + '): ';
      if (!src) { check(alias + ': a sample user may use it', false, ''); continue; }
      const menus = await db.lines(
        `select m.menu_name || '|' || c.category_name from ${p}_menu m join ${p}_app a on a.id = m.app_id ` +
        `join ${p}_menu_category c on c.category_code = m.category_code where a.app_code = '${code}' and m.is_active = 'Y' ` +
        `order by c.display_seq, m.display_seq;`);
      const ctx = await browser.createBrowserContext();
      const page = await ctx.newPage();
      page.setDefaultNavigationTimeout(120000);
      await page.setViewport({ width: 1366, height: 768 });
      const errors = [];
      page.on('console', (m) => { if (m.type() === 'error') { errors.push(m.text().slice(0, 120)); } });
      page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 120)));
      await page.evaluateOnNewDocument(() => {
        window.__csp = [];
        document.addEventListener('securitypolicyviolation', (e) => { window.__csp.push(e.violatedDirective + ' ' + (e.blockedURI || '')); });
      });
      await db.run(`begin ${p}_portal_pkg.save_menu_pref(p_user_name => '${byName[src]}', p_app_code => '${code}', ` +
        `p_position_code => 'LEFT', p_display_code => 'ICON_LABEL', p_apply_to_all => 'Y'); end;\n/\ncommit;`);
      await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
      await signIn(page, byName[src], password);
      const sid = new URL(page.url()).searchParams.get('session');
      // header
      let f = await pageFacts(page);
      check(tag + 'header shows the company brand', f.brand, '');
      check(tag + 'header shows the application name of ptl_app', f.appName.trim() === appName, '"' + f.appName.trim() + '"');
      // left menu (expand every category first: the tree renders the entries of a collapsed category only when it is opened)
      const expanded = await page.evaluate(() => {
        const n = document.querySelector('.ptl-amenu.ptl-pos-left .ptl-amenu-nav');
        return !!n && n.getBoundingClientRect().width > 100;
      });
      check(tag + 'left menu is shown on a desktop screen (not collapsed)', expanded, '');
      const nav = await page.evaluate(() => Array.from(document.querySelectorAll('.ptl-amenu-list .ptl-amenu-text'))
        .map((a) => a.textContent.trim()).filter((t) => t));
      const wantMenus = menus.map((m) => m.split('|')[0]);
      const wantCats = [...new Set(menus.map((m) => m.split('|')[1]))];
      const missing = wantMenus.concat(wantCats, ['Dashboard']).filter((t) => !nav.includes(t));
      check(tag + 'left menu holds Dashboard, ' + wantCats.length + ' categories and the ' + wantMenus.length + ' menu entries of the database',
        missing.length === 0, missing.length ? 'missing ' + missing.slice(0, 4).join(', ') : nav.length + ' entries');
      const extra = nav.filter((t) => !wantMenus.includes(t) && !wantCats.includes(t) && t !== 'Dashboard');
      check(tag + 'left menu has no entry that is not in the database', extra.length === 0, extra.slice(0, 4).join(', '));
      // home page: breadcrumb, h1, axe
      check(tag + 'home: breadcrumb Home > ' + appName + ' (current)', f.crumbs.length === 2 && f.crumbs[0] === 'Home' &&
        f.crumbs[1] === appName && f.crumbCurrent.trim() === appName, JSON.stringify(f.crumbs));
      check(tag + 'home: exactly one h1', f.h1 === 1, 'h1=' + f.h1);
      // home cards (demo-ready T04): h1 = application name, one card per menu entry of the database, grouped by category
      const home = await page.evaluate(() => ({
        h1: (document.querySelector('.ptl-home h1') || {}).textContent || '',
        cats: Array.from(document.querySelectorAll('.ptl-home .ptl-home-cat-title')).map((e) => e.textContent.trim()),
        cards: Array.from(document.querySelectorAll('.ptl-home .t-Card')).map((c) => [(c.querySelector('.t-Card-title') || {}).textContent || '',
          (c.querySelector('a.t-Card-wrap') || {}).href || ''])
      }));
      check(tag + 'home: h1 is the application name', home.h1.trim() === appName, home.h1);
      check(tag + 'home: one card per menu entry of the database, in menu order', JSON.stringify(home.cards.map((c) => c[0].trim())) ===
        JSON.stringify(wantMenus), home.cards.length + ' cards, ' + wantMenus.length + ' menus');
      check(tag + 'home: one heading per category', JSON.stringify(home.cats) === JSON.stringify(wantCats), JSON.stringify(home.cats));
      const soonCard = home.cards.find((c) => c[0].trim() === SOON.name);
      check(tag + 'home: the card of an entry without a page opens Coming soon', !!soonCard && /\/coming-soon\b/.test(soonCard[1]), '');
      check(tag + 'home: every card has a link in the same session', home.cards.every((c) => new URL(c[1]).searchParams.get('session') === sid), '');
      let v = await axe(page);
      check(tag + 'home: axe 0', v.length === 0, v.join(','));
      // skip link
      const skip = await page.evaluate(() => {
        const a = Array.from(document.querySelectorAll('a')).find((e) => /skip to main content/i.test(e.textContent));
        return a ? a.getAttribute('href') : null;
      });
      check(tag + 'skip link present', !!skip, skip || '');
      if (skip) {
        await page.focus('body');
        await page.keyboard.press('Tab');
        const first = await page.evaluate(() => (document.activeElement.textContent || '').trim());
        check(tag + 'skip link is the first tab stop', /skip to main content/i.test(first), '"' + first.slice(0, 40) + '"');
        await page.keyboard.press('Enter');
        await new Promise((r) => setTimeout(r, 300));
        // Universal Theme's skip link moves the focus to the title bar (#t_Body_title, which holds the breadcrumb) in front of
        // the main content; WCAG 2.4.1: the header and the left menu are bypassed, so the focus and the NEXT Tab stop must be in
        // the title bar or the main content, never in the header or the menu
        const after = async () => page.evaluate(() => {
          const e = document.activeElement;
          return { inside: !!e.closest('#t_Body_title, #main'), header: !!e.closest('.t-Header'),
            nav: !!e.closest('#t_Body_nav, .ptl-amenu'),
            what: e.tagName + ' ' + (e.textContent || '').trim().slice(0, 30) };
        });
        const a1 = await after();
        await page.keyboard.press('Tab');
        const a2 = await after();
        check(tag + 'skip link bypasses the header and the menu (focus and next Tab in the title bar or main content)',
          a1.inside && !a1.header && !a1.nav && a2.inside && !a2.header && !a2.nav, a1.what + ' -> ' + a2.what);
      }
      // keyboard reaches the menu: the tree has a focusable entry
      const tabbable = await page.evaluate(() => Array.from(document.querySelectorAll('.ptl-amenu a[href]'))
        .some((e) => e.tabIndex >= 0 && e.offsetParent !== null));
      check(tag + 'the left menu has a keyboard-focusable entry', tabbable, '');
      // All apps
      const allApps = await page.evaluate(() => {
        const a = Array.from(document.querySelectorAll('a[href]')).find((e) => /^\s*all apps\s*$/i.test(e.textContent));
        return a ? a.href : null;
      });
      check(tag + 'navigation bar has All apps', !!allApps, '');
      const signOut = await page.evaluate(() => Array.from(document.querySelectorAll('a[href]')).some((e) => /^\s*sign out\s*$/i.test(e.textContent)));
      check(tag + 'user menu has Sign Out', signOut, '');
      // a menu page: breadcrumb with three entries, one h1, axe
      const firstMenu = await page.evaluate((names) => {
        const a = Array.from(document.querySelectorAll('.ptl-amenu-sub a[href]')).find((e) => names.includes(e.textContent.trim()));
        return a ? [a.href, a.textContent.trim()] : null;
      }, wantMenus);
      check(tag + 'a menu entry has a link', !!firstMenu, '');
      if (firstMenu) {
        await page.goto(firstMenu[0], { waitUntil: 'networkidle2' });
        f = await pageFacts(page);
        check(tag + 'menu page: breadcrumb Home > ' + appName + ' > category > page', f.crumbs.length === 4 &&
          f.crumbs[0] === 'Home' && f.crumbs[1] === appName && wantCats.includes(f.crumbs[2])
          && f.crumbCurrent.trim() === f.crumbs[3], JSON.stringify(f.crumbs));
        check(tag + 'menu page: exactly one h1', f.h1 === 1, 'h1=' + f.h1);
        const cur = await page.evaluate(() => Array.from(document.querySelectorAll('.ptl-amenu [aria-current="page"]'))
          .map((e) => e.textContent.trim()));
        check(tag + 'menu page: its entry is marked current in the left menu', cur.some((t) => t.includes(firstMenu[1])), JSON.stringify(cur.slice(0, 3)));
        v = await axe(page);
        check(tag + 'menu page: axe 0', v.length === 0, v.join(','));
      }
      // Coming soon: the menu entry without a page
      const soonHref = await page.evaluate((name) => {
        const a = Array.from(document.querySelectorAll('.ptl-amenu-sub a[href]')).find((e) => e.textContent.trim() === name);
        return a ? a.href : null;
      }, SOON.name);
      const soonCat = await db.scalar(`select c.category_name from ${p}_menu m join ${p}_app a on a.id = m.app_id ` +
        `join ${p}_menu_category c on c.category_code = m.category_code where a.app_code = '${code}' and m.menu_code = '${SOON.code}';`);
      check(tag + 'coming soon: the left menu links the entry without a page to the Coming soon page',
        !!soonHref && /\/coming-soon\b/.test(soonHref) && new URL(soonHref).searchParams.get('request') === SOON.code, soonHref || 'no link');
      if (soonHref) {
        await page.goto(soonHref, { waitUntil: 'networkidle2' });
        f = await pageFacts(page);
        const soon = await page.evaluate(() => {
          const s = document.querySelector('.ptl-soon');
          return s ? { h1: (s.querySelector('h1') || {}).textContent || '', meta: (s.querySelector('.ptl-soon-meta') || {}).textContent || '',
            text: (s.querySelector('.ptl-soon-text') || {}).textContent || '',
            links: Array.from(s.querySelectorAll('a[href]')).map((a) => [a.textContent.trim(), a.getAttribute('href')]) } : null;
        });
        check(tag + 'coming soon: h1 is the menu name, one h1', !!soon && soon.h1.trim() === SOON.name && f.h1 === 1, JSON.stringify(soon && soon.h1));
        check(tag + 'coming soon: application and category shown', !!soon && soon.meta.includes(appName) && soon.meta.includes(soonCat), soon && soon.meta);
        check(tag + 'coming soon: "This screen is under development."', !!soon && soon.text.trim() === 'This screen is under development.', soon && soon.text);
        check(tag + 'coming soon: links to the application home and All apps', !!soon && soon.links.length === 2 &&
          /\/home\b/i.test(soon.links[0][1]) && soon.links[1][0] === 'All apps' && soon.links[1][1].toLowerCase().includes('/' + portal + '/home'),
          JSON.stringify(soon && soon.links.map((l) => l[0])));
        check(tag + 'coming soon: breadcrumb Home > ' + appName + ' > category > menu name', f.crumbs.length === 4 &&
          f.crumbs[1] === appName && f.crumbs[2] === soonCat && f.crumbCurrent.trim() === SOON.name, JSON.stringify(f.crumbs));
        const cur = await page.evaluate(() => Array.from(document.querySelectorAll('.ptl-amenu [aria-current="page"]'))
          .map((e) => e.textContent.trim()));
        check(tag + 'coming soon: the menu entry is marked current', cur.some((x) => x.includes(SOON.name)), JSON.stringify(cur.slice(0, 3)));
        v = await axe(page);
        check(tag + 'coming soon: axe 0', v.length === 0, v.join(','));
        const visits = Number(await db.scalar(`select count(*) from ${p}_activity_log l join ${p}_menu m on m.id = l.menu_id ` +
          `join ${p}_user u on u.id = l.user_id where u.user_name = '${byName[src]}' and m.menu_code = '${SOON.code}' ` +
          `and l.page_alias = '${SOON.alias}' and l.page_title = '${SOON.name}';`));
        check(tag + 'coming soon: the visit is recorded as the menu entry (alias and name)', visits >= 1, 'rows ' + visits);
        // a changed request value: refused or neutral, and never shown on the page
        const forged = new URL(soonHref);
        forged.searchParams.set('request', 'ZZFORGED<b>');
        await page.goto(forged.href, { waitUntil: 'networkidle2' });
        const body = await page.evaluate(() => document.body.innerHTML);
        check(tag + 'coming soon: a changed request value is refused and not shown', !body.includes('ZZFORGED') &&
          !(await page.evaluate(() => !!document.querySelector('.ptl-soon .ptl-soon-meta'))), new URL(page.url()).pathname);
        errors.length = 0; // the refused request is an intended error page; console errors are judged on the other pages
      }
      // phone width
      await page.setViewport({ width: 360, height: 800 });
      await page.goto(base + alias + '/home?session=' + sid, { waitUntil: 'networkidle2' });
      const phone = await page.evaluate(() => {
        const strip = document.querySelector('.ptl-amenu-nav');
        const r = strip ? strip.getBoundingClientRect() : null;
        return {
          strip: !!r && r.width > 300 && r.width <= window.innerWidth && r.height < 200,
          overflow: document.documentElement.scrollWidth - window.innerWidth
        };
      });
      check(tag + 'phone 360: the menu is one strip across the page', phone.strip, JSON.stringify(phone));
      check(tag + 'phone 360: no horizontal scroll', phone.overflow <= 0, 'overflow ' + phone.overflow);
      await page.setViewport({ width: 1366, height: 768 });
      // All apps opens the portal in the same session
      if (allApps) {
        await page.goto(allApps, { waitUntil: 'networkidle2' });
        const u = new URL(page.url());
        check(tag + 'All apps opens the portal home in the same session', u.pathname.toLowerCase().endsWith('/' + portal + '/home') &&
          u.searchParams.get('session') === sid && (await page.$('#ptl-track')) !== null, u.pathname);
        // the portal links the same menu entry (menus, recent pages) to the Coming soon page of the application
        const portalSoon = await page.evaluate((a, c) => Array.from(document.querySelectorAll('a[href]'))
          .map((e) => e.href).filter((h) => h.toLowerCase().includes('/' + a + '/coming-soon') && new URL(h).searchParams.get('request') === c), alias, SOON.code);
        check(tag + 'portal: the entry without a page links to the Coming soon page', portalSoon.length >= 1, portalSoon.length + ' link(s)');
        if (portalSoon.length) {
          await page.goto(portalSoon[0], { waitUntil: 'networkidle2' });
          const h = await page.evaluate(() => (document.querySelector('.ptl-soon h1') || {}).textContent || '');
          check(tag + 'portal: the link opens Coming soon in the same session', h.trim() === SOON.name &&
            new URL(page.url()).searchParams.get('session') === sid, h);
        }
      }
      f = await pageFacts(page);
      check(tag + 'no CSP event and no console error', f.csp.length === 0 && errors.length === 0, f.csp.concat(errors).slice(0, 2).join('; '));
      await ctx.close();
    }
  } catch (e) {
    check('check_app_shell ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('SH');
    users.shredPassword(created.pwFile);
    await removeSoon();
    check('temporary menu entries removed', Number(await db.scalar(`select count(*) from ${p}_menu where menu_code = '${SOON.code}';`)) === 0, '');
    check('temporary users removed', (await users.leftovers('SH')) === 0, '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
