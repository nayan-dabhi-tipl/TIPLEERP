'use strict';
// session.js - facts about an APEX session for the session tests (Phase 03c T02 and T03, D-115): the session id a page shows,
// the session cookie (name and a short hash of the value, never the value), and the session state inside the database read
// through apex_session.attach (APP_USER, PTL_USER_NAME, a marker collection). No application id is written in a test: ids are
// looked up by alias.
const crypto = require('crypto');
const db = require('./db');

const MARKER = 'ZZ_SF_PROBE';

// the session id of the page: pInstance of the page form, otherwise the session parameter of the URL
async function sessionId(page) {
  const fromForm = await page.$eval('#pInstance', (e) => e.value).catch(() => null);
  return fromForm || new URL(page.url()).searchParams.get('session') || null;
}

async function cookieFacts(page) {
  const all = await page.cookies();
  return all.filter((c) => /^ORA_WWV_APP/i.test(c.name))
    .map((c) => c.name + '=' + crypto.createHash('sha256').update(c.value).digest('hex').slice(0, 8)).sort().join(',');
}

async function appId(alias) {
  return db.scalar(`select application_id from apex_applications where alias = upper('${alias}');`);
}

const numeric = (sid) => sid && /^\d+$/.test(String(sid));

// does the session still exist (any user)?
async function exists(sid) {
  if (!numeric(sid)) { return false; }
  return Number(await db.scalar(`select count(*) from apex_workspace_sessions where apex_session_id = ${sid};`)) > 0;
}

// APP_USER, PTL_USER_NAME and the number of marker collections of a session; { exists: false } when it does not exist
async function state(app, sid) {
  if (!(await exists(sid))) { return { exists: false }; }
  const l = await db.lines(
    `begin apex_session.attach(p_app_id => ${app}, p_page_id => 1, p_session_id => ${sid}); end;\n/\n` +
    `select v('APP_USER') || '|' || v('PTL_USER_NAME') || '|' || ` +
    `(select count(*) from apex_collections where collection_name = '${MARKER}') from dual;\n` +
    `begin apex_session.detach; end;\n/`);
  const [appUser, ptlUser, marker] = (l[0] || '||').split('|');
  return { exists: true, appUser, ptlUser, marker: Number(marker) };
}

// state of the earlier user: a collection created in that user's session (removed with the session)
async function plantMarker(app, sid) {
  await db.run(
    `begin apex_session.attach(p_app_id => ${app}, p_page_id => 1, p_session_id => ${sid});\n` +
    `apex_collection.create_or_truncate_collection(p_collection_name => '${MARKER}');\n` +
    `apex_collection.add_member(p_collection_name => '${MARKER}', p_c001 => 'state of the earlier user');\n` +
    `commit;\napex_session.detach; end;\n/`);
}

module.exports = { MARKER, sessionId, cookieFacts, appId, exists, state, plantMarker };
