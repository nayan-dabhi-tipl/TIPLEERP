#!/usr/bin/env python3
"""new_app.py - makes a business application from the core starter PTL-STARTER (Phase 03c T12, D-090, D-128).

Usage:
  python3 core/tools/new_app.py --code FIN --name "Finance & Accounts" --alias X-FIN --id <business id> --client x
                                [--out FOLDER] [--import] [--register --icon fa-bank --color "#RRGGBB" [--seq N]]
                                [--no-validate] [--no-db]

What it does:
  1. Checks: code (A-Z, 0-9, _), alias (upper case, not PTL-...), id in tools/apex_allowed_ids.txt and in the business range
     (base + 10 or more; the core ids are refused); the alias is not used by another application folder of this repository
     and, unless --no-db, the dictionary has no other application with this id or this alias (same id AND alias = rebuild).
  2. Copies core/apex/ptl-starter (without the manifest) to the output folder (default clients/<client>/apex/<alias lower>;
     refused when it exists and is not empty, so client work is never overwritten).
  3. Sets alias, name, APP_NAME, the value of APP_CODE and a new random checksum salt; PTL_STARTER_VERSION comes from the
     starter. Writes ptl-app.json (id, alias, code, client, starter version) for sync_apps.py.
  4. Validates with tools/apex_import.sh --validate-only (unless --no-validate).
  5. --import: imports with tools/apex_import.sh <id> <folder> (the only allowed import, CLAUDE.md section 7).
  6. --register: inserts the ptl_app row only when no row has this code or alias (never updates); needs --icon and --color.
No secret is read or written. Exit code 0 on success, 1 on a refused or failed step.
"""
import argparse
import json
import os
import pathlib
import re
import secrets
import shutil
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
ALLOWED = ROOT / 'tools' / 'apex_allowed_ids.txt'
IMPORT = ROOT / 'tools' / 'apex_import.sh'
from render_apex import DEFAULT_BASE  # noqa: E402  (the install parameter default of the id plan, D-078)
BUSINESS_OFFSET = 10
APP_SOURCES = ['core/apex', 'samples/*/apex', 'clients/*/apex']


class Refused(Exception):
    pass


def allowed_ids():
    ids = set()
    for raw in ALLOWED.read_text(encoding='utf-8').splitlines():
        line = raw.split('#', 1)[0].strip()
        if not line:
            continue
        a, _, b = line.partition('-')
        ids.update(range(int(a), int(b or a) + 1))
    return ids


def repo_aliases(exclude=None):
    """alias -> folder of every application source in the repository (application.apx first line)."""
    found = {}
    for pattern in APP_SOURCES:
        for apx in ROOT.glob(pattern + '/*/application.apx'):
            folder = apx.parent.resolve()
            if exclude is not None and folder == pathlib.Path(exclude).resolve():
                continue
            m = L.APP_START.match(apx.read_text(encoding='utf-8').split('\n', 1)[0])
            if m:
                found[m.group(1).upper()] = folder
    return found


def sqlcl(text):
    exe = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    script = 'set heading off\nset feedback off\nset pagesize 0\nset linesize 400\nset define off\n' + text + '\nexit\n'
    r = subprocess.run([exe, '-S', '-name', conn], input=script, capture_output=True, text=True, timeout=300)
    if r.returncode != 0 or re.search(r'ORA-\d+|SP2-\d+', r.stdout):
        raise Refused('database call failed: ' + ' '.join(r.stdout.split())[:200])
    return [l.strip() for l in r.stdout.splitlines() if l.strip()]


def q(text):
    return "'" + str(text).replace("'", "''") + "'"


def check_args(a):
    if not re.fullmatch(r'[A-Z][A-Z0-9_]{1,29}', a.code):
        raise Refused('--code must be upper case letters, digits or _ (2 to 30 characters): %s' % a.code)
    if not re.fullmatch(r'[A-Z][A-Z0-9-]{1,59}', a.alias):
        raise Refused('--alias must be upper case letters, digits or - : %s' % a.alias)
    if a.alias.startswith('PTL-'):
        raise Refused('--alias PTL-... is reserved for the core applications')
    if not re.fullmatch(r'[a-z][a-z0-9_]{1,19}', a.client):
        raise Refused('--client must be the lower-case client code: %s' % a.client)
    if not a.name.strip() or len(a.name) > 200:
        raise Refused('--name must be 1 to 200 characters')
    if a.id not in allowed_ids():
        raise Refused('id %d is not in tools/apex_allowed_ids.txt' % a.id)
    if a.id < DEFAULT_BASE + BUSINESS_OFFSET:
        raise Refused('id %d is a core application id (base + 0..3); business applications start at base + 10' % a.id)
    if a.register and (not a.icon or not a.color):
        raise Refused('--register needs --icon and --color')
    if a.color and not re.fullmatch(r'#[0-9A-Fa-f]{6}', a.color):
        raise Refused('--color must be #RRGGBB')


def check_unique(a, out):
    other = repo_aliases(exclude=out).get(a.alias)
    if other:
        raise Refused('alias %s is already used by the application folder %s' % (a.alias, other.relative_to(ROOT)))
    if a.no_db:
        print('NOTE --no-db: the dictionary was not asked whether id %d or alias %s is used' % (a.id, a.alias))
        return
    for line in sqlcl('select application_id || \'|\' || alias from apex_applications where application_id = %d '
                      'or alias = %s;' % (a.id, q(a.alias))):
        app_id, alias = line.split('|', 1)
        if int(app_id) == a.id and alias.upper() == a.alias:
            print('NOTE application %d %s exists: the copy rebuilds it' % (a.id, a.alias))
        elif int(app_id) == a.id:
            raise Refused('id %d is already used by the application %s' % (a.id, alias))
        else:
            raise Refused('alias %s is already used by the application %s' % (a.alias, app_id))


def make_copy(a, out):
    if out.exists() and any(out.iterdir()):
        raise Refused('output folder %s exists and is not empty (client work is never overwritten)' % out)
    # the theme coverage test page (module-v1 STEP 4) stays in the starter only
    shutil.copytree(L.STARTER, out, dirs_exist_ok=True,
                    ignore=shutil.ignore_patterns('starter-manifest.json', 'p09100-theme-coverage.apx'))
    apx = out / 'application.apx'
    _, items = L.split_application(apx.read_text(encoding='utf-8'))
    salt = secrets.token_hex(32).upper()
    new = []
    for key, text in items:
        if key == 'prop name':
            text = '    name: ' + a.name
        elif key == 'substitution APP_NAME':
            text = L._set_static_value(text, a.name)
        elif key == 'appSetting APP_CODE':
            text = L._set_static_value(text, a.code)
        elif key == 'sessionStateProtection':
            text = re.sub(r'checksumSalt: \S+', 'checksumSalt: ' + salt, text)
        new.append((key, text))
    apx.write_text(L.join_application(a.alias, new), encoding='utf-8')
    manifest = L.load_manifest()
    (out / 'ptl-app.json').write_text(json.dumps({
        'id': a.id, 'alias': a.alias, 'code': a.code, 'client': a.client,
        'starter_version': manifest['starter_version']}, indent=2) + '\n', encoding='utf-8')
    return salt


def run_import(app_id, out, validate_only):
    cmd = ['bash', str(IMPORT), str(app_id), str(out)] + (['--validate-only'] if validate_only else [])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=1200)
    ok = r.returncode == 0 and ('Validation successful' in r.stdout) and (validate_only or 'Import successful' in r.stdout)
    if not ok:
        raise Refused(('validation' if validate_only else 'import') + ' failed: ' + ' '.join((r.stdout + r.stderr).split())[-300:])


def register(a):
    """Adds the ptl_app row only when no row has this code or alias; never updates (D-087 upgrade rule 3 style).
    Phase 6 (D-177): a row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi); an application kept in
    the repository uses ptl_registry_pkg.add_repo_app (checks the code, the alias and the App ID, writes the change
    log)."""
    where = 'app_code = %s or upper(apex_app_alias) = %s' % (q(a.code), q(a.alias))
    if int(sqlcl('select count(*) from ptl_app where %s;' % where)[0]) > 0:
        return 'row exists, unchanged (never updated)'
    seq = str(a.seq) if a.seq else 'null'
    sqlcl('declare\n   l_id  ptl_app.id%%type;\n   l_seq ptl_app.display_seq%%type := %s;\nbegin\n'
          '   if l_seq is null then\n      select coalesce(max(p.display_seq), 0) + 10 into l_seq from ptl_app p;\n'
          '   end if;\n'
          '   l_id := ptl_registry_pkg.add_repo_app(\n      p_app_code       => %s,\n      p_app_name       => %s,\n'
          '      p_apex_app_alias => %s,\n      p_icon_class     => %s,\n      p_color_hex      => %s,\n'
          '      p_display_seq    => l_seq,\n      p_apex_app_id    => %d\n   );\n   commit;\nend;\n/' % (
              seq, q(a.code), q(a.name), q(a.alias), q(a.icon), q(a.color), a.id))
    return 'row added (ptl_registry_pkg.add_repo_app)'


def main(argv=None):
    ap = argparse.ArgumentParser(description='Make a business application from PTL-STARTER.')
    ap.add_argument('--code', required=True)
    ap.add_argument('--name', required=True)
    ap.add_argument('--alias', required=True)
    ap.add_argument('--id', required=True, type=int)
    ap.add_argument('--client', required=True)
    ap.add_argument('--out')
    ap.add_argument('--import', dest='do_import', action='store_true')
    ap.add_argument('--register', action='store_true')
    ap.add_argument('--icon')
    ap.add_argument('--color')
    ap.add_argument('--seq', type=int)
    ap.add_argument('--no-validate', action='store_true')
    ap.add_argument('--no-db', action='store_true')
    a = ap.parse_args(argv)
    a.code, a.alias = a.code.upper(), a.alias.upper()
    out = pathlib.Path(a.out) if a.out else ROOT / 'clients' / a.client / 'apex' / a.alias.lower()
    out = out if out.is_absolute() else (pathlib.Path.cwd() / out)
    try:
        check_args(a)
        check_unique(a, out)
        make_copy(a, out)
        print('copied the starter to %s (alias %s, code %s, new checksum salt)' % (out, a.alias, a.code))
        if not a.no_validate:
            run_import(a.id, out, validate_only=True)
            print('validated')
        if a.do_import:
            run_import(a.id, out, validate_only=False)
            print('imported as %d' % a.id)
        if a.register:
            print('ptl_app: ' + register(a))
    except Refused as e:
        print('REFUSED ' + str(e))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
