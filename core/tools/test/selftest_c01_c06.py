#!/usr/bin/env python3
"""selftest_c01_c06.py - the fixtures of the checks C-01 and C-06 (Phase 03b T37).

core/tools/test/fixtures/c06_*.sql are linted with check_c06_lint, c01_*.sql scanned with check_c01_static. The first lines of
a fixture say what must happen: "-- expect: PASS" (no violation) or one line "-- expect-rule: <rule> <line>" per violation
(the checker must report exactly these rules at exactly these lines). The real scripts of core/database must pass both checks.
Usage: python3 core/tools/test/selftest_c01_c06.py        Exit 1 when a fixture or a real script behaves differently.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import check_c01_static  # noqa: E402
import check_c06_lint  # noqa: E402
import sqlscan  # noqa: E402

ROOT = HERE.parent.parent.parent
FIX = HERE / 'fixtures'


def main():
    reg = sqlscan.registry(ROOT / 'core' / 'database' / 'ptl_table_owner.csv')
    allow = check_c01_static.load_allow(HERE.parent / 'c01_allowlist.txt')
    failures = 0
    for f in sorted(FIX.glob('*.sql')):
        text = f.read_text(encoding='utf-8')
        expected = {(m.group(1), int(m.group(2))) for m in re.finditer(r'^--\s*expect-rule:\s*(\S+)\s+(\d+)', text, re.M)}
        want_pass = bool(re.search(r'^--\s*expect:\s*PASS', text, re.M))
        if f.name.startswith('c06_'):
            hits = check_c06_lint.lint(f.name, text, reg, allow)
        else:
            hits = check_c01_static.scan_file(f.name, text, reg, allow, True)
        got = {(h[2], h[1]) for h in hits}
        ok = (got == set()) if want_pass else (got == expected and bool(expected))
        print('%s %s' % ('PASS' if ok else 'FAIL', f.name))
        if not ok:
            failures += 1
            print('     expected: %s' % (sorted(expected) if not want_pass else 'no violation'))
            print('     got     : %s' % sorted(got))
    # the real scripts pass
    import subprocess
    for tool in ('check_c01_static.py', 'check_c06_lint.py'):
        r = subprocess.run([sys.executable, str(HERE.parent / tool)], capture_output=True, text=True)
        ok = r.returncode == 0
        print('%s real scripts: %s' % ('PASS' if ok else 'FAIL', r.stdout.strip().splitlines()[-1]))
        failures += 0 if ok else 1
    print('SELFTEST C-01/C-06 %s' % ('PASSED' if not failures else 'FAILED (%d)' % failures))
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
