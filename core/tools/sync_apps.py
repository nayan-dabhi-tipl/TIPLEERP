#!/usr/bin/env python3
"""sync_apps.py - keeps business applications in step with the core starter, core-owned parts only (Phase 03c T13, D-128,
D-129).

Usage:
  python3 core/tools/sync_apps.py --check [--app FOLDER]... [--no-db] [--repo-only] [--include-samples]
  python3 core/tools/sync_apps.py --apply [--app FOLDER]... [--no-validate] [--import [--install-missing]] [--no-db]
                                  [--repo-only] [--include-samples]
  (--portal-only instead of --app: only the applications that are not in the repository)
  python3 core/tools/sync_apps.py --c04-globs [--app FOLDER]...

Applications: the folders given with --app, otherwise every folder under samples/*/apex and clients/*/apex that has a
ptl-app.json (written by new_app.py or pull_app.py), and then every application of the registry that was made with Register
application and is not in the repository (ptl_app.source_code PORTAL, Phase 7B, D-180; not with --no-db or --repo-only).
The id of an application comes from its ptl-app.json, otherwise from the dictionary (by alias).

A sync updates, it does not install (fix 11-1, D-184), in every mode:
* --import imports only an application that the workspace already has with the same id and alias. One that is not installed
  gets its folder updated and the line NOT INSTALLED, nothing is imported. Only --install-missing installs it.
  When the dictionary can not be read, nothing is imported.
* Sample applications (alias prefix in the environment key SAMPLE_APP_ALIAS_PREFIX, default DEMO-) are skipped unless
  --include-samples is given or the folder is named with --app. Neither installs them: that still needs --install-missing.

PORTAL applications (portal_apps.py): exported from the database into build/apex/portal/, compared with an export of the
installed starter, rewritten in the core-owned parts only and, with --apply --import, imported again with the same id and
parsing schema; then grants, synonyms, APP_USERS and APP_SETTINGS of their own schema are brought up to date
(ptl_app_install_pkg.refresh_app). The version before the import is kept in build/portal-backup/. One line per application
says what was done; REGISTERED, PROVISIONING, FAILED and ARCHIVED ones are skipped. A pulled application is a folder like
any other, but it is skipped for the same statuses and when App Builder has a change that was not pulled, and its schema is
refreshed after the import.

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
import portal_apps as P  # noqa: E402
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
IMPORT = ROOT / 'tools' / 'apex_import.sh'
SAMPLE_PREFIX = 'DEMO-'   # used with --no-db only; otherwise ptl_env_config SAMPLE_APP_ALIAS_PREFIX (default value there)


class SyncError(Exception):
    pass


def default_apps():
    found = []
    for pattern in ('samples/*/apex/*/ptl-app.json', 'clients/*/apex/*/ptl-app.json'):
        found += [p.parent for p in sorted(ROOT.glob(pattern))]
    return found


def without_samples(folders, no_db):
    """Leaves the sample applications out and says so."""
    prefix = SAMPLE_PREFIX
    if not no_db and folders:
        found = P.rows("select 'ROW|' || ptl_env_pkg.get('SAMPLE_APP_ALIAS_PREFIX') from dual;", ('prefix',))
        if not found or not found[0]['prefix'].strip():
            raise SyncError('the environment key SAMPLE_APP_ALIAS_PREFIX could not be read')
        prefix = found[0]['prefix'].strip()
    kept = []
    for f in folders:
        if alias_of(f).upper().startswith(prefix.upper()):
            # stderr: the output of --c04-globs is used as arguments
            print('SKIP  %s: sample application (add --include-samples or --app)' % alias_of(f), file=sys.stderr)
        else:
            kept.append(f)
    return kept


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


def pulled(folder):
    """ptl-app.json of an application that pull_app.py copied from the database, else None."""
    meta = folder / 'ptl-app.json'
    data = json.loads(meta.read_text(encoding='utf-8')) if meta.exists() else {}
    return data if data.get('source') == 'PORTAL' else None


def skip_reason(folder, no_db, will_import=False):
    """A pulled application follows its status in the portal: one that was removed there must not come back by an import. And
    an import must not overwrite what a developer changed in App Builder after the last pull."""
    meta = pulled(folder)
    if meta is None or no_db:
        return None
    row = P.by_code(meta['code'])
    reason = P.not_ready(row)
    if reason is None and will_import and row['changed'] > row['pulled']:
        reason = ('changed in App Builder after the last pull; first run python3 core/tools/pull_app.py ' + meta['code'])
    return reason


def run_import(app, folder, validate_only):
    cmd = ['bash', str(IMPORT), str(app), str(folder)] + (['--validate-only'] if validate_only else [])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=1200)
    ok = r.returncode == 0 and 'Validation successful' in r.stdout and (validate_only or 'Import successful' in r.stdout)
    if not ok:
        raise SyncError(('validation' if validate_only else 'import') + ' failed: ' + ' '.join((r.stdout + r.stderr).split())[-300:])


def c04_globs(folder, manifest):
    """Globs (lower case, "<alias>/<path>") of everything sync_apps may change in an export of the application."""
    return globs_of(alias_of(folder).lower(), manifest)


def globs_of(alias, manifest):
    paths = [manifest['application']['file']] + manifest['core_files'] + list(manifest['core_components'])
    paths += [L.STATIC_DIR + '/' + p for p in manifest['core_static_files']]
    return ['%s/%s' % (alias, p.lower()) for p in paths]


def check(folders, manifest, no_db):
    bad = 0
    for folder in folders:
        alias = alias_of(folder)
        reason = skip_reason(folder, no_db)
        if reason:
            print('SKIP  %s: %s' % (alias, reason))
            continue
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
        reason = skip_reason(folder, args.no_db, args.do_import)
        if reason:
            print('SKIP  %s: %s' % (alias, reason))
            continue
        as_pulled = P.is_as_pulled(folder)
        backup = pathlib.Path(tempfile.mkdtemp(prefix='ptl-sync-backup-')) / 'app'
        shutil.copytree(folder, backup)
        try:
            done = False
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
            if args.do_import and not args.install_missing and not P.installed(app, alias):
                print('      NOT INSTALLED: %s is not application %s of this workspace; only the folder was updated, nothing '
                      'imported (--install-missing installs it)' % (alias, app))
            elif args.do_import:
                run_import(app, folder, validate_only=False)
                print('      imported as %d' % app)
                if as_pulled:
                    P.write_pulled_hash(folder)   # folder and application are equal again: a later pull is safe
                done = True
        except Exception:
            shutil.rmtree(folder)
            shutil.copytree(backup, folder)
            raise
        finally:
            shutil.rmtree(backup.parent, ignore_errors=True)
        meta = pulled(folder)
        if done and meta and not args.no_db:
            # outside the try: the import is done, so a failure here must not put the folder back
            print('      schema: ' + P.refresh_schema(meta['code']))


def main(argv=None):
    ap = argparse.ArgumentParser(description='Keep business applications in step with PTL-STARTER (core-owned parts only).')
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', action='store_true')
    mode.add_argument('--apply', action='store_true')
    mode.add_argument('--c04-globs', action='store_true')
    ap.add_argument('--app', action='append', default=[])
    ap.add_argument('--import', dest='do_import', action='store_true',
                    help='import the updated applications; only those that are already installed')
    ap.add_argument('--install-missing', action='store_true',
                    help='with --import: also install applications of the repository that are not installed yet')
    ap.add_argument('--include-samples', action='store_true',
                    help='also the sample applications (alias prefix SAMPLE_APP_ALIAS_PREFIX), skipped by default')
    ap.add_argument('--no-validate', action='store_true')
    ap.add_argument('--no-db', action='store_true')
    ap.add_argument('--repo-only', action='store_true', help='only the folders of the repository, not the applications that are only in the '
                    'database; never installs a missing application')
    ap.add_argument('--portal-only', action='store_true', help='only the applications that are only in the database')
    a = ap.parse_args(argv)
    if a.portal_only and (a.app or a.no_db or a.repo_only):
        ap.error('--portal-only can not be combined with --app, --no-db or --repo-only')
    if a.do_import and not a.apply:
        ap.error('--import needs --apply')
    if a.do_import and a.no_db:
        ap.error('--import can not be combined with --no-db: the database says whether an application is installed')
    if a.install_missing and (not a.do_import or a.portal_only):
        ap.error('--install-missing needs --import and can not be combined with --portal-only')
    try:
        folders = [] if a.portal_only else [pathlib.Path(p).resolve() for p in a.app]
        if not a.app and not a.portal_only:
            folders = default_apps() if a.include_samples else without_samples(default_apps(), a.no_db)
    except (SyncError, P.PortalError) as e:
        print('FAIL ' + str(e))
        return 1
    with_portal = not (a.app or a.no_db or a.repo_only)
    if not folders and not with_portal:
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
            if with_portal:
                for row in P.portal_rows():
                    print('\n'.join(globs_of(row['alias'].lower(), manifest)))
            return 0
        bad = 0
        if a.check:
            bad += check(folders, manifest, a.no_db)
        else:
            apply(folders, manifest, a)
        if with_portal:
            bad += P.sync_portal(manifest, {alias_of(f).upper(): f for f in default_apps()}, refresh_needed,
                                 do_apply=a.apply, do_import=a.do_import, validate=not a.no_validate)
        return 1 if bad else 0
    except (SyncError, P.PortalError, L.StarterError) as e:
        print('FAIL ' + str(e))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
