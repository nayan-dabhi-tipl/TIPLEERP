'use strict';
// probe_menu_css.js - dev probe (module-v2 PART D): signs in a temporary copy ZZMP_1 of a demo user, sets the menu
// preference given on the command line and prints the computed styles of the ancestors of the application menu that can
// make a containing block or clip it. Rows of the copy are removed at the end. Not part of any suite.
// Usage: node tools/test/probe_menu_css.js <app alias> <POSITION> <DISPLAY> [theme] [mode] [--shot file] [--eval js]
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim()
  .replace(/\/?$/, '/');
const [alias, position, display, theme, mode] = process.argv.slice(2);
const arg = (n) => (process.argv.includes(n) ? process.argv[process.argv.indexOf(n) + 1] : null);
const COPY = 'ZZMP_1';

async function remove() {
  const ids = `(select id from ptl_user where user_name = '${COPY}')`;
  await db.run(`delete from ptl_activity_log where user_id in ${ids};\ndelete from ptl_user_pref where user_id in ${ids};\n` +
    `delete from ptl_user_theme_pref where user_name = '${COPY}';\ndelete from ptl_user_role where user_id in ${ids};\n` +
    `delete from ptl_user where user_name = '${COPY}';\ncommit;`);
}

(async () => {
  await remove();
  const appCode = await db.scalar(`select app_code from ptl_app where apex_app_alias = upper('${alias}');`);
  const src = await db.scalar(`select min(u.id) from ptl_user u join ptl_user_role ur on ur.user_id = u.id join ptl_role r ` +
    `on r.id = ur.role_id where r.role_code like 'DCM\\_ACCESS\\_ALL%' escape '\\' and u.is_active = 'Y';`);
  const pwFile = execFileSync('bash', [path.join(__dirname, '..', 'test_scratch.sh'), 'file', 'pw_probe'], { encoding: 'utf8' }).trim();
  const pw = 'Tp' + crypto.randomInt(100000, 999999) + crypto.randomBytes(9).toString('base64').replace(/[^A-Za-z]/g, 'x');
  fs.writeFileSync(pwFile, pw, { mode: 0o600 });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox'] });
  try {
    await db.run(`insert into ptl_user (user_name, full_name) select '${COPY}', u.full_name from ptl_user u where u.id = ${Number(src)};\n` +
      `insert into ptl_user_role (user_id, role_id) select c.id, ur.role_id from ptl_user c join ptl_user_role ur ` +
      `on ur.user_id = ${Number(src)} where c.user_name = '${COPY}';\n` +
      `begin ptl_auth_pkg.set_password(p_username => '${COPY}', p_new_password => '${pw}'); end;\n/\n` +
      `update ptl_user set must_change_password = 'N' where user_name = '${COPY}';\n` +
      (theme ? `insert into ptl_user_theme_pref (user_name, theme_code, mode_code) values ('${COPY}', '${theme}', '${mode || 'LIGHT'}');\n` : '') +
      `begin ptl_portal_pkg.save_menu_pref(p_user_name => '${COPY}', p_app_code => '${appCode}', p_position_code => '${position}', p_display_code => '${display}', ` +
      `p_apply_to_all => 'Y'); end;\n/\ncommit;`);
    const page = await browser.newPage();
    await page.setViewport({ width: Number(arg('--width') || 1366), height: 768 });
    await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
    await page.type('input[name="P9999_USERNAME"]', COPY);
    await page.type('input[name="P9999_PASSWORD"]', pw);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot')]);
    const out = await page.evaluate(() => {
      const rows = [];
      let e = document.querySelector('.ptl-amenu-nav');
      while (e && e !== document.documentElement) {
        const c = getComputedStyle(e);
        const r = e.getBoundingClientRect();
        rows.push([e.tagName + '#' + e.id + '.' + String(e.className).split(' ').slice(0, 3).join('.'), c.position,
          c.transform, c.contain, c.containerType, c.filter, c.backdropFilter, c.willChange, c.overflow,
          Math.round(r.left) + ',' + Math.round(r.top) + ' ' + Math.round(r.width) + 'x' + Math.round(r.height)].join(' | '));
        e = e.parentElement;
      }
      return rows;
    });
    console.log(out.join('\n'));
    if (arg('--eval')) { console.log(JSON.stringify(await page.evaluate(arg('--eval')))); }
    if (arg('--shot')) { await page.screenshot({ path: arg('--shot') }); }
  } finally {
    await browser.close();
    await remove();
    execFileSync('shred', ['-u', pwFile]);
  }
})();
