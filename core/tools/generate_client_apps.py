#!/usr/bin/env python3
"""generate_client_apps.py - one business application per loaded application of a client (demo-ready T10, D-135).

Usage:
  python3 core/tools/generate_client_apps.py --client <code> --first-id <id> [--check]

Reads the active applications of the client from ptl_app (app_code <CLIENT>_..., loaded by core/tools/load_client_lists.py),
in display order, and gives them the ids first-id, first-id + 1, ... Each one is made from PTL-STARTER with
core/tools/new_app.py (folder clients/<code>/apex/<alias lower>) and imported with tools/apex_import.sh. An application whose
folder exists and that is already imported with the same id and alias is skipped (re-runnable after a failure). --check only
prints the plan. Every id must be in tools/apex_allowed_ids.txt; new_app.py refuses an id that another application uses.
Exit code 0 when every application is in place, 1 otherwise.
"""
import argparse
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import new_app  # noqa: E402

ROOT = HERE.parents[1]


def main(argv=None):
    ap = argparse.ArgumentParser(description='Generate the business applications of a loaded client.')
    ap.add_argument('--client', required=True)
    ap.add_argument('--first-id', required=True, type=int)
    ap.add_argument('--check', action='store_true')
    a = ap.parse_args(argv)
    if not re.fullmatch(r'[a-z][a-z0-9]{1,9}', a.client):
        print('REFUSED --client must be 2 to 10 lower-case letters or digits')
        return 1
    prefix = a.client.upper() + '\\_%'
    try:
        rows = new_app.sqlcl("select app_code || '|' || app_name || '|' || apex_app_alias from ptl_app where app_code like %s "
                             "escape '\\' and is_active = 'Y' order by display_seq, app_code;" % new_app.q(prefix))
        imported = {l.split('|')[0]: l.split('|')[1] for l in new_app.sqlcl(
            "select application_id || '|' || upper(alias) from apex_applications;")}
    except new_app.Refused as e:
        print('REFUSED ' + str(e))
        return 1
    allowed = new_app.allowed_ids()
    plan = []
    for i, r in enumerate(rows):
        code, name, alias = r.split('|', 2)
        plan.append((a.first_id + i, code, name, alias.upper()))
    bad = [p[0] for p in plan if p[0] not in allowed]
    for app_id, code, name, alias in plan:
        print('PLAN %d %-18s %s' % (app_id, alias, name))
    if bad:
        print('REFUSED ids not in tools/apex_allowed_ids.txt: %s' % ', '.join(map(str, bad)))
        return 1
    if a.check:
        return 0
    fails = 0
    for app_id, code, name, alias in plan:
        out = ROOT / 'clients' / a.client / 'apex' / alias.lower()
        if imported.get(str(app_id)) == alias and (out / 'application.apx').exists():
            print('SKIP %d %s (imported, folder exists)' % (app_id, alias))
            continue
        p = subprocess.run([sys.executable, str(HERE / 'new_app.py'), '--code', code, '--name', name, '--alias', alias,
                            '--id', str(app_id), '--client', a.client, '--out', str(out), '--import', '--no-validate'],
                           capture_output=True, text=True, timeout=1800)
        ok = p.returncode == 0
        fails += 0 if ok else 1
        print(('PASS ' if ok else 'FAIL ') + 'generated and imported %d %s' % (app_id, alias) +
              ('' if ok else ' - ' + ' '.join(p.stdout.split())[-240:]))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
