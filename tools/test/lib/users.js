'use strict';
// users.js - temporary users ZZ<run>_<NAME> as copies of sample users (profile and roles), one random password
// written only to ~/.cache/ptl-test/pw (folder 700, file 600). Cleanup by user id, also after a failure.
const fs = require('fs');
const crypto = require('crypto');
const path = require('path');
const { execFileSync } = require('child_process');
const db = require('./db');

const SOURCES = ['RAHUL', 'PRIYA', 'AMIT', 'DCM_ADMIN'];

function scratchFile(name) {
  const script = path.join(__dirname, '..', '..', 'test_scratch.sh');
  return execFileSync('bash', [script, 'file', name], { encoding: 'utf8' }).trim();
}

function randomPassword() {
  // 'Tp' + digits + letters satisfies the password rules (upper, lower, digit, length)
  const digits = String(crypto.randomInt(100000, 999999));
  const letters = crypto.randomBytes(12).toString('base64').replace(/[^A-Za-z]/g, 'x').slice(0, 12);
  return 'Tp' + digits + letters;
}

async function createAll(runId) {
  const p = await db.prefix();
  const pwFile = scratchFile('pw');
  const password = randomPassword();
  fs.writeFileSync(pwFile, password, { mode: 0o600 });
  const created = [];
  for (const source of SOURCES) {
    const name = ('ZZ' + runId + '_' + source).toUpperCase();
    const sql =
      `insert into ${p}_user (user_name, full_name, email, designation, unit_name)\n` +
      `select '${name}', 'Temporary test user', null, u.designation, u.unit_name\n` +
      `  from ${p}_user u where u.user_name = '${source}';\n` +
      `insert into ${p}_user_role (user_id, role_id)\n` +
      `select nu.id, ur.role_id from ${p}_user nu\n` +
      `  join ${p}_user su on su.user_name = '${source}'\n` +
      `  join ${p}_user_role ur on ur.user_id = su.id\n where nu.user_name = '${name}';\n` +
      `begin ${p}_auth_pkg.set_password(p_username => '${name}', p_new_password => '${password}'); end;\n/\n` +
      `update ${p}_user set must_change_password = 'N' where user_name = '${name}';\ncommit;`;
    await db.run(sql);
    created.push({ source, name });
  }
  return { users: created, pwFile };
}

function readPassword(pwFile) { return fs.readFileSync(pwFile, 'utf8'); }

// removes users, roles, preferences (menu and theme) and activity rows of every ZZ<run>_ user; safe to call twice.
// Theme preferences (module-v1 STEP 4) reference the user by user_name, so they go before the user.
async function removeAll(runId) {
  const p = await db.prefix();
  const like = ('ZZ' + runId + '\\_%').toUpperCase();
  const ids = `(select id from ${p}_user where user_name like '${like}' escape '\\')`;
  await db.run(
    `delete from ${p}_activity_log where user_id in ${ids};\n` +
    `delete from ${p}_user_pref where user_id in ${ids};\n` +
    `delete from ${p}_user_theme_pref where user_name like '${like}' escape '\\';\n` +
    `delete from ${p}_user_role where user_id in ${ids};\n` +
    `delete from ${p}_user where user_name like '${like}' escape '\\';\ncommit;`
  );
}

async function leftovers(runId) {
  const p = await db.prefix();
  const like = ('ZZ' + runId + '\\_%').toUpperCase();
  return Number(await db.scalar(`select count(*) from ${p}_user where user_name like '${like}' escape '\\';`));
}

function shredPassword(pwFile) {
  try { execFileSync('shred', ['-u', pwFile]); } catch (e) { /* file already gone */ }
}

module.exports = { SOURCES, createAll, removeAll, leftovers, readPassword, shredPassword };
