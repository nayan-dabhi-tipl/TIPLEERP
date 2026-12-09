#!/usr/bin/env python3
"""upgrade_proof.py - the proof that an upgrade leaves client data untouched (Phase 03b T41, checks C-03, C-06, C-07).

Run with data in every client table. Steps and expectations:
  1  setup: a temporary user with a preference row, a disabled test hook, a change log row and a 1 KB test logo, so that
     every client table holds a row; a client probe
     table (acme_zz_client_probe); counts snapshot, C-07 snapshot and C-03 snapshot
  2  run the runner with the probe upgrade (tests/upgrade_probe/0001_zz_probe.sql: creates ptl_zz_upg_probe, inserts the missing
     default parameter ZZ_PROBE, declared with "-- adds-rows: ptl_config_param"): the upgrade is applied, C-07 shows the old rows
     unchanged (the declared table may have the extra row), strict C-07 names ptl_config_param, C-03 shows no change
  3  run the runner with a planted upgrade that updates a parameter value (tests/upgrade_probe_bad): check C-06 rejects it and
     nothing runs; with the test flag --skip-lint it runs and C-07 FAILS naming ptl_config_param
  4  cleanup (always, also after an error): probe table and rows, the temporary user and logo, the exact audit columns of the two
     touched rows; then the counts snapshot of step 1 must show no difference
Usage: python3 core/tools/upgrade_proof.py            run the proof (exit 1 when an expectation fails)
       python3 core/tools/upgrade_proof.py --cleanup  only the cleanup (after an interrupted proof)
Needs the saved SQLcl connection TIPLERP; SQLcl 25.4 is enough. Writes only in the scratch folder ~/.cache/ptl-test.
"""
import os
import pathlib
import re
import subprocess
import time
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
TOOLS = ROOT / 'core' / 'tools'
TESTS = ROOT / 'core' / 'database' / 'tests'
SQLCL = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
CONN = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
results = []


def pick(out, i):
    """One line of a tool output; a text instead of an IndexError when the tool printed nothing (for example a network error)."""
    lines = out.strip().splitlines()
    return lines[i] if lines else '(no output)'


def check(name, ok, detail=''):
    results.append(ok)
    print('%s %s%s' % ('PASS' if ok else 'FAIL', name, (' - ' + detail) if detail else ''))
    return ok


def sql_file(path):
    r = subprocess.run([SQLCL, '-S', '-name', CONN, '@' + str(path)], input='', capture_output=True, text=True, timeout=900)
    return r.stdout


def sql_text(text):
    r = subprocess.run([SQLCL, '-S', '-name', CONN], input=text + '\nexit\n', capture_output=True, text=True, timeout=300)
    return r.stdout


def scalar(query):
    for attempt in range(5):   # the autonomous database sometimes drops the connection (ORA-17868, name resolution): ask again
        out = sql_text('set heading off\nset feedback off\nset pagesize 0\n' + query)
        if 'Connection failed' not in out and 'ORA-17868' not in out:
            break
        time.sleep(5)
    lines = [l.strip() for l in out.splitlines() if l.strip()]
    return lines[0] if lines else ''


def run(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=1800, **kw)
    return r.returncode, r.stdout + r.stderr


def cleanup():
    out = sql_file(TESTS / 'upgrade_probe' / 'proof_cleanup.sql')
    return 'CLEANUP done' in out, out


def main():
    if '--cleanup' in sys.argv:
        ok, out = cleanup()
        print(next((l.strip() for l in out.splitlines() if 'CLEANUP' in l), 'no CLEANUP line: ' + out.strip()[-200:]))
        return 0 if ok else 1
    scratch = subprocess.run(['bash', str(ROOT / 'tools' / 'test_scratch.sh'), 'dir'], capture_output=True, text=True).stdout.strip()
    label = 't41-' + str(os.getpid())
    try:
        # ---- 1 setup and snapshots
        rc, out = run(['bash', str(ROOT / 'tools' / 'test' / 'counts.sh'), 'snapshot', label + 'start'])
        check('counts snapshot of the start state', rc == 0, out.strip())
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'snapshot', label + 'start'])
        check('C-07 snapshot of the start state (before any test data)', rc == 0, pick(out, 0))
        out = sql_file(TESTS / 'upgrade_probe' / 'proof_setup.sql')
        if not check('setup: temporary user with preference row, 1 KB logo, client probe table',
                     'SETUP rows: 1 preference row(s), logo bytes 1000' in out, out.strip()[-300:]):
            raise SystemExit('the setup failed: nothing was changed by the proof (cleanup runs now)')
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'snapshot', label])
        snap = (pathlib.Path(scratch) / ('client-' + label + '.snap')).read_text()
        empty = [t for t in re.findall(r'^CLIENT\|(\w+)\|0\|', snap, re.M)]
        # every client table of ptl_table_owner.csv (13 in Phase 03b, 20 since module-v1) must hold a row
        n_client = snap.count('CLIENT|')
        check('C-07 snapshot: every client table holds a row', rc == 0 and n_client >= 13 and not empty,
              '%d client table(s), empty tables: %s' % (n_client, empty))
        rc, out = run(['bash', str(TOOLS / 'check_c03.sh'), 'snapshot', label])
        check('C-03 snapshot (the client probe table is a foreign object)',
              rc == 0 and re.search(r'[1-9]\d* foreign object', out) is not None, out.strip())
        # ---- 2 the real dummy upgrade
        rc, out = run([sys.executable, str(TOOLS / 'upgrade_core.py'), '--extra-upgrade', str(TESTS / 'upgrade_probe')])
        print('     ' + out.strip().replace('\n', '\n     '))
        check('upgrade applied by the runner (exit 0, one script, declared addition, client data unchanged)',
              rc == 0 and 'zz_probe/0001_zz_probe.sql' in out and 'declared additions: PTL_CONFIG_PARAM' in out, 'exit %d' % rc)
        check('probe objects exist: ptl_zz_upg_probe and parameter ZZ_PROBE',
              scalar("select count(*) from user_tables where table_name = 'PTL_ZZ_UPG_PROBE';") == '1'
              and scalar("select count(*) from ptl_config_param where param_code = 'ZZ_PROBE';") == '1')
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'compare', label, '--allow-added', 'PTL_CONFIG_PARAM'])
        check('C-07 with the declared table: no difference (old rows unchanged, one row added)', rc == 0, pick(out, -1))
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'compare', label])
        check('C-07 strict (nothing declared): FAILS and names ptl_config_param', rc == 1 and 'PTL_CONFIG_PARAM' in out, pick(out, 0))
        rc, out = run(['bash', str(TOOLS / 'check_c03.sh'), 'compare', label])
        check('C-03: no foreign object changed', rc == 0, pick(out, -1))
        # ---- 3 the planted upgrade
        before_rows = scalar("select count(*) from ptl_install_version;")
        before_val = scalar("select param_value from ptl_config_param where param_code = 'RECENT_PAGE_COUNT';")
        rc, out = run([sys.executable, str(TOOLS / 'upgrade_core.py'), '--extra-upgrade', str(TESTS / 'upgrade_probe_bad')])
        print('     ' + out.strip().replace('\n', '\n     '))
        check('planted update of a parameter value: C-06 rejects it, nothing runs (exit 2)',
              rc == 2 and 'REFUSED C-06 update-client-column' in out and 'nothing was run' in out
              and scalar("select count(*) from ptl_install_version;") == before_rows
              and scalar("select param_value from ptl_config_param where param_code = 'RECENT_PAGE_COUNT';") == before_val)
        rc, out = run([sys.executable, str(TOOLS / 'upgrade_core.py'), '--extra-upgrade', str(TESTS / 'upgrade_probe_bad'), '--skip-lint'])
        print('     ' + out.strip().replace('\n', '\n     '))
        check('forced (--skip-lint): the runner itself reports the changed client data', rc == 1 and 'PTL_CONFIG_PARAM' in out, 'exit %d' % rc)
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'compare', label, '--allow-added', 'PTL_CONFIG_PARAM'])
        check('forced run: C-07 FAILS naming ptl_config_param (an existing row changed)',
              rc == 1 and 'PTL_CONFIG_PARAM' in out and 'existing row(s) changed' in out, pick(out, 0))
    except SystemExit as e:
        print('STOP ' + str(e))
    finally:
        # ---- 4 cleanup, always
        ok, out = cleanup()
        check('cleanup: probe objects, temporary user, logo and the audit columns restored', ok, '' if ok else out.strip()[-200:])
        rc, out = run(['bash', str(ROOT / 'tools' / 'test' / 'counts.sh'), 'compare', label + 'start'])
        check('after the cleanup every count and hash equals the start (counts rule)', rc == 0, pick(out, -1))
        rc, out = run(['bash', str(TOOLS / 'check_c07.sh'), 'compare', label + 'start'])
        check('after the cleanup C-07 strict equals the start (rows and hashes of all client tables, the logo bytes included)',
              rc == 0, pick(out, -1))
        rc, out = run(['bash', str(TOOLS / 'check_c03.sh'), 'snapshot', label + 'end'])
        for f in pathlib.Path(scratch).glob('*%s*' % label):
            f.unlink()
    failed = results.count(False)
    print('UPGRADE PROOF %s: %d checks, %d failed' % ('PASSED' if not failed else 'FAILED', len(results), failed))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
