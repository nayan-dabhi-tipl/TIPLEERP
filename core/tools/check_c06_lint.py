#!/usr/bin/env python3
"""check_c06_lint.py - check C-06: an upgrade script uses only statements that cannot harm client data (Phase 03b T37,
README 5.3).

Lints the numbered scripts of core/database/upgrade (or the files given). Allowed statements:
   create table, create [unique] index, create sequence, create [or replace] view, create or replace package / package body /
   trigger / procedure / function / type, alter table X add ..., comment on, insert into, merge into (default rows; a matched
   branch may update only core-owned columns), update (only the core-owned columns of the registry), commit and the SQL*Plus
   commands set, prompt, define, column, whenever, rem.
Not allowed: drop, truncate, delete, rename, grant, revoke, alter table ... modify / drop / rename / disable, create or replace
   table, an anonymous block (declare, begin), host, @, @@, exec, any other statement, and every object that is not ptl_ (check C-01
   names). An update of a client table column that is not listed in core_owned_columns of core/database/ptl_table_owner.csv is a
   violation; so is an update of a control table.
Three reviewed exceptions, written by the author on a comment line directly above the statement:
   -- c06-allow: widen <reason>    an alter table ... modify that only widens a column
   -- c06-allow: block <reason>    an anonymous PL/SQL block (for example a data migration), reviewed by a person
   -- c06-allow: constraint <reason>   "alter table <t> drop constraint ptl_..." where <t> is a CONTROL table (class C of the
                                   registry), to replace a constraint that the same script adds again (Phase 03c, DEF-03c-01)
Every script needs the line "-- module_version: x.y.z". Rows added to a client table (insert, merge insert) must be declared in a header
line "-- adds-rows: <table>" (check C-07 then allows extra rows in that table).
Usage: python3 core/tools/check_c06_lint.py [--root DIR] [--registry FILE] [FILE ...]      Exit 1 with file:line and the rule.
"""
import argparse
import fnmatch
import pathlib
import re
import sys

import check_c01_static
import sqlscan

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
OK_SQLPLUS = ('set', 'prompt', 'define', 'column', 'whenever', 'rem', 'remark', 'commit', 'undefine')
SPLIT_TOP = re.compile(r',(?![^(]*\))')
NAME = r'([a-z_][\w$#.]*)'


def allow_annotation(raw_lines, line, kind):
    """True when one of the 3 comment lines above the statement carries -- c06-allow: <kind>."""
    for l in raw_lines[max(0, line - 4):line - 1]:
        if re.search(r'--\s*c06-allow:\s*' + kind + r'\b', l):
            return True
    return False


def set_columns(text):
    cols = []
    for part in SPLIT_TOP.split(text):
        m = re.match(r'\s*(?:[a-z_]\w*\.)?([a-z_][\w$#]*)\s*=', part)
        if m:
            cols.append(m.group(1))
    return cols


def check_columns(reg, table, cols, add, line, what):
    table = table.split('.')[-1]
    cls, owned, status = reg.get(table, (None, set(), None))
    if cls is None:
        add(line, 'update-unknown-table', '%s is not in the registry' % table)
    elif cls == 'C':
        add(line, 'update-control-table', 'update of %s: control table, insert only' % table)
    else:
        for c in cols:
            if c not in owned:
                add(line, 'update-client-column', '%s of %s is not a core-owned column (%s)' % (c, table, what))


def check_declared(reg, table, declared, add, line):
    """An insert into a client table (class K or L) must be declared with "-- adds-rows: <table>" in the header."""
    table = table.split('.')[-1]
    if reg.get(table, (None,))[0] in ('K', 'L') and table not in declared:
        add(line, 'undeclared-row-addition', 'rows are added to %s: declare it with "-- adds-rows: %s"' % (table, table))


def lint(rel, text, reg, allow):
    hits = []
    raw_lines = text.split('\n')

    def add(line, rule, what):
        hits.append((rel, line, rule, what))

    if not re.search(r'^--\s*module_version:\s*\S+', text, re.M):
        add(1, 'header', 'missing "-- module_version: x.y.z"')
    declared = {t.lower() for m in re.finditer(r'^--\s*adds-rows:\s*(.+)$', text, re.M) for t in re.split(r'[,\s]+', m.group(1)) if t}
    for h in check_c01_static.scan_file(rel, text, reg, allow, True):
        add(h[1], 'c01-' + h[2], h[3])
    for st in sqlscan.statements(text):
        t = re.sub(r'\s+', ' ', st.text).strip()
        if st.kind == 'sqlplus':
            word = re.match(r'(@@?|[a-z]+)', t).group(1) if t else ''
            if word not in OK_SQLPLUS:
                add(st.line, 'sqlplus-command', t[:60])
            continue
        if st.kind == 'plsql':
            if re.match(r'(declare|begin)\b', t):
                if not allow_annotation(raw_lines, st.line, 'block'):
                    add(st.line, 'anonymous-block', 'anonymous PL/SQL block (reviewed exception: -- c06-allow: block <reason>)')
            elif not re.match(r'create or replace (editionable |noneditionable )?(package|trigger|function|procedure|type)\b', t):
                add(st.line, 'not-allowed-statement', t[:60])
            continue
        m = re.match(r'alter table ' + NAME + r' (\w+)', t)
        if m:
            verb = m.group(2)
            if verb == 'add':
                continue
            if verb == 'modify':
                if not allow_annotation(raw_lines, st.line, 'widen'):
                    add(st.line, 'alter-modify', 'alter table %s modify (reviewed exception: -- c06-allow: widen <reason>)' % m.group(1))
            elif verb == 'drop' and re.match(r'alter table ' + NAME + r' drop constraint ptl_\w+$', t) \
                    and reg.get(m.group(1).split('.')[-1], (None,))[0] == 'C' \
                    and allow_annotation(raw_lines, st.line, 'constraint'):
                # reviewed exception (Phase 03c, DEF-03c-01): a constraint of a CONTROL table is replaced (dropped and added
                # again in the same script); control tables hold no client data
                continue
            else:
                add(st.line, 'alter-' + verb, 'alter table %s %s' % (m.group(1), verb))
            continue
        if re.match(r'create or replace table\b', t):
            add(st.line, 'create-or-replace-table', t[:60])
        elif re.match(r'create (table|sequence|(unique |bitmap )?index|(or replace )?view|or replace view)\b', t):
            continue
        elif re.match(r'(comment on|insert into)\b', t):
            m = re.match(r'insert into ' + NAME, t)
            if m:
                check_declared(reg, m.group(1), declared, add, st.line)
            continue
        elif re.match(r'update\b', t):
            m = re.match(r'update ' + NAME + r'(?: [a-z_]\w*)? set (.*?)(?: where |$)', t)
            if not m:
                add(st.line, 'not-allowed-statement', t[:60])
            else:
                check_columns(reg, m.group(1), set_columns(m.group(2)), add, st.line, 'update')
        elif re.match(r'merge into\b', t):
            m = re.match(r'merge into ' + NAME, t)
            if m and re.search(r'when not matched then insert', t):
                check_declared(reg, m.group(1), declared, add, st.line)
            if re.search(r'when matched then delete|\bdelete where\b', t):
                add(st.line, 'merge-delete', 'merge with a delete branch')
            u = re.search(r'when matched then update set (.*?)(?: where | delete | when not matched |$)', t)
            if u and m:
                check_columns(reg, m.group(1), set_columns(u.group(1)), add, st.line, 'merge')
        else:
            word = re.match(r'(\w+)', t).group(1) if t else ''
            rule = word if word in ('drop', 'truncate', 'delete', 'rename', 'grant', 'revoke') else 'not-allowed-statement'
            add(st.line, rule, t[:60])
    return hits


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--root', default=str(ROOT))
    ap.add_argument('--registry')
    ap.add_argument('--allowlist', default=str(HERE / 'c01_allowlist.txt'))
    ap.add_argument('--c06-allowlist', default=str(HERE / 'c06_allowlist.txt'))
    ap.add_argument('files', nargs='*')
    a = ap.parse_args()
    root = pathlib.Path(a.root).resolve()
    db = root / 'core' / 'database'
    reg = sqlscan.registry(a.registry or db / 'ptl_table_owner.csv')
    allow = check_c01_static.load_allow(a.allowlist)
    c06_allow = check_c01_static.load_allow(a.c06_allowlist)
    files = [pathlib.Path(f) for f in a.files] if a.files else sorted((db / 'upgrade').glob('[0-9][0-9][0-9][0-9]_*.sql'))
    hits = []
    for f in files:
        f = f if f.is_absolute() else root / f
        try:
            rel = f.relative_to(db).as_posix()
        except ValueError:
            rel = f.name
        hits += [h for h in lint(rel, f.read_text(encoding='utf-8'), reg, allow)
                 if not any(fnmatch.fnmatch(rel, g) and r in (h[2], '*') and rx.search(h[3]) for g, r, rx in c06_allow)]
    for rel, line, rule, what in hits:
        print('C-06 %-24s %s:%d: %s' % (rule, rel, line, what))
    print('C-06 upgrade lint %s: %d script(s), %d violation(s)' % ('OK' if not hits else 'FAILED', len(files), len(hits)))
    return 1 if hits else 0


if __name__ == '__main__':
    sys.exit(main())
