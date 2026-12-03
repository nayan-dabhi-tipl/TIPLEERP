#!/usr/bin/env python3
"""check_c01_static.py - check C-01: the core scripts touch only ptl_ objects and never destroy client data (Phase 03b T37,
D-087 rule 2).

Scans the SQL files of core/database (ddl, packages, data, install, upgrade; not tests, not the dev uninstall script) statement
by statement (core/tools/sqlscan.py ignores comments and strings) and reports, with file and line:
   foreign-object   an object name that does not start with ptl_ in a create / alter / drop / truncate / comment statement, or
                    as the table of insert, merge, update, delete, from, join, references (allowed: dual, sys, user_* and
                    all_* dictionary views, apex_*, dbms_*, utl_*, owa_*, htp*, and variables l_ p_ co_ g_ t_ r_ c_ v_ e_)
   client-destructive  drop, truncate or delete on a table of class K or L of the registry, or "create or replace table"
                    (script files only: runtime code in packages may purge its own log rows, which is reviewed separately)
Exceptions: core/tools/c01_allowlist.txt (file glob TAB rule TAB regex, each with a reason).
Usage: python3 core/tools/check_c01_static.py [--root DIR] [--registry FILE] [FILE ...]   (files are paths under the root)
Exit 1 with a line per violation.
"""
import argparse
import fnmatch
import pathlib
import re
import sys

import sqlscan

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
FOLDERS = ['ddl', 'packages', 'data', 'install', 'upgrade']
SKIP = ('install/uninstall_core.sql',)

NAME = r'([a-z_][\w$#.]*)'
DDL = re.compile(r'\b(?:create|alter|drop|truncate)\s+(?:or\s+replace\s+)?(?:editionable\s+|noneditionable\s+)?'
                 r'(?:unique\s+|bitmap\s+)?'
                 r'(?:table|view|sequence|index|trigger|package(?:\s+body)?|procedure|function|type|synonym|materialized\s+view)'
                 r'\s+(?:if\s+(?:not\s+)?exists\s+)?' + NAME)
COMMENT_ON = re.compile(r'\bcomment\s+on\s+(?:table|column)\s+' + NAME)
INDEX_ON = re.compile(r'\bcreate\s+(?:unique\s+|bitmap\s+)?index\s+\S+\s+on\s+' + NAME)
DML = re.compile(r'\b(?:insert\s+into|merge\s+into|delete\s+from|update)\s+' + NAME)
REFS = re.compile(r'\breferences\s+' + NAME)
FROM_JOIN = re.compile(r'\b(?:from|join)\s+' + NAME + r'(\s*\()?')
DESTRUCTIVE = re.compile(r'\b(drop\s+table|truncate\s+table|truncate|delete\s+from|create\s+or\s+replace\s+table)\s+'
                         r'(?:if\s+exists\s+)?' + NAME)


def load_allow(path):
    out = []
    if pathlib.Path(path).exists():
        for raw in pathlib.Path(path).read_text(encoding='utf-8').splitlines():
            if raw.strip() and not raw.lstrip().startswith('#'):
                g, r, rx = raw.split('\t')
                out.append((g.strip(), r.strip(), re.compile(rx.strip())))
    return out


def scan_file(rel, text, reg, allow, is_script):
    hits = []

    def add(line, rule, what):
        if not any(fnmatch.fnmatch(rel, g) and r in (rule, '*') and rx.search(what) for g, r, rx in allow):
            hits.append((rel, line, rule, what))

    for st in sqlscan.statements(text):
        if st.kind == 'sqlplus':
            continue
        t = st.text
        ctes = sqlscan.cte_names(t)
        found = []
        for rx in (DDL, COMMENT_ON, INDEX_ON, DML, REFS):
            found += [(m.group(1), m.start()) for m in rx.finditer(t)]
        found += [(m.group(1), m.start()) for m in FROM_JOIN.finditer(t) if not m.group(2)]
        for n, pos in found:
            if not sqlscan.allowed_name(n) and n not in ctes:
                add(st.line + t.count('\n', 0, pos), 'foreign-object', n)
        if is_script:
            for m in DESTRUCTIVE.finditer(t):
                name = m.group(2).split('.')[-1]
                if reg.get(name, (None,))[0] in ('K', 'L') or m.group(1).startswith('create or replace table'):
                    add(st.line + t.count('\n', 0, m.start()), 'client-destructive', '%s %s' % (m.group(1), name))
    return hits


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--root', default=str(ROOT))
    ap.add_argument('--registry')
    ap.add_argument('--allowlist', default=str(HERE / 'c01_allowlist.txt'))
    ap.add_argument('files', nargs='*')
    a = ap.parse_args()
    root = pathlib.Path(a.root).resolve()
    db = root / 'core' / 'database'
    reg = sqlscan.registry(a.registry or db / 'ptl_table_owner.csv')
    allow = load_allow(a.allowlist)
    files = []
    if a.files:
        files = [pathlib.Path(f) for f in a.files]
    else:
        for folder in FOLDERS:
            files += sorted((db / folder).glob('*.sql')) + sorted((db / folder).glob('*.pk[sb]'))
    hits = []
    scanned = 0
    for f in files:
        f = f if f.is_absolute() else root / f
        try:
            rel = f.relative_to(db).as_posix()
        except ValueError:
            rel = f.name
        if rel in SKIP:
            continue
        scanned += 1
        hits += scan_file(rel, f.read_text(encoding='utf-8'), reg, allow, not rel.startswith('packages/'))
    for rel, line, rule, what in hits:
        print('C-01 %-18s %s:%d: %s' % (rule, rel, line, what))
    print('C-01 static scan %s: %d file(s), %d violation(s)' % ('OK' if not hits else 'FAILED', scanned, len(hits)))
    return 1 if hits else 0


if __name__ == '__main__':
    sys.exit(main())
