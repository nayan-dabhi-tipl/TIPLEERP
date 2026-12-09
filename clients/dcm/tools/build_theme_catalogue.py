#!/usr/bin/env python3
"""Generate DCM's insert-only theme variants from its approved three-colour palettes."""

import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
DATA = ROOT / "clients" / "dcm" / "data"
PALETTE_FILE = DATA / "ptl_theme_palette_dcm_data.json"
VARIANT_FILE = DATA / "ptl_theme_variant_dcm_data.json"
SQL_FILE = DATA / "ptl_theme_variant_dcm_data.sql"
sys.path.insert(0, str(ROOT / "core" / "tools"))

import check_theme_variants as theme_tools  # noqa: E402


def adjusted(color, backgrounds, minimum, theme, mode, token, adjustments):
    return theme_tools.adjust_for_contrast(
        color, backgrounds, minimum, theme, mode, token, adjustments
    )


def make_variant(palette, mode, adjustments):
    theme_code = palette["theme_code"]
    mode_code = mode.upper()
    darkest, middle, brightest = sorted(
        palette["colors"], key=theme_tools.luminance
    )

    if mode == "light":
        page_bg = (
            brightest
            if theme_tools.luminance(brightest) >= 0.78
            else theme_tools.mix(brightest, "#ffffff", 0.90)
        )
        card_bg = theme_tools.mix(page_bg, "#ffffff", 0.16)
        soft_panel_bg = theme_tools.mix(page_bg, middle, 0.08)
        selected_bg = theme_tools.mix(page_bg, middle, 0.16)
        border = theme_tools.mix(page_bg, darkest, 0.20)
        header_bg = darkest
        text_seed = "#1c2328"
        secondary_seed = "#52616b"
        link_seed = middle
        status_success = "#16794a"
        status_warning = "#875900"
        status_error = "#b3261e"
        logo_plate = "NONE"
    else:
        page_bg = theme_tools.mix(darkest, "#000000", 0.84)
        card_bg = theme_tools.mix(page_bg, brightest, 0.10)
        soft_panel_bg = theme_tools.mix(card_bg, middle, 0.11)
        selected_bg = theme_tools.mix(card_bg, middle, 0.25)
        border = theme_tools.mix(card_bg, brightest, 0.30)
        header_bg = theme_tools.mix(darkest, "#000000", 0.60)
        text_seed = "#f4f6f7"
        secondary_seed = "#b8c4cc"
        link_seed = brightest
        status_success = "#5ad28c"
        status_warning = "#ffc857"
        status_error = "#ff8175"
        logo_plate = "WHITE"

    surfaces = (page_bg, card_bg, soft_panel_bg, selected_bg)
    text_main = adjusted(
        text_seed, surfaces, 4.5, theme_code, mode_code, "TEXT_MAIN", adjustments
    )
    text_secondary = adjusted(
        secondary_seed,
        surfaces,
        4.5,
        theme_code,
        mode_code,
        "TEXT_SECONDARY",
        adjustments,
    )
    link_active = adjusted(
        link_seed, surfaces, 4.5, theme_code, mode_code, "LINK_ACTIVE", adjustments
    )
    icon = adjusted(
        middle, (card_bg,), 3.0, theme_code, mode_code, "ICON", adjustments
    )
    chart_bar = adjusted(
        brightest, (card_bg,), 3.0, theme_code, mode_code, "CHART_BAR", adjustments
    )
    status_success = adjusted(
        status_success,
        (card_bg,),
        3.0,
        theme_code,
        mode_code,
        "STATUS_SUCCESS",
        adjustments,
    )
    status_warning = adjusted(
        status_warning,
        (card_bg,),
        3.0,
        theme_code,
        mode_code,
        "STATUS_WARNING",
        adjustments,
    )
    status_error = adjusted(
        status_error,
        (card_bg,),
        4.5,
        theme_code,
        mode_code,
        "STATUS_ERROR",
        adjustments,
    )

    primary_bg = middle
    logo_badge_bg = middle
    continue_bg = darkest if mode == "light" else middle
    values = {
        "HEADER_BG": header_bg,
        "HEADER_TEXT": theme_tools.best_text(header_bg),
        "LOGO_BADGE_BG": logo_badge_bg,
        "LOGO_BADGE_TEXT": theme_tools.best_text(logo_badge_bg),
        "BUTTON_PRIMARY_BG": primary_bg,
        "BUTTON_PRIMARY_TEXT": theme_tools.best_text(primary_bg),
        "BUTTON_SECONDARY_BG": card_bg,
        "BUTTON_SECONDARY_TEXT": text_main,
        "TEXT_MAIN": text_main,
        "TEXT_SECONDARY": text_secondary,
        "LINK_ACTIVE": link_active,
        "SELECTED_BG": selected_bg,
        "PAGE_BG": page_bg,
        "CARD_BG": card_bg,
        "SOFT_PANEL_BG": soft_panel_bg,
        "BORDER": border,
        "TABLE_HEADER_BG": soft_panel_bg,
        "MENU_BG": card_bg,
        "MENU_TEXT": text_main,
        "ICON": icon,
        "CHART_BAR": chart_bar,
        "CONTINUE_CARD_BG": continue_bg,
        "CONTINUE_CARD_TEXT": theme_tools.best_text(continue_bg),
        "STATUS_SUCCESS": status_success,
        "STATUS_WARNING": status_warning,
        "STATUS_ERROR": status_error,
    }

    return {
        "theme_code": theme_code,
        "theme_name": palette["theme_name"],
        "theme_origin_code": "CLIENT",
        "display_seq": palette["display_seq"],
        "mode_code": mode_code,
        "logo_plate_code": logo_plate,
        "focus_colors": ["#000000", "#ffffff"],
        "tokens": {token: values[token] for token in theme_tools.TOKEN_CODES},
    }


def main():
    palette_data = json.loads(PALETTE_FILE.read_text(encoding="utf-8"))
    existing_data = json.loads(VARIANT_FILE.read_text(encoding="utf-8"))
    existing_variants = existing_data["variants"]
    existing_adjustments = [
        adjustment
        for adjustment in existing_data.get("adjustments", [])
        if adjustment["theme"] in ("DCM", "STORMY_TEAL")
    ]
    preserved = {
        (variant["theme_code"], variant["mode_code"]): variant
        for variant in existing_variants
        if variant["theme_code"] == "DCM"
    }
    adjustments = list(existing_adjustments)

    for palette in palette_data["palettes"]:
        if palette["theme_code"] == "STORMY_TEAL":
            preserved.update({
                (variant["theme_code"], variant["mode_code"]): variant
                for variant in existing_variants
                if variant["theme_code"] == "STORMY_TEAL"
            })
            continue
        for mode in ("light", "dark"):
            variant = make_variant(palette, mode, adjustments)
            preserved[(variant["theme_code"], variant["mode_code"])] = variant

    variants = sorted(
        preserved.values(),
        key=lambda variant: (variant["display_seq"], variant["mode_code"]),
    )
    output = {
        "palettes": palette_data["palettes"],
        "variants": variants,
        "adjustments": adjustments,
    }
    VARIANT_FILE.write_text(
        json.dumps(output, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    SQL_FILE.write_text(
        theme_tools.render_seed_sql(variants),
        encoding="utf-8",
    )
    print(
        "Generated {} client-owned theme variants from {} palettes.".format(
            len(variants) - 2, len(palette_data["palettes"])
        )
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
