#!/usr/bin/env python3
"""Focused tests for generated theme reference SQL and the numbered upgrade."""

import pathlib
import sys
import unittest

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import c07
import theme_tokens
import upgrade_core
import sqlscan

ROOT = HERE.parent.parent.parent


class ThemeDataTests(unittest.TestCase):
    def test_five_seeded_themes_derive_and_pass_the_contrast_check(self):
        """module-v1 STEP 4 (D-147): 5 seeds x Light/Dark, every token present, every listed pair reaches its minimum."""
        variants, adjustments = theme_tokens.derive_all()
        self.assertEqual(10, len(variants))
        self.assertEqual({"MIDNIGHT_INDIGO", "MOCHA_MOUSSE", "CRIMSON_CHARCOAL", "NAVY_GOLD", "OLIVE_SAGE"},
                         {v["theme_code"] for v in variants})
        for v in variants:
            self.assertEqual([], theme_tokens.check_variant(v["theme_code"], v["mode"], v["tokens"]))
        self.assertTrue(adjustments)  # every colour change made for contrast is recorded

    def test_check_refuses_a_weak_pair(self):
        variants, _ = theme_tokens.derive_all()
        tokens = dict(variants[0]["tokens"])
        tokens["TEXT_MAIN"] = tokens["PAGE_BG"]
        self.assertTrue(theme_tokens.check_variant("X", "LIGHT", tokens))

    def test_upgrade_0008_is_insert_only_for_rows_and_never_deletes(self):
        text = (ROOT / "core" / "database" / "upgrade" / "0008_module_v1_themes.sql").read_text(encoding="utf-8")
        merges = [st.text for st in sqlscan.statements(text) if st.text.lstrip().startswith("merge into")]
        self.assertEqual(5 + 10 + 10, len(merges))
        for statement in merges:
            self.assertIn("when not matched then", statement)
            self.assertNotIn("when matched then", statement)
        self.assertNotIn("delete from", text.lower())
        self.assertIn("theme_origin_code = 'CORE'", text)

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
