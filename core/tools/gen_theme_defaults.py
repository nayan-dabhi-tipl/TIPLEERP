#!/usr/bin/env python3
"""gen_theme_defaults.py - writes the default theme into the static css sources (Phase 03b T26, hardcoding H-05).

The only colour literals of core/assets/css/*.css are the generated block between the markers
    /* BEGIN generated default theme ... */  and  /* END generated default theme */
It is built from the core default theme seed (core/database/data/ptl_theme_token_data.sql): one custom property per
token, inside `@layer ptl-default { :root { ... } }`. A rule that is not in a layer (the theme css that the database
serves, application process PTL_THEME_CSS) always wins over a layered rule, whatever the load order, so the defaults
apply only when the database theme is missing. The rest of the css uses var(--ptl-x) with no fallback value.

Usage: python3 core/tools/gen_theme_defaults.py            write the block into every css source
       python3 core/tools/gen_theme_defaults.py --check    exit 1 if a css source is not up to date (no change made)
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
SEED = ROOT / 'core' / 'database' / 'data' / 'ptl_theme_token_data.sql'
CSS_FILES = ['portal.css', 'ptl-login.css', 'ptl-theme.css']
BEGIN = '/* BEGIN generated default theme (core/tools/gen_theme_defaults.py from ptl_theme_token_data.sql): do not edit */'
END = '/* END generated default theme */'
BLOCK = re.compile(re.escape(BEGIN) + r'.*?' + re.escape(END) + r'\n?', re.S)
TOKEN = re.compile(r"'([A-Z0-9_]+)'\s+as\s+token_code.*?'(--ptl-[a-z0-9]+)'\s+as\s+css_variable\s*,\s*"
                   r"'(#[0-9a-fA-F]{6})'\s+as\s+token_value", re.S)


def default_block():
    tokens = TOKEN.findall(SEED.read_text(encoding='utf-8'))
    if len(tokens) < 20:
        raise SystemExit('gen_theme_defaults: only %d tokens read from %s' % (len(tokens), SEED))
    props = ''.join('%s:%s;' % (var, value.lower()) for _, var, value in tokens)
    return '%s\n@layer ptl-default{:root{%s}}\n%s\n' % (BEGIN, props, END)


def main():
    check = '--check' in sys.argv
    block = default_block()
    stale = []
    for name in CSS_FILES:
        path = ROOT / 'core' / 'assets' / 'css' / name
        text = path.read_text(encoding='utf-8')
        if BLOCK.search(text):
            new = BLOCK.sub(lambda m: block, text, count=1)
        else:
            # after the first comment block of the file (its header), else at the top
            m = re.match(r'\s*/\*.*?\*/\s*\n', text, re.S)
            cut = m.end() if m else 0
            new = text[:cut] + block + text[cut:]
        if new != text:
            stale.append(name)
            if not check:
                path.write_text(new, encoding='utf-8')
    if check:
        print('css defaults %s' % ('up to date' if not stale else 'STALE: ' + ', '.join(stale)))
        return 1 if stale else 0
    print('default theme written into: %s' % (', '.join(stale) if stale else 'nothing to change'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
