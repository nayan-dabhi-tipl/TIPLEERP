#!/usr/bin/env python3
"""check_registry.py - check C-05: every ptl_ table is in the ownership registry and the registry has no stale entry
(Phase 03b T34, README 5.2). The registry is core/database/ptl_table_owner.csv.

Rules: every table of the schema whose name starts with ptl_ must have a row; every row with status active must
have a table; a row with status planned must not have a table yet (mark it active when the table is built); a class
must be one of R, K, L, C, T; the table name must be lower case ptl_ and listed once.
The core tables named in core/database/install/uninstall_core.sql (constant co_core_tables) must be exactly the active
tables of class R and C of the registry: the uninstall guard treats every other ptl_ table as client data. The tables
listed by core/database/tests/snapshot_client_data.sql (check C-07) must be exactly the active tables of class K and L.

Usage: python3 core/tools/check_registry.py [--registry FILE] [--tables FILE] [--uninstall FILE]
   --tables FILE   read the table names (one per line) from FILE instead of the database (for tests)
Without --tables the names come from the saved SQLcl connection (PTL_SQLCL_CONNECTION, default TIPLERP; PTL_SQLCL).
Exit 1 with a line per problem.
"""
import argparse
import csv
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
DEFAULT_REGISTRY = ROOT / 'core' / 'database' / 'ptl_table_owner.csv'
DEFAULT_UNINSTALL = ROOT / 'core' / 'database' / 'install' / 'uninstall_core.sql'
DEFAULT_SNAPSHOT = ROOT / 'core' / 'database' / 'tests' / 'snapshot_client_data.sql'
CLASSES = {'R', 'K', 'L', 'C', 'T'}
STATUSES = {'active', 'planned'}


def read_registry(path):
    rows = []
    with open(path, newline='', encoding='utf-8') as fh:
        lines = [ln for ln in fh if ln.strip() and not ln.lstrip().startswith('#')]
    for r in csv.DictReader(lines):
        rows.append(r)
    return rows


def db_tables():
    sqlcl = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    sql = ("set heading off\nset feedback off\nset pagesize 0\nset linesize 200\n"
           "select lower(table_name) from user_tables where table_name like 'PTL\\_%' escape '\\' "
           "and temporary = 'N' order by 1;\nexit\n")
    out = subprocess.run([sqlcl, '-S', '-name', conn], input=sql, capture_output=True, text=True, timeout=120)
    names = [ln.strip() for ln in out.stdout.splitlines() if re.fullmatch(r'ptl_[a-z0-9_$#]+', ln.strip())]
    if out.returncode != 0 or not names and 'ORA-' in out.stdout:
        raise SystemExit('check_registry: cannot read the tables: ' + out.stdout.strip()[:200])
    return names


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--registry', default=str(DEFAULT_REGISTRY))
    ap.add_argument('--tables')
    ap.add_argument('--uninstall', default=str(DEFAULT_UNINSTALL))
    ap.add_argument('--snapshot', default=str(DEFAULT_SNAPSHOT))
    a = ap.parse_args()
    rows = read_registry(a.registry)
    tables = [ln.strip().lower() for ln in open(a.tables, encoding='utf-8') if ln.strip()] if a.tables else db_tables()
    problems = []
    seen = {}
    for r in rows:
        name = (r.get('table_name') or '').strip()
        cls = (r.get('class') or '').strip()
        status = (r.get('status') or '').strip()
        if not re.fullmatch(r'ptl_[a-z0-9_]+', name):
            problems.append('registry: bad table name "%s"' % name)
            continue
        if name in seen:
            problems.append('registry: %s listed twice' % name)
        seen[name] = r
        if cls not in CLASSES:
            problems.append('registry: %s has class "%s" (allowed: %s)' % (name, cls, ', '.join(sorted(CLASSES))))
        if status not in STATUSES:
            problems.append('registry: %s has status "%s" (allowed: active, planned)' % (name, status))
    for t in tables:
        if t not in seen:
            problems.append('table %s is not in the registry: add a row with its class (C-05)' % t)
    for name, r in seen.items():
        status = (r.get('status') or '').strip()
        if status == 'active' and name not in tables:
            problems.append('registry lists %s as active but the table does not exist' % name)
        if status == 'planned' and name in tables:
            problems.append('registry lists %s as planned but the table exists: mark it active' % name)
    uninstall = pathlib.Path(a.uninstall)
    if uninstall.exists():
        text = uninstall.read_text(encoding='utf-8')
        # the constant may be one literal or several literals joined with || (lines stay within 120 characters)
        m = re.search(r"co_core_tables\s+constant\s+varchar2\(\d+ char\)\s*:=\s*((?:'[^']*'\s*(?:\|\|\s*)?)+);", text)
        joined = ''.join(re.findall(r"'([^']*)'", m.group(1))) if m else ''
        listed = {t.lower() for t in joined.split(',') if t} if m else None
        core = {n for n, r in seen.items()
                if (r.get('class') or '').strip() in ('R', 'C') and (r.get('status') or '').strip() == 'active'}
        if listed is None:
            problems.append('uninstall_core.sql has no co_core_tables constant')
        elif listed != core:
            problems.append('uninstall_core.sql core tables %s differ from the registry classes R and C %s' %
                            (sorted(listed), sorted(core)))
    snap = pathlib.Path(a.snapshot)
    if snap.exists():
        listed = {m.lower() for m in re.findall(r"add_table\('([A-Z0-9_]+)'", snap.read_text(encoding='utf-8'))}
        client = {n for n, r in seen.items()
                  if (r.get('class') or '').strip() in ('K', 'L') and (r.get('status') or '').strip() == 'active'}
        if listed != client:
            problems.append('snapshot_client_data.sql tables %s differ from the registry classes K and L %s' %
                            (sorted(listed), sorted(client)))
    for p in problems:
        print('C-05 ' + p)
    print('C-05 registry %s: %d table(s) in the schema, %d registry row(s), %d problem(s)' %
          ('OK' if not problems else 'FAILED', len(tables), len(rows), len(problems)))
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
