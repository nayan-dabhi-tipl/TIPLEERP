'use strict';
// probe_session.js - what happens to the APEX session at a second sign-in in the same browser (Phase 03c T02, condition C2, D9).
// Records, step by step: the session id (URL parameter or pInstance), the session cookie (name and a short hash of the value,
// never the value), and inside the database (apex_session.attach) APP_USER, PTL_USER_NAME and a marker collection created in
// the session of user A. Scenarios:
//   back   - sign in as A on <app>/home (deep link), Back to the sign-in page, sign in as B (as in DEF-03b-01)
//   direct - sign in as A, open the sign-in page of <app> in the same session, sign in as B
// Then the old session id of A is opened again in the same browser and in a new browser.
// Usage: node tools/test/probe_session.js [--app <alias>] [--json <file>]   (default app: the portal). Temporary users ZZSF_*.
// Expected on a fixed build (T03): the id after B's sign-in differs from A's, nothing of A is in B's session, A's old id shows
// the sign-in page. Exit 0 always (a probe records); check_access.js holds the pass rules.
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');
const puppeteer = require('puppeteer-core');
const db = require('./lib/db');
const users = require('./lib/users');
const apps = require('./lib/apps');

const CHROME = process.env.PTL_CHROME || '/usr/bin/google-chrome';
const CACHE = path.join(os.homedir(), '.cache', 'ptl-test');
const base = (process.env.PTL_BASE_URL || fs.readFileSync(path.join(CACHE, 'base_url'), 'utf8').split('\n')[0]).trim().replace(/\/?$/, '/');
const MARKER = 'ZZ_SF_PROBE';
const arg = (n) => { const i = process.argv.indexOf(n); return i >= 0 ? process.argv[i + 1] : null; };

async function sessionId(page) {
  const u = new URL(page.url());
  const fromUrl = u.searchParams.get('session');
  const fromForm = await page.$eval('#pInstance', (e) => e.value).catch(() => null);
  return fromForm || fromUrl || null;
}
async function cookieFacts(page) {
  const all = await page.cookies();
  return all.filter((c) => /^ORA_WWV/i.test(c.name))
    .map((c) => c.name + '=' + crypto.createHash('sha256').update(c.value).digest('hex').slice(0, 8)).sort().join(',');
}
async function appId(alias) {
  return db.scalar(`select application_id from apex_applications where alias = upper('${alias}');`);
}
// session state seen from inside the database; "none" when the session does not exist any more
async function dbState(app, sid) {
  if (!sid || !/^\d+$/.test(String(sid))) { return { exists: false }; }
  const owner = await db.scalar(`select coalesce(max(user_name), '-') from apex_workspace_sessions where apex_session_id = ${sid};`);
  if (owner === '-') { return { exists: false }; }
  try {
    const l = await db.lines(
      `begin apex_session.attach(p_app_id => ${app}, p_page_id => 1, p_session_id => ${sid}); end;\n/\n` +
      `select v('APP_USER') || '|' || v('PTL_USER_NAME') || '|' || ` +
      `(select count(*) from apex_collections where collection_name = '${MARKER}') from dual;\n` +
      `begin apex_session.detach; end;\n/`);
    const [appUser, ptlUser, marker] = (l[0] || '||').split('|');
    return { exists: true, owner, appUser, ptlUser, marker: Number(marker) };
  } catch (e) {
    return { exists: true, owner, error: String(e.message).slice(0, 120) };
  }
}
async function plantMarker(app, sid) {
  await db.run(
    `begin apex_session.attach(p_app_id => ${app}, p_page_id => 1, p_session_id => ${sid});\n` +
    `apex_collection.create_or_truncate_collection(p_collection_name => '${MARKER}');\n` +
    `apex_collection.add_member(p_collection_name => '${MARKER}', p_c001 => 'state of user A');\n` +
    `commit;\napex_session.detach; end;\n/`);
}
async function signIn(page, name, password) {
  await page.waitForSelector('input[name="P9999_USERNAME"]');
  await page.$eval('input[name="P9999_USERNAME"]', (e) => { e.value = ''; });
  await page.type('input[name="P9999_USERNAME"]', name);
  await page.type('input[name="P9999_PASSWORD"]', password);
  await Promise.all([page.waitForNavigation({ waitUntil: 'networkidle2' }), page.click('button.t-Button--hot, button[type=submit]')]);
}
async function where(page) {
  if (await page.$('input[name="P9999_PASSWORD"]')) { return 'sign-in page'; }
  const t = await page.evaluate(() => document.body.innerText);
  if (/not allowed to use this application/i.test(t)) { return 'refused'; }
  const at = 'page ' + new URL(page.url()).pathname.split('/').slice(-2).join('/');
  // an unexpected page (an error page, an empty response): show a short text sample
  return /\/login$/.test(new URL(page.url()).pathname) ? at + ' [' + t.replace(/\s+/g, ' ').trim().slice(0, 120) + ']' : at;
}

(async () => {
  const a = await apps.aliases();
  const alias = (arg('--app') || a.portal).toLowerCase();
  const app = await appId(alias);
  const created = await users.createAll('SF');
  const password = users.readPassword(created.pwFile);
  const by = {};
  created.users.forEach((u) => { by[u.source] = u.name; });
  const A = by.RAHUL;
  const B = by.AMIT;
  const out = { alias, date: new Date().toISOString(), scenarios: {} };
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-sandbox', '--disable-gpu'] });
  try {
    for (const mode of ['back', 'direct', 'stale']) {
      const steps = [];
      const ctx = await browser.createBrowserContext();
      const page = await ctx.newPage();
      page.setDefaultNavigationTimeout(120000);
      page.setDefaultTimeout(120000);
      const rec = async (step) => {
        const sid = await sessionId(page);
        const s = { step, at: await where(page), session: sid, cookie: await cookieFacts(page), db: await dbState(app, sid) };
        steps.push(s);
        console.log(mode.padEnd(6) + ' ' + step.padEnd(34) + ' ' + s.at.padEnd(16) + ' session ' + sid + ' cookie ' + s.cookie +
          ' db ' + JSON.stringify(s.db));
        return s;
      };
      await page.goto(base + alias + '/home', { waitUntil: 'networkidle2' });
      const s0 = await rec('0 deep link, before sign-in');
      // stale: a second tab shows the sign-in form of the same (still public) session; it is submitted after A signed in
      // (like a form restored from the browser cache: the page is not requested again before the submit)
      let stale = null;
      if (mode === 'stale') {
        stale = await ctx.newPage();
        stale.setDefaultNavigationTimeout(120000);
        stale.setDefaultTimeout(120000);
        console.log('stale  opening the second tab');
        await stale.goto(base + alias + '/login?session=' + s0.session, { waitUntil: 'load' });
        console.log('stale  second tab: ' + await where(stale));
        await page.bringToFront();
      }
      await signIn(page, A, password);
      const s1 = await rec('1 signed in as A');
      await plantMarker(app, s1.session);
      await rec('1b marker collection planted for A');
      if (mode === 'back') { await page.goBack({ waitUntil: 'networkidle2' }); }
      else if (mode === 'direct') { await page.goto(base + alias + '/login?session=' + s1.session, { waitUntil: 'networkidle2' }); }
      if (mode !== 'stale') { await rec('2 sign-in page again (' + mode + ')'); }
      if (mode === 'stale') { console.log('stale  submitting the old form as B'); await stale.bringToFront(); }
      await signIn(mode === 'stale' ? stale : page, B, password);
      if (mode === 'stale') { const u = stale.url(); await stale.close(); await page.bringToFront(); await page.goto(u, { waitUntil: 'networkidle2' }); }
      const s3 = await rec('3 signed in as B');
      // A's old session id, in the same browser and in a new browser
      await page.goto(base + alias + '/home?session=' + s1.session, { waitUntil: 'networkidle2' });
      await rec('4 old id of A, same browser');
      const ctx2 = await browser.createBrowserContext();
      const p2 = await ctx2.newPage();
      await p2.goto(base + alias + '/home?session=' + s1.session, { waitUntil: 'networkidle2' });
      const s5 = { step: '5 old id of A, new browser', at: await where(p2), session: await sessionId(p2), cookie: await cookieFacts(p2) };
      steps.push(s5);
      console.log(mode.padEnd(6) + ' ' + s5.step.padEnd(34) + ' ' + s5.at.padEnd(16) + ' session ' + s5.session);
      await ctx2.close();
      await ctx.close();
      out.scenarios[mode] = {
        steps,
        idChangedAtFirstSignIn: s0.session !== s1.session,
        idChangedAtSecondSignIn: s1.session !== s3.session,
        markerOfAInSessionOfB: (s3.db && s3.db.marker) || 0
      };
      console.log(mode.padEnd(6) + ' SUMMARY id changed at first sign-in: ' + out.scenarios[mode].idChangedAtFirstSignIn +
        ', at second sign-in: ' + out.scenarios[mode].idChangedAtSecondSignIn + ', marker of A in B\'s session: ' + out.scenarios[mode].markerOfAInSessionOfB);
    }
  } catch (e) {
    console.log('ERROR probe_session: ' + String(e.message).slice(0, 200));
  } finally {
    await browser.close();
    await users.removeAll('SF');
    users.shredPassword(created.pwFile);
    console.log('temporary users left: ' + (await users.leftovers('SF')));
  }
  if (arg('--json')) { fs.writeFileSync(arg('--json'), JSON.stringify(out, null, 1), { mode: 0o600 }); }
})();
