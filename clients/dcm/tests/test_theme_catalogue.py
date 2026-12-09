#!/usr/bin/env python3
"""Focused tests for the DCM theme catalogue and its preference migration."""

import json
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "core" / "tools"))

import check_theme_variants


class DcmThemeCatalogueTests(unittest.TestCase):
    def test_requested_client_themes_are_configured(self):
        data_file = ROOT / "clients" / "dcm" / "data" / "ptl_theme_variant_dcm_data.json"
        variants, _ = check_theme_variants.load_extra_variants(data_file)
        theme_codes = {variant["theme_code"] for variant in variants}
        palette_data = json.loads(
            (ROOT / "clients" / "dcm" / "data" / "ptl_theme_palette_dcm_data.json").read_text(
                encoding="utf-8"
            )
        )
        palette_codes = {palette["theme_code"] for palette in palette_data["palettes"]}
        stormy_variants = {
            variant["mode_code"]: variant
            for variant in variants
            if variant["theme_code"] == "STORMY_TEAL"
        }
        config = (ROOT / "clients" / "dcm" / "data" / "ptl_config_param_dcm_data.sql").read_text(
            encoding="utf-8"
        )
        seed_sql = (ROOT / "clients" / "dcm" / "data" / "ptl_theme_variant_dcm_data.sql").read_text(
            encoding="utf-8"
        )
        allowlist = (
            "DCM,ORIGINAL_WIREFRAME,STORMY_TEAL,IVORY_EMBER,POP_SPECTRUM,"
            "PEACH_INDIGO,DESERT_SLATE,CORAL_CURRENT,PACIFIC_EMBER,INDIGO_AMBER,"
            "BUBBLEGUM_AQUA,DUSK_APRICOT,PARCHMENT_CORAL"
        )

        self.assertEqual(len(palette_data["palettes"]), 11)
        self.assertEqual(theme_codes, {"DCM", *palette_codes})
        self.assertEqual(len(variants), 24)
        self.assertEqual(set(stormy_variants), {"LIGHT", "DARK"})
        self.assertEqual(stormy_variants["LIGHT"]["tokens"]["HEADER_BG"], "#006d77")
        self.assertEqual(stormy_variants["LIGHT"]["tokens"]["BUTTON_PRIMARY_BG"], "#83c5be")
        self.assertEqual(stormy_variants["LIGHT"]["tokens"]["PAGE_BG"], "#edf6f9")
        self.assertIn(allowlist[:100], config)
        self.assertIn(allowlist[100:], config)
        self.assertNotIn("when matched then", seed_sql.lower())
        self.assertNotIn("delete", seed_sql.lower())
        for theme_code in {"DCM", *palette_codes}:
            self.assertIn(f"'{theme_code}'", seed_sql)
        self.assertNotIn("'FOREST'", seed_sql)

    def test_catalogue_expansion_migration_only_replaces_the_previous_default(self):
        migration = (
            ROOT / "clients" / "dcm" / "migration" / "expand_theme_catalogue.sql"
        ).read_text(encoding="utf-8").lower()

        self.assertIn("param_value = 'dcm,original_wireframe,stormy_teal,ivory_ember", migration)
        self.assertIn("and param_value = 'dcm,original_wireframe,stormy_teal'", migration)

    def test_retired_theme_preference_migration_preserves_mode(self):
        migration = (
            ROOT / "clients" / "dcm" / "migration" / "migrate_retired_theme_preferences.sql"
        ).read_text(encoding="utf-8").lower()

        self.assertIn("set up.theme_code = 'dcm'", migration)
        self.assertIn("'forest'", migration)
        self.assertIn("'high_contrast'", migration)
        self.assertNotIn("up.mode_code", migration)
        self.assertNotIn("delete", migration)


if __name__ == "__main__":
    unittest.main()
