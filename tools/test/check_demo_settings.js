'use strict';
// check_demo_settings.js - demo settings (demo-ready T07, DEF-03-09):
// 1. ptl_error_pkg.handle_error, called with built error records: an unexpected database error gives the friendly text with a
//    reference and writes one ptl_error_log row with that reference (removed again); an error raised on purpose (ORA-20xxx)
//    keeps its text; a validation message is unchanged.
// 2. every core and business application: debugging is off and availability is "available" (dictionary); home?debug=YES
//    signed in writes no debug message for the session and shows no developer toolbar.
// Temporary users ZZDS_*, removed at the end. Usage: node tools/test/check_demo_settings.js
const fs = require('fs');
const os = require('os');
const path = require('path');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
let fails = 0;
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function handlerSql(internal, code, message) {
  return 'set serveroutput on\ndeclare\n   e apex_error.t_error;\n   r apex_error.t_error_result;\nbegin\n' +
    `   e.message := '${message}';\n   e.is_internal_error := ${internal};\n   e.is_common_runtime_error := false;\n` +
    (code ? `   e.ora_sqlcode := ${code};\n   e.ora_sqlerrm := 'ORA${code}: ${message}';\n` : '') +
    "   e.display_location := apex_error.c_inline_in_notification;\n" +
    "   r := ptl_error_pkg.handle_error(p_error => e);\n   dbms_output.put_line('MSG ' || r.message);\nend;\n/";
}

(async () => {
  // 1. the error handler
  let out = (await db.lines(handlerSql('false', -1476, 'divisor is equal to zero'))).find((l) => l.startsWith('MSG ')) || '';
  const ref = (out.match(/reference ([A-Z0-9]{8})\.$/) || [])[1];
  check('handler: an unexpected database error shows the friendly text with a reference', !!ref && !out.includes('divisor'), out.slice(0, 140));
  if (ref) {
    const n = await db.scalar(`select count(*) from ptl_error_log where context_info like 'reference ${ref};%' and error_message like '%divisor%';`);
    check('handler: one ptl_error_log row with the same reference and the real message', n === '1', 'rows ' + n);
    await db.run(`delete from ptl_error_log where context_info like 'reference ${ref};%';\ncommit;`);
  }
  out = (await db.lines(handlerSql('false', -20201, 'Portal user not found'))).find((l) => l.startsWith('MSG ')) || '';
  check('handler: an error raised on purpose (ORA-20xxx) keeps its text', out === 'MSG Portal user not found', out);
  out = (await db.lines(handlerSql('false', null, 'Name must have a value'))).find((l) => l.startsWith('MSG ')) || '';
  check('handler: a validation message is unchanged', out === 'MSG Name must have a value', out);
  out = (await db.lines(handlerSql('true', -6502, 'numeric or value error'))).find((l) => l.startsWith('MSG ')) || '';
  const ref2 = (out.match(/reference ([A-Z0-9]{8})\.$/) || [])[1];
  check('handler: an unexpected internal APEX error shows the friendly text', !!ref2, out.slice(0, 140));
  if (ref2) { await db.run(`delete from ptl_error_log where context_info like 'reference ${ref2};%';\ncommit;`); }

  // 2. the applications
  const appRows = (await db.lines(
    "select lower(alias) || '|' || application_id || '|' || build_status || '|' || availability_status || '|' || " +
    "coalesce(error_handling_function, '-') || '|' || debugging from apex_applications where alias is not null " +
    "and application_id between 1100 and 1139 order by application_id;")).map((l) => l.split('|'));
  check('applications found in the dictionary', appRows.length >= 4, appRows.map((r) => r[0]).join(', '));
  for (const [alias, id, , avail, handler, debugging] of appRows) {
    check(alias + ': availability "Available" (no developer toolbar link), debugging off, error handler ptl_error_pkg',
      /^available$/i.test(avail) && /^(not allowed|no|n|disabled|0)$/i.test(debugging) && /ptl_error_pkg\.handle_error/i.test(handler),
      [id, avail, debugging, handler].join(' / '));
  }
  const created = await users.createAll('DS');
  const password = users.readPassword(created.pwFile);
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    const ctx = await browser.createBrowserContext();
    const page = await ctx.newPage();
    page.setDefaultNavigationTimeout(120000);
    const user = created.users.find((u) => u.source === 'RAHUL').name;
    for (const alias of ['ptl-portal', 'demo-fin']) {
      await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
      if (await page.$('input[name="P9999_USERNAME"]')) {
        await page.type('input[name="P9999_USERNAME"]', user);
        await page.type('input[name="P9999_PASSWORD"]', password);
        await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
      }
      const sid = new URL(page.url()).searchParams.get('session');
      await page.goto(base + alias + '/home?session=' + sid + '&debug=YES', { waitUntil: 'networkidle2' });
      const f = await page.evaluate(() => ({ toolbar: !!document.querySelector('#apexDevToolbar, .a-DevToolbar') }));
      const n = await db.scalar(`select count(*) from apex_debug_messages where session_id = ${Number(sid)};`);
      check(alias + ': debug=YES is ignored (no debug message of the session) and no developer toolbar', n === '0' && !f.toolbar,
        'debug rows ' + n + ', toolbar ' + f.toolbar);
    }
    await ctx.close();
  } catch (e) {
    check('browser part ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('DS');
    users.shredPassword(created.pwFile);
    check('temporary users removed', (await users.leftovers('DS')) === 0, '');
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
