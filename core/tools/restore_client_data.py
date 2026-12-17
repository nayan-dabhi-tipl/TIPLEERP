#!/usr/bin/env python3
"""restore_client_data.py - restores the client data of a backup onto a freshly installed core (Phase 03b T42).

After `uninstall_core.sql`, `install_core.sql`, `install_demo.sql` and `install_client.sql` the seeds have re-created the default
rows with new audit values. This tool brings the client's own values back from the backup folder made by
tools/backup/backup_all.sh (its data/ptl_<table>.sql INSERT files):
   1. every client table (class K and L of the registry) gets a staging table zz_r_<name> filled by the backup INSERT file;
   2. ids are checked: a row that the seeds re-created must carry the same surrogate id as in the backup (all foreign keys use
      ids); any difference stops the restore before anything changes;
   3. class K: a row that exists (same unique business key) is updated with the backed-up business columns (every column except
      id and the audit columns); a row that the seeds do not hold is inserted with its id; class L (logs): rows are inserted
      with their ids when the id is missing;
   4. every sequence is restarted above the maximum id; the staging tables are dropped (also after an error).
Business columns means all columns but id and the audit columns (created_by, created_at, updated_by, updated_at, row_version):
the audit columns of a re-created row are new, they are not restored. No password or value is printed.
Usage: python3 core/tools/restore_client_data.py <backup folder> [--connection NAME] [--dry-run]
Exit 1 when a check fails. The portal schema is the connection's user; only ptl_ and zz_r_ objects are touched.
"""
import argparse
import csv
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
KEY_OVERRIDE = {'ptl_app': ['APP_CODE'], 'ptl_theme_token': ['TOKEN_CODE']}
AUDIT = {'CREATED_BY', 'CREATED_AT', 'UPDATED_BY', 'UPDATED_AT', 'ROW_VERSION'}
# parents first (foreign keys): category, parameters, theme, brand, applications, roles, users, then their children
ORDER = ['ptl_menu_category', 'ptl_config_param', 'ptl_theme_token', 'ptl_brand_asset', 'ptl_app', 'ptl_role', 'ptl_user',
         'ptl_menu', 'ptl_role_app', 'ptl_user_role', 'ptl_user_pref', 'ptl_activity_log', 'ptl_error_log']


class Db:
    def __init__(self, conn, sqlcl):
        self.conn, self.sqlcl = conn, sqlcl

    def run(self, text, timeout=1800):
        script = ('set define off\nset sqlblanklines on\nset feedback off\nset heading off\nset pagesize 0\nset linesize 2000\n'
                  'set trimout on\nset serveroutput on size unlimited\n' + text + '\nexit\n')
        r = subprocess.run([self.sqlcl, '-S', '-name', self.conn], input=script, capture_output=True, text=True, timeout=timeout)
        return r.stdout

    def lines(self, query):
        out = self.run(query)
        if re.search(r'ORA-\d+|SP2-\d+', out):
            raise SystemExit('restore: database error: ' + next(l for l in out.splitlines() if re.search('ORA-|SP2-', l)).strip())
        return [l.strip() for l in out.splitlines() if l.strip()]


def entry_trigger(action):
    """disables or enables the single entry point trigger of ptl_app (Phase 6, D-177) when it exists"""
    return ("declare l_n number; begin select count(*) into l_n from user_triggers where trigger_name = 'PTL_APP_ENTRY_BI'; "
            "if l_n > 0 then execute immediate 'alter trigger ptl_app_entry_bi %s'; end if; end;\n/" % action)


def registry():
    out = {}
    with open(ROOT / 'core' / 'database' / 'ptl_table_owner.csv', newline='', encoding='utf-8') as fh:
        for r in csv.DictReader([l for l in fh if l.strip() and not l.lstrip().startswith('#')]):
            out[r['table_name']] = r
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('backup')
    ap.add_argument('--connection', default=os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP'))
    ap.add_argument('--sqlcl', default=os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql')))
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--replace', action='store_true', help='fresh install only: delete the seeded rows of every client table and load the backup rows with their own ids (all columns)')
    a = ap.parse_args()
    data = pathlib.Path(a.backup).expanduser() / 'data'
    db = Db(a.connection, a.sqlcl)
    reg = registry()
    tables = [t for t in ORDER if reg.get(t, {}).get('class') in ('K', 'L') and reg[t]['status'] == 'active']
    missing = [t for t in tables if not (data / (t + '.sql')).exists()]
    if missing:
        print('restore: backup file missing: ' + ', '.join(missing))
        return 1
    short = {t: 'zz_r_' + t[4:] for t in tables}
    plan = []   # (table, columns, key columns, nullable key columns)
    names = ", ".join("'%s'" % t.upper() for t in tables)
    colmap, keymap = {}, {}
    for l in db.lines("select table_name || '|' || column_name from user_tab_cols where table_name in (%s) "
                      "and hidden_column = 'NO' and virtual_column = 'NO' order by table_name, column_id;" % names):
        t, c = l.split('|')
        colmap.setdefault(t.lower(), []).append(c)
    for l in db.lines("select uc.table_name || '|' || uc.constraint_name || '|' || cc.column_name from user_constraints uc "
                      "join user_cons_columns cc on cc.constraint_name = uc.constraint_name where uc.constraint_type = 'U' "
                      "and uc.table_name in (%s) order by uc.table_name, uc.constraint_name, cc.position;" % names):
        t, cn, c = l.split('|')
        keymap.setdefault(t.lower(), {}).setdefault(cn, []).append(c)
    for t in tables:
        cols = colmap.get(t, [])
        keys = KEY_OVERRIDE.get(t) or (list(keymap.get(t, {}).values())[0] if keymap.get(t) else [])
        plan.append((t, cols, keys, set()))
        if reg[t]['class'] == 'K' and not keys:
            print('restore: %s has no unique key' % t)
            return 1
    print('restore: %d tables, backup %s' % (len(plan), data))
    if a.dry_run:
        for t, cols, keys, _ in plan:
            print('  %-20s class %s key (%s)' % (t, reg[t]['class'], ', '.join(keys) or 'id'))
        return 0
    # 1. staging tables
    load = ['whenever sqlerror exit failure rollback', 'alter session disable parallel dml;']
    for t, cols, keys, _ in plan:
        s = short[t]
        load.append('create table %s as select * from %s where 1 = 0;' % (s, t))
        load.append('begin for c in (select column_name from user_tab_columns where table_name = upper(\'%s\') and nullable = \'N\') '
                    'loop execute immediate \'alter table %s modify (\' || c.column_name || \' null)\'; end loop; end;\n/' % (s, s))
    db.run('\n'.join(load))
    trigger_off = False
    try:
        for t, cols, keys, _ in plan:
            text = (data / (t + '.sql')).read_text(encoding='utf-8')
            text = re.sub(r'(?i)insert into ptl_(\w+)', lambda m: 'Insert into zz_r_' + m.group(1), text)
            tmp = pathlib.Path(os.path.expanduser('~/.cache/ptl-test')) / ('restore_' + t + '.sql')
            tmp.write_text('set define off\nset sqlblanklines on\nalter session disable parallel dml;\n' + text + '\ncommit;\n', encoding='utf-8')
            os.chmod(tmp, 0o600)
            out = db.run('whenever sqlerror exit failure rollback\n@' + str(tmp))
            tmp.unlink()
            if re.search(r'ORA-\d+', out):
                print('restore: loading %s failed: %s' % (t, next(l for l in out.splitlines() if 'ORA-' in l).strip()))
                return 1
        # 2. id check
        problems = []
        checks = []
        for t, cols, keys, nullable in plan:
            if reg[t]['class'] != 'K':
                continue
            on = ' and '.join('(t.%s = s.%s or (t.%s is null and s.%s is null))' % (k, k, k, k) for k in keys)
            checks.append("select '%s' || '|' || count(*) from %s t join %s s on %s where t.id <> s.id" % (t, t, short[t], on))
        for l in db.lines(' union all '.join(checks) + ';'):
            t, n = l.split('|')
            if n != '0':
                problems.append('%s: %s row(s) carry another id than in the backup' % (t, n))
        if problems and not a.replace:
            print('restore: STOPPED, nothing was changed:\n  ' + '\n  '.join(problems))
            return 1
        # 3. merge
        # Phase 6 (D-177): trigger ptl_app_entry_bi lets a ptl_app row in only through ptl_registry_pkg; a restore puts
        # back rows that existed (with their ids), so the trigger is off during the merge and on again in finally
        db.run(entry_trigger('disable'))
        trigger_off = True
        body = ['whenever sqlerror exit failure rollback', 'alter session disable parallel dml;']
        if a.replace:
            # fresh install: the seeds gave other ids than the backup; children are deleted first, then every backup row is loaded
            for t, cols, keys, _ in reversed(plan):
                body.append('delete from %s;' % t)
            for t, cols, keys, _ in plan:
                allc = ', '.join(cols)
                body.append('insert into %s (%s) select %s from %s s;' % (t, allc, ', '.join('s.' + c for c in cols), short[t]))
            plan_merge = []
        else:
            plan_merge = plan
        for t, cols, keys, nullable in plan_merge:
            s = short[t]
            biz = [c for c in cols if c != 'ID' and c not in AUDIT and c not in keys]
            if reg[t]['class'] == 'K':
                on = ' and '.join('(t.%s = s.%s or (t.%s is null and s.%s is null))' % (k, k, k, k) for k in keys)
                if biz:
                    sets = ', '.join('t.%s = (select s2.%s from %s s2 where s2.id = t.id)' % (c, c, s) for c in biz)
                    body.append('update %s t set %s where exists (select null from %s s where %s);' % (t, sets, s, on))
                allc = ', '.join(cols)
                sel = ', '.join('s.' + c for c in cols)
                body.append('insert into %s (%s) select %s from %s s where not exists (select null from %s t where %s);'
                            % (t, allc, sel, s, t, on))
            else:
                allc = ', '.join(cols)
                sel = ', '.join('s.' + c for c in cols)
                body.append('insert into %s (%s) select %s from %s s where not exists (select null from %s t where t.id = s.id);'
                            % (t, allc, sel, s, t))
        body.append('commit;')
        out = db.run('\n'.join(body))
        if re.search(r'ORA-\d+', out):
            print('restore: the merge failed and was rolled back: ' + next(l for l in out.splitlines() if 'ORA-' in l).strip())
            return 1
        # 4. sequences
        seq = []
        for t, cols, keys, _ in plan:
            seq.append("declare l_max number; begin select coalesce(max(id), 0) + 1 into l_max from %s; "
                       "execute immediate 'alter sequence %s_seq restart start with ' || l_max; end;\n/" % (t, t))
        db.run('\n'.join(seq))
        union = ' union all '.join("select '%s' || ' ' || count(*) from %s" % (t[4:], t) for t, _, _, _ in plan)
        print('restore: done. rows: ' + ', '.join(db.lines(union + ';')))
        return 0
    finally:
        if trigger_off:
            db.run(entry_trigger('enable'))
        drop = '\n'.join("declare l_n number; begin select count(*) into l_n from user_tables where table_name = upper('%s'); "
                         "if l_n > 0 then execute immediate 'drop table %s purge'; end if; end;\n/" % (short[t], short[t])
                         for t in tables)
        db.run(drop)


if __name__ == '__main__':
    sys.exit(main())
