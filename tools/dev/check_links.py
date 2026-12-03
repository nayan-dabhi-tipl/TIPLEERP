#!/usr/bin/env python3
"""check_links.py - checks the relative links of the markdown files (Phase 03b T22).
Usage: python3 tools/dev/check_links.py [folder ...]   (default: docs and the root README.md)
A link is [text](target) where target is not http(s), mailto or an anchor only; target#anchor is checked without the anchor.
Exit 1 when a link points to a file or folder that does not exist."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
LINK = re.compile(r'(?<!\!)\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)')


def main():
    args = sys.argv[1:] or ['docs', 'README.md']
    files = []
    for a in args:
        p = ROOT / a
        files += sorted(p.rglob('*.md')) if p.is_dir() else [p]
    bad = []
    total = 0
    for f in files:
        in_code = False
        for n, line in enumerate(f.read_text(encoding='utf-8').splitlines(), 1):
            if line.lstrip().startswith('```'):
                in_code = not in_code
            if in_code:
                continue
            for target in LINK.findall(re.sub(r'`[^`]*`', '', line)):
                if re.match(r'^(https?:|mailto:|#)', target):
                    continue
                total += 1
                path = target.split('#')[0]
                if path and not (f.parent / path).resolve().exists():
                    bad.append('%s:%d: %s' % (f.relative_to(ROOT), n, target))
    print('%d relative links checked in %d files, %d broken' % (total, len(files), len(bad)))
    for b in bad:
        print('  BROKEN ' + b)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
