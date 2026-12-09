#!/usr/bin/env python3
"""Focused tests for generated theme reference SQL and the numbered upgrade."""

import copy
import json
import pathlib
import sys
import tempfile
import unittest

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import build_theme_upgrade
import c07
import check_theme_variants
import upgrade_core
import sqlscan

ROOT = HERE.parent.parent.parent


class ThemeDataTests(unittest.TestCase):
    def test_generic_and_client_variant_ownership(self):
        generic, _ = check_theme_variants.generate_variants()
        client_variants = []
        for variant in generic[:2]:
            client_variant = copy.deepcopy(variant)
            client_variant.update(
                theme_code="CLIENT_TEST",
                theme_name="Client test",
                theme_origin_code="CLIENT",
                display_seq=5,
            )
            client_variants.append(client_variant)
        with tempfile.TemporaryDirectory() as directory:
            data_file = pathlib.Path(directory) / "client_variants.json"
            data_file.write_text(json.dumps({"variants": client_variants, "adjustments": []}), encoding="utf-8")
            client_rows, _ = check_theme_variants.load_extra_variants(data_file)

        self.assertEqual(len(generic), 14)
        self.assertTrue(all(variant["theme_origin_code"] == "CORE" for variant in generic))
        self.assertEqual(len(client_rows), 2)
        self.assertTrue(all(variant["theme_origin_code"] == "CLIENT" for variant in client_rows))
        self.assertEqual(len(generic) + len(client_rows), 16)

    def test_generated_reference_rows_are_insert_only(self):
        variants, _ = check_theme_variants.generate_variants()
        statements = sqlscan.statements(check_theme_variants.render_seed_sql(variants))
        merges = [statement.text for statement in statements if statement.text.lstrip().startswith("merge into")]

        self.assertEqual(
            len(merges),
            len(variants) // 2 + len(variants) + len(variants) * len(check_theme_variants.TOKEN_CODES),
        )
        for statement in merges:
            self.assertIn("when not matched then", statement)
            self.assertNotIn("when matched then", statement)
            self.assertNotIn("delete", statement)
            self.assertNotIn("update", statement)

    def test_theme_upgrade_is_current_and_switch_is_off(self):
        upgrade = build_theme_upgrade.build()
        api_upgrade = build_theme_upgrade.build_api()
        header_fix = build_theme_upgrade.build_header_fix()
        availability = build_theme_upgrade.build_availability()
        checked_in = build_theme_upgrade.OUTPUT.read_text(encoding="utf-8")
        checked_in_api = build_theme_upgrade.API_OUTPUT.read_text(encoding="utf-8")
        checked_in_header_fix = build_theme_upgrade.HEADER_FIX_OUTPUT.read_text(encoding="utf-8")
        checked_in_availability = build_theme_upgrade.AVAILABILITY_OUTPUT.read_text(encoding="utf-8")
        theme_processes = (ROOT / "core" / "apex" / "ptl-master" / "shared-components" / "app-processes.apx").read_text(
            encoding="utf-8"
        )
        feature_data = (ROOT / "core" / "database" / "upgrade_sources" / "ptl_feature_data.sql").read_text(
            encoding="utf-8"
        )
        portal_ui_source = (ROOT / "core" / "database" / "packages" / "ptl_portal_ui_pkg.pkb").read_text(
            encoding="utf-8"
        )

        self.assertEqual(upgrade, checked_in)
        self.assertEqual(api_upgrade, checked_in_api)
        self.assertEqual(header_fix, checked_in_header_fix)
        self.assertEqual(availability, checked_in_availability)
        self.assertIn("'N' as is_enabled", feature_data)
        self.assertIn("'ORIGINAL_WIREFRAME' as param_value", upgrade)
        self.assertIn("create or replace package ptl_theme_pkg", api_upgrade)
        self.assertIn("create or replace package body ptl_theme_pkg", api_upgrade)
        self.assertIn("ptl_portal_pkg.serve_theme_css;", theme_processes)
        self.assertIn("data-ptl-theme-open", api_upgrade)
        self.assertIn("ptl-theme-swatch--", api_upgrade)
        self.assertIn("Cache-Control: no-cache", header_fix)
        self.assertNotIn("Cache-Control: no-store", header_fix)
        self.assertNotIn("no-store, no-cache, must-revalidate", header_fix)
        self.assertNotIn("ptl_theme_pkg", portal_ui_source)
        self.assertNotIn("ptl_theme_switcher_menu_slot", api_upgrade)
        self.assertLess(
            api_upgrade.index("end ptl_theme_pkg;"),
            api_upgrade.index("create or replace package body ptl_portal_ui_pkg"),
        )
        self.assertIn("-- adds-rows: ptl_config_param, ptl_feature, ptl_theme, ptl_theme_variant, ptl_theme_variant_token",
                      upgrade)

    def test_theme_availability_upgrade_is_additive_and_filters_all_outputs(self):
        script = build_theme_upgrade.build_availability()
        statements = sqlscan.statements(script)
        package_body = (ROOT / "core" / "database" / "upgrade_sources" / "v1_0_6" / "ptl_theme_pkg.pkb").read_text(
            encoding="utf-8"
        )
        config_merge = statements[0].text.lower()

        self.assertIn("when not matched then", config_merge)
        self.assertNotIn("when matched then", config_merge)
        self.assertNotIn("create or replace package ptl_theme_pkg", script.lower())
        self.assertIn("'THEME_ALLOWED_CODES'", script)
        self.assertIn("if not is_theme_allowed(p_theme_code)", package_body)
        self.assertEqual(package_body.count("if is_theme_allowed(theme_row.theme_code) then"), 2)
        self.assertIn("p_theme_code := ptl_config_pkg.get_text(p_param_code => co_param_default_theme);", package_body)

    def test_created_theme_tables_are_allowed_as_declared_additive_changes(self):
        additions = upgrade_core.created_tables(build_theme_upgrade.OUTPUT.read_text(encoding="utf-8"))
        self.assertIn("PTL_FEATURE", additions)
        self.assertIn("PTL_USER_THEME_PREF", additions)

        before = ({"PTL_APP": (1, 10)}, {"PTL_APP": {"1": "10"}})
        after = (
            {"PTL_APP": (1, 10), "PTL_THEME": (7, 70)},
            {"PTL_APP": {"1": "10"}, "PTL_THEME": {str(i): str(i) for i in range(1, 8)}},
        )
        problems, notes = c07.compare(before, after, allow_new_tables=additions)
        self.assertEqual([], problems)
        self.assertIn("PTL_THEME: new table created by the upgrade", notes)

        problems, _ = c07.compare(before, after)
        self.assertIn("PTL_THEME: table is new", problems)

    def test_theme_save_callbacks_use_accepted_cache_header(self):
        for app in ("ptl-master", "ptl-portal", "ptl-starter"):
            source = (ROOT / "core" / "apex" / app / "shared-components" / "app-processes.apx").read_text(
                encoding="utf-8"
            )
            self.assertIn("Cache-Control: no-cache", source)
            self.assertNotIn("Cache-Control: no-store", source)


if __name__ == "__main__":
    unittest.main()
