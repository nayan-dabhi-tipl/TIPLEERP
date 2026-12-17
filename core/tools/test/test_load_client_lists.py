#!/usr/bin/env python3
"""test_load_client_lists.py - tests of core/tools/load_client_lists.py and ptl_loader_pkg (demo-ready T05, D-132).

Part 1 (always): planted errors in the lists are refused with nothing loaded (--no-db), a good list gives the expected plan
(codes, aliases, categories, standard set, roles per user group).
Part 2 (--db): the test client zz is loaded into the database, checked (applications, menus, the standard set, roles, users,
access), loaded a second time with a changed list (merge: renamed menu, a menu and an application deactivated, a user
deactivated), refused when a list user already has another role, and removed again (0 rows left). Run it inside the counts
rule (tools/test/counts.sh snapshot / compare). Files are written under build/loader (ignored by git, removed at the end).
Prints PASS/FAIL lines; exit 1 on a FAIL. Usage: python3 core/tools/test/test_load_client_lists.py [--db]
"""
import contextlib
import io
import json
import pathlib
import shutil
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import load_client_lists as LL  # noqa: E402

TMP = LL.ROOT / 'build' / 'loader'
fails = 0

GOOD_APPS = '''app_name,short_code,category,menus
# a comment line
Test Finance,TFIN,Finance,"Masters: Chart of accounts; Journal voucher; Trial balance report; Voucher approval; Setup: Year setup"
Test Stores,,Materials,
'''
GOOD_USERS = '''username,full_name,designation,unit,apps
zz_ld_one,ZZ Loader One,Officer,Unit A,TFIN
ZZ_LD_TWO,ZZ Loader Two,Officer,Unit B,tfin
ZZ_LD_ALL,ZZ Loader All,Administrator,Unit A,ALL
ZZ_LD_BOTH,ZZ Loader Both,Manager,Unit C,Test Stores; TFIN
'''


def check(name, ok, detail=''):
    global fails
    fails += 0 if ok else 1
    print(('PASS ' if ok else 'FAIL ') + name + (' - ' + detail if detail else ''))


def write(folder, apps, users):
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    if apps is not None:
        (folder / 'apps.csv').write_text(apps, encoding='utf-8')
    if users is not None:
        (folder / 'users.csv').write_text(users, encoding='utf-8')
    return folder


def run(*args):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        rc = LL.main(list(args))
    return rc, buf.getvalue()


def part_offline():
    cases = [
        ('missing apps.csv', None, GOOD_USERS, 'apps.csv: file not found'),
        ('wrong header', GOOD_APPS.replace('short_code', 'code'), GOOD_USERS, 'header must be'),
        ('duplicate app name', GOOD_APPS + 'Test Finance,TF2,,\n', GOOD_USERS, 'appears twice'),
        ('duplicate short code', GOOD_APPS + 'Other,TFIN,,\n', GOOD_USERS, 'short_code TFIN appears twice'),
        ('bad short code', GOOD_APPS.replace('TFIN,Finance', '1-FIN,Finance'), GOOD_USERS, 'must be 2 to 10 letters'),
        ('unknown menu category', GOOD_APPS.replace('Setup: Year', 'Stuff: Year'), GOOD_USERS, 'is not a menu category'),
        ('angle bracket', GOOD_APPS.replace('Journal voucher', 'Journal <b>'), GOOD_USERS, 'are not allowed'),
        ('wrong value count', GOOD_APPS + 'Broken,XX\n', GOOD_USERS, 'values, expected 4'),
        ('unknown application of a user', GOOD_APPS, GOOD_USERS.replace('Unit A,TFIN', 'Unit A,NOPE'), 'unknown application'),
        ('duplicate username', GOOD_APPS, GOOD_USERS + 'ZZ_LD_ONE,Again,,,ALL\n', 'appears twice'),
        ('empty apps of a user', GOOD_APPS, GOOD_USERS.replace('Unit B,tfin', 'Unit B,'), 'apps is empty'),
        ('bad username', GOOD_APPS, GOOD_USERS.replace('ZZ_LD_TWO', 'ZZ LD TWO'), 'username'),
        ('empty users.csv', GOOD_APPS, 'username,full_name,designation,unit,apps\n', 'no data rows'),
        ('admin value not Y or N (module-v1)', GOOD_APPS,
         GOOD_USERS.replace('unit,apps\n', 'unit,apps,admin\n').replace('\n', ',N\n').replace('unit,apps,admin,N', 'unit,apps,admin')
         .replace('Unit A,ALL,N', 'Unit A,ALL,X'), 'admin must be Y or N'),
    ]
    for name, apps, users, expect in cases:
        folder = write(TMP / 'bad', apps, users)
        rc, out = run('--client', 'zz', '--check', '--no-db', '--dir', str(folder))
        check('refused: ' + name, rc == 1 and expect in out and 'nothing was loaded' in out and 'PLAN' not in out,
              out.strip().splitlines()[0][:120] if out.strip() else '')
    # ZZ user names are reserved for test users: refused for a real client
    folder = write(TMP / 'bad', GOOD_APPS, GOOD_USERS)
    rc, out = run('--client', 'ab', '--check', '--no-db', '--dir', str(folder))
    check('refused: ZZ user names for a real client', rc == 1 and 'reserved for temporary test users' in out, '')
    # every error is reported, not only the first
    folder = write(TMP / 'bad', GOOD_APPS + 'Test Finance,,,\nBad,1X,,\n', GOOD_USERS.replace('Unit A,TFIN', 'Unit A,NOPE'))
    rc, out = run('--client', 'zz', '--check', '--no-db', '--dir', str(folder))
    check('all errors are listed in one run', out.count('ERROR ') == 3, '%d errors' % out.count('ERROR '))
    # a good list
    folder = write(TMP / 'good', GOOD_APPS, GOOD_USERS)
    plan_file = TMP / 'plan.json'
    rc, out = run('--client', 'zz', '--check', '--no-db', '--dir', str(folder), '--json', str(plan_file))
    check('good list: check OK', rc == 0 and 'CHECK OK' in out, out.strip().splitlines()[-1] if out.strip() else '')
    plan = json.loads(plan_file.read_text(encoding='utf-8')) if plan_file.exists() else {'apps': [], 'roles': [], 'users': []}
    apps = {a['code']: a for a in plan['apps']}
    check('good list: codes ZZ_<short> and aliases ZZ-<short>, short code generated from the name',
          sorted(apps) == ['ZZ_TFIN', 'ZZ_TS'] and apps.get('ZZ_TFIN', {}).get('alias') == 'ZZ-TFIN', ', '.join(sorted(apps)))
    menus = {m['name']: m for m in apps.get('ZZ_TFIN', {}).get('menus', [])}
    want = {'Chart of accounts': 'MASTER', 'Journal voucher': 'TRANSACTION', 'Trial balance report': 'REPORT',
            'Voucher approval': 'APPROVAL', 'Year setup': 'SETUP'}
    check('good list: menu categories (prefix or guessed)', {k: v['category'] for k, v in menus.items()} == want,
          json.dumps({k: v['category'] for k, v in menus.items()}))
    check('good list: menu code and page alias from the name', menus.get('Journal voucher', {}).get('code') == 'JOURNAL_VOUCHER' and
          menus.get('Journal voucher', {}).get('alias') == 'JOURNAL-VOUCHER', '')
    check('good list: an application without menus gets the standard set (empty list for the package)',
          apps.get('ZZ_TS', {}).get('menus') == [], '')
    roles = {r['code']: r for r in plan['roles']}
    check('good list: one role per user group', sorted(roles) == ['ZZ_ACCESS_01', 'ZZ_ACCESS_02', 'ZZ_ACCESS_ALL'] and
          sorted(roles['ZZ_ACCESS_02']['apps']) == ['ZZ_TFIN', 'ZZ_TS'], ', '.join(sorted(roles)))
    users = {u['name']: u for u in plan['users']}
    check('good list: user names upper case; users with the same applications share a role',
          users.get('ZZ_LD_ONE', {}).get('roles') == users.get('ZZ_LD_TWO', {}).get('roles') == ['ZZ_ACCESS_01'], '')
    check('good list: no password field anywhere in the plan', 'password' not in json.dumps(plan).lower(), '')
    check('good list: without the admin column nobody gets ERP_ADMIN', all(u.get('admin') == 'N' for u in plan['users']), '')
    # module-v1: the optional column admin grants ERP_ADMIN
    users_admin = (GOOD_USERS.replace('unit,apps\n', 'unit,apps,admin\n').replace('Unit A,ALL\n', 'Unit A,ALL,Y\n')
                   .replace('Unit A,TFIN\n', 'Unit A,TFIN,N\n').replace('Unit B,tfin\n', 'Unit B,tfin,\n')
                   .replace('TFIN\n', 'TFIN,N\n'))
    folder = write(TMP / 'good', GOOD_APPS, users_admin)
    rc, out = run('--client', 'zz', '--check', '--no-db', '--dir', str(folder), '--json', str(plan_file))
    plan2 = json.loads(plan_file.read_text(encoding='utf-8')) if rc == 0 else {'users': []}
    admins = sorted(u['name'] for u in plan2['users'] if u.get('admin') == 'Y')
    check('good list: column admin Y grants ERP_ADMIN only to that user', rc == 0 and admins == ['ZZ_LD_ALL'],
          ', '.join(admins) or out.strip()[-120:])


def part_db():
    sql = LL.sqlcl
    LL.sqlcl('begin\n   ptl_loader_pkg.remove_client(p_client_code => \'zz\');\n   commit;\nend;\n/')
    folder = write(TMP / 'good', GOOD_APPS, GOOD_USERS)
    try:
        rc, out = run('--client', 'zz', '--apply', '--dir', str(folder))
        check('db: apply OK', rc == 0 and 'APPLIED' in out, out.strip().splitlines()[-1] if out.strip() else '')
        n = sql("select count(*) from ptl_app where app_code like 'ZZ\\_%' escape '\\' and is_active = 'Y';")
        check('db: 2 applications', n == ['2'], str(n))
        n = sql("select listagg(m.menu_code, ',') within group (order by m.display_seq) from ptl_menu m join ptl_app a on a.id = m.app_id "
                "where a.app_code = 'ZZ_TS';")
        check('db: the standard set for the application without menus', n == ['DASHBOARD,MASTERS,TRANSACTIONS,APPROVALS,REPORTS,SETUP'], str(n))
        n = sql("select count(*) from ptl_menu m join ptl_app a on a.id = m.app_id where a.app_code = 'ZZ_TFIN' and m.is_active = 'Y';")
        check('db: 5 menus of ZZ_TFIN', n == ['5'], str(n))
        n = sql("select listagg(u.user_name || '=' || r.role_code, ',') within group (order by u.user_name) from ptl_user u "
                "join ptl_user_role ur on ur.user_id = u.id join ptl_role r on r.id = ur.role_id where u.user_name like 'ZZ\\_LD\\_%' escape '\\';")
        check('db: users and their group roles', n == ['ZZ_LD_ALL=ZZ_ACCESS_ALL,ZZ_LD_BOTH=ZZ_ACCESS_02,ZZ_LD_ONE=ZZ_ACCESS_01,ZZ_LD_TWO=ZZ_ACCESS_01'], str(n))
        n = sql("select count(*) from ptl_user where user_name like 'ZZ\\_LD\\_%' escape '\\' and password_hash is not null;")
        check('db: no password set by a load', n == ['0'], str(n))
        n = sql("select count(*) from ptl_role_app ra join ptl_role r on r.id = ra.role_id where r.role_code like 'ZZ\\_ACCESS\\_%' escape '\\';")
        check('db: role access rows (1 + 2 + 2)', n == ['5'], str(n))
        sql("update ptl_app set icon_class = 'fa-star' where app_code = 'ZZ_TFIN';\ncommit;")
        # second load: menu renamed, a menu removed, the second application and one user left the lists
        apps2 = GOOD_APPS.replace('Journal voucher; ', 'Journal voucher; ').replace('Trial balance report; ', '') \
                         .replace('Test Stores,,Materials,\n', '').replace('Chart of accounts', 'Chart of accounts')
        users2 = GOOD_USERS.replace('ZZ_LD_BOTH,ZZ Loader Both,Manager,Unit C,Test Stores; TFIN\n', '') \
                           .replace('ZZ Loader One', 'ZZ Loader One Renamed')
        folder = write(TMP / 'good', apps2, users2)
        rc, out = run('--client', 'zz', '--apply', '--dir', str(folder))
        check('db: second load OK', rc == 0 and 'APPLIED' in out, out.strip().splitlines()[-1] if out.strip() else '')
        n = sql("select app_code || '=' || is_active from ptl_app where app_code like 'ZZ\\_%' escape '\\' order by app_code;")
        check('db: an application that left the list is deactivated', n == ['ZZ_TFIN=Y', 'ZZ_TS=N'], str(n))
        n = sql("select count(*) from ptl_menu m join ptl_app a on a.id = m.app_id where a.app_code = 'ZZ_TFIN' and m.is_active = 'Y';")
        check('db: a menu that left the list is deactivated', n == ['4'], str(n))
        n = sql("select icon_class from ptl_app where app_code = 'ZZ_TFIN';")
        check('db: an icon chosen after the first load is kept by a second load (D-135)', n == ['fa-star'], str(n))
        n = sql("select user_name || '=' || is_active || '=' || full_name from ptl_user where user_name in ('ZZ_LD_BOTH', 'ZZ_LD_ONE') order by 1;")
        check('db: a user who left the list is deactivated, a changed name is updated',
              n == ['ZZ_LD_BOTH=N=ZZ Loader Both', 'ZZ_LD_ONE=Y=ZZ Loader One Renamed'], str(n))
        n = sql("select count(*) from ptl_role where role_code like 'ZZ\\_ACCESS\\_%' escape '\\';")
        check('db: unused access roles are removed (2 left)', n == ['2'], str(n))
        # a list user who already holds another role is refused, nothing changes
        sql("insert into ptl_user_role (user_id, role_id) select u.id, r.id from ptl_user u cross join ptl_role r "
            "where u.user_name = 'ZZ_LD_TWO' and r.role_code = (select min(role_code) from ptl_role where role_code not like 'ZZ%');\ncommit;")
        before = sql("select count(*) || '/' || sum(ora_hash(full_name)) from ptl_user where user_name like 'ZZ\\_LD\\_%' escape '\\';")
        folder = write(TMP / 'good', apps2, users2.replace('ZZ Loader All', 'ZZ Loader All Changed'))
        rc, out = run('--client', 'zz', '--apply', '--dir', str(folder))
        after = sql("select count(*) || '/' || sum(ora_hash(full_name)) from ptl_user where user_name like 'ZZ\\_LD\\_%' escape '\\';")
        check('db: a user with a role outside the list is refused and nothing is loaded',
              rc == 1 and 'ZZ_LD_TWO' in out and before == after, out.strip().splitlines()[-1][:140] if out.strip() else '')
        sql("delete from ptl_user_role where user_id = (select id from ptl_user where user_name = 'ZZ_LD_TWO') and role_id in "
            "(select id from ptl_role where role_code not like 'ZZ%');\ncommit;")
        # the package refuses to remove a client that is not a test client
        try:
            sql("begin\n   ptl_loader_pkg.remove_client(p_client_code => 'ab');\nend;\n/")
            ok = False
        except LL.Refused as e:
            ok = 'ORA-20604' in str(e)
        check('db: remove_client refuses a real client', ok, '')
    finally:
        rc, out = run('--client', 'zz', '--remove')
        left = sql("select (select count(*) from ptl_app where app_code like 'ZZ\\_%' escape '\\') + "
                   "(select count(*) from ptl_user where user_name like 'ZZ\\_LD\\_%' escape '\\') + "
                   "(select count(*) from ptl_role where role_code like 'ZZ\\_ACCESS\\_%' escape '\\') from dual;")
        check('db: test client removed (0 rows left)', rc == 0 and left == ['0'], str(left))


def main():
    part_offline()
    if '--db' in sys.argv:
        part_db()
    shutil.rmtree(TMP, ignore_errors=True)
    print('SUMMARY ' + ('all PASS' if not fails else '%d FAIL' % fails))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
