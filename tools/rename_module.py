#!/usr/bin/env python3
"""rename_module.py - scripted text rename of the module key (Phase 03b, README section 2.4, D-072, D-074).

Rules, applied in this order (case sensitive, longest first):
   1. DCM-MASTER -> PTL-MASTER, DCM-PORTAL -> PTL-PORTAL
   2. DCM-<APP_CODE> (any other) -> DEMO-<APP_CODE>
   3. dcm_ -> <prefix>_ , DCM_ -> <PREFIX>_
   4. --dcm- -> --<prefix>-
   5. dcm-fin / dcm-inv (folders and names) -> demo-fin / demo-inv
   6. dcm- -> <prefix>-
   7. dcmPortal -> <prefix>Portal
   plus word forms: DCM\\_ in LIKE patterns, 'DCM%', component names ("DCM Master", "DCM User Login" ...), "DCM object(s)",
   "DCM-<" placeholders (rules R2b, R3c to R3g)
The rules apply to file contents and to file and folder names (git mv when the folder is a git work tree).

Never touched: .git, node_modules, docs/reference, docs/work-log.md, docs/decision-log.md, docs/phases/phase-0[0-3]*,
fonts, binary files, this tool, its allow-list and its fixture, .claude, tools/hooks, CLAUDE.md (protected files),
clients/ (client data).
Allow-list (tools/rename_allowlist.txt): lines "<file glob><TAB><regex>"; text matched by the regex in a file matching the
glob is protected from every rule (client name, sample user). Lines starting with # are comments.

Usage:
   python3 tools/rename_module.py --dry-run [--report FILE] [--root DIR] [--prefix ptl]
   python3 tools/rename_module.py --apply [--root DIR] [--prefix ptl]
   python3 tools/rename_module.py --selftest
The report lists the count per rule and per file and every remaining line that still contains "dcm" (any case) and is
not covered by a rule or by the allow-list ("uncovered"). --dry-run changes nothing.
"""
import argparse
import fnmatch
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

TOOL_DIR = pathlib.Path(__file__).resolve().parent
DEFAULT_ROOT = TOOL_DIR.parent
DEFAULT_ALLOWLIST = TOOL_DIR / 'rename_allowlist.txt'
FIXTURE = TOOL_DIR / 'test' / 'rename_fixture'

# path patterns (relative to the root, with / separators); a pattern matches the path itself and everything below it
EXCLUDES = [
    '.git', '**/node_modules', 'node_modules', 'docs/reference', 'docs/work-log.md', 'docs/decision-log.md',
    'docs/phases/phase-0[0-3]*', '**/fonts', 'assets/fonts', 'core/assets/fonts',
    'tools/rename_module.py', 'tools/rename_allowlist.txt', 'tools/test/rename_fixture',
    '.claude', 'tools/hooks', 'CLAUDE.md', '**/__pycache__',
    'clients',  # client folders (clients/<code>/) are client data: the module rename never touches them
]
BINARY_SUFFIXES = {'.png', '.jpg', '.jpeg', '.gif', '.ico', '.woff', '.woff2', '.ttf', '.otf', '.zip', '.gz', '.pdf',
                   '.sso', '.p12', '.jks', '.bundle', '.svgz', '.webp', '.bin'}


def build_rules(prefix):
    up = prefix.upper()
    return [
        ('R1 DCM-MASTER/PORTAL', re.compile(r'DCM-(MASTER|PORTAL)\b'), lambda m: up + '-' + m.group(1)),
        ('R2 DCM-<CODE> -> DEMO-<CODE>', re.compile(r'DCM-([A-Z][A-Z0-9_]*)'), lambda m: 'DEMO-' + m.group(1)),
        ('R2b DCM-<placeholder>', re.compile(r'DCM-(?=<)'), lambda m: 'DEMO-'),
        ('R3c DCM\\_ (escaped underscore in LIKE)', re.compile(r'(DCM|dcm)\\_'),
         lambda m: (up if m.group(1) == 'DCM' else prefix) + '\\_'),
        ('R3d LIKE DCM%', re.compile(r"(?<=')DCM(?=%')"), lambda m: up),
        ('R3e component names', re.compile(
            r'DCM (?=Master|Portal|User Login|Has Application Access|Is Active User|Placeholder|Page 0 page visit|[Ss]hell)'),
         lambda m: up + ' '),
        ('R3f DCM + object word', re.compile(r'\bDCM(?= (?:objects?|tables?|packages?|applications?|columns?)\b)'),
         lambda m: up),
        ('R3g dcm + object word', re.compile(r'\bdcm(?= (?:objects?|tables?|packages?|applications?|columns?)\b)'),
         lambda m: prefix),
        ('R3a dcm_', re.compile(r'dcm_'), lambda m: prefix + '_'),
        ('R3b DCM_', re.compile(r'DCM_'), lambda m: up + '_'),
        ('R4 --dcm-', re.compile(r'--dcm-'), lambda m: '--' + prefix + '-'),
        ('R5 dcm-fin/inv', re.compile(r'dcm-(fin|inv)(?![A-Za-z0-9])'), lambda m: 'demo-' + m.group(1)),
        ('R6 dcm-', re.compile(r'dcm-'), lambda m: prefix + '-'),
        ('R7 dcmPortal', re.compile(r'dcmPortal'), lambda m: prefix + 'Portal'),
    ]


def load_allowlist(path):
    entries = []
    if path and pathlib.Path(path).exists():
        for raw in pathlib.Path(path).read_text(encoding='utf-8').splitlines():
            if not raw.strip() or raw.lstrip().startswith('#'):
                continue
            glob, _, rx = raw.partition('\t')
            if not rx:
                raise SystemExit('allow-list line without TAB: ' + raw)
            entries.append((glob.strip(), re.compile(rx.strip())))
    return entries


def is_excluded(rel):
    parts = rel.split('/')
    for pat in EXCLUDES:
        pat = pat.replace('**/', '')
        for i in range(len(parts)):
            if fnmatch.fnmatch('/'.join(parts[:i + 1]), pat) or (('/' not in pat) and fnmatch.fnmatch(parts[i], pat)):
                return True
    return False


def is_text(path):
    if path.suffix.lower() in BINARY_SUFFIXES:
        return False
    try:
        with open(path, 'rb') as fh:
            chunk = fh.read(8192)
        if b'\0' in chunk:
            return False
        chunk.decode('utf-8')
        return True
    except (UnicodeDecodeError, OSError):
        return False


def mask(text, rel, allow):
    """Replace allow-listed text by placeholders; returns (masked, saved)."""
    saved = []
    for glob, rx in allow:
        if not fnmatch.fnmatch(rel, glob):
            continue

        def repl(m):
            saved.append(m.group(0))
            return '\x00%d\x00' % (len(saved) - 1)
        text = rx.sub(repl, text)
    return text, saved


def unmask(text, saved):
    # an entry can protect text that already holds the placeholder of an earlier entry: restore until none is left
    while '\x00' in text:
        new = re.sub(r'\x00(\d+)\x00', lambda m: saved[int(m.group(1))], text)
        if new == text:
            break
        text = new
    return text


def transform(text, rel, rules, allow, counts):
    masked, saved = mask(text, rel, allow)
    for name, rx, fn in rules:
        masked, n = rx.subn(fn, masked)
        if n:
            counts[name] = counts.get(name, 0) + n
            counts[(name, rel)] = counts.get((name, rel), 0) + n
    return unmask(masked, saved)


def rename_path(rel, rules, allow):
    """Apply the rules to every component of a relative path."""
    out = []
    for comp in rel.split('/'):
        out.append(transform(comp, rel, rules, allow, {}))
    return '/'.join(out)


def walk(root):
    files, dirs = [], []
    for dirpath, dirnames, filenames in os.walk(root):
        rel_dir = os.path.relpath(dirpath, root).replace(os.sep, '/')
        rel_dir = '' if rel_dir == '.' else rel_dir
        dirnames[:] = [d for d in dirnames if not is_excluded((rel_dir + '/' + d).lstrip('/'))]
        for d in dirnames:
            dirs.append((rel_dir + '/' + d).lstrip('/'))
        for f in filenames:
            rel = (rel_dir + '/' + f).lstrip('/')
            if not is_excluded(rel):
                files.append(rel)
    return sorted(files), sorted(dirs)


def run(root, prefix, allow, apply_changes, report_path):
    root = pathlib.Path(root).resolve()
    rules = build_rules(prefix)
    counts = {}
    uncovered = []
    changed_files = []
    skipped_binary = []
    files, dirs = walk(root)
    for rel in files:
        path = root / rel
        if os.path.islink(path):
            continue
        if not is_text(path):
            skipped_binary.append(rel)
            continue
        text = path.read_text(encoding='utf-8')
        new = transform(text, rel, rules, allow, counts)
        if new != text:
            changed_files.append(rel)
            if apply_changes:
                path.write_text(new, encoding='utf-8')
        # uncovered: lines of the NEW text that still contain dcm (any case) outside allow-listed spans
        for i, line in enumerate(new.splitlines(), 1):
            masked_line, _ = mask(line, rel, allow)
            if re.search(r'dcm', masked_line, re.I):
                uncovered.append((rel, i, line.strip()[:160]))
    # names of files and folders
    renames = []
    for rel in files + dirs:
        head, _, last = rel.rpartition('/')
        new_last = transform(last, rel, rules, allow, {})
        if new_last != last:
            renames.append((rel, (head + '/' if head else '') + new_last))
    # path components that still contain dcm
    for rel in files + dirs:
        new_rel = rename_path(rel, rules, allow)
        if re.search(r'dcm', mask(new_rel, rel, allow)[0], re.I):
            uncovered.append((rel, 0, 'PATH still contains dcm: ' + new_rel))
    if apply_changes:
        in_git = (root / '.git').exists()
        # deepest first so that folders are renamed after their content
        for old, new in sorted(set(renames), key=lambda p: -p[0].count('/')):
            src, dst = root / old, root / new
            if not src.exists():
                continue
            dst.parent.mkdir(parents=True, exist_ok=True)
            if in_git:
                subprocess.run(['git', '-C', str(root), 'mv', '-k', old, new], check=False,
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                if src.exists():
                    os.rename(src, dst)
            else:
                os.rename(src, dst)
    write_report(report_path, rules, counts, changed_files, renames, uncovered, skipped_binary, apply_changes)
    return counts, changed_files, renames, uncovered


def write_report(report_path, rules, counts, changed, renames, uncovered, binary, applied):
    lines = ['# rename_module report (%s)' % ('APPLIED' if applied else 'DRY RUN, nothing changed'), '',
             '## Replacements per rule']
    for name, _, _ in rules:
        lines.append('%-34s %6d' % (name, counts.get(name, 0)))
    lines += ['', '## Per file (replacements)']
    per_file = sorted(((k[1], v) for k, v in counts.items() if isinstance(k, tuple)), key=lambda x: x[0])
    agg = {}
    for rel, v in per_file:
        agg[rel] = agg.get(rel, 0) + v
    for rel in sorted(agg):
        lines.append('%6d  %s' % (agg[rel], rel))
    lines += ['', '## Files and folders renamed (%d)' % len(renames)]
    lines += ['%s -> %s' % r for r in sorted(set(renames))]
    lines += ['', '## Uncovered lines (%d): still contain "dcm", no rule and no allow-list entry covers them' % len(uncovered)]
    lines += ['%s:%d: %s' % u for u in uncovered]
    lines += ['', '## Binary files skipped (%d)' % len(binary)]
    lines += binary
    text = '\n'.join(lines) + '\n'
    if report_path:
        pathlib.Path(report_path).write_text(text, encoding='utf-8')
    else:
        sys.stdout.write(text)


def snapshot(root):
    out = {}
    for dirpath, _, filenames in os.walk(root):
        for f in filenames:
            p = pathlib.Path(dirpath) / f
            out[os.path.relpath(p, root).replace(os.sep, '/')] = p.read_bytes()
    return out


def selftest():
    src_in, src_exp = FIXTURE / 'input', FIXTURE / 'expected'
    if not src_in.is_dir() or not src_exp.is_dir():
        print('FAIL fixture folders missing: ' + str(FIXTURE))
        return 1
    allow = load_allowlist(FIXTURE / 'allowlist.txt')
    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp) / 'work'
        shutil.copytree(src_in, work)
        before = snapshot(work)
        run(work, 'ptl', allow, False, os.path.join(tmp, 'dry.txt'))
        if snapshot(work) != before:
            print('FAIL dry run changed files')
            failures += 1
        else:
            print('PASS dry run changes nothing')
        run(work, 'ptl', allow, True, os.path.join(tmp, 'apply1.txt'))
        got, exp = snapshot(work), snapshot(src_exp)
        if got != exp:
            failures += 1
            for k in sorted(set(got) | set(exp)):
                if got.get(k) != exp.get(k):
                    print('FAIL differs: ' + k)
        else:
            print('PASS apply equals expected (%d files)' % len(exp))
        after_first = snapshot(work)
        run(work, 'ptl', allow, True, os.path.join(tmp, 'apply2.txt'))
        if snapshot(work) != after_first:
            print('FAIL second apply changed something')
            failures += 1
        else:
            print('PASS second apply changes nothing (idempotent)')
        report = pathlib.Path(tmp, 'apply1.txt').read_text(encoding='utf-8')
        if 'Uncovered lines (1)' in report and 'leftover.txt' in report:
            print('PASS report lists the one uncovered line')
        else:
            print('FAIL report does not list exactly the uncovered fixture line')
            failures += 1
    print('SELFTEST ' + ('FAILED' if failures else 'PASSED'))
    return 1 if failures else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--apply', action='store_true')
    ap.add_argument('--selftest', action='store_true')
    ap.add_argument('--report')
    ap.add_argument('--root', default=str(DEFAULT_ROOT))
    ap.add_argument('--prefix', default='ptl')
    ap.add_argument('--allowlist', default=str(DEFAULT_ALLOWLIST))
    a = ap.parse_args()
    if not re.fullmatch(r'[a-z][a-z0-9]{1,9}', a.prefix):
        raise SystemExit('prefix must be 2 to 10 lower case letters or digits')
    if a.selftest:
        return selftest()
    if a.dry_run == a.apply:
        raise SystemExit('give exactly one of --dry-run, --apply, --selftest')
    counts, changed, renames, uncovered = run(a.root, a.prefix, load_allowlist(a.allowlist), a.apply, a.report)
    print('%s: %d files with replacements, %d renames, %d uncovered lines' %
          ('applied' if a.apply else 'dry run', len(changed), len(set(renames)), len(uncovered)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
