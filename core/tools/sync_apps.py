#!/usr/bin/env python3
"""sync_apps.py - keeps business applications in step with the core starter, core-owned parts only (Phase 03c T13, D-128,
D-129).

Usage:
  python3 core/tools/sync_apps.py --check [--app FOLDER]... [--no-db]
  python3 core/tools/sync_apps.py --apply [--app FOLDER]... [--no-validate] [--import] [--no-db]
  python3 core/tools/sync_apps.py --c04-globs [--app FOLDER]...

Applications: the folders given with --app, otherwise every folder under samples/*/apex and clients/*/apex that has a
ptl-app.json (written by new_app.py). The id of an application comes from its ptl-app.json, otherwise from the dictionary
(by alias).

--check   For every application: the core-owned parts of core/apex/ptl-starter/starter-manifest.json are rewritten in a
          temporary copy; every path that would change is drift (old css or js version, changed security header, changed
          Page 0, an old static file ...). Unless --no-db, the dictionary is asked whether a subscribed component of the
          imported application needs a refresh. Exit 1 when anything drifted.
--apply   Rewrites the core-owned parts in place (starter_lib.rewrite_core), proves with the client fingerprint that no
          client page, client component or client value changed (otherwise the folder is put back and the run fails),
          validates (tools/apex_import.sh --validate-only) and with --import imports (tools/apex_import.sh <id> <folder>).
--c04-globs  Prints the globs "<alias>/<path>" of the core-owned parts, for check C-04 after a sync:
          core/tools/check_c04_apps.sh compare <label> $(python3 core/tools/sync_apps.py --c04-globs | sed 's/^/--allow /')
Client pages are never touched. No secret is read or written. Exit code 0 when everything is in step (or was synced).
"""
import argparse
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
IMPORT = ROOT / 'tools' / 'apex_import.sh'


class SyncError(Exception):
    pass


def default_apps():
    found = []
    for pattern in ('samples/*/apex/*/ptl-app.json', 'clients/*/apex/*/ptl-app.json'):
        found += [p.parent for p in sorted(ROOT.glob(pattern))]
    return found


def alias_of(folder):
    return L.split_application((folder / 'application.apx').read_text(encoding='utf-8'))[0]


def sqlcl(text):
    exe = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    script = 'set heading off\nset feedback off\nset pagesize 0\nset linesize 400\nset define off\n' + text + '\nexit\n'
    r = subprocess.run([exe, '-S', '-name', conn], input=script, capture_output=True, text=True, timeout=300)
    if r.returncode != 0 or re.search(r'ORA-\d+|SP2-\d+', r.stdout):
        raise SyncError('database call failed: ' + ' '.join(r.stdout.split())[:200])
    return [l.strip() for l in r.stdout.splitlines() if l.strip()]


def app_id(folder, no_db):
    meta = folder / 'ptl-app.json'
    if meta.exists():
        return int(json.loads(meta.read_text(encoding='utf-8'))['id'])
    if no_db:
        return None
    rows = sqlcl("select application_id from apex_applications where alias = '%s';" % alias_of(folder).replace("'", "''"))
    return int(rows[0]) if rows else None


def drift(folder, manifest):
    """Paths that a rewrite would change (the copy is made in a temporary folder; the application is not touched)."""
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='ptl-sync-'))
    try:
        copy = tmp / 'app'
        shutil.copytree(folder, copy)
        return L.rewrite_core(copy, L.STARTER, manifest)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def refresh_needed(app):
    rows = sqlcl(
        "select 'authentication ' || authentication_scheme_name from apex_application_auth "
        "where application_id = %d and subscription_needs_refresh = 'Yes' union all "
        "select 'authorization ' || authorization_scheme_name from apex_application_authorization "
        "where application_id = %d and subscription_needs_refresh = 'Yes' union all "
        "select 'item ' || item_name from apex_application_items "
        "where application_id = %d and subscription_needs_refresh = 'Yes';" % (app, app, app))
    return rows


def run_import(app, folder, validate_only):
    cmd = ['bash', str(IMPORT), str(app), str(folder)] + (['--validate-only'] if validate_only else [])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=1200)
    ok = r.returncode == 0 and 'Validation successful' in r.stdout and (validate_only or 'Import successful' in r.stdout)
    if not ok:
        raise SyncError(('validation' if validate_only else 'import') + ' failed: ' + ' '.join((r.stdout + r.stderr).split())[-300:])


def c04_globs(folder, manifest):
    """Globs (lower case, "<alias>/<path>") of everything sync_apps may change in an export of the application."""
    alias = alias_of(folder).lower()
    paths = [manifest['application']['file']] + manifest['core_files'] + list(manifest['core_components'])
    paths += [L.STATIC_DIR + '/' + p for p in manifest['core_static_files']]
    return ['%s/%s' % (alias, p.lower()) for p in paths]


def check(folders, manifest, no_db):
    bad = 0
    for folder in folders:
        alias = alias_of(folder)
        changed = drift(folder, manifest)
        for path in changed:
            print('DRIFT %s %s' % (alias, path))
        stale = []
        if not no_db:
            app = app_id(folder, no_db)
            if app is None:
                print('DRIFT %s not imported (no application with this alias)' % alias)
                bad += 1
            else:
                stale = refresh_needed(app)
                for s in stale:
                    print('DRIFT %s subscription needs refresh: %s' % (alias, s))
        if changed or stale:
            bad += 1
        else:
            print('OK    %s in step with starter %s' % (alias, manifest['starter_version']))
    return bad


def apply(folders, manifest, args):
    for folder in folders:
        alias = alias_of(folder)
        backup = pathlib.Path(tempfile.mkdtemp(prefix='ptl-sync-backup-')) / 'app'
        shutil.copytree(folder, backup)
        try:
            before = L.client_fingerprint(folder, manifest)
            changed = L.rewrite_core(folder, L.STARTER, manifest)
            after = L.client_fingerprint(folder, manifest)
            if before != after:
                diff = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
                raise SyncError('client items would change (%s); folder put back' % ', '.join(diff[:5]))
            print('SYNC  %s: %d core path(s) rewritten%s' % (alias, len(changed), (': ' + ', '.join(changed)) if changed else ''))
            app = app_id(folder, args.no_db)
            if not args.no_validate:
                if app is None:
                    raise SyncError('no application id for %s (ptl-app.json or dictionary)' % alias)
                run_import(app, folder, validate_only=True)
                print('      validated')
            if args.do_import:
                run_import(app, folder, validate_only=False)
                print('      imported as %d' % app)
        except Exception:
            shutil.rmtree(folder)
            shutil.copytree(backup, folder)
            raise
        finally:
            shutil.rmtree(backup.parent, ignore_errors=True)


def main(argv=None):
    ap = argparse.ArgumentParser(description='Keep business applications in step with PTL-STARTER (core-owned parts only).')
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', action='store_true')
    mode.add_argument('--apply', action='store_true')
    mode.add_argument('--c04-globs', action='store_true')
    ap.add_argument('--app', action='append', default=[])
    ap.add_argument('--import', dest='do_import', action='store_true')
    ap.add_argument('--no-validate', action='store_true')
    ap.add_argument('--no-db', action='store_true')
    a = ap.parse_args(argv)
    folders = [pathlib.Path(p).resolve() for p in a.app] or default_apps()
    if not folders:
        print('no application to sync (no ptl-app.json under samples/*/apex or clients/*/apex)')
        return 0
    for f in folders:
        if not (f / 'application.apx').exists():
            print('ERROR %s is not an application folder' % f)
            return 2
        if f.resolve() == L.STARTER.resolve():
            print('ERROR the starter itself is the reference, not a client application')
            return 2
    manifest = L.load_manifest()
    try:
        if a.c04_globs:
            for f in folders:
                print('\n'.join(c04_globs(f, manifest)))
            return 0
        if a.check:
            return 1 if check(folders, manifest, a.no_db) else 0
        apply(folders, manifest, a)
    except (SyncError, L.StarterError) as e:
        print('FAIL ' + str(e))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
