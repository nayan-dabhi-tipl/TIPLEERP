#!/usr/bin/env python3
"""theme_tokens.py - derive, check and render the colour tokens of the shipped themes (module-v1 STEP 4, D-147).

A theme variant is 26 colour tokens (ptl_theme_token). The five generic module-v1 themes are DERIVED from three seed colours
each (header, accent, background tint; core/tools/theme_seeds.json) by fixed rules, in Light and Dark. Every variant is
checked against WCAG 2.1 AA; a derived colour that fails is darkened (Light) or lightened (Dark) in small steps, only as far
as needed, and every such adjustment is recorded (token, derived value, adjusted value, ratio before and after).

Usage:
  python3 core/tools/theme_tokens.py derive [--json FILE]     derive the seeded themes, print the adjustments, check them
  python3 core/tools/theme_tokens.py check [--db]             check the derived themes; with --db every ACTIVE variant of
                                                              the database (client themes, Original wireframe, derived)
  python3 core/tools/theme_tokens.py sql                      print the insert-only seed rows of the derived themes
Exit 0 = every pair passes; 1 = a failure (listed). Read-only on the database.

Pairs checked (ratio needed): body text (TEXT_MAIN on PAGE, CARD, SOFT, TABLE_HEADER, SELECTED; MENU_TEXT on MENU) 4.5;
muted text (TEXT_SECONDARY on PAGE, CARD, SOFT, TABLE_HEADER) 4.5; links (LINK_ACTIVE on PAGE, CARD, SOFT, SELECTED) 4.5;
text on buttons and badges (primary, secondary, logo badge, Continue card) 4.5; header text on header 4.5; focus ring
(LINK_ACTIVE against PAGE and CARD; HEADER_TEXT against HEADER) 3.0; status colours as text (SUCCESS, WARNING, ERROR on
CARD and PAGE) 4.5 and the ink chosen for a status badge on it 4.5; icons and chart bars (ICON, CHART_BAR on CARD) 3.0.
"""
import argparse
import colorsys
import json
import os
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
SEEDS = HERE / 'theme_seeds.json'

TOKENS = ('HEADER_BG', 'HEADER_TEXT', 'LOGO_BADGE_BG', 'LOGO_BADGE_TEXT', 'BUTTON_PRIMARY_BG', 'BUTTON_PRIMARY_TEXT',
          'BUTTON_SECONDARY_BG', 'BUTTON_SECONDARY_TEXT', 'TEXT_MAIN', 'TEXT_SECONDARY', 'LINK_ACTIVE', 'SELECTED_BG',
          'PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'BORDER', 'TABLE_HEADER_BG', 'MENU_BG', 'MENU_TEXT', 'ICON', 'CHART_BAR',
          'CONTINUE_CARD_BG', 'CONTINUE_CARD_TEXT', 'STATUS_SUCCESS', 'STATUS_WARNING', 'STATUS_ERROR')

TEXT_AA = 4.5
NON_TEXT = 3.0
WHITE = '#ffffff'
BLACK = '#000000'

# (foreground, [backgrounds], minimum, what)
PAIRS = (
    ('TEXT_MAIN', ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG', 'SELECTED_BG'], TEXT_AA, 'body text'),
    ('MENU_TEXT', ['MENU_BG'], TEXT_AA, 'menu text'),
    ('TEXT_SECONDARY', ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG'], TEXT_AA, 'muted text'),
    ('LINK_ACTIVE', ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'SELECTED_BG'], TEXT_AA, 'links'),
    ('BUTTON_PRIMARY_TEXT', ['BUTTON_PRIMARY_BG'], TEXT_AA, 'primary button text'),
    ('BUTTON_SECONDARY_TEXT', ['BUTTON_SECONDARY_BG'], TEXT_AA, 'secondary button text'),
    ('LOGO_BADGE_TEXT', ['LOGO_BADGE_BG'], TEXT_AA, 'logo badge text'),
    ('CONTINUE_CARD_TEXT', ['CONTINUE_CARD_BG'], TEXT_AA, 'Continue card text'),
    ('HEADER_TEXT', ['HEADER_BG'], TEXT_AA, 'header text'),
    ('LINK_ACTIVE', ['PAGE_BG', 'CARD_BG'], NON_TEXT, 'focus ring'),
    ('HEADER_TEXT', ['HEADER_BG'], NON_TEXT, 'focus ring in the header'),
    ('STATUS_SUCCESS', ['CARD_BG', 'PAGE_BG'], TEXT_AA, 'status success'),
    ('STATUS_WARNING', ['CARD_BG', 'PAGE_BG'], TEXT_AA, 'status warning'),
    ('STATUS_ERROR', ['CARD_BG', 'PAGE_BG'], TEXT_AA, 'status error'),
    ('ICON', ['CARD_BG'], NON_TEXT, 'icons'),
    ('CHART_BAR', ['CARD_BG'], NON_TEXT, 'chart bars'),
)
STATUS = ('STATUS_SUCCESS', 'STATUS_WARNING', 'STATUS_ERROR', 'BUTTON_PRIMARY_BG', 'LINK_ACTIVE')


# ---------------------------------------------------------------- colour arithmetic
def rgb(hex_value):
    h = hex_value.lstrip('#')
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def hexa(r, g, b):
    return '#%02x%02x%02x' % tuple(max(0, min(255, round(c * 255))) for c in (r, g, b))


def luminance(hex_value):
    def lin(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (lin(c) for c in rgb(hex_value))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(a, b):
    la, lb = luminance(a), luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def mix(a, b, amount):
    """amount of a mixed into b (0..1)."""
    ra, rb = rgb(a), rgb(b)
    return hexa(*(x * amount + y * (1 - amount) for x, y in zip(ra, rb)))


def hls(hex_value):
    return colorsys.rgb_to_hls(*rgb(hex_value))


def from_hls(h, l, s):
    return hexa(*colorsys.hls_to_rgb(h, max(0, min(1, l)), max(0, min(1, s))))


def with_lightness(hex_value, lightness, max_sat=None):
    h, _, s = hls(hex_value)
    return from_hls(h, lightness, s if max_sat is None else min(s, max_sat))


def best_ink(background, dark=BLACK, light=WHITE):
    return light if ratio(light, background) >= ratio(dark, background) else dark


def adjust(color, backgrounds, minimum, direction):
    """Darken (direction -1) or lighten (+1) the colour in 1 % lightness steps until it reaches the ratio on every
    background. Returns the colour (unchanged when it already passes)."""
    h, l, s = hls(color)
    c = color
    while min(ratio(c, bg) for bg in backgrounds) < minimum:
        l += 0.01 * direction
        if l < 0 or l > 1:
            break
        c = from_hls(h, l, s)
    return c


# ---------------------------------------------------------------- derivation
def derive(seed, mode, adjustments, code):
    """The 26 tokens of one variant from the seed (header, accent, tint). Rules are documented in
    docs/phases/module-v1/README.md (STEP 4); every adjustment is appended to adjustments."""
    head, acc, tint = seed['header'], seed['accent'], seed['tint']
    t = {}
    light = mode == 'LIGHT'
    sign = -1 if light else 1

    def fix(token, value, backgrounds, minimum):
        before = min(ratio(value, t[b] if b in t else b) for b in backgrounds)
        after_value = adjust(value, [t[b] if b in t else b for b in backgrounds], minimum, sign)
        if after_value != value:
            after = min(ratio(after_value, t[b] if b in t else b) for b in backgrounds)
            adjustments.append({'theme': code, 'mode': mode, 'token': token, 'derived': value, 'adjusted': after_value,
                                'ratio_before': round(before, 2), 'ratio_after': round(after, 2),
                                'against': '/'.join(backgrounds), 'minimum': minimum})
        t[token] = after_value

    if light:
        t['PAGE_BG'] = tint
        t['CARD_BG'] = WHITE
        t['SOFT_PANEL_BG'] = mix(tint, WHITE, 0.55)
        t['TABLE_HEADER_BG'] = mix(head, tint, 0.06)
        t['BORDER'] = mix(head, tint, 0.16)
        t['MENU_BG'] = WHITE
        t['HEADER_BG'] = head
        t['SELECTED_BG'] = mix(acc, WHITE, 0.12)
        t['BUTTON_SECONDARY_BG'] = WHITE
        main = with_lightness(head, 0.13, 0.35)
        muted = with_lightness(head, 0.36, 0.18)
        status = {'STATUS_SUCCESS': '#1f8a4c', 'STATUS_WARNING': '#b06a00', 'STATUS_ERROR': '#c43a27'}
    else:
        h_hue = head
        t['PAGE_BG'] = with_lightness(h_hue, 0.07, 0.30)
        t['CARD_BG'] = with_lightness(h_hue, 0.11, 0.25)
        t['SOFT_PANEL_BG'] = with_lightness(h_hue, 0.14, 0.22)
        t['TABLE_HEADER_BG'] = with_lightness(h_hue, 0.15, 0.22)
        t['BORDER'] = with_lightness(h_hue, 0.25, 0.18)
        t['MENU_BG'] = t['CARD_BG']
        t['HEADER_BG'] = with_lightness(h_hue, 0.05, 0.35)
        t['BUTTON_SECONDARY_BG'] = t['CARD_BG']
        main = with_lightness(tint, 0.93, 0.30)
        muted = with_lightness(tint, 0.74, 0.18)
        status = {'STATUS_SUCCESS': '#5ad28c', 'STATUS_WARNING': '#ffc857', 'STATUS_ERROR': '#ff8175'}
    t['HEADER_TEXT'] = best_ink(t['HEADER_BG'])
    fix('TEXT_MAIN', main, ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG'], TEXT_AA)
    t['MENU_TEXT'] = t['TEXT_MAIN']
    t['BUTTON_SECONDARY_TEXT'] = t['TEXT_MAIN']
    fix('TEXT_SECONDARY', muted, ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'TABLE_HEADER_BG'], TEXT_AA)
    # the accent: links and active items on every surface
    fix('LINK_ACTIVE', acc, ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG'], TEXT_AA)
    if not light:
        t['SELECTED_BG'] = mix(t['LINK_ACTIVE'], t['CARD_BG'], 0.18)
    if min(ratio(t['LINK_ACTIVE'], t['SELECTED_BG']), ratio(t['TEXT_MAIN'], t['SELECTED_BG'])) < TEXT_AA:
        fix('LINK_ACTIVE', t['LINK_ACTIVE'], ['PAGE_BG', 'CARD_BG', 'SOFT_PANEL_BG', 'SELECTED_BG'], TEXT_AA)
    # buttons and badges: the accent with the ink that reads best; the accent is adjusted only if neither ink passes
    btn = acc
    ink = best_ink(btn, dark=t['PAGE_BG'] if not light else BLACK)
    if ratio(ink, btn) < TEXT_AA:
        target = WHITE if light else t['PAGE_BG']
        fixed = adjust(btn, [target], TEXT_AA, sign)
        adjustments.append({'theme': code, 'mode': mode, 'token': 'BUTTON_PRIMARY_BG', 'derived': btn, 'adjusted': fixed,
                            'ratio_before': round(ratio(target, btn), 2), 'ratio_after': round(ratio(target, fixed), 2),
                            'against': 'BUTTON_PRIMARY_TEXT', 'minimum': TEXT_AA})
        btn, ink = fixed, target
    t['BUTTON_PRIMARY_BG'], t['BUTTON_PRIMARY_TEXT'] = btn, ink
    t['LOGO_BADGE_BG'], t['LOGO_BADGE_TEXT'] = btn, ink
    t['CONTINUE_CARD_BG'], t['CONTINUE_CARD_TEXT'] = btn, ink
    fix('ICON', acc, ['CARD_BG'], NON_TEXT)
    t['CHART_BAR'] = t['ICON']
    for token, value in status.items():
        fix(token, value, ['CARD_BG', 'PAGE_BG'], TEXT_AA)
    return {k: t[k] for k in TOKENS}


def load_seeds():
    return json.loads(SEEDS.read_text(encoding='utf-8'))


def derive_all():
    seeds = load_seeds()
    variants, adjustments = [], []
    for theme in seeds['themes']:
        for mode in ('LIGHT', 'DARK'):
            tokens = derive(theme, mode, adjustments, theme['code'])
            variants.append({'theme_code': theme['code'], 'theme_name': theme['name'], 'display_seq': theme['seq'],
                             'mode': mode, 'logo_plate': 'NONE' if mode == 'LIGHT' else 'WHITE', 'tokens': tokens})
    return variants, adjustments


# ---------------------------------------------------------------- checks
def check_variant(code, mode, t):
    problems = []
    for fg, bgs, minimum, what in PAIRS:
        for bg in bgs:
            r = ratio(t[fg], t[bg])
            if r < minimum:
                problems.append('%s %s: %s %s on %s %s = %.2f < %.1f (%s)' % (code, mode, fg, t[fg], bg, t[bg], r, minimum, what))
    for token in STATUS:
        ink = best_ink(t[token])
        r = ratio(ink, t[token])
        if r < TEXT_AA:
            problems.append('%s %s: no ink reaches %.1f on %s %s (best %.2f)' % (code, mode, TEXT_AA, token, t[token], r))
    missing = [k for k in TOKENS if k not in t]
    if missing:
        problems.append('%s %s: missing tokens %s' % (code, mode, ', '.join(missing)))
    return problems


def db_variants():
    sqlcl = os.environ.get('PTL_SQLCL', os.path.expanduser('~/oracle/dbhome/bin/sql'))
    conn = os.environ.get('PTL_SQLCL_CONNECTION', 'TIPLERP')
    script = ("set heading off\nset feedback off\nset pagesize 0\nset linesize 200\n"
              "select v.theme_code || '|' || v.mode_code || '|' || v.token_code || '|' || v.token_value\n"
              "  from ptl_theme_variant_token v\n  join ptl_theme t on t.theme_code = v.theme_code\n"
              " where t.is_active = 'Y'\n order by 1;\nexit\n")
    out = subprocess.run([sqlcl, '-S', '-name', conn], input=script, capture_output=True, text=True, timeout=300).stdout
    found = {}
    for line in out.splitlines():
        parts = line.strip().split('|')
        if len(parts) == 4 and re.fullmatch(r'#[0-9a-fA-F]{6}', parts[3]):
            found.setdefault((parts[0], parts[1]), {})[parts[2]] = parts[3].lower()
    if not found:
        raise SystemExit('theme_tokens: no active variant read from the database: ' + out.strip()[:200])
    return found


# ---------------------------------------------------------------- SQL of the seed rows
def q(text):
    return "'" + text.replace("'", "''") + "'"


def render_sql(variants):
    out = []
    themes = {}
    for v in variants:
        themes.setdefault(v['theme_code'], v)
    for code, v in themes.items():
        out.append('merge into ptl_theme t\nusing (select %s as theme_code, %s as theme_name, %d as display_seq from dual) s\n'
                   '   on (t.theme_code = s.theme_code)\n when not matched then\n'
                   "   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)\n"
                   "   values (s.theme_code, s.theme_name, 'CORE', 'Y', s.display_seq);" % (q(code), q(v['theme_name']), v['display_seq']))
    for v in variants:
        out.append('merge into ptl_theme_variant t\nusing (select %s as theme_code, %s as mode_code, %s as logo_plate_code from dual) s\n'
                   '   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)\n when not matched then\n'
                   '   insert (theme_code, mode_code, logo_plate_code)\n   values (s.theme_code, s.mode_code, s.logo_plate_code);'
                   % (q(v['theme_code']), q(v['mode']), q(v['logo_plate'])))
        rows = '\n   union all\n'.join("   select %s as theme_code, %s as mode_code, %s as token_code, %s as token_value from dual"
                                       % (q(v['theme_code']), q(v['mode']), q(k), q(v['tokens'][k])) for k in TOKENS)
        out.append('merge into ptl_theme_variant_token t\nusing (\n%s\n) s\n'
                   '   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)\n'
                   ' when not matched then\n   insert (theme_code, mode_code, token_code, token_value)\n'
                   '   values (s.theme_code, s.mode_code, s.token_code, s.token_value);' % rows)
    return '\n\n'.join(out) + '\n'


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mode', choices=('derive', 'check', 'sql'))
    ap.add_argument('--db', action='store_true', help='check: every active variant of the database')
    ap.add_argument('--json', help='derive: also write variants and adjustments to this file')
    a = ap.parse_args(argv)
    variants, adjustments = derive_all()
    if a.mode == 'sql':
        sys.stdout.write(render_sql(variants))
        return 0
    if a.mode == 'derive':
        for adj in adjustments:
            print('ADJUSTED %(theme)s %(mode)s %(token)s %(derived)s -> %(adjusted)s (%(ratio_before).2f -> %(ratio_after).2f '
                  'against %(against)s, needs %(minimum).1f)' % adj)
        if a.json:
            pathlib.Path(a.json).write_text(json.dumps({'variants': variants, 'adjustments': adjustments}, indent=1),
                                            encoding='utf-8')
    if a.db:
        found = db_variants()
        checked = sorted(found.items())
    else:
        checked = [((v['theme_code'], v['mode']), v['tokens']) for v in variants]
    problems = []
    for (code, mode), tokens in checked:
        problems += check_variant(code, mode, tokens)
    for p in problems:
        print('FAIL ' + p)
    print('%s theme contrast: %d variant(s), %d pair(s) each, %d problem(s)' %
          ('PASS' if not problems else 'FAIL', len(checked), sum(len(b) for _, b, _, _ in PAIRS) + len(STATUS), len(problems)))
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
