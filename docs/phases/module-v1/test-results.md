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

## STEP 6 - full regression (2026-12-09, tester: Claude Code, automated)

### Clean-up of the run stopped at 17:45

| Item | Result |
|---|---|
| Review of the WIP commit 1c3af95 | C-08 check (`check_c08_hooks.sql`, `check_c08.sh`), `check_core.sh` running C-08, change request and phase plan text kept; `check_lighthouse.js --console` kept, its hard-coded theme-preference delete moved into `lib/users.js removeAll`; the `demo` step of suite R removed (it cannot pass inside the fixture window, D-136/D-153); checklist steps for the customizer and the cleanup reworded (the console never deletes, ZZ rows stay until Claude Code removes them) |
| Leftovers | 4 users `ZZT45_*` with 4 role rows removed through `users.removeAll('T45')`; a stale password file shredded; an empty `/tmp/ptl-lh-*` folder removed; `counts.sh compare suite-mv1-final`: no difference |
| Demo check before the regression | `check_demo.js` SUMMARY all PASS, counts `mv1-s6-demo`: no difference |
| Safe point | tag `before-mv1-s6-window`, backup `~/dcm-backups/20261209-191801` (manifest SHA-256 OK, 17 application exports, repository bundle verified) |

### Suite R

Run inside the sample fixture window (D-136), opened and closed by the new `tools/test/fixture_window.sh` (D-153):
samples active, DEMO-FIN 1138 and DEMO-INV 1139 imported, the 13 DCM applications inactive; after the window the
exact recorded applications are active again and 1138/1139 are removed.

| Run | Result |
|---|---|
| `mv1-s6` (`--keep-going --with-proof --with-lighthouse`) | 24 of 27 steps PASS; FAIL `upgrade_proof`, `smoke`, `landing_fit` (causes and fixes below) |
| `mv1-s6b` (same options, after the fixes), 66 min | **SUITE R PASS: 28 of 28 steps** (gate self-test, database tests of phases 01, 02, 03, 03b and module-v1, `check_core` C-01 to C-09, upgrade proof 16 checks, upgrade core, smoke 60 PASS, access, starter, landing fit, landing axe, meta, login, login error, identity, css defaults, lighthouse, admin console with `--crud`, theme coverage, new app, sync apps, sync check, docs links, rename, counts) |

Failures of `mv1-s6` and what was done (D-154):

| Step | Cause | Fix |
|---|---|---|
| `upgrade_proof` | C-07 snapshot found `ptl_change_log` and `ptl_hook` empty (new tables of 0009); the proof requires a row in every client table | the proof setup inserts a disabled test hook and one change-log row, the cleanup removes them; the proof now requires at least 13 client tables and none empty |
| `smoke` | 31 tiles instead of 30 (the Admin Console tile, STEP 5); band heights of the project lead's STEP 1 layout; axe `color-contrast` 2.49:1 on the nested side navigation of DEMO-FIN/DEMO-INV | tile count excludes the console tile and a new check asserts the tile exactly for administrators; heights updated to the STEP 1 layout; **real defect** fixed in `ptl-ut.css` (nested tree-navigation list uses the navigation tokens), rebuilt, synced and imported into the 4 core, 13 DCM and 2 sample applications; `probe_contrast.js --variants`: 0 contrast nodes in all 14 variants |
| `landing_fit` | top band 192 px (STEP 1 layout); "stacked equals baseline" failed for PRIYA and AMIT because the test opened Coming soon links, which are not recorded as visits | band limit 192; Coming soon links skipped by the fit and axe checks |
| `check_core` C-04 (stopped run) | an application export failed silently, the snapshot lacked dcm-ilms | an export must add a folder, retried once, then the check fails loudly |

Also found and guarded: the sample `ptl-app.json` files record ids 1110 and 1112, which now hold DCM-IDEA and
DCM-CMIS; `tools/apex_import.sh` now refuses an import when the target id holds another alias (3 new cases in
`test_apex_import_validation.sh`, all PASS). The `fixture_window.sh close` count check compared a space-padded value
(reported "13 of 13 ... FAIL" although all were active); the query output is now trimmed and close was rerun: window
closed, 13 client applications active, 1138 and 1139 removed.

### Lighthouse (`mv1-s6b`, `check_lighthouse.js --console`)

35 PASS, 0 FAIL: Accessibility 100 and Best Practices 100 on sign-in, landing, DEMO-FIN, DEMO-INV and the console
pages home, applications, theme customizer and users, desktop and mobile. SEO 54 (not judged, D-058: `is-crawlable`
noindex and `meta-description`). Performance 88 (landing, desktop) to 100; FCP 0.7 to 1.1 s; CLS 0 to 0.001.

### Demo state after the window

| Test | Result |
|---|---|
| `fixture_window.sh status` | window closed; 13 client applications active, 0 sample applications; ids 1138 and 1139 free |
| `check_demo.js` (5 access groups, Admin Console tile exactly for administrators) under counts snapshot `mv1-s6-final-demo` | SUMMARY all PASS (52 PASS, 0 FAIL); compare: no difference |
| Leftovers | 0 `ZZ` users, 0 `ZZ` theme preferences, 0 invalid `PTL` objects, no password file, no temporary Lighthouse folder |

## module-v2 PART E - full regression (2026-12-10, tester: Claude Code, automated)

Safe point: tag `before-mv2-e-window` (522bf5d); backups `~/dcm-backups/20261210-072033` (before PART D) and
`~/dcm-backups/20261210-104943` (before the PART E package fix).

### Database and browser tests of module-v2 (before the regression)

| Test | Result |
|---|---|
| `module_v2_hook_tests.sql` HK-01..HK-14 | all PASS |
| `module_v2_theme_tests.sql` DP-01..DP-14 | all PASS |
| `module_v2_menu_tests.sql` MS-01..MS-12 | all PASS |
| `check_menu_shell.js` full, MN-01..MN-12 | all PASS: 99 combinations (9 themes Light, + Dark of Advance and Liquid Glass, x 3 positions x 3 styles), axe 0, no JS error |

### Suite R

Inside the sample fixture window (`fixture_window.sh open` / `close`, D-153).

| Run | Result |
|---|---|
| `mv2-e` (`--keep-going --with-proof --with-lighthouse`), 71 min | 28 of 31 steps PASS; FAIL `check_core`, `access`, `theme_coverage` (below) |
| `mv2-e2` (`--keep-going --only` the failed steps plus `smoke`, `starter`, `module_v2_menu_tests`, `counts`), 35 min | **SUITE R PASS, 7 of 7**: check_core C-01..C-09, smoke 60 PASS, access 174 PASS, starter, theme coverage 117 PASS (18 variants), menu tests, counts |

Steps of `mv2-e` that passed and were not rerun (nothing they test changed): gate self-test, database tests of phases 01, 02,
03, 03b, module-v1 and module-v2 (hooks, themes, menu), upgrade proof, upgrade core, landing fit, landing axe, meta, login,
login error, identity, css defaults, lighthouse, admin console, new app, sync apps, sync check, docs links, rename, counts.

| Step | Cause | Fix |
|---|---|---|
| `check_core` C-05 | the PART B tables were missing from two lists: `ptl_design_profile` and `ptl_design_token` (class R) from `co_core_tables` of `uninstall_core.sql`, and `ptl_theme_design_token` (class K) from `snapshot_client_data.sql` | both lists completed (`ptl_theme_design_token` and the new `ptl_theme.design_profile_code` column compared for CLIENT themes only, as the other theme tables); `check_registry.py` now also reads a constant split into `'...' \|\| '...'` literals (120-character rule); a copy with one table removed still fails |
| `access` part 4 | the test still expected CR-03 "not built" (landing on home); PART D enabled deep linking (D-158) | the check now requires the **requested page** after sign-in, and a new check requires that a user without access to the application is refused (PASS for DEMO-FIN and DEMO-INV both ways); CR-03 marked built, with its deviation (refusal instead of home) |
| `theme_coverage` | its new ZZTC user had no menu preference, so the first-visit menu dialog (modal) opened and blocked the user menu | the test user gets a saved menu choice, like `shoot_premium.js` and `check_app_shell.js` (the dialog itself is tested by `check_menu_shell.js`). The rerun then found a **real defect**, see below |

**Defect found and fixed (DEF-mv2-01):** for an application without any menu (here `PTL-STARTER`), `ptl_user_menu_v` returns one
row with every category and menu column null (the nested paths of `json_table` work as outer joins). `ptl_shell_ui_pkg` wrote
an empty link (axe `link-name` on the theme coverage page in all 18 variants), `has_app_menu` said Y, and the older
`ptl_shell_pkg.render_app_home` wrote an empty card instead of "no menus". Fix: every menu read in both packages skips rows
without a menu code; applied by `upgrade_core.py` (0 invalid objects, client data of 21 K/L tables unchanged).

### Lighthouse (`mv2-e`)

35 PASS, 0 FAIL: Accessibility 100 and Best Practices 100 on sign-in, landing, DEMO-FIN, DEMO-INV and the console pages,
desktop and mobile. SEO 63 with only `is-crawlable` failing (D-058); applications 50 (not judged). Performance 84 to 100.

### Clean-up of the sessions stopped at about 12:55

The project lead stopped three parallel runner sessions and their `check_menu_shell.js --quick` run (the last log, 12:52,
ended with `ORA-20201: Portal user ZZMN_1 not found`: two runs used the same temporary user). The session that finished
PART E checked first that no other runner session was left, then:

| Item | Result |
|---|---|
| Leftover `ZZMN_1` (created 12:54 by the stopped quick run) | removed with its rows: 26 activity log, 1 user preference, 1 theme preference, 2 user roles, 1 user |
| Other leftovers | 0 `ZZ` users, theme preferences, roles and applications; 0 invalid `PTL` objects; password file `pw_menu` shredded |
| Counts compare with `mv2-e-menu` (12:35, identical to `mv2-e-mn` 12:53) | no difference |
| `fixture_window.sh status` | window closed; 13 client applications active, 0 sample applications; ids 1138 and 1139 free |

Suite R was not rerun: `mv2-e2` (7 of 7) is the result after the fix of DEF-mv2-01, and nothing it tests changed since.

### Demo state after the window

| Check | Result |
|---|---|
| `check_demo.js` (5 access groups, Admin Console tile exactly for administrators) under counts snapshot `mv2-e-clean-demo` | SUMMARY all PASS (52 PASS, 0 FAIL); compare: no difference |
| `check_menu_shell.js` full, under counts snapshot `mv2-e-menu-full` | SUMMARY all PASS (16 PASS, 0 FAIL): MN-01..MN-12, MN-12 = 99 combinations of 11 theme variants (9 themes Light, Advance and Liquid Glass Dark) x 3 positions x 3 styles, axe 0, no JS error, temporary copy removed; compare: no difference |

### Screenshots (`shoot_premium.js`, in [premium-themes/](premium-themes/))

Every run inside its own counts snapshot (`mv2-e-shot-premium`, `-phone`, `-classic`, `-liquid`): compare no difference
each time.

| Set | Result |
|---|---|
| `--set premium` | 28 `advance-*` shots, then a navigation timeout (30 s) during Liquid Glass Light; Liquid Glass Dark complete, temporary rows removed |
| `--set premium --themes LIQUID_GLASS` (rerun) | all OK: 28 `liquid-*` shots (Dark and Light, 1366 and 1920, 7 pages each) |
| `--set phone` | all OK: 9 `phone-<theme>-dark-landing-390` shots, one per theme |
| `--set classic` | all OK: 9 `classic-*` shots (DCM Light/Dark, Midnight Indigo Light: landing, application home, coverage page) |

**DCM unchanged** (`compare_shots.py premium-themes/classic-before premium-themes`): **3 SAME, 6 DIFF; the strict
comparison does not pass, and each difference has been explained:**

| Pair | Result | Cause |
|---|---|---|
| `*-report-1366` (3) | SAME | - |
| `*-landing-1366` (3) | DIFF, about 1,840 pixels in one text strip (x 320-530, y 79-90) | "Good afternoon" is longer than "Good morning" of the baseline; the role line next to the greeting moves right. The mask covers only the greeting. Colours, cards and layout identical (checked by eye on enlarged crops) |
| `*-app-home-1366` (3) | DIFF, whole page below the top 18 rows | the baseline `classic-before` was taken in PART B, **before PART D**: it shows the Universal Theme side navigation; now the PART D application menu (default TOP) replaces it (D-158, intended). Header, colours, cards and fonts are unchanged |

The baseline was not replaced. A new classic baseline taken after PART D is needed before the next theme change can be
proved pixel-identical (open item).

### Backup

`bash tools/backup/backup_all.sh ptl` -> `~/dcm-backups/20261210-140059` (`LATEST`): `MANIFEST.sha256` 842 lines,
`sha256sum -c` OK; 157 DDL files, 31 data files with `row_counts.csv`, APEXlang export of 17 applications (1100-1103,
1110-1122), `repo.bundle`; taken with no other session running and 0 `ZZ` rows. The `ORA-` strings in `ddl.log` and
`data.log` are table contents and code comments (old `ptl_error_log` and `ptl_install_version` rows), as in the earlier backups.

## module-v2b - sign-in layouts and logos (2026-12-11, tester: Claude Code, automated)

Resumed after the stopped session of 2026-12-10 (VS Code froze). Safe point: tag `before-module-v2b`, backup
`~/dcm-backups/20261210-151222`. The sample applications 1138/1139 stay removed (project lead); the sample fixture window
was not opened. Every browser check ran inside its own counts snapshot; every compare: **no difference**.

### Imports of the DCM applications (starter 1.3.0, assets 1.7.0)

| Item | Result |
|---|---|
| `sync_apps.py --check`, 13 DCM sources | all in step with starter 1.3.0; no subscribed component needs a refresh |
| Already imported before the stop | 1100-1103, 1120 DCM-CMA |
| Imported one at a time (`apex_import.sh`) | 1110, 1111, 1112, 1113, 1114, 1115, 1116, 1117, 1118, 1119, 1121, 1122: dictionary starter 1.3.0 after each |
| `check_demo.js --quick` after each import | 12 x 13 PASS, 0 FAIL; nothing undone |
| Counts `mv2b-imports` | no difference; 0 `ZZ` users, 0 invalid objects, no new error-log row |

### Browser checks

| Check | Result |
|---|---|
| `check_logos.js` | first run 17 PASS, 1 FAIL (in-app search: the modal first-visit menu dialog held the focus because the temporary user had no saved menu choice; test fixed like `check_theme_coverage.js`); rerun **18 PASS, 0 FAIL** |
| `check_signin_layouts.js` (full: 5 layouts x every theme and mode x desktop and phone, HERO and SIDE_PANEL with a picture) | **972 PASS, 0 FAIL**; parameters and slot restored |
| `check_demo.js` (full) | **SUMMARY all PASS** (52 PASS) |
| `check_theme_coverage.js` | **SUMMARY all PASS** (117 PASS, 18 variants) |
| `check_lighthouse.js --console` | 30 PASS, 1 FAIL (below) |

Lighthouse: Accessibility 100 and Best Practices 100 on sign-in, landing and the console screens home, applications,
theme customizer and users, desktop and mobile; SEO 63 with only `is-crawlable` on the public pages (D-058).
Performance: sign-in 99/100, landing 100/100, console 55 to 100 (the two 55 scores have a first paint of about 19 s, the same
pages score 97/100 in the other form factor; network outliers during the intermittent DNS failures of this day).
**FAIL "a business application of the user is imported"**: the check copies the sample user RAHUL, whose roles grant only
DEMO-FIN and DEMO-INV, which are not installed outside the fixture window. Not a product defect; no business application was
scored in this run (in `mv2-e` DEMO-FIN and DEMO-INV scored 100/100).

Screenshots: `~/ptl-screenshots/module-v2b/` (outside the repository): 44 from the logo and sign-in checks, 36 from theme coverage.

### Suite R (once, without the sample fixture window)

The project lead kept the sample applications 1138/1139 removed, so the fixture window (D-136, D-153) was **not opened**
and suite R ran once on the demo state: `mv2b` (`--keep-going --with-proof`, 73 min), then only the steps whose failure
was not caused by the missing sample fixture were repeated (`mv2b2`, `mv2b3`, `mv2b4`, `mv2b5`).

| Step | `mv2b` | Cause | Final |
|---|---|---|---|
| gate self-test, module_v2 hook and menu tests, upgrade core, smoke, starter, login, admin console, theme coverage, new app, sync apps, sync check, docs links, rename, counts | PASS | - | PASS |
| module_v1_admin_tests, module_v2_theme_tests | FAIL | ORA-17868 (intermittent DNS failure of the local resolver: no connection, nothing ran) | PASS in `mv2b2` |
| check_core | FAIL C-09 | module-v2b added the neutral scrim `#000000b8` (minified `ptl-login.css`) and the SVG namespace and `example.org` URIs of the SVG upload tests | allow-list entries with reasons; PASS in `mv2b2` (C-01..C-09) |
| upgrade_proof | FAIL | the setup counted every `ptl_user_pref` row (demo users now hold 3 saved menu choices); then the client tables `ptl_app_logo` and the CLIENT rows of `ptl_theme_design_token` were empty in DEV | setup counts only its own user and fills both tables with invisible test rows (logo of an inactive application, a temporary inactive CLIENT theme), cleanup removes them; PASS in `mv2b4`, client data (C-07 strict) and counts equal |
| module_v2b_brand_tests (added to suite R) | - | - | PASS in `mv2b5` (BR-01..BR-20) |
| access | FAIL | 80 PASS; the 8 FAILs are the deep link and Recent pages parts, which open FIN of the sample users | **not proved** (needs the sample fixture) |
| phase_01, phase_02, phase_03, phase_03b database tests | FAIL | `ORA-20201 Portal user PRIYA/RAHUL not found or inactive`, `ORA-01403`: the sample users are inactive outside the window | **not proved** (needs the sample fixture) |
| landing_fit, landing_axe, identity | FAIL | copies of the sample users see no FIN menus/panels | **not proved** (needs the sample fixture) |
| meta, css_defaults, login_error | FAIL | they open DEMO-FIN / DEMO-INV, which are not installed; login_error PASSES for PTL-MASTER and PTL-PORTAL | **not proved** (needs the sample fixture) |

**Result: suite R is not complete.** 20 of 31 steps pass (with the fixes above). 11 steps cannot be proved without the sample
fixture; none of them showed a product error, and the parts that need no sample data pass. Their last full PASS is `mv2-e2` / `mv2-e`
(2026-12-10, core 1.4.0); module-v2b did not change the code they test except the sign-in page (proved by `login`,
`check_signin_layouts.js` and Lighthouse) and the logos (proved by `check_logos.js`). Open item: the ZZ fixture of
module-v2 PART C3, or one fixture window approved by the project lead.

### Backup and final state (module-v2b)

`bash tools/backup/backup_all.sh ptl` -> `~/dcm-backups/20261211-163323`: `MANIFEST.sha256` 854 lines, `sha256sum -c` OK,
APEXlang export of 17 applications (1100-1103, 1110-1122). Final state: 0 `ZZ` users, themes, roles and objects; 0 invalid
objects; no error-log row on 2026-12-11; fixture window closed, 13 client and 0 sample applications active, ids 1138 and
1139 free.

## Open items

- ~~Hook points are not called by the core flows (D-152)~~: done in module-v2 PART C1 (HK-01..HK-14 PASS).
- NOTIFICATIONS is a reserved feature switch; the bell is a placeholder (module-v2 PART C4, D-159: stays so).
- ~~MENU_CUSTOMIZE_DIALOG hides only the portal's "Reset menu preferences"~~: module-v2 PART D applies it to the
  applications' Customize menu and Reset entries too.
- Suite R still needs the sample fixture window (D-136) for its phase 01 to 03 and browser steps. module-v2 PART C3 is
  **partly done**: the new tests (module_v2_hook_tests, module_v2_theme_tests, module_v2_menu_tests, check_menu_shell.js)
  use only temporary ZZ data and the demo state; the older steps (phase_01..03 SQL tests, smoke, access, starter, landing
  fit and axe, login, identity, admin console, theme coverage) still read the sample users and applications. Plan: one
  fixture module that makes ZZ users, roles, a temporary test application id and menus from the demo state, then the
  steps one by one; the fixture window stays until the last step is moved (D-153 unchanged).
- ~~The sample `ptl-app.json` files record stale ids (1110, 1112)~~: module-v2 PART C2 set them to 1138 and 1139.
- The theme coverage page has no nested side navigation; that part is covered by the smoke axe check and
  `tools/test/probe_contrast.js --variants`.
- Three lines of `0009_admin_console.sql` exceed 120 characters (run-once script; left as is).
- The classic screenshot baseline `premium-themes/classic-before` predates PART D (side navigation instead of the
  application menu); take a new baseline with `shoot_premium.js --set classic` before the next theme change. The
  greeting mask of `shoot_premium.js` could also cover the role line next to the greeting (time of day changes its place).
- `shoot_premium.js` stops at the first navigation timeout (30 s); a rerun with `--themes` completes the set.
- module-v2b: 11 steps of suite R (phase 01-03b database tests, access deep link/Recent pages, landing fit/axe, identity,
  meta, css defaults, login error for DEMO-FIN) need the sample users and DEMO applications; with 1138/1139 removed they
  were not proved. Needs the ZZ fixture (PART C3 plan above) or one fixture window approved by the project lead.
- module-v2b: Lighthouse scored no business application in this run (the copied sample user has only DEMO applications);
  `check_lighthouse.js` could take a demo user's copy instead.
- C-07 prints NOTE "column not in the manifest" for `ptl_brand_asset.image_width/image_height` (module-v2b) and
  `ptl_app.app_group_name`; the snapshot still hashes the listed columns, the new ones are not covered yet.
