#!/usr/bin/env python3
"""load_client_lists.py - loads a client's application list and user list, all or nothing (demo-ready T05, D-132).

Usage:
  python3 core/tools/load_client_lists.py --client <code> --check         validate and print the plan; changes nothing
  python3 core/tools/load_client_lists.py --client <code> --apply         validate, then load in one transaction
  python3 core/tools/load_client_lists.py --client zz --remove            remove a TEST client (zz...) again
  options: --dir FOLDER (default clients/<client>), --json FILE (also write the plan as JSON), --no-db (check only,
           without the database checks; used by the unit tests)

Files (UTF-8, comma separated, first line = header; empty lines and lines starting with # are ignored):
  apps.csv   app_name, short_code, category, menus
             short_code: optional, 2 to 10 letters or digits, generated from the name when empty; the application
             gets app_code <CLIENT>_<SHORT> and alias <CLIENT>-<SHORT>. category: free text (the description shown on
             the portal). menus: menu names separated by ; - a name may start with a menu category and a colon
             ("Masters: Item master"); without it the category is guessed from words in the name (printed by --check).
             No menus: the standard set (Dashboard, Masters, Transactions, Approvals, Reports, Setup).
  users.csv  username, full_name, designation, unit, apps [, admin]
             apps: short codes or application names separated by ;, or ALL. Users with the same set of applications
             share one role <CLIENT>_ACCESS_nn (ALL: <CLIENT>_ACCESS_ALL). admin (optional column, module-v1): Y grants
             the core role ERP_ADMIN (the Admin Console); the loader never takes ERP_ADMIN away (that is done in the
             Admin Console, which protects the last administrator).
Everything is validated first; on any error nothing is loaded and every error is printed with its file and line.
Passwords are never part of the lists (clients/<client>/database/scripts/set_demo_passwords.sql, typed by the lead).
Exit code 0 = OK, 1 = refused or failed.
"""
import argparse
import csv
import json
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
APPS_HEADER = ['app_name', 'short_code', 'category', 'menus']
USERS_HEADER = ['username', 'full_name', 'designation', 'unit', 'apps']
OPTIONAL_COLUMNS = {'users.csv': ['admin']}
CATEGORIES = ['MASTER', 'TRANSACTION', 'APPROVAL', 'REPORT', 'SETUP']
# menu category guessed from words of the menu name (first match wins); anything else is a transaction
GUESS = [
    ('APPROVAL', r'approv|authori[sz]|sanction'),
    ('REPORT', r'report|register|summary|statement|analysis|dashboard|\bmis\b|ageing|aging|status|history|enquiry|inquiry'),
    ('SETUP', r'setup|set up|setting|config|parameter|admin|\brole|\buser'),
    ('MASTER', r'master|\blist of\b|catalog|chart of'),
]
# icon of an application guessed from words of its name or category (Font APEX classes, data, CLAUDE.md section 7)
APP_ICONS = [
    (r'financ|account|ledger|budget', 'fa-calculator'), (r'purchas|procure|vendor|supplier', 'fa-shopping-cart'),
    (r'inventor|store|stock|warehouse|material', 'fa-cubes'), (r'sales|market|customer|order', 'fa-tag'),
    (r'\bhr\b|human|employee|personnel|attendance', 'fa-users'), (r'payroll|salary|wage', 'fa-money'),
    (r'production|plant|manufactur|process', 'fa-industry'), (r'quality|\bqc\b|\bqa\b|lab', 'fa-flask'),
    (r'maint|engineer|asset|equipment', 'fa-wrench'), (r'transport|logistic|dispatch|fleet|vehicle', 'fa-truck'),
    (r'project', 'fa-briefcase'), (r'report|mis|analytic|dashboard', 'fa-bar-chart'),
    (r'safety|health|environment|ehs', 'fa-shield'), (r'admin|setup|system', 'fa-cog'), (r'power|energy|utility', 'fa-bolt'),
    (r'sugar|chemical|fertili|agri|farm', 'fa-leaf'), (r'legal|compliance|contract', 'fa-gavel'),
    (r'document|dms|file', 'fa-folder-open'), (r'travel|visitor|gate', 'fa-id-badge'),
]
DEFAULT_APP_ICON = 'fa-cube'
RESERVED_PAGE_ALIASES = {'HOME', 'LOGIN', 'COMING-SOON', 'CHANGE-PASSWORD', 'CHANGE_PASSWORD'}
SHORT_RE = re.compile(r'[A-Z][A-Z0-9]{1,9}')
USER_RE = re.compile(r'[A-Z][A-Z0-9_.@-]{1,59}')


class Refused(Exception):
    pass


def sqlcl(text):
    exe = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    script = ('set heading off\nset feedback off\nset pagesize 0\nset linesize 400\nset define off\n'
              'whenever sqlerror exit failure rollback\n' + text + '\nexit\n')
    r = subprocess.run([exe, '-S', '-name', conn], input=script, capture_output=True, text=True, timeout=600)
    if r.returncode != 0 or re.search(r'ORA-\d+|SP2-\d+|PLS-\d+', r.stdout):
        msg = ' '.join(r.stdout.split())
        m = re.search(r'ORA-2060\d: [^O]*', msg)
        raise Refused('database refused: ' + (m.group(0) if m else msg[:300]))
    return [l.strip() for l in r.stdout.splitlines() if l.strip()]


def q(text):
    return "'" + str(text).replace("'", "''") + "'"


def read_csv(path, header, errors):
    """rows as (line number, dict); a wrong header is one error and no rows."""
    if not path.exists():
        errors.append('%s: file not found' % path)
        return []
    rows = []
    with path.open(encoding='utf-8-sig', newline='') as f:
        lines = [(i + 1, l) for i, l in enumerate(f.read().splitlines())]
    body = [(n, l) for n, l in lines if l.strip() and not l.lstrip().startswith('#')]
    if not body:
        errors.append('%s: empty file' % path.name)
        return []
    head = [h.strip().lower() for h in next(csv.reader([body[0][1]]))]
    optional = OPTIONAL_COLUMNS.get(path.name, [])
    if head[:len(header)] == header and head[len(header):] == optional[:len(head) - len(header)]:
        header = head
    if head != header:
        errors.append('%s line %d: header must be %s (found %s)' % (path.name, body[0][0], ','.join(header), ','.join(head)))
        return []
    for n, l in body[1:]:
        vals = next(csv.reader([l]))
        if len(vals) != len(header):
            errors.append('%s line %d: %d values, expected %d (a value with a comma needs "quotes")' % (path.name, n, len(vals), len(header)))
            continue
        cleaned = [re.sub(r'\s+', ' ', v).strip() for v in vals]
        bad = [v for v in cleaned if re.search(r'[\x00-\x1f<>]', v)]
        if bad:
            errors.append('%s line %d: the characters < > and control characters are not allowed' % (path.name, n))
            continue
        rows.append((n, dict(zip(header, cleaned))))
    if not rows:
        errors.append('%s: no data rows' % path.name)
    return rows


def code_of(name, max_len):
    c = re.sub(r'[^A-Z0-9]+', '_', name.upper()).strip('_')
    if not c or not c[0].isalpha():
        c = 'M_' + c
    return c[:max_len].rstrip('_')


def short_from_name(name):
    words = [w for w in re.split(r'[^A-Za-z0-9]+', name) if w and w.lower() not in ('and', 'of', 'the', '&')]
    s = ''.join(w[0] for w in words).upper()
    if len(s) < 2 or not s[0].isalpha():
        s = re.sub(r'[^A-Z0-9]', '', name.upper())[:4]
    return s[:6]


def guess_category(name):
    low = name.lower()
    for cat, pattern in GUESS:
        if re.search(pattern, low):
            return cat
    return 'TRANSACTION'


def category_of(prefix, cat_names):
    p = prefix.strip().upper()
    for code, cname in cat_names.items():
        if p in (code, cname.upper(), code + 'S') or cname.upper().rstrip('S') == p.rstrip('S'):
            return code
    return None


def app_icon(name, category):
    low = (name + ' ' + category).lower()
    for pattern, icon in APP_ICONS:
        if re.search(pattern, low):
            return icon
    return DEFAULT_APP_ICON


def build_plan(client, folder, cat_names, palette):
    errors, notes = [], []
    up = client.upper()
    apps_rows = read_csv(folder / 'apps.csv', APPS_HEADER, errors)
    users_rows = read_csv(folder / 'users.csv', USERS_HEADER, errors)
    apps, by_key, shorts, names = [], {}, set(), set()
    for n, r in apps_rows:
        where = 'apps.csv line %d' % n
        name = r['app_name']
        if not name or len(name) > 200:
            errors.append('%s: app_name is required (at most 200 characters)' % where)
            continue
        if name.lower() in names:
            errors.append('%s: app_name "%s" appears twice' % (where, name))
            continue
        names.add(name.lower())
        short = r['short_code'].upper()
        if short:
            if not SHORT_RE.fullmatch(short):
                errors.append('%s: short_code "%s" must be 2 to 10 letters or digits, starting with a letter' % (where, short))
                continue
            if short in shorts:
                errors.append('%s: short_code %s appears twice' % (where, short))
                continue
        else:
            base = short_from_name(name)
            short, i = base, 2
            while short in shorts or any(x for x in apps_rows if x[1]['short_code'].upper() == short):
                short, i = base[:8] + str(i), i + 1
            notes.append('%s: short_code generated: %s' % (where, short))
        shorts.add(short)
        if len(r['category']) > 1000:
            errors.append('%s: category is too long' % where)
            continue
        menus, mcodes = [], set()
        items = [m.strip() for m in r['menus'].split(';') if m.strip()]
        for i, item in enumerate(items):
            cat = None
            mname = item
            if ':' in item:
                pre, rest = item.split(':', 1)
                cat = category_of(pre, cat_names)
                if cat is None:
                    errors.append('%s: menu "%s": "%s" is not a menu category (%s)' % (where, item, pre.strip(), ', '.join(cat_names.values())))
                    continue
                mname = rest.strip()
            if not mname or len(mname) > 200:
                errors.append('%s: menu "%s": name is required (at most 200 characters)' % (where, item))
                continue
            if cat is None:
                cat = guess_category(mname)
            mcode = code_of(mname, 50)
            base, k = mcode, 2
            while mcode in mcodes:
                mcode, k = base[:46] + '_' + str(k), k + 1
            mcodes.add(mcode)
            alias = mcode.replace('_', '-')
            if alias in RESERVED_PAGE_ALIASES:
                alias += '-PAGE'
            menus.append({'code': mcode, 'name': mname, 'category': cat, 'alias': alias, 'seq': (i + 1) * 10})
        app = {'code': up + '_' + short, 'name': name, 'alias': up + '-' + short, 'description': r['category'] or None,
               'icon': app_icon(name, r['category']), 'color': palette[len(apps) % len(palette)] if palette else None,
               'seq': (len(apps) + 1) * 10, 'menus': menus, 'short': short}
        apps.append(app)
        by_key[short] = app
        by_key[name.lower()] = app
    roles, users, groups, unames = [], [], {}, set()
    for n, r in users_rows:
        where = 'users.csv line %d' % n
        uname = r['username'].upper()
        if not USER_RE.fullmatch(uname):
            errors.append('%s: username "%s" must be 2 to 60 letters, digits or _ . @ -, starting with a letter' % (where, r['username']))
            continue
        if uname.startswith('ZZ') and not client.startswith('zz'):
            errors.append('%s: username %s: ZZ... names are reserved for temporary test users' % (where, uname))
            continue
        if uname in unames:
            errors.append('%s: username %s appears twice' % (where, uname))
            continue
        unames.add(uname)
        if not r['full_name'] or len(r['full_name']) > 200 or len(r['designation']) > 200 or len(r['unit']) > 200:
            errors.append('%s: full_name is required; full_name, designation and unit at most 200 characters' % where)
            continue
        wanted = [a.strip() for a in r['apps'].split(';') if a.strip()]
        if not wanted:
            errors.append('%s: apps is empty (short codes or names separated by ;, or ALL)' % where)
            continue
        if len(wanted) == 1 and wanted[0].upper() == 'ALL':
            key = 'ALL'
            codes = [a['code'] for a in apps]
        else:
            codes, missing = [], []
            for w in wanted:
                a = by_key.get(w.upper()) or by_key.get(w.lower())
                if a is None:
                    missing.append(w)
                elif a['code'] not in codes:
                    codes.append(a['code'])
            if missing:
                errors.append('%s: unknown application(s) %s (use a short_code or app_name of apps.csv, or ALL)' % (where, ', '.join(missing)))
                continue
            key = ','.join(sorted(codes))
        if key not in groups:
            rcode = up + '_ACCESS_ALL' if key == 'ALL' else '%s_ACCESS_%02d' % (up, len([g for g in groups if g != 'ALL']) + 1)
            shorts_txt = 'all applications' if key == 'ALL' else ', '.join(c.split('_', 1)[1] for c in codes)
            groups[key] = {'code': rcode, 'name': ('Access: ' + shorts_txt)[:200], 'apps': codes}
            roles.append(groups[key])
        admin = (r.get('admin') or 'N').upper()
        if admin not in ('Y', 'N'):
            errors.append('%s: admin must be Y or N (or empty)' % where)
            continue
        users.append({'name': uname, 'fullName': r['full_name'], 'designation': r['designation'] or None,
                      'unit': r['unit'] or None, 'roles': [groups[key]['code']], 'admin': admin})
    if apps_rows and palette is not None and not palette:
        errors.append('no application colours found in the database (ptl_app) to use for the new applications')
    plan = {'apps': [{k: v for k, v in a.items() if k != 'short'} for a in apps], 'roles': roles, 'users': users}
    return plan, errors, notes


def db_facts():
    cats = {}
    for line in sqlcl("select category_code || '|' || category_name from ptl_menu_category order by display_seq;"):
        c, n = line.split('|', 1)
        cats[c] = n
    palette = sqlcl("select color_hex from (select color_hex, min(display_seq) s from ptl_app group by color_hex) order by s;")
    return cats, palette


def db_checks(client, plan):
    errors = []
    up = client.upper()
    names = [u['name'] for u in plan['users']]
    for i in range(0, len(names), 200):
        part = ','.join(q(n) for n in names[i:i + 200])
        for line in sqlcl("select distinct u.user_name || '|' || r.role_code from ptl_user u join ptl_user_role ur on ur.user_id = u.id "
                          "join ptl_role r on r.id = ur.role_id where u.user_name in (%s) and r.role_code not like %s escape '\\';"
                          % (part, q(up + '\\_ACCESS\\_%'))):
            n, role = line.split('|', 1)
            errors.append('users.csv: username %s already exists with role %s (not a user of this list)' % (n, role))
    for a in plan['apps']:
        for line in sqlcl("select app_code from ptl_app where upper(apex_app_alias) = %s and app_code <> %s;" % (q(a['alias']), q(a['code']))):
            errors.append('apps.csv: alias %s is already used by application %s' % (a['alias'], line))
    return errors


def print_plan(plan, notes):
    print('PLAN %d application(s), %d role(s), %d user(s)' % (len(plan['apps']), len(plan['roles']), len(plan['users'])))
    for a in plan['apps']:
        menus = a['menus']
        print('  APP  %-14s %-18s %s  [%s] %s' % (a['code'], a['alias'], a['name'], a['description'] or '-', a['icon']))
        if not menus:
            print('       menus: standard set (Dashboard, Masters, Transactions, Approvals, Reports, Setup)')
        for m in menus:
            print('       %-12s %s  (%s)' % (m['category'], m['name'], m['alias']))
    for r in plan['roles']:
        print('  ROLE %-16s %d application(s): %s' % (r['code'], len(r['apps']), r['name']))
    for u in plan['users']:
        print('  USER %-16s %s  %s%s' % (u['name'], u['fullName'], u['roles'][0],
                                        ' + ERP_ADMIN' if u.get('admin') == 'Y' else ''))
    for n in notes:
        print('  NOTE ' + n)


def apply_plan(client, plan):
    doc = json.dumps(plan, ensure_ascii=True, separators=(',', ':'))
    chunks = [doc[i:i + 2000] for i in range(0, len(doc), 2000)]
    lines = ['declare', '   l_lists clob;', 'begin', '   dbms_lob.createtemporary(l_lists, true);']
    lines += ['   dbms_lob.append(l_lists, %s);' % q(c) for c in chunks]
    lines += ['   ptl_loader_pkg.apply_lists(p_client_code => %s, p_lists => l_lists);' % q(client), '   commit;', 'end;', '/',
              "select 'LOADED ' || count(*) from ptl_app where app_code like %s escape '\\' and is_active = 'Y';" % q(client.upper() + '\\_%')]
    return sqlcl('\n'.join(lines))


def main(argv=None):
    ap = argparse.ArgumentParser(description='Load the application and user lists of a client.')
    ap.add_argument('--client', required=True)
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', action='store_true')
    mode.add_argument('--apply', action='store_true')
    mode.add_argument('--remove', action='store_true')
    ap.add_argument('--dir')
    ap.add_argument('--json')
    ap.add_argument('--no-db', action='store_true')
    a = ap.parse_args(argv)
    try:
        if not re.fullmatch(r'[a-z][a-z0-9]{1,9}', a.client):
            raise Refused('--client must be 2 to 10 lower-case letters or digits: %s' % a.client)
        if a.remove:
            if not a.client.startswith('zz'):
                raise Refused('--remove is only allowed for a test client (zz...)')
            sqlcl('begin\n   ptl_loader_pkg.remove_client(p_client_code => %s);\n   commit;\nend;\n/' % q(a.client))
            print('REMOVED test client %s' % a.client)
            return 0
        if a.apply and a.no_db:
            raise Refused('--apply needs the database')
        folder = pathlib.Path(a.dir) if a.dir else ROOT / 'clients' / a.client
        if a.no_db:
            cats = {c: c.title() + 's' for c in CATEGORIES}
            cats.update({'SETUP': 'Setup'})
            palette = None
        else:
            cats, palette = db_facts()
        plan, errors, notes = build_plan(a.client, folder, cats, palette)
        if not errors and not a.no_db:
            errors = db_checks(a.client, plan)
        if errors:
            for e in errors:
                print('ERROR ' + e)
            raise Refused('%d error(s); nothing was loaded' % len(errors))
        print_plan(plan, notes)
        if a.json:
            pathlib.Path(a.json).write_text(json.dumps(plan, indent=1), encoding='utf-8')
        if a.apply:
            out = apply_plan(a.client, plan)
            print(out[-1] if out else 'LOADED')
            print('APPLIED (one transaction, committed)')
        else:
            print('CHECK OK (nothing was changed)')
    except Refused as e:
        print('REFUSED ' + str(e))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
