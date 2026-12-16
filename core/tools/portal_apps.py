#!/usr/bin/env python3
"""portal_apps.py - the applications made by Register application, for sync_apps.py and pull_app.py (Phase 7B, D-180).

An application made in the Admin Console (ptl_app.source_code PORTAL) exists only in the database until pull_app.py copies
it into the repository. This module reads the registry, exports an application as APEXlang, brings the export into the file
form of the repository, and updates the core-owned parts of a PORTAL application without a folder in the repository.

Why a PORTAL application is compared with an export of the INSTALLED starter and not with core/apex/ptl-starter: an export
orders the blocks in its own way, so a comparison with the hand-written sources would always report a difference. The
starter is therefore imported before the applications are synced (a run with another starter version is refused).

Everything runs in SQLcl as the portal schema (saved connection $PTL_SQLCL_CONNECTION, default TIPLERP), never in an APEX
page: the same way tools/apex_import.sh and the provisioning jobs work. SQLcl 26.x is needed ($PTL_SQLCL_APEX, else
$PTL_SQLCL, else the one of the VS Code extension). No password is read or written.
"""
import base64
import copy
import datetime
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import starter_lib as L  # noqa: E402

ROOT = L.ROOT
IMPORT = ROOT / 'tools' / 'apex_import.sh'
WORK = ROOT / 'build' / 'apex' / 'portal'          # below build/apex: apex_import.sh accepts folders there
BACKUP = ROOT / 'build' / 'portal-backup'
READY = ('SETUP', 'LIVE', 'DISABLED')              # every other status has no finished application, or is archived
DEPLOYMENT = 'deployments/default.json'
NETWORK_ERROR = re.compile(r'ORA-17868|name resolution|ORA-12\d{3}|Connection failed|ORA-17002')
TRIES = 3


class PortalError(Exception):
    pass


# ------------------------------------------------------------------------------------------------------------------ SQLcl
def sqlcl_path():
    for name in ('PTL_SQLCL_APEX', 'PTL_SQLCL'):
        if os.environ.get(name):
            return os.environ[name]
    found = sorted(pathlib.Path.home().glob('.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql'))
    if not found:
        raise PortalError('no SQLcl 26.x found (set PTL_SQLCL)')
    return str(found[-1])


def run_sql(text, repeat=True):
    """Runs a script and returns its output. A short network error is repeated only for scripts that change nothing."""
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    script = ('set heading off\nset feedback off\nset pagesize 0\nset linesize 32767\nset trimspool on\nset define off\n'
              'set serveroutput on size unlimited format word_wrapped\nwhenever sqlerror exit failure rollback\n'
              'alter session disable parallel dml;\n'   # the HIGH service allows it: ORA-12838 (fix 7B-2)
              + text + '\nexit\n')
    for attempt in range(1, TRIES + 1):
        r = subprocess.run([sqlcl_path(), '-S', '-name', conn], input=script, capture_output=True, text=True, timeout=900)
        out = r.stdout + r.stderr
        if r.returncode == 0 and not re.search(r'ORA-\d{5}|SP2-\d{4}', out):
            return r.stdout
        if repeat and attempt < TRIES and NETWORK_ERROR.search(out):
            time.sleep(5)
            continue
        raise PortalError('database call failed: ' + ' '.join(out.split())[:600])


def rows(select, columns):
    """The rows of a query that returns one text column of |-separated values after the marker ROW|."""
    found = []
    for line in run_sql(select).splitlines():
        line = line.strip()
        if line.startswith('ROW|'):
            parts = line.split('|')[1:]
            if len(parts) != len(columns):
                raise PortalError('unexpected database answer: ' + line[:200])
            found.append(dict(zip(columns, parts)))
    return found


def q(text):
    return "'" + str(text).replace("'", "''") + "'"


# --------------------------------------------------------------------------------------------------------------- registry
COLUMNS = ('code', 'alias', 'id', 'status', 'schema', 'source', 'exists', 'changed', 'now', 'pulled', 'name')


def registry(where):
    """Applications of ptl_app. Times are UTC: 'changed' is the last change by a
    developer in App Builder since the application was installed or imported, 'now' the time of the database."""
    return rows(
        "select 'ROW|' || a.app_code || '|' || a.apex_app_alias || '|' || coalesce(a.apex_app_id, x.application_id)\n"
        "       || '|' || a.status_code || '|' || a.schema_name || '|' || a.source_code || '|'\n"
        "       || case when x.application_id is null then 'N' else 'Y' end || '|'\n"
        "       || to_char(sys_extract_utc(from_tz(cast(ptl_app_install_pkg.developer_change(x.application_id)\n"
        "                  as timestamp), to_char(systimestamp, 'TZR'))), 'YYYY-MM-DD HH24:MI:SS') || '|'\n"
        "       || to_char(sys_extract_utc(systimestamp), 'YYYY-MM-DD HH24:MI:SS') || '|'\n"
        "       || to_char(sys_extract_utc(a.last_pulled_on), 'YYYY-MM-DD HH24:MI:SS') || '|'\n"
        "       || translate(a.app_name, '|' || chr(10) || chr(13), '   ')\n"
        "  from ptl_app a\n"
        "  left join apex_applications x\n"
        "    on x.application_id = a.apex_app_id\n"
        "    or (a.apex_app_id is null and upper(x.alias) = upper(a.apex_app_alias))\n"
        " where " + where + "\n order by a.app_code;", COLUMNS)


def portal_rows():
    return registry("a.source_code = 'PORTAL'")


def by_code(code):
    found = registry('a.app_code = ' + q(code.upper()))
    return found[0] if found else None


def not_ready(row):
    """The reason why the application is left alone, or None."""
    if row is None:
        return 'it is not in the registry (removed?)'
    if row['status'] not in READY:
        return 'status %s' % row['status']
    if row['exists'] != 'Y':
        return 'its APEX application %s does not exist' % (row['id'] or row['alias'])
    return None


def refresh_schema(code):
    """Grants, synonyms, APP_USERS and APP_SETTINGS of an application with its own schema, as provisioning writes them."""
    out = run_sql('declare\n   l_done varchar2(4000 char);\nbegin\n'
                  '   l_done := ptl_app_install_pkg.refresh_app(p_app_code => %s);\n   commit;\n'
                  "   dbms_output.put_line('DONE|' || l_done);\nend;\n/" % q(code), repeat=False)
    for line in out.splitlines():
        if line.strip().startswith('DONE|'):
            return line.strip()[5:]
    raise PortalError('the schema of %s was not refreshed: %s' % (code, ' '.join(out.split())[:300]))


# ----------------------------------------------------------------------------------------------------------------- export
def core_page_files(manifest):
    """{'p09998': 'pages/p09998-change_password.apx', ...}: the names the repository uses for the core pages."""
    return {pathlib.PurePosixPath(rel).name.split('-', 1)[0]: rel for rel in manifest['core_files']
            if rel.startswith('pages/')}


def repository_form(folder, manifest):
    """File names and static file keys as in the repository: an export writes p09998-change-password.apx where the sources
    have p09998-change_password.apx, and leaves out the quotes of a plain static file name."""
    for number, rel in core_page_files(manifest).items():
        for path in (folder / 'pages').glob(number + '-*.apx'):
            if path != folder / rel:
                path.rename(folder / rel)
    apx = folder / L.STATIC_APX
    if apx.exists():
        text = apx.read_text(encoding='utf-8')
        apx.write_text(re.sub(r'^file ([^"\s]+) \($', r'file "\1" (', text, flags=re.M), encoding='utf-8')


def export_app(app_id, target, manifest):
    """Exports an application as APEXlang into target (emptied first)."""
    target = pathlib.Path(target)
    tmp = target.parent / ('.export-' + target.name)
    for path in (target, tmp):
        if path.exists():
            shutil.rmtree(path)
    for attempt in range(1, TRIES + 1):
        tmp.mkdir(parents=True)
        out = ''
        try:
            out = run_sql('apex export -applicationid %d -dir %s -exptype APEXLANG' % (int(app_id), tmp))
        except PortalError as e:
            out = str(e)
        found = [p.parent for p in tmp.glob('*/application.apx')]
        if len(found) == 1:
            shutil.move(str(found[0]), str(target))
            shutil.rmtree(tmp)
            repository_form(target, manifest)
            return target
        shutil.rmtree(tmp)
        if attempt < TRIES:
            time.sleep(5)
    raise PortalError('the export of application %s failed: %s' % (app_id, ' '.join(out.split())[-300:]))


def starter_version(folder):
    """PTL_STARTER_VERSION of an application folder; None when the application is not a copy of the starter."""
    _, items = L.split_application((folder / 'application.apx').read_text(encoding='utf-8'))
    block = dict(items).get('appSetting PTL_STARTER_VERSION')
    return L._static_value(block) if block else None


def same_but_ids(a, b):
    """Equal apart from the generated numbers that every application has of its own."""
    ids = re.compile(r'(executionMappingIdentifier: )\d+')
    return ids.sub(r'\1#', a) == ids.sub(r'\1#', b)


# -------------------------------------------------------------------------------------------------------- pulled folders
def folder_hash(folder):
    """One hash over the names and contents of a folder, without ptl-app.json (it holds the hash)."""
    parts = []
    for path in sorted(folder.rglob('*')):
        rel = path.relative_to(folder).as_posix()
        if path.is_file() and rel != 'ptl-app.json':
            parts.append(rel + ' ' + L.sha(path.read_bytes()))
    return L.sha('\n'.join(parts))


def read_meta(folder):
    path = folder / 'ptl-app.json'
    return json.loads(path.read_text(encoding='utf-8')) if path.exists() else {}


def write_meta(folder, meta):
    (folder / 'ptl-app.json').write_text(json.dumps(meta, indent=2) + '\n', encoding='utf-8')


def is_as_pulled(folder):
    """True when nobody changed the folder since pull_app.py (or a sync with import) wrote it."""
    meta = read_meta(folder)
    return bool(meta.get('pulled_sha256')) and meta['pulled_sha256'] == folder_hash(folder)


def write_pulled_hash(folder):
    meta = read_meta(folder)
    meta['pulled_sha256'] = folder_hash(folder)
    write_meta(folder, meta)


def same_components(rel, a, b, manifest):
    """Equal apart from the order of the components and blank lines between them: a rewrite puts the core components first,
    an export sorts them by name and ends application.apx with a blank line (fix 7B-1)."""
    if rel == manifest['application']['file']:
        (alias_a, parts_a), (alias_b, parts_b) = L.split_application(a), L.split_application(b)
        return alias_a == alias_b and sorted(parts_a) == sorted(parts_b)
    return sorted(L.split_components(a)) == sorted(L.split_components(b))


# ------------------------------------------------------------------------------------------------- update of PORTAL apps
class Starter:
    """An export of the installed starter: the reference for applications that are not in the repository."""

    def __init__(self, manifest):
        found = rows("select 'ROW|' || ptl_env_pkg.get('STARTER_APP_ID') from dual;", ('id',))
        self.folder = export_app(found[0]['id'], WORK / 'ptl-starter', manifest)
        version = starter_version(self.folder)
        if version != manifest['starter_version']:
            raise PortalError('the installed starter has version %s, the repository %s: import the core applications first '
                              '(core/tools/install_apex.sh), then sync' % (version, manifest['starter_version']))
        # the deployment file of an export names the application's own id and parsing schema: never the starter's
        self.manifest = copy.deepcopy(manifest)
        self.manifest['core_files'] = [f for f in manifest['core_files'] if f != DEPLOYMENT]

    def rewrite(self, folder):
        """Rewrites the core-owned parts of an exported application; returns the changed paths."""
        ref = folder.parent / ('.starter-for-' + folder.name)
        if ref.exists():
            shutil.rmtree(ref)
        shutil.copytree(self.folder, ref)
        try:
            for rel in self.manifest['core_files']:
                mine, theirs = folder / rel, ref / rel
                if mine.exists() and same_but_ids(mine.read_text(encoding='utf-8'), theirs.read_text(encoding='utf-8')):
                    shutil.copyfile(mine, theirs)
            shared = [self.manifest['application']['file']] + list(self.manifest['core_components'])
            original = {rel: (folder / rel).read_text(encoding='utf-8') for rel in shared if (folder / rel).exists()}
            before = L.client_fingerprint(folder, self.manifest)
            changed = L.rewrite_core(folder, ref, self.manifest)
            for rel, text in original.items():
                if rel in changed and same_components(rel, text, (folder / rel).read_text(encoding='utf-8'), self.manifest):
                    (folder / rel).write_text(text, encoding='utf-8')   # only the order differs: nothing to update
                    changed.remove(rel)
            after = L.client_fingerprint(folder, self.manifest)
        finally:
            shutil.rmtree(ref)
        if before != after:
            diff = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
            raise PortalError('its own pages or values would change (%s); nothing imported' % ', '.join(diff[:5]))
        return changed


def installed(app_id, alias):
    """True when the workspace has this application with this alias. Raises when the dictionary can not be read, so an unknown
    state never leads to an import (fix 11-1: an update tool must not install an application)."""
    found = rows("select 'ROW|' || count(*) from apex_applications where application_id = %d and upper(alias) = '%s';"
                 % (int(app_id), alias.upper().replace("'", "''")), ('n',))
    if not found:
        raise PortalError('the dictionary gave no answer for application %s; nothing imported' % app_id)
    return int(found[0]['n']) == 1


def run_import(app_id, folder, validate_only):
    env = dict(os.environ, PTL_SQLCL=sqlcl_path())
    cmd = ['bash', str(IMPORT), str(app_id), str(folder)] + (['--validate-only'] if validate_only else [])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=1200, env=env)
    ok = r.returncode == 0 and 'Validation successful' in r.stdout and (validate_only or 'Import successful' in r.stdout)
    if not ok:
        raise PortalError(('validation' if validate_only else 'import') + ' failed: '
                          + ' '.join((r.stdout + r.stderr).split())[-400:])


def sync_one(row, starter, stale, do_apply, do_import, validate):
    """One PORTAL application. Returns True when it is in step (or was updated)."""
    name = '%s (portal)' % row['alias']
    folder = export_app(row['id'], WORK / row['alias'].lower(), starter.manifest)
    version = starter_version(folder)
    if version is None:
        print('SKIP  %s is not a copy of the starter (linked application): it has no core parts to update' % name)
        return True
    original = BACKUP / ('%s-%s' % (row['alias'].lower(), datetime.datetime.now().strftime('%Y%m%d-%H%M%S')))
    if do_import:
        shutil.copytree(folder, original)
    changed = starter.rewrite(folder)
    if not do_apply:
        for path in changed:
            print('DRIFT %s %s' % (name, path))
        for s in stale:
            print('DRIFT %s subscription needs refresh: %s' % (name, s))
        if not changed and not stale:
            print('OK    %s in step with starter %s' % (name, version))
        return not changed and not stale
    print('SYNC  %s: %d core path(s)%s' % (name, len(changed), (': ' + ', '.join(changed)) if changed else ''))
    if changed or stale:
        if validate:
            run_import(row['id'], folder, validate_only=True)
            print('      validated')
        if do_import:
            now = by_code(row['code'])
            if not_ready(now) or now['source'] != 'PORTAL' or now['changed'] != row['changed']:
                raise PortalError('it was changed in App Builder or in the portal during this run; nothing imported, run again')
            if not installed(row['id'], row['alias']):
                raise PortalError('it is not installed any more; nothing imported (a sync never installs an application)')
            run_import(row['id'], folder, validate_only=False)
            print('      imported as %s; the version before is in %s' % (row['id'], original.relative_to(ROOT)))
    if do_import:
        if not (changed or stale):
            shutil.rmtree(original)          # nothing was imported, so there is nothing to go back to
        print('      schema: ' + refresh_schema(row['code']))
    elif changed or stale:
        print('      not imported (add --import): the application in the database is unchanged')
    return True


def sync_portal(manifest, folders, stale_of, do_apply=False, do_import=False, validate=True):
    """Checks or updates every PORTAL application. folders: {alias: folder} of the repository. Returns the number of
    applications that drifted or failed; one failure does not stop the others."""
    todo = []
    for row in portal_rows():
        reason = not_ready(row)
        if reason:
            print('SKIP  %s (portal): %s' % (row['alias'], reason))
        elif row['alias'].upper() in folders:
            print('SKIP  %s (portal): the repository has a folder for it, so the folder is synced' % row['alias'])
        else:
            todo.append(row)
    if not todo:
        print('no portal-created application to sync')
        return 0
    starter = Starter(manifest)
    bad = 0
    for row in todo:
        try:
            if not sync_one(row, starter, stale_of(int(row['id'])), do_apply, do_import, validate):
                bad += 1
        except (PortalError, L.StarterError, OSError, subprocess.SubprocessError) as e:
            print('FAIL  %s (portal): %s' % (row['alias'], e))
            bad += 1
    return bad


# ------------------------------------------------------------------------------------------------------------- schema DDL
def robot_can_read():
    return rows("select 'ROW|' || ptl_app_install_pkg.robot_can_read from dual;", ('yes',))[0]['yes'] == 'Y'


def schema_ddl(schema):
    """JSON text with the DDL of the schema's objects, read by the robot. Sent as base64 lines: a CLOB printed by SQLcl would
    be wrapped and trimmed."""
    out = run_sql(
        'declare\n   l_ddl clob := ptl_app_install_pkg.schema_ddl(p_schema => %s);\n   l_pos pls_integer := 1;\n'
        '   l_len pls_integer := dbms_lob.getlength(l_ddl);\nbegin\n   while l_pos <= l_len loop\n'
        "      dbms_output.put_line('B64|' || replace(replace(utl_raw.cast_to_varchar2(utl_encode.base64_encode(\n"
        '         utl_raw.cast_to_raw(dbms_lob.substr(l_ddl, 2000, l_pos)))), chr(13)), chr(10)));\n'
        "      l_pos := l_pos + 2000;\n   end loop;\n   dbms_output.put_line('END|' || l_len);\nend;\n/" % q(schema),
        repeat=False)
    data, length = b'', None
    for line in out.splitlines():
        line = line.strip()
        if line.startswith('B64|'):
            data += base64.b64decode(line[4:])
        elif line.startswith('END|'):
            length = int(line[4:])
    if length is None:
        raise PortalError('the definitions of %s did not arrive completely' % schema)
    return data.decode('utf-8')
