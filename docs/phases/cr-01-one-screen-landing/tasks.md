# CR-01 - Task list (the continuous runner reads this file)

| Item | Value |
|---|---|
| Phase | CR-01 Landing page fits one screen (change request `docs/change-requests.md` CR-01; decision D-100; plan `README.md` of this folder) |
| Work branch | `cr-01` (created from the merged `main` after Phase 03b); `main` receives CR-01 only when the project lead merges after T12 |
| Commits | one local commit per task, message `cr-01 Txx: <title>`, never pushed (the project lead pushes) |
| Status values | PENDING, DONE, FAILED, SKIPPED |
| Types | **AUTO** = Claude Code does it and continues; **STOP-USER** = needs the project lead (only T12) |
| Commands | `/next-step` (does the next task and continues), `/phase-status`, `python3 tools/phase_tasks.py status|next|show|dry-run` (default file: the one named in `docs/phases/CURRENT`) |
| Failures | a failing test gets up to 2 fix attempts; then the task's Undo is run, the task is FAILED, a defect is written to `defects.md`, and the runner stops |

## What CR-01 changes (D-100)
On a 1366x768 laptop (browser viewport about 650 px high) and on 1920x1080 the landing page of `PTL-PORTAL` has **no page scroll**. The top band is compact; **Quick access** and **Menus** scroll inside their own areas; the phone layout and the stacked layout below 961 px wide are unchanged. Accessibility stays at axe 0 violations, CSP without events, Lighthouse Accessibility 100 and Best Practices 100.

**Fit mode (fixed here, so every task uses the same rule):** the layout applies at `min-width: 961px` **and** `min-height: 600px` (CSS media query). Outside it (narrow window, 200% zoom on a laptop, low windows, phones) the page is the normal scrolling page of today. Design budget at a 650 px viewport: header 58 + top band at most about 190 + gaps leaves about 380 px for the two columns.

**Viewport matrix (browser window size, CSS px).** Standard: 1366x650, 1366x768, 1440x780, 1440x900, 1920x950, 1920x1080. Real laptops (added by the project lead): **1366x620** (1366x768 screen with the bookmarks bar open), **1536x730** (1920x1080 screen at 125% scaling, browser UI included), **1280x600** (1920x1080 at 150% scaling, browser UI included; the edge of `min-height: 600px`), **1440x780** (1440x900 screen). Every viewport that is inside fit mode (961 px wide and 600 px high or more) must have no page scroll. If 1280x600 cannot fit without making the regions too small to use, T02 reports it with a proposal (for example a different threshold or a smaller minimum area size) instead of forcing it.

**Measured today (Phase 03b, `docs/change-requests.md`):** page height 1107 / 1136 / 877 px (RAHUL, AMIT, PRIYA); regions at 1366 wide: header 58, greeting 100, strip 203, Quick access 301 (empty) to 690 / 719 (history), Menus 460 (`min-height`). Expected after the change: overflow 0 at every size of the matrix.

## Rules every task obeys
1. **Scope:** CSS and JS of the portal (`core/assets/`), the generated markup of `ptl_portal_ui_pkg` only where an attribute is needed (for example `tabindex`, `role`, `aria-label` of the scroll areas), the portal page and the static file versions of the four applications, tests and documents. No table, no client data and no business application page changes. Only `ptl_` objects are touched; `DBTOOLS$MCP_LOG` never.
2. **Import only with `tools/apex_import.sh <app_id> <folder>`** (or `core/tools/install_apex.sh --base 1100 --samples`, which calls it; SQLcl 26.x via `PTL_SQLCL`); never a raw `apex import`.
3. **Row-count rule (D-102):** before any test that adds or removes rows take `bash tools/test/counts.sh snapshot <label>`; after the cleanup `compare <label>`; any difference is a FAIL. CR-01 adds no rows; only temporary `ZZCR1_*` users and their activity rows exist during a test and are removed (`users.removeAll`).
4. **Test users** are temporary `ZZ...` users with one random password in `~/.cache/ptl-test/` (created only through `tools/test/lib/users.js` / `tools/test_scratch.sh`; shredded afterwards); passwords of real users are never used or printed.
5. **No push**, no change outside the repository except `~/.cache/ptl-test/` and `~/projects/`. Never edit `.claude/settings.json`, `tools/hooks/guard.py` or `tools/apex_import.sh`.
6. **Core stays clean (D-087):** no client name, colour literal outside the generated default theme, host or application id in `core/`; `bash core/tools/check_core.sh` must pass after every task that touches `core/`.
7. Docs are updated in the same task (work-log entry per task with files and results; a decision in `docs/decision-log.md` when a design choice is made; `test-results.md` for every test run).
8. Static files are versioned: any change of `portal.css`, `portal.js` or of the markup that the css depends on goes with a new version in `core/assets/VERSION` and a rebuild (`core/tools/build-assets.sh`); an old version file is never edited.

## Regression suite R (used in T09 and T11)
Database scripts `phase_01_tests.sql` 24, `phase_02_db_tests.sql` 48, `phase_03_db_tests.sql` 26, `phase_03b_core_tests.sql` 26 (all PASS); smoke suite S (`node tools/test/run_smoke.js`, 55 PASS before this change; its region-height expectation is updated in T09); `node tools/test/check_access.js` (30 PASS), `check_meta`, `check_login`, `check_login_error`, `check_identity`, `check_css_defaults`; `bash core/tools/check_core.sh --with-snapshots` (C-08 skipped); `core/tools/upgrade_proof.sh` only when a database script changed other than a package; `python3 tools/check_docs_links.py README.md docs/guides/*.md`; `python3 tools/rename_module.py --dry-run` 0 changes; counts compare. A failing test is never skipped or weakened. A transient network error (ORA-17868, navigation timeout) is repeated once and recorded; it is not a pass.

## Rollback
`main` is untouched until the merge. One task: `git revert <task commit>`. The whole change: `git switch main` (or `git switch -c cr-01-retry before-cr-01`; the tag `before-cr-01` is made in T01). The applications are imported from the repository sources, so after a revert run `core/tools/install_apex.sh --base 1100 --samples` and, when the package changed, `python3 core/tools/upgrade_core.py`. The database holds no CR-01 data.

## Tasks

### T01 - Safe point, measurement tool and baseline
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Measure the landing page the same way before and after the change, and keep the numbers of today.
- **Touches:** `tools/test/check_landing_fit.js` (new), `docs/phases/cr-01-one-screen-landing/test-results.md`, git tag `before-cr-01`.
- **Do:**
  1. `git tag before-cr-01` on the current commit (a new tag; never alter an existing one).
  2. Write `tools/test/check_landing_fit.js` with two modes. `--measure <label>`: creates temporary users `ZZCR1_RAHUL`, `ZZCR1_PRIYA`, `ZZCR1_AMIT` (roles copied; one random password in the scratch folder), opens the portal at each viewport of the matrix (**1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600, 1920x950, 1920x1080**) for each user **without** history and **with** history (each user opens 8 different pages first, as in the CR-01 measurement), and writes a JSON file `~/.cache/ptl-test/landing-<label>.json` with: the overflow (`document.documentElement.scrollHeight - innerHeight`), the bounding heights of `.ptl-r-hdr`, `.ptl-r-greet`, `.ptl-r-strip`, `.ptl-r-qa`, `.ptl-r-menu`, whether `.ptl-r-qa` and `.ptl-r-menu` scroll inside (`scrollHeight > clientHeight`) and the horizontal overflow (`scrollWidth - clientWidth`). It also records, at the widths **360, 400 and 768** (stacked layout, height 800), the same numbers plus the order of the regions (their top positions), and at **1024x768** the overflow. `--check <label>` is added in T07. The tool removes its users and shreds the password file also after an error and prints no password.
  3. Run `--measure before` on the unchanged build; write the table into `test-results.md` as Run C0 (baseline). It must agree with the CR-01 measurement of 2026-12-03 within 10 px (page height 1107 / 1136 / 877 with history); a larger difference is explained in the record.
  4. Counts snapshot before and compare after (no difference).
- **Test / pass rule:** the tool runs without an exception for the whole matrix; the JSON file exists; baseline recorded; counts equal; 0 temporary users left.
- **Undo:** `git restore` the new files. The tag `before-cr-01` stays (a tag is never deleted or altered).
- **Docs:** `test-results.md` Run C0, work log.

### T02 - Layout design and decision
- **Type:** AUTO
- **Status:** DONE
- **Goal:** One written design that the next tasks implement; no code yet.
- **Touches:** `docs/phases/cr-01-one-screen-landing/README.md` (section "Design"), `docs/decision-log.md`.
- **Do:**
  1. Read `core/assets/css/portal.css`, `core/assets/js/portal.js` and the generated markup of `ptl_portal_ui_pkg` (greeting, strip, Quick access, Menus, header). Write the design: (a) the fit-mode media query (rule above) and whether 1280x600 can fit with usable regions: compute the budget for 600 px (header 58 + band about 190 leaves about 330 px; Quick access and Menus must each keep a usable height of at least about 240 px and show at least the Continue card and 2 list rows, or 4 menu rows) and, if it cannot, write the proposal in the design and in the decision (alternatives: threshold `min-height: 640px`; a still smaller band below 680 px height; Most used hidden in short windows) and **do not force it**: the project lead decides before T03; (b) the main grid in fit mode: `main` height `100dvh` (with a `100vh` fallback) and `overflow: hidden`, rows header 58 / greeting / strip / columns `minmax(0, 1fr)`; (c) the compact top band: the greeting on one row with the counts (target at most 56 px), the strip with a smaller tile (target tile about 104 px high, strip at most 128 px; the strip keeps scrolling sideways); (d) the two columns each with `min-height: 0` and `overflow-y: auto` in their own region (`.ptl-r-qa`, the list part of `.ptl-r-menu`), no 460 px minimum height; the Menus header and the panel switch stay visible; (e) accessibility: each scroll area gets `tabindex="0"`, `role="region"` and an accessible name (set where the markup is generated), a visible focus ring from the theme token, `prefers-reduced-motion` respected; (f) the markup change needed (list it, so T04 changes only that); (g) which parameters stay (`RECENT_PAGE_COUNT` stays 7).
  2. Add a decision entry (next free `D-nnn`): fit mode, the 961 / 600 thresholds, the internal scroll areas, why the wireframe is changed for the landing page only, alternatives (a smaller viewport target; a page scroll with a sticky top band; hiding Most used).
  3. Clarify one point of CR-01 in the design and the decision: "phone layout unchanged" applies to the stacked layout below 961 px wide (360, 400, 768 px tested); a 1024 px wide window is in fit mode and is tested for **no page scroll** at 1024x768.
- **Test / pass rule:** the design lists every rule of the next tasks with a number; `python3 tools/check_docs_links.py README.md docs/guides/*.md` has no broken link.
- **Undo:** `git revert`.
- **Docs:** README design section, decision log.

### T03 - Compact top band
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Greeting and strip use at most about 190 px together (fit mode); nothing changes below 961 px.
- **Touches:** `core/assets/css/portal.css`, `core/assets/js/portal.js` only if needed (source files only; the version bump and the build are T06).
- **Do:**
  1. In the fit-mode media query: greeting and the three counts on one row; smaller heading; strip tile height about 104 px with the same content (icon, name, count) and the focus and hover styles kept; the strip stays a horizontal scroller with `scroll-snap`.
  2. No colour literal in the css (tokens only); no inline style; no change of the generated default-theme block.
  3. `core/tools/build-assets.sh` is **not** run here (T06 does it); the measurement of the new layout is T07.
- **Test / pass rule:** `bash core/tools/check_core.sh` PASS (C-09: no colour literal); the css parses (`npx --yes esbuild@0.28.2 core/assets/css/portal.css --minify --log-level=error > /dev/null`); the task lists every rule it added and states that each sits inside the fit-mode media query or does not change a rule that applies below 961 px.
- **Undo:** `git restore core/assets`.
- **Docs:** work log with the list of rules added.

### T04 - Page fits the viewport and the two areas scroll inside
- **Type:** AUTO
- **Status:** DONE
- **Goal:** In fit mode the page does not scroll; Quick access and Menus scroll inside their own areas and can be reached with the keyboard.
- **Touches:** `core/assets/css/portal.css`, `core/assets/js/portal.js` (only if needed), `core/database/packages/ptl_portal_ui_pkg.pkb` (and `.pks` only if a signature changes) for the attributes `tabindex="0"`, `role="region"` and `aria-label` of the two scroll areas.
- **Do:**
  1. CSS of design (b), (d), (e) of T02: main height from the viewport, columns with `min-height: 0` and internal `overflow-y: auto`, removal of `.mp{min-height:460px}` in fit mode only (the stacked layout keeps what it has today), focus ring for the scroll areas.
  2. Markup: the Quick access aside and the Menus panel list get the attributes of design (f) in the package (route R3: escaped markup only; all text through the existing `esc` / `attr` helpers); compile; apply with `python3 core/tools/upgrade_core.py` (the package is a code script and is applied again; C-07 compares the client data and must report "unchanged").
  3. Row-count rule: counts snapshot before and compare after.
- **Test / pass rule:** 0 invalid objects; `phase_03_db_tests.sql` 26 PASS (it tests the generated markup; if a test names the old markup, update its expected text in the same task and say so in the record); `bash core/tools/check_core.sh --with-snapshots` PASS; counts equal; the css still parses.
- **Undo:** `git restore core/assets core/database/packages`; `python3 core/tools/upgrade_core.py` applies the old package text again.
- **Docs:** work log; README design section ("as built").

### T05 - Behaviour check of the scroll areas in the source (no build yet)
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Find JS problems before the build: switching the panel resets the Menus scroll to the top, hover and search still work inside a scrolled area, the Quick access list keeps 7 recent rows.
- **Touches:** `core/assets/js/portal.js` (only if a problem is found), `docs/phases/cr-01-one-screen-landing/test-results.md`.
- **Do:**
  1. Read `portal.js` for the code that selects a panel, filters menus (search) and scrolls the strip; list every place that depends on the page height or the page scroll (for example `scrollIntoView`, `window.scrollTo`, sticky offsets, `getBoundingClientRect` against the window).
  2. Change only what the new layout breaks: when a different application panel is selected the Menus area scrolls back to the top; `scrollIntoView` is limited to the area (`block: 'nearest'`); sticky-offset code, if any, is not used in fit mode.
- **Test / pass rule:** `npx --yes esbuild@0.28.2 core/assets/js/portal.js --minify --target=es2018 --log-level=error > /dev/null` PASS; the task lists each place found and what was done (or "no change needed"); the browser test of T07 proves the behaviour.
- **Undo:** `git restore core/assets/js`.
- **Docs:** `test-results.md` (list of places), work log.

### T06 - Build, new static file version, import
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** The four applications serve the new css and js.
- **Touches:** `core/assets/VERSION` (1.3.1 to 1.4.0), `core/assets/dist/`, the static files and the file references of `core/apex/ptl-master`, `core/apex/ptl-portal`, `samples/demo/apex/demo-fin`, `samples/demo/apex/demo-inv` (as `core/tools/build-assets.sh` copies them and as their `application.apx` and `static-files.apx` name the versioned files).
- **Do:**
  1. Raise the version, run `core/tools/build-assets.sh`; update every file reference of the old version in the four applications (list them with `grep -rn "1\.3\.1" core/apex samples/demo/apex`; the old version files are removed from the application sources, not edited); `bash core/tools/check_core.sh`.
  2. `export PTL_SQLCL=<SQLcl 26.x of the VS Code extension>`; `bash core/tools/install_apex.sh --base 1100 --samples` (validate and import, master first); check `tools/logs/apex_import.log` for the 4 OK lines and the dictionary: 4 applications, aliases `PTL-MASTER`, `PTL-PORTAL`, `DEMO-FIN`, `DEMO-INV`; subscriptions: 0 components with `subscription_needs_refresh` = Yes.
  3. Counts snapshot before and compare after (no difference).
- **Test / pass rule:** 4 imports successful; 0 invalid objects; the portal answers HTTP 200 on its sign-in page; the served `portal.1.4.0.min.css` contains the fit-mode media query (the file is public: fetch it signed out and look for the query).
- **Undo:** `git restore core/ samples/`; import again with `core/tools/install_apex.sh --base 1100 --samples`.
- **Docs:** work log (files, version), README design section.

### T07 - Re-measure the matrix
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** Prove that the page fits at every size and that the stacked layout is unchanged.
- **Touches:** `tools/test/check_landing_fit.js` (`--check` mode), `test-results.md` (Run C1).
- **Do:**
  1. Add `--check <label>`: runs the measurement of T01 and applies the pass rules. For every viewport of the matrix that is inside fit mode (1366x650, 1366x768, 1366x620, 1440x780, 1440x900, 1536x730, 1280x600 unless T02 changed the rule for it, 1920x950, 1920x1080), for RAHUL, PRIYA and AMIT, with and without history: **overflow 0** (page height equals the viewport), no horizontal overflow, header 58 px, the top band (greeting + strip) at most 190 px, `.ptl-r-qa` and `.ptl-r-menu` fully inside the viewport, each at least 240 px high (usable) and scrolling inside (`scrollHeight > clientHeight`) where the content is longer (with history Quick access scrolls inside; Menus scrolls inside for an application with many menus). At 1024x768 overflow 0. At 360, 400 and 768 px wide the numbers equal the baseline `landing-before.json` (region order, heights within 4 px, horizontal overflow 0).
  2. Keyboard and zoom: the two scroll areas are reachable with Tab, show a focus ring (outline width at least 2 px) and scroll with PageDown / ArrowDown when focused; at a 683 px wide viewport (200% zoom on 1366) the layout is the normal scrolling page (the document scrolls, the areas do not).
  2b. Behaviour found in T05 (see Run C0b in `test-results.md`): scroll the Menus list of one application down, hover another tile and back: the list starts at the top; scroll Quick access down, trigger the live refresh (dispatch `visibilitychange` / `pageshow` after the 5 s minimum age), the scroll position of Quick access is kept; a click on a "Most used" row does not move the page (document `scrollTop` stays 0).
  3. Run it; write Run C1 with the full table; compare with Run C0.
  4. If a size fails, fix the css (a new build is T06 again: bump to `1.4.1`, rebuild, import), at most 2 fix attempts.
- **Test / pass rule:** every rule above PASS; 0 temporary users left; counts equal.
- **Undo:** none for the measurement; a failing fix is undone with `git restore`.
- **Docs:** `test-results.md` Run C1.

### T08 - Quality: axe, CSP, console, Lighthouse
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** No quality regression.
- **Touches:** `test-results.md` (Run C2).
- **Do:**
  1. `node tools/test/run_smoke.js` (axe on the landing page and the application pages, CSP events, console errors, server HTML without inline code). The region-height check of the smoke suite fails by design now (old expectation); note it and fix it in T09.
  2. `node tools/test/check_lighthouse.js`: sign-in and landing page, desktop and mobile: Accessibility 100, Best Practices 100, SEO 63 with only `is-crawlable` failing.
  3. axe on the landing page also at the fit-mode viewport 1366x650 with a scrolled Quick access area and a focused scroll area (rule `scrollable-region-focusable`: 0 violations) and at the 683 px wide viewport.
- **Test / pass rule:** axe 0 violations everywhere; 0 CSP events; no console error; Lighthouse as stated. Any difference from Run B2 of Phase 03b (`docs/phases/phase-03b-productization/test-results.md`) is explained or the task FAILS.
- **Undo:** none (read only apart from temporary users, counts rule).
- **Docs:** `test-results.md` Run C2.

### T09 - Update the tests and the regression
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** The standing tests describe the new layout and the whole regression passes.
- **Touches:** `tools/test/run_smoke.js` (region-height expectation), `tools/test/README.md`, `docs/phases/cr-01-one-screen-landing/test-results.md` (Run C3).
- **Do:**
  1. Replace the old expectation (58 / 100 / 203 / 301 / 460 at 1366 wide) in the smoke suite by the measured new values (tolerance 4 px) and a rule that the document does not scroll in fit mode; keep every other check.
  2. Add `check_landing_fit.js --check` to the regression list in `tools/test/README.md`.
  3. Run regression suite R completely; counts compare.
- **Test / pass rule:** every test of suite R PASS (smoke 55 or more, check_access 30, database scripts 124); nothing skipped or weakened; the changed expectation is recorded with its reason.
- **Undo:** `git restore tools/test`.
- **Docs:** `test-results.md` Run C3, work log.

### T10 - Documents
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** The change request, the specification and the phase documents describe what was built.
- **Touches:** `docs/change-requests.md` (CR-01 status and "as built"), `docs/05-functional-spec.md` (FR-09, FR-10, FR-12 layout notes), `docs/phases/phase-03-portal/README.md` (a "later change" note), `docs/guides/developer-guide.md` (one short section: fit mode and where its rules live), `docs/phases/cr-01-one-screen-landing/README.md` (as built), `docs/01-phase-plan.md` (status board), `docs/decision-log.md`.
- **Do:** write the as-built text with the real numbers of Run C1; mark the wireframe landing layout as superseded by CR-01 for the fit mode only; keep every link valid.
- **Test / pass rule:** `python3 tools/check_docs_links.py README.md docs/guides/*.md` PASS; `python3 tools/rename_module.py --dry-run` 0 files, 0 uncovered; `bash core/tools/check_core.sh` PASS.
- **Undo:** `git revert`.
- **Docs:** work log.

### T11 - Full regression, results and review checklist
- **Type:** AUTO
- **Status:** PENDING
- **Goal:** Everything that a machine can prove is proven; the project lead gets a short list.
- **Touches:** `test-results.md` (Run C4), `review-checklist.md` (new), README exit criteria, git tag `cr-01-ready`.
- **Do:**
  1. Run suite R again from a clean state, plus `bash core/tools/check_core.sh --with-snapshots`, `node tools/test/check_landing_fit.js --check final`, `node tools/test/check_lighthouse.js`, the counts compare against the snapshot of T01, a `git grep` for secrets (reviewed), 0 invalid objects, 0 `ZZ` users.
  2. Write Run C4 and `review-checklist.md` (items: scope respected, fit-mode rule, accessibility, no inline code, phone layout unchanged, version bump, tests, documents; doubts such as nested scrolling and the 961 / 600 thresholds).
  3. Update the README exit criteria; `git tag cr-01-ready` after the commit of this task.
- **Test / pass rule:** all tests PASS; counts equal; 0 invalid.
- **Undo:** none.
- **Docs:** all phase documents.

### T12 - Browser check in real Chrome, review signature and merge (the project lead)
- **Type:** STOP-USER
- **Status:** PENDING
- **Goal:** The only manual test: look at it on a real laptop screen, then decide and push.
- **Touches:** Nothing is changed by Claude Code.
- **Do:**
  - **Print these instructions and STOP.** In Chrome (Incognito, no extensions), base `https://<host>/ords/r/tiplerp/`:
  - 1. Sign in at `ptl-portal/login` as RAHUL (your own password) on the **1366x768 laptop**, browser maximised, zoom 100%. Check: the **page itself does not scroll** (no page scrollbar on the right edge); header, greeting with counts, the applications strip, Quick access (left) and Menus (right) are all visible; scroll the mouse wheel over Quick access and over Menus: each scrolls by itself; hover another tile: the Menus panel changes and starts at the top.
  - 2. Open **Finance and Accounts > Chart of Accounts**, press Back: Quick access shows the page as "Continue" and the list updates.
  - 3. Sign in as AMIT (20 tiles) and DCM_ADMIN (30 tiles): same checks; the strip scrolls sideways; still no page scroll.
  - 4. Repeat step 1 on a **1920x1080** screen or by making the window that size.
  - 5. Keyboard: Tab to Quick access and to Menus (a visible frame), scroll each with the arrow keys or PageDown.
  - 6. Zoom to 200%: the page becomes the normal scrolling page (no cut-off content). Use the F12 device toolbar at 360 px: layout as before CR-01.
  - 7. F12 Console: no red error. Press Back to a sign-in page and sign in as another user: the answer follows the new user (the Phase 03b fix still works).
  - 8. Open `docs/phases/cr-01-one-screen-landing/review-checklist.md`, read items and doubts, fill in reviewer name, date and decision.
  - 9. If the decision is PASS, in the terminal: switch to `main`, merge `cr-01` with `--no-ff` and the message "CR-01 closed", then push `main` with the tags (only you push; Claude Code prints the exact commands in T11). Then type `/next-step` for Phase 03c (its `tasks.md` is written on its own branch first).
  - Result template: `RAHUL 1366x768 no page scroll (Y/N)=` ; `Quick access and Menus scroll inside (Y/N)=` ; `AMIT and DCM_ADMIN ok (Y/N)=` ; `1920x1080 no page scroll (Y/N)=` ; `keyboard reaches both areas (Y/N)=` ; `200% zoom and 360 px ok (Y/N)=` ; `console clean (Y/N)=` ; `looks acceptable to the manager (Y/N, notes)=` ; `review decision (PASS/RETURN)=` ; `merged and pushed (Y/N)=`
- **Test / pass rule:** Checked by the results the project lead enters.
- **Undo:** Nothing to undo; RETURN reopens tasks.
- **Docs:** `test-results.md` Run C5, `review-checklist.md`, a decision log entry for the closure.
