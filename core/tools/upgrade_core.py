#!/usr/bin/env python3
"""upgrade_core.py - the one runner for a fresh install and for an upgrade of the core database (Phase 03b T35, README 5.3).

Scripts, in order: core/database/baseline/manifest.txt (baseline 1.0.0, kind INSTALL or SEED) and then the numbered scripts
core/database/upgrade/NNNN_<what>.sql (kind UPGRADE), then the class code lines of the manifest that follow the line
"# after_upgrades" (packages, views and triggers that use objects made by numbered scripts; module-v1 STEP 2: before
that, such code had to be generated into a numbered script, so the repository source was not the code that ran). A fresh install and an upgrade are the same run: the runner applies
every script that is not recorded yet, so the two paths cannot drift.

For every script it computes the SHA-256 of the file and looks at table ptl_install_version:
   class once, recorded OK with the same checksum          -> skipped
   class once, recorded OK, checksum changed               -> REFUSED (an applied script must not be edited; add an upgrade script)
   class code, the LAST OK row has the same checksum       -> skipped
   class code, the last OK row has another checksum        -> pending (also when the file went back to an older text: a rollback)
   anything else                                           -> pending: run, then record one row (OK, or FAILED with the first error)
Class code = create or replace of a package, view or trigger. Every application is one row (business key: script and time,
upgrade 0002); FAILED and ROLLED_BACK rows never count as applied. After a rollback, record which version was taken back
with --mark-rolled-back SCRIPT:CHECKSUM [--reason TEXT]: one added ROLLED_BACK row; the table stays insert only and the
OK rows of that version are kept as history (Phase 03c DEF-03c-01).

Deployment order (Phase 03c, DEF-03c-01; also in docs/guides/install-guide.md):
   upgrade:  1. this runner (database), 2. the applications (core/tools/install_apex.sh).
   rollback: 1. the applications of the older release, 2. this runner with the older sources (then --mark-rolled-back).
   Rule that makes this order safe: database code of a release stays compatible with the applications of the release
   before it. Add new subprograms, parameters with defaults or new views; never change or remove the signature or the
   meaning of a subprogram that a page, process or another package of the previous release calls. Such a change is made
   under a NEW name, and the old one is removed only in a later release, after the applications no longer call it.

Modes:
   (default)          run what is pending; with a previous install: client data snapshot before and after
   --status           print every script with its state, change nothing
   --dry-run          like the default but run nothing
   --mark-rolled-back SCRIPT:CHECKSUM (repeatable) [--reason TEXT]   record that an older version of a class code script
                      was taken back (adds a ROLLED_BACK row; only after the file went back to another text)
   --adopt-baseline   one time, on an install that was made without the runner: record the baseline scripts as applied
                      (no script runs); refuses when ptl_install_version already holds rows or a baseline object is missing
An upgrade script that inserts default rows into a client table declares it with "-- adds-rows: <table>"; check C-07 then
requires every old row of that table to be unchanged and allows extra rows, and every other client table to be strictly equal.
Before it runs anything it lints the pending numbered scripts with check C-06 (check_c06_lint.py); a violation refuses the whole
run (exit 2). --skip-lint switches that off for the tests of the checks themselves.
Options: --expect-user NAME (refuse unless the connection is that database user), --connection NAME (default $PTL_SQLCL_CONNECTION or TIPLERP), --sqlcl PATH (default $PTL_SQLCL or
~/oracle/dbhome/bin/sql), --root DIR (repository root, for tests with a copy of the sources).
Exit codes: 0 PASS, 1 FAIL (a script failed, an object is invalid, client data changed), 2 REFUSED or bad usage.
The client data snapshot is check C-07 (core/database/tests/snapshot_client_data.sql, core/tools/check_c07.sh).
"""
import argparse
import fnmatch
import getpass
import hashlib
import os
import pathlib
import re
import subprocess
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
DEFAULT_ROOT = HERE.parent.parent


class Script:
    def __init__(self, kind, cls, rel, db, version):
        self.kind, self.cls, self.rel = kind, cls, rel
        self.path = db / rel
        self.version = version
        self.adds_rows = []
        self.checksum = hashlib.sha256(self.path.read_bytes()).hexdigest() if self.path.exists() else None
        self.name = pathlib.PurePosixPath(rel).stem
        self.created_tables = created_tables(self.path.read_text(encoding='utf-8')) if self.path.is_file() else []


def declared_additions(text):
    """Tables named in "-- adds-rows: ptl_a, ptl_b": the client tables that an upgrade script inserts default rows into."""
    out = []
    for m in re.finditer(r'^--\s*adds-rows:\s*(.+)$', text, re.M):
        out += [t.strip().upper() for t in re.split(r'[,\s]+', m.group(1)) if t.strip()]
    return out


def q(text):
    return str(text).replace("'", "''")


def created_tables(text):
    """Names of new ptl_ tables explicitly created by a numbered upgrade script."""
    import sqlscan

    tables = []
    for statement in sqlscan.statements(text):
        match = re.match(r'\s*create\s+table\s+(ptl_[a-z0-9_$#]+)\b', statement.text, re.I)
        if match:
            tables.append(match.group(1).upper())
    return tables


class Runner:
    def __init__(self, args):
        self.root = pathlib.Path(args.root).resolve()
        self.db = self.root / 'core' / 'database'
        self.conn = args.connection or os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
        self.sqlcl = args.sqlcl or os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
        self.args = args
        self.version = None  # the current release: the version of the last script (set in scripts())

    # ---------------------------------------------------------------- database access
    def sql(self, text, timeout=600):
        script = ('set define off\nset sqlblanklines on\nset verify off\nset feedback off\nset heading off\n'
                  'set pagesize 0\nset linesize 1000\nset trimout on\n' + text + '\nexit\n')
        r = subprocess.run([self.sqlcl, '-S', '-name', self.conn], input=script, capture_output=True, text=True,
                           timeout=timeout)
        return r.returncode, r.stdout

    def sql_checked(self, text, timeout=600):
        for attempt in range(1, 6):
            rc, out = self.sql(text, timeout)
            if re.search(r'ORA-17868|name resolution', out) and attempt < 5:
                time.sleep(3 * attempt)
                continue
            return rc, out
        return rc, out

    def lines(self, text):
        rc, out = self.sql_checked(text)
        if re.search(r'ORA-\d+|SP2-\d+', out):
            raise SystemExit('upgrade_core: database error: ' + next(l for l in out.splitlines() if re.search(r'ORA-|SP2-', l)).strip())
        return [l.strip() for l in out.splitlines() if l.strip()]

    @staticmethod
    def version_of(path):
        m = re.search(r'^--\s*module_version:\s*(\S+)', pathlib.Path(path).read_text(encoding='utf-8'), re.M)
        if not m:
            raise SystemExit('upgrade_core: %s has no "-- module_version: x.y.z" line' % pathlib.Path(path).name)
        return m.group(1)

    # ---------------------------------------------------------------- scripts
    def scripts(self):
        out = []
        manifest = self.db / 'baseline' / 'manifest.txt'
        text = manifest.read_text(encoding='utf-8')
        m = re.search(r'^#\s*baseline_version:\s*(\S+)', text, re.M)
        if not m:
            raise SystemExit('upgrade_core: manifest.txt has no "# baseline_version: x.y.z" line')
        baseline_version = m.group(1)
        post = []
        target = out
        for raw in text.splitlines():
            if re.match(r'^#\s*after_upgrades\s*$', raw):
                target = post
                continue
            if not raw.strip() or raw.lstrip().startswith('#'):
                continue
            kind, cls, rel = raw.split('\t')
            if target is post and cls != 'code':
                raise SystemExit('upgrade_core: only class code scripts may follow "# after_upgrades": ' + rel)
            target.append(Script(kind, cls, rel, self.db, baseline_version))
        for f in sorted((self.db / 'upgrade').glob('[0-9][0-9][0-9][0-9]_*.sql')):
            s = Script('UPGRADE', 'once', 'upgrade/' + f.name, self.db, self.version)
            m = re.search(r'^--\s*module_version:\s*(\S+)', f.read_text(encoding='utf-8'), re.M)
            if not m:
                raise SystemExit('upgrade_core: %s has no "-- module_version: x.y.z" line' % f.name)
            s.version = m.group(1)
            s.adds_rows = declared_additions(f.read_text(encoding='utf-8'))
            out.append(s)
        if self.args.extra_upgrade:
            for f in sorted(pathlib.Path(self.args.extra_upgrade).glob('[0-9][0-9][0-9][0-9]_*.sql')):
                s = Script('UPGRADE', 'once', 'zz_probe/' + f.name, f.parent, self.version_of(f))
                s.path = f
                s.checksum = hashlib.sha256(f.read_bytes()).hexdigest()
                s.version = self.version_of(f)
                s.adds_rows = declared_additions(f.read_text(encoding='utf-8'))
                out.append(s)
        self.version = out[-1].version
        out.extend(post)
        missing = [s.rel for s in out if s.checksum is None]
        if missing:
            raise SystemExit('upgrade_core: script file missing: ' + ', '.join(missing))
        return out

    def applied(self):
        """None when the version table does not exist, else a list of (name, checksum, status)."""
        if self.lines("select count(*) from user_tables where table_name = 'PTL_INSTALL_VERSION';")[0] == '0':
            return None
        rows = self.lines("select script_name || '|' || script_checksum || '|' || status from ptl_install_version order by id;")
        return [tuple(r.split('|')) for r in rows]

    def classify(self, scripts, applied):
        """applied rows come in id order. Class once: applied when an OK row has the file's checksum, REFUSED when an OK row
        has another checksum. Class code: applied only when the LAST OK row of the script has the file's checksum, so a file
        that goes back to an older text (a rollback) is applied again (Phase 03c, DEF-03c-01). FAILED and ROLLED_BACK rows
        never count as applied."""
        state = {}
        ok = {(n, c) for n, c, st in (applied or []) if st == 'OK'}
        ok_names = {n for n, c in ok}
        last_ok = {}
        for n, c, st in (applied or []):
            if st == 'OK':
                last_ok[n] = c
        for s in scripts:
            if s.cls == 'code':
                state[s.rel] = 'applied' if last_ok.get(s.rel) == s.checksum else 'pending'
            elif (s.rel, s.checksum) in ok:
                state[s.rel] = 'applied'
            elif s.rel in ok_names:
                state[s.rel] = 'REFUSED'
            else:
                state[s.rel] = 'pending'
        return state

    def mark_rolled_back(self, items, reason):
        """Records that an older version of a class code script was taken back: one INSERTED row with status ROLLED_BACK,
        the checksum of that version, the time, the user and the reason. ptl_install_version is insert only (trigger
        ptl_install_version_bud), so the OK rows of that version stay as they are and the history is complete. Only a
        version that has an OK row and is not the file's text now; nothing is added when its latest row is already
        ROLLED_BACK. Needs upgrade 0002 (status ROLLED_BACK, key script and time)."""
        scripts = {s.rel: s for s in self.scripts()}
        rc = 0
        for item in items:
            rel, _, checksum = item.partition(':')
            s = scripts.get(rel)
            if s is None or s.cls != 'code':
                print('upgrade_core: REFUSED %s: not a class code script of the manifest' % rel)
                rc = 2
                continue
            if not re.fullmatch(r'[0-9a-f]{64}', checksum):
                print('upgrade_core: REFUSED %s: give the full SHA-256 checksum' % item)
                rc = 2
                continue
            if checksum == s.checksum:
                print('upgrade_core: REFUSED %s: this is the text of the file now; only an older version can be rolled back' % rel)
                rc = 2
                continue
            last = self.lines("select coalesce(max(status) keep (dense_rank last order by id), 'NONE') from ptl_install_version "
                              "where script_name = '%s' and script_checksum = '%s';" % (q(rel), checksum))[0]
            if last == 'NONE':
                print('upgrade_core: REFUSED %s %s...: this version was never applied' % (rel, checksum[:12]))
                rc = 2
                continue
            if last == 'ROLLED_BACK':
                print('upgrade_core: %s %s...: already recorded as ROLLED_BACK, nothing added' % (rel, checksum[:12]))
                continue
            note = 'taken back by %s: %s' % (getpass.getuser(), reason)
            _, out = self.sql_checked(
                "insert into ptl_install_version (module_version, script_name, script_checksum, kind, status, applied_by, "
                "duration_ms, notes) values ('%s', '%s', '%s', '%s', 'ROLLED_BACK', user, 0, '%s');\ncommit;"
                % (q(self.version), q(rel), checksum, s.kind, q(note[:3900])))
            if re.search(r'ORA-\d+', out):
                print('upgrade_core: FAIL %s: %s' % (rel, ' '.join(l for l in out.split('\n') if 'ORA-' in l)[:200]))
                rc = 1
                continue
            print('upgrade_core: %s %s...: recorded as ROLLED_BACK' % (rel, checksum[:12]))
        return rc

    # ---------------------------------------------------------------- recording
    def record(self, s, status, ms, notes=None):
        notes_sql = "'" + q(notes[:3900]) + "'" if notes else 'null'
        rc, out = self.sql_checked(
            "insert into ptl_install_version (module_version, script_name, script_checksum, kind, status, applied_by, "
            "duration_ms, notes) values ('%s', '%s', '%s', '%s', '%s', user, %d, %s);\ncommit;"
            % (q(s.version), q(s.rel), s.checksum, s.kind, status, ms, notes_sql))
        if re.search(r'ORA-00942', out):
            return False  # the version table does not exist yet
        if re.search(r'ORA-00001', out):
            # before upgrade 0002 the key is (script, checksum, status): the same row exists already (a repeated failure,
            # or code applied again with an older text); nothing new can be recorded until 0002 is applied
            print('  NOTE   %s: a row with this checksum and status exists; not recorded again (key before upgrade 0002)' % s.rel)
            return True
        if re.search(r'ORA-\d+', out):
            raise SystemExit('upgrade_core: cannot record %s: %s' % (s.rel, out.strip()[:200]))
        return True

    # ---------------------------------------------------------------- client data snapshot (check C-07)
    def snapshot(self):
        """(tables, rows) of every K and L table: the output of core/database/tests/snapshot_client_data.sql (check C-07)."""
        rc, out = self.sql_checked('@%s' % (self.db / 'tests' / 'snapshot_client_data.sql'))
        tables, rows = {}, {}
        for l in out.splitlines():
            parts = l.strip().split('|')
            if parts[0] == 'CLIENT' and len(parts) == 4:
                tables[parts[1]] = (int(parts[2]), int(parts[3]))
            elif parts[0] == 'ROW' and len(parts) == 4:
                rows.setdefault(parts[1], {})[parts[2]] = parts[3]
        if re.search(r'ORA-\d+|SP2-\d+', out) or 'END|client tables listed' not in out:
            raise SystemExit('upgrade_core: the client data snapshot is incomplete: ' + out.strip()[:200])
        if not tables:
            raise SystemExit('upgrade_core: the client data snapshot is empty: ' + out.strip()[:200])
        return tables, rows

    # ---------------------------------------------------------------- run one script
    def run_script(self, s):
        started = time.time()
        rc, out = self.sql_checked('whenever sqlerror exit failure\n@%s\ncommit;' % s.path, timeout=1800)
        ms = int((time.time() - started) * 1000)
        err = next((l.strip() for l in out.splitlines() if re.search(r'ORA-\d+|SP2-\d+|PLS-\d+', l)), None)
        if rc != 0 or err:
            return False, ms, err or 'sqlcl exit code %d' % rc
        if s.cls == 'code':
            lines = self.lines("select text from user_errors where name = upper('%s') and attribute = 'ERROR' "
                               "order by sequence fetch first 1 rows only;" % s.name)
            if lines:
                return False, ms, 'compiled with errors: ' + lines[0]
        return True, ms, None

    def invalid_objects(self):
        self.sql_checked('@%s' % (self.db / 'install' / '_compile_invalid.sql'))
        return self.lines("select object_type || ' ' || object_name from user_objects where status <> 'VALID' "
                          "and object_name like 'PTL\\_%' escape '\\';")

    # ---------------------------------------------------------------- lint (check C-06)
    def lint_pending(self, pending):
        """Lints the pending numbered scripts before anything runs; False (and a message) when one breaks the rules."""
        if self.args.skip_lint:
            if any(s.rel.startswith(('upgrade/', 'zz_probe/')) for s in pending):
                print('WARNING upgrade_core: --skip-lint: the upgrade scripts were NOT checked by C-06 (tests only)')
            return True
        sys.path.insert(0, str(HERE))
        import check_c01_static
        import check_c06_lint
        import sqlscan
        reg = sqlscan.registry(self.db / 'ptl_table_owner.csv')
        allow = check_c01_static.load_allow(HERE / 'c01_allowlist.txt')
        c06_allow = check_c01_static.load_allow(HERE / 'c06_allowlist.txt')   # scripts applied before a rule existed
        hits = []
        for s in pending:
            if s.rel.startswith(('upgrade/', 'zz_probe/')):
                hits += [h for h in check_c06_lint.lint(s.rel, s.path.read_text(encoding='utf-8'), reg, allow)
                         if not any(fnmatch.fnmatch(s.rel, g) and r in (h[2], '*') and rx.search(h[3]) for g, r, rx in c06_allow)]
        for rel, line, rule, what in hits:
            print('REFUSED C-06 %-22s %s:%d: %s' % (rule, rel, line, what))
        if hits:
            print('FAIL upgrade_core: %d lint violation(s) in the pending upgrade script(s); nothing was run' % len(hits))
        return not hits

    # ---------------------------------------------------------------- modes
    def status(self):
        scripts = self.scripts()
        applied = self.applied()
        state = self.classify(scripts, applied)
        for s in scripts:
            print('%-8s %-7s %-7s %s' % (state[s.rel], s.kind, s.cls, s.rel))
        n = {k: sum(1 for v in state.values() if v == k) for k in ('applied', 'pending', 'REFUSED')}
        print('upgrade_core: version %s, %d script(s): %d applied, %d pending, %d refused%s' %
              (self.version, len(scripts), n['applied'], n['pending'], n['REFUSED'],
               '' if applied is not None else ' (ptl_install_version does not exist: fresh install)'))
        return 2 if n['REFUSED'] else 0

    def adopt(self):
        scripts = [s for s in self.scripts() if not s.rel.startswith('upgrade/')]
        applied = self.applied()
        if applied is None:
            print('upgrade_core: REFUSED: ptl_install_version does not exist; nothing to adopt (run the installer)')
            return 2
        if applied:
            print('upgrade_core: REFUSED: ptl_install_version already holds %d row(s); adopting is a one-time step' % len(applied))
            return 2
        tables = [s.name.upper() for s in scripts if s.rel.startswith('ddl/tables/')]
        found = set(self.lines("select table_name from user_tables where table_name like 'PTL\\_%' escape '\\';"))
        absent = [t for t in tables if t not in found]
        code_objects = [s.name.upper() for s in scripts if s.cls == 'code']
        have = set(self.lines("select object_name from user_objects where object_name like 'PTL\\_%' escape '\\' "
                              "and object_type in ('PACKAGE', 'VIEW', 'TRIGGER');"))
        absent += [c for c in code_objects if c not in have]
        if absent:
            print('upgrade_core: REFUSED: baseline objects missing in the database: ' + ', '.join(sorted(set(absent))))
            return 2
        if self.args.dry_run:
            print('upgrade_core: dry run: would record %d baseline script(s) as applied' % len(scripts))
            return 0
        notes = q('adopted: baseline %s recorded from the existing install (T35), script not run' % self.version)
        inserts = ''.join(
            "insert into ptl_install_version (module_version, script_name, script_checksum, kind, status, applied_by, "
            "duration_ms, notes) values ('%s', '%s', '%s', '%s', 'OK', user, 0, '%s');\n"
            % (q(s.version), q(s.rel), s.checksum, s.kind, notes) for s in scripts)
        rc, out = self.sql_checked('whenever sqlerror exit failure rollback\n' + inserts + 'commit;')
        if rc != 0 or re.search(r'ORA-\d+', out):
            print('FAIL upgrade_core: adopting failed and was rolled back: ' + out.strip()[:200])
            return 1
        print('PASS upgrade_core: %d baseline script(s) recorded as applied (version %s)' % (len(scripts), self.version))
        return 0

    def run(self):
        scripts = self.scripts()
        applied = self.applied()
        state = self.classify(scripts, applied)
        refused = [s.rel for s in scripts if state[s.rel] == 'REFUSED']
        if refused:
            for r in refused:
                print('REFUSED %s was edited after it was applied: do not change an applied script, add an upgrade script' % r)
            print('FAIL upgrade_core: %d applied script(s) changed; nothing was run' % len(refused))
            return 2
        pending = [s for s in scripts if state[s.rel] == 'pending']
        n_applied = len(scripts) - len(pending)
        if not self.lint_pending(pending):
            return 2
        if not pending:
            print('PASS upgrade_core: nothing pending (%d script(s) applied, version %s)' % (n_applied, self.version))
            return 0
        print('upgrade_core: %d pending script(s) of %d%s' % (len(pending), len(scripts),
                                                              ' (fresh install)' if applied is None else ''))
        if self.args.dry_run:
            for s in pending:
                print('  would run %-7s %s' % (s.kind, s.rel))
            print('PASS upgrade_core: dry run, nothing was run')
            return 0
        upgrade_of_existing = bool(applied)
        pre = self.snapshot() if upgrade_of_existing else None
        failed = None
        for s in pending:
            ok, ms, err = self.run_script(s)
            if not ok:
                failed = (s, ms, err)
                break
            self.record(s, 'OK', ms)
            print('  OK     %-7s %5d ms  %s' % (s.kind, ms, s.rel))
        if failed:
            s, ms, err = failed
            self.record(s, 'FAILED', ms, err)
            print('  FAILED %-7s %s: %s' % (s.kind, s.rel, err))
            print('FAIL upgrade_core: stopped at %s (recorded as FAILED); fix it and run again' % s.rel)
            return 1
        invalid = self.invalid_objects()
        if invalid:
            print('FAIL upgrade_core: invalid object(s) after the run: ' + ', '.join(invalid))
            return 1
        if pre is not None:
            import c07
            declared = sorted({t for sc in pending for t in sc.adds_rows})
            created = sorted({t for sc in pending for t in sc.created_tables})
            # intended changes of existing client rows, recorded per script with their decision (Phase A, D-164)
            expected = c07.load_expected(self.db / 'upgrade' / 'c07_expected.txt', {sc.rel for sc in pending})
            problems, notes = c07.compare(pre, self.snapshot(), declared, created, expected)
            for n in notes:
                print('  NOTE   ' + n)
            if problems:
                for pr in problems:
                    print('  CHANGED ' + pr)
                print('FAIL upgrade_core: client data changed (check C-07): ' + '; '.join(pr.split(':')[0] for pr in problems))
                return 1
            print('  client data of %d K/L table(s): unchanged%s' %
                  (len(pre[0]), (' (declared additions: ' + ', '.join(declared) + ')') if declared else ''))
        self.refresh_env()
        print('PASS upgrade_core: %d script(s) applied, 0 invalid objects' % len(pending))
        return 0

    def refresh_env(self):
        """Phase 7 step 2a (D-176): after every upgrade the environment values of ptl_env_config are detected again and
        the robot's limits copied (ptl_env_pkg.refresh_all, which never raises). Runs after the C-07 comparison, so the
        detected values are not a change of client data. Skipped while ptl_env_pkg does not exist yet."""
        rc, raw = self.sql_checked(
            "set serveroutput on\n"
            "declare\n   l_count pls_integer;\n   l_errors varchar2(4000);\n   l_status varchar2(4000);\nbegin\n"
            "   select count(*) into l_count from user_objects o\n"
            "    where o.object_name = 'PTL_ENV_PKG' and o.object_type = 'PACKAGE BODY' and o.status = 'VALID';\n"
            "   if l_count = 0 then\n      dbms_output.put_line('ENV skipped: ptl_env_pkg is not installed');\n"
            "   else\n      execute immediate 'begin :e := ptl_env_pkg.refresh_all; end;' using out l_errors;\n"
            "      commit;\n"
            "      execute immediate 'select max(e.config_value) from ptl_env_config e where e.config_key = :k'\n"
            "         into l_status using 'ROBOT_STATUS';\n"
            "      dbms_output.put_line('ENV detected; robot ' || coalesce(l_status, '-')\n"
            "         || case when l_errors is not null then '; errors: ' || l_errors end);\n"
            "   end if;\nend;\n/")
        # an error found by refresh_all (for example a robot without get_config) is reported, not fatal: it is on the
        # line that starts with "ENV"; an ORA- or SP2- on any other line is an error of this block itself
        out = [l.strip() for l in raw.splitlines() if l.strip()]
        bad = [l for l in out if not l.startswith('ENV ') and re.search(r'ORA-\d+|SP2-\d+', l)]
        if bad:
            raise SystemExit('upgrade_core: database error: ' + bad[0])
        for line in out:
            if line.startswith('ENV '):
                print('  ' + line)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--status', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--adopt-baseline', action='store_true')
    ap.add_argument('--mark-rolled-back', action='append', metavar='SCRIPT:CHECKSUM',
                    help='record that an older version of a class code script was taken back: adds a ROLLED_BACK row (repeatable)')
    ap.add_argument('--reason', default='taken back to an older version', help='note for --mark-rolled-back')
    ap.add_argument('--extra-upgrade', help='tests only: a folder of numbered scripts that run after the real ones (recorded as zz_probe/...)')
    ap.add_argument('--skip-lint', action='store_true', help='tests only: do not lint the pending upgrade scripts (C-06)')
    ap.add_argument('--connection')
    ap.add_argument('--expect-user', help='refuse to run when the connection is not this database user')
    ap.add_argument('--sqlcl')
    ap.add_argument('--root', default=str(DEFAULT_ROOT))
    a = ap.parse_args()
    r = Runner(a)
    if a.expect_user:
        user = r.lines('select user from dual;')[0]
        if user.upper() != a.expect_user.upper():
            print('upgrade_core: REFUSED: connected as %s, expected %s' % (user, a.expect_user))
            return 2
    if a.status:
        return r.status()
    if a.adopt_baseline:
        return r.adopt()
    if a.mark_rolled_back:
        return r.mark_rolled_back(a.mark_rolled_back, a.reason)
    return r.run()


if __name__ == '__main__':
    sys.exit(main())
