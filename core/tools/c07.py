#!/usr/bin/env python3
"""c07.py - compare two client data snapshots (check C-07, Phase 03b T39 and T41).

A snapshot is the output of core/database/tests/snapshot_client_data.sql: CLIENT|table|rows|hash for every client table and
ROW|table|id|row hash for every row of a class K table. compare(old, new, allow_added) returns the problems:
   a table whose rows or hash differ                      -> CHANGED (strict, the default for every table)
   a table in allow_added (an upgrade script declared "-- adds-rows: <table>"): every old row must still exist with the same
   hash and the table may have more rows; a removed or changed old row is CHANGED, an extra row is only a note
   expected ({TABLE: {'removed': (n, why), 'changed': (n, why)}}, from core/database/upgrade/c07_expected.txt): up to n
   existing rows of the table may be removed / changed as a decision recorded there; more is still a problem.
Usage: python3 core/tools/c07.py OLD NEW [--allow-added table,table] [--allow-new-tables table,table]
       [--expect TABLE:removed|changed:N,...]
Exit 1 when a problem is found."""
import pathlib
import sys


def load(path):
    tables, rows = {}, {}
    for line in open(path, encoding='utf-8'):
        parts = line.rstrip('\n').split('|')
        if parts[0] == 'CLIENT' and len(parts) == 4:
            tables[parts[1]] = (int(parts[2]), int(parts[3]))
        elif parts[0] == 'ROW' and len(parts) == 4:
            rows.setdefault(parts[1], {})[parts[2]] = parts[3]
    return tables, rows


def load_expected(path, scripts):
    """The expectations of c07_expected.txt for the given script names (upgrade/NNNN_x.sql), as compare() takes them."""
    out = {}
    p = pathlib.Path(path)
    if not p.is_file():
        return out
    for raw in p.read_text(encoding='utf-8').splitlines():
        if not raw.strip() or raw.lstrip().startswith('#'):
            continue
        script, table, kind, count, why = (raw.split('\t') + [''] * 5)[:5]
        if script not in scripts or kind not in ('removed', 'changed'):
            continue
        e = out.setdefault(table.strip().upper(), {})
        prev = e.get(kind, (0, ''))
        e[kind] = (prev[0] + int(count), (prev[1] + '; ' if prev[1] else '') + why.strip())
    return out


def compare(old, new, allow_added=(), allow_new_tables=(), expected=None):
    """old and new are (tables, rows) as returned by load. Returns (problems, notes)."""
    expected = {t.upper(): v for t, v in (expected or {}).items()}
    allow = {t.upper() for t in allow_added}
    allow_new = {t.upper() for t in allow_new_tables}
    (ot, orow), (nt, nrow) = old, new
    problems, notes = [], []
    for t in sorted(set(ot) | set(nt)):
        if t not in nt:
            problems.append('%s: table is missing now' % t)
        elif t not in ot:
            if t in allow_new:
                notes.append('%s: new table created by the upgrade' % t)
            else:
                problems.append('%s: table is new' % t)
        elif t in allow or t in expected:
            o, n = orow.get(t, {}), nrow.get(t, {})
            if not o and ot[t][0] > 0:
                problems.append('%s: declared changes need a row level snapshot (class K table)' % t)
                continue
            exp = expected.get(t, {})
            lost = sorted(set(o) - set(n))
            changed = sorted(i for i in set(o) & set(n) if o[i] != n[i])
            added = len(set(n) - set(o))
            unexpected = False
            for what, ids in (('removed', lost), ('changed', changed)):
                if not ids:
                    continue
                limit, why = exp.get(what, (0, ''))
                if len(ids) <= limit:
                    notes.append('%s: %d existing row(s) %s as expected (%s)' % (t, len(ids), what, why))
                else:
                    unexpected = True
                    problems.append('%s: %d existing row(s) %s (ids %s)' % (t, len(ids), what, ','.join(ids[:5])))
            if added:
                if t in allow:
                    if not unexpected:
                        notes.append('%s: %d row(s) added as declared' % (t, added))
                else:
                    problems.append('%s: %d row(s) added without "-- adds-rows:"' % (t, added))
            if not added and not lost and not changed:
                notes.append('%s: unchanged although changes were declared' % t)
        elif ot[t] != nt[t]:
            problems.append('%s: rows %d -> %d, hash %d -> %d' % (t, ot[t][0], nt[t][0], ot[t][1], nt[t][1]))
    return problems, notes


def main():
    args = sys.argv[1:]
    options = {'--allow-added': [], '--allow-new-tables': [], '--expect': []}
    for option in options:
        if option in args:
            i = args.index(option)
            options[option] = [t for t in args[i + 1].split(',') if t]
            del args[i:i + 2]
    problems, notes = compare(
        load(args[0]),
        load(args[1]),
        options['--allow-added'],
        options['--allow-new-tables'],
        {t.upper(): {k: (int(c), 'expected on the command line')}
         for t, k, c in (e.split(':') for e in options['--expect'])},
    )
    for n in notes:
        print('C-07 NOTE    ' + n)
    for p in problems:
        print('C-07 CHANGED ' + p)
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
