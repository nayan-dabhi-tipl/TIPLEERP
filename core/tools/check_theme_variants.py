#!/usr/bin/env python3
"""Generate and validate the 14 generic core theme variants."""

import argparse
import json
import pathlib
import re
import sys


TOKEN_CODES = (
    "HEADER_BG",
    "HEADER_TEXT",
    "LOGO_BADGE_BG",
    "LOGO_BADGE_TEXT",
    "BUTTON_PRIMARY_BG",
    "BUTTON_PRIMARY_TEXT",
    "BUTTON_SECONDARY_BG",
    "BUTTON_SECONDARY_TEXT",
    "TEXT_MAIN",
    "TEXT_SECONDARY",
    "LINK_ACTIVE",
    "SELECTED_BG",
    "PAGE_BG",
    "CARD_BG",
    "SOFT_PANEL_BG",
    "BORDER",
    "TABLE_HEADER_BG",
    "MENU_BG",
    "MENU_TEXT",
    "ICON",
    "CHART_BAR",
    "CONTINUE_CARD_BG",
    "CONTINUE_CARD_TEXT",
    "STATUS_SUCCESS",
    "STATUS_WARNING",
    "STATUS_ERROR",
)

PALETTES = {
    "ORIGINAL_WIREFRAME": {
        "name": "Original wireframe",
        "display_seq": 10,
        "light": {
            "PAGE_BG": "#f4f3ef",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#f8f7f4",
            "TEXT_MAIN": "#1b1f1d",
            "TEXT_SECONDARY": "#5d6661",
            "BORDER": "#e2e0da",
            "HEADER_BG": "#0f3d36",
            "LINK_ACTIVE": "#0f6b5c",
            "SELECTED_BG": "#e3f1ec",
            "STATUS_ERROR": "#e8553d",
        },
        "dark": {
            "PAGE_BG": "#111614",
            "CARD_BG": "#1a201e",
            "SOFT_PANEL_BG": "#161b19",
            "TEXT_MAIN": "#e8ecea",
            "TEXT_SECONDARY": "#9ba6a1",
            "BORDER": "#2b3431",
            "HEADER_BG": "#0b2a25",
            "LINK_ACTIVE": "#5fd0b5",
            "SELECTED_BG": "#183832",
            "STATUS_ERROR": "#e8553d",
        },
    },
    "SLATE": {
        "name": "Slate",
        "display_seq": 20,
        "light": {
            "PAGE_BG": "#f1f3f5",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#f8f9fa",
            "TEXT_MAIN": "#252a31",
            "TEXT_SECONDARY": "#59636f",
            "BORDER": "#d5dbe1",
            "HEADER_BG": "#303741",
            "LINK_ACTIVE": "#40566f",
            "SELECTED_BG": "#e8edf2",
        },
        "dark": {
            "PAGE_BG": "#151a20",
            "CARD_BG": "#1c232b",
            "SOFT_PANEL_BG": "#202a34",
            "TEXT_MAIN": "#edf1f5",
            "TEXT_SECONDARY": "#a6b0bb",
            "BORDER": "#39434e",
            "HEADER_BG": "#10151b",
            "LINK_ACTIVE": "#8eabc8",
            "SELECTED_BG": "#283646",
        },
    },
    "OCEAN": {
        "name": "Ocean",
        "display_seq": 30,
        "light": {
            "PAGE_BG": "#f0f7fb",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#f7fbfd",
            "TEXT_MAIN": "#17324a",
            "TEXT_SECONDARY": "#4f6577",
            "BORDER": "#cfdee8",
            "HEADER_BG": "#073b5b",
            "LINK_ACTIVE": "#006f9e",
            "SELECTED_BG": "#dceff7",
        },
        "dark": {
            "PAGE_BG": "#0c1822",
            "CARD_BG": "#112432",
            "SOFT_PANEL_BG": "#172e3c",
            "TEXT_MAIN": "#e7f4fb",
            "TEXT_SECONDARY": "#9fb9c8",
            "BORDER": "#2b4554",
            "HEADER_BG": "#071521",
            "LINK_ACTIVE": "#54c8ee",
            "SELECTED_BG": "#193a4c",
        },
    },
    "FOREST": {
        "name": "Forest",
        "display_seq": 40,
        "light": {
            "PAGE_BG": "#f4f6f2",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#f7faf6",
            "TEXT_MAIN": "#243329",
            "TEXT_SECONDARY": "#526357",
            "BORDER": "#dce5dc",
            "HEADER_BG": "#1e5631",
            "LINK_ACTIVE": "#2a7a3f",
            "SELECTED_BG": "#e6f2e8",
        },
        "dark": {
            "PAGE_BG": "#101a14",
            "CARD_BG": "#17241b",
            "SOFT_PANEL_BG": "#1d2c22",
            "TEXT_MAIN": "#e6f0e8",
            "TEXT_SECONDARY": "#a1b5a5",
            "BORDER": "#344639",
            "HEADER_BG": "#0b130e",
            "LINK_ACTIVE": "#6fcf83",
            "SELECTED_BG": "#1d3b27",
        },
    },
    "ROYAL": {
        "name": "Royal",
        "display_seq": 50,
        "light": {
            "PAGE_BG": "#f5f3fa",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#faf8fd",
            "TEXT_MAIN": "#2c2540",
            "TEXT_SECONDARY": "#625a73",
            "BORDER": "#ded8eb",
            "HEADER_BG": "#392665",
            "LINK_ACTIVE": "#6042a6",
            "SELECTED_BG": "#eee8fa",
        },
        "dark": {
            "PAGE_BG": "#171222",
            "CARD_BG": "#211a31",
            "SOFT_PANEL_BG": "#29213b",
            "TEXT_MAIN": "#f0ebfb",
            "TEXT_SECONDARY": "#b5a9cf",
            "BORDER": "#423754",
            "HEADER_BG": "#100b19",
            "LINK_ACTIVE": "#b9a1f2",
            "SELECTED_BG": "#34264d",
        },
    },
    "SUNSET": {
        "name": "Sunset",
        "display_seq": 60,
        "light": {
            "PAGE_BG": "#fff7f1",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#fffaf6",
            "TEXT_MAIN": "#3e2b23",
            "TEXT_SECONDARY": "#73594c",
            "BORDER": "#ead9cc",
            "HEADER_BG": "#6b2e1d",
            "LINK_ACTIVE": "#ae4c22",
            "SELECTED_BG": "#fbe8dc",
        },
        "dark": {
            "PAGE_BG": "#21140f",
            "CARD_BG": "#2b1d17",
            "SOFT_PANEL_BG": "#35231b",
            "TEXT_MAIN": "#fff0e6",
            "TEXT_SECONDARY": "#d0ad98",
            "BORDER": "#594033",
            "HEADER_BG": "#170d09",
            "LINK_ACTIVE": "#ff9a63",
            "SELECTED_BG": "#4a2b1b",
        },
    },
    "HIGH_CONTRAST": {
        "name": "High contrast",
        "display_seq": 70,
        "light": {
            "PAGE_BG": "#ffffff",
            "CARD_BG": "#ffffff",
            "SOFT_PANEL_BG": "#ffffff",
            "TEXT_MAIN": "#000000",
            "TEXT_SECONDARY": "#222222",
            "BORDER": "#000000",
            "HEADER_BG": "#000000",
            "LINK_ACTIVE": "#0000c8",
            "SELECTED_BG": "#fff1a8",
        },
        "dark": {
            "PAGE_BG": "#000000",
            "CARD_BG": "#000000",
            "SOFT_PANEL_BG": "#080808",
            "TEXT_MAIN": "#ffffff",
            "TEXT_SECONDARY": "#eeeeee",
            "BORDER": "#ffffff",
            "HEADER_BG": "#000000",
            "LINK_ACTIVE": "#ffff00",
            "SELECTED_BG": "#282800",
        },
    },
}

PAIRS = (
    ("HEADER_TEXT", "HEADER_BG", 4.5, "header text"),
    ("LOGO_BADGE_TEXT", "LOGO_BADGE_BG", 4.5, "logo badge text"),
    ("BUTTON_PRIMARY_TEXT", "BUTTON_PRIMARY_BG", 4.5, "primary button"),
    ("BUTTON_SECONDARY_TEXT", "BUTTON_SECONDARY_BG", 4.5, "secondary button"),
    ("TEXT_MAIN", "PAGE_BG", 4.5, "main text on page"),
    ("TEXT_MAIN", "CARD_BG", 4.5, "main text on card"),
    ("TEXT_MAIN", "SOFT_PANEL_BG", 4.5, "main text on soft panel"),
    ("TEXT_MAIN", "TABLE_HEADER_BG", 4.5, "main text on table header"),
    ("TEXT_MAIN", "SELECTED_BG", 4.5, "main text on selected item"),
    ("TEXT_SECONDARY", "PAGE_BG", 4.5, "secondary text on page"),
    ("TEXT_SECONDARY", "CARD_BG", 4.5, "secondary text on card"),
    ("TEXT_SECONDARY", "SOFT_PANEL_BG", 4.5, "secondary text on soft panel"),
    ("LINK_ACTIVE", "CARD_BG", 4.5, "link on card"),
    ("LINK_ACTIVE", "PAGE_BG", 4.5, "link on page"),
    ("LINK_ACTIVE", "SELECTED_BG", 4.5, "link on selected item"),
    ("MENU_TEXT", "MENU_BG", 4.5, "menu text"),
    ("CONTINUE_CARD_TEXT", "CONTINUE_CARD_BG", 4.5, "continue card text"),
    ("STATUS_SUCCESS", "CARD_BG", 3.0, "success marker"),
    ("STATUS_WARNING", "CARD_BG", 3.0, "warning marker"),
    ("STATUS_ERROR", "CARD_BG", 4.5, "error text"),
    ("ICON", "CARD_BG", 3.0, "icon on card"),
    ("ICON", "MENU_BG", 3.0, "icon on menu"),
    ("CHART_BAR", "CARD_BG", 3.0, "chart bar"),
)


def luminance(color):
    channels = [int(color[index:index + 2], 16) / 255 for index in (1, 3, 5)]
    linear = [
        channel / 12.92 if channel <= 0.03928 else ((channel + 0.055) / 1.055) ** 2.4
        for channel in channels
    ]
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]


def contrast_ratio(first, second):
    first_luminance = luminance(first)
    second_luminance = luminance(second)
    lighter = max(first_luminance, second_luminance)
    darker = min(first_luminance, second_luminance)
    return (lighter + 0.05) / (darker + 0.05)


def mix(first, second, amount):
    channels = [
        round(int(first[index:index + 2], 16) * (1 - amount)
              + int(second[index:index + 2], 16) * amount)
        for index in (1, 3, 5)
    ]
    return "#{:02x}{:02x}{:02x}".format(*channels)


def adjust_for_contrast(color, backgrounds, minimum, theme, mode, token, adjustments):
    before = min(contrast_ratio(color, background) for background in backgrounds)
    if before >= minimum:
        return color

    candidates = []
    for endpoint in ("#000000", "#ffffff"):
        if min(contrast_ratio(endpoint, background) for background in backgrounds) < minimum:
            continue
        low, high = 0.0, 1.0
        for _ in range(24):
            amount = (low + high) / 2
            candidate = mix(color, endpoint, amount)
            if min(contrast_ratio(candidate, background) for background in backgrounds) >= minimum:
                high = amount
            else:
                low = amount
        candidates.append((high, mix(color, endpoint, high)))

    if not candidates:
        raise ValueError("{} {} {} cannot meet {:.1f}:1".format(theme, mode, token, minimum))

    adjusted = min(candidates)[1]
    after = min(contrast_ratio(adjusted, background) for background in backgrounds)
    adjustments.append({
        "theme": theme,
        "mode": mode,
        "token": token,
        "original": color,
        "adjusted": adjusted,
        "ratio_before": round(before, 2),
        "ratio_after": round(after, 2),
    })
    return adjusted


def best_text(background):
    candidates = ("#000000", "#ffffff")
    return max(candidates, key=lambda color: contrast_ratio(color, background))


def generate_variants():
    variants = []
    adjustments = []
    for theme_code, theme in PALETTES.items():
        for mode, source in theme.items():
            if mode in ("name", "display_seq"):
                continue
            mode_code = mode.upper()
            values = dict(source)
            dark = mode == "dark"
            values.setdefault("LOGO_BADGE_BG", values["LINK_ACTIVE"])
            values.setdefault("ICON", values["LINK_ACTIVE"])
            values.setdefault("STATUS_SUCCESS", "#1f8a4c" if not dark else "#5ad28c")
            values.setdefault("STATUS_WARNING", "#b86e00" if not dark else "#ffc857")
            values.setdefault("STATUS_ERROR", "#c93a26" if not dark else "#ff8175")

            surfaces = (
                values["PAGE_BG"],
                values["CARD_BG"],
                values["SOFT_PANEL_BG"],
                values["SELECTED_BG"],
            )
            for token in ("TEXT_MAIN", "TEXT_SECONDARY"):
                values[token] = adjust_for_contrast(
                    values[token], surfaces, 4.5, theme_code, mode_code, token, adjustments
                )
            values["LINK_ACTIVE"] = adjust_for_contrast(
                values["LINK_ACTIVE"], surfaces, 4.5, theme_code, mode_code, "LINK_ACTIVE", adjustments
            )
            for token, minimum in (
                ("STATUS_SUCCESS", 3.0),
                ("STATUS_WARNING", 3.0),
                ("STATUS_ERROR", 4.5),
            ):
                values[token] = adjust_for_contrast(
                    values[token],
                    (values["CARD_BG"],),
                    minimum,
                    theme_code,
                    mode_code,
                    token,
                    adjustments,
                )

            accent = values["LINK_ACTIVE"]
            values.update({
                "HEADER_TEXT": best_text(values["HEADER_BG"]),
                "LOGO_BADGE_TEXT": best_text(values["LOGO_BADGE_BG"]),
                "BUTTON_PRIMARY_BG": accent,
                "BUTTON_PRIMARY_TEXT": best_text(accent),
                "BUTTON_SECONDARY_BG": values["CARD_BG"],
                "BUTTON_SECONDARY_TEXT": values["TEXT_MAIN"],
                "MENU_BG": values["CARD_BG"],
                "MENU_TEXT": values["TEXT_MAIN"],
                "CHART_BAR": values["ICON"],
                "CONTINUE_CARD_BG": accent,
                "CONTINUE_CARD_TEXT": best_text(accent),
                "TABLE_HEADER_BG": values["SOFT_PANEL_BG"],
            })
            variants.append({
                "theme_code": theme_code,
                "theme_name": theme["name"],
                "theme_origin_code": "CORE",
                "display_seq": theme["display_seq"],
                "mode_code": mode_code,
                "logo_plate_code": "WHITE" if dark else "NONE",
                "focus_colors": ("#000000", "#ffffff"),
                "tokens": {token: values[token] for token in TOKEN_CODES},
            })

    return variants, adjustments


def validate_variants(variants):
    failures = []
    for variant in variants:
        tokens = variant["tokens"]
        for foreground, background, minimum, label in PAIRS:
            actual = contrast_ratio(tokens[foreground], tokens[background])
            if actual < minimum:
                failures.append(
                    "{} {} {}: {:.2f}:1 (needs {:.1f}:1)".format(
                        variant["theme_code"], variant["mode_code"], label, actual, minimum
                    )
                )
        focus_surfaces = (
            "PAGE_BG",
            "CARD_BG",
            "SOFT_PANEL_BG",
            "SELECTED_BG",
            "HEADER_BG",
            "MENU_BG",
            "TABLE_HEADER_BG",
        )
        for background in focus_surfaces:
            actual = max(
                contrast_ratio(color, tokens[background])
                for color in variant["focus_colors"]
            )
            if actual < 3:
                failures.append(
                    "{} {} focus ring on {}: {:.2f}:1 (needs 3.0:1)".format(
                        variant["theme_code"], variant["mode_code"], background, actual
                    )
                )
    return failures


def load_extra_variants(path):
    data = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    variants = data.get("variants")
    if not isinstance(variants, list) or not variants:
        raise ValueError("{} must contain a non-empty variants list".format(path))
    for variant in variants:
        if set(variant) != {
            "theme_code",
            "theme_name",
            "theme_origin_code",
            "display_seq",
            "mode_code",
            "logo_plate_code",
            "focus_colors",
            "tokens",
        }:
            raise ValueError("{} contains a variant with an unexpected schema".format(path))
        if variant["theme_origin_code"] not in ("CORE", "CLIENT"):
            raise ValueError("{} contains an invalid theme origin".format(path))
        if variant["mode_code"] not in ("LIGHT", "DARK"):
            raise ValueError("{} contains an invalid mode code".format(path))
        if variant["logo_plate_code"] not in ("NONE", "WHITE"):
            raise ValueError("{} contains an invalid logo plate code".format(path))
        if set(variant["tokens"]) != set(TOKEN_CODES):
            raise ValueError("{} has an incomplete or unexpected token set".format(path))
        colors = list(variant["tokens"].values()) + variant["focus_colors"]
        if len(variant["focus_colors"]) != 2 or any(
            not re.fullmatch(r"#[0-9a-fA-F]{6}", color) for color in colors
        ):
            raise ValueError("{} contains an invalid color value".format(path))
    adjustments = data.get("adjustments", [])
    if not isinstance(adjustments, list):
        raise ValueError("{} adjustments must be a list".format(path))
    return variants, adjustments


def sql_literal(value):
    return "'" + value.replace("'", "''") + "'"


def render_seed_sql(variants):
    themes = {}
    for variant in variants:
        theme_code = variant["theme_code"]
        theme = (
            variant["theme_name"],
            variant["theme_origin_code"],
            variant["display_seq"],
        )
        if theme_code in themes and themes[theme_code] != theme:
            raise ValueError("{} has inconsistent theme metadata".format(theme_code))
        themes[theme_code] = theme

    statements = [
        "-- Generic theme reference rows. Insert only; existing client values are not changed.",
    ]
    for theme_code, (theme_name, origin, display_seq) in sorted(
        themes.items(), key=lambda item: item[1][2]
    ):
        statements.append(
            "merge into ptl_theme t\n"
            "using (select {code} as theme_code, {name} as theme_name, {origin} as theme_origin_code, "
            "{seq} as display_seq from dual) s\n"
            "   on (t.theme_code = s.theme_code)\n"
            " when not matched then\n"
            "   insert (theme_code, theme_name, theme_origin_code, is_active, display_seq)\n"
            "   values (s.theme_code, s.theme_name, s.theme_origin_code, 'Y', s.display_seq);".format(
                code=sql_literal(theme_code),
                name=sql_literal(theme_name),
                origin=sql_literal(origin),
                seq=display_seq,
            )
        )

    for variant in variants:
        statements.append(
            "merge into ptl_theme_variant t\n"
            "using (select {code} as theme_code, {mode} as mode_code, {plate} as logo_plate_code from dual) s\n"
            "   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code)\n"
            " when not matched then\n"
            "   insert (theme_code, mode_code, logo_plate_code)\n"
            "   values (s.theme_code, s.mode_code, s.logo_plate_code);".format(
                code=sql_literal(variant["theme_code"]),
                mode=sql_literal(variant["mode_code"]),
                plate=sql_literal(variant["logo_plate_code"]),
            )
        )
        for token_code in TOKEN_CODES:
            statements.append(
                "merge into ptl_theme_variant_token t\n"
                "using (select {theme} as theme_code, {mode} as mode_code, {token} as token_code, "
                "{value} as token_value from dual) s\n"
                "   on (t.theme_code = s.theme_code and t.mode_code = s.mode_code and t.token_code = s.token_code)\n"
                " when not matched then\n"
                "   insert (theme_code, mode_code, token_code, token_value)\n"
                "   values (s.theme_code, s.mode_code, s.token_code, s.token_value);".format(
                    theme=sql_literal(variant["theme_code"]),
                    mode=sql_literal(variant["mode_code"]),
                    token=sql_literal(token_code),
                    value=sql_literal(variant["tokens"][token_code]),
                )
            )
    return "\n\n".join(statements) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extra-variants", help="JSON file containing additional client-owned variants")
    parser.add_argument("--expected-count", type=int)
    parser.add_argument("--write-sql", help="write insert-only theme seed SQL to this path")
    parser.add_argument("--only-extra", action="store_true", help="write only the extra variants")
    args = parser.parse_args()

    core_variants, adjustments = generate_variants()
    variants = list(core_variants)
    extra_variants = []
    if args.extra_variants:
        extra_variants, extra_adjustments = load_extra_variants(args.extra_variants)
        variants.extend(extra_variants)
        adjustments.extend(extra_adjustments)
    if args.only_extra and not args.extra_variants:
        parser.error("--only-extra requires --extra-variants")
    identities = [(variant["theme_code"], variant["mode_code"]) for variant in variants]
    if len(identities) != len(set(identities)):
        print("FAIL duplicate theme/mode variant")
        return 1
    if args.expected_count is not None and len(variants) != args.expected_count:
        print("FAIL {} variants found; expected {}".format(len(variants), args.expected_count))
        return 1
    failures = validate_variants(variants)
    if failures:
        for failure in failures:
            print("FAIL " + failure)
        return 1

    print("{} variants checked; {} tokens per variant; all contrast checks pass.".format(
        len(variants), len(TOKEN_CODES)
    ))
    for variant in variants:
        print("PASS {} {:5s} dual focus ring".format(
            variant["theme_code"], variant["mode_code"]
        ))
    if adjustments:
        print("Contrast adjustments:")
        for adjustment in adjustments:
            print(
                "{theme} {mode} {token}: {original} -> {adjusted} "
                "({ratio_before}:1 -> {ratio_after}:1)".format(**adjustment)
            )
    else:
        print("No contrast adjustments required.")
    if args.write_sql:
        selected = extra_variants if args.only_extra else variants
        pathlib.Path(args.write_sql).write_text(render_seed_sql(selected), encoding="utf-8")
        print("Wrote insert-only theme data to {}".format(args.write_sql))
    return 0


if __name__ == "__main__":
    sys.exit(main())
