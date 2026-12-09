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

    def test_code_after_upgrades_runs_after_the_numbered_scripts(self):
        """module-v1 STEP 2: the theme package and the portal UI body are plain source files run after the numbered
        scripts (manifest section "# after_upgrades"), not text composed into a numbered script."""
        args = upgrade_core.argparse.Namespace(connection=None, sqlcl=None, root=str(ROOT), extra_upgrade=None)
        runner = upgrade_core.Runner(args)
        rels = [script.rel for script in runner.scripts()]
        last_upgrade = max(i for i, rel in enumerate(rels) if rel.startswith("upgrade/"))
        for rel in ("packages/ptl_theme_pkg.pks", "packages/ptl_theme_pkg.pkb", "packages/ptl_portal_ui_pkg.pkb"):
            self.assertIn(rel, rels)
            self.assertGreater(rels.index(rel), last_upgrade, rel)
        self.assertEqual(1, rels.count("packages/ptl_portal_ui_pkg.pkb"))
        body = (ROOT / "core" / "database" / "packages" / "ptl_portal_ui_pkg.pkb").read_text(encoding="utf-8")
        self.assertNotIn("ptl_theme_switcher_menu_slot", body)
        self.assertIn("data-ptl-theme-open", body)

    def test_created_theme_tables_are_allowed_as_declared_additive_changes(self):
        additions = upgrade_core.created_tables(
            (ROOT / "core" / "database" / "upgrade" / "0004_theme_catalogue.sql").read_text(encoding="utf-8")
        )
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
