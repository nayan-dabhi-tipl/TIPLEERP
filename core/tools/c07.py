#!/usr/bin/env python3
"""c07.py - compare two client data snapshots (check C-07, Phase 03b T39 and T41).

A snapshot is the output of core/database/tests/snapshot_client_data.sql: CLIENT|table|rows|hash for every client table and
ROW|table|id|row hash for every row of a class K table. compare(old, new, allow_added) returns the problems:
   a table whose rows or hash differ                      -> CHANGED (strict, the default for every table)
   a table in allow_added (an upgrade script declared "-- adds-rows: <table>"): every old row must still exist with the same
   hash and the table may have more rows; a removed or changed old row is CHANGED, an extra row is only a note
Usage: python3 core/tools/c07.py OLD NEW [--allow-added table,table] [--allow-new-tables table,table]
Exit 1 when a problem is found."""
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


def compare(old, new, allow_added=(), allow_new_tables=()):
    """old and new are (tables, rows) as returned by load. Returns (problems, notes)."""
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
        elif t in allow:
            o, n = orow.get(t, {}), nrow.get(t, {})
            if not o and ot[t][0] > 0:
                problems.append('%s: declared additions need a row level snapshot (class K table)' % t)
                continue
            lost = sorted(set(o) - set(n))
            changed = sorted(i for i in set(o) & set(n) if o[i] != n[i])
            if lost:
                problems.append('%s: %d existing row(s) removed (ids %s)' % (t, len(lost), ','.join(lost[:5])))
            if changed:
                problems.append('%s: %d existing row(s) changed (ids %s)' % (t, len(changed), ','.join(changed[:5])))
            added = len(set(n) - set(o))
            if added and not lost and not changed:
                notes.append('%s: %d row(s) added as declared' % (t, added))
            if not added and not lost and not changed:
                notes.append('%s: unchanged although additions were declared' % t)
        elif ot[t] != nt[t]:
            problems.append('%s: rows %d -> %d, hash %d -> %d' % (t, ot[t][0], nt[t][0], ot[t][1], nt[t][1]))
    return problems, notes


def main():
    args = sys.argv[1:]
    options = {'--allow-added': [], '--allow-new-tables': []}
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
    )
    for n in notes:
        print('C-07 NOTE    ' + n)
    for p in problems:
        print('C-07 CHANGED ' + p)
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
