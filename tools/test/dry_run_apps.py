#!/usr/bin/env python3
"""dry_run_apps.py - dry run of the client pipeline with the 30 sample applications (demo-ready T06).

  python3 tools/test/dry_run_apps.py load       lists of the test client zz from the sample applications (names, menus with their
                                               categories) and two users ZZ_DR_ONE (3 applications) and ZZ_DR_ALL (ALL); load
                                               them with core/tools/load_client_lists.py; set one random password for the two
                                               users (written only to ~/.cache/ptl-test, never printed)
  python3 tools/test/dry_run_apps.py generate   one application per loaded row with core/tools/new_app.py, ids 1140 to 1169,
                                               aliases ZZ-<SHORT>, folders build/apex/zz-* (ignored by git; the only build folder tools/apex_import.sh accepts), imported
  python3 tools/test/dry_run_apps.py remove     removes the applications (only ids 1140 to 1169 whose alias starts with ZZ-),
                                               the test client rows and the build folder; safe to run twice
The ids 1140 to 1169 must be in tools/apex_allowed_ids.txt during the run (added and removed by the task). Exit 1 on a failure.
"""
import os
import pathlib
import secrets
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'core' / 'tools'))
import load_client_lists as LL  # noqa: E402

BUILD = ROOT / 'build' / 'dryrun'
FIRST_ID, LAST_ID = 1140, 1169
CLIENT = 'zz'
USERS = ['ZZ_DR_ONE', 'ZZ_DR_ALL']


def csv_value(text):
    return '"' + text.replace('"', '""') + '"'


def scratch_file(name):
    return subprocess.run(['bash', str(ROOT / 'tools' / 'test_scratch.sh'), 'file', name],
                          capture_output=True, text=True, check=True).stdout.strip()


def load():
    rows = LL.sqlcl("select a.app_code || '|' || a.app_name || '|' || coalesce(a.description, '-') from ptl_app a "
                    "where a.apex_app_alias like 'DEMO-%' and a.is_active = 'Y' order by a.display_seq;")
    apps = ['app_name,short_code,category,menus']
    for r in rows:
        code, name, desc = r.split('|', 2)
        menus = LL.sqlcl("select c.category_name || ': ' || m.menu_name from ptl_menu m join ptl_app a on a.id = m.app_id "
                         "join ptl_menu_category c on c.category_code = m.category_code where a.app_code = %s and m.is_active = 'Y' "
                         "order by c.display_seq, m.display_seq;" % LL.q(code))
        apps.append(','.join([csv_value(name), code, csv_value('' if desc == '-' else desc), csv_value('; '.join(menus))]))
    first3 = ';'.join(r.split('|', 1)[0] for r in rows[:3])
    users = ['username,full_name,designation,unit,apps',
             'ZZ_DR_ONE,ZZ Dry Run One,Officer,Unit A,%s' % first3,
             'ZZ_DR_ALL,ZZ Dry Run All,Administrator,Unit A,ALL']
    BUILD.mkdir(parents=True, exist_ok=True)
    (BUILD / 'apps.csv').write_text('\n'.join(apps) + '\n', encoding='utf-8')
    (BUILD / 'users.csv').write_text('\n'.join(users) + '\n', encoding='utf-8')
    print('lists: %d applications, %d users' % (len(rows), len(USERS)))
    rc = LL.main(['--client', CLIENT, '--apply', '--dir', str(BUILD)])
    if rc != 0:
        return rc
    pw_file = scratch_file('pw_dryrun')
    password = 'Tp' + str(secrets.randbelow(900000) + 100000) + secrets.token_hex(6)
    with open(pw_file, 'w', encoding='utf-8') as f:
        f.write(password)
    os.chmod(pw_file, 0o600)
    LL.sqlcl('\n'.join("begin ptl_auth_pkg.set_password(p_username => %s, p_new_password => %s); end;\n/\n"
                       "update ptl_user set must_change_password = 'N' where user_name = %s;" % (LL.q(u), LL.q(password), LL.q(u))
                       for u in USERS) + '\ncommit;')
    print('passwords set for %s (file %s, not printed)' % (', '.join(USERS), pw_file))
    return 0


def generate():
    rows = LL.sqlcl("select app_code || '|' || app_name || '|' || apex_app_alias from ptl_app "
                    "where app_code like 'ZZ\\_%' escape '\\' and is_active = 'Y' order by display_seq;")
    if len(rows) > LAST_ID - FIRST_ID + 1:
        print('FAIL more applications than ids')
        return 1
    fails = 0
    for i, r in enumerate(rows):
        code, name, alias = r.split('|', 2)
        out = ROOT / 'build' / 'apex' / alias.lower()
        args = [sys.executable, str(ROOT / 'core' / 'tools' / 'new_app.py'), '--code', code, '--name', name, '--alias', alias,
                '--id', str(FIRST_ID + i), '--client', CLIENT, '--out', str(out), '--import', '--no-validate']
        p = subprocess.run(args, capture_output=True, text=True, timeout=1800)
        ok = p.returncode == 0
        fails += 0 if ok else 1
        print(('PASS ' if ok else 'FAIL ') + 'generated and imported %d %s' % (FIRST_ID + i, alias) +
              ('' if ok else ' - ' + ' '.join(p.stdout.split())[-200:]))
    return 1 if fails else 0


def remove():
    ids = LL.sqlcl("select application_id from apex_applications where application_id between %d and %d "
                   "and alias like 'ZZ-%%' order by 1;" % (FIRST_ID, LAST_ID))
    for app_id in ids:
        LL.sqlcl("begin\n   apex_application_install.set_workspace('TIPLERP');\n"
                 "   wwv_flow_imp.remove_application(p_application_id => %d);\n   commit;\nend;\n/" % int(app_id))
        print('removed application %s' % app_id)
    left = LL.sqlcl("select count(*) from apex_applications where application_id between %d and %d;" % (FIRST_ID, LAST_ID))
    rc = LL.main(['--client', CLIENT, '--remove'])
    for folder in [BUILD] + sorted((ROOT / 'build' / 'apex').glob('zz-*')):
        if folder.exists():
            subprocess.run(['rm', '-r', str(folder)], check=True)
    print(('PASS ' if left == ['0'] and rc == 0 else 'FAIL ') + 'no application left in %d-%d, test client removed' % (FIRST_ID, LAST_ID))
    return 0 if left == ['0'] and rc == 0 else 1


if __name__ == '__main__':
    step = sys.argv[1] if len(sys.argv) > 1 else ''
    if step not in ('load', 'generate', 'remove'):
        print(__doc__)
        sys.exit(1)
    try:
        sys.exit({'load': load, 'generate': generate, 'remove': remove}[step]())
    except LL.Refused as e:
        print('FAIL ' + str(e))
        sys.exit(1)
