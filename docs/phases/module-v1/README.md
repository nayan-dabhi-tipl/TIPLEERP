# Module v1 - capture DEV, repair themes, 13 DCM applications, 7 themes, Admin Console

| Item | Value |
|---|---|
| Status | Done 2026-12-09, tag `module-v1-ready`; module-v2 done 2026-12-10, tag `module-v2-ready`; waiting for the project lead's browser checklist (`final-browser-checklist.md`) |
| Branch | `module-v1` (from `demo-ready` HEAD 2ba9340); never pushed or merged by Claude Code |
| Safe point | tag `before-module-v1` (HEAD before this phase) and backup `~/dcm-backups/20261209-102455` (DDL, data of every `ptl_` table, APEXlang export of all 33 workspace applications, the other agent's uncommitted files) |
| Task list | the project lead's STEP 0 to STEP 6 brief, recorded in the table "Steps" below (this phase has no `tasks.md`); one local commit per step |
| Rules | DEV is also the demo system: after every step that changes the database or an application, the demo check runs (`tools/test/check_demo.js`); a step that breaks it and cannot be fixed is undone. Decisions taken without the project lead are marked **PROPOSED (autonomous)** in `docs/decision-log.md` |

## Steps
| Step | Goal |
|---|---|
| 0 | Full verified backup, tag `before-module-v1` |
| 1 | Export every application from DEV, compare with the repository, bring the project lead's manual App Builder changes into the source |
| 2 | Audit and repair the other agent's work since tag `demo-ready` (`audit-other-agent.md`) |
| 3 | Keep 13 DCM applications, remove the other 17 cleanly; new access for the five demo users |
| 4 | Exactly 7 themes x Light/Dark with full Universal Theme coverage, switcher, coverage page and automated check |
| 5 | Admin Console `PTL-ADMIN` (ERP admin only) |
| 6 | Full regression, docs, tag `module-v1-ready`, `final-browser-checklist.md` |

Results per step are added below by the steps.

## STEP 1 - live DEV state captured (2026-12-09)
Method: every application exported from DEV with SQLcl 26.3.2 (APEXlang, backup `20261209-102455`), compared (1) export
against the other agent's last export (backup `20261207-155110`, taken after its last import) and (2) export against the
repository with `tools/dev/apx_semantic_diff.py` (parses APEXlang into a sorted tree; ignores export noise: property order,
quoting, `executionMappingIdentifier`, defaults the export omits, the export file name `p09998-change-password.apx`, the
deployment id and subscription lines). Static files compared byte by byte, the CSS after whitespace normalisation.

| Application | Difference DEV vs repository | Who | Taken into the source |
|---|---|---|---|
| 1101 PTL-PORTAL | static file `portal.1.4.0.min.css` edited in App Builder (pretty-printed) with 3 value changes: strip arrows `.arr` `top` 50% -> 40%; laptop fit mode (>= 961 x 600 px) greeting `min-height` 56 -> 50 px; tiles `height` 104 -> 120 px and `gap` 4 -> 5 px | project lead (App Builder; the application shows `last_updated_by NAYAN`; changed after the other agent's last backup 2026-12-07 15:51; no agent import of 1101 after that) | yes: in `core/assets/css/portal.css` (the editable source; a change made only in the minified file is lost at the next build, CLAUDE.md section 7), rebuilt `dist/portal.1.4.0.min.css` and the portal static file; the rebuilt file equals DEV after normalisation |
| 1101 PTL-PORTAL | empty substitution `APP_NAME` and the default supporting-objects setting (App Builder side effect, no behaviour) | project lead (App Builder) | yes, exactly as exported (`core/apex/ptl-portal/supporting-objects/`) |
| 1100, 1103, 1110 to 1139 | none (export noise only) | - | - |

No other application changed in DEV since the other agent's last import. The other agent's own changes are all in the
repository (committed as found in STEP 0a) and are audited in STEP 2.

## STEP 2 - audit and repair of the other agent's work (2026-12-09)
Audit: [audit-other-agent.md](audit-other-agent.md) (every item with keep / fix / replace / remove and the reason). Main
findings: F-01 a theme colours only header, footer and portal parts (Universal Theme components are never mapped), F-02 19
themes instead of the 7 now wanted, F-03 the live theme package and portal UI body existed only inside generated upgrade
scripts. Repaired here: F-03 (D-144: manifest section `# after_upgrades`, packages as normal files, generator removed),
`check_upgrade_core.sh` no longer applies pending scripts. F-01 and F-02 are replaced by STEP 4. Demo check after the
repair: SUMMARY all PASS (5 access groups), counts `mv1-s2-demo` unchanged.

## STEP 3 - 13 DCM applications, new access (2026-12-09)
Kept: IDEA, HWD, CMIS, RNRSS, VMS, VEHMS, ILMS, TPMS, PAMA, RNRAPP, CMA, DPID, MOC (ids, aliases and menus unchanged).
Removed cleanly (D-146): the other 17 DCM applications - `clients/dcm/migration/remove_apps_module_v1.sql` deletes their
`ptl_app`, `ptl_menu`, `ptl_role_app`, `ptl_user_pref` and 12 `ptl_activity_log` rows in one transaction; APEX applications
1123 to 1139 removed (id and alias checked before each removal); source folders `clients/dcm/apex/dcm-*` of the 17 removed;
their icon rows removed from `clients/dcm/data/ptl_app_icon_dcm_data.sql`. The load sheets `apps.csv` (13 rows) and
`users.csv` (new access) were then loaded with `core/tools/load_client_lists.py --client dcm --apply`.

New access (verified in DEV and by the demo check):

| User | Applications |
|---|---|
| DEMO_ADMIN | all 13 + Admin Console (`ERP_ADMIN`, new `admin` column of `users.csv`, D-145) |
| DEMO_PLANT | DPID, MOC, ILMS, TPMS, CMIS, HWD, VEHMS, CMA |
| DEMO_HR | IDEA, RNRSS, RNRAPP, VMS, PAMA, VEHMS |
| DEMO_SAFETY | ILMS, MOC, TPMS, HWD, CMA |
| DEMO_EMP | IDEA, RNRSS, VMS, PAMA |

Passwords unchanged. Loader tests: `core/tools/test/test_load_client_lists.py` 26 PASS (new: admin value refused when not
Y/N, admin plan). Demo check: SUMMARY all PASS (5 access groups, each portal links exactly its granted applications);
counts `mv1-s3-demo` unchanged.

## STEP 4 - 7 themes, full Universal Theme coverage, switcher (2026-12-09, D-147)
Themes: DCM (client) and the shipped core themes Original wireframe, Midnight Indigo, Mocha Mousse, Crimson Charcoal,
Navy & Gold, Olive Sage - each Light and Dark. The five new ones are derived from the three seed colours
(`core/tools/theme_seeds.json`) by `core/tools/theme_tokens.py` (26 tokens per mode, every listed pair checked, every
adjustment recorded: [test-results.md](test-results.md)) and shipped by `core/database/upgrade/0008_module_v1_themes.sql`
(core version 1.1.0: insert-only rows, the six earlier generic core themes switched off, Original wireframe Light status
colours corrected). The DCM migration `clients/dcm/migration/themes_module_v1.sql` deletes the 12 extra client themes, moves
their preferences to DCM (mode kept), sets `THEME_ALLOWED_CODES` to the 7 codes and corrects the DCM Light status colours.

How the colours reach every component:
- `ptl_theme_pkg.get_theme_css` (application process `PTL_THEME_CSS`, every page, `Cache-Control: no-cache`): `:root` holds
  the signed-in user's choice (System gives two `prefers-color-scheme` blocks), so the first paint is right without script;
  then one block per theme and mode for `html[data-ptl-theme][data-ptl-mode]`, and the swatch classes.
- `core/assets/css/ptl-ut.css` (static file `ptl-ut.1.5.0.min.css`, after the theme style): maps the tokens onto every
  Theme Roller colour variable of Iris and the APEX widgets (`--ut-*`, `--a-*`, `--u-color-1..45`, `--jui-*`) and overrides
  the Iris/APEX rules that carry a colour literal (buttons, tree navigation, IR/IG/grid, classic reports, list view,
  Customize dialog, calendar shell, rich text). No colour literal in the file.
- Switcher (`ptl-theme-switcher.1.5.0.min.js/css`): "Theme" in the user menu of the portal and of every application opens
  a dialog with the 7 themes (name + swatch) and Mode Light / Dark / System; a choice is applied at once by setting the two
  attributes on `<html>` and saved (`PTL_THEME_SAVE` -> `ptl_theme_pkg.save_preference`); a failed save restores the look.
  The sign-in page uses the company default (no user yet).
- Static files are version 1.5.0 (old 1.4.0 files removed); `ptl-ut` is a core static file of the starter manifest and was
  synced into the 13 DCM and the 2 demo applications (`sync_apps.py`).

Coverage test: page 9100 `THEME-COVERAGE` of PTL-STARTER (alerts, all button styles, form fields, classic report, badge
list, cards, Interactive Report, Interactive Grid, collapsible region); nobody can open it (the starter has no `ptl_app`
row) and `new_app.py` does not copy it. `tools/test/check_theme_coverage.js` makes a temporary ZZTC user, role and
`ptl_app` row, tests the switcher, then every variant on the coverage page (IR actions menu open too) and the portal: no
colour of the Universal Theme default palette (read from the loaded UT style sheets, white and black excepted, the theme's
own colours excepted), axe 0, one screenshot each; then removes its rows. Result: all PASS.
Other repairs in this step: `check_demo.js` also removes the theme preferences of its temporary users; the portal no
longer renders an empty menu link for an application without menus.

## STEP 5 - Admin Console PTL-ADMIN (2026-12-09, D-148 to D-152)
`PTL-ADMIN` (id base + 2 = 1102) is a core application for users with the role `ERP_ADMIN` (authorization
`PTL_IS_CONSOLE_USER` -> `ptl_admin_pkg.is_console_user`); the portal shows an "Admin Console" tile only to them. Its
APEXlang source `core/apex/ptl-admin/` is generated by `core/tools/build_admin_console.py` (run it, then
`build-assets.sh`, then `tools/apex_import.sh 1102 core/apex/ptl-admin`). Native Universal Theme pages only (forms,
Interactive Reports, modal dialogs); the 7 themes and the switcher apply as in every other application; the only
console static files are `ptl-admin.1.5.0.min.css/js` (customizer preview, contrast check, Copy CSS). Every page
process calls `ptl_admin_pkg`; every validation is in the package (named exceptions -20601 to -20608); every change
writes `ptl_change_log` through `ptl_change_pkg` (one row per created/deleted row, one row per changed column with
old and new value; never a password). Optimistic locking: every form carries `ROW_VERSION`; business codes are read
only once saved.

| Part | Screens (page alias) | What it does |
|---|---|---|
| 5a | `BRANDING` | logo upload (PNG, SVG, JPG, WebP; max 500 KB; type checked by magic bytes, SVG without script or event handlers), company name, short name, white plate, live preview |
| 5b | `THEMES`, `THEME-CUSTOMIZER` | enable/disable themes for users, company default theme and mode; customizer with 26 tokens in 7 groups, presets, contrast check, single icon colour, copy a shipped theme into a client theme, Save / Cancel / Reset / Copy CSS; shipped (core) themes read only |
| 5c | `APPLICATIONS`, `APPLICATION` | add, edit, deactivate, order, icon, group, colour; APEX application chosen from the workspace list, or an alias not built yet: its tile and menus open the portal page `COMING-SOON` (`ptl_shell_pkg.get_page_url` fallback, D-150) |
| 5d | `MENUS`, `MENU`, `MENU-SYNC` | add, edit, order, category, page alias or Coming soon; sync from the APEX application with a preview (new / changed / removed; removed menus are only deactivated) |
| 5e | `CATEGORIES`, `CATEGORY`, `ROLES`, `ROLE`, `USERS`, `USER`, `RESET-PASSWORD` | categories; roles and their applications; users (create, edit, roles, activate/deactivate, lock/unlock, password reset: a temporary password typed twice, never shown or logged, change forced at next sign-in; D-149) |
| 5f | `PARAMETERS`, `PARAMETER`, `FEATURES`, `FEATURE`, `HOOKS`, `HOOK`, `CHANGE-LOG` | parameters validated by rules (`ptl_config_param_rule`, D-151); feature switches (`ptl_feature`, `ptl_feature_pkg`: THEME_SWITCHER, GLOBAL_SEARCH, QUICK_ACCESS, RECENT_PAGES, MOST_USED, MENU_CUSTOMIZE_DIALOG, NOTIFICATIONS); hook registry (`ptl_hook_point`, `ptl_hook`, `ptl_hook_pkg`, D-152, check C-08); change log viewer |

Database: upgrade `0009_admin_console.sql` (core 1.2.0; new tables `ptl_change_log`, `ptl_config_param_rule`,
`ptl_hook_point`, `ptl_hook`, new column `ptl_app.app_group_name`; default rows inserted only when missing), views `ptl_admin_*_v`, packages
`ptl_admin_pkg`, `ptl_change_pkg`, `ptl_feature_pkg`, `ptl_hook_pkg`; `ptl_portal_ui_pkg` reads the feature switches
(search, quick access, recent, most used, menu reset); `ptl_shell_pkg.render_portal_coming_soon` renders the portal
Coming soon page (only applications and menus the user may see are named).

Tests: `core/database/tests/module_v1_admin_tests.sql` (AC-01 to AC-20, all PASS);
`tools/test/check_admin_console.js` (22 screens: h1 or dialog form, no APEX error, CSP, no JS error, no browser
dialog, axe 0; refusal for a user without the role; `--crud` creates an application, a menu and a user with ZZ names
through the console, checks the change log and the Coming soon links, then removes them; all PASS);
`check_demo.js` also checks that the Admin Console tile is shown exactly to administrators. Row counts equal after
every test.

Known deviations: three lines of `0009_admin_console.sql` are longer than 120 characters (comment and seed text); the
script is run-once and the runner refuses an edited applied script, so they stay. Hook points are registered and
callable (`ptl_hook_pkg.run`) but the core flows do not call them yet; NOTIFICATIONS is a reserved switch;
MENU_CUSTOMIZE_DIALOG hides only the portal's "Reset menu preferences" (the applications' Customize dialog follows).

## STEP 6 - full regression, results, tag (2026-12-09, D-153, D-154)
The WIP commit of the run stopped at 17:45 was reviewed: the C-08 hook check and its place in `check_core.sh` were
kept, the lighthouse console pages kept, the suite R `demo` step removed (the demo state is checked outside the sample
fixture window), and the checklist wording corrected. The leftovers of the stopped run (4 `ZZT45_*` users and their
roles) were removed and the demo check passed before the regression.

Suite R now runs inside a sample fixture window opened and closed by `tools/test/fixture_window.sh open | close |
status | imports` (state in `~/.cache/ptl-test/fixture-window.state`; close restores exactly the recorded client
applications and removes 1138/1139 only when they hold DEMO-FIN/DEMO-INV). The first run found three failing steps;
the causes were changed expectations of STEP 1 and STEP 5 and one real defect (contrast of the nested side
navigation in `ptl-ut.1.5.0.min.css`, fixed and imported into every application). The second run passed 28 of 28
steps. `tools/apex_import.sh` now refuses to import over an application with another alias, and the C-04 export is
retried and fails loudly. Details, Lighthouse scores and open items: [test-results.md](test-results.md).

New diagnostic tool: `tools/test/probe_contrast.js` (axe `color-contrast` on the application menu pages of temporary
sample users, `--variants` for all 14 theme variants, `--trace` for the CSS rules behind a failing node).

The project lead's browser test: [final-browser-checklist.md](final-browser-checklist.md).

## module-v2 (2026-12-10, D-155 to D-159 PROPOSED) - PARTS A to E, tag `module-v2-ready`
The project lead's module-v2 brief, on the same branch: PART A (D-144 to D-154 accepted, D-153 demo rule), PART B
(design profiles, premium themes Advance and Liquid Glass, customizer, DCM allow-list; method and screenshots in
[premium-themes/README.md](premium-themes/README.md)), PART C (hook points called by the core flows, sample ids
1138/1139, ZZ-only module-v2 tests; NOTIFICATIONS stays a placeholder), PART D (Phase 04 full: application menu with
positions, styles, first-visit and Customize dialog, search, switcher, deep linking CR-03) and PART E (full regression).

PART E: suite R `mv2-e` / `mv2-e2` PASS after the C-05 list fixes, the CR-03 and theme coverage test updates and the fix of
DEF-mv2-01 (applications without menus); demo check, full menu shell check (99 combinations) and the screenshots ran
after the parallel sessions were stopped and their leftovers removed; backup `~/dcm-backups/20261210-140059`. Results and
open items: [test-results.md](test-results.md); the project lead's browser test: [final-browser-checklist.md](final-browser-checklist.md)
(sections 2a, 2b and 5a).

## module-v2b (2026-12-10 to 2026-12-11, D-160 to D-163 PROPOSED) - sign-in layouts and logos, tag `module-v2b-ready`
The project lead's module-v2b brief, on the same branch. Step 1 (database): upgrade `0012_signin_layouts_logos.sql`
(core 1.5.0), `ptl_brand_pkg`, admin API, tests BR-01..BR-20. PART 1: five sign-in layouts (SPLIT default, CENTERED_CARD,
HERO, SIDE_PANEL, MINIMAL_CORPORATE) chosen on console page 11 "Sign-in page"; an optional background picture for HERO and
SIDE_PANEL. PART 2: company logos light/dark (console page 10) and application logos light/dark (page 31) in the header,
portal tiles, search, switcher, application home and in-app search; pictures served by the master process PTL_ASSET
(D-161) with type detection by content and strict SVG rules (D-163). Assets 1.7.0, starter 1.3.0, all core and DCM
applications synced and imported (one at a time, quick demo check after each).

How to use: Admin Console > Sign-in page (layout, background picture, preview); Branding (company logos); Applications >
an application (its logos). Checks: `tools/test/check_signin_layouts.js`, `tools/test/check_logos.js`,
`core/database/tests/module_v2b_brand_tests.sql` (in suite R).

Results: [test-results.md](test-results.md) section "module-v2b". Suite R ran without the sample fixture window (1138/1139
stay removed): 20 of 31 steps pass, 11 need the sample fixture and are not proved in this run (open item).

## Phase A (2026-12-12, CR-04, D-164 and D-165 ACCEPTED; D-160 to D-163 ACCEPTED) - grouped console menu, one sign-in picture per layout

- **Admin Console menu** in five groups (Overview, Applications, Users & access, Look & feel, System), group labels without a
  link, every page linked by its alias (`NAV_GROUPS` in `core/tools/build_admin_console.py`).
- **Sign-in pictures:** upgrade `0013_signin_background_per_layout.sql` (core 1.6.0) gives every layout its own slot
  `SIGNIN_BG_<layout>` in `ptl_brand_asset`, moved the shared picture to `SIGNIN_BG_HERO` and retired the old row after a
  proven copy; limit 2 MB. `ptl-login.css` (assets 1.8.0) places the picture per layout and as a banner on phones, with a
  theme gradient when there is none. Console page 11 shows one card per layout; the new dialog page 12 `SIGN-IN-PICTURE`
  uploads, replaces or removes a layout's picture. The intended client changes of 0013 are listed in
  `core/database/upgrade/c07_expected.txt` for the runner's check C-07.
- **Small fix 1 (CR-05):** the role and user forms use a multi-select Combobox (chips) instead of shuttles.
- **Finish:** starter 1.4.0 synced to the 13 DCM applications and the two sample sources (`sync_apps.py --apply`); imported
  1100 to 1103 and 1110 to 1122; 1138/1139 stay uninstalled. No automated tests in Phase A (project lead's rule): the project
  lead tests in the browser; suite R and the upgrade proof are due before the next phase is closed.
