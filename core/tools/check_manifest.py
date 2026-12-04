#!/usr/bin/env python3
"""check_manifest.py - the baseline manifest lists exactly the script files of core/database (Phase 03b T35).
Every file under ddl/tables, ddl/constraints, ddl/triggers, ddl/views, ddl/changes, packages and data must be a line of
baseline/manifest.txt, and every manifest line must be an existing file; upgrade/ holds the numbered scripts NNNN_<what>.sql
(a file there with another name is an error). Exit 1 with a line per problem. Usage: python3 core/tools/check_manifest.py [--root DIR]"""
import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
FOLDERS = ['ddl/tables', 'ddl/constraints', 'ddl/triggers', 'ddl/views', 'ddl/changes', 'packages', 'data']


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', default=str(ROOT))
    a = ap.parse_args()
    db = pathlib.Path(a.root) / 'core' / 'database'
    listed = []
    for raw in (db / 'baseline' / 'manifest.txt').read_text(encoding='utf-8').splitlines():
        if raw.strip() and not raw.lstrip().startswith('#'):
            parts = raw.split('\t')
            if len(parts) != 3 or parts[0] not in ('INSTALL', 'SEED') or parts[1] not in ('once', 'code'):
                print('manifest: bad line: ' + raw)
                return 1
            listed.append(parts[2])
    problems = []
    dup = {p for p in listed if listed.count(p) > 1}
    problems += ['manifest: %s listed twice' % p for p in sorted(dup)]
    files = set()
    for folder in FOLDERS:
        for f in sorted((db / folder).glob('*')):
            if f.is_file() and f.name != '.gitkeep':
                files.add(f.relative_to(db).as_posix())
    problems += ['file not in the manifest: ' + f for f in sorted(files - set(listed))]
    problems += ['manifest line without a file: ' + p for p in sorted(set(listed) - files) if not (db / p).exists()]
    up = db / 'upgrade'
    if up.is_dir():
        for f in sorted(up.glob('*')):
            if f.is_file() and f.name not in ('README.md', '.gitkeep') and not re.fullmatch(r'\d{4}_[a-z0-9_]+\.sql', f.name):
                problems.append('upgrade script with a bad name (NNNN_what.sql): ' + f.name)
    versions = []
    mm = re.search(r'^#\s*baseline_version:\s*(\S+)', (db / 'baseline' / 'manifest.txt').read_text(encoding='utf-8'), re.M)
    versions.append(mm.group(1) if mm else None)
    if up.is_dir():
        for f in sorted(up.glob('[0-9][0-9][0-9][0-9]_*.sql')):
            mv = re.search(r'^--\s*module_version:\s*(\S+)', f.read_text(encoding='utf-8'), re.M)
            if not mv:
                problems.append('upgrade script without "-- module_version:": ' + f.name)
            else:
                versions.append(mv.group(1))
    if versions and versions[-1] and (db / 'VERSION').read_text().strip() != versions[-1]:
        problems.append('VERSION is %s but the last script belongs to %s' % ((db / 'VERSION').read_text().strip(), versions[-1]))
    for p in problems:
        print('MANIFEST ' + p)
    print('MANIFEST %s: %d manifest line(s), %d script file(s), %d problem(s)' %
          ('OK' if not problems else 'FAILED', len(listed), len(files), len(problems)))
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
