# Phase 03c - Task list (the continuous runner reads this file)

| Item | Value |
|---|---|
| Phase | 03c Extensibility: session fixation (condition C2), authorization caching (doubt D8), authentication spikes AU-S1 to AU-S3, starter application, hooks, feature switches (D-089, D-090, D-091, D-094, D-098, D-099, D-110; plan: `docs/phases/phase-03b-productization/README.md` sections 7.6, 8, 9, 10) |
| Work branch | `phase-03c` (created from the merged `main` after CR-01); `main` receives 03c only when the project lead merges after T23 |
| Commits | one local commit per task, message `phase-03c Txx: <title>`, never pushed (the project lead pushes) |
| Status values | PENDING, DONE, FAILED, SKIPPED, MOVED (moved to another phase by a decision; T15 to T20 to Phase 05, D-127) |
| Types | **AUTO** = Claude Code does it and continues; **STOP-USER** = needs the project lead. Only **two** stops: **T08** (one batch: test identities, browser check of the session fix, D8 and spike decisions) and **T23** (final browser check and review) |
| Commands | `/next-step` (does the next task and continues), `/phase-status`, `python3 tools/phase_tasks.py` with `status`, `next`, `show` or `dry-run` (default file: the one named in `docs/phases/CURRENT`) |
| Failures | a failing test gets up to 2 fix attempts; then the task's Undo is run, the task is FAILED, a defect is written to `defects.md`, and the runner stops |

## What Phase 03c delivers
1. **C2 / D9 session fixation closed:** a second sign-in in the same browser gets a **new APEX session id** and keeps **no state** of the earlier user (or, if APEX 26.1 offers no clean way, a tested mitigation and the project lead's decision to finish it in Phase 08).
2. **D8 decided** with measured numbers: authorization results reset at sign-in (today) or checked on every request.
3. **Spikes AU-S1 to AU-S3** answered with PASS or FAIL and the fallback taken, so the shape of the starter application is fixed before it is built.
4. **`PTL-STARTER`** (id base + 3), `core/tools/new_app.py`, `core/tools/sync_apps.py` (check C-04 proves client pages untouched); **DEMO-FIN and DEMO-INV** rebuilt as copies of the starter.
5. **MOVED to Phase 05 (D-127) - Hooks:** `ptl_hook_point` (4 points: `POST_AUTH`, `BEFORE_MENU_BUILD`, `AFTER_PAGE_VISIT`, `GREETING_DATA`), `ptl_hook`, `ptl_hook_pkg` (allow-list `CLIENT_PREFIXES`, `ptl_` never allowed, fail open, `DENY_ON_ERROR` only for `POST_AUTH` and off by default); **check C-08** built and enabled in `check_core.sh`.
6. **MOVED to Phase 05 (D-127) - Feature switches:** `ptl_feature`, `ptl_feature_pkg`; defaults all on except `NOTIFICATIONS`; each switch enforced in the markup **and** on the server.

## Which spike needs which test identity (`test-identities.md`)
The identities are asked for **once**, in the batched stop T08, for this phase **and** Phase 03e, so that 03e does not need another stop for them.
| Spike | Phase | Identity needed | Without it |
|---|---|---|---|
| AU-S1 scheme switch in session | 03c | **none** to prove the mechanism (two custom schemes, T05); section 3 **generic OIDC** (Okta or Auth0) to prove it with a real external scheme (T09) | mechanism decided by T05; external part BLOCKED and repeated in 03e (AU-S4, AU-S5) |
| AU-S2 scheme settings at runtime, Web Credentials | 03c | **none** for the API search and the write-only credential test (T06); section 3 **generic OIDC** and the Web Credential `PTL_TEST_OIDC` (section 7) to prove that a changed value is used at the next sign-in (T09) | fallback F2 (setup script, D-095) |
| AU-S3 login name to portal user | 03c | **none** (own-table sign-in with an e-mail as login, T07); OIDC confirms it with a real e-mail identity (T09) | the `ptl_session_pkg` seam (built in 03b) |
| AU-S4 Entra and Google | 03e | sections 1 and 2 | generic OIDC route |
| AU-S5 groups claim | 03e | section 3 with the groups claim | user-info endpoint or no group mapping |
| AU-S6 SAML | 03e | section 4 | identity broker |
| AU-S7 LDAP | 03e | section 5 (optional, often BLOCKED) | identity broker |
| AU-S8 header method | 03e | none (simulated) | - |
| AU-S9 database accounts | 03e | section 6 | method not offered |
| AU-S10 sign-in page, logout | 03e | any one external provider | - |
**Required for 03c: sections 3 and 7 (OIDC provider and its Web Credential).** Everything else is asked in the same stop but may be answered BLOCKED or later.

## Rules every task obeys
1. **Scope:** only `ptl_` objects (and `zz` test objects) are created, changed or dropped; client data tables are never overwritten (D-087, upgrade rules 5.2); `DBTOOLS$MCP_LOG` never. Database changes go through **numbered upgrade scripts** (`core/database/upgrade/NNNN_*.sql`) and the runner `core/tools/upgrade_core.py`; a script that adds default rows declares `-- adds-rows: <table>` (D-107).
2. **Import only with `tools/apex_import.sh <app_id> <folder>`** (or `core/tools/install_apex.sh`, which calls it; SQLcl 26.x via `PTL_SQLCL`); never a raw `apex import`; ids only from `tools/apex_allowed_ids.txt` (starter = 1103). After a master import the subscribers are re-imported.
3. **Row-count rule (D-102):** `bash tools/test/counts.sh snapshot <label>` before any test that adds or removes rows, `compare <label>` after the cleanup; any difference is a FAIL. A test that changes a configuration row (a feature switch, a parameter) restores it exactly (value, `row_version`, audit columns), so check C-07 stays equal.
4. **Test users** are temporary `ZZ...` users from `tools/test/lib/users.js` (one random password in `~/.cache/ptl-test/`, shredded afterwards); real passwords are never used or printed. **Test identities:** no secret is ever written to a file, a commit, a log or the chat; secrets live only in APEX Web Credentials entered by the project lead; only static ids are referenced.
5. **Probes:** a spike may change the DEV applications or create `zz` objects only to try an option; whatever is not kept is removed in the same task (`git restore` plus re-import, drop of the `zz` objects) and the removal is verified (C-03, C-04, counts).
6. **No push**, no change outside the repository except `~/.cache/ptl-test/`, `~/dcm-backups/` and the scratch folders. Never edit `.claude/settings.json`, `tools/hooks/guard.py` or `tools/apex_import.sh`.
7. **Core stays clean (D-087):** no client name, colour literal outside the default theme, host, application id (except the install parameter default) or user name in `core/`; `bash core/tools/check_core.sh` passes after every task that touches `core/`. Core packages never reference a client object; a client rule is reached only through a hook.
8. Coding standard (CLAUDE.md section 5, page build rules section 7): business logic in packages, no inline CSS or JS, Content-Security-Policy without `unsafe-inline`, dynamic SQL only in `ptl_hook_pkg` (with `dbms_assert`, bind variables, savepoint, errors logged). Static files are versioned: a change of `portal.css` / `portal.js` goes with a new version in `core/assets/VERSION`.
9. Docs are updated in the same task (work-log entry per task with files and results; a decision in `docs/decision-log.md` for every design choice; `test-results.md` for every test run).

## Regression suite R (used in T14, T22 and wherever a task says "suite R")
**Since DEF-03c-03 suite R runs only through `bash tools/test/run_suite_r.sh <label> [--with-proof] [--with-lighthouse]`: any FAIL line or non-zero exit in any step fails the whole run and stops it (`tools/test/suite_gate.py`).**
Database scripts `phase_01_tests.sql` 24, `phase_02_db_tests.sql` 48, `phase_03_db_tests.sql` 26, `phase_03b_core_tests.sql` 26 (the new `phase_03c_tests.sql` moved to Phase 05 with T15 to T17, D-127) (all PASS); smoke suite S (`node tools/test/run_smoke.js`, 56 PASS before this phase); `check_access.js` (30 PASS before this phase, more after T03), `check_landing_fit.js --check`, `check_landing_axe.js`, `check_meta`, `check_login`, `check_login_error`, `check_identity`, `check_css_defaults`; `bash core/tools/check_core.sh --with-snapshots --with-apps` (C-08 stays SKIPPED until Phase 05, D-127); `core/tools/upgrade_proof.sh` whenever an upgrade script was added; `bash tools/check_upgrade_core.sh`; `python3 tools/check_docs_links.py`; `python3 tools/rename_module.py --dry-run` 0 changes; counts compare. A failing test is never skipped or weakened. A transient network error (ORA-17868, navigation timeout) is repeated once and recorded; it is not a pass.

## Rollback
`main` is untouched until the merge. One task: `git revert <task commit>`, then re-import (`core/tools/install_apex.sh --base 1100 --samples`) and, for a package, `python3 core/tools/upgrade_core.py`. A new table added by an upgrade script is removed only by the documented drop of its task's Undo (new empty `ptl_` tables only, before any client data is in them). Whole phase: the tag `before-03c` (T01) and the backup of T01 (`~/dcm-backups/<timestamp>/`, restore steps in its `RESTORE.md`; `restore_client_data.py` only on DEV, condition C1).

## Tasks

### T01 - Safe point, backup and baseline
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A safe point before the first database change, and the numbers of today.
- **Touches:** git tag `before-03c`, `~/dcm-backups/<timestamp>/`, `docs/phases/phase-03c-extensibility/test-plan.md` and `test-results.md` (new, from `docs/phases/_template/`), `defects.md` (new, empty).
- **Do:**
  1. `git tag before-03c` on the current commit (a new tag; never alter an existing one).
  2. `bash tools/backup/backup_all.sh`; verify the file count and the `RESTORE.md` of the new folder (as in 03b T41).
  3. Write `test-plan.md` with the test ids of this phase (SF session fixation, D8, AU spikes, ST starter, NA new_app, SA sync_apps, HK hooks, C8, FS feature switches, R regression) and the pass rule of each; tests are filled in by the tasks.
  4. Run suite R once as the baseline (Run P0) and `counts.sh snapshot p03c`.
- **Test / pass rule:** backup verified; suite R as before (56 smoke, 30 access, 124 database, check_core PASS); tag exists.
- **Undo:** remove the new files with `git restore`/`git clean` of this folder only; the tag and the backup stay.
- **Docs:** `test-results.md` Run P0, work log.

### T02 - Spike SF: session fixation in APEX 26.1 (condition C2, doubt D9)
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Know exactly what happens to the session at a second sign-in and which APEX 26.1 option fixes it.
- **Touches:** `docs/phases/phase-03c-extensibility/README.md` (section "Session fixation"), `test-results.md`, probes only (rule 5).
- **Do:**
  1. Reproduce with a script (puppeteer, temporary users): sign in as user A, note the session id (`pInstance` and the session cookie), press Back to the sign-in page, sign in as user B: record whether the session id, the cookie, `PTL_USER_NAME`, other application items, a page item set by A, collections and the old session URL survive.
  2. Evaluate the options and try each on DEV as a probe: (a) a built-in APEX 26.1 setting that gives a new session id at authentication (look in the APEXlang 26.1 inventory, `apex_applications` columns and the instance and application security attributes, for example session id rotation or "rejoin sessions"); (b) the sign-in page of the master: when the current session is already authenticated, end it (`apex_authentication.logout` or `apex_session.delete_session`) and show the sign-in page in a **new** session, keeping the `next` deep link; (c) the sign-in process: create a new session (`apex_session.create_session`) before `apex_authentication.login`; (d) rejoin sessions disabled so an old session id in a URL is never joined. Every option must work without inline code (CSP) and for the portal and every subscribed application.
  3. Write the result table (option, works Y/N, side effects: deep link, session sharing between applications, logout, Back button, CSP) and choose one option, or a mitigation if none gives a new id, in a decision entry.
- **Test / pass rule:** the reproduction is recorded; at least one option is proven on DEV to give a new session id with no state of A, or the decision states why none works and which mitigation is used. Probes not kept are removed (C-04 compare, counts equal).
- **Undo:** `git restore` the probe changes, re-import the applications from the repository, drop `zz` objects.
- **Docs:** README section, `test-results.md` Run P1, decision log, work log.

### T03 - Session fixation fix and tests
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Close condition C2 with the option chosen in T02, proven by tests that fail on the old build.
- **Touches:** the master sign-in page or its process / `ptl_auth_pkg` (only what T02 chose), `tools/test/check_access.js`, the applications (re-import).
- **Do:**
  1. Implement the chosen option in core (master and portal sign-in; subscribers re-imported); code in a package, no inline code.
  2. Extend `check_access.js` (section "switch in one session") for every imported application and both orders: (a) after Back and a sign-in as another user the **session id is new** (URL and cookie); (b) the new session has **no state of the earlier user**: `PTL_USER_NAME`, application items, a page item set by the earlier user, Quick access history, authorization results all belong to the new user; (c) the **old session id** in a URL leads to the sign-in page and shows nothing of the earlier user; (d) a first sign-in, a deep link through the sign-in page (`next`), logout and session sharing between the portal and the business applications still work.
  3. Prove the tests: run them against the build before the fix (planted: the fix commented out in a temporary copy, re-imported, then restored): the session-id checks must FAIL; then PASS with the fix.
  4. Suite R parts: smoke, `check_login`, `check_login_error`, `check_identity`, `check_meta`.
- **Test / pass rule:** the new checks PASS with the fix and FAIL without it; smoke 56 and the login checks PASS; counts equal; 0 `ZZ` users. If no option of T02 gives a new id after 2 attempts: the task is FAILED with a defect that proposes the mitigation and asks the project lead (T08) to move the rest to Phase 08 (D-110).
- **Undo:** `git revert` / `git restore` the changes and re-import.
- **Docs:** `test-results.md` Run P2, README "Session fixation", `docs/guides/developer-guide.md` (sign-in and sessions), review item for C2, work log.

### T04 - D8 measurement: authorization reset at sign-in or checked on every request
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Numbers for the decision of doubt D8 (Phase 03b review).
- **Touches:** a probe copy of the authorization scheme setting only (rule 5), `tools/test/measure_authz.js` (new), README section "Authorization caching".
- **Do:**
  1. Measure the server time of a page view of the portal home and a FIN menu page, 50 views each after a warm-up, with `ptl-has-app-access` and the other schemes evaluated **once per session** (today) and **on every page view** (probe): median and 95th percentile from `apex_workspace_activity_log.elapsed_time` (or the APEX debug log), and the number of extra SQL calls per view.
  2. Show the behaviour difference with a test: revoke a role of a signed-in temporary user; with "per session" the application opens until the next sign-in, with "every page view" it is refused at the next page.
  3. Write the recommendation with the numbers: if the median cost per view is below 5 ms, recommend "every page view" for `ptl-has-app-access` (revocation works at once) and keep the others per session; otherwise keep "per session" with the reset at sign-in (D-109). Mark the decision PROPOSED; the project lead confirms it in T08.
  4. Remove the probe; re-import.
- **Test / pass rule:** both modes measured and the revocation test shows the expected difference; probe removed (C-04 compare, counts equal).
- **Undo:** `git restore` the probe and re-import.
- **Docs:** README section, `test-results.md` Run P3, decision log (PROPOSED), work log.

### T05 - Spike AU-S1: start a non-current scheme from the sign-in page (switch in session)
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Prove or reject design D1 (one current scheme `ptl-user-login`; every other method a scheme in `PTL-MASTER` with `switchInSession`, started from a sign-in button) without an external provider.
- **Touches:** probes in `PTL-MASTER` and `PTL-PORTAL` (a second custom scheme `ptl-zz-switch-probe` that signs in a temporary user by a fixed rule), a sign-in button for it (no inline code), README section "Spikes".
- **Do:**
  1. Create the probe scheme with `switchInSession` on, subscribe it, add a button that starts it (APEX's request `APEX_AUTHENTICATION=<scheme name>` or the 26.1 equivalent).
  2. Check: the button starts the non-current scheme; after the sign-in the user lands on the requested deep link; FIN and INV open without a second sign-in (session sharing); logout ends the session; no CSP event.
  3. Record PASS or FAIL per point. **Pass rule of the spike:** all points PASS. **Fallback (FAIL):** the active scheme is made the current one per application by an API (checked in T06) or one sign-in page per scheme; the starter keeps the current scheme as its only subscribed scheme.
  4. Remove the probe scheme and button (rule 5); the external part runs in T09.
- **Test / pass rule:** every point has a recorded result and the decision (D1 or fallback) is written; probes removed and verified.
- **Undo:** `git restore` and re-import.
- **Docs:** README "Spikes" (AU-S1), `test-results.md` Run P4, work log.

### T06 - Spike AU-S2: scheme settings at runtime and write-only Web Credentials
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Know whether the provider settings can be data (changed without an import) and whether secrets can be written but never read.
- **Touches:** dictionary queries, a `zz` Web Credential probe, README section "Spikes".
- **Do:**
  1. Search the APEX 26.1 API packages the schema can execute (`all_procedures` / `all_arguments` of `APEX_*`, the APEX 26.1 API reference) for a supported call that changes authentication scheme attributes at runtime; check whether scheme attributes accept substitutions (`&ITEM.` of an application item or setting) for the discovery URL, client id, scope, issuer, SSO URL and certificate.
  2. Probe `apex_credential` with a credential `ZZ_PROBE_CRED`: create or set it with a client id and a fake secret; prove that no dictionary view or API returns the secret; remove it.
  3. Record PASS or FAIL. **Pass rule of the spike:** a value can be changed and is used at the next sign-in with no import (the "used at next sign-in" part needs the OIDC provider, T09), and the secret is not readable. **Fallback (FAIL):** F2 (D-095): provider settings are entered once by a setup script run by the developer; enabling, order, matching, JIT and groups stay on screens.
- **Test / pass rule:** API search documented with the calls found or "none"; the write-only test recorded; probe credential removed.
- **Undo:** drop the probe credential.
- **Docs:** README "Spikes" (AU-S2), `test-results.md` Run P4, work log.

### T07 - Spike AU-S3: the login name mapped to the portal user
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Decide whether the post-authentication step sets `APP_USER` to `ptl_user.user_name` or whether the `PTL_USER_NAME` seam (03b) carries the identity.
- **Touches:** a probe of the post-authentication procedure, `tools/test/check_identity.js`, README section "Spikes".
- **Do:**
  1. Probe: a temporary user signs in with the **e-mail** as login (own-table scheme, matching by e-mail); try `apex_custom_auth.set_user` (or the 26.1 equivalent) in the post-authentication procedure to set `APP_USER` to the matched user name.
  2. Check that the user sees exactly the data of the matched user: tiles, Quick access, menus, page visits written under the user name, activity and error logs, authorization schemes.
  3. Record PASS or FAIL. **Pass rule of the spike:** the check in step 2 passes. **Fallback (FAIL of setting `APP_USER`):** keep the seam (`ptl_session_pkg.get_user_name` reads `PTL_USER_NAME`), already built in 03b; extend `check_identity.js` with the e-mail login case.
- **Test / pass rule:** result recorded; `check_identity.js` extended and PASS; probe removed; counts equal.
- **Undo:** `git restore` and re-import.
- **Docs:** README "Spikes" (AU-S3), `test-results.md` Run P4, decision log (shape of the identity step), work log.

### T08 - Batch stop: test identities, browser check of the session fix, D8 and spike decisions (the project lead)
- **Type:** STOP-USER
- **Status:** DONE
- **Goal:** Everything that needs the project lead before the starter is built, in one stop.
- **Touches:** nothing is changed by Claude Code during the stop; afterwards `test-identities-result.md` (non-secret values only).
- **Do:**
  - **Print these instructions and STOP.**
  - **A. Test identities.** Print all sections of `test-identities.md` with its result template. **Required for this phase: section 3 (generic OIDC: a free Okta or Auth0 developer tenant) and its Web Credential `PTL_TEST_OIDC` (section 7).** Sections 1, 2, 4, 5, 6 are for Phase 03e; do them now if possible so 03e needs no stop for them, or answer BLOCKED / LATER. Never send a secret.
  - **B. Browser check of the session fix (T03)** in Chrome Incognito: sign in as RAHUL, open a FIN page; press Back to the sign-in page; sign in as PRIYA: the session number in the address bar is **different**, the page shows PRIYA's tiles and history only; paste the old address (with RAHUL's session number): the sign-in page appears; FIN opens or is refused exactly as PRIYA's roles allow. Console clean.
  - **C. Decisions:** read the README sections "Session fixation", "Authorization caching" and "Spikes"; confirm or change the D8 recommendation (T04) and the spike outcomes AU-S1 to AU-S3 (T05 to T07), which fix the shape of the starter.
  - Result template: `OIDC provider and Web Credential ready (Y/N/BLOCKED)=` ; `other identities (sections 1,2,4,5,6: Y/LATER/BLOCKED each)=` ; `non-secret values (template of test-identities.md)=` ; `new session id after the second sign-in (Y/N)=` ; `no data of the earlier user (Y/N)=` ; `old session address shows sign-in (Y/N)=` ; `console clean (Y/N)=` ; `D8 decision (per session / every page view)=` ; `AU-S1 to AU-S3 outcomes accepted (Y/N, notes)=`
- **Test / pass rule:** the filled template is returned; Claude Code records it (non-secret values only) and marks missing identities BLOCKED.
- **Undo:** nothing to undo.
- **Docs:** `test-identities-result.md`, `test-results.md` Run P5, decision log (D8 final, session fix accepted), work log.
- **Result (2026-12-05):** identities LATER (OIDC BLOCKED for 03c, external spike part to 03e); browser check B **deferred to T23**; D8 every page view and AU-S1 to AU-S3 accepted (D-123); DEF-03c-02 fixed in 03c by T08a (D-124).

### T08a - DEF-03c-02: sign-out ends the session on the server
- **Type:** AUTO
- **Status:** DONE
- **Goal:** After sign-out the session no longer exists on the server; the old cookie with the old session id shows the sign-in page in every application (D-123, defect DEF-03c-02).
- **Touches:** `ptl_session_pkg` (or `ptl_auth_pkg`), the sign-out entry of the master and its subscribers (portal, DEMO-FIN, DEMO-INV; the starter inherits it), `tools/test/check_access.js` (section "sign-out"), `tools/test/lib/session.js`, the smoke check "sign out ends the session".
- **Do:**
  1. Find why `apex_authentication.logout` leaves the session row (logout URL of the scheme, session sharing cookie, the call used by the user menu) and record it.
  2. Write the tests first: for the portal and every business application, sign in, note the session id and cookie, sign out; then (a) the session row is gone from `apex_workspace_sessions`; (b) a fresh browser with the old cookie and the old session id in the URL shows the sign-in page and nothing of the user; (c) the other applications of the shared session are also signed out. Prove they FAIL on the current build.
  3. Fix in core (package call, no inline code, D-087): the sign-out ends the session with `apex_session.delete_session` (or the APEX setting found in step 1), commits and redirects to the sign-in page; used by every sign-out entry.
  4. Run: the new checks PASS; `check_access.js`, smoke, `check_login`, `check_login_error`, `check_identity`, `check_meta`; `check_core.sh --with-snapshots --with-apps`; counts equal; 0 `ZZ` users.
- **Test / pass rule:** the new sign-out checks FAIL on the old build and PASS with the fix; the listed suites PASS; counts equal.
- **Undo:** `git restore` / `git revert`, re-apply the previous package with the runner (`--mark-rolled-back`), re-import.
- **Docs:** defect DEF-03c-02 FIXED, README "Session fixation" (sign-out), `docs/guides/developer-guide.md` section 10, `test-results.md` Run P5b, work log, morning checklist (browser step for T23).

### T09 - Spikes with the real OIDC provider, D8 applied, starter shape fixed
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Finish AU-S1 to AU-S3 with a real external scheme and write the decision that fixes the starter's authentication shape.
- **Touches:** a probe OIDC scheme in `PTL-MASTER` using the Web Credential `PTL_TEST_OIDC` (removed afterwards unless the decision keeps a disabled template of it), the authorization scheme setting if D8 changed it, README "Spikes".
- **Do:**
  1. If the OIDC provider is ready: AU-S1 with the OIDC scheme (button, deep link, session sharing, logout); AU-S2 change one setting (for example the scope or the discovery URL) by the method found in T06 and show it is used at the next sign-in; AU-S3 with a real e-mail identity matched to a temporary user. If it is BLOCKED: record BLOCKED, keep the T05 to T07 results and carry the external part to 03e.
  2. Apply the D8 decision of T08 (only when it differs from today; re-import; revocation test from T04 PASS).
  3. Write the decision "starter authentication shape" (current scheme, switchable schemes or fallback, identity step, where settings live).
- **Test / pass rule:** each spike PASS, FAIL with its fallback, or BLOCKED is recorded; `check_access`, `check_login`, `check_identity` PASS; probes removed; counts equal.
- **Undo:** `git restore`, re-import, remove the probe scheme.
- **Docs:** README "Spikes", decision log, `test-results.md` Run P6, work log.

### T10 - Starter design and spikes ST-S1 to ST-S3
- **Type:** AUTO
- **Status:** DONE
- **Goal:** One written list of what the core owns inside a business application, proven to be rewritable.
- **Touches:** `core/apex/ptl-starter/starter-manifest.json` (new), README section "Starter".
- **Do:**
  1. Write the manifest: core-owned application attributes (authentication, authorization, css and js file urls, security headers, subscriptions, `PTL_STARTER_VERSION` setting), Page 0, pages `LOGIN` and `CHANGE_PASSWORD`, the core static files; client-owned: name, alias, id, `APP_CODE`, every other page and component.
  2. ST-S1: rewrite only the core-owned properties of a copy of `application.apx` and the core pages, validate and import, with a client page untouched (hash). ST-S2: a copy with a new id and alias imports with no stray application and with subscriptions to the master id. ST-S3: static files copied per application are refreshed from `core/assets/dist`. Fallback if block-level rewriting fails: split core-owned content into separate files and rewrite whole files only.
- **Test / pass rule:** the three spikes PASS (or the fallback is taken and written); no stray application (`apex_applications` list equals the allowed ids); counts equal.
- **Undo:** `git restore`; re-import the applications.
- **Docs:** README "Starter", decision log (manifest and fallback), `test-results.md` Run P7, work log.

### T11 - Build `PTL-STARTER`
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The core starter application exists in source and in APEX (id base + 3), not registered in `ptl_app` and granted to nobody.
- **Touches:** `core/apex/ptl-starter/` (new), `core/tools/install_apex.sh` (imports it), `core/tools/render_apex.py` if needed.
- **Do:**
  1. Build the starter with the shape of T09 and the manifest of T10: subscriptions to the master (authentication, `ptl-has-app-access`, header item and computation, application processes), `APP_CODE` setting, Page 0 with the shell region placeholder (Phase 04 fills it), `LOGIN`, `CHANGE_PASSWORD`, a placeholder `HOME`, security headers, the core css and js lists and static files, page-visit logging.
  2. Import with `install_apex.sh` (validate first); check the dictionary (subscriptions, 0 components needing refresh) and that `ptl_app` has no row for it.
  3. Browser check by script: the starter's `HOME` opens for a temporary user only through the access rules (refused, because it is granted to nobody); axe 0 and CSP clean on its sign-in page.
- **Test / pass rule:** validation and import OK; dictionary checks PASS; `check_core.sh` PASS (C-09: no client name in the starter); counts equal.
- **Undo:** `git restore` the folder; the imported application stays unused (no delete of an application without the project lead).
- **Docs:** README "Starter", `docs/guides/install-guide.md` (the starter is imported by `install_apex.sh`), `test-results.md` Run P8, work log.

### T12 - `core/tools/new_app.py`
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A business application is made from the starter with one command.
- **Touches:** `core/tools/new_app.py` (new), `core/tools/test/` (tests).
- **Do:**
  1. `new_app.py --code FIN --name "..." --alias X-FIN --id 1110 --client <code> [--out <folder>] [--import] [--register]`: copies the starter source, sets id, alias, name, `APP_CODE`, a new random checksum salt and `PTL_STARTER_VERSION`; validates; `--import` calls `tools/apex_import.sh` (refused for an id outside the allowed list or an id already used by another alias); `--register` inserts the `ptl_app` row only when missing (never updates).
  2. Tests in a temporary folder: the copy validates; id, alias, name, `APP_CODE` and salt are set; two copies have different salts; an id outside the allowed list and a duplicate alias are refused; the core starter source is unchanged.
- **Test / pass rule:** the tool tests PASS; no import of a test copy into APEX (imports are proven with DEMO-FIN and DEMO-INV in T14); `check_core.sh` PASS.
- **Undo:** `git restore` the new files.
- **Docs:** `docs/guides/developer-guide.md` (new business application), `test-results.md` Run P9, work log.

### T13 - `core/tools/sync_apps.py` and check C-04
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Client applications follow a core upgrade in their core-owned parts only.
- **Touches:** `core/tools/sync_apps.py` (new), `core/tools/c04_allowlist.txt` (core-owned paths from the manifest), tests.
- **Do:**
  1. `--check`: compares each client application with the starter manifest, the dictionary (`subscription_needs_refresh`) and the static file versions; reports drift; exit 1 on drift. `--apply`: rewrites only the core-owned parts, refreshes the copied static files, validates and optionally imports; client pages never touched.
  2. Tests in temporary copies: planted drift (an old css version, a changed security header, a changed Page 0) is reported and repaired by `--apply`; a planted change in a client page stays exactly as it was (hash); a client page added by hand stays.
- **Test / pass rule:** the tool tests PASS; C-04 (`check_c04_apps.sh`) compares the export before and after `--apply` on a copy: only manifest paths differ.
- **Undo:** `git restore` the new files.
- **Docs:** `docs/guides/developer-guide.md` (core upgrade of client applications), `test-results.md` Run P10, work log.

### T14 - DEMO-FIN and DEMO-INV rebuilt as copies of the starter
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The two demo applications are real starter copies; nothing changes for the users.
- **Touches:** `samples/demo/apex/demo-fin/`, `samples/demo/apex/demo-inv/`, the imported applications 1110 and 1112.
- **Do:**
  1. `counts.sh snapshot p03c14` and `check_c04_apps.sh snapshot p03c14`.
  2. Make each with `new_app.py` (same id, alias, name, `APP_CODE`), then move the generated placeholder pages and their menus into the copy as client-owned pages (`generate_placeholder_pages.py`); `sync_apps.py --check` reports no drift.
  3. Import with `install_apex.sh --base 1100 --samples`; `ptl_app` rows unchanged (no new row, no update).
  4. Suite R.
- **Test / pass rule:** suite R PASS (access matrix unchanged, smoke 56 or more, landing checks); C-04 differences only in manifest paths and the expected starter additions (listed in `test-results.md`); counts equal; `sync_apps.py --check` exit 0.
- **Undo:** `git revert` the commit and re-import the old sources.
- **Docs:** `samples/` README, `test-results.md` Run P11, work log.

### T15 - Feature switches: table, seed and package
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** `ptl_feature` and `ptl_feature_pkg.is_enabled(code)` exist through the upgrade runner.
- **Touches:** `core/database/upgrade/0002_feature_switches.sql` (new; `-- adds-rows:` declared), `core/database/packages/ptl_feature_pkg.pks/.pkb`, `core/database/ptl_table_owner.csv` (class K), `snapshot_client_data.sql` (C-07 manifest), `phase_03c_tests.sql` (new).
- **Do:**
  1. Table `ptl_feature` (standards: id from a sequence, unique `feature_code`, audit columns, `row_version`; `name`, `description`, `is_enabled`, `default_enabled`, `depends_on`); seed by merge-insert only: `QUICK_ACCESS`, `RECENT_PAGES`, `MOST_USED`, `GLOBAL_SEARCH`, `NOTIFICATIONS` (off, D-098), `THEME_CUSTOMIZER`, `THEME_SWITCHER` (CR-02: users may pick a theme and a mode; off locks everyone to the company theme), `MENU_CUSTOMIZE_DIALOG`, `HOOKS_ENABLED`; all others on.
  2. `ptl_feature_pkg.is_enabled` (cached with the configuration cache, unknown code = error logged and false) and `set_enabled` for the Admin Console later.
  3. Run the runner; C-05, C-06, C-07 (declared additions only), `upgrade_proof.sh`; a second runner run is "nothing pending".
- **Test / pass rule:** `phase_03c_tests.sql` FS-01.. PASS (defaults, unknown code, cache); check_core with snapshots PASS; upgrade proof PASS; counts: only the declared new rows.
- **Undo:** documented drop of the new empty table, sequence and package, and removal of the `ptl_install_version` rows of this script by the runner's documented undo (the table holds no client data yet).
- **Docs:** README "Feature switches", `test-results.md` Run P12, work log.

### T16 - Hooks: tables, hook points and the `CLIENT_PREFIXES` parameter
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** The registry exists with the four fixed hook points.
- **Touches:** `core/database/upgrade/0003_hooks.sql` (new; `-- adds-rows:` declared), registry csv (`ptl_hook_point` R, `ptl_hook` K), C-07 manifest.
- **Do:**
  1. `ptl_hook_point` seeded with `POST_AUTH`, `BEFORE_MENU_BUILD`, `AFTER_PAGE_VISIT`, `GREETING_DATA`; `ptl_hook` (hook point, procedure name, sequence, enabled, `on_error` with `CONTINUE` default and `DENY_ON_ERROR` allowed only for `POST_AUTH` by a check constraint, failure counter, last error, last elapsed time); parameter `CLIENT_PREFIXES` (core default empty; the DCM client file sets `dcm_`) and `HOOK_MAX_FAILURES`, `HOOK_SLOW_MS`.
  2. Runner, C-05, C-06, C-07, upgrade proof.
- **Test / pass rule:** `phase_03c_tests.sql` HK-01.. (constraints: `DENY_ON_ERROR` refused for another point; unique keys) PASS; check_core with snapshots PASS; upgrade proof PASS.
- **Undo:** documented drop of the new empty tables and removal of the new parameter rows (merge-inserted by this script only).
- **Docs:** README "Hooks", `test-results.md` Run P13, work log.

### T17 - `ptl_hook_pkg`: validation and the safe call
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** A hook is called safely: allow-listed, fail open, never breaking the core flow.
- **Touches:** `core/database/packages/ptl_hook_pkg.pks/.pkb`, a test hook package `zz_hook_probe_pkg` (test only, dropped afterwards), `phase_03c_tests.sql`.
- **Do:**
  1. `validate(p_procedure)`: prefix in `CLIENT_PREFIXES` (`ptl_` never), `dbms_assert.qualified_sql_name`, exists in the current schema, exact signature `(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob, p_result_json out clob)`.
  2. `run(p_hook_code, p_user_name, p_context_json)`: returns the merged result; for every enabled hook of the point in sequence: validate again, `savepoint`, `execute immediate` with bind variables, elapsed time measured, slow hook logged; on error: rollback to the savepoint, `ptl_log_pkg.log_error`, failure counter, auto-disable after `HOOK_MAX_FAILURES` in a row; **fail open** (`CONTINUE`), except `POST_AUTH` with `DENY_ON_ERROR`, which returns deny; nothing runs when `HOOKS_ENABLED` is off; no commit.
  3. Tests with the probe package (the test adds `zz_` to `CLIENT_PREFIXES` and restores the row exactly): allowed call, refused prefix (`ptl_`, unknown), wrong signature, raising hook (core flow continues, error logged, counter), auto-disable, `DENY_ON_ERROR` on `POST_AUTH` only, master switch off, a hook's own DML rolled back on error.
- **Test / pass rule:** HK tests PASS; C-01 and C-02 PASS (core references no client object; the dynamic call is the only exception, D-089); probe package and its rows removed; counts equal.
- **Undo:** `git restore`; drop the probe package; re-apply the previous package version (none: drop the new package).
- **Docs:** README "Hooks", `docs/guides/developer-guide.md` (writing a client hook), `test-results.md` Run P14, work log.

### T18 - Hook points wired into the core flows
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** The four points are called where the plan says, and a hook can only hide, never grant.
- **Touches:** `ptl_auth_pkg` (`POST_AUTH` after identity matching), the menu build in `ptl_portal_pkg` / `ptl_portal_ui_pkg` (`BEFORE_MENU_BUILD`: the result may only hide menus and categories; the core re-checks each code against the user's access), the page-visit logging (`AFTER_PAGE_VISIT`), the greeting (`GREETING_DATA`: escaped by the core, at most a configured number of items), sample hooks in `samples/demo/hooks/` (demo only).
- **Do:**
  1. Wire the four calls; a hook that returns invalid JSON or an unknown code is logged and ignored.
  2. Browser and database tests with a probe hook per point: `POST_AUTH` deny with a message; `BEFORE_MENU_BUILD` hides a menu, and an attempt to add a menu the user may not see has no effect; `AFTER_PAGE_VISIT` called once per visit; `GREETING_DATA` shows escaped figures (an XSS string is shown as text); a raising hook at each point leaves the page working (fail open); axe 0 and CSP clean on the landing page with the greeting figures.
- **Test / pass rule:** the tests PASS; with no hook registered the smoke suite is unchanged (56); probes removed; counts equal.
- **Undo:** `git revert`; re-apply the previous package versions with the runner.
- **Docs:** README "Hooks", developer guide, `test-results.md` Run P15, work log.

### T19 - Check C-08 built and enabled
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** `check_core.sh` checks every enabled hook; no SKIPPED line remains.
- **Touches:** `core/tools/check_c08_hooks.sh` (new), `core/database/tests/check_c08_hooks.sql`, `core/tools/check_core.sh`, the self-test.
- **Do:** C-08 fails when an enabled `ptl_hook` row names a procedure that does not exist, has another signature, or has a prefix outside `CLIENT_PREFIXES` (or `ptl_`). Planted rows (temporary, removed) prove each failure; `check_core.sh` runs C-08 in the default set.
- **Test / pass rule:** C-08 PASS on the clean schema and FAIL on each planted row; `check_core.sh --with-snapshots` all PASS with no SKIPPED; counts equal.
- **Undo:** `git restore`.
- **Docs:** `docs/phases/phase-03b-productization/README.md` 5.5 note "C-08 as built (03c)", CLAUDE.md section 11 (C-08 no longer "follows with 03d"), `test-results.md` Run P16, work log.

### T20 - Feature switches enforced in the markup and on the server
- **Type:** AUTO
- **Status:** MOVED
- **Moved:** to Phase 05 (Admin Console) by D-127 (2026-12-05); the text below is kept as the plan for Phase 05.
- **Goal:** Each switch removes its feature completely: no markup, no working endpoint, a correct layout.
- **Touches:** `ptl_portal_ui_pkg`, `ptl_portal_pkg`, the portal application processes (`PTL_MENU_SEARCH`, save-preference callback, live refresh), `core/assets/css/portal.css` and `portal.js` (Menus full width when Quick access is off; version 1.5.0), `tools/test/check_features.js` (new).
- **Do:**
  1. Enforce: `QUICK_ACCESS` (region not rendered, Menus full width, live-refresh script does not start), `RECENT_PAGES`, `MOST_USED`, `GLOBAL_SEARCH` (no search box, no search data attributes, `PTL_MENU_SEARCH` returns nothing), `NOTIFICATIONS` (no bell), `MENU_CUSTOMIZE_DIALOG` (save-preference callback refuses; the dialog itself comes with Phase 04), `THEME_CUSTOMIZER` and `THEME_SWITCHER` (CR-02; both are enforced when their screens and the switcher are built in Phase 05; recorded, with the reserved entry of Phase 04), `HOOKS_ENABLED` (T17).
  2. `check_features.js`: for each switch off (then restored exactly, rule 3): the HTML has no trace of the region, the endpoint refuses, no console error, axe 0, CSP clean, no page scroll in fit mode (CR-01 rule) and the stacked layout correct; with all defaults the page equals today's (smoke 56, landing fit unchanged except `NOTIFICATIONS`).
- **Test / pass rule:** `check_features.js` all PASS; landing fit and axe PASS; smoke PASS; counts and C-07 equal.
- **Undo:** `git revert`, rebuild the previous static file version, re-import.
- **Docs:** README "Feature switches", `docs/05-functional-spec.md` (switch per feature), developer guide, `test-results.md` Run P17, work log.

### T21 - Documents
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Every document matches the built state.
- **Touches:** phase README "As built" and exit criteria, `docs/guides/developer-guide.md`, `docs/guides/install-guide.md`, `docs/01-phase-plan.md`, `docs/05-functional-spec.md`, CLAUDE.md (only where a rule changed, for example C-08 active), `tools/test/README.md`.
- **Do:** update; record the open items for later phases (feature switches, hooks and C-08 with their Admin Console screens in Phase 05, D-127; external identity spikes in 03e; condition C1 in 03d; new phase order 03c, 04, 05, 06, 03d, 03e, 07, 08).
- **Test / pass rule:** `check_docs_links.py` PASS; rename dry run 0; `check_core.sh` PASS.
- **Undo:** `git restore`.
- **Docs:** work log.

### T22 - Full regression, results and review checklist
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Everything that a machine can prove is proven; the project lead gets a short list.
- **Touches:** `test-results.md` (Run P18), `review-checklist.md` (new), README exit criteria, git tag `phase-03c-ready`.
- **Do:**
  1. Suite R from a clean state with `check_core.sh --with-snapshots --with-apps` (C-08 SKIPPED until Phase 05), `upgrade_proof.sh` (if an upgrade script was added), `check_lighthouse.js`, counts compare against `p03c` (only declared new rows), a `git grep` for secrets (reviewed), 0 invalid objects, 0 `ZZ` users and objects.
  2. Write Run P18 and `review-checklist.md` (items: C2 closed, DEF-03c-02 sign-out fixed, D8 decided, spikes recorded, starter and tools, C-04, upgrade rules, quality, documents, scope moved to Phase 05 by D-127; doubts).
  3. Update the README exit criteria; `git tag phase-03c-ready` after the commit of this task.
- **Test / pass rule:** all tests PASS; counts as expected; 0 invalid.
- **Undo:** none.
- **Docs:** all phase documents.

### T23 - Browser check in real Chrome, review signature and merge (the project lead)
- **Type:** STOP-USER
- **Status:** PENDING
- **Goal:** The final manual check, the decision and the push.
- **Touches:** Nothing is changed by Claude Code.
- **Note (2026-12-05, D-130):** the browser steps of this task are done by the project lead once, together with the demo, from `docs/phases/demo-ready/final-browser-checklist.md`; the review is signed then.
- **Do:**
  - **Print these instructions and STOP.** In Chrome (Incognito, no extensions):
  - 1. Sign in as RAHUL, PRIYA, AMIT and DCM_ADMIN: tiles, Quick access and Menus as before; DEMO-FIN and DEMO-INV open as their access allows (the starter copies).
  - 2. Session (also the browser check B of T08, deferred here by D-123): sign in as RAHUL, open a FIN page; Back to the sign-in page, sign in as PRIYA: new session number, PRIYA's tiles and history only; paste the old address (RAHUL's session number): the sign-in page appears; FIN opens or is refused as PRIYA's roles allow. Sign out (T08a): paste the address of before the sign-out: the sign-in page appears.
  - 3. (Feature switches moved to Phase 05 by D-127; no step here.)
  - 4. F12 Console: no red error.
  - 5. Read `review-checklist.md`, fill in reviewer, date and decision.
  - 6. If PASS: merge `phase-03c` into `main` with `--no-ff` and push with the tags (Claude Code prints the exact commands in this stop).
  - Result template: `four users ok (Y/N)=` ; `demo apps ok (Y/N)=` ; `new session id, no earlier data (Y/N)=` ; `sign-out: old address shows sign-in (Y/N)=` ; `console clean (Y/N)=` ; `review decision (PASS/PASS WITH CONDITIONS/RETURN)=` ; `merged and pushed (Y/N)=`
- **Test / pass rule:** Checked by the results the project lead enters.
- **Undo:** Nothing to undo; RETURN reopens tasks.
- **Docs:** `test-results.md` Run P19, `review-checklist.md`, a decision log entry for the closure.
