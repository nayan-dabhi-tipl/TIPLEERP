# module-v1 - test results

## STEP 4 - themes (2026-12-09, tester: Claude Code, automated)

| Test | Result |
|---|---|
| `core/tools/theme_tokens.py derive` - 5 seeds x Light/Dark, 35 pairs each (text 4.5:1, focus ring / icons / bars 3:1) | PASS, 30 adjustments (below) |
| `core/tools/theme_tokens.py check --db` - every active variant in DEV | PASS: 14 variants, 0 problems |
| `core/tools/test/test_theme_data.py` (derive, weak pair refused, 0008 insert-only, packages after upgrades) | PASS 6/6 |
| `core/tools/upgrade_core.py` (0008, `ptl_theme_pkg`, later `ptl_portal_ui_pkg`) with C-06 lint and C-07 snapshot | PASS, client data unchanged, 0 invalid objects |
| `clients/dcm/migration/themes_module_v1.sql` run twice | PASS: first run 11 client themes deleted, allow-list set, 2+2 status rows; second run 0 rows |
| C-09 `check_core_clean.sh` | CLEAN |
| `test_sync_apps.py`, `selftest_c01_c06.py`, `test_new_app.py`, `sync_apps.py --check` | PASS |
| `tools/test/check_theme_coverage.js` - switcher (menu entry opens it, applies at once without reload, saved, next load right with no script), 14 variants x (coverage page + portal): no Universal Theme default colour, axe 0, screenshots | PASS (93 checks); screenshots in `~/.cache/ptl-test/theme-coverage/` |
| `tools/test/check_demo.js` (5 access groups) after all imports | PASS (SUMMARY all PASS), counts unchanged |

Defects found by the coverage check and fixed in the step: the "Theme" entry of the application user menu never opened
the switcher (the APEX navigation bar drops user-defined attributes; the entry now links to `#ptl-theme`); simple
coloured buttons kept the Iris border colour; report and Interactive Report column headings used the link colour on the
table-header colour (below 4.5:1); the portal "Continue" chip darkened the hero colour (below 4.5:1 with dark hero text);
the portal showed an empty unnamed menu link for an application without menus (`ptl_portal_ui_pkg`).
Known and excluded in the check only: axe `aria-required-children` on the Interactive Grid grid view (`.a-IG-gridView`),
an APEX 26.1 widget defect unrelated to colours.

### Contrast adjustments of the five new themes (recorded by `theme_tokens.py derive`)

| Theme | Mode | Token | Change | Ratio |
|---|---|---|---|---|
| MIDNIGHT_INDIGO | LIGHT | LINK_ACTIVE | #6366f1 -> #5558f0 | (3.99 -> 4.65 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| MIDNIGHT_INDIGO | LIGHT | LINK_ACTIVE | #5558f0 -> #5053f0 | (4.48 -> 4.72 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| MIDNIGHT_INDIGO | LIGHT | STATUS_SUCCESS | #1f8a4c -> #1c7e45 | (3.91 -> 4.56 against CARD_BG/PAGE_BG, needs 4.5) |
| MIDNIGHT_INDIGO | LIGHT | STATUS_WARNING | #b06a00 -> #9c5e00 | (3.83 -> 4.68 against CARD_BG/PAGE_BG, needs 4.5) |
| MIDNIGHT_INDIGO | DARK | LINK_ACTIVE | #6366f1 -> #7678f3 | (3.75 -> 4.58 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| MIDNIGHT_INDIGO | DARK | LINK_ACTIVE | #7678f3 -> #8486f4 | (3.91 -> 4.56 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| MIDNIGHT_INDIGO | DARK | BUTTON_PRIMARY_BG | #6366f1 -> #686bf1 | (4.34 -> 4.59 against BUTTON_PRIMARY_TEXT, needs 4.5) |
| MOCHA_MOUSSE | LIGHT | LINK_ACTIVE | #a47864 -> #8d6553 | (3.44 -> 4.55 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| MOCHA_MOUSSE | LIGHT | LINK_ACTIVE | #8d6553 -> #8a6351 | (4.47 -> 4.62 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| MOCHA_MOUSSE | LIGHT | STATUS_SUCCESS | #1f8a4c -> #1c7e45 | (3.91 -> 4.55 against CARD_BG/PAGE_BG, needs 4.5) |
| MOCHA_MOUSSE | LIGHT | STATUS_WARNING | #b06a00 -> #9c5e00 | (3.82 -> 4.67 against CARD_BG/PAGE_BG, needs 4.5) |
| MOCHA_MOUSSE | DARK | LINK_ACTIVE | #a47864 -> #ac8371 | (4.03 -> 4.61 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| MOCHA_MOUSSE | DARK | LINK_ACTIVE | #ac8371 -> #b59181 | (3.91 -> 4.60 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| CRIMSON_CHARCOAL | LIGHT | STATUS_SUCCESS | #1f8a4c -> #1c7e45 | (3.98 -> 4.64 against CARD_BG/PAGE_BG, needs 4.5) |
| CRIMSON_CHARCOAL | LIGHT | STATUS_WARNING | #b06a00 -> #a16100 | (3.90 -> 4.52 against CARD_BG/PAGE_BG, needs 4.5) |
| CRIMSON_CHARCOAL | DARK | LINK_ACTIVE | #be123c -> #ee4d74 | (2.54 -> 4.53 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| CRIMSON_CHARCOAL | DARK | LINK_ACTIVE | #ee4d74 -> #f06486 | (3.99 -> 4.61 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| CRIMSON_CHARCOAL | DARK | ICON | #be123c -> #cc1340 | (2.75 -> 3.08 against CARD_BG, needs 3.0) |
| NAVY_GOLD | LIGHT | LINK_ACTIVE | #ca8a04 -> #986803 | (2.81 -> 4.65 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| NAVY_GOLD | LIGHT | LINK_ACTIVE | #986803 -> #936503 | (4.33 -> 4.56 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| NAVY_GOLD | LIGHT | ICON | #ca8a04 -> #c58704 | (2.94 -> 3.07 against CARD_BG, needs 3.0) |
| NAVY_GOLD | LIGHT | STATUS_SUCCESS | #1f8a4c -> #1d8247 | (4.18 -> 4.63 against CARD_BG/PAGE_BG, needs 4.5) |
| NAVY_GOLD | LIGHT | STATUS_WARNING | #b06a00 -> #a66400 | (4.09 -> 4.52 against CARD_BG/PAGE_BG, needs 4.5) |
| OLIVE_SAGE | LIGHT | LINK_ACTIVE | #6b7f3a -> #657837 | (4.11 -> 4.51 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| OLIVE_SAGE | LIGHT | LINK_ACTIVE | #657837 -> #5f7134 | (4.24 -> 4.67 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| OLIVE_SAGE | LIGHT | STATUS_SUCCESS | #1f8a4c -> #1c7e45 | (4.04 -> 4.71 against CARD_BG/PAGE_BG, needs 4.5) |
| OLIVE_SAGE | LIGHT | STATUS_WARNING | #b06a00 -> #a16100 | (3.95 -> 4.59 against CARD_BG/PAGE_BG, needs 4.5) |
| OLIVE_SAGE | DARK | LINK_ACTIVE | #6b7f3a -> #839b47 | (3.25 -> 4.64 against PAGE_BG/CARD_BG/SOFT_PANEL_BG, needs 4.5) |
| OLIVE_SAGE | DARK | LINK_ACTIVE | #839b47 -> #8fa94d | (3.91 -> 4.61 against PAGE_BG/CARD_BG/SOFT_PANEL_BG/SELECTED_BG, needs 4.5) |
| OLIVE_SAGE | DARK | BUTTON_PRIMARY_BG | #6b7f3a -> #71863d | (4.12 -> 4.52 against BUTTON_PRIMARY_TEXT, needs 4.5) |

Also corrected for 4.5:1 as text: DCM Light STATUS_SUCCESS #1f8a4c -> #1c7e45, STATUS_WARNING #b86e00 -> #9e5f00 (client
migration); Original wireframe Light STATUS_SUCCESS -> #1c7e45, STATUS_WARNING -> #9e5f00, STATUS_ERROR #cd4b36 -> #bf4330
(upgrade 0008).
