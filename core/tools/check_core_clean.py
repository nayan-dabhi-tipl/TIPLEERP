#!/usr/bin/env python3
"""check_core_clean.py - check C-09: the core folder holds nothing of a client (Phase 03b T30, D-087 rule 5).

Scans the text files of core/ for
   client   the text "dcm" or "shriram" (any case)
   name     sample user names (rahul, priya, amit, DCM_ADMIN)
   hex      a hex colour (#rrggbb or #rrggbbaa) - except the neutral default theme seed, the generic shipped-theme checker
            data, and the generated default block of the css files (@layer ptl-default { :root { ... } })
   host     a web address (http:// or https://)
   appid    an application id 1100 to 1139 - except the subscription references to the master (@/1100/...)
   wksp     the schema name prefix WKSP_
Every exception is a line of core/tools/core_clean_allowlist.txt: <file glob> TAB <rule or *> TAB <regex> (a hit is ignored when its
matched text matches the regex; lines starting with # are comments, each entry has a reason above it).

Usage: python3 core/tools/check_core_clean.py [--root DIR]        DIR is the repository root (default: this repository);
                                                                    its core/ folder is scanned
Exit 1 with file:line and the rule for every hit.
"""
import argparse
import fnmatch
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_ROOT = HERE.parent.parent
ALLOWLIST = HERE / 'core_clean_allowlist.txt'
SKIP_DIRS = {'node_modules', '.git', 'build', '__pycache__'}
BINARY_SUFFIXES = {'.png', '.jpg', '.jpeg', '.gif', '.ico', '.woff', '.woff2', '.ttf', '.otf', '.zip', '.gz', '.pdf', '.bin'}
LAYER_BLOCK = re.compile(r'@layer\s+ptl-default\s*\{\s*:root\s*\{[^}]*\}\s*\}')

RULES = [
    ('client', re.compile(r'(?i)dcm|shriram')),
    ('name', re.compile(r'(?i)\b(?:rahul|priya|amit)\b')),
    ('hex', re.compile(r'(?<![&\w#])#[0-9a-fA-F]{6}(?:[0-9a-fA-F]{2})?\b')),
    ('host', re.compile(r'https?://[^\s"\'<>)]*')),
    ('appid', re.compile(r'(?<!@/)\b(?:110[0-3]|11[1-3][0-9])\b')),
    ('wksp', re.compile(r'WKSP_')),
]


def load_allowlist(path):
    entries = []
    if pathlib.Path(path).exists():
        for raw in pathlib.Path(path).read_text(encoding='utf-8').splitlines():
            if not raw.strip() or raw.lstrip().startswith('#'):
                continue
            parts = raw.split('\t')
            if len(parts) != 3:
                raise SystemExit('core_clean_allowlist.txt: expected glob TAB rule TAB regex: ' + raw)
            entries.append((parts[0].strip(), parts[1].strip(), re.compile(parts[2].strip())))
    return entries


def is_text(path):
    if path.suffix.lower() in BINARY_SUFFIXES:
        return False
    try:
        data = path.read_bytes()
        if b'\0' in data[:8192]:
            return False
        data.decode('utf-8')
        return True
    except (UnicodeDecodeError, OSError):
        return False


def allowed(rel, rule, matched, allow):
    return any(fnmatch.fnmatch(rel, g) and r in (rule, '*') and rx.search(matched) for g, r, rx in allow)


def scan(root, allow):
    core = root / 'core'
    hits = []
    for path in sorted(core.rglob('*')):
        if any(part in SKIP_DIRS for part in path.relative_to(root).parts) or not path.is_file() or not is_text(path):
            continue
        rel = path.relative_to(root).as_posix()
        text = path.read_text(encoding='utf-8')
        if path.suffix == '.css':
            # the generated default theme block is the one place a css file may hold colours; blank it, keep line numbers
            text = LAYER_BLOCK.sub(lambda m: re.sub(r'[^\n]', ' ', m.group(0)), text)
        for n, line in enumerate(text.splitlines(), 1):
            for rule, rx in RULES:
                for m in rx.finditer(line):
                    if not allowed(rel, rule, m.group(0), allow):
                        hits.append((rel, n, rule, m.group(0)))
    return hits


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--root', default=str(DEFAULT_ROOT))
    ap.add_argument('--allowlist', default=str(ALLOWLIST))
    a = ap.parse_args()
    root = pathlib.Path(a.root).resolve()
    if not (root / 'core').is_dir():
        raise SystemExit('no core/ folder under ' + str(root))
    hits = scan(root, load_allowlist(a.allowlist))
    for rel, n, rule, text in hits:
        print('C-09 %-6s %s:%d: %s' % (rule, rel, n, text[:80]))
    print('C-09 core is %s: %d hit(s)' % ('CLEAN' if not hits else 'NOT CLEAN', len(hits)))
    return 1 if hits else 0


if __name__ == '__main__':
    sys.exit(main())
