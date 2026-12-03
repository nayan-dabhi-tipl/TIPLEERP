#!/usr/bin/env python3
"""check_contrast.py - WCAG contrast check of a theme token seed file (Phase 03b T23, D-049).

Reads the token codes and values from a seed file (the merge blocks of ptl_theme_token_data.sql, or a client override
file with the same layout: `'TOKEN_CODE' as token_code` ... `'#rrggbb' as token_value`) and checks every text/background
pair of the portal: normal text needs 4.5:1, icons and chart bars (non-text) 3:1.

Usage: python3 core/tools/check_contrast.py [seed file ...]     (default: core/database/data/ptl_theme_token_data.sql)
Exit 1 when a pair fails or a token needed for a pair is missing. A client file that holds only some tokens is checked
on top of the core file (tokens it does not set keep the core value): pass the core file first, then the client file.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
DEFAULT = ROOT / 'core' / 'database' / 'data' / 'ptl_theme_token_data.sql'

# (foreground token, background token, minimum ratio, what it is)
PAIRS = [
    ('HEADER_TEXT', 'HEADER_BG', 4.5, 'header text'),
    ('LOGO_BADGE_TEXT', 'LOGO_BADGE_BG', 4.5, 'logo badge text'),
    ('BUTTON_PRIMARY_TEXT', 'BUTTON_PRIMARY_BG', 4.5, 'primary button'),
    ('BUTTON_SECONDARY_TEXT', 'BUTTON_SECONDARY_BG', 4.5, 'secondary button'),
    ('TEXT_MAIN', 'PAGE_BG', 4.5, 'main text on the page'),
    ('TEXT_MAIN', 'CARD_BG', 4.5, 'main text on a card'),
    ('TEXT_MAIN', 'SOFT_PANEL_BG', 4.5, 'main text on a soft panel'),
    ('TEXT_MAIN', 'TABLE_HEADER_BG', 4.5, 'main text on a table header'),
    ('TEXT_MAIN', 'SELECTED_BG', 4.5, 'main text on a selected row'),
    ('TEXT_SECONDARY', 'PAGE_BG', 4.5, 'secondary text on the page'),
    ('TEXT_SECONDARY', 'CARD_BG', 4.5, 'secondary text on a card'),
    ('TEXT_SECONDARY', 'SOFT_PANEL_BG', 4.5, 'secondary text on a soft panel'),
    ('LINK_ACTIVE', 'CARD_BG', 4.5, 'link on a card'),
    ('LINK_ACTIVE', 'PAGE_BG', 4.5, 'link on the page'),
    ('LINK_ACTIVE', 'SELECTED_BG', 4.5, 'link on a selected row'),
    ('MENU_TEXT', 'MENU_BG', 4.5, 'menu text'),
    ('CONTINUE_CARD_TEXT', 'CONTINUE_CARD_BG', 4.5, 'continue card text'),
    # status colours: the portal uses only STATUS_ERROR (as --ptl-hot) and none as body text, so success and warning are
    # checked as markers (3:1); a client that uses them as text must raise them to 4.5:1
    ('STATUS_SUCCESS', 'CARD_BG', 3.0, 'success marker on a card (non-text)'),
    ('STATUS_WARNING', 'CARD_BG', 3.0, 'warning marker on a card (non-text)'),
    ('STATUS_ERROR', 'CARD_BG', 4.5, 'error text on a card'),
    ('ICON', 'CARD_BG', 3.0, 'icon on a card (non-text)'),
    ('ICON', 'MENU_BG', 3.0, 'icon on the menu (non-text)'),
    ('CHART_BAR', 'CARD_BG', 3.0, 'chart bar on a card (non-text)'),
]

BLOCK = re.compile(r"'([A-Z0-9_]+)'\s+as\s+token_code.*?'(#[0-9a-fA-F]{6})'\s+as\s+token_value", re.S)


def luminance(hex_value):
    channels = [int(hex_value[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def ratio(a, b):
    la, lb = luminance(a), luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def main():
    files = [pathlib.Path(a) for a in sys.argv[1:]] or [DEFAULT]
    tokens = {}
    for f in files:
        text = f.read_text(encoding='utf-8')
        for code, value in BLOCK.findall(text):
            tokens[code] = value.lower()
    failures = 0
    for fg, bg, minimum, what in PAIRS:
        if fg not in tokens or bg not in tokens:
            print('FAIL  %-28s token missing (%s or %s)' % (what, fg, bg))
            failures += 1
            continue
        r = ratio(tokens[fg], tokens[bg])
        ok = r >= minimum
        failures += 0 if ok else 1
        print('%s  %-30s %s on %s  %5.2f:1 (needs %.1f)' % ('PASS' if ok else 'FAIL', what, tokens[fg], tokens[bg], r, minimum))
    print('%d tokens read from %s; %d pairs, %d failed' % (len(tokens), ', '.join(str(f) for f in files), len(PAIRS), failures))
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main())
