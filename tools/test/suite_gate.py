#!/usr/bin/env python3
"""suite_gate.py - the "fail loudly" rule of the regression (DEF-03c-03): a test step passes only when its exit code is 0 AND its
output has no failure line. Used by tools/test/run_suite_r.sh after every step.

A failure line is (a line indented by 4 or more spaces is quoted output of a sub-tool and is judged by that tool's own verdict
line, for example the planted failures inside the upgrade proof):
  * a line that starts with FAIL                       (node checks, check_core: "FAIL C-09 ...")
  * a test-id line whose second column is FAIL         (database scripts: "IV-01  FAIL  description")
  * a SUMMARY line with one or more FAIL               ("SUMMARY 2 FAIL", "SUMMARY 54 PASS, 2 FAIL")
  * a RESULT: FAIL / DIFFERENCES FOUND line that does not start with PASS (C-04, counts compare)
  * a line that starts with ORA- or SP2- (an error the script did not catch)
  * a verdict line "... FAILED: n checks" (upgrade proof) or a line that starts with STOP (a tool that gave up)
A line that starts with PASS is never a failure, even when its text names an expected failure ("PASS C-06 refuses ... FAIL").

Usage: python3 tools/test/suite_gate.py <log> <exit code>   prints GATE PASS|FAIL <reason>, exit 0 or 1
       python3 tools/test/suite_gate.py --selftest          proves the rule on made-up logs, exit 0 when every case is right
"""
import re
import sys

RULES = [
    ('FAIL line', re.compile(r'^FAIL\b')),
    ('test-id FAIL', re.compile(r'^[A-Z][A-Z0-9]*-\d+[a-z]?\s+FAIL\b')),
    ('SUMMARY with FAIL', re.compile(r'^SUMMARY\b.*\b[1-9]\d*\s+FAIL\b')),
    ('RESULT: FAIL', re.compile(r'RESULT:\s*FAIL\b')),
    ('counts differ', re.compile(r'DIFFERENCES FOUND')),
    ('uncaught database error', re.compile(r'^(ORA|SP2)-\d+')),
    ('verdict FAILED', re.compile(r'\bFAILED:\s*\d+ checks')),
    ('tool stopped', re.compile(r'^STOP\b')),
]


def failures(text):
    found = []
    for n, raw in enumerate(text.splitlines(), 1):
        if raw.startswith('    ') or raw.startswith('\t'):
            continue
        line = raw.strip()
        if not line or line.startswith('PASS'):
            continue
        for name, rx in RULES:
            if rx.search(line):
                found.append('%s at line %d: %s' % (name, n, line[:120]))
                break
    return found


def gate(text, rc):
    bad = failures(text)
    if rc != 0:
        bad.insert(0, 'exit code %d' % rc)
    return bad


def selftest():
    cases = [
        ('node check all PASS', 'PASS a\nPASS b\nSUMMARY all PASS\n', 0, True),
        ('node check with a FAIL line', 'PASS a\nFAIL b - detail\nSUMMARY 1 FAIL\n', 1, False),
        ('FAIL line but exit 0 (a script that forgets its exit code)', 'PASS a\nFAIL b\n', 0, False),
        ('database script, test-id FAIL, exit 0 (DEF-03c-03)', 'IV-01  FAIL  named keys\nIV-02  PASS  row\n', 0, False),
        ('database script all PASS', 'IV-01  PASS  named keys\nIV-02  PASS  row\n', 0, True),
        ('SUMMARY 54 PASS, 2 FAIL', 'SUMMARY 54 PASS, 2 FAIL (file)\n', 0, False),
        ('SUMMARY 56 PASS, 0 FAIL', 'SUMMARY 56 PASS, 0 FAIL (file)\n', 0, True),
        ('C-04 RESULT: FAIL', 'C-04 CHANGED page x\nC-04 RESULT: FAIL (1 file(s) differ)\n', 0, False),
        ('PASS line naming an expected failure', 'PASS C-06 rejects the bad upgrade - RESULT: FAIL as planted\n', 0, True),
        ('counts differ', 'compare x: DIFFERENCES FOUND\n', 0, False),
        ('counts equal', 'compare x: no difference\n', 0, True),
        ('uncaught ORA error', 'ORA-00942: table or view does not exist\n', 0, False),
        ('ORA code inside a PASS line', 'PASS IV-03 refused with ORA-00001\n', 0, True),
        ('non-zero exit, clean text', 'PASS a\n', 2, False),
        ('word FAILED in a description of a PASS test-id line', 'IV-03  PASS  a FAILED row is another row\n', 0, True),
        ('SKIPPED line is not a failure', 'SKIPPED C-08 hook allow-list\n', 0, True),
        ('quoted sub-tool FAIL inside a passing proof', 'PASS planted\n     FAIL upgrade_core: planted\nUPGRADE PROOF PASSED: 16 checks, 0 failed\n', 0, True),
        ('proof verdict FAILED', 'PASS a\nUPGRADE PROOF FAILED: 16 checks, 1 failed\n', 0, False),
        ('tool stopped', 'STOP connection lost\n', 0, False),
        ('real upgrade proof log of Run P18 (indented planted failures)', 'PASS x\n     REFUSED C-06 y\n     FAIL upgrade_core: 1 lint violation(s)\nPASS planted update refused\n', 0, True),
    ]
    bad = 0
    for name, text, rc, want_pass in cases:
        got_pass = not gate(text, rc)
        ok = got_pass == want_pass
        bad += 0 if ok else 1
        print(('PASS ' if ok else 'FAIL ') + 'selftest: ' + name + ' -> ' + ('pass' if got_pass else 'fail'))
    print('SUMMARY ' + ('all PASS' if not bad else '%d FAIL' % bad))
    return 1 if bad else 0


def main(argv):
    if argv[1:] == ['--selftest']:
        return selftest()
    if len(argv) != 3:
        print(__doc__)
        return 2
    with open(argv[1], encoding='utf-8', errors='replace') as fh:
        text = fh.read()
    bad = gate(text, int(argv[2]))
    print('GATE ' + ('PASS' if not bad else 'FAIL ' + '; '.join(bad[:3]) + (' (+%d more)' % (len(bad) - 3) if len(bad) > 3 else '')))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
