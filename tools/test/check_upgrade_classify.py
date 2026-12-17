#!/usr/bin/env python3
"""check_upgrade_classify.py - the rules of upgrade_core.py for applied, pending and refused scripts, on made-up rows of
ptl_install_version (no database; Phase 03c, DEF-03c-01). Usage: python3 tools/test/check_upgrade_classify.py"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / 'core' / 'tools'))
import upgrade_core  # noqa: E402

fails = 0


def check(name, ok, detail=''):
    global fails
    if not ok:
        fails += 1
    print(('PASS ' if ok else 'FAIL ') + name + (' - ' + detail if detail else ''))


class S:
    def __init__(self, rel, cls, checksum):
        self.rel, self.cls, self.checksum = rel, cls, checksum


classify = upgrade_core.Runner.classify
P = 'packages/p.pkb'
O = 'upgrade/0001_x.sql'
cases = [
    # (name, script, applied rows in id order, expected state)
    ('code: last OK row has the file text -> applied', S(P, 'code', 'v2'), [(P, 'v1', 'OK'), (P, 'v2', 'OK')], 'applied'),
    ('code: new text -> pending', S(P, 'code', 'v3'), [(P, 'v1', 'OK'), (P, 'v2', 'OK')], 'pending'),
    ('code: file went back to an older text (rollback) -> pending', S(P, 'code', 'v1'), [(P, 'v1', 'OK'), (P, 'v2', 'OK')], 'pending'),
    ('code: older text re-applied after the rollback -> applied', S(P, 'code', 'v1'),
     [(P, 'v1', 'OK'), (P, 'v2', 'OK'), (P, 'v1', 'OK'), (P, 'v2', 'ROLLED_BACK')], 'applied'),
    ('code: a ROLLED_BACK row never counts as applied', S(P, 'code', 'v2'),
     [(P, 'v1', 'OK'), (P, 'v2', 'OK'), (P, 'v1', 'OK'), (P, 'v2', 'ROLLED_BACK')], 'pending'),
    ('code: a FAILED last row does not count -> pending', S(P, 'code', 'v2'), [(P, 'v1', 'OK'), (P, 'v2', 'FAILED')], 'pending'),
    ('code: never applied -> pending', S(P, 'code', 'v1'), [], 'pending'),
    ('once: applied with the same checksum -> applied', S(O, 'once', 'a'), [(O, 'a', 'OK')], 'applied'),
    ('once: edited after it was applied -> REFUSED', S(O, 'once', 'b'), [(O, 'a', 'OK')], 'REFUSED'),
    ('once: only a FAILED row -> pending', S(O, 'once', 'a'), [(O, 'a', 'FAILED')], 'pending'),
    ('fresh install (no version table) -> pending', S(P, 'code', 'v1'), None, 'pending'),
]
for name, s, rows, want in cases:
    got = classify(None, [s], rows)[s.rel]
    check(name, got == want, 'got ' + got)
print('SUMMARY ' + ('all PASS' if not fails else '%d FAIL' % fails))
sys.exit(1 if fails else 0)
