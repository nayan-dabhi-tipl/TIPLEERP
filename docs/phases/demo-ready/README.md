# Demo ready - client demo in 2 days (Phase 04 lite, coming soon, client lists, demo settings)

| Item | Value |
|---|---|
| Status | **IN PROGRESS** since 2026-12-05 (D-130) |
| Goal | A client demo: every demo user signs in to the portal, sees exactly their applications, opens each one in a common in-app shell, sees the application's menu and a "Coming soon" page for every screen that is not built yet |
| Branch | `demo-ready` (made from `phase-03c`); `main` receives 03c and the demo in one merge after the project lead's final browser test |
| Task list | `tasks.md` (T01 to T15; the same runner rules as every phase); stops: **T09** (the client lists) and **T14** (final combined browser test) |
| Scope | Phase 04 lite (header, All apps, user menu with sign-out, the application's own menu on the left, breadcrumb, skip link, one h1), Coming soon page, standard menu set and app home cards, loader of the client lists (`apps.csv`, `users.csv`), dry run with the 30 sample applications, demo settings (debugging off, no developer toolbar, friendly error page), CR-02 ready-made user themes (D-142) |
| Not in scope | the theme customizer and the Top / Left / Right switch (full Phase 04 after the demo), Admin Console, feature switches and hooks beyond `THEME_SWITCHER` (Phase 05, D-127), the real business screens |

Design notes and results are added by the tasks (sections "Shell", "Coming soon", "Loader", "Dry run", "Demo settings").

## Shell (T02, decision D-131) - "Phase 04 lite"
| Part | How |
|---|---|
| Header | logo area `&PTL_APP_HEADER_HTML!RAW.`: the company brand of `ptl_portal_pkg.get_header_html` (logo or badge and name from the database) and the application name of `ptl_app` (`ptl_shell_pkg.get_app_header_html`, escaped); master computation, subscribed |
| All apps | navigation bar entry, URL `&PTL_PORTAL_URL.` = `ptl_shell_pkg.get_portal_url` (portal home in the current session) |
| User menu | navigation bar entry with Sign Out (`page: LOGIN`, D-125) |
| Left menu | dynamic list `ptl-app-menu` of the master (subscribed) on the view `ptl_app_menu_list_v`: Home, the categories, the menu entries the user may see; side navigation, expanded on a desktop (template options without `#DEFAULT#`, which holds "collapsed by default"), collapsed behind its button on a phone |
| Breadcrumb | Page 0 region in the breadcrumb bar: `ptl_shell_pkg.render_breadcrumb`, Home (portal) > Application (home) > Page, Universal Theme breadcrumb classes, no heading |
| One h1, skip link | the content region of a page is the only h1; the skip link of Universal Theme moves the focus to the title bar in front of the content (header and menu bypassed) |
| Phone | below 640 px the company name is hidden (badge and application name stay); below 480 px the navigation bar labels stay for screen readers (visually hidden) |
| Not yet | global search inside an application (the search of the portal works; the in-app search comes with Phase 04), the customize dialog and the Top / Left / Right switch |
Test: `tools/test/check_app_shell.js`; Lighthouse on an application page (A11y and BP judged; SEO recorded: meta tags exist only for public pages and the applications send noindex).

## Coming soon (T03)
| Part | How |
|---|---|
| Page | `COMING-SOON` (page 9000) of the starter, core-owned (manifest `core_files`), reaches every application with `sync_apps.py`; one region `ptl_shell_pkg.render_coming_soon(p_menu_code => :REQUEST)`; page protection "arguments must have checksum" |
| Content | h1 = menu name; application name and category; "This screen is under development."; buttons "<application> home" and "All apps" |
| What arrives in the URL | only the menu code as the request value, with the APEX checksum; the code is looked up in the menus the signed-in user may see of the current application; an unknown code shows "This screen is not available." and nothing from the URL; a changed request value is refused by APEX (checksum) |
| One rule for every link | `ptl_shell_pkg.get_page_url(app alias, page alias, menu code)`: the page when the application has it, otherwise its Coming soon page with the menu code, otherwise the application home. The set of existing pages is cached 60 s. Used by the left menu (`get_menu_url`) and the portal (`ptl_portal_ui_pkg.app_url`: Menus, Continue, Recent pages, the search reuses those links) |
| Shell on Coming soon | breadcrumb Home > Application > menu name; the menu entry is marked current in the left menu (`get_page_alias` returns the menu's page alias) |
| Visits | the master process `PTL_RECORD_PAGE_VISIT` now calls `ptl_shell_pkg.record_page_visit` (no SQL in the process); a Coming soon visit is recorded as the menu entry (its page alias and name), so Recent pages and Continue lead back to it |
Test: `check_app_shell.js` part "Coming soon" (a temporary menu entry `ZZ_SOON` without a page, removed at the end).

## App home and standard menu set (T04, D-132)
- The starter's HOME (and DEMO-FIN, DEMO-INV) has one region `ptl_shell_pkg.render_app_home`: h1 = application name, a heading per
  category and one Universal Theme card per menu entry the user may see (icon, name, link through `get_menu_url`, so an entry
  without a page opens Coming soon). CSS `.ptl-home*` in `ptl-theme.css`. HOME stays a client page: a client may replace it.
- Standard menu set for an application loaded without menus: Dashboard (category Reports), Masters, Transactions, Approvals,
  Reports, Setup - constant `co_standard_menus` of `ptl_loader_pkg`, created by the loader (T05; tested there).
Test: `check_app_shell.js` part "home" (cards equal the database, in order, one heading per category, axe 0).

## Loader (T05, D-133)
- `python3 core/tools/load_client_lists.py --client dcm --check` (plan, changes nothing) and `--apply` (all or nothing, one
  transaction through `ptl_loader_pkg.apply_lists`). File formats, rules and the password step: `clients/dcm/README.md`.
- Owned by a load: applications `DCM_<SHORT>` (alias `DCM-<SHORT>`), their menus (or the standard set), roles `DCM_ACCESS_nn`
  / `DCM_ACCESS_ALL` (one per group of users with the same applications), the list users. A second load merges and deactivates
  what left the lists.
- Real `apps.csv` / `users.csv` are ignored by git; templates `apps.template.csv`, `users.template.csv` are committed.
- Passwords: `clients/dcm/database/scripts/set_demo_passwords.sql`, run by the project lead only (not run by the agent).
Test: `core/tools/test/test_load_client_lists.py [--db]` (planted errors, plan, load, merge, conflict, removal of test client `zz`).

## Dry run (T06)
The whole pipeline ran with the 30 sample applications as test client `zz`: lists built from the sample data, loaded, 30
applications made with `new_app.py` and imported (ids 1140 to 1169, allowed only for the run), checked in the browser (shell,
cards, Coming soon, portal, refusal), then removed (`tools/test/dry_run_apps.py remove`). Lesson: generated copies must live in
`build/apex/` (the only build folder `tools/apex_import.sh` accepts). Results: `test-results.md` Run D5.

## Demo settings (T07, D-134)
| Setting | Where |
|---|---|
| debugging off (`debug=YES` is ignored; DEF-03-09) | `runtime { debugging: false }` and `deployments/default.json` of master, portal, starter and every business application |
| no developer toolbar | `availability { status: available }` |
| friendly error message with a reference, logged | `errorHandling { errorHandlingFunctionName: ptl_error_pkg.handle_error }` (core package) |
The starter manifest makes the three core-owned (`sync_apps.py`). Test: `tools/test/check_demo_settings.js`.

## Ready-made user themes (CR-02, D-142)

- The DCM catalogue has 13 choices: DCM, Original Wireframe and the 11 client-owned palettes supplied by the project
  lead. Every choice has Light and Dark variants. The reusable core keeps its generic reference rows.
- The new core upgrade adds `THEME_ALLOWED_CODES=ALL` only when missing and replaces the theme package body without changing
  its public signature. DCM's client configuration controls the picker; the palette generator derives its 26 tokens and
  records contrast adjustments. The allow-list migration changes only the known previous default and leaves custom
  configuration untouched.
- During the completed rollout, `THEME_SWITCHER` remained OFF for portal and application imports and was enabled only
  after the demo check passed. D-142 theme rows and the allow-list were later applied to DEV in one transaction after a
  verified backup. No APEX imports were needed; `THEME_SWITCHER=Y` remains enabled. The project lead owns browser testing;
  no D-142 functional test was run by the assistant.
- Historical rollout results for the earlier three-choice catalogue are recorded in Runs D10-D17. They do not prove the
  expanded catalogue's browser behaviour.

## Load (T10, D-135)
Steps as run on 2026-12-06 (repeatable on another system in this order):
1. backup (`tools/backup/backup_all.sh ptl`); counts snapshot.
2. `python3 core/tools/load_client_lists.py --client dcm --check`, then `--apply` (30 applications `DCM_...`, their menus,
   5 access roles, 5 users, no passwords).
3. icons: `clients/dcm/data/ptl_app_icon_dcm_data.sql` (24 icons chosen by the project lead; the other 6 keep the loader's guess).
4. free 1110 and 1112: DEMO-FIN and DEMO-INV removed from APEX (`wwv_flow_imp.remove_application`, only these two ids with
   these aliases).
5. `python3 core/tools/generate_client_apps.py --client dcm --first-id 1110`: 30 applications 1110 to 1139, folders
   `clients/dcm/apex/dcm-...`, each imported with `tools/apex_import.sh`.
6. `samples/demo/deactivate_samples.sql`: sample applications and RAHUL, PRIYA, AMIT inactive; DCM_ADMIN stays.
7. backup after; `sync_apps.py --check`.
8. **The project lead sets the demo password**: SQLcl in `clients/dcm/database/scripts`, `@set_demo_passwords.sql`.
Undo: restore the backup taken before (its `RESTORE.md`), or: `reactivate_samples.sql`, remove 1110 to 1139, re-import DEMO-FIN
and DEMO-INV from `samples/demo/apex` (ids 1110, 1112), and remove the DCM rows (applications `DCM_...`, roles `DCM_ACCESS_...`,
the list users) by hand.

## Final test and merge (T13, T14)
The project lead's only browser test of Phase 03c and of the demo: [final-browser-checklist.md](final-browser-checklist.md)
(03c checks adapted to the demo data, the checks per demo user incl. phone width 360, a demo script, the result template, the
merge and push commands). Defects: DEF-demo-01 and DEF-demo-02 fixed (fixture independence of suite R: Phase 04).
