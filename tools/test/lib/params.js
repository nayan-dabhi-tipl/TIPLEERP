'use strict';
// params.js - change a configuration parameter for a test and restore the row EXACTLY afterwards (value, row_version,
// audit columns), so that the row-count rule (counts.sh compare) holds. The audit trigger of ptl_config_param is
// disabled only for the restore and enabled again, also after an error.
const db = require('./db');

function q(text) { return String(text).replace(/'/g, "''"); }

async function save(code) {
  const p = await db.prefix();
  const row = await db.scalar(
    `select param_value || chr(1) || row_version || chr(1) || updated_by || chr(1) || ` +
    `to_char(updated_at, 'YYYY-MM-DD HH24:MI:SS.FF6') from ${p}_config_param where param_code = '${q(code)}';`);
  if (row === null) { throw new Error('parameter not found: ' + code); }
  const [value, rowVersion, updatedBy, updatedAt] = row.split('\u0001');
  return { code, value, rowVersion, updatedBy, updatedAt };
}

// sets a value through the package (cache refreshed in that session, audit trigger runs)
async function set(code, value) {
  const p = await db.prefix();
  await db.run(`begin ${p}_config_pkg.set_value(p_param_code => '${q(code)}', p_param_value => q'~${value}~'); commit; end;\n/`);
}

async function restore(saved) {
  const p = await db.prefix();
  await db.run(
    `begin\n` +
    `   execute immediate 'alter trigger ${p}_config_param_biu disable';\n` +
    `   update ${p}_config_param set param_value = '${q(saved.value)}', row_version = ${saved.rowVersion},\n` +
    `          updated_by = '${q(saved.updatedBy)}',\n` +
    `          updated_at = to_timestamp('${saved.updatedAt}', 'YYYY-MM-DD HH24:MI:SS.FF6')\n` +
    `    where param_code = '${q(saved.code)}';\n` +
    `   execute immediate 'alter trigger ${p}_config_param_biu enable';\n` +
    `   commit;\n` +
    `exception when others then\n` +
    `   begin execute immediate 'alter trigger ${p}_config_param_biu enable'; exception when others then null; end;\n` +
    `   raise;\n` +
    `end;\n/`);
  await db.run(`begin ${p}_config_pkg.refresh_cache; end;\n/`);
}

module.exports = { save, set, restore };
