'use strict';
// db.js - runs SQL through SQLcl (saved connection TIPLERP) and returns rows. The SQL is sent on stdin, so a
// password in a statement never appears in the process list. Output is never logged by this module.
const { spawn } = require('child_process');
const os = require('os');
const path = require('path');

const SQLCL = process.env.PTL_SQLCL || path.join(os.homedir(), 'oracle', 'dbhome', 'bin', 'sql');
const CONNECTION = process.env.PTL_CONNECTION || 'TIPLERP';

function runOnce(sql) {
  return new Promise((resolve, reject) => {
    const child = spawn(SQLCL, ['-S', '-name', CONNECTION], { stdio: ['pipe', 'pipe', 'pipe'] });
    let out = '';
    let err = '';
    child.stdout.on('data', (d) => { out += d; });
    child.stderr.on('data', (d) => { err += d; });
    child.on('error', reject);
    child.on('close', (code) => {
      if (/ORA-\d+|SP2-\d+|ERROR at line/.test(out)) {
        // show only the error lines, never the statement (it may hold a password)
        const lines = out.split('\n').filter((l) => /ORA-|SP2-|PLS-/.test(l)).slice(0, 3).join(' | ');
        return reject(new Error('SQL error: ' + lines));
      }
      if (code !== 0 && !out) { return reject(new Error('sqlcl exit ' + code + ' ' + err.slice(0, 200))); }
      resolve(out);
    });
    child.stdin.end(
      'set feedback off\nset heading off\nset pagesize 0\nset linesize 1000\nset trimout on\n' +
      'set sqlblanklines on\nwhenever sqlerror exit failure\n' + sql + '\nexit\n'
    );
  });
}

// the cloud host name sometimes fails to resolve for a moment (ORA-17868); retry only that error
async function run(sql) {
  for (let attempt = 1; ; attempt++) {
    try {
      return await runOnce(sql);
    } catch (e) {
      if (!/ORA-17868|name resolution/.test(e.message) || attempt >= 6) { throw e; }
      await new Promise((r) => setTimeout(r, 3000 * attempt));
    }
  }
}

// one value per line; returns array of trimmed non-empty lines
async function lines(sql) {
  const out = await run(sql);
  return out.split('\n').map((l) => l.trim()).filter((l) => l.length > 0);
}

async function scalar(sql) {
  const l = await lines(sql);
  return l.length ? l[0] : null;
}

// detects the object prefix of the core: 'ptl' after the rename (Phase 03b T14 to T20), 'dcm' before
let prefixCache = null;
async function prefix() {
  if (prefixCache) { return prefixCache; }
  const n = await scalar("select count(*) from user_tables where table_name = 'PTL_USER';");
  prefixCache = Number(n) > 0 ? 'ptl' : 'dcm';
  return prefixCache;
}

module.exports = { run, lines, scalar, prefix };
