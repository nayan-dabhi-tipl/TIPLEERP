'use strict';
// apps.js - application aliases for the test tools; no application id is written in a test (H-09).
// master: the core alias; portal: parameter PORTAL_APP_ALIAS; demo applications: ptl_app by application code.
const db = require('./db');

async function aliases() {
  const p = await db.prefix();
  const portal = (await db.scalar(`select lower(param_value) from ${p}_config_param where param_code = 'PORTAL_APP_ALIAS';`)).trim();
  const fin = (await db.scalar(`select lower(apex_app_alias) from ${p}_app where app_code = 'FIN';`) || '').trim();
  const inv = (await db.scalar(`select lower(apex_app_alias) from ${p}_app where app_code = 'INV';`) || '').trim();
  return { master: 'ptl-master', portal, fin, inv };
}

module.exports = { aliases };
