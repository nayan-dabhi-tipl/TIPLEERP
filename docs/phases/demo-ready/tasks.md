# Demo ready - Task list (the continuous runner reads this file)

| Item | Value |
|---|---|
| Phase | Demo ready: a client demo in 2 days (D-130), with the CR-02 ready-made theme picker (D-142). Phase 04 lite shell, Coming soon, standard menus and home cards, loader of the client lists, dry run, demo settings, client load, demo check |
| Work branch | `demo-ready` (from `phase-03c`); never merged or pushed by Claude Code |
| Commits | one local commit per task, message `demo-ready Txx: <title>`, never pushed; final theme release tag: `demo-themes` |
| Status values | PENDING, DONE, FAILED, SKIPPED, MOVED |
| Types | **AUTO** = Claude Code does it and continues; **STOP-USER** = needs the project lead. Only **two** stops: **T09** (fill in the client lists) and **T14** (final combined browser test) |
| Failures | a failing test gets up to 2 fix attempts; then the task's Undo is run, the task is FAILED, a defect is written; the runner continues with the next task that does not depend on it (dependent tasks are SKIPPED with the reason) |

## Rules every task obeys
1. All rules of the Phase 03c task list ("Rules every task obeys") apply: only `ptl_` (core), the client's prefix and `zz` test objects; database changes through numbered upgrade scripts or `create or replace` code through `core/tools/upgrade_core.py` (database first, applications second, D-117); import only with `tools/apex_import.sh` / `install_apex.sh`; row-count rule; temporary `ZZ` users; no secret in any file, commit, log or chat; no inline CSS or JS; CSP without `unsafe-inline`; core stays clean (`check_core.sh`).
2. **Core and client (D-087):** the shell, Coming soon, the standard menus and the loader are core (no client name); the client's lists and applications live in `clients/<code>/`; the real lists `apps.csv` and `users.csv` stay out of git (Q65, D-084), the templates are committed.
3. **Starter first:** every core change of a business application is made in `core/apex/ptl-starter/` (and the manifest) and reaches the applications with `core/tools/sync_apps.py --apply`; `sync_apps.py --check` exit 0 after every task.
4. **Fail loudly (DEF-03c-03):** suite R only through `bash tools/test/run_suite_r.sh <label>`; any FAIL line stops the run; every task that changes a table, a package or the runner also runs the database scripts.
5. **Quality bar of the shell:** CSP clean, axe 0, keyboard, Lighthouse Accessibility 100 and Best Practices 100 on an application page.

## Tasks

### T01 - Safe point, backup and baseline
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A safe point before the first change of the demo work.
- **Do:** `git tag before-demo`; `bash tools/backup/backup_all.sh` (verify the manifest and `RESTORE.md`); `counts.sh snapshot demo0`; baseline = Run P18 of Phase 03c (same code) plus `run_suite_r.sh --selftest`.
- **Test / pass rule:** tag exists; backup verified; self-test PASS.
- **Undo:** nothing (tag and backup stay).
- **Docs:** `test-results.md` Run D0, work log.

### T02 - In-app shell "Phase 04 lite"
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Every page of every business application has the same shell.
- **Do:** in the master (subscribed) and the starter: header with the company logo or name (database) and the application name; navigation bar "All apps" (portal home in the same session) and the user menu with Sign out (D-125); the application's own menu as the left side navigation (icon and label, grouped by category, only what the user may see, collapses on a phone) from a core view; a breadcrumb Home > Application > Page on Page 0 (package-generated escaped markup, no h1); one h1 per page; the skip link of the page template. Sync DEMO-FIN and DEMO-INV. New `tools/test/check_app_shell.js`.
- **Test / pass rule:** `check_app_shell.js` PASS for DEMO-FIN and DEMO-INV; Lighthouse A11y 100 and BP 100 on an application page; smoke, access, starter PASS; database scripts PASS; `check_core.sh` PASS; `sync_apps.py --check` exit 0; counts equal.
- **Undo:** `git revert`, re-apply the previous package versions (`--mark-rolled-back`), re-import.
- **Docs:** README "Shell", developer guide, `test-results.md` Run D1, decision log, work log.

### T03 - Coming soon page
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A menu entry without a page never ends in an error.
- **Do:** page `COMING-SOON` in the starter (core file): application name, menu name, category, "This screen is under development", links to the application home and All apps; the menu code arrives as the request value (no free text, no item checksum needed across applications) and is checked against the user's menus (an unknown code shows a neutral text). One core function decides the URL of a menu: its page when the application has it, otherwise Coming soon; the portal (Menus, Continue, Recent pages, search) and the in-app menu use it.
- **Test / pass rule:** `check_app_shell.js` part "Coming soon" PASS; portal menu links of an application without the page open Coming soon; smoke, access PASS; counts equal.
- **Undo:** as T02.
- **Docs:** README "Coming soon", `test-results.md` Run D2, work log.

### T04 - Standard menu set and app home cards
- **Type:** AUTO
- **Status:** DONE
- **Goal:** An application without a menu list still has a useful menu and home page.
- **Do:** the standard set Dashboard, Masters, Transactions, Approvals, Reports, Setup (one entry each, existing categories) used by the loader for an application without menus; the starter's home page shows the application name (h1) and one card per menu entry (package-generated, Universal Theme card classes, escaped).
- **Test / pass rule:** home cards equal the database for a test application; standard set created for an application without menus (loader test); axe 0, CSP clean.
- **Note:** the standard set is a constant of `ptl_loader_pkg` and is created and tested with T05 (D-132).
- **Undo:** as T02.
- **Docs:** README, `test-results.md` Run D3, decision log, work log.

### T05 - Loader of the client lists
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The client's applications and users are loaded from two files, all or nothing.
- **Do:** `core/tools/load_client_lists.py --client <code> [--check | --apply]` reads `clients/<code>/apps.csv` (app_name, short_code, category, menus) and `users.csv` (username, full_name, designation, unit, apps or ALL); validates everything first and loads nothing on any error; generates short codes and aliases (`<CLIENT>-<CODE>`); roles per user group (users with the same set of applications); standard menus when none are given; one transaction. Templates with two example rows and a README in `clients/dcm/`; the real files ignored by git; `clients/dcm/database/scripts/set_demo_passwords.sql` (`ACCEPT ... HIDE`). Tests `core/tools/test/test_load_client_lists.py`.
- **Test / pass rule:** loader tests PASS (every planted error refused with nothing loaded; a good test list loads and is removed again); counts equal; no password in any file.
- **Undo:** `git restore`; remove the test rows (test client `zz` only).
- **Docs:** README "Loader", `clients/dcm/README.md`, `test-results.md` Run D4, decision log, work log.

### T06 - Dry run with the 30 sample applications
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The whole pipeline works for 30 applications before the client's lists arrive.
- **Do:** test client `zz` with the 30 sample applications (names and menus from the database) and two test users; load, generate all 30 from the starter with `new_app.py` (aliases `ZZ-...`, test range 1140 to 1169 added to `tools/apex_allowed_ids.txt` for this run), import; check one login, the shell, the menu, Coming soon, refusal; then remove the applications (only `ZZ-` aliases in the test range) and the rows; remove the test range again.
- **Test / pass rule:** the checks PASS; after the removal: no application in the test range, counts equal to before, 0 `ZZ` users.
- **Undo:** the removal itself.
- **Docs:** README "Dry run", `test-results.md` Run D5, work log.

### T07 - Demo settings
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The demo looks like a product, not a development system.
- **Do:** application debugging off in every application (closes DEF-03-09 for the demo: `debug=YES` in a URL does nothing); no developer toolbar for demo users; a friendly error page: an unexpected error shows a short message with a reference and is logged (`ptl_log_pkg`).
- **Test / pass rule:** a `debug=YES` URL does not switch on debug (no debug rows); no developer toolbar markup; a forced test error shows the friendly text and writes one error row (removed by the test); suite R parts PASS.
- **Undo:** `git revert`, re-import.
- **Docs:** README "Demo settings", `test-results.md` Run D6, work log.

### T08 - Suite R before the client lists
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Everything that is built is proven before the stop.
- **Do:** `bash tools/test/run_suite_r.sh demo-b --with-lighthouse` plus `check_app_shell.js`.
- **Test / pass rule:** SUITE R PASS.
- **Undo:** none.
- **Docs:** `test-results.md` Run D7, work log.

### T09 - The client lists (the project lead)
- **Type:** STOP-USER
- **Status:** DONE
- **Goal:** The project lead fills in `clients/dcm/apps.csv` and `clients/dcm/users.csv`.
- **Do:** **Print what must be filled in, where the files are, and STOP.** The project lead fills both files and types `/next-step`; the passwords are set by the project lead after the load (T10) with `clients/dcm/database/scripts/set_demo_passwords.sql`.
- **Test / pass rule:** the files exist and `load_client_lists.py --check` runs (errors are reported in T10).
- **Undo:** nothing.
- **Docs:** work log.

### T10 - Load the lists and generate the applications
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Only the client's demo users and applications are in the demo.
- **Do:** backup before; `load_client_lists.py --client dcm --check`, then `--apply`; generate one application per row from the starter (`new_app.py`, ids 1110 to 1139; DEMO-FIN / DEMO-INV may be replaced when the list needs their ids); register menus (given or standard) and access; deactivate the sample applications and users so that only the client's show; backup after.
- **Test / pass rule:** loader check PASS; every application validated and imported; `sync_apps.py --check` exit 0; counts as expected (only the loaded rows); backups verified.
- **Undo:** restore of the backup before (documented steps), re-import.
- **Docs:** README "Load", `test-results.md` Run D8, work log.

### T11 - Full regression and demo check
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Every demo user's demo works.
- **Do:** `run_suite_r.sh demo-c --with-lighthouse` (the sample-user checks adapt to deactivated samples) and new `tools/test/check_demo.js` for every demo user (temporary copies with the same roles): tiles equal their applications, every application opens, every menu opens its page or Coming soon, a non-granted application is refused, sign-out ends the session.
- **Test / pass rule:** all PASS.
- **Undo:** none.
- **Docs:** `test-results.md` Run D9, work log.

### T12 - Tag demo-ready
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A named safe point of the demo.
- **Do:** `git tag demo-ready` after the commit of T11.
- **Test / pass rule:** tag exists.
- **Undo:** none.
- **Docs:** work log.

### T13 - Final combined browser checklist
- **Type:** AUTO
- **Status:** DONE
- **Goal:** One file for the project lead's only browser test.
- **Do:** `docs/phases/demo-ready/final-browser-checklist.md`: the 03c T23 checks (sample users if still active, session switch, sign-out, console), the demo checks per demo user (login, tiles, each application type, menu, Coming soon, All apps, refusal, sign-out, phone width 360), a short demo script, the merge and push commands.
- **Test / pass rule:** the file exists and `check_docs_links.py` PASS.
- **Undo:** `git restore`.
- **Docs:** work log.

### T14 - Final combined browser test, including themes (the project lead)
- **Type:** STOP-USER
- **Status:** PENDING
- **Goal:** The project lead verifies the live demo and the revised theme picker in the browser.
- **Prerequisite:** D-142 theme data and the allow-list are applied to DEV (D-143); the expanded catalogue has not yet had browser/functional testing.
- **Do:** Run `final-browser-checklist.md` for all five demo users. Also confirm that the picker offers DCM, Original Wireframe and all 11 project-lead palettes; Light and Dark apply in the portal and an application; a saved choice restores on sign-in and follows the user into an application; the sign-in page remains on the company default. Report pass/fail and any page or contrast issue.
- **Test / pass rule:** all existing demo checks and theme checks pass; axe 0 and CSP clean. If anything fails, keep `THEME_SWITCHER` OFF while the defect is fixed.
- **Undo:** turn `THEME_SWITCHER` OFF; this restores the existing DCM Light experience without removing the demo data.
- **Docs:** `test-results.md`, `final-browser-checklist.md`, work log.

### T15 - Finalize the theme release locally
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** Persist the tested theme release as a local commit and rollback tag.
- **Do:** After T14 passes, record the browser result, make one local commit for the theme work and create the `demo-themes` tag. Do not push or merge.
- **Test / pass rule:** commit and tag point to the completed, tested source; the worktree is clean.
- **Undo:** keep the tag as the safe point; rollback is local and never pushed.
- **Docs:** `test-results.md`, work log.
