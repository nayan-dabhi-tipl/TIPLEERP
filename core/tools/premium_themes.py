#!/usr/bin/env python3
"""premium_themes.py - check, adjust and render the two premium core themes Advance and Liquid Glass (module-v2 PART B).

Source: core/tools/premium_themes.json (26 colour tokens and the design tokens of each variant, the page glows, the three
design profiles and the design token registry). A glass surface is translucent, so a text colour is checked against the
WORST-CASE position of the glass over the page: the page base and the darkest and brightest point of the page backdrop
(the radial gradients evaluated on a 101 x 101 grid of the page),
after the backdrop filter of the glass (saturate, brightness; blur only averages, so the peak is the bound), then the glass
colour laid over it; the nested glass over that; the accent tint and the 15 % status tints over that. Every pair below is
checked there; a colour that fails is moved in 1 % lightness steps (away from the background) only as far as needed, and
every such change is recorded. The 26 colour tokens must also pass the pairs of core/tools/theme_tokens.py (the solid
fallback when backdrop-filter is not supported or the user prefers reduced transparency).

Pairs (ratio needed): TEXT_MAIN on page, glass, nested, accent tint and status tints 4.5; TEXT_SECONDARY on page, glass and
nested 4.5; LINK_ACTIVE on page, glass, nested 4.5; HEADER_TEXT and MENU_TEXT on glass 4.5; STATUS_* and STATUS_INFO on glass
4.5; BUTTON_PRIMARY_TEXT on ACCENT_START and ACCENT_END (primary buttons, the active menu pill) 4.5; LOGO_BADGE_TEXT on the
badge 4.5; ICON, CHART_BAR on glass 3.0; field border (TEXT_MAIN at 55 % over the glass) against the glass 3.0; focus ring
(LINK_ACTIVE) on glass 3.0.

Usage:
  python3 core/tools/premium_themes.py check            print the adjustments and the result per pair; exit 1 on a failure
  python3 core/tools/premium_themes.py report           the same as a Markdown table (contrast results of the README)
  python3 core/tools/premium_themes.py sql              the insert-only rows of upgrade 0010 (adjusted values)
"""
import json
import pathlib
import re
import sys

import theme_tokens as tt

HERE = pathlib.Path(__file__).resolve().parent
SPEC = HERE / 'premium_themes.json'
TEXT_AA = 4.5
NON_TEXT = 3.0
# the border of an input field on glass: the text colour at this share over the glass (ptl-design.css --ptl-g-field)
FIELD_BORDER_INK = 0.55
RGBA = re.compile(r'rgba\((\d+),(\d+),(\d+),([0-9.]+)\)')


def parse_colour(value):
    """(r, g, b, a) in 0..1 for #rrggbb or rgba(r,g,b,a)."""
    v = value.replace(' ', '')
    m = RGBA.fullmatch(v)
    if m:
        return tuple(int(m.group(i)) / 255 for i in (1, 2, 3)) + (float(m.group(4)),)
    r, g, b = tt.rgb(v)
    return (r, g, b, 1.0)


def over(top, below):
    """top (r, g, b, a) composited over the opaque colour below (r, g, b)."""
    a = top[3]
    return tuple(top[i] * a + below[i] * (1 - a) for i in range(3))


def hexof(c):
    return tt.hexa(*c)


def backdrop_filter(c, filt):
    """saturate() and brightness() of the CSS filter applied to an opaque colour (blur only averages: ignored)."""
    r, g, b = c
    for name, val in re.findall(r'(saturate|brightness)\(([0-9.]+)%?\)', filt):
        x = float(val)
        if name == 'saturate':
            s = x / 100 if x > 4 else x
            r, g, b = ((0.213 + 0.787 * s) * r + (0.715 - 0.715 * s) * g + (0.072 - 0.072 * s) * b,
                       (0.213 - 0.213 * s) * r + (0.715 + 0.285 * s) * g + (0.072 - 0.072 * s) * b,
                       (0.213 - 0.213 * s) * r + (0.715 - 0.715 * s) * g + (0.072 + 0.928 * s) * b)
        else:
            r, g, b = r * x, g * x, b * x
        r, g, b = (max(0.0, min(1.0, v)) for v in (r, g, b))
    return (r, g, b)


def glow_at(g, x, y):
    """alpha of one radial-gradient glow at the point (x, y) in % of the box: colour stop alpha at 0, 0 at fade % of
    the ellipse (radii in % of the box), linear in between (CSS radial-gradient)."""
    cx, cy = (float(v.rstrip('%')) for v in g['at'].split())
    rx, ry = (float(v.rstrip('%')) for v in g['size'].split())
    t = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
    t = t ** 0.5
    return g['alpha'] * max(0.0, 1.0 - t / (g['fade'] / 100.0))


def page_points(variant, steps=100):
    """the page colour at every point of a 101 x 101 grid over the page (the gradients are in % of the box, so the grid
    covers every window shape); returns the base, the darkest and the brightest point (the worst cases for light and for
    dark text) with their position."""
    base = parse_colour(variant['base'])[:3]
    best = {}
    for i in range(steps + 1):
        for j in range(steps + 1):
            x, y = 100.0 * i / steps, 100.0 * j / steps
            c = base
            for g in reversed(variant['glows']):          # the first gradient of the list is painted on top
                a = glow_at(g, x, y)
                if a > 0:
                    c = over(parse_colour(g['color'])[:3] + (a,), c)
            lum = tt.luminance(hexof(c))
            if 'lo' not in best or lum < best['lo'][0]:
                best['lo'] = (lum, c, x, y)
            if 'hi' not in best or lum > best['hi'][0]:
                best['hi'] = (lum, c, x, y)
    return {'page base': base,
            'darkest page point (%d%%, %d%%)' % (best['lo'][2], best['lo'][3]): best['lo'][1],
            'brightest page point (%d%%, %d%%)' % (best['hi'][2], best['hi'][3]): best['hi'][1]}


def surfaces(variant):
    d = variant['design']
    pages = page_points(variant)
    glass_c = parse_colour(d['SURFACE_GLASS'])
    nested_c = parse_colour(d['SURFACE_NESTED'])
    tint_c = parse_colour(d['ACCENT_TINT'])
    glass = {'glass over ' + k: over(glass_c, backdrop_filter(v, d['BACKDROP_FILTER'])) for k, v in pages.items()}
    nested = {'nested over ' + k: over(nested_c, v) for k, v in glass.items()}
    tint = {'accent tint over ' + k: over(tint_c, v) for k, v in glass.items()}
    return pages, glass, nested, tint


def status_tints(colours, glass):
    out = {}
    for token in ('STATUS_SUCCESS', 'STATUS_WARNING', 'STATUS_ERROR'):
        c = parse_colour(colours[token])[:3] + (0.15,)
        for k, v in glass.items():
            out['15%% %s over %s' % (token.split('_')[1].lower(), k)] = over(c, v)
    return out


def worst(fg, backgrounds):
    """(minimum ratio, name of that background)."""
    return min(((tt.ratio(fg, hexof(bg)), name) for name, bg in backgrounds.items()), key=lambda x: x[0])


def check_variant(code, mode, variant, adjust, log):
    c = variant['colours']
    d = variant['design']
    pages, glass, nested, tint = surfaces(variant)
    light = mode == 'LIGHT'
    away = -1 if light else 1            # text moves away from the surfaces: darker in Light, lighter in Dark
    results = []

    def need(label, owner, key, bgs, minimum, direction=None):
        value = owner[key]
        r, where = worst(value, bgs)
        if r < minimum and adjust:
            fixed = tt.adjust(value, [hexof(b) for b in bgs.values()], minimum, direction if direction else away)
            if fixed != value:
                r2, where2 = worst(fixed, bgs)
                log.append((code, mode, key, value, fixed, r, r2, where, minimum, label))
                owner[key] = fixed
                if owner is d and key in ('ACCENT_START',):
                    pass
                r, where = r2, where2
        results.append((code, mode, label, key, owner[key], r, minimum, where))

    def need_solid(label, fg_owner, fg, bg_owner, bg, minimum, direction):
        """a text colour on a solid colour; the BACKGROUND is moved (button and badge colours)."""
        r = tt.ratio(fg_owner[fg], bg_owner[bg])
        if r < minimum and adjust:
            fixed = tt.adjust(bg_owner[bg], [fg_owner[fg]], minimum, direction)
            log.append((code, mode, bg, bg_owner[bg], fixed, r, tt.ratio(fg_owner[fg], fixed), fg + ' ' + fg_owner[fg],
                        minimum, label))
            bg_owner[bg] = fixed
            r = tt.ratio(fg_owner[fg], fixed)
        results.append((code, mode, label, fg + ' on ' + bg, bg_owner[bg], r, minimum, bg_owner[bg]))

    surf_all = dict(pages)
    surf_all.update(glass)
    surf_all.update(nested)
    need('body text', c, 'TEXT_MAIN', dict(surf_all, **tint, **status_tints(c, glass)), TEXT_AA)
    need('secondary text', c, 'TEXT_SECONDARY', surf_all, TEXT_AA)
    need('links and accent text', c, 'LINK_ACTIVE', surf_all, TEXT_AA)
    need('header text', c, 'HEADER_TEXT', glass, TEXT_AA)
    need('menu text', c, 'MENU_TEXT', glass, TEXT_AA)
    for s in ('STATUS_SUCCESS', 'STATUS_WARNING', 'STATUS_ERROR'):
        need('status as text', c, s, dict(glass, **pages), TEXT_AA)
    need('status information', d, 'STATUS_INFO', dict(glass, **pages), TEXT_AA)
    need('icons', c, 'ICON', glass, NON_TEXT)
    need('chart bars', c, 'CHART_BAR', glass, NON_TEXT)
    need('focus ring', c, 'LINK_ACTIVE', glass, NON_TEXT)
    # buttons, the active menu pill and the logo badge: white text on the accent; the accent darkens until it passes
    need_solid('primary button, gradient start', c, 'BUTTON_PRIMARY_TEXT', d, 'ACCENT_START', TEXT_AA, -1)
    need_solid('primary button, gradient end', c, 'BUTTON_PRIMARY_TEXT', d, 'ACCENT_END', TEXT_AA, -1)
    need_solid('primary button, solid fallback', c, 'BUTTON_PRIMARY_TEXT', c, 'BUTTON_PRIMARY_BG', TEXT_AA, -1)
    need_solid('logo badge', c, 'LOGO_BADGE_TEXT', c, 'LOGO_BADGE_BG', TEXT_AA, -1)
    # field border: TEXT_MAIN at 45 % over the glass against the glass
    ink = parse_colour(c['TEXT_MAIN'])[:3] + (FIELD_BORDER_INK,)
    r_min, where = min(((tt.ratio(hexof(over(ink, g)), hexof(g)), n) for n, g in glass.items()), key=lambda x: x[0])
    results.append((code, mode, 'field border', 'TEXT_MAIN %d%% over glass' % round(FIELD_BORDER_INK * 100), c['TEXT_MAIN'], r_min, NON_TEXT, where))
    # the solid fallback must pass the classic pairs as well
    for problem in tt.check_variant(code, mode, c):
        results.append((code, mode, 'solid fallback: ' + problem, '', '', 0.0, 1.0, ''))
    return results


def load():
    return json.loads(SPEC.read_text())


def run(adjust=True):
    spec = load()
    log, results = [], []
    for code, theme in spec['themes'].items():
        for mode in ('DARK', 'LIGHT'):
            results += check_variant(code, mode, theme[mode], adjust, log)
    return spec, log, results


def backdrop(variant):
    parts = []
    for g in variant['glows']:
        r, gg, b, _ = parse_colour(g['color'])
        rgb = '%d,%d,%d' % (round(r * 255), round(gg * 255), round(b * 255))
        parts.append('radial-gradient(%s at %s, rgba(%s,%s) 0%%, rgba(%s,0) %d%%)'
                     % (g['size'], g['at'], rgb, ('%.2f' % g['alpha']).rstrip('0').rstrip('.'), rgb, g['fade']))
    return ', '.join(parts)


def q(text):
    return "'" + text.replace("'", "''") + "'"


def sql_value(v, indent):
    """A SQL literal; a long string becomes concatenated pieces so no line passes 120 characters."""
    if isinstance(v, int):
        return str(v)
    if len(v) <= 80:
        return q(v)
    pieces, rest = [], v
    while len(rest) > 80:
        cut = rest.rfind(' ', 40, 80)
        cut = 80 if cut < 0 else cut + 1
        pieces.append(rest[:cut])
        rest = rest[cut:]
    pieces.append(rest)
    return (' ||\n' + ' ' * indent).join(q(x) for x in pieces)


def merge(table, columns, keys, rows, fixed=None):
    """merge ... when not matched then insert: rows inserted only when missing (D-087 rule 5.2)."""
    fixed = fixed or {}
    lines = []
    for n, r in enumerate(rows):
        items = [sql_value(v, 10) + (' as %s' % c if n == 0 else '') for c, v in zip(columns, r)]
        one = '   select ' + ', '.join(items) + ' from dual'
        if len(one) <= 120 and '\n' not in one:
            lines.append(one)
        else:
            lines.append('   select ' + (',\n' + ' ' * 10).join(items) + '\n     from dual')
    ins_cols = list(columns) + list(fixed)
    ins_vals = ['s.' + c for c in columns] + list(fixed.values())

    def wrap(prefix, items):
        out, line = [], prefix
        for i, it in enumerate(items):
            piece = it + (', ' if i < len(items) - 1 else '')
            if len(line) + len(piece.rstrip()) > 118 and line.strip() not in ('insert (', 'values ('):
                out.append(line.rstrip())
                line = ' ' * len(prefix) + piece
            else:
                line += piece
        out.append(line.rstrip() + ')')
        return '\n'.join(out)

    return ('merge into %s t\nusing (\n' % table + '\n   union all\n'.join(lines) + '\n) s\n'
            '   on (' + ' and '.join('t.%s = s.%s' % (k, k) for k in keys) + ')\n when not matched then\n'
            + wrap('   insert (', ins_cols) + '\n' + wrap('   values (', ins_vals) + ';\n')


def render_sql(spec):
    out = []
    out.append(merge('ptl_design_profile',
                     ['profile_code', 'profile_name', 'surface_code', 'header_style_code', 'nav_style_code',
                      'control_shape_code', 'dialog_style_code', 'toast_position_code', 'display_seq', 'description'],
                     ['profile_code'],
                     [[k, p['name'], p['surface'], p['header'], p['nav'], p['shape'], p['dialog'], p['toast'], p['seq'],
                       p['description']] for k, p in spec['profiles'].items()]))
    out.append(merge('ptl_design_token',
                     ['token_code', 'token_name', 'token_group', 'css_variable', 'value_type_code', 'display_seq',
                      'description'],
                     ['token_code'],
                     [[t[0], t[1], t[2], t[3], t[4], (i + 1) * 10, t[5]] for i, t in enumerate(spec['design_tokens'])]))
    out.append(merge('ptl_theme', ['theme_code', 'theme_name', 'display_seq', 'design_profile_code'], ['theme_code'],
                     [[k, t['name'], t['seq'], t['profile']] for k, t in spec['themes'].items()],
                     {'theme_origin_code': "'CORE'", 'is_active': "'Y'"}))
    out.append(merge('ptl_theme_variant', ['theme_code', 'mode_code', 'logo_plate_code'], ['theme_code', 'mode_code'],
                     [[k, m, t[m]['logo_plate']] for k, t in spec['themes'].items() for m in ('LIGHT', 'DARK')]))
    order = [t_[0] for t_ in spec['design_tokens']]
    for k, t in spec['themes'].items():
        for mode in ('LIGHT', 'DARK'):
            v = t[mode]
            out.append(merge('ptl_theme_variant_token', ['theme_code', 'mode_code', 'token_code', 'token_value'],
                             ['theme_code', 'mode_code', 'token_code'],
                             [[k, mode, tok, val.lower()] for tok, val in v['colours'].items()]))
            design = dict(v['design'])
            design['PAGE_BACKDROP'] = backdrop(v)
            out.append(merge('ptl_theme_design_token', ['theme_code', 'mode_code', 'token_code', 'token_value'],
                             ['theme_code', 'mode_code', 'token_code'],
                             [[k, mode, tok, design[tok]] for tok in order]))
    return '\n'.join(out)


def main(argv):
    cmd = argv[1] if len(argv) > 1 else 'check'
    spec, log, results = run(adjust=True)
    fails = [r for r in results if r[5] < r[6]]
    if cmd == 'sql':
        if fails:
            raise SystemExit('premium_themes: %d pair(s) fail; run check' % len(fails))
        print(render_sql(spec))
        return 0
    if cmd == 'report':
        print('| Theme | Mode | Token | Specified | Adjusted | Ratio before | Ratio after | Worst background | Needed |')
        print('|---|---|---|---|---|---|---|---|---|')
        for code, mode, tok, a, b, r1, r2, where, minimum, label in log:
            print('| %s | %s | %s (%s) | %s | %s | %.2f | %.2f | %s | %.1f |' % (code, mode, tok, label, a, b, r1, r2, where, minimum))
        print()
        print('| Theme | Mode | Pair | Colour | Lowest ratio | Needed | Worst position |')
        print('|---|---|---|---|---|---|---|')
        for code, mode, label, key, value, r, minimum, where in results:
            print('| %s | %s | %s (%s) | %s | %.2f | %.1f | %s |' % (code, mode, label, key, value, r, minimum, where))
        return 1 if fails else 0
    for code, mode, tok, a, b, r1, r2, where, minimum, label in log:
        print('ADJUST %s %s %s: %s -> %s (%.2f -> %.2f, worst: %s, needs %.1f, %s)' % (code, mode, tok, a, b, r1, r2, where,
                                                                                       minimum, label))
    for code, mode, label, key, value, r, minimum, where in results:
        print('%s %s %s %s %s %s %.2f (needs %.1f; worst: %s)' % ('PASS' if r >= minimum else 'FAIL', code, mode, label, key,
                                                                    value, r, minimum, where))
    print('%s: %d pairs, %d adjustment(s), %d failure(s)' % ('PASS' if not fails else 'FAIL', len(results), len(log), len(fails)))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
