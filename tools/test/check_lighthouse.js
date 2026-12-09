'use strict';
// check_lighthouse.js - Lighthouse (desktop and mobile) on the sign-in page, the signed-in landing page (Phase 03b T45) and,
// since demo-ready T02, the home page of the first business application the user may use (the in-app shell).
// Targets (CLAUDE.md 7): Accessibility 100, Best Practices 100, SEO 63 with only is-crawlable failing; Performance is recorded
// (NO_LCP in headless Chrome is accepted). A temporary user ZZT45_* is created and removed; its password lives only in
// ~/.cache/ptl-test/pw. Usage: node tools/test/check_lighthouse.js [--console]
//   --console (module-v1 STEP 5): the temporary user also gets ERP_ADMIN and four Admin Console screens are judged
//             (home, applications, theme customizer, users; Accessibility and Best Practices 100, SEO recorded).
//             Theme preferences of the temporary user are removed too.
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');
const puppeteer = require('puppeteer-core');
const users = require('./lib/users');
const db = require('./lib/db');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const base = fs.readFileSync(path.join(os.homedir(), '.cache', 'ptl-test', 'base_url'), 'utf8').split('\n')[0].trim().replace(/\/?$/, '/');
const out = fs.mkdtempSync(path.join(os.tmpdir(), 'ptl-lh-'));
let fails = 0;
const CONSOLE = process.argv.includes('--console');
function check(name, ok, detail) { if (!ok) { fails++; } console.log((ok ? 'PASS ' : 'FAIL ') + name + (detail ? ' - ' + detail : '')); }

function lighthouse(url, factor, headers, label) {
  const file = path.join(out, label + '.json');
  const args = ['--yes', 'lighthouse', url, '--output=json', '--output-path=' + file, '--quiet', '--max-wait-for-load=60000',
    '--only-categories=performance,accessibility,best-practices,seo', '--throttling-method=provided',
    '--chrome-flags=--headless=new --no-sandbox --disable-gpu'];
  if (factor === 'desktop') { args.push('--preset=desktop'); }
  if (headers) { args.push('--extra-headers=' + headers); }
  for (let attempt = 1; ; attempt++) {
    try { execFileSync('npx', args, { stdio: ['ignore', 'ignore', 'pipe'], timeout: 240000 }); break; } catch (e) { if (attempt >= 3) { throw new Error('lighthouse failed twice for ' + label + ': ' + String(e.stderr || e.message).replace(/https?:\/\/[^ \/]*/g, '<host>').slice(-300)); } }
  }
  const j = JSON.parse(fs.readFileSync(file, 'utf8'));
  const sc = (k) => (j.categories[k].score === null ? null : Math.round(j.categories[k].score * 100));
  const failed = j.categories.seo.auditRefs.map((r) => j.audits[r.id]).filter((a) => a.score !== null && a.score < 1 &&
    a.scoreDisplayMode !== 'notApplicable' && a.scoreDisplayMode !== 'manual' && a.scoreDisplayMode !== 'informative').map((a) => a.id);
  const a11yFailed = j.categories.accessibility.auditRefs.map((r) => j.audits[r.id]).filter((a) => a.score !== null && a.score < 1 &&
    a.scoreDisplayMode === 'binary').map((a) => a.id + (a.details && a.details.items && a.details.items[0] && a.details.items[0].node ?
    ' [' + String(a.details.items[0].node.selector || '').slice(0, 80) + ']' : ''));
  const notes = j.audits['first-contentful-paint'] ? 'FCP ' + j.audits['first-contentful-paint'].displayValue + ', CLS ' + (j.audits['cumulative-layout-shift'] || {}).displayValue : '';
  return { perf: sc('performance'), a11y: sc('accessibility'), bp: sc('best-practices'), seo: sc('seo'), failed, a11yFailed, notes };
}

// withSeo false: a page behind the sign-in of a business application (meta tags exist only for public pages in APEX; the
// applications send noindex): Accessibility and Best Practices are judged, SEO is recorded (demo-ready T02)
function judge(label, r, withSeo = true) {
  const seoOnlyCrawl = r.failed.filter((id) => !['is-crawlable'].includes(id));
  check(label + ' accessibility 100', r.a11y === 100, 'got ' + r.a11y + (r.a11yFailed.length ? ', failing: ' + r.a11yFailed.join(', ') : ''));
  check(label + ' best practices 100', r.bp === 100, 'got ' + r.bp);
  if (withSeo) {
    check(label + ' SEO 63 with only is-crawlable failing', r.seo === 63 && seoOnlyCrawl.length === 0, 'seo ' + r.seo + ', failing: ' + r.failed.join(','));
  } else {
    console.log('INFO ' + label + ' SEO ' + r.seo + ' (not judged), failing: ' + r.failed.join(','));
  }
  console.log('INFO ' + label + ' performance ' + (r.perf === null ? 'n/a (NO_LCP)' : r.perf) + '; ' + r.notes);
}

(async () => {
  const run = 'T45';
  const created = await users.createAll(run);
  const user = created.users.find((u) => u.source === 'RAHUL');
  const password = users.readPassword(created.pwFile);
  let browser;
  try {
    for (const factor of ['desktop', 'mobile']) {
      judge('sign-in ' + factor, lighthouse(base + 'ptl-portal/login', factor, null, 'login-' + factor));
    }
    browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu', '--disable-dev-shm-usage'] });
    const page = await browser.newPage();
    await page.goto(base + 'ptl-portal/login', { waitUntil: 'networkidle2' });
    await page.type('input[name="P9999_USERNAME"]', user.name);
    await page.type('input[name="P9999_PASSWORD"]', password);
    await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
    const landing = page.url();
    check('signed in, landing page reached', !/login/i.test(landing), '');
    const cookies = await page.cookies();
    const hdr = path.join(out, 'headers.json');
    fs.writeFileSync(hdr, JSON.stringify({ Cookie: cookies.map((c) => c.name + '=' + c.value).join('; ') }), { mode: 0o600 });
    await browser.close(); browser = null;
    for (const factor of ['desktop', 'mobile']) {
      judge('landing ' + factor, lighthouse(landing, factor, hdr, 'landing-' + factor));
    }
    const p = await db.prefix();
    const alias = ((await db.scalar(
      `select lower(min(a.apex_app_alias) keep (dense_rank first order by a.display_seq)) from ${p}_app a ` +
      `join ${p}_role_app ra on ra.app_id = a.id join ${p}_user_role ur on ur.role_id = ra.role_id join ${p}_user u on u.id = ur.user_id ` +
      `where u.user_name = '${user.name}' and a.is_active = 'Y' and upper(a.apex_app_alias) in (select alias from apex_applications);`)) || '').trim();
    check('a business application of the user is imported', alias.length > 0, alias);
    if (alias) {
      const appHome = base + alias + '/home?session=' + new URL(landing).searchParams.get('session');
      for (const factor of ['desktop', 'mobile']) {
        judge('application ' + alias + ' ' + factor, lighthouse(appHome, factor, hdr, 'app-' + factor), false);
      }
    }
    if (CONSOLE) {
      const console_ = (await db.scalar("select lower(min(a.alias)) from apex_applications a where a.alias = 'PTL-ADMIN';") || '').trim();
      check('Admin Console application imported', console_.length > 0, console_);
      if (console_) {
        await db.run(`insert into ${p}_user_role (user_id, role_id) select u.id, r.id from ${p}_user u cross join ${p}_role r ` +
          `where u.user_name = '${user.name}' and r.role_code = 'ERP_ADMIN' and not exists (select 1 from ${p}_user_role x ` +
          `where x.user_id = u.id and x.role_id = r.id);\ncommit;`);
        const sid = new URL(landing).searchParams.get('session');
        for (const screen of ['home', 'applications', 'theme-customizer', 'users']) {
          for (const factor of ['desktop', 'mobile']) {
            judge('console ' + screen + ' ' + factor, lighthouse(base + console_ + '/' + screen + '?session=' + sid, factor, hdr,
              'console-' + screen + '-' + factor), false);
          }
        }
      }
    }
  } catch (e) {
    check('check_lighthouse ran without an exception', false, String(e.message).slice(0, 200));
  } finally {
    if (browser) { await browser.close(); }
    if (CONSOLE) { await db.run(`delete from ptl_user_theme_pref where user_name like 'ZZT45%';\ncommit;`).catch(() => null); }
    await users.removeAll(run);
    users.shredPassword(created.pwFile);
    fs.rmSync(out, { recursive: true, force: true });
  }
  console.log('SUMMARY ' + (fails ? fails + ' FAIL' : 'all PASS'));
  process.exit(fails ? 1 : 0);
})();
