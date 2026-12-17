#!/usr/bin/env python3
"""pull_app.py - copies an application made with Register application into the repository (Phase 7B, D-180).

Usage:
  python3 core/tools/pull_app.py <APP_CODE> [--client CODE] [--check] [--overwrite] [--no-ddl]

What it does:
  1. Reads the application from the registry (ptl_app). It must be SETUP, LIVE or DISABLED, its APEX application must exist
     and be a copy of the starter. An application that new_app.py made in the repository is refused.
  2. Exports it as APEXlang into clients/<client>/apex/<alias lower>/, the folder new_app.py would use. The core-owned parts
     are written from core/apex/ptl-starter, so the folder has the same form as every other application and sync_apps.py
     works on it; the pages and components of the application are the export, unchanged. ptl-app.json records id, alias,
     code, client, starter version, the schema and a hash of the folder.
  3. Writes the DDL of the objects in its own schema into clients/<client>/database/<schema lower>/ (one file per object:
     tables/, views/, packages/ ...). The robot reads it (no password); the DB administrator runs
     core/database/admin_setup/upgrade_robot_002.sql once for that. Without it the application is pulled and a note says so.
  4. Validates the folder (tools/apex_import.sh --validate-only) and records the pull in the registry: source REPO, time and
     folder. The application in the database is not changed. Nothing is committed to Git.

Pulling again: safe when nobody changed the folder since the last pull or sync. When somebody did, the files that would
change are listed and nothing is written; --overwrite takes the database version, but only when Git has the changes (an
uncommitted change is always refused).
--client     the folder below clients/ (not needed while there is only one)
--check      list what would change, write nothing
--no-ddl     only the APEX application
Exit code 0 on success, 1 when refused or failed.
"""
import argparse
import json
import pathlib
import re
import shutil
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import portal_apps as P  # noqa: E402
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
PULL_WORK = ROOT / 'build' / 'apex' / 'pull'
DDL_META = 'ptl-schema.json'
# object type -> (folder, file name ending)
DDL_FILES = {
    'SEQUENCE': ('sequences', '.sql'), 'TABLE': ('tables', '.sql'), 'REF_CONSTRAINT': ('constraints', '_fk.sql'),
    'INDEX': ('indexes', '.sql'), 'VIEW': ('views', '.sql'), 'MATERIALIZED VIEW': ('materialized_views', '.sql'),
    'TYPE': ('types', '.sql'), 'TYPE BODY': ('types', '_body.sql'), 'PACKAGE': ('packages', '.pks'),
    'PACKAGE BODY': ('packages', '.pkb'), 'PROCEDURE': ('procedures', '.sql'), 'FUNCTION': ('functions', '.sql'),
    'TRIGGER': ('triggers', '.sql'), 'SYNONYM': ('synonyms', '.sql')}


class Refused(Exception):
    pass


def rel(path):
    return path.relative_to(ROOT).as_posix()


def client_folder(code):
    if code:
        if not re.fullmatch(r'[a-z][a-z0-9_]{1,19}', code):
            raise Refused('--client must be the lower-case client code: %s' % code)
        if not (ROOT / 'clients' / code).is_dir():
            raise Refused('clients/%s does not exist' % code)
        return ROOT / 'clients' / code
    found = sorted(p for p in (ROOT / 'clients').iterdir() if p.is_dir())
    if len(found) != 1:
        raise Refused('say which client: --client ' + ' or '.join(p.name for p in found))
    return found[0]


def differences(old, new, meta_name):
    """Files that are new, changed or gone in new against old."""
    def files(folder):
        return {p.relative_to(folder).as_posix(): p.read_bytes() for p in folder.rglob('*')
                if p.is_file() and p.name != meta_name} if folder.is_dir() else {}
    a, b = files(old), files(new)
    return ['%s %s' % ('new    ' if n not in a else 'removed' if n not in b else 'changed', n)
            for n in sorted(set(a) | set(b)) if a.get(n) != b.get(n)]


def uncommitted(folder):
    r = subprocess.run(['git', '-C', str(ROOT), 'status', '--porcelain', '--untracked-files=all', '--', str(folder)],
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise Refused('git status failed: ' + r.stderr.strip()[:200])
    return bool(r.stdout.strip())


def assert_replaceable(folder, as_pulled, changes, overwrite):
    """Nothing that somebody wrote in the repository is lost."""
    if not folder.exists() or as_pulled or not changes:
        return
    listed = '\n  '.join(changes[:40]) + ('\n  ... %d more' % (len(changes) - 40) if len(changes) > 40 else '')
    if uncommitted(folder):
        raise Refused('%s has changes that are not committed. Commit them (or undo them) first. The pull would write:\n  %s'
                      % (rel(folder), listed))
    if not overwrite:
        raise Refused('%s was changed in the repository since the last pull. Import it if the repository is right '
                      '(tools/apex_import.sh), or run again with --overwrite to take the version of the database (Git keeps '
                      'the old one). The pull would write:\n  %s' % (rel(folder), listed))


def replace_folder(source, target):
    if target.exists():
        shutil.rmtree(target)
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(source, target)


def make_app_copy(row, client, manifest):
    """The export in the form of the repository, in a working folder."""
    work = P.export_app(row['id'], PULL_WORK / row['alias'].lower(), manifest)
    version = P.starter_version(work)
    if version is None:
        raise Refused('%s is not a copy of PTL-STARTER (a linked application), so the repository tools can not keep it up '
                      'to date. Make the application with Register application or new_app.py.' % row['alias'])
    before = L.client_fingerprint(work, manifest)
    L.rewrite_core(work, L.STARTER, manifest)
    if before != L.client_fingerprint(work, manifest):
        raise Refused('the pages or values of the application would change in the form of the repository; nothing written')
    P.write_meta(work, {
        'id': int(row['id']), 'alias': row['alias'].upper(), 'code': row['code'], 'client': client.name,
        'starter_version': manifest['starter_version'], 'source': 'PORTAL', 'schema': row['schema'] or None,
        'pulled_on': row['now'] + ' UTC'})
    P.write_pulled_hash(work)
    if version != manifest['starter_version']:
        print('NOTE  the application has starter %s, the folder now %s: import it with sync_apps.py --apply --import --app %s'
              % (version, manifest['starter_version'], rel(client / 'apex' / row['alias'].lower())))
    return work


def make_ddl_copy(schema):
    """One file per object in a working folder; returns (folder, objects the robot could not read)."""
    work = PULL_WORK.parent.parent / 'pull-ddl' / schema.lower()
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    failed = []
    for item in json.loads(P.schema_ddl(schema)):
        if item.get('error') or not item.get('ddl'):
            failed.append('%s %s: %s' % (item['type'], item['name'], item.get('error') or 'empty'))
            continue
        folder, ending = DDL_FILES[item['type']]
        path = work / folder / (re.sub(r'[^a-z0-9_$#]', '_', item['name'].lower()) + ending)
        if path.exists():
            raise Refused('two objects of %s would get the same file name %s' % (schema, path.name))
        path.parent.mkdir(exist_ok=True)
        lines = [line.rstrip() for line in item['ddl'].replace('\r', '').strip('\n ').split('\n')]
        path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    (work / DDL_META).write_text(json.dumps({
        'schema': schema, 'note': 'written by core/tools/pull_app.py; without table data, database links and jobs',
        'pulled_sha256': ddl_hash(work)}, indent=2) + '\n', encoding='utf-8')
    return work, failed


def ddl_hash(folder):
    return L.sha('\n'.join('%s %s' % (p.relative_to(folder).as_posix(), L.sha(p.read_bytes()))
                           for p in sorted(folder.rglob('*')) if p.is_file() and p.name != DDL_META))


def ddl_as_pulled(folder):
    meta = folder / DDL_META
    return meta.exists() and json.loads(meta.read_text(encoding='utf-8')).get('pulled_sha256') == ddl_hash(folder)


def mark_pulled(row, folder):
    P.run_sql('begin\n   ptl_registry_pkg.mark_pulled(\n      p_app_code  => %s,\n      p_repo_path => %s,\n'
              "      p_pulled_on => from_tz(to_timestamp(%s, 'YYYY-MM-DD HH24:MI:SS'), 'UTC')\n   );\n   commit;\nend;\n/"
              % (P.q(row['code']), P.q(rel(folder)), P.q(row['now'])), repeat=False)


def pull(a):
    manifest = L.load_manifest()
    row = P.by_code(a.code)
    reason = P.not_ready(row)
    if reason:
        raise Refused('%s can not be pulled: %s' % (a.code, reason))
    if not re.fullmatch(r'[A-Z][A-Z0-9-]{1,59}', row['alias'].upper()) or row['alias'].upper().startswith('PTL-'):
        raise Refused('the alias %s does not fit a folder of the repository' % row['alias'])
    client = client_folder(a.client)
    target = client / 'apex' / row['alias'].lower()
    if row['source'] == 'REPO' and not row['pulled']:
        raise Refused('%s is kept in the repository already (it was not made with Register application)' % row['code'])

    print('%s: exporting application %s ...' % (row['code'], row['id']))
    work = make_app_copy(row, client, manifest)
    changes = differences(target, work, 'ptl-app.json')
    ddl_target = client / 'database' / row['schema'].lower() if row['schema'] else None
    ddl_work, ddl_changes = None, []
    if a.no_ddl:
        print('NOTE  schema objects left out (--no-ddl)')
    elif not row['schema'] or P.rows("select 'ROW|' || ptl_registry_pkg.made_by_portal(%s) from dual;"
                                     % P.q(row['schema']), ('made',))[0]['made'] != 'Y':
        print('NOTE  the application has no schema of its own: no schema objects to export')
    elif not P.robot_can_read():
        print('NOTE  the objects of schema %s were NOT exported: the DB administrator runs '
              'core/database/admin_setup/upgrade_robot_002.sql once, then pull again' % row['schema'])
    else:
        ddl_work, failed = make_ddl_copy(row['schema'])
        ddl_changes = differences(ddl_target, ddl_work, DDL_META)
        for line in failed:
            print('NOTE  not exported: ' + line)

    if a.check:
        for folder, found in ((target, changes), (ddl_target, ddl_changes)):
            for line in found:
                print('  %s  (%s)' % (line, rel(folder)))
        print('CHECK %d file(s) would change; nothing written' % (len(changes) + len(ddl_changes)))
        return
    # both folders are checked before one of them is written
    assert_replaceable(target, P.is_as_pulled(target), changes, a.overwrite)
    if ddl_work:
        assert_replaceable(ddl_target, ddl_as_pulled(ddl_target), ddl_changes, a.overwrite)
    P.run_import(row['id'], work, validate_only=True)
    print('validated')
    replace_folder(work, target)
    print('written  %s (%d file(s) changed)' % (rel(target), len(changes)))
    if ddl_work:
        replace_folder(ddl_work, ddl_target)
        print('written  %s (%d file(s) changed)' % (rel(ddl_target), len(ddl_changes)))
    mark_pulled(row, target)
    print('recorded in the portal: in repo, %s' % rel(target))
    print('Now look at the files and commit them: git add %s%s' % (
        rel(target), ' ' + rel(ddl_target) if ddl_work else ''))


def main(argv=None):
    ap = argparse.ArgumentParser(description='Copy an application made with Register application into the repository.')
    ap.add_argument('code', metavar='APP_CODE')
    ap.add_argument('--client')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--overwrite', action='store_true')
    ap.add_argument('--no-ddl', action='store_true')
    a = ap.parse_args(argv)
    a.code = a.code.strip().upper()
    try:
        pull(a)
    except (Refused, P.PortalError, L.StarterError) as e:
        print('REFUSED ' + str(e))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
