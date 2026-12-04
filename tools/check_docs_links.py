#!/usr/bin/env python3
"""check_docs_links.py - checks the guides: every relative markdown link and every repository path written in backticks exists
(Phase 03b T43). Usage: python3 tools/check_docs_links.py [FILE ...]   (default: docs/guides/*.md). Exit 1 on a missing target.
A path with < > or * is a pattern or placeholder and is skipped; a backtick text counts as a path when it holds a / and ends in
a known file extension or a /."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
EXT = ('.sh', '.py', '.sql', '.md', '.csv', '.txt', '.js', '.json')


def main():
    files = [pathlib.Path(f) for f in sys.argv[1:]] or sorted((ROOT / 'docs' / 'guides').glob('*.md'))
    bad = 0
    for f in files:
        f = f if f.is_absolute() else ROOT / f
        text = f.read_text(encoding='utf-8')
        for m in re.finditer(r'\]\(([^)#\s]+)(?:#[^)]*)?\)', text):
            t = m.group(1)
            if not re.match(r'[a-z]+:', t) and not (f.parent / t).resolve().exists():
                print('%s: missing link target %s' % (f.name, t)); bad += 1
        for m in re.finditer(r'`([^`\s]+)`', text):
            t = m.group(1).rstrip('.,;:')
            if '/' in t and re.search(r'[<>*]', t) is None and (t.endswith(EXT) or t.endswith('/')) and not t.startswith(('~', '/', 'http')):
                if not ((ROOT / t).exists() or (f.parent / t).resolve().exists()):
                    print('%s: missing path %s' % (f.name, t)); bad += 1
    print('check_docs_links: %s (%d file(s), %d problem(s))' % ('PASS' if not bad else 'FAIL', len(files), bad))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
