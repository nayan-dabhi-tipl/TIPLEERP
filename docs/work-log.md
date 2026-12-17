# Work log

One entry per working session. Newest at the bottom. Say what was done, by whom, and which files changed.

## 2026-12-02 - Wireframe and approval (pre-phase)

- Built the clickable HTML wireframe of the portal: login with four sample users, landing page (application strip,
  hover menus, Quick access), application shell with menu customize dialog (Top, Left, Right; icon and label,
  label only, icon only), theme customizer with presets, logo upload, responsive layout with report cards.
- Colours taken from www.dcmshriram.com: charcoal `#1c1f24`, brand blue `#0090c9`, text `#383838`, grey `#d9d9d9`.
- Client approved the wireframe. Saved as `docs/reference/wireframe-dcm-erp-landing.html`.

## 2026-12-02 - Phase 00 environment setup (in progress)

- Workspace TIPLERP and schema WKSP_TIPLERP created on Autonomous Database (ap-mumbai-1). APEX version 26.1.5.
- VS Code cloud wallet connection failed with "username or password is incorrect"; cause and fixes recorded in
  `docs/04-environment-setup.md` section 3.1.
- Connected through SQL Developer desktop and APEX SQL Workshop.
- `v$instance` not accessible to the schema (ORA-00942); database version check changed to `v$version`.

## 2026-12-02 - Phase 01 database foundation (built)

- Created repository layout, `CLAUDE.md`, `.gitignore`, README and documents 00 to 05, decision log, work log.
- Created 15 table bundles in `database/ddl/tables/`.
- Created packages `dcm_log_pkg`, `dcm_config_pkg`, `dcm_portal_pkg` in `database/packages/`.
- Created seed data from the wireframe in `database/data/` (30 apps, 280 menus, 26 theme tokens, 11 parameters,
  5 categories, 3 positions, 3 styles, 4 roles, 65 role grants, 4 users).
- Created `database/install/install_phase_01.sql`, `uninstall_phase_01.sql` and `database/tests/phase_01_tests.sql`.
- Next: install in WKSP_TIPLERP, run tests, record results in `docs/phases/phase-01-database/test-results.md`.

## 2026-12-02 - Environment check

- Connected to TIPLERP through the SQLcl MCP server. `apex_release.version_no` = 26.1.5; current schema = WKSP_TIPLERP.
- Confirmed database version 19.33.0.1.0 (19c Enterprise Edition) and recorded it as D-013 in `docs/decision-log.md`.
- Files: `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 01 install and Run 1

- Added the Git remote line to section 2 of `CLAUDE.md`.
- Ran `database/install/install_phase_01.sql` as WKSP_TIPLERP through the SQLcl MCP server: 15 tables, 3 package specs,
  2 package bodies and all seed data installed; `dcm_portal_pkg` body had a compile error (DEF-01-01).
- Ran `phase_01_tests.sql` (Run 1): aborted with ORA-04063, no test could be evaluated.
- Fixed DEF-01-01 in `database/packages/dcm_portal_pkg.pkb` (`log_page_visit`: menu id read into a local variable
  before the insert). The fix is not compiled or tested yet.
- Run 2 is blocked: the SQLcl MCP session lost its database connection after the failed test run.
- Opened DEF-01-02: the install script does not stop on a PL/SQL compile error (not fixed).
- Files: `CLAUDE.md`, `database/packages/dcm_portal_pkg.pkb`, `docs/phases/phase-01-database/test-results.md`.

## 2026-12-02 - Phase 01 Run 2

- DEF-01-02: `database/install/install_phase_01.sql` no longer uses `whenever sqlerror exit`; added `show errors` after
  each package spec and body and a final block that raises ORA-20900 on any invalid DCM object (D-014). README section 6
  updated. Tested with all objects valid and with a temporary invalid procedure (dropped afterwards).
- Reviewed the three package bodies for private routines called inside SQL: none besides DEF-01-01.
- Recompiled `dcm_portal_pkg` spec and body: no errors, 89 of 89 DCM objects valid.
- Ran `phase_01_tests.sql` (Run 2): DB-01 to DB-22 all PASS. DB-23 (reviewer checklist) and DB-24 (manual) not run yet.
- Index SYS_C0055865 belongs to `DBTOOLS$MCP_LOG` (SQLcl MCP server), not to a DCM table; no change.
- Files: `database/install/install_phase_01.sql`, `docs/phases/phase-01-database/README.md`,
  `docs/phases/phase-01-database/test-results.md`, `docs/decision-log.md`, `docs/work-log.md`,
  `docs/phases/phase-01-database/README.md`, `docs/01-phase-plan.md`.

## 2026-12-02 - Phase 01 Run 3 (clean re-install)

- Ran `uninstall_phase_01.sql` in DEV: 0 DCM objects left, 0 in the recycle bin.
- Ran `install_phase_01.sql` from scratch: no errors, "No errors." after every package unit, no ORA-20900,
  89 of 89 DCM objects valid, all seed scripts merged.
- Ran `phase_01_tests.sql` (Run 3): DB-01 to DB-22 all PASS. DB-23 and DB-24 still open.
- Files: `docs/phases/phase-01-database/test-results.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 01 DB-24

- Ran manual test DB-24 in DEV: `dcm_config_pkg.set_value` changed COMPANY_NAME to a test value, committed,
  re-ran `database/data/dcm_config_param_data.sql`: the value was kept (PASS). Set COMPANY_NAME back to "DCM Shriram"
  and committed. `row_version` of that row is now 4 because the seed merge touches matched rows.
- Remaining for phase 01: DB-23 (reviewer checklist).
- Files: `docs/phases/phase-01-database/test-results.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 01 OBS-01-01, Run 4 and review checklist

- OBS-01-01: added a null-safe `where decode(...)` clause to the matched update of 367 merge statements in 10 seed
  scripts in `database/data/` (D-015). Re-ran all seed scripts twice: `row_version` unchanged; a real change is still
  applied (+1). Only `dcm_role_app_data.sql` and `dcm_user_role_data.sql` were not changed (insert only).
- Tests of this change left two edited rows in DEV, so DEV was cleanly re-installed (uninstall, install) with the new
  scripts; after two more seed runs every seeded row is at `row_version` 1.
- Ran `phase_01_tests.sql` (Run 4): DB-01 to DB-22 PASS.
- Created `docs/phases/phase-01-database/review-checklist.md` for DB-23: 17 items of section 8 of the standard with
  evidence per file, self-check done, 2 items marked DOUBTFUL and 5 doubts listed. Not signed: a human reviewer must.
- Files: `database/data/*.sql` (10 files), `docs/phases/phase-01-database/review-checklist.md`,
  `docs/phases/phase-01-database/test-results.md`, `docs/decision-log.md`, `docs/work-log.md`,
  `docs/phases/phase-01-database/README.md`.

## 2026-12-02 - Phase 01 closed

- Review DB-23 signed by the reviewer, Nayan Dabhi (project lead): all 17 items accepted; D1 (autonomous transaction in
  `dcm_log_pkg.log_error`) approved as is and recorded as D-016; D2 to D5 accepted as proposed.
- DB-23 set to PASS; all 24 tests of the phase 01 test plan have passed (DB-01 to DB-22 in Run 4, DB-23, DB-24).
- Phase 01 README: status Closed, closed on 2026-12-02, exit criteria ticked. Status board in `docs/01-phase-plan.md`
  updated (closed 2026-12-02).
- Files: `docs/phases/phase-01-database/review-checklist.md`, `docs/phases/phase-01-database/test-results.md`,
  `docs/phases/phase-01-database/README.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 00 Run 3 (not closed yet)

- Recorded Run 3 in `docs/phases/phase-00-setup/test-results.md`: ENV-02 and ENV-03 PASS, ENV-05 PASS (`skills list`:
  apex and db INSTALLED, no sync needed), Git item done (remote, commits 06cabbf and f94fb41, main in sync with origin).
- ENV-06: generated APEXlang application `DCM Setup Test` (alias DCM-SETUP-TEST, pages 0, 1, 9999) in
  `apex/dcm-setup-test/` from the `example-0` template of the apex skill (release 26.1), `apex validate` successful,
  `apex import` into workspace TIPLERP as application 133. Not deleted: waiting for the project lead to run it in the
  browser. Phase 00 stays In progress until then.
- Note: the app alias is the (upper case) application identifier in APEXlang, not a property.
- Files: `apex/dcm-setup-test/` (new, not committed), `docs/phases/phase-00-setup/test-results.md`,
  `docs/phases/phase-00-setup/README.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 00 closed; alias convention D-017; Run 5 and Run 6

- ENV-06 PASS (browser run by the project lead). Application 133 removed from workspace TIPLERP (0 applications left)
  and `apex/dcm-setup-test/` deleted. The generate, validate, import, test and remove method is in
  `docs/04-environment-setup.md` section 7.
- Phase 00 closed: README status Closed, closed on 2026-12-02, all exit criteria ticked; status board updated.
- D-017: application aliases are upper case `DCM-<APP_CODE>`; `DCM-MASTER`, `DCM-PORTAL`. Updated `CLAUDE.md` section 7,
  `docs/02-architecture.md`, `docs/01-phase-plan.md`, `docs/phases/phase-01-database/README.md`,
  `database/data/dcm_app_data.sql` (30 aliases), `database/data/dcm_config_param_data.sql` (PORTAL_APP_ALIAS) and the
  column comment in `database/ddl/tables/dcm_app.sql`. In DEV: `dcm_config_pkg.set_value` for PORTAL_APP_ALIAS, the column
  comment, and all 12 seed scripts re-run.
- Run 5 (regression): DB-11 FAIL, cause in the test (expected `row_version = 1` on seeded rows). DEF-01-03 fixed in
  `database/tests/phase_01_tests.sql`; Run 6: DB-01 to DB-22 PASS. Phase 01 stays closed.
- Open point: page aliases in the seed data are lower case; check in phase 02 or 03 whether APEX needs them upper case.
- Files: see above, plus `docs/phases/phase-00-setup/README.md`, `docs/phases/phase-00-setup/test-results.md`,
  `docs/phases/phase-01-database/test-results.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-02 - Phase 02 planning; page aliases D-018; alias constraints D-019

- Page aliases: the APEXlang 26.1 reference gives `page alias` `textCase=UPPER` (`apexlang-26-1-inventory/assets/app/page/page.md`).
  Seed data converted to upper case (`dcm_app_data.sql` `home_page_alias`, `dcm_menu_data.sql` `apex_page_alias`), default of
  `dcm_app.home_page_alias` is `HOME`, comments updated (D-018).
- Check constraints `dcm_ck_app_apex_app_alias`, `dcm_ck_app_home_page_alias`, `dcm_ck_menu_apex_page_alias` in new folder
  `database/ddl/constraints/` (one file each), wired into `install_phase_01.sql` (D-019); CLAUDE.md section 6 and 7 updated.
- Tests DB-25 and DB-26 added to `database/tests/phase_01_tests.sql` and `docs/phases/phase-01-database/test-plan.md`.
  Run 7 (existing data) and Run 8 (clean re-install) in `docs/phases/phase-01-database/test-results.md`: 24 of 24 automated tests PASS.
- Phase 02 planning only (nothing built or imported): created `docs/phases/phase-02-master-app/` with README.md (design of
  DCM-MASTER, APEXlang 26.1 support table, risks, work plan, 10 open questions), test-plan.md (MA-01 to MA-24) and
  test-results.md (no run yet). Status board: phase 02 In progress.
- Finding: `dcm_config_pkg` caches parameters per database session without expiry; with pooled ORDS connections a changed
  COMPANY_NAME can stay stale (risk R1, DBA-04).
- Finding: APEXlang subscription of a component from another user application is not documented (only Oracle's central
  theme app); spike S1 decides.
- Files: `CLAUDE.md`, `database/data/dcm_app_data.sql`, `database/data/dcm_menu_data.sql`, `database/ddl/tables/dcm_app.sql`,
  `database/ddl/tables/dcm_menu.sql`, `database/ddl/constraints/*.sql`, `database/install/install_phase_01.sql`,
  `database/tests/phase_01_tests.sql`, `docs/decision-log.md`, `docs/work-log.md`, `docs/01-phase-plan.md`,
  `docs/phases/phase-01-database/*`, `docs/phases/phase-02-master-app/*`.

## 2026-12-02 - Phase 02: decisions D-020 to D-029, custom login design, spike S1

- Recorded the answers of the project lead as decisions D-020 to D-028 and the S1 result as D-029 in `docs/decision-log.md`.
  Q1 and Q9 changed: login against our own `dcm_user` table with a custom scheme (D-020); the APEX Accounts plan is dropped.
- Rewrote `docs/phases/phase-02-master-app/README.md`: custom login design (new `dcm_user` columns by a new change script,
  `dcm_auth_pkg` with `authenticate`, `set_password`, `unlock_user`, `is_active_user`, new parameters, password script for the
  project lead with `accept ... hide`), fixed application ids 1100, 1101, 1110 to 1139, updated component table, database
  addendum DBA-01 to DBA-08, risks R1 to R6, work plan and 7 open questions (Q11 to Q16). Nothing of this was built.
- Hashing check in DEV (read only): `STANDARD_HASH` SHA-512 works (20 000 chained rounds 552 ms); `DBMS_CRYPTO` has no EXECUTE
  for WKSP_TIPLERP (PLS-00201), so the strongest option (PBKDF2-HMAC-SHA512 with a CSPRNG salt) needs one ADMIN grant;
  `apex_util.get_hash` uses one workspace-wide salt and is rejected. Proposal and options in README 4.3.1 (question Q11).
- Test plan `docs/phases/phase-02-master-app/test-plan.md` updated for the custom login: MA-01 to MA-36 (login tests MA-25 to MA-36:
  correct and wrong password, lock after N failures, administrator reset, inactive and unknown user, no plain-text password).
- Spike S1 (throw-away applications 9101 master and 9102 subscriber, generated with `apex generate`, imported with
  `apex import -id`): APEXlang subscription `subscription { master: @/9101/<identifier> }` works for authentication,
  authorization, application setting, item, computation and process; a master change reaches a subscriber by regenerating
  its source and importing it (`subscription_needs_refresh` Yes to No); the APEXlang export keeps the references.
  Both applications were deleted afterwards (0 applications in workspace TIPLERP); scratch sources removed. Evidence in README 5.1.
- Correction: an `authorization` of type `plSqlFunctionBody` exists in APEXlang 26.1 (the earlier plan said it did not).
- No database object, package, seed or CLAUDE.md change in this session; nothing built or imported for phase 02 (only S1).
- Files: `docs/decision-log.md`, `docs/work-log.md`, `docs/01-phase-plan.md`, `docs/phases/phase-02-master-app/README.md`,
  `docs/phases/phase-02-master-app/test-plan.md`.

## 2026-12-02 - Phase 02: decisions D-030 to D-035 and spike S2

- Recorded the answers Q11 to Q16 as D-030 to D-035 in `docs/decision-log.md`: hashing option A first with scheme and rounds per
  user (B before TEST and PROD, client grant on `sys.dbms_crypto` to be requested); autonomous transaction approved for the
  failed-login counter (second case after D-016); `must_change_password` in every environment (adds `change_password` and a
  change-password page to phase 02); password rules in `dcm_config_param` and one generic message; automatic unlock after
  `LOGIN_LOCK_MINUTES` (30) with `locked_at`; folder `database/ddl/changes/`.
- `CLAUDE.md` section 6: added `ddl/changes/`.
- Phase 02 README: new columns `locked_at` and `must_change_password`, new parameters, `change_password`, DBA-09, decisions table,
  work plan, risks R3 to R7, new open questions Q17 and Q18. `test-plan.md`: MA-26, MA-27, MA-35, MA-36 updated and MA-37 to
  MA-42 added (auto unlock, admin unlock, forced change, browser retry, browser session sharing).
- Spike S2 (throw-away applications 9201, 9202, 9203 and temporary objects `dcm_s2_*`, then all removed: 0 applications, 0
  S2 objects, `dcm_user` still 4 rows, 89 of 89 DCM objects valid): the custom authentication function named in
  `authFunctionName` is called by APEX at login; session sharing is configured through the shared workspace cookie
  (browser proof still to do); the failed-login counter survives a rollback only when updated in an autonomous transaction.
  Finding F1: after a failed login APEX did not call the function again for that user name in that application for more than
  8 minutes (other applications were not affected); to be checked in a browser (MA-41, Q17). Evidence in README 5.2.
- Also found: `STANDARD_HASH` needs `select ... from dual` in PL/SQL; a private function inside an insert `values` list does not
  compile (same as DEF-01-01, caught at compile time in the spike).
- No change to `dcm_user`, to any phase 01 object or to a package. Nothing built for phase 02 (only the S1 and S2 spikes).
- Files: `CLAUDE.md`, `docs/decision-log.md`, `docs/work-log.md`, `docs/01-phase-plan.md`,
  `docs/phases/phase-02-master-app/README.md`, `docs/phases/phase-02-master-app/test-plan.md`.

## 2026-12-02 - Phase 02 build, part 1: database only

- Recorded the answers Q17 and Q18 as D-036 and D-037 and in the Phase 02 README (both questions now answered). F1 check: the schema
  cannot read `LOGIN_THROTTLE_DELAY` and `LOGIN_THROTTLE_METHODS` (`PLS-00201`, `apex_instance_admin` not visible); left for browser test MA-41.
- New: `database/ddl/changes/phase_02_dcm_user_login.sql` (9 columns, 4 named check constraints, comments), seed
  `database/data/dcm_config_param_phase_02_data.sql` (7 parameters), package `dcm_auth_pkg` (`authenticate`, `set_password`,
  `change_password`, `unlock_user`, `needs_password_change`, `is_active_user`; option A hashing 20 000 rounds, about 0.33 s per check;
  autonomous transaction only for the counter and lock; one generic result for every failure).
- Changed (closed phase 01 packages): `dcm_config_pkg` reloads its cache after `CONFIG_CACHE_SECONDS` (DBA-04); `dcm_portal_pkg` gets
  `is_active_user` (DBA-07), `record_page_visit` (DBA-08), `get_header_html` (DBA-02), `serve_brand_asset` (DBA-01) and the menu lookup
  by page alias in `log_page_visit` (DBA-03). `database/tests/phase_01_tests.sql`: DB-09 now counts the 11 phase 01 parameter codes
  (phase 02 adds 7); see D-038.
- New scripts: `database/install/install_phase_02_db.sql` (re-runnable, tested twice), `database/install/skip_change.sql`,
  `database/tests/phase_02_db_tests.sql`, `database/install/set_initial_passwords.sql` (hidden prompts; NOT run, the project lead runs it).
- Installed in DEV and tested: Run 1 in `test-results.md`: 70 of 70 database checks PASS (6 structure, 11 header/cache/visit, 29 login,
  24 phase 01 regression). Defects found on the way were all in the tests (string compare of escaped html, no OWA environment in SQLcl,
  too small test variable, DB-09 row count), none in the packages. State after the run: 4 users, no test users, 0 error log rows,
  no passwords set.
- Not done (by instruction): no APEX application, no commit or push, `set_initial_passwords.sql` not run.
- Decision D-038 records the design details (autonomous scope, committed temporary test users, `is_active_user` in both packages).
- Files: `database/ddl/changes/phase_02_dcm_user_login.sql`, `database/data/dcm_config_param_phase_02_data.sql`,
  `database/packages/dcm_auth_pkg.pks`, `.pkb`, `dcm_portal_pkg.pks`, `.pkb`, `dcm_config_pkg.pks`, `.pkb`,
  `database/install/install_phase_02_db.sql`, `skip_change.sql`, `set_initial_passwords.sql`,
  `database/tests/phase_02_db_tests.sql`, `phase_01_tests.sql`, `docs/decision-log.md`, `docs/work-log.md`, `docs/01-phase-plan.md`,
  `docs/phases/phase-02-master-app/README.md`, `test-plan.md`, `test-results.md`.

## 2026-12-02 - Phase 02 build, part 2: the three APEX applications

- Recorded in `test-results.md` that the project lead ran `set_initial_passwords.sql` (4 users: password set, `must_change_password` = `Y`,
  checked in the database by flags only); part 1 was committed and pushed by the project lead (`84ec5b6`).
- Built, validated and imported (APEXlang, SQLcl `apex validate` / `apex import -id`): `apex/dcm-master/` (1100), `apex/dcm-fin/` (1110),
  `apex/dcm-inv/` (1112). Ids follow the `dcm_app` display order (D-039): PUR keeps 1111. Contents: custom authentication `dcm-user-login` with
  workspace session sharing and a wrapper that sets the text "Invalid username or password."; authorization scheme `dcm-has-app-access`
  (`plSqlFunctionBody`, per session, calls `dcm_portal_pkg.has_app_access` with the `APP_CODE` application setting); application item
  `DCM_HEADER_HTML` and its computation (`get_header_html`); application processes `DCM_BRAND_LOGO`, `DCM_THEME_CSS`,
  `DCM_FORCE_PASSWORD_CHANGE` and `DCM_RECORD_PAGE_VISIT`; pages 1 `HOME`, 9998 `CHANGE_PASSWORD`, 9999 `LOGIN`; `dcm-theme.css`
  (`assets/css/`, copied into each application). The shells subscribe to the master for all of these.
- Found and decided: the APEXlang compiler does not accept a process inside Page 0, so the redirect and the page visit are application
  processes (D-040); the theme css url must be the plain `f?p=` form because `apex_page.get_url` was double encoded (D-041).
- Database additions for the applications (D-041): `dcm_portal_pkg.serve_theme_css`, `dcm_portal_pkg.co_asset_header_logo`,
  `dcm_auth_pkg.get_password_rules_text`; tests MA-23.12 and MA-35d. New DEV helpers `database/install/dev_set_test_logo.sql` and
  `dev_remove_test_logo.sql`.
- Checks (Run 2): validation, three imports, dictionary (subscriptions in sync, workspace cookie), authorization per user and application,
  parse of every embedded PL/SQL snippet, HTTP checks of the login pages, theme css and logo process, 48 of 48 phase 02 database tests and
  24 of 24 phase 01 tests. Finding F1 reproduced in the database on the real application (second login of a user name after a failed one
  is not processed); the browser test MA-41 decides.
- Not done (by instruction): no browser test, no commit, no push. Browser run sheet at the end of `test-plan.md`.
- Files: `apex/dcm-master/`, `apex/dcm-fin/`, `apex/dcm-inv/`, `assets/css/dcm-theme.css`, `database/packages/dcm_portal_pkg.pks`,
  `.pkb`, `dcm_auth_pkg.pks`, `.pkb`, `database/tests/phase_02_db_tests.sql`, `database/install/dev_set_test_logo.sql`,
  `dev_remove_test_logo.sql`, `docs/decision-log.md` (D-039 to D-041), `docs/work-log.md`, `docs/01-phase-plan.md`,
  `docs/phases/phase-02-master-app/README.md`, `test-plan.md`, `test-results.md`.

## 2026-12-02 - Phase 02: Run 3 (first browser session) recorded

- Recorded the browser results of the project lead as Run 3 in `docs/phases/phase-02-master-app/test-results.md`: MA-41, MA-40, MA-42,
  MA-03, MA-04, MA-06, MA-11, MA-13 and MA-15 to MA-17 PASS; MA-36 browser part only partly done; MA-07 and MA-08 not evidenced (only
  RAHUL was reported) and therefore kept as not run.
- Finding F1 and risk R7 closed: it is the APEX login throttling (4 seconds wait after a failed login), not a defect (D-042). The lock design
  of D-034 is unchanged.
- Two observations written up with a recommendation, not decided: OBS-02-01 (Home URL typed without `session=` during a pending password
  change goes to the login page; dictionary check: Rejoin Sessions is Disabled in all three applications; recommendation: no change, README
  Q19) and OBS-02-02 (APEX adds "Please wait N seconds..." after our login message; recommendation: accept, README Q20).
- Listed every test of the plan that is still not run, split into browser tests and tests Claude Code can run itself (end of the Run 3
  section). No test was run in this session; one read-only dictionary query was made for OBS-02-01.
- No application, package or database change. Nothing committed or pushed.
- Files: `docs/phases/phase-02-master-app/test-results.md`, `README.md`, `docs/decision-log.md` (D-042), `docs/work-log.md`.

## 2026-12-02 - Phase 02: decisions D-043 and Run 4 (MA-01, MA-12, MA-22)

- Recorded the decisions of the project lead as D-043: Rejoin Sessions stays off (Q19), the APEX throttle sentence is accepted (Q20), MA-01
  and the second part of MA-40 reworded in `test-plan.md`; README Q19 and Q20 closed.
- Run 4 (`test-results.md`): MA-01 PASS (reworded), MA-12 PASS, MA-22 PASS. For MA-22 the master refusal text was changed to "(v2)" and
  imported (shell flags Yes), the shells were given the same text and imported (flags No), then the three sources were restored from a
  backup (`diff -r` identical), re-imported in order and the state checked (original text, 8 of 8 subscribed components in sync per shell,
  0 needing refresh). Run 2's "10 of 10" is corrected in Run 4 (8 is the final count).
- Found: one `dcm_error_log` row at 17:28 from the visit process with an empty application code (a page view in `DCM-MASTER` during the
  browser session). Not caused by these tests. Written up as OBS-02-03 with a proposal (README Q21); no change made.
- Dry run of every database statement of the browser checklist in one rolled-back transaction: all work, nothing changed.
- No application or package change. Nothing committed or pushed.
- Files: `docs/phases/phase-02-master-app/test-results.md`, `test-plan.md`, `README.md`, `docs/decision-log.md` (D-043), `docs/work-log.md`.

## 2026-12-03 - Phase 02: Run 5 recorded, Q21 fix (D-044), closing regression, review checklist

- Recorded the second browser session of the project lead (done 2026-12-02) as Run 5 in `docs/phases/phase-02-master-app/test-results.md`:
  MA-05, MA-08, MA-40 part 2, MA-07, MA-10, MA-36 (locked and inactive user), MA-09, MA-19, MA-20, MA-18 and MA-14, all PASS. Checked
  read-only afterwards: `dcm_error_log` has exactly the two evidence rows (OBS-02-03 and the MA-14 row); users, role `STORE_OFFICER`, company
  name and `HEADER_BG` are back to normal.
- Q21 answered yes, recorded as D-044. The condition of `DCM_RECORD_PAGE_VISIT` now also requires a non-empty `APP_CODE`, in
  `apex/dcm-master/`, `apex/dcm-fin/` and `apex/dcm-inv/` (`shared-components/app-processes.apx`). Validated (3 of 3), imported in order
  1100, 1110, 1112 (3 of 3 "Import successful."), dictionary shows the new condition and the shells in sync. A backup of `apex/` was taken
  first (scratchpad). The existing error-log rows were left.
- MA-11 and MA-13 repeated as a database simulation in APEX sessions (the deployed condition and process code run for master, FIN, INV and
  page 9998): master adds no row and no error, FIN and INV add one `HOME` row each, page 9998 adds nothing. This is not a browser run; the
  closing report asks for a one-minute browser confirmation. The simulation committed four test `HOME` rows (ids 41 to 44), which were
  deleted by id the same session (`dcm_activity_log` back to 27 rows, last id 40).
- Closing regression: `phase_02_db_tests.sql` 48 of 48 PASS, `phase_01_tests.sql` 24 of 24 PASS (Run 6). State: 4 users, 0 `ZZTEST`, 2 error
  rows, 91 DCM objects, 0 invalid.
- New `docs/phases/phase-02-master-app/review-checklist.md` (self-check of the 17 items, doubts D1 to D5, Reviewer and Date empty). Found while
  doing it: five scratch files of spike S2 are tracked in git under `database/install/tmp/` (commit `84ec5b6`); not removed, listed as D3.
- README, `docs/01-phase-plan.md` status board and exit criteria updated; the phase is NOT closed (review sign-off, client request for
  `grant execute on sys.dbms_crypto` and the README confirmation are open).
- Nothing committed or pushed.
- Files: `apex/dcm-master/shared-components/app-processes.apx`, `apex/dcm-fin/shared-components/app-processes.apx`,
  `apex/dcm-inv/shared-components/app-processes.apx`, `docs/phases/phase-02-master-app/test-results.md`, `README.md`,
  `review-checklist.md`, `docs/decision-log.md` (D-044), `docs/01-phase-plan.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 02 closed

- Review of the project lead recorded in `docs/phases/phase-02-master-app/review-checklist.md` (reviewer Nayan Dabhi, 2026-12-03, Accept; D1 to D5
  accepted as proposed; Reviewer and Date filled for all 17 items) and as D-045 in `docs/decision-log.md`.
- Removed the scratch files of spikes S1 and S2 from git (`git rm -r database/install/tmp`, 5 files, staged, not committed) and added
  `database/install/tmp/` to `.gitignore`.
- The `dbms_crypto` grant request was sent to the client on 2026-12-03; moved to the open items of Phase 08 in `docs/01-phase-plan.md`
  (option B before TEST and PROD). The optional browser check of the Q21 fix was skipped by decision.
- README of Phase 02: status Closed, closed 2026-12-03, all exit criteria ticked. Status board: Phase 02 Closed 2026-12-03. `test-results.md`
  has a short close note.
- No code change. Nothing committed or pushed (the `git rm` is staged only).
- Files: `.gitignore`, `database/install/tmp/` (removed), `docs/phases/phase-02-master-app/README.md`, `review-checklist.md`, `test-results.md`,
  `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03 (Portal landing page): planning only

- Studied the wireframe (markup, 1100 lines of CSS, landing JavaScript), `docs/05-functional-spec.md`, `dcm_portal_pkg` and the JSON of its
  functions for RAHUL, the APEXlang 26.1 inventory (template component plug-ins, theme page and region templates, `httpResponseHeaders`) and the
  APEX 26.1 CSP documentation (read through a web-fetch agent; web search for the nonce substitutions).
- Created `docs/phases/phase-03-portal/` from the template: `README.md` (design: build rules, element-by-component table, data flow, static files, security header
  and CSP, Lighthouse targets, links, login flow, placeholder pages, spikes PS-1 to PS-6, database addendum PDB-01 to PDB-05, 16 open questions Q22 to Q37),
  `test-plan.md` (PO-01 to PO-65) and an empty `test-results.md`.
- Recorded the build rules as D-046 and added them to CLAUDE.md section 7. Status board: Phase 03 In progress (planning).
- Findings: the wireframe is built entirely by JavaScript with inline styles (against the new rules; `docs/02-architecture.md` "Landing page load" must be corrected
  after Q22); the wireframe's default colours fail WCAG AA (white on `#0090c9` is 3.60:1, Continue-card small text 2.77:1), so Accessibility 100 needs a
  data change decided in Q24; Font APEX glyphs differ from the wireframe's SVG icons (Q25).
- Nothing built, imported or changed in the database. Nothing committed or pushed.
- Files: `docs/phases/phase-03-portal/README.md`, `test-plan.md`, `test-results.md`, `CLAUDE.md`, `docs/decision-log.md` (D-046), `docs/01-phase-plan.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03: answers recorded (D-047 to D-062) and spikes PS-1 to PS-6

- Recorded the answers to Q22 to Q37 as D-047 to D-062 (Q24 with the exact token values, Q29 with the demo rule, Q33 with the SEO consequence, Q35 never at runtime,
  Q36 licence files kept). Updated README section 11, the status, the work plan and exit criteria, `docs/02-architecture.md` ("Landing page load", theme css) and
  `test-plan.md` (SEO wording, headers, PO-16 to PO-18, PO-66). New `docs/phases/phase-03-portal/colour-comparison.html` (before/after for the client, checked in a screenshot).
- Spikes (README 5.1), with throw-away applications 9301 to 9305 and a temporary DEV user `ZZSPIKE` (random password never printed, shredded): PS-1 CSP passes
  (0 violations, no exception needed), PS-6 headers answered (our `X-Content-Type-Options` line dropped, `noindex` added), PS-2/PS-3/PS-4/PS-5 only partly answered:
  a custom template-component plug-in and a custom classic-report template import, but cannot be used by a region in validated APEXlang (attribute binding unsolved, page
  HTTP 400, `apex export` of the plug-in app fails ORA-01403; region templates accept only built-in names; custom page templates not selectable); the cross-application
  `invalidSessionUrl` was not accepted in 4 forms; the built-in Cards region draws on the client. The `json_table` query over `get_user_apps_json` works (280 rows, 30 apps, 99 groups).
- New questions Q38 (build route R1/R2/R3), Q39 (single sign-in, PS-5b), Q40 (header search, PS-4b).
- Cleanup and check: 5 spike applications removed, temporary user and its 17 activity rows deleted; state 4 users, 27 activity rows, 2 error rows, 3 real applications, 0 invalid objects.
  No change to any real application, package or table; the real `DCM-PORTAL` is not built.
- Nothing committed or pushed.
- Files: `docs/phases/phase-03-portal/README.md`, `test-plan.md`, `colour-comparison.html`, `docs/02-architecture.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03: decisions D-063 to D-066 and the build of `DCM-PORTAL`

- Recorded Q38 (R1 + R3, no PS-2b), Q39 (no single sign-in, phase 02 login stays), Q40 (header search in the R3 header) and the acceptance of the colour changes as D-063 to D-066.
- README of phase 03: final element -> component -> R1/R3 table (section 15.1), files, install steps, results, limits.
- Database: parameters, the five colour tokens (seed + one-off update), 4 views, package `dcm_portal_ui_pkg` (greeting, relative time, header, landing markup, app colour css, menu search json),
  `install_phase_03_db.sql`, `phase_03_db_tests.sql` (26 PASS). Regressions: phase 02 48 PASS, phase 01 24 PASS.
- APEX: master gets authorization `dcm-is-active-user` and processes `DCM_APP_COLOUR_CSS`, `DCM_MENU_SEARCH`; new `apex/dcm-portal/` (1101) with `HOME`, `LOGIN`, `CHANGE_PASSWORD`, security headers (CSP with nonce,
  `X-Robots-Tag: noindex`), 6 static files; 26 placeholder pages in `DCM-FIN` and `DCM-INV` under build option `DCM_PLACEHOLDER` (status Include). Import order 1100, 1110, 1112, 1101: all successful, subscriptions in sync.
- Static: `assets/css/portal.css` (ported from the wireframe, scoped), `assets/js/portal.js`, self-hosted Inter and Montserrat (OFL texts kept), `tools/build-assets.sh` (esbuild, dev only), `tools/generate_placeholder_pages.py`.
- Checks without a browser (headless Chrome with a temporary user, removed afterwards): headers, server HTML free of inline css/js, 0 CSP events and 0 console errors in the full flow, Lighthouse A11y 100, BP 100, SEO 63 (noindex); first Lighthouse run found two contrast failures, fixed.
  `colour-comparison.html` made for the client. Run 1 in `test-results.md`; browser run sheet at the end of `test-plan.md`.
- Problems found and fixed during the build are listed in Run 1 (one test run committed three test changes for a few minutes: menu name, FIN name, RAHUL unit; restored and the test corrected).
- Open: the sign-in page is only restyled, not the wireframe's two-panel page (README 15.5).
- Nothing committed or pushed.
- Files: see README section 15.2.

## 2026-12-03 - Phase 03 - Feedback round 1 (sign-in page, regions, width, responsive)
- Feedback of the project lead recorded as defects DEF-03-01 to DEF-03-04 (`test-results.md` Run 2), decision D-067.
- Package `dcm_portal_ui_pkg`: `get_landing_html` replaced by four region functions (`get_greeting_html`, `get_strip_html`, `get_quick_access_html`, `get_panels_html`), `get_selected_app_code` (private), new `get_login_brand_html`; header skip link now targets `#main`.
- `DCM-PORTAL` page 1: five regions (Header, Greeting and counts, My applications, Quick access, Menus) with css classes `dcm-r-*`; page class `dcm-portal`; `main` is a grid, full width, wireframe gutter, stacked below 960 px.
- Sign-in page (page 9999) rebuilt in `DCM-PORTAL`, `DCM-FIN`, `DCM-INV`, `DCM-MASTER`: template `blank`, region Brand (R3) and region Sign in (native items, button, process); new `assets/css/dcm-login.css`; meta description added.
- Static files version 1.1.0 (`portal`, `dcm-login`); `tools/build-assets.sh` also builds `dcm-login` and copies it with the fonts into the four applications; login rules moved out of `portal.css`.
- Tests: `phase_03_db_tests.sql` 28 PASS (PO-05j, PO-05k added), phase 02 48 PASS, phase 01 24 PASS. Headless: CSP 0 violations, 0 console errors, no inline css/js, Lighthouse A11y 100 / BP 100 / SEO 63 (landing and sign-in, desktop and mobile), 28 screenshots (7 widths) in `docs/phases/phase-03-portal/screenshots/`, no sideways scroll.
- Temporary test user removed afterwards (4 users, 0 invalid objects). Import order 1100, 1110, 1112, 1101: all successful.
- README (15.1 to 15.5), `test-results.md` (Run 2), `test-plan.md` (PO-70 to PO-74, steps 14 to 18) updated. Nothing committed or pushed.
- Files: `database/packages/dcm_portal_ui_pkg.pks/.pkb`, `database/tests/phase_03_db_tests.sql`, `assets/css/portal.css`, `assets/css/dcm-login.css`, `assets/VERSION`, `assets/dist/*`, `tools/build-assets.sh`, `apex/dcm-portal|dcm-master|dcm-fin|dcm-inv` (application.apx, static-files, `p09999-login.apx`, static files), `apex/dcm-portal/pages/p00001-home.apx`, docs of phase 03.


## 2026-12-03 - Phase 03 - Browser check of Step 39 by the project lead (Step 40)
- The project lead checked the Step 39 build in Chrome: sign-in pages of `DCM-PORTAL`, `DCM-FIN`, `DCM-INV` (1280, 360, 400 px), wrong and right password, landing page as RAHUL (360, 400, 768, 1024, 1440, 1920 px), and the five regions of page 1. All passed.
- Recorded as Run 3 in `docs/phases/phase-03-portal/test-results.md` (PO-70 to PO-74 PASS, DEF-03-01 to DEF-03-04 confirmed fixed). No code, database or APEX change. Nothing committed or pushed.
- Files: `docs/phases/phase-03-portal/test-results.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03 - Close-out preparation (docs only)
- Decision D-068: the client takes no part in any Phase 03 test; colours and theme are final (accepted by the project lead); PO-18 closed as PASS. Client approval removed from the README, test plan (PO-18, run sheet step 12) and exit criteria.
- README of phase 03: status line, exit criteria rewritten to the real state (spike line ticked with the evidence of section 5.1 and D-063 to D-065, database addendum line ticked with 28 + 48 + 24 PASS; the others stay open with what is missing).
- `test-plan.md`: PO-60 expected text fixed (two-panel sign-in is built); PO-18 closed; tester line added.
- `docs/02-architecture.md`: landing page flow, applications text and package table updated to the built design (R1 + R3, five regions, `dcm_portal_ui_pkg`, `dcm_auth_pkg`, error numbers).
- New `browser-run-sheet.md` (21 steps, grouped by user DCM_ADMIN, RAHUL, PRIYA, AMIT; also lists group A and group B tests) and draft `review-checklist.md` (reviewer and date blank).
- New DEV scripts (written, **not run**): `database/tests/phase_03_xss_setup.sql` and `phase_03_xss_cleanup.sql` for PO-47 (4 guarded updates each, one commit, no passwords).
- Read-only queries on the DEV database to get the current values that the cleanup script restores. No test run, no code change, nothing committed or pushed.
- Files: `docs/decision-log.md`, `docs/work-log.md`, `docs/02-architecture.md`, `docs/phases/phase-03-portal/README.md`, `test-plan.md`, `browser-run-sheet.md`, `review-checklist.md`, `database/tests/phase_03_xss_setup.sql`, `phase_03_xss_cleanup.sql`.

## 2026-12-03 - Phase 03 - Group A tests (Run 4)
- Comment only change: the 125-character comment line in `database/packages/dcm_portal_ui_pkg.pks` split in two; spec and body recompiled (0 invalid objects). No logic change.
- Ran the 21 group A tests with headless Chrome and temporary DEV users `ZZP3_*` (roles copied from the sample users, one random password, no password of RAHUL, PRIYA, AMIT or DCM_ADMIN used; password file shredded). Result in `test-results.md` Run 4: 18 PASS, 2 FAIL (PO-20 heading weight, PO-42 axe label-in-name), PO-64 BLOCKED in part (the `apex import` of the four applications was refused by the tool permission check, not run; regression scripts 28 + 48 + 24 PASS, subscriptions in sync except the by-design `APP_CODE` setting).
- Defects recorded, not fixed: DEF-03-05 (heading font weight), DEF-03-06 (user-menu button name), DEF-03-07 (APEX skip link does nothing), DEF-03-08 (`#dcm-panel` links under `<base>`), DEF-03-09 (`debug=YES` accepted, low). Proposed fixes are in the table.
- Restored: the DEV test logo of PO-23 (row back to no file). Cleanup: 8 temporary users, 1 temporary role, their activity rows removed; counts after the Phase 01 to 03 test scripts: 4 users, 0 temporary users, 0 invalid objects, 2 error rows, 39 activity rows (11 of them real visits of RAHUL and PRIYA from the project lead's own browser test, left untouched).
- README of phase 03: status line and exit criteria updated. The XSS scripts of PO-47 were not run. Nothing committed or pushed.
- Files: `database/packages/dcm_portal_ui_pkg.pks`, `docs/phases/phase-03-portal/test-results.md`, `README.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03 - Defect fixes (DEF-03-05 to DEF-03-10) and re-test (Run 5)
- Fixed: DEF-03-05 heading weight 700 (`portal.css`); DEF-03-06 avatar `aria-label` starts with the initials (`dcm_portal_ui_pkg.get_header_html`); DEF-03-07 page-template skip link hidden on the landing page and the four sign-in pages (`portal.css`, `dcm-login.css`); DEF-03-08 Most used rows are real links to the application home (package, `portal.js` delegated click that leaves middle click and Ctrl+click alone); DEF-03-10 live refresh of the counts and Quick access (`portal.js` `initLive`: `pageshow` persisted, `visibilitychange`, `focus`; fetch + DOMParser + `importNode`, no `innerHTML`, no inline script). Cause of DEF-03-10: back/forward cache restores the page after Back although it is `no-store`; a tab left open keeps old data; the link/address case was already correct.
- Static files version **1.2.3** (three builds during the work: 1.2.0, 1.2.1, 1.2.2 were replaced). New database tests PO-05l and PO-05m in `phase_03_db_tests.sql` (30 PASS). New tests PO-75 to PO-78 in `test-plan.md`; run sheet step 9 extended with the Back-button check.
- Decision D-069. DEF-03-09 (`debug=YES`) deferred to Phase 08: checklist item added to `docs/01-phase-plan.md`. Phase 04 scope: the header items inside an application (app switcher, All apps, app menu, breadcrumb, search, user menu) added to `docs/01-phase-plan.md` (the app switcher, breadcrumb and All apps link were already there; the app menu, search and user menu were missing).
- Imports: the first `apex import` of `dcm-master` ran without `-id 1100` and created a stray application 150 (`DCM-MASTER150`); removed with the project lead's approval; every later import used `-id` (1100, 1110, 1112, 1101). No master shared component changed, so no subscription refresh was needed; dictionary check: only the by-design `APP_CODE` setting flagged.
- Re-test (Run 5): PO-20, PO-40, PO-42, PO-64, DEF-03-10 (back/forward cache, other tab, ended session, selection and filter kept), CSP and console on the landing and sign-in pages: PASS. Regression scripts 30 + 48 + 24 PASS after the cleanup. New low defect DEF-03-11 (intermittent console message on the sign-in page reached by a session redirect, caused by the APEX automatic time zone reload) waits for the project lead.
- Cleanup: temporary users `ZZP3_*` and their activity rows removed, password file shredded; counts: 4 users, 0 invalid objects, 2 error rows, 39 activity rows, 4 applications. Nothing committed or pushed.
- Files: `assets/css/portal.css`, `dcm-login.css`, `assets/js/portal.js`, `assets/VERSION`, `assets/dist/*`, `database/packages/dcm_portal_ui_pkg.pkb`, `database/tests/phase_03_db_tests.sql`, `apex/dcm-portal|dcm-master|dcm-fin|dcm-inv` (file names in `application.apx` and `static-files.apx`, static files), `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`, phase 03 `README.md`, `test-plan.md`, `test-results.md`, `browser-run-sheet.md`.

## 2026-12-03 - Phase 03 - Group B browser results recorded (Run 6)
- The project lead's real-Chrome results (steps 1 to 20 of the run sheet: PO-22, PO-26, PO-41 with Orca, PO-47, PO-50, PO-51 sign-in page Performance 98 / Accessibility 100 / Best Practices 100 / SEO 63, PO-62, PO-75) recorded as Run 6 in `test-results.md`, all PASS.
- Read-only check after the project lead ran `phase_03_xss_cleanup.sql`: normal names back (Purchase, Balance Sheet, Corporate Office, New Delhi, DCM Shriram), 0 XSS rows, 0 invalid objects, 0 temporary users. The cleanup was not run again.
- DEF-03-11 accepted as a known limit (no fix), recorded in Run 6 and README 15.5.
- README: status line and exit criteria updated; only the review (PO-65, signature) and "README complete" remain. Phase not signed or closed. Nothing committed or pushed.
- Files: `docs/phases/phase-03-portal/test-results.md`, `README.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03 closed
- Refreshed the evidence of `review-checklist.md` against the final build (static files 1.2.3): re-ran the greps on the final code (no `select *`, `nvl`, `commit`, `dbms_output`; 11 `when others`, all log and re-raise; 0 lines over 120 characters and no tab in the Phase 03 database files; no `innerHTML`, `eval` or inline code in `portal.js`; no external host; the minified files and fonts in the four applications identical to `assets/dist`; no Node reference in the install chain; no Static Content region). Added row 22 for the fixes. Nothing failed.
- Doubts D1 to D5 recorded as ACCEPTED with reasons; checklist signed: reviewer Nayan Dabhi (project lead), 2026-12-03, PASS (PO-65). Decision D-070.
- README of phase 03: last exit criterion ticked, status CLOSED, completion summary added (section 16: what was built, test totals, defects, items carried to later phases). `docs/01-phase-plan.md`: Phase 03 Closed 2026-12-03.
- No code change in this step. Nothing committed or pushed.
- Files: `docs/phases/phase-03-portal/review-checklist.md`, `README.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 04 - Planning (docs only)
- Read `CLAUDE.md`, `docs/01-phase-plan.md`, `docs/05-functional-spec.md`, the Phase 03 README (closed), the last decisions D-063 to D-070 and the last work-log entries, and the in-application part of the wireframe (app header, switcher, All apps, menus in 3 positions x 3 styles, customize modal, breadcrumb, search, user menu, reset).
- Read-only checks (SQLcl, no change): lookup tables `dcm_menu_position` (TOP, LEFT, RIGHT) and `dcm_menu_display` (ICON_LABEL, LABEL, ICON) are seeded and have no description column; `dcm_user_pref` has 0 rows; 280 menus, 5 categories; defaults `DEFAULT_MENU_POSITION` / `DEFAULT_MENU_DISPLAY`; applications 1100, 1101, 1110, 1112 exist; `get_menu_pref_json` has no "all apps or this app" flag. Read the APEXlang of `DCM-MASTER`, `DCM-FIN`, `DCM-INV` (Page 0 empty, `standard` template, UT navigation list "Home", subscribable app processes) and the static-file build script.
- Created `docs/phases/phase-04-app-menu-shell/README.md` (DRAFT plan: scope, reuse findings, design, 14 build steps, 7 spikes AM-S1 to AM-S7, 11 risks, open questions Q41 to Q52 with recommendations) and `test-plan.md` (DRAFT, AM-01 to AM-58, each marked A or B).
- No decision-log entry: nothing new was decided in this step; undecided items are Q41 to Q52 in the README. `docs/01-phase-plan.md` status board not changed (phase not started). No code, database or APEX change, no import. Nothing committed or pushed.
- Files: `docs/phases/phase-04-app-menu-shell/README.md`, `test-plan.md`, `docs/work-log.md`.

## 2026-12-03 - Productization requirement: analysis and plan (docs only)
- New requirement of the project lead (decision D-071): the portal must be a reusable product (core versus client) with configuration managed from an Admin Console (`ERP_ADMIN` only) and written guides. Phase 04 build is **on hold**; its draft is unchanged.
- Read-only analysis: SQLcl object counts (15 tables, 15 sequences, 13 triggers, 60 constraints, 40 indexes, 5 packages, 4 views, all `dcm_*`; 0 scheduler jobs), config, role, user and theme tables, APEX dictionary views for menu sync (`apex_application_pages`, lists, list entries, page groups readable; FIN has 19 pages, 18 with alias); repository `grep` for `dcm` (about 5,700 hits: database 2,236, apex 1,082, assets 877, docs 1,463, tools 23; 63 file names), application ids, workspace and schema names, hosts, colours, user and role names, company texts.
- Created `docs/phases/phase-03b-productization/README.md` (DRAFT): rename impact (3 to 3.5 days, medium risk, scripted rename plus clean reinstall, rule table, 3 prefix options `ptl` / `erp` / `hub`, recommend `ptl`), hardcoding audit H-01 to H-20 (packages are clean; the tie is in seed data, application sources, css fallbacks and tests), core versus client split, repository and install layout, client data template and load flow, onboarding steps, menu sync design, change log, Admin Console scope and placement recommendation (own core app `PTL-ADMIN`), 15 steps, 18 tests PB-01 to PB-18, 10 risks, open questions Q53 to Q67.
- `docs/01-phase-plan.md`: Phase 03b added to the phase map, status board and details; Phase 04 marked on hold; Admin Console added under Phase 05 as a **proposal, not approved**; guides line (Admin Guide, Developer Guide) added under Phase 08.
- `docs/decision-log.md`: D-071 (reusable product, core/client split, Admin Console; prefix and console placement left open).
- No rename, build, import or database change (SQLcl queries were read-only). Nothing committed or pushed.
- Files: `docs/phases/phase-03b-productization/README.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03b revised: ownership and upgrade rules, authentication, hooks, starter, switches; CR-01 measured (docs only)
- Recorded decisions D-072 to D-091 (prefix `ptl`, `PTL-ADMIN` as its own core application, Q54 to Q67 as recommended, Q66 later, one schema WKSP_TIPLERP, product context TIPL / DCM first client, ownership and upgrade rules, pluggable authentication, hooks, starter application, feature switches) and the proposed phase order D-092 (pending Q68).
- `docs/phases/phase-03b-productization/README.md` rewritten from section 4: decisions table, ownership rules O-1 to O-6, table classification (reference / client configuration / logs / control), `ptl_install_version` and the baseline-plus-upgrade runner, checks C-01 to C-09 including the client data snapshot proof, migration of today's objects, export/import design (CONFIG and BACKUP), authentication design (APEX 26.1 scheme types read from the APEXlang inventory: SAML native, Social Sign-In for Google/Entra/OIDC, LDAP, header, database accounts, only one scheme current, `switchInSession`; method matrix; matching, JIT, group mapping, emergency admin, mixed mode; spikes AU-S1 to AU-S10 with fallbacks; what can be tested by TIPL and what only at the client; ADB network needs), hooks, starter application and sync, feature switches, proposed CLAUDE.md changes, phase split with effort (03b 13, CR-01 1, 03c 9, 03d 9, 03e 21 to 23 days), safety steps first in the build plan (git tag, backup, repository out of OneDrive to `~/projects/`, dry-run rename report, full regression), tests PB-19 to PB-31, risks, questions Q68 to Q76.
- Read-only database checks: `standard_hash` rejects a BLOB (ORA-00902); the schema cannot list the argument names of `apex_authentication`, `apex_credential`, `apex_ldap` (to confirm in spikes); dictionary views `apex_application_auth` (with `SWITCH_IN_SESSION`, `IS_SUBSCRIBED`), `apex_workspace_credentials`, pages, lists, list entries, page groups exist; 40 `APP_USER` reads in 25 files counted for the identity seam.
- **CR-01 (new `docs/change-requests.md`):** measured the landing page height in headless Chrome 158 with temporary DEV users `ZZCR1_RAHUL`, `ZZCR1_PRIYA`, `ZZCR1_AMIT` (roles copied from the sample users, random password in a scratch file only, never printed). Page height 1107 px (RAHUL, 10 apps, history), 1136 px (AMIT, 20 apps, history), 877 px (PRIYA, 5 apps, no history); overflow at 1366x768 is 339 / 368 / 109 px and at 1920x1080 27 / 56 / 0 px. Causes: Quick access 690 to 719 px with history, top band 303 px, Menus panel `min-height` 460 px against about 350 px of content; the number of applications does not change the height. No CSS changed.
- Cleanup: the three temporary users, their activity rows, roles and preferences were deleted; password and script files shredded; check afterwards: 4 users, 0 `ZZ` users, 0 invalid objects, 2 error rows, 0 preference rows, 48 activity rows (the count before the test was not recorded; only the temporary users' rows were removed by user id). The scratch measuring scripts (node, puppeteer-core) are outside the repository.
- `docs/01-phase-plan.md`: phase map, status board, details for 03b (revised), CR-01, 03c, 03d, 03e, Phase 04 still on hold, Admin Console proposal under Phase 05 extended and still "proposed, not approved", Phase 08 product delivery items (smoke test, optional PL/SQL wrapping, Install, Developer and Admin Guides, Troubleshooting). Phase 04 draft files not changed.
- No rename, build, import or schema change. Nothing committed or pushed.
- Files: `docs/phases/phase-03b-productization/README.md`, `docs/change-requests.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Continuous runner set up (no build started)
- Recorded answers Q68 to Q76 and two new rules as decisions D-093 to D-103 (D-092 is final; row-count rule D-102; continuous runner D-103). Updated CR-01 with the decided target (1366x768 laptop screen, no page scroll, internal scrolling of Quick access and Menus). Phase 03b README: status Approved, questions closed.
- **CLAUDE.md rewritten** (the ten proposed rule changes applied): TIPL product context, `ptl` module key, local commits allowed (never push), ownership rules (5.1), upgrade rules (5.2), target layout (6), import only through `tools/apex_import.sh` (7), authentication principle (8), testing rules incl. row counts (9), safety rules (10).
- `docs/phases/phase-03b-productization/tasks.md`: 47 tasks (45 AUTO, 2 STOP-USER: T08 move repository, T47 browser pass and review), each with goal, files, steps, pass rule, undo and docs; Rollback section R1 to R3; `defects.md`; `docs/phases/CURRENT`.
- Runner: `.claude/commands/next-step.md`, `.claude/commands/phase-status.md`, `tools/phase_tasks.py` (reads and updates the task list), `.claude/settings.json` (permissions and guard hook), `tools/hooks/guard.py`, `tools/apex_import.sh` with `tools/apex_allowed_ids.txt`.
- Phase 03c: `docs/phases/phase-03c-extensibility/` with the STOP-USER task T01 and `test-identities.md` (step-by-step creation of the free Entra, Google, OIDC, SAML, LDAP and database-account test identities; secrets only in APEX Web Credentials by the project lead).
- Validation without changes: guard hook tested with 12 sample tool calls (6 blocked, 6 passed); `apex_import.sh` refusal paths tested (no id, bad id, id not allowed, folder outside the repository, missing folder) and `--dry-run`; `phase_tasks.py status` and `dry-run T01`. No database object, application or data was changed in this step. Nothing committed or pushed (T01 makes the first commit).
- A later attempt to tighten `.claude/settings.json` was refused by the auto-mode classifier (see the summary to the project lead); the file on disk is the first version.
- Files: `CLAUDE.md`, `.claude/`, `tools/` (`apex_import.sh`, `apex_allowed_ids.txt`, `phase_tasks.py`, `hooks/guard.py`), `.gitignore`, `docs/phases/CURRENT`, `docs/phases/phase-03b-productization/` (`tasks.md`, `defects.md`, README), `docs/phases/phase-03c-extensibility/`, `docs/change-requests.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-03 - Runner setup completed (no build started)
- Re-validated the runner without changes: `phase_tasks.py status` (47 tasks, 45 AUTO, 2 STOP-USER, next T01) and `dry-run T01`; `.claude/settings.json`, `.claude/commands`, `tools/apex_import.sh`, `tools/hooks/guard.py` present as recorded in the previous entry.
- `docs/04-environment-setup.md`: new section "SQLcl MCP server (`.mcp.json`)": the file holds a machine-specific SQLcl path that each developer must adjust and that must be updated when the SQL Developer extension updates.
- Phase 03b build not started. Nothing committed or pushed (T01 makes the first commit).
- Files: `docs/04-environment-setup.md`, `docs/work-log.md`.

## 2026-12-03 - Guard hook tightened (no task started)
- `tools/hooks/guard.py` now also blocks (exit code 2, message on stderr): (1) `find` with `-delete`, `-exec`, `-execdir`, `-ok`, `-okdir`; (2) `shred` on a path outside the repository or `/tmp` (paths with a shell variable cannot be checked and are blocked); (3) any Bash command that names a secret path: `~/.dbtools/connections`, `Wallet_*`, `cwallet.sso`, `ewallet.p12`, a dot-env file, any `*.pem` or `*.key` file, `~/.claude.json` (checked on the whole command line, whatever the command word); (4) `sort -o` / `--output` (also `-uo`, `-ofile`, `--output=file`) to a file outside the repository.
- New self-test: `python3 -I tools/hooks/guard.py --self-test` runs 51 blocked and allowed examples (old and new rules) through the real hook by stdin and compares the exit codes. Result: 51 cases, 0 failed.
- Known effects: `shred` of the test-password files in `~/.cache/ptl-test/` is now blocked (outside the repository and /tmp); a Bash command whose text mentions a secret file name (for example a heredoc or commit message) is blocked, so such text is written with the Edit or Write tool. `.claude/settings.json` was not changed. No database, application or data change; nothing committed or pushed.
- Files: `tools/hooks/guard.py`, `docs/work-log.md`.

## 2026-12-03 - Guard: shred allowed in the test scratch folder
- `guard.py` allows `shred` inside the resolved `~/.cache/ptl-test/` only (`~/.cache/other`, `ptl-test-evil`, `..` escapes and other home folders stay blocked); new `tools/test_scratch.sh` creates the folder with mode 700 and password files with mode 600 (rule added to `next-step.md`, `tasks.md` rule 4 and T10, CLAUDE.md section 8); self-test 56 cases, 0 failed. No task started; nothing committed.

## 2026-12-03 - Phase 03b T01: working branch and setup commit
- Created branch `phase-03b` from `main`; committed the planning documents, `.claude/`, runner tools and `.mcp.json` (no secrets: only a local SQLcl path).
- `.gitignore` gets `__pycache__/` so the compiled guard hook file is not committed.
- Test: branch is `phase-03b`, working tree clean, `phase_tasks.py status` runs. No database change.
- Files: `.gitignore`, `docs/work-log.md`, `docs/phases/phase-03b-productization/tasks.md`, setup files.

## 2026-12-03 - Phase 03b T02: safety tag
- Tag `before-productization` set on the T01 commit (the safe point named in the Rollback section of `tasks.md`). Test: tag equals HEAD before this commit. No database change.
- Files: `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T03: baseline recorded
- New `tools/backup/baseline_counts.sql` (read-only inventory: rows and hash per `dcm_`/`ptl_` table, objects by type, invalid objects, APEX applications) and `docs/phases/phase-03b-productization/baseline.md` with the output.
- Ran the three existing database test scripts: 24 + 48 + 26 PASS, 0 FAIL; counts and hashes before and after identical; 0 invalid objects; 4 APEX applications.
- Finding: the task rule said 30 PASS for phase 03, but the script holds 26 checks (the closed Phase 03 record of "30" was a miscount). All checks pass; baseline for suite R is 98. Recorded in baseline.md; tasks.md pass rule corrected.

## 2026-12-03 - Phase 03b T04: backup of the database DDL
- New `tools/backup/backup_ddl.sql` (dbms_metadata, one file per object, `NN_<type>_<name>.sql`, read-only) and `tools/backup/backup_all.sh [prefix]` (creates `~/dcm-backups/<timestamp>/` mode 700, writes `LATEST`, runs the DDL step and, once they exist, the data, APEX and finish steps of T05 to T07).
- Result for prefix `dcm` (folder `~/dcm-backups/20261203-165620`): 67 object files (15 sequences, 15 tables, 10 indexes not backing a constraint, 4 views, 5 package specs, 5 bodies, 13 triggers) = 67 objects of `user_objects`; plus 5 foreign-key files (`30_refcons_*`); no empty file; `00_run_all.sql` lists each of the 72 files once, in run order. Foreign keys come after all tables.
- Files: `tools/backup/backup_ddl.sql`, `tools/backup/backup_all.sh`, `docs/work-log.md`. No database change.

## 2026-12-03 - Phase 03b T05: backup of the table data
- New `tools/backup/backup_data.sh <prefix> <folder>` (called by `backup_all.sh`): tables in foreign-key order (parents first), one INSERT file per table (`set sqlformat insert`, explicit columns, ids kept), `row_counts.csv`, `99_load_all.sql` (ends with commit); files mode 600.
- Result in `~/dcm-backups/20261203-165620/data/`: 15 tables, insert count equals table row count for every table (PASS 15 of 15); counts equal the baseline (for example dcm_menu 280, dcm_activity_log 50). `dcm_brand_asset.content` is null (no BLOB file needed).
- Files: `tools/backup/backup_data.sh`, `docs/work-log.md`. No database change (read-only).

## 2026-12-03 - Phase 03b T06: APEX export backup of the four applications
- New `tools/backup/backup_apex.sh <folder> [ids]` (read-only export, default ids 1100 1101 1110 1112). `apex export ... -exptype APEXLANG` does **not** work with the SQLcl 25.4 in `~/oracle/dbhome` (allowed types: APPLICATION_SOURCE, READABLE_JSON, ...); it works with SQLcl 26.3.2 of the VS Code extension, so the script uses that one (override: `PTL_SQLCL_APEX`). The export writes into `<dir>/<app folder>/`.
- Result in `~/dcm-backups/20261203-165620/apex/`: four exports, `application.apx` aliases DCM-MASTER (1100), DCM-PORTAL (1101), DCM-FIN (1110), DCM-INV (1112).
- Information only (repository stays the source): `diff -rq` against `apex/<folder>` shows 13 / 14 / 29 / 25 differing files (master / portal / fin / inv). They are format differences of the export (for example the generated file name `p09998-change-password.apx` versus the repository's `p09998-change_password.apx`, layout of `source` blocks, `deployments/default.json`), not data loss; the exports are the restore fallback.
- Files: `tools/backup/backup_apex.sh`, `docs/work-log.md`. No database change.

## 2026-12-03 - Phase 03b T07: bundle, checksums, restore rehearsal
- New `tools/backup/backup_finish.sh <folder>`: `repo.bundle` (git bundle --all), `RESTORE.md` (restore commands, Rollback R2), `MANIFEST.sha256` over every file except logs, `chmod -R go-rwx`.
- Backup `~/dcm-backups/20261203-165620/`: 238 files, `sha256sum -c MANIFEST.sha256` all OK, mode 700.
- Rehearsal: `dcm_zz_restore_test` created, the `dcm_config_param.sql` insert file (table name replaced in a scratch copy) loaded: 22 rows = `row_counts.csv` (22); table dropped (0 left). Counts and hashes of all tables before and after identical (`baseline_counts.sql` output compared).
- README: expected test total corrected from 24 + 48 + 30 = 102 to 24 + 48 + 26 = 98 (see T03); safety checkbox annotated (tag and backup done; repository move is T08).
- Files: `tools/backup/backup_finish.sh`, `docs/phases/phase-03b-productization/README.md`, `docs/work-log.md`.

## 2026-12-03 - Phase 03b T08 and T09: repository moved, new location verified
- T08 (project lead): repository cloned to `~/projects/ptl-erp-portal`; origin `https://github.com/nayan-dabhi-tipl/TIPLEERP.git`; branch `phase-03b` and tag `before-productization` are on GitHub; old folder renamed `DCM_ERP.archived-do-not-use`; VS Code opened in the new folder; tree clean.
- T09 checks: path has no OneDrive and no space; branch `phase-03b`; remote shows the GitHub URL; tag present; tree clean; `phase_tasks.py status` runs; `apex_import.sh 1100 apex/dcm-master --dry-run` prints validate + import with `-id 1100`; guard blocks `git push` (exit 2); SQLcl connection TIPLERP (third attempt, the first two failed with a temporary DNS error) and `select user from dual` = `WKSP_TIPLERP`; node v22.22.1, Python 3.14.4. All PASS.
- Files: `CLAUDE.md` (section 10 working location), `docs/work-log.md`, `tasks.md`. No database change.

## 2026-12-03 - Phase 03b T10: regression tooling
- New `tools/test/`: `counts.sh` (snapshot / compare of the row-count rule, built on `baseline_counts.sql`), `run_smoke.js` (suite S, headless Chrome, `--selfcheck`), `lib/db.js`, `lib/users.js`, `package.json` (puppeteer-core 24.2.1, axe-core 4.10.2), `README.md`. The tools detect the prefix (`dcm`/`ptl`) so they keep working after the rename.
- Tests: `counts.sh snapshot a` then `compare a` = no difference (PASS); `run_smoke.js --selfcheck` = 3 PASS, Chrome closed (PASS); `test_scratch.sh check` OK; create and removal of 4 temporary users via `lib/users.js` with snapshot `t10` compare = no difference (PASS).
- Not run yet: the full suite S against the live portal, because the portal base URL is not in the repository (it is read from `PTL_BASE_URL` or `~/.cache/ptl-test/base_url`; the project lead sets it once). Suite S runs at T11 and later.
- Files: `tools/test/*`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T11: baseline Run B0
- Suite S on the unchanged build: first run 53 PASS / 2 FAIL (axe `page-has-heading-one` on FIN and INV pages, a gap never tested in Phase 03). Fix D-104: region template option `js-headingLevel-1` on the 32 pages of DCM-FIN and DCM-INV, `tools/generate_placeholder_pages.py` updated, both applications re-imported (`apex_import.sh` 1110 and 1112, with SQLcl 26.x). Final run: 55 PASS, 0 FAIL. Database scripts 24 + 48 + 26 PASS. Counts snapshot `b0` equal after every run.
- `tools/test/run_smoke.js` gets `--label`; `tools/test/lib/db.js` retries the intermittent ORA-17868 DNS error.
- Files: `apex/dcm-fin/pages/*.apx`, `apex/dcm-inv/pages/*.apx`, `tools/generate_placeholder_pages.py`, `tools/test/run_smoke.js`, `tools/test/lib/db.js`, `docs/decision-log.md`, `docs/phases/phase-03b-productization/test-results.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T12: rename tool with self-test
- New `tools/rename_module.py` (rules R1 to R7 of README 2.4 in order; content and names; `--dry-run`, `--report`, `--apply`, `--selftest`, `--prefix`), `tools/rename_allowlist.txt` (`DCM Shriram`, `DCM ERP`, `DCM_ADMIN` protected from every rule) and the fixture `tools/test/rename_fixture/` (input, expected, allow-list; SQL, APEXlang, CSS, JS, shell, markdown, history file, reference file, binary file, one uncovered line).
- Never touched by default: `.git`, `node_modules`, `docs/reference`, `docs/work-log.md`, `docs/decision-log.md`, `docs/phases/phase-0[0-3]*` (note: this glob also matches `phase-03b` and `phase-03c/d/e`, so their documents are left for the documentation task), fonts, binary files, the tool and its fixture, `.claude`, `tools/hooks` and `CLAUDE.md` (protected files; their rule changes are made by hand).
- Tests: `--selftest` PASS (dry run changes nothing; apply equals expected for 10 files; second apply changes nothing; report lists exactly the one uncovered line); `python3 -m py_compile` PASS. A dry run on the real tree changed nothing (160 files with replacements, 62 renames, 79 uncovered lines: the T13 report will review them). No database change.
- Files: `tools/rename_module.py`, `tools/rename_allowlist.txt`, `tools/test/rename_fixture/**`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T13: dry-run rename report
- `tools/rename_module.py` got the word-form rules R2b, R3c to R3g (and `[Ss]hell` in R3e); `tools/rename_allowlist.txt` rewritten with a reason above each entry group. Dry run on the repository: 4,464 replacements (R1 19, R2 70, R2b 2, R3c 12, R3d 2, R3e 28, R3f 13, R3g 1, R3a 2,281, R3b 134, R4 514, R5 12, R6 1,376, R7 0), 159 files, 62 renames, **0 uncovered lines**; no two renames share a target; the report names no absolute path. Selftest PASS, `py_compile` PASS. Nothing changed except the report. No database change.
- Notes: R7 (`dcmPortal`) finds nothing in the current sources; `baseline_counts.sql` keeps `DCM\_%` so that the count tool sees old and new tables during T15 to T20.
- Files: `docs/phases/phase-03b-productization/rename-dry-run.md`, `tools/rename_module.py`, `tools/rename_allowlist.txt`, README section 2.4, `tasks.md`.

## 2026-12-03 - Phase 03b T14: rename applied in the repository, static files 1.3.0
- Tag `before-rename` set; `rename_module.py --apply` (counts equal the dry run: 4,464 replacements, 159 files, 62 renames); `git mv` of 62 files and folders (`apex/ptl-master`, `apex/ptl-portal`, `apex/demo-fin`, `apex/demo-inv`, 15 table files, 5 package pairs, data files, css and static files).
- `assets/VERSION` 1.3.0; `tools/build-assets.sh` rebuilt the minified files (`portal`, `ptl-login`) and copied them to the four applications; the 1.2.3 files were removed; references updated in 8 APEX files.
- Tests (all PASS): second dry run = 0 changes, 0 uncovered lines (so `grep -i dcm` outside the allow-list and history paths prints nothing); `py_compile` of every `tools/**/*.py`, `bash -n` of every `tools/**/*.sh`, `node --check` of the test harness; file count unchanged apart from the 6 version-bumped static files (12 added, 12 deleted in git are renames that git shows as A/D plus the version change); `tools/apex_import.sh <id> <folder> --validate-only` successful for 1100 ptl-master, 1101 ptl-portal, 1110 demo-fin, 1112 demo-inv.
- The database and the imported applications still carry the old names; they are replaced by T15 to T20. Database scripts and smoke suite are not run in this state on purpose (the scripts now say `ptl_`).
- Files: all of `database/`, `apex/`, `assets/`, parts of `tools/` and `docs/` (rename), `assets/VERSION`, `rename-dry-run.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T15: renamed database objects installed next to the old ones
- New `tools/dev/drop_prefix.sql <ptl|dcm> [LIST|DROP]` (views, packages, triggers, tables with `cascade constraints purge`, sequences; refuses any other prefix, tested: `foo` gives ORA-20001, `ptl LIST` before the install listed 0 objects).
- Snapshot `t15`, then `install_phase_01.sql`, `install_phase_02_db.sql`, `install_phase_03_db.sql` (renamed scripts, run with SQLcl 25.4): 0 errors (no ORA-, PLS-, SP2-, Warning in the three outputs).
- Inventory with prefix `ptl_`: 15 tables, 15 sequences, 13 triggers, 4 views, 5 package specs and 5 bodies, 60 constraints, 40 indexes; 0 invalid objects in the whole schema. The new `ptl_` tables hold the seed data (for example `ptl_menu` 280, `ptl_app` 30, `ptl_user` 4, `ptl_activity_log` 0). Compare with snapshot `t15`: no `dcm_` table row count or hash changed; only the new `PTL_` lines and the object totals (tables 16 to 31, packages 5 to 10 and so on) differ.
- Notes: the install scripts have no `exit`, so SQLcl waits for input at the end when stdin is open; run them with `< /dev/null`. The `ptl_user` rows have no password yet (T17 migrates the data and hashes; `set_initial_passwords.sql` stays a manual step of the project lead).
- Files: `tools/dev/drop_prefix.sql`, `docs/work-log.md`, `tasks.md`. Database: new `ptl_` objects only.

## 2026-12-03 - Phase 03b T16: renamed database test scripts
- Snapshot `t16`; `phase_01_tests.sql` 24 PASS, `phase_02_db_tests.sql` 48 PASS, `phase_03_db_tests.sql` 26 PASS, 0 FAIL, on the `ptl_` objects; compare: no difference (both prefixes); 0 invalid objects. No fix needed.
- Files: `docs/phases/phase-03b-productization/test-results.md` (Run B1a), `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T17: data migrated from dcm_ to ptl_
- New `database/install/migrate_dcm_to_ptl.sql` (disable `ptl_` audit triggers, delete seed rows children first, `insert ... select` with explicit column lists parents first with ids and audit columns kept, `restart start with max+1` on every `ptl_` sequence, enable triggers also after an error, one commit; refuses with ORA-20910 when `ptl_user` already has password hashes unless `FORCE`) and `database/tests/migration_dcm_to_ptl_check.sql` (21 checks: rows and hash per table with the mapping on the source side, password hashes, sequences, invalid objects, triggers, aliases).
- Findings: (1) the Autonomous Database session runs parallel DML (ORA-12839 on the first run, rolled back cleanly) so the script runs `alter session disable parallel dml`; (2) `is not distinct from` is 23ai and not allowed (D-013), replaced by `coalesce`; (3) the first version of the guard did not refuse because an empty argument is NULL in PL/SQL, fixed with `coalesce(co_force, '-')` and re-tested; the script therefore ran three times before the fix, which is harmless (delete and insert of the same data); (4) a third mapped column exists beside the two named in the task: `ptl_theme_token.css_variable`.
- Tests: migration check 21 PASS 0 FAIL; a run without argument is refused; `FORCE` run repeats the same result; database scripts 24 + 48 + 26 PASS; counts compare `t17b` no difference; `dcm_` tables unchanged (compare `t17`: only `PTL_` lines differ).
- Files: `database/install/migrate_dcm_to_ptl.sql`, `database/tests/migration_dcm_to_ptl_check.sql`, `test-results.md` (Run B1b), `docs/work-log.md`, `tasks.md`. Database: `ptl_` data only.

## 2026-12-03 - Phase 03b T18: renamed applications imported
- `tools/apex_import.sh` (SQLcl 26.x via `PTL_SQLCL`), in order: 1100 `apex/ptl-master`, 1110 `apex/demo-fin`, 1112 `apex/demo-inv`, 1101 `apex/ptl-portal`: four "Import successful"; `tools/logs/apex_import.log` has four OK lines (commit 48f34ac).
- Dictionary check: aliases PTL-MASTER (1100), PTL-PORTAL (1101), DEMO-FIN (1110), DEMO-INV (1112); workspace application count 4 (equals the baseline, no stray application); authentication, authorizations, application items, processes and computations of 1101, 1110, 1112 are subscribed with `subscription_needs_refresh` = No (3 authentication, 3 authorization, 3 items, 14 processes, 3 computations; `APP_CODE` is the by-design application setting); no application process named `DCM%` is left.
- Not run here by design: the smoke suite (T19). No database table change.
- Files: `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T19: smoke suite on the renamed system
- Snapshot `t19`; `run_smoke.js --label b1`: 55 PASS, 0 FAIL (same as B0, region heights exact, axe 0); counts compare no difference. Portal HTML fetched with a temporary admin copy: 3 hits of "dcm", all client brand text (meta description, badge, company name) or the temporary user name; no old identifier. Result recorded as Run B1c in `test-results.md` (B1b was the migration).
- Files: `docs/phases/phase-03b-productization/test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T20: old dcm_ objects dropped
- Preconditions asserted first (backup manifest 238 of 238 OK, backup row counts equal the live `dcm_` counts, T17 and T19 recorded, repository and a fresh application export free of `dcm_`, no dependency of `ptl_` objects on `dcm_`). Then `tools/dev/drop_prefix.sql dcm`: 52 statements executed. Final inventory: 0 `DCM%` objects; `ptl_` inventory unchanged; 0 invalid; only `DBTOOLS$MCP_LOG` (and its identity sequence) outside `ptl_`.
- Fix to the tool found by this task: `drop_prefix.sql` stopped with "Substitution cancelled" when called with one argument (the form used by the T15 undo step); the second argument now defaults to DROP and both arguments are quoted. The first attempts dropped nothing (checked: 97 objects still there), the third did the job.
- Tests: `DCM%` = 0; `ptl_` counts equal T17; 0 invalid; database scripts 24 + 48 + 26 PASS; smoke suite 55 PASS (one transient Chrome crash, repeated and passed); counts compare `t20` no difference. Recorded as Run B1d.
- Files: `tools/dev/drop_prefix.sql`, `README.md` (2.3 step 4), `test-results.md`, `docs/work-log.md`, `tasks.md`. Database: all `dcm_` objects dropped.

## 2026-12-03 - Phase 03b T21: regression after the rename (Run B1), tag after-rename
- Suite R: database scripts 24 + 48 + 26 PASS; smoke suite S 55 PASS; rename dry run 0 changes and 0 uncovered; dictionary check 26 subscribed components, all `No`; inventory and counts equal the baseline per table (rows all equal; hashes equal except the 3 mapped tables, proven by B1b); 0 invalid. Counts compare `t21`: no difference.
- `tools/rename_allowlist.txt`: the two one-time migration scripts and `drop_prefix.sql` allow-listed with a reason (found by the post-rename dry run: without it a second `--apply` would have rewritten them). Self-test PASS.
- Git tag `after-rename` set on the T21 commit. PB-03 and PB-07 remain for later tasks (T35/T42, T47).
- Files: `tools/rename_allowlist.txt`, `docs/phases/phase-03b-productization/test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T22: repository restructured into core, samples and clients
- `git mv`: `database/` to `core/database/`; `apex/ptl-master`, `apex/ptl-portal` to `core/apex/`; `apex/demo-fin`, `apex/demo-inv` to `samples/demo/apex/`; `assets/` to `core/assets/`; `build-assets.sh`, `generate_placeholder_pages.py`, `placeholder_menus.tsv` to `core/tools/`; the two migration scripts to `clients/dcm/migration/`; new `clients/dcm/{migration,brand,data,hooks,apex}` (with `.gitkeep`), `core/database/ptl_table_owner.csv` placeholder (filled in T34). Paths fixed in `build-assets.sh`, the placeholder generator, `.gitignore`, root `README.md`, `tools/rename_allowlist.txt`.
- Install scripts: `install_phase_01.sql` was not re-runnable (43 errors ORA-00955 / ORA-02264 on a second run). New helper `core/database/install/_run_if_missing.sql` (+ `_skip.sql`) runs a table bundle or constraint script only when the object is missing; used for the 15 tables and 3 constraints. Result: both runs 0 errors, data unchanged.
- New `tools/dev/check_links.py` (relative links of the markdown files). First run found 2 broken links: the T14 rename had rewritten references to the protected wireframe file name `wireframe-dcm-erp-landing.html` in 5 documents and one css comment; restored, the file name is now in the allow-list, and the css comment no longer names the file. `rename_module.py` now never touches `clients/` (client data).
- Tests (all PASS): the three install scripts run twice from `core/database/install`: 0 errors, counts and hashes unchanged (snapshot `t22`), 0 invalid; `core/tools/build-assets.sh` changes no file; `apex_import.sh <id> <folder> --validate-only` successful for 1100, 1101, 1110, 1112 in their new folders; link check 18 links in 40 files, 0 broken; rename dry run 0 changes, 0 uncovered; selftest PASS; every `*.py` compiles, every `*.sh` passes `bash -n`; database scripts from the new folder 24 + 48 + 26 PASS.
- Not changed on purpose: `.claude/settings.json` (already allows both the old and the new database path), `tools/apex_import.sh` (already accepts the new roots), `tools/hooks/guard.py`. Living documents that mention old paths in text are updated in T44.
- Files: moves as above, `core/tools/*`, `core/database/install/_run_if_missing.sql`, `_skip.sql`, `install_phase_01.sql`, `tools/dev/check_links.py`, `tools/rename_module.py`, `tools/rename_allowlist.txt`, `.gitignore`, `README.md`, 5 docs, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T23: seed data split into core, demo and DCM
- Moves: demo data (`ptl_app`, `ptl_menu`, `ptl_role_app`, `ptl_user`, `ptl_user_role`, three sample roles) to `samples/demo/data/`; `set_initial_passwords.sql` to `samples/demo/`; the DCM overrides (`ptl_config_param_dcm_data.sql`, `ptl_theme_token_dcm_data.sql`, replacing the old phase 03 colour-change file) to `clients/dcm/data/`. Core keeps the neutral seed: parameters `Your company` / `ERP`, a neutral 26-token theme (blue and grey, all pairs AA), the role `ERP_ADMIN` with a neutral description. All 379 core and demo merges are insert only. New `core/database/install/install_core.sql`, `samples/demo/install_demo.sql`, `clients/dcm/install_client.sql`; the three `install_phase_0x` scripts no longer load data. New `core/tools/check_contrast.py`.
- `grep -rIi dcm core/` is empty: core text (css comment, meta descriptions, DDL comment, logo script comment) made neutral, the core tests no longer assert DCM values (they read the expected admin user, company name, short name and header colour from the database; the two PO-47 helper scripts take the original company name as an argument), four applications re-imported. The tests are rewritten properly in T29.
- Decision D-105 (placement of the install scripts, insert-only seed, client files change only defaults, status colour thresholds, sample user names).
- Findings: a test edit that does not compile aborts its block without a FAIL line, so a PASS count below the expected total (36 instead of 48) is a failure signal; the contrast check needed the status colours as markers (the accepted DCM palette has 4.38:1 and 3.99:1 there).
- Tests: see test-results.md Run B1f: install scripts twice no change; fresh-install proof 26 of 26 tokens and 22 of 22 parameters equal; grep empty; contrast PASS; 24 + 48 + 26 PASS; smoke 55 PASS; counts `t23` equal.
- Files: `core/database/data/*`, `samples/demo/**`, `clients/dcm/**`, `core/database/install/*`, `core/database/tests/*`, `core/tools/check_contrast.py`, `core/assets/css/ptl-theme.css` and its three copies, three APEX pages, `tools/rename_allowlist.txt`, README 11.3, `docs/decision-log.md`, `docs/work-log.md`, `tasks.md`, `test-results.md`.

## 2026-12-03 - Phase 03b T24: hardcoding H-02 closed (meta descriptions from the company name)
- Master: application item `PTL_COMPANY_NAME` and computation `ptl-company-name` (before header, `ptl_config_pkg.get_text('COMPANY_NAME')`); subscribed in the portal, DEMO-FIN and DEMO-INV. The five meta descriptions (four sign-in pages, portal HOME) use `&PTL_COMPANY_NAME!ATTR.` ("Sign in to the &PTL_COMPANY_NAME!ATTR. portal."). The demo sign-in pages still said "DCM ERP portal" (the rename tool had kept it on purpose); fixed. All four applications imported (1100, 1110, 1112, 1101).
- New `tools/test/check_meta.js` (see test-results.md Run B1g): 13 PASS; counts `t24` equal after the exact restore of the parameter row. Database scripts 24 + 48 + 26 PASS; smoke 55 PASS; 32 subscribed components all `No`; grep dcm in core and demo apex: 0.
- Incident: the first run of the check was terminated by my own timeout while the hostile company name was set; I verified at once that the value, `row_version`, trigger state and users were back to normal (the restore had run), shredded the leftover password file, and hardened the script (entity decoding, restore on SIGTERM/SIGINT, shorter waits).
- Files: master and subscriber `app-items.apx` / `app-computations.apx`, five page files, `tools/test/check_meta.js`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T25: hardcoding H-03 closed (sign-in texts from parameters)
- Core seed (`ptl_config_param_phase_03_data.sql`, insert only): `PORTAL_TITLE` = `ERP Portal`, `LOGIN_HEADLINE`, `LOGIN_TEXT` (the former texts, which were already neutral). `ptl_portal_ui_pkg`: the constants `co_txt_login_head` and `co_txt_login_text` are gone, `get_login_brand_html` reads the two parameters through `ptl_config_pkg`; the portal sign-in page passes `ptl_config_pkg.get_text('PORTAL_TITLE')` as subtitle (the other sign-in pages keep the application name). `install_core.sql` run (0 errors), portal 1101 imported.
- Tests: `phase_03_db_tests.sql` now 28 (PO-05n, PO-05o added, PO-05k no longer asserts the literal); new `tools/test/check_login.js` and `tools/test/lib/params.js` (exact restore of a parameter row; reused by later tasks): 9 PASS; counts `t25` equal after the check; 24 + 48 + 28 DB PASS; smoke 55 PASS. `ptl_config_param` now has 25 rows (new baseline).
- Files: `core/database/data/ptl_config_param_phase_03_data.sql`, `core/database/packages/ptl_portal_ui_pkg.pkb`, `core/apex/ptl-portal/pages/p09999-login.apx`, `core/database/tests/phase_03_db_tests.sql`, `tools/test/check_login.js`, `tools/test/lib/params.js`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T26: hardcoding H-05 closed (css fallbacks from the core default theme)
- New `core/tools/gen_theme_defaults.py` (also `--check`): builds `@layer ptl-default{:root{--ptl-x:#...;}}` from `ptl_theme_token_data.sql` between marker comments in `portal.css`, `ptl-login.css` and `ptl-theme.css`; `build-assets.sh` runs it first and also copies `ptl-theme.css` into the master and the demo applications. The 49 `var(--ptl-x, #hex)` fallbacks and one `#000` were replaced by `var(--ptl-x)` and `black`. Layer choice: the theme css that the database serves is unlayered, so it always wins whatever the load order; a plain `:root` block placed after it would have overridden the database theme.
- `core/assets/VERSION` 1.3.1; old 1.3.0 files removed; references updated in the four applications; all four imported.
- New `tools/test/check_css_defaults.js` (13 PASS). Smoke 55 PASS with axe 0 and identical region heights; database scripts 24 + 48 + 28; counts equal.
- Files: `core/assets/css/*.css`, `core/assets/dist/*`, `core/apex/*/shared-components/static-files/*`, `samples/demo/apex/*/...`, `core/tools/gen_theme_defaults.py`, `core/tools/build-assets.sh`, `tools/test/check_css_defaults.js`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T27: hardcoding H-09 closed (application id base and renderer)
- Finding: the sources contain no application id at all (the id is given at import); the only ids are the 35 subscription references `@/1100/...`, plus the literal 1110 in the database test and ids in the test tools.
- New `core/tools/render_apex.py` (`--base N --out build/apex [--samples] [--list]`; id plan D-078; base 1100 output identical to the sources), `core/tools/install_apex.sh` (render, validate, import in order through `tools/apex_import.sh`; `--validate-only`, `--dry-run`), `core/docs/install-guide.md` (skeleton, id section). `phase_03_db_tests.sql` reads the id of the finance sample application from `apex_applications` by the alias in `ptl_app`; `run_smoke.js`, `check_meta.js`, `check_css_defaults.js` use the new `tools/test/lib/apps.js` (aliases from `PORTAL_APP_ALIAS` and `ptl_app`).
- Tests: see test-results.md Run B1j. `build/` is git-ignored; its rendered copy stays on disk.
- Files: `core/tools/render_apex.py`, `core/tools/install_apex.sh`, `core/docs/install-guide.md`, `core/database/tests/phase_03_db_tests.sql`, `tools/test/*.js`, `tools/test/lib/apps.js`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T28: hardcoding H-11 and H-12 closed (administrator and role constant)
- `ptl_portal_pkg`: constant `co_role_admin`, `is_admin(p_user_name)`, `ensure_admin(p_user_name, p_full_name)` (creates the user and grants the role only when no user holds the role; no commit; errors -20207 and -20208). Master authorization scheme `ptl-is-erp-admin` (per session, no page uses it yet). `install_core.sql [admin_user]` calls `ensure_admin`; new `core/database/install/set_admin_password.sql <user>` (hidden prompt; run only by the person who installs; the agent never runs it).
- Found and fixed: after a package specification change the invalid-object check at the end of `install_phase_01.sql` and `install_phase_02_db.sql` failed (dependents invalid until a later script compiles them): new `_compile_invalid.sql` recompiles invalid `ptl_` objects before each check.
- Tests: new `phase_03b_core_tests.sql` 9 PASS (see test-results.md Run B1k); DB scripts 24 + 48 + 28; smoke 55; subscriptions 32 `No` / 0 `Yes` after re-importing the portal; counts equal (`t28`).
- Files: `ptl_portal_pkg.pks/.pkb`, `core/apex/ptl-master/shared-components/authorizations.apx`, `core/database/install/{install_core,install_phase_01,install_phase_02_db,install_phase_03_db,_compile_invalid,set_admin_password}.sql`, `core/database/tests/phase_03b_core_tests.sql`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-03 - Phase 03b T29: hardcoding H-18 closed (XSS helper scripts without literals)
- `phase_03_xss_setup.sql` and `phase_03_xss_cleanup.sql` rewritten: setup saves value and audit columns of the four rows in `zz_xss_backup` (created by the script, refused when it exists), cleanup restores them exactly (audit triggers disabled only for the restore, enabled again also after an error; each row restored only if it still holds the test string) and drops the table. No data literal remains in the scripts (grep 0).
- Incident (my error, recovered): the first version dropped the backup table in its error handler even for the refused second run, losing the originals of the first run. The four rows were restored from the pre-migration data backup in `~/dcm-backups/` (exact values and audit columns), checked by the snapshot compare `t29` (no difference), and the script was fixed (`l_created`). Details in test-results.md Run B1l.
- Tests: setup then cleanup with compare `t29` equal; guards; DB scripts 24 + 48 + 28 + 9; smoke 55.
- Files: `core/database/tests/phase_03_xss_setup.sql`, `phase_03_xss_cleanup.sql`, README 3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T30: check C-09, the core is clean
- New `core/tools/check_core_clean.sh` + `check_core_clean.py` + `core_clean_allowlist.txt` (rules client, name, hex, host, appid, wksp; the generated css default block and `@/1100/` master references are exempt in the code; every allow-list entry has its reason). Fixed in code instead of allow-listing where possible: `WKSP_TIPLERP` in comments, the DCM example colour in two `ptl_portal_pkg` comments, PO-18a / PO-18b (DCM palette) moved from the core test to the new `clients/dcm/tests/dcm_client_tests.sql` (DCM-01, DCM-02, plus DCM-03 for the brand parameters). The sample user names in the core database tests stay allow-listed (they run on the demo dataset) until the test suite is rewritten on neutral fixtures (T41, T46).
- Tests: planted DCM, Shriram, #123456, a host, 1110, RAHUL and WKSP_ each FAIL in temporary copies, the clean copy passes (see test-results.md Run B1m). Scratch copies removed.
- Found and fixed: `rename_module.py` could leave a placeholder in a file when two allow-list entries overlapped (a whole-file entry over a file that also holds a protected word): `--apply` would have corrupted such a file. `unmask` now repeats; new fixture file `protected.txt` fails with the old code.
- CLAUDE.md already names `core/tools/check_core_clean.sh` in section 5.1 rule 5, so it is not changed here (T44 re-reads it against the built state).
- Files: `core/tools/check_core_clean.{sh,py}`, `core/tools/core_clean_allowlist.txt`, `clients/dcm/tests/dcm_client_tests.sql`, `core/database/tests/phase_03_db_tests.sql`, `core/database/packages/ptl_portal_pkg.pks`, 8 install/test comments, `tools/rename_module.py`, `tools/rename_allowlist.txt`, fixture, README 5.5, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T31: identity seam ptl_session_pkg
- New `ptl_session_pkg` (`get_user_name`, `resolve_login_user`, `e_no_session_user`, constants for the item and the public user), added to `install_phase_03_db.sql`. Master: item `PTL_USER_NAME` and computation `ptl-user-name` (after authentication, `ptl_session_pkg.resolve_login_user(:APP_USER)`), subscribed in the portal, DEMO-FIN and DEMO-INV; all four applications imported. The task text listed "registry": the ownership registry holds tables and is built in T34; the package is covered there.
- Tests: part B of `phase_03b_core_tests.sql` (7), new `tools/test/check_identity.js` (4, reads the item in the real session with `apex_session.attach`), subscriptions 38 `No` / 0 `Yes`, DB scripts 24 + 48 + 26 + 16, smoke 55 (after two unexplained first-page timeouts, see test-results.md Run B1n), C-09 clean, counts equal (`t31`).
- Cleanup: over-long lines in `phase_03b_core_tests.sql` wrapped to 120.
- Files: `core/database/packages/ptl_session_pkg.pks/.pkb`, `core/database/install/install_phase_03_db.sql`, master and subscriber `app-items.apx` / `app-computations.apx`, `core/database/tests/phase_03b_core_tests.sql`, `tools/test/check_identity.js`, README 7.2, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T32: direct APP_USER reads replaced in the database code
- `ptl_session_pkg` gets `find_user_name` (null instead of raising) and `get_audit_user` (portal user, else the database user; never raises or logs). The four views use `find_user_name`; `ptl_log_pkg` (`logged_by`) and the 13 audit triggers use `get_audit_user`. The triggers moved out of the table scripts into `core/database/ddl/triggers/<name>.sql` (`create or replace`, so a trigger change is applied by a re-run: the table scripts are skipped when the table exists); `install_phase_01.sql` now installs the packages (log, session, config, portal, specifications first) and then the triggers; `ptl_session_pkg` moved from `install_phase_03_db.sql` to `install_phase_01.sql`. Comments and the `ptl_user` table comment reworded (the dictionary comment of the existing table is unchanged until the next baseline).
- Behaviour change, on purpose and small: an audit column written by the public user `nobody` now shows the database user instead of `nobody`.
- Tests: see test-results.md Run B1o (grep only the seam; 13 triggers on the seam; DB scripts 24 + 48 + 26 + 19; smoke 55; identity check 4; counts `t32` equal).
- Files: `core/database/packages/ptl_session_pkg.*`, `ptl_log_pkg.pkb`, `core/database/ddl/views/*`, `core/database/ddl/triggers/*` (13 new), `core/database/ddl/tables/*` (triggers removed), `core/database/install/install_phase_01.sql`, `install_phase_03_db.sql`, `core/database/tests/phase_03b_core_tests.sql`, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T33: APP_USER reads replaced in the APEX sources
- 31 replacements in 17 files of `core/apex` and `samples/demo/apex`: `:APP_USER` as an argument is now `ptl_session_pkg.get_user_name` (authorization schemes, page 0 processes, menu search, change password, portal home regions), as an error-log context `ptl_session_pkg.find_user_name`, and the computation `ptl-user-name` is `return ptl_session_pkg.get_user_name` (no read of `:APP_USER` is left anywhere). Display-only `&APP_USER.` kept in 7 places (4 navigation-bar list labels, 3 welcome texts): listed in test-results.md Run B1p. Applications imported in the order 1100, 1110, 1112, 1101.
- New `tools/test/check_login_error.js` (9 PASS: the one sign-in message for a wrong password and an unknown user on all four sign-in pages). Smoke 55, identity check 4, DB scripts 24 + 48 + 26 + 19, subscriptions 38 `No` / 0 `Yes`, C-09 clean, counts `t33` equal.
- Files: 17 `.apx` files, `tools/test/check_login_error.js`, README PB-19, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T34: ptl_install_version and the ownership registry (check C-05)
- New table `ptl_install_version` (class C, insert only: trigger `ptl_install_version_bud` raises -20310 on update and delete) in `install_phase_01.sql` via `_run_if_missing.sql`; `core/database/ptl_table_owner.csv` (16 active tables with class and core-owned columns, 9 planned); `core/tools/check_registry.sh` + `check_registry.py` (C-05). The uninstall script `uninstall_phase_01.sql` was not touched: `uninstall_core.sql` (T36) replaces it and will cover the new table and `ptl_session_pkg`.
- Tests: see test-results.md Run B1q (check green, red for 5 planted problems, part C 7 PASS, DB scripts 24 + 48 + 26 + 26, smoke 55, C-09 clean). Lesson recorded: a test block that does not compile prints no FAIL; every run of `phase_03b_core_tests.sql` is checked against its expected total (26).
- Files: `core/database/ddl/tables/ptl_install_version.sql`, `core/database/ddl/triggers/ptl_install_version_bud.sql`, `core/database/install/install_phase_01.sql`, `core/database/ptl_table_owner.csv`, `core/tools/check_registry.{sh,py}`, `core/database/tests/phase_03b_core_tests.sql`, README 5.2, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T35: baseline, upgrade layout and the runner
- New: `core/database/baseline/manifest.txt` (59 scripts) + README, `core/database/upgrade/` (README, no scripts yet), `core/database/VERSION` 1.0.0, `core/tools/upgrade_core.{sh,py}` (checksum per script, `once` refusal, run and record OK or FAILED, invalid-object check, interim client data snapshot for an upgrade, `--status`, `--dry-run`, `--adopt-baseline`), `core/tools/check_manifest.py`, `tools/test/check_upgrade_core.sh`. Decision D-106.
- `ptl_install_version`: unique key now (script, checksum, status) (live table altered, `ptl_install_version.sql` and test IV-03 updated) so that a FAILED row and a later OK row for the same script can both be recorded in an insert-only table.
- On the live database: the baseline was back-filled once (59 rows); the runner then reports "nothing pending" twice; only `ptl_install_version` changed (counts `t35` vs `t35b`). Mutating tests (FAILED path, changed code script) were run in temporary copies and cleaned up exactly (see test-results.md Run B1r).
- Limit documented: reverting a file to an older recorded checksum counts as applied (change code forward). Fresh install through the runner is rehearsed in T42; `install_core.sql` calls the runner in T36.
- Files: see above plus README 5.3, `docs/decision-log.md`, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T36: install_core, uninstall_core and their guards
- `install_core.sql` rewritten as the parameterised installer (schema guard, app id base check, runner via `host`, post checks, `ensure_admin`, `PORTAL_BASE_URL`); `uninstall_core.sql` new (confirm / force / dry_run, client table guard, drops only `ptl_` objects); `install_phase_01/02_db/03_db.sql` marked SUPERSEDED. First real upgrade script `core/database/upgrade/0001_add_portal_base_url.sql` (insert-only parameter `PORTAL_BASE_URL` = NOT_SET), release 1.0.1: the runner now takes the baseline version from `# baseline_version:` in the manifest and the current version from the last script (`VERSION` file kept equal by `check_manifest.py`); the runner got `--expect-user`. `check_registry.py` also compares the core tables listed in `uninstall_core.sql` with the registry (R and C).
- Safety: a full backup of the ptl_ data was made before the uninstall script was run against the live schema (`~/dcm-backups/20261204-041915`, manifest 244 of 244 OK). Only the dry-run and the refusal paths were executed live (the force path only as a dry run), as the task allows.
- Tests: see test-results.md Run B1s (dry run lists 56, three refusals drop nothing, install first run applies 0001, second run changes nothing, guards, base address with exact restore, regression 24 + 48 + 26 + 26, smoke 55, all checks clean).
- Files: `core/database/install/{install_core,uninstall_core,install_phase_01,install_phase_02_db,install_phase_03_db}.sql`, `core/database/upgrade/0001_add_portal_base_url.sql`, `core/database/VERSION`, `core/database/baseline/manifest.txt`, `core/tools/{upgrade_core.py,check_manifest.py,check_registry.py,core_clean_allowlist.txt}`, README 11.3, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T37: checks C-01 and C-06
- New: `core/tools/sqlscan.py` (statement reader), `check_c01_static.py` + `c01_allowlist.txt` (empty), `check_c06_lint.py`, `core/tools/test/fixtures/` (10 fixtures) and `core/tools/test/selftest_c01_c06.py`; the runner lints pending numbered scripts before it runs (`--skip-lint` for tests); `tools/test/check_upgrade_core.sh` got the lint-refusal check. Removed `core/database/install/uninstall_phase_01.sql` (superseded by `uninstall_core.sql`, and it dropped client tables).
- Tests: see test-results.md Run B1t (10 of 10 fixtures, 4 planted violations on the real script each FAIL, runner refuses, regression 24 + 48 + 26 + 26, counts equal). Fixture foreign name `acme_x` instead of `dcm_x` to keep C-09 and the rename tool clean.
- Files: the tools above, fixtures, `tools/test/check_upgrade_core.sh`, `core/tools/upgrade_core.py`, README 5.5 area and PB-20 / PB-23, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T38: checks C-02 and C-03
- New: `core/database/tests/check_c02_dependencies.sql`, `check_c03_foreign_objects.sql`, wrappers `core/tools/check_c02.sh` and `check_c03.sh` (snapshot / compare in the scratch folder). The real schema has 161 dependencies (all allowed) and no foreign object (system-generated names and `DBTOOLS$MCP_LOG` are not listed, with the reason in the script).
- Tests with temporary client probes `dcm_zz_client_probe`, `dcm_zz_client_pkg` and a planted `ptl_zz_bad_v` (see test-results.md Run B1u); all removed, counts `t38` equal. Bug found and fixed in my `check_c03.sh` (pipefail made a failing compare return PASS).
- Files: the four files above, README 5.5 area and PB-21, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T39: check C-07, client data snapshot
- New `core/database/tests/snapshot_client_data.sql` (13 tables, explicit column manifest generated from the dictionary, UTC timestamps, chunked BLOB hash, `UNCOVERED` report) and `core/tools/check_c07.sh` (snapshot, compare, `--file` to compare a snapshot taken inside a test session). `check_registry.py` checks the table list against the registry. The runner now uses this snapshot (the interim one of T35 is gone).
- Tests: see test-results.md Run B1v (identical snapshots, one updated K row reported by table name and rolled back, BLOB sensitivity proven with the audit trigger disabled for that test only and restored exactly, runner integration with a temporary changed code script cleaned up, regression, counts `t39` equal). Note for T41: with strict equality a probe that inserts a default row into `ptl_config_param` changes that table's count; the runner treats added rows as a note, so T41 will state how the proof treats declared additions.
- Files: the two new files, `core/tools/check_registry.py`, `core/tools/upgrade_core.py`, README 5.5 area and PB-25, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T40: check C-04, client applications untouched by a core change
- New `core/tools/check_c04_apps.sh` (snapshot / compare, hash per exported file, allow-list `c04_allowlist.txt` empty today) and README 5.5 area / PB-26. Tests with a real master re-import (all 84 files of the two demo shells unchanged) and a planted page change (detected by name); the real shell and the other subscribers were re-imported afterwards (subscriptions 38 `No` / 0 `Yes`).
- Files: `core/tools/check_c04_apps.sh`, `core/tools/c04_allowlist.txt`, README, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T41: upgrade proof with client data present
- New: `core/tools/upgrade_proof.{sh,py}`, `core/database/tests/upgrade_probe/` (0001_zz_probe.sql, proof_setup.sql, proof_cleanup.sql), `upgrade_probe_bad/0002_zz_probe_update.sql`, `core/tools/c07.py` (snapshot compare with declared additions), `c06_allowlist.txt`. Design change D-107: the C-07 snapshot gets row-level hashes (class K), upgrade scripts declare added rows (`-- adds-rows: <table>`), C-06 enforces the declaration, the runner compares with the declarations; the runner gained `--extra-upgrade` (tests only). The snapshot script's `add_table` takes the table class.
- Result: the proof passes 16 of 16 (see test-results.md Run B1x); counts and C-07 equal the start after the cleanup; no probe object, test user, logo or changed value remains.
- Incident (mine, recovered): the proof's first run failed in the setup (parallel DML) and, without saved state, left `RECENT_PAGE_COUNT` at the forced test value 8. I read the exact original row from the verified backup of T36, restored it with the trigger disabled for that statement only, and proved the restore with the snapshot compares; the proof was then hardened (stop before any change when the setup fails, restore only from saved state) and run again until green.
- Correction: the T37 record overstated the fixtures (the passing C-06 fixture had never been created); created and verified now, correction written into test-results.md.
- Files: the files above, `core/tools/upgrade_core.py`, `check_c06_lint.py`, `check_c07.sh`, `snapshot_client_data.sql`, 12 fixtures, README 5.5 area and PB-25, `docs/decision-log.md`, `test-results.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T42: install-from-zero rehearsal and restore
- Uninstalled all `ptl_` objects, installed core (60 scripts), demo and DCM client data, restored the 13 client tables from backup `20261204-075948` with the new `core/tools/restore_client_data.py` (`--replace` for a fresh install because seed ids differ). Business snapshot, row counts, C-02, C-03, C-05, C-09, smoke suite (55) all pass.
- Fixes: `upgrade_core.py` applies `c06_allowlist.txt` in the lint; `snapshot_client_data.sql` and `check_c07.sh` get the `BUSINESS` mode; `backup_finish.sh` RESTORE.md no longer names a fixed tag only and mentions the restore tool.
- Incident (mine): two overlapping background installs; stopped, uninstalled, reran once.
- Files: `core/tools/restore_client_data.py`, `core/tools/upgrade_core.py`, `core/tools/check_c07.sh`, `core/database/tests/snapshot_client_data.sql`, `tools/backup/backup_finish.sh`, `test-results.md`, README, `tasks.md`.

## 2026-12-04 - Phase 03b T43: Developer Guide and Install Guide skeletons
- New: `docs/guides/README.md`, `install-guide.md`, `developer-guide.md`, `tools/check_docs_links.py`. Only commands run in this phase are written; unbuilt chapters are marked planned.
- Test: `check_docs_links.py` PASS; all 17 referenced scripts exist. Files: the four above, `test-results.md`, `tasks.md`, `docs/work-log.md`.

## 2026-12-04 - Phase 03b T44: living documents, CLAUDE.md, mapping notes
- README.md rewritten for the product; mapping notes in docs/00 to 05; docs/03 and 04 corrected; CLAUDE.md aligned with the built state; removed superseded `install_phase_0x` scripts and three helper scripts nothing uses any more.
- Tests: database scripts 24 + 48 + 26 + 26, C-01, C-02, C-05, C-09, manifest, docs links: all PASS. Files: the documents above, `core/database/install/` (6 files removed), three test script headers, `test-results.md`, `tasks.md`.

## 2026-12-04 - Phase 03b T45: quality check (axe, CSP, Lighthouse, layout)
- New `tools/test/check_lighthouse.js`. Results in test-results.md Run B2: suite S 55 PASS, layout 58/100/203/301/460, Lighthouse A11y 100, BP 100, SEO 63 (only is-crawlable) on sign-in and landing, desktop and mobile; counts equal.
- Files: `tools/test/check_lighthouse.js`, `test-results.md`, `tasks.md`, `docs/work-log.md`.

## 2026-12-04 - Phase 03b T46: full regression, review checklist, phase documents
- New `core/tools/check_core.sh` (C-01 to C-09 in one run), `review-checklist.md`, Run B3 in `test-results.md`, decision D-108, README exit criteria and "as built", phase plan status. Allow-list of the rename tool now protects mapping notes. `upgrade_proof.py` made robust against empty tool output and network errors (retry in `scalar`).
- Results: scripts 24 + 48 + 26 + 26, smoke 55, check_core all PASS (C-08 skipped), C-04 84 files unchanged, proof 16 of 16, subscriptions 38 / 0 refresh, counts equal baseline except config_param +4 (new parameters). Network flakes recorded as doubt D4.
- Files: the above plus `tools/rename_allowlist.txt`, `tasks.md`, `docs/01-phase-plan.md`, `docs/decision-log.md`.

## 2026-12-04 - Phase 03b T47 RETURN: DEF-03b-01 fixed, DEF-03b-02 closed
- Project lead's browser pass: `demo-inv/home` refused for four users; Recent pages question. **Cause DEF-03b-01** (activity log, reproduced): one APEX session reused for four users after Back to a sign-in page; the `PTL_USER_NAME` computation re-read the old item and authorization results were cached per session. Fix: computation from the login in master, portal, demo-fin, demo-inv (re-imported), `ptl_auth_pkg.authenticate` resets authorizations after a sign-in in an existing session (applied by the runner, C-07 unchanged). **DEF-03b-02:** by design (wireframe, FR-14), proven by test.
- New `tools/test/check_access.js` (30 PASS; 8 FAIL with the bug planted). Full regression PASS. Files: the four `app-computations.apx`, `ptl_auth_pkg.pkb`, `check_access.js`, `defects.md`, `test-results.md` (Run B4), `review-checklist.md`, `decision-log.md` (D-109), `docs/work-log.md`.
- Incidents (mine): the first two runs of `check_access.js` timed out in navigation (longer timeouts now); one wrong assumption in the Recent pages test (history from earlier steps) corrected.

## 2026-12-04 - Phase 03b T47 and phase closure
- Project lead's browser pass: all checks Y (RAHUL ok and refused for demo-inv, PRIYA allowed for demo-inv and refused for demo-fin, AMIT 20 tiles, DCM_ADMIN 30 tiles, user switch follows the new user, console clean, install guide understandable). Review: PASS WITH CONDITIONS (C1 restore guard in 03d, C2 session fixation in 03c).
- `review-checklist.md` closed (items and doubts in number order, D9 added, decisions section); T47 DONE; phase README, phase plan, decision D-110; conditions added to the scope of 03c (README) and 03d (phase plan). Not merged, not pushed.
- Files: `docs/phases/phase-03b-productization/{review-checklist.md,README.md,tasks.md}`, `docs/01-phase-plan.md`, `docs/phases/phase-03c-extensibility/README.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-04 - CR-01: task list written
- Branch `cr-01` (from the merged `main`). New folder `docs/phases/cr-01-one-screen-landing/` with `tasks.md` (T01 to T12: safe point and measurement tool, design and decision, compact top band, fit-to-viewport and internal scroll areas, JS check, build and import of version 1.4.0, matrix measurement, quality, test update and regression, documents, final regression, STOP-USER browser check), `README.md`, `defects.md`, `test-results.md`. `docs/phases/CURRENT` now names it. The change request and the phase plan point to the new folder (the change request first named `cr-01-landing-height`).
- No code, css or database change yet.

## 2026-12-04 - CR-01 T01: safe point, measurement tool, baseline
- Tag `before-cr-01`. New `tools/test/check_landing_fit.js` (`--measure <label>`; `--check` follows in T07): 9 fit-mode windows including the real laptop sizes 1366x620, 1536x730, 1280x600 and 1440x780, plus 1024x768 and the widths 360, 400, 768, for three temporary users with and without history. Run C0 recorded in `docs/phases/cr-01-one-screen-landing/test-results.md`: the page scrolls in every window with history (56 to 566 px) and below 900 px height without history.
- RAHUL with history is 59 px higher than in the CR-01 measurement (1166 against 1107); all other cells equal; recorded, not investigated further.
- Counts equal, 0 temporary users. Files: `tools/test/check_landing_fit.js`, `test-results.md`, `tasks.md`.

## 2026-12-04 - CR-01 T02: layout design and decision
- README section "Design" (rules R1 to R11, budget table for the nine windows including 1366x620, 1536x730 and 1280x600), decision D-111. Result for the project lead's question: 1280x600 fits by the budget (Quick access body 296 px, Menus list 282 px with the footer hint hidden below 680 px high), so no proposal; T07 measures it and the threshold is the first thing to change if a region falls below 240 px.
- Files: `docs/phases/cr-01-one-screen-landing/README.md`, `docs/decision-log.md`, `docs/work-log.md`, `tasks.md`.

## 2026-12-04 - CR-01 T03: compact top band
- `core/assets/css/portal.css`: 16 lines appended (no existing rule changed), all inside `@media (min-width: 961px) and (min-height: 600px)`. Rules added: `.greet` (one row, no wrap, 8px padding, min-height 56), `.greet > div:first-child` (heading and designation on one line), `.greet h1` (24px, ellipsis), `.greet p` (no margin, ellipsis), `.stat` (gap 18), `.stat div` (label beside the number), `.stat b` (inline, 18px), `.strip` (padding 8px 52px), `.strip-h` (visually hidden, still in the HTML for assistive technology), `.tile` (height 104px, padding 10px, gap 4px), `.tile .aic` (30px), `.tile b` (two lines, clamp). No colour literal; the generated default-theme block is untouched.
- Tests: esbuild parses the css, `check_core.sh` PASS (C-09 0 hits). The measurement follows in T07 after the build (T06).

## 2026-12-04 - CR-01 T04: page fits the viewport, two scroll areas
- `core/assets/css/portal.css`: second fit-mode block (page and form 100dvh, grid rows 58px / auto / auto / 1fr, columns as flex containers with `min-height: 0`, Quick access aside scrolls with a sticky title, Menus panel as flex column with the list `.mgrid` as the scroll area, compact panel header, focus ring offset inside the areas) and a third query (`max-height: 679px`) that hides the footer hint. No existing rule changed.
- `core/database/packages/ptl_portal_ui_pkg.pkb`: `tabindex="0"` on the Quick access aside; `tabindex="0" role="region" aria-label="Menus of <application>"` on each `.mgrid` (name through `esc`). Applied with `python3 core/tools/upgrade_core.py`: 1 script, 0 invalid, C-07 unchanged.
- Tests: `phase_03_db_tests.sql` 26 PASS (no test named the old markup), `check_core.sh --with-snapshots` PASS, counts compare: only `ptl_install_version` 61 to 62 rows (the applied package script), all other tables equal; css parses. The browser effect is measured in T07 after the build.
- Files: `portal.css`, `ptl_portal_ui_pkg.pkb`, README, `tasks.md`, work log.

## 2026-12-04 - CR-01 T05: behaviour of the scroll areas (source)
- `core/assets/js/portal.js`: three changes (panel switch resets the menu list scroll, the "Most used" click scrolls the strip instead of calling `scrollIntoView`, the live refresh keeps the scroll position and focus of Quick access). List of places in `test-results.md` Run C0b; T07 gets the matching browser checks (step 2b of `tasks.md`).
- Tests: esbuild and `node --check` PASS, `check_core.sh` PASS.

## 2026-12-04 - CR-01 T06: build, version 1.4.0, import
- `core/assets/VERSION` 1.3.1 to 1.4.0; `core/tools/build-assets.sh`; new `portal.1.4.0.min.css/js` and `ptl-login.1.4.0.min.css` in `core/assets/dist/` and in the static files of the four applications; the 1.3.1 files were removed (git rm) and every reference in `application.apx` and `static-files.apx` of master, portal, demo-fin and demo-inv now names 1.4.0.
- `core/tools/install_apex.sh --base 1100 --samples`: 4 validations and 4 imports OK (`tools/logs/apex_import.log`: 1100, 1110, 1112, 1101).
- Tests: `check_core.sh` PASS; dictionary: 4 applications, 0 components with `subscription_needs_refresh` = Yes, 0 invalid objects; counts `cr06` no difference; the served `portal.1.4.0.min.css` (status 200 without a cookie) contains the fit-mode query and `100dvh`; the landing page and the sign-in page list the 1.4.0 files and no 1.3.1 file.
- Files: `core/assets/VERSION`, `core/assets/dist/*`, the static files and references of the four applications.

## 2026-12-04 - CR-01 T07: re-measure the matrix
- `tools/test/check_landing_fit.js --check <label>` (rules and behaviour checks; `--only-behaviour` for a quick run). Run C1 in `test-results.md`: 60 of 60 fit-mode cells (3 users x with and without history x 10 windows including 1366x620, 1536x730, 1280x600, 1440x780, 1024x768) have overflow 0, header 58, band at most 190 px, both scroll areas at least 240 px visible, focusable and named; 18 of 18 stacked comparisons equal the baseline; keyboard, 200% zoom, panel switch reset, live refresh and Most used checks PASS. No css change was needed after T06 (no fix attempt).
- Counts equal, 0 temporary users. Files: `tools/test/check_landing_fit.js`, `test-results.md`, README exit criteria, `tasks.md`.

## 2026-12-04 - CR-01 T08: quality
- New `tools/test/check_landing_axe.js`. Run C2: axe 0 in 7 states (incl. focused scroll areas, 200% zoom, phone), CSP 0, console 0, Lighthouse A11y 100 / BP 100 / SEO 63 (only is-crawlable) unchanged, smoke 54 of 55 (the one expected failure is the old region-height expectation, updated in T09), counts equal.

## 2026-12-04 - CR-01 T09: tests updated, regression
- `tools/test/run_smoke.js`: region-height expectation for the fit-mode layout (58 / 56 / 126 / 508 / 508) and a new no-scroll check; `tools/test/README.md` updated. Run C3: database 124, smoke 56, check_access 30, landing fit and axe, check_meta 13, login 9 / 9, identity 4, css defaults 13, upgrade_core 8, docs links, rename dry run, check_core: all PASS; two transient navigation timeouts (smoke, check_meta) repeated once and passed. Counts equal.

## 2026-12-04 - CR-01 T10: documents
- `docs/change-requests.md` (CR-01 status and "As built"), `docs/05-functional-spec.md` (layout note CR-01 and a pointer in FR-09, FR-10, FR-12, FR-13, FR-14), `docs/phases/phase-03-portal/README.md` (section 17, later change), `docs/guides/developer-guide.md` (section 9, fit mode and how to change and test it), the CR-01 README ("As built" with the measured numbers), `docs/01-phase-plan.md` (status board).
- Tests: `check_docs_links.py` PASS, `rename_module.py --dry-run` 0 files / 0 uncovered, `check_core.sh` PASS.

## 2026-12-04 - CR-01 T11: final regression and review checklist
- Run C4 in `test-results.md`: database 124, check_core with snapshots, smoke 56, check_access, check_landing_fit (60 fit cells, 18 stacked), check_landing_axe (7 states), check_meta 13, login 9 / 9, identity 4, css defaults 13, upgrade_core 8, docs links, rename dry run, Lighthouse A11y 100 / BP 100 / SEO 63, performance 94 / 100 (landing): all PASS. Repeated once after transient errors: three database scripts and one query (`ORA-17868`), the first Lighthouse run (FCP 18 s).
- Counts `cr11` and `cr11b` equal; against T01 only `ptl_install_version` +1 (T04 package re-apply). 0 invalid objects, 0 `ZZ` users, 0 secret hits.
- New `review-checklist.md` (13 items, 6 doubts); README status and exit criteria. Tag `cr-01-ready`.

## 2026-12-04 - CR-01 T12: browser check, review PASS, CR-01 closed
- The project lead's browser check in real Chrome (Run C5): all eight answers Y. `review-checklist.md` signed (Nayan Dabhi, 2026-12-04, PASS, CLOSED).
- Closed in the CR-01 README, `docs/change-requests.md`, `docs/01-phase-plan.md` (03c marked next, with condition C2 and doubt D8), decision D-112.
- Not merged and not pushed by Claude Code; the project lead merges `cr-01` into `main`.

## 2026-12-04 - Phase 03c: task list written
- Branch `phase-03c` from `main` after the CR-01 merge. `docs/phases/phase-03c-extensibility/tasks.md` (T01 to T23): safe point and backup (T01); session fixation spike and fix with tests that fail on the old build (C2 / D9, T02 and T03); D8 measurement (T04); spikes AU-S1 to AU-S3 without an external provider (T05 to T07); one batched stop T08 (test identities for 03c and 03e, browser check of the session fix, D8 and spike decisions); spikes with the real OIDC provider and the starter shape (T09); starter manifest and spikes ST-S1 to ST-S3, `PTL-STARTER`, `new_app.py`, `sync_apps.py`, DEMO apps as copies (T10 to T14); feature switch table, hooks tables, `ptl_hook_pkg`, hook points, C-08 (T15 to T19); switches enforced (T20); documents, regression, final stop (T21 to T23). The old stub task T01 (test identities) is now part of T08.
- `docs/phases/CURRENT` points to `phase-03c-extensibility`; phase README status IN PROGRESS.

## 2026-12-04 - CR-02 recorded: ready-made themes with Light and Dark mode
- New requirement from the project lead, recorded only (nothing built, no 03c task run): `docs/change-requests.md` (CR-02 with request, placement, design notes, what was found about the original wireframe colours), `docs/01-phase-plan.md` (Phase 04 reserves the user-menu entry; Phase 05 theme module and exit criteria; switch list), `docs/phases/phase-03c-extensibility/tasks.md` (`THEME_SWITCHER` in T15 seed and T20 record), decision D-113.
- Search for the original wireframe colours: the two git versions of the wireframe (`06cabbf`, `f94fb41`) already use the DCM colours; no earlier palette exists. Open question Q-CR02-1.

## 2026-12-04 - CR-02: original wireframe colours received
- The project lead supplied the ten light/dark tokens of the first wireframe (before the DCM colours). Recorded in `docs/change-requests.md` CR-02 as the source of the "Original wireframe" theme, with the Phase 05 derivation rule (derive the other tokens, check AA, adjust only on failure, record each adjustment), Forest based on the Agri green preset and dark variants on the Night preset. `docs/01-phase-plan.md` and D-113 updated. Nothing built.

## 2026-12-04 - Phase 03c T01: safe point, backup and baseline
- Tag `before-03c` on `ec53db8`. Counts snapshot `p03c` (17:36) and **T01 backup `~/dcm-backups/20261204-173629`** (`backup_all.sh ptl`; manifest 244 lines OK, 252 files, `RESTORE.md`, mode 700, 0 `ZZ` rows), both taken with no other session running. A second runner session was active until about 17:30: its orphaned regression and test processes were stopped or allowed to finish their own cleanup; 0 `ZZ` users, rows and objects and 0 invalid objects were confirmed, counts equal to its `p0` snapshot, `pw` shredded. `~/dcm-backups/20261204-171414.incomplete` (partial) and `20261204-171812` (complete, but taken while the other session was open) are kept as they are; `LATEST` names the T01 backup.
- Phase files from the template: `test-plan.md` (27 test ids by area), `test-results.md` (Run P0), `defects.md` (empty).
- Run P0 (suite R, 17:38 to 18:52): database 124, check_core with snapshots and apps, smoke 56, access, axe, meta 13, login 9, login error 9, identity 4, css defaults 13, upgrade_core 8, docs links, counts: PASS. Two FAIL fixed by decision D-114 and re-run alone: `check_landing_fit` (6 stacked cells at 360x800: "Good evening" fits on one line, the baseline had "Good afternoon" on two) and `rename_module.py --dry-run` (client name DCM in the CR-02 text, `dcm_` in CR-01 Run C4). After the fix: landing fit 90 PASS, dry run 0 / 0 / 0.
- `tools/test/check_landing_fit.js`: greeting heading recorded (text, height, lines), `greetingShift` and `stackedDiff`, `--baseline`, guard against overwriting the baseline, `--selftest` (7 PASS); the uncommitted change of the closed session reviewed and kept. Baseline `before` re-measured (old file kept as `landing-before-cr01.json`). `tools/rename_allowlist.txt`: 8 narrow entries. `tools/test/README.md`, decision D-114.
- **Run time:** the full suite R took **74 minutes** (it used to take about 20). `check_landing_axe.js` alone took 51 minutes (17:53 to 18:44); every other check took 6 minutes or less (smoke 5.6, landing fit 3.9, access 3.4). To be watched in the next full run (T14); if it is slow again, report the slowest checks.
- Files: `docs/phases/phase-03c-extensibility/{test-plan,test-results,defects,tasks}.md`, `tools/test/check_landing_fit.js`, `tools/test/README.md`, `tools/rename_allowlist.txt`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-04 - Phase 03c T02: spike SF, session fixation
- New `tools/test/probe_session.js` (scenarios back, direct, stale; session id, cookie hash, `APP_USER`, `PTL_USER_NAME` and a marker collection read through `apex_session.attach`). Reproduced on the unchanged build: the session id never changes at sign-in (only the cookie value), the second user B continues the first user's session with A's collection, and A's old id gives B's page in the same browser.
- Options tried on DEV as probes (portal sign-in page, package `zz_sf_probe`): no built-in attribute in 26.1; `apex_authentication.logout` in Before Header gives HTTP 404; a new session at submit does not complete the login; **delete the signed-in session and redirect to a fresh sign-in page (Before Header) plus the same guard at submit** works in all three scenarios, with check_identity, check_login, check_login_error and smoke 56 PASS on the probe build. Decision D-115; README section "Session fixation"; Run P1.
- Probes removed: page restored from git and re-imported, `zz_sf_probe` dropped; probe shows the original behaviour again, 0 `zz` objects, 0 invalid, check_core with snapshots and apps PASS, counts equal to `p03c`.
- Note: imports need SQLcl 26.x (`PTL_SQLCL` = the SQLcl of the VS Code extension, 26.3.2); two attempts with the default 25.4 were logged UNCONFIRMED and changed nothing.
- Files: `tools/test/probe_session.js`, `tools/test/README.md`, phase README, `test-results.md`, `tasks.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-04 - Phase 03c T03: session fixation fix - FAILED, undone, DEF-03c-01
- Built the guard of D-115 (`ptl_session_pkg.end_signed_in_session`, two processes on the four sign-in pages) and extended `check_access.js` (new `lib/session.js`). On the old build the new checks FAIL as required. Attempt 1: commit before the redirect (the deletion was rolled back), 96 of 100 PASS. Attempt 2: the "earlier session deleted" check replaced by the specified "every earlier id shows the sign-in page" (APEX starts a new session at `login?session=0` before the guard runs) plus a control check; 94 PASS, 6 FAIL, all in the control check, which runs after the visits that replace the browser cookie (test order). Stopped by the 2-attempt rule.
- Undo: work kept in `git stash` ("phase-03c T03 attempt ..."), four applications re-imported without the guard, T02 package compiled directly because `upgrade_core.py` cannot roll a package back (reported "nothing pending"); probe shows the original behaviour, 0 invalid, 0 `zz`, 0 `ZZ` users; counts against `p03c` only `ptl_install_version` +4 (runner records).
- Found: deep linking is disabled in every application (APEX default; the test expects landing on home). Sign-in on DEV was broken for about 3 minutes during attempt 1 (package applied before the page re-import).
- Defect DEF-03c-01 with cause and proposed fix. Files: `defects.md`, `test-results.md` (Run P2), `tasks.md`, work log.

## 2026-12-04 - Phase 03c DEF-03c-01: runner re-applies code, deployment order, D-116 to D-118, CR-03
- Decisions of the project lead on DEF-03c-01 carried out (before the T03 redo).
- `core/tools/upgrade_core.py`: class code is pending when the file differs from the LAST applied OK version (also a rollback to an older text); `--mark-rolled-back SCRIPT:CHECKSUM --reason` adds a `ROLLED_BACK` row (the table stays insert only; the first version of the option used an update and was refused by trigger `ptl_install_version_bud`, then rewritten); a NOTE instead of silence when a row cannot be recorded before upgrade 0002; header with the new rules and the deployment order.
- Upgrade scripts `0002_install_version_reapply.sql` (status `ROLLED_BACK`, key `script_name, applied_at`) and `0003_install_version_status_width.sql` (status 20 characters); `core/database/VERSION` 1.0.2. C-06: reviewed exception `-- c06-allow: constraint` (control tables only) with two fixtures.
- Applied: 0002, 0003 and the two `ptl_session_pkg` files again (their text had gone back to T02; first run noted "not recorded" before 0002, as designed); the four T03 versions recorded as `ROLLED_BACK`. `ptl_install_version` 62 to 74 rows against `p03c`; client data unchanged (C-07).
- Tests: new `tools/test/check_upgrade_classify.py` (11 cases; against the old runner the rollback and ROLLED_BACK cases FAIL), `check_upgrade_core.sh` 14 PASS (8 before), lint self-test, `upgrade_proof.sh` 16 PASS, `check_core.sh --with-snapshots` PASS, counts equal around every test.
- Deployment order and compatibility rule: `docs/guides/install-guide.md` section 3a, `core/docs/install-guide.md` 2a, `core/database/upgrade/README.md`, runner header.
- Records: D-116 (session residual accepted), D-117 (runner and order rule), D-118 and CR-03 (deep linking, Phase 04; `docs/01-phase-plan.md`).

## 2026-12-04 - Phase 03c T03: session fixation fix and tests (redo after DEF-03c-01)
- Stash restored; control check in `check_access.js` moved before the visits to the earlier ids. Package applied by the fixed runner (pending again from its last OK row), then the four applications imported: database first, applications second (D-117); the change is additive (a new function), so the sign-in kept working during the deployment.
- Built: `ptl_session_pkg.end_signed_in_session` (function), processes `End Signed-in Session` (Before Header) and `End Signed-in Session at Submit` (before the login process) on the sign-in pages of master, portal, DEMO-FIN, DEMO-INV, which commit and redirect. New `tools/test/lib/session.js`; `check_access.js` extended (switch after Back in every application and the portal, control, every earlier id, stale form, deep link).
- Results (Run P2b): check_access 100 PASS (old build: the session checks FAIL, Run P2), probe new id and no state in all three scenarios, smoke 56, check_login 9, check_login_error 9, check_identity 4, check_meta 13, check_core with snapshots and apps PASS; counts equal around every test; 0 invalid, 0 `zz`, 0 `ZZ` users. Run time of the batch 26 minutes (check_access 642 s, probe 320 s, smoke 166 s).
- Docs: README "Session fixation" as built and review item C2, `docs/guides/developer-guide.md` section 10, `tools/test/README.md`, `test-results.md` Run P2b, DEF-03c-01 FIXED, work log.

## 2026-12-04 - Phase 03c T04: D8 measurement
- New `tools/test/measure_authz.js`. Probe: "Once per Page View" on `ptl-has-app-access` and `ptl-is-active-user` in the master and the subscribed copies (each subscriber source holds its own copy; the first import of the master alone left them per session), imported, measured, restored and imported again.
- Results (Run P3): per session portal 592.8 / FIN 27.54 ms median, per page view 595.8 / 27.58 ms; one evaluation 0.042 ms; revocation: per session allowed until the next sign-in, per page view refused at once. Recommendation D-119 PROPOSED (has-app-access per page view). Side finding: the SQLcl HIGH service runs the access query in parallel (13 ms per call); APEX does not.
- Probe removed: dictionary per session again, check_core with snapshots and apps PASS, counts equal (except `ptl_install_version`, runner rows of T03 and DEF-03c-01).
- Files: `tools/test/measure_authz.js`, `tools/test/README.md`, phase README, `test-results.md`, `docs/decision-log.md`, work log, `tasks.md`.

## 2026-12-05 - Phase 03c T05: spike AU-S1, switch in session
- Probe (all removed): scheme `PTL ZZ Switch Probe` in the master (switch in session, `zz` authentication function and post-authentication procedure that log), subscribed in the portal, a button on the portal sign-in page; probe script in the scratch folder.
- Results (Run P4): the button starts the non-current scheme (with a redirect to `LOGIN` and the request `APEX_AUTHENTICATION=<scheme name>`; a `f?p` URL gives 404, a relative URL goes to `/ords/login`), session sharing to FIN and INV PASS, no CSP event, deep link as the current scheme (CR-03). Decision D-120 PROPOSED (D1 holds).
- Found: **DEF-03c-02 (security)**: after sign-out the session stays valid on the server; the old cookie with the old id still opens the portal, also with the current scheme. Logged with a proposed fix; placement decided by the project lead in T08.
- Probe removed: sources restored, four applications imported, `zz` objects dropped; dictionary only `PTL User Login`, 0 probe buttons, 0 `zz`, 0 invalid, 0 `ZZ` users, check_core with snapshots and apps PASS, counts equal around every run.
- Files: phase README "Spikes", `test-results.md` Run P4, `defects.md`, `docs/decision-log.md`, work log, `tasks.md`.

## 2026-12-05 - Phase 03c T06: spike AU-S2, settings at runtime and write-only credentials
- API search with `describe` (APEX 26.1.5): no call changes scheme attributes; `APEX_APPLICATION_ADMIN.SET_AUTHENTICATION_SCHEME` makes another scheme current. Substitution in attributes needs a provider (T09).
- Probe credential `ZZ_PROBE_CRED` (fake secret): not readable through `APEX_WORKSPACE_CREDENTIALS` (no such column) nor `GET_CREDENTIAL_DETAILS` (ORA-20987, also with an allowed URL); `SET_ALLOWED_URLS` accepts any secret value (it replaces, not checks). Credential dropped; 0 credentials left.
- Decision D-121 PROPOSED (secrets write-only PASS; provider settings fallback F2 until T09). README "Spikes" AU-S2, `test-results.md` Run P4b, `tasks.md`.

## 2026-12-05 - Phase 03c T07: spike AU-S3, login name mapped to the portal user
- Probe (removed): current scheme of the master and its three copies pointed at a `zz` authentication function (user name or unique e-mail) and a post-authentication procedure with `apex_custom_auth.set_user`. With `set_user` an e-mail login works exactly like the user-name control (APP_USER and PTL_USER_NAME the user name, 30 tiles, FIN and INV, visits, no error row); without it the seam alone refuses (it does not map e-mails).
- `tools/test/check_identity.js`: e-mail as login is refused cleanly until Phase 03e (general message, no session with the e-mail, no error row): 7 PASS.
- Decision D-122 PROPOSED (post-authentication `set_user`; seam as second line; unique e-mail key in 03e). Found: `ptl_user.email` has no unique key.
- Probe removed: sources restored, four applications imported, post-authentication empty everywhere, `zz` objects dropped, check_core with snapshots and apps PASS, counts equal.
- Files: `tools/test/check_identity.js`, phase README "Spikes", `test-results.md` Run P4c, `docs/decision-log.md`, work log, `tasks.md`.

## 2026-12-05 - Phase 03c T08: batched stop, answers of the project lead
- Identities LATER: OIDC (sections 3 and 7) BLOCKED for 03c, the external part of the spikes moves to 03e (`test-identities-result.md`). Browser check of the session fix deferred to T23 (step 2 of T23 extended). D8 every page view for `ptl-has-app-access` and AU-S1 to AU-S3 accepted (D-123). DEF-03c-02 is fixed in 03c: new task T08a (placement D-124, PROPOSED overnight).
- Overnight mode started 03:47 IST: decisions marked "PROPOSED (overnight)", browser steps collected in `morning-checklist.md`.
- Files: `docs/phases/phase-03c-extensibility/{tasks,test-results,test-identities-result,morning-checklist}.md`, `docs/decision-log.md`, `docs/work-log.md`.

## 2026-12-05 - Phase 03c T08a: DEF-03c-02, sign-out ends the session on the server
- Cause: `apex_authentication.logout` (`&LOGOUT_URL.`) gives the browser a new cookie value but leaves the session (workspace session sharing); a fresh browser with the old cookie and id opened the portal.
- Fix (D-125, PROPOSED overnight): new `ptl_session_pkg.get_sign_out_url` (the sign-in page `LOGIN` of the current application in the current session); every Sign Out entry uses the sign-in page: navigation bar lists of master, portal, DEMO-FIN, DEMO-INV (`page: LOGIN`) and the portal header menu. The guard of D-115 deletes the session, commits and redirects.
- Tests: `check_access.js` part 5 and option `--signout-only` (expected access now read before part 1); old build 6 FAIL, fix all PASS; smoke sign-out check now also checks the server. Run P5b: check_access 118, smoke 56, login 9, login error 9, identity 7, meta 13, check_core with snapshots and apps PASS; counts equal except 2 runner rows; 0 `ZZ`, 0 `zz`, 0 invalid.
- Files: `core/database/packages/ptl_session_pkg.pks/.pkb`, `core/apex/ptl-master/shared-components/lists.apx`, `core/apex/ptl-portal/shared-components/lists.apx`, `core/apex/ptl-portal/pages/p00001-home.apx`, `samples/demo/apex/demo-{fin,inv}/shared-components/lists.apx`, `tools/test/check_access.js`, `tools/test/run_smoke.js`, `tools/test/README.md`, `docs/guides/developer-guide.md`, phase README, `defects.md`, `test-results.md`, `tasks.md`, `morning-checklist.md`, `docs/decision-log.md`, work log.

## 2026-12-05 - Phase 03c T09: external spike part BLOCKED, D8 applied, starter shape
- External provider part of AU-S1 to AU-S3 BLOCKED (identities LATER, D-123), moved to Phase 03e.
- D8 applied: `ptl-has-app-access` `evaluationType: perPageView` in the master and the subscribed copies of DEMO-FIN and DEMO-INV (APEXlang value found by validation); imported with `install_apex.sh`; dictionary confirms.
- Decision D-126 PROPOSED (overnight): starter authentication shape. README sections "External provider part", "D8 applied", "Starter authentication shape".
- Tests (Run P6): revocation refused at the next page, check_access 118, check_login 9, check_identity 7; counts equal; 0 `ZZ`, 0 `zz`, 0 invalid.
- Note: the test batch started only at 11:05 IST (planned about 04:40); nothing ran between, cause unknown (the session was idle). The 09:30 time rule therefore ended the overnight run after this task.
- Files: `core/apex/ptl-master/shared-components/authorizations.apx`, `samples/demo/apex/demo-{fin,inv}/shared-components/authorizations.apx`, phase README, `test-results.md`, `tasks.md`, `morning-checklist.md`, `docs/decision-log.md`, work log.

## 2026-12-05 - Phase 03c: morning review of the overnight run, scope change D-127
- Project lead: D-124, D-125, D-126 ACCEPTED (marked in the decision log). Browser checks 1 and 2 of `morning-checklist.md` are done with T23; check 3 (D8 revocation in SQLcl) skipped, covered by `measure_authz.js --revoke`.
- The idle gap of the overnight run (about 04:40 to 11:05 IST) was most likely the Claude Code usage limit; no action needed.
- **D-127:** T15 to T20 (feature switches incl. `THEME_SWITCHER`, hooks, C-08) marked MOVED to Phase 05; `tools/phase_tasks.py` knows the status MOVED; suite R, T21, T22 and T23 adjusted (no `phase_03c_tests.sql`, no `check_features.js`, C-08 SKIPPED until Phase 05, T23 step 3 removed, sign-out result added). New order 03c, 04, 05, 06, 03d, 03e, 07, 08 in `docs/01-phase-plan.md` and CLAUDE.md section 4; CLAUDE.md section 11 and `check_core.sh` message: C-08 with Phase 05. The T10 planning note is the starting point of T10.
- Files: `docs/decision-log.md`, `docs/01-phase-plan.md`, `CLAUDE.md`, `core/tools/check_core.sh` (message only), `tools/phase_tasks.py`, `docs/phases/phase-03c-extensibility/{tasks,README,morning-checklist}.md`, work log.

## 2026-12-05 - Phase 03c T10: starter design and spikes ST-S1 to ST-S3
- New `core/apex/ptl-starter/starter-manifest.json` and `core/tools/starter_lib.py` (split and join of APEXlang components and of the blocks of `application.apx`, rewrite of the core-owned parts, client fingerprint). Decision D-128; README section "Starter".
- Spikes (Run P7): ST-S1, ST-S2, ST-S3 PASS, no fallback. A rewritten DEMO-FIN was imported and smoke-tested (56 PASS, CSP on), then DEMO-FIN was imported again from the repository (C-04 equal). The probe starter stays at 1103 until T11.
- check_core PASS; counts equal except APEX applications +1 (1103); 0 `ZZ`, 0 `zz`, 0 invalid.
- Files: `core/apex/ptl-starter/starter-manifest.json`, `core/tools/starter_lib.py`, phase README, `test-results.md`, `tasks.md`, `docs/decision-log.md`, work log.

## 2026-12-05 - Phase 03c T11: PTL-STARTER built
- New `core/apex/ptl-starter/` (alias `PTL-STARTER`, id base + 3; made with the rules of D-128 from the DEMO-FIN shape without client pages; new checksum salt; `APP_CODE` STARTER, no `ptl_app` row; placeholder HOME in plain text). `core/tools/install_apex.sh` imports it after the master; `core/tools/build-assets.sh` copies the core static files into it. The probe of T10 at 1103 is replaced.
- New `tools/test/check_starter.js` (dictionary and browser). Run P8: validation at base 2100, import at base 1100, check_starter 23 PASS (one test fault fixed: live DOM instead of server HTML), check_core PASS, counts equal.
- Guides: `docs/guides/install-guide.md`, `core/docs/install-guide.md`; `tools/test/README.md`.
- Files: `core/apex/ptl-starter/**`, `core/tools/install_apex.sh`, `core/tools/build-assets.sh`, `tools/test/check_starter.js`, guides, phase README, `test-results.md`, `tasks.md`, work log.

## 2026-12-05 - Phase 03c T12: core/tools/new_app.py
- New `core/tools/new_app.py` (checks, copy of the starter, client values and new salt, `ptl-app.json`, validation, `--import`, `--register` insert-only) and `core/tools/test/test_new_app.py` (25 PASS).
- Fixes during the task: the starter's `static-files.apx` stored in the normalised form (a fresh copy is in sync; starter re-imported); no application id literal in core (C-09): default base from `render_apex.py`, test ids computed.
- Docs: `docs/guides/developer-guide.md` section 11, `test-results.md` Run P9.
- Files: `core/tools/new_app.py`, `core/tools/test/test_new_app.py`, `core/apex/ptl-starter/shared-components/static-files.apx`, developer guide, `test-results.md`, `tasks.md`, work log.

## 2026-12-05 - Phase 03c T13: core/tools/sync_apps.py and check C-04
- New `core/tools/sync_apps.py` (`--check`, `--apply [--import]`, `--c04-globs`) and `core/tools/test/test_sync_apps.py` (19 PASS). `core/tools/c04_allowlist.txt` stays empty, comment explains the globs from the manifest (D-129).
- C-04 on exports (Run P10): synced copies of DEMO-FIN and DEMO-INV imported, only core-owned files differed; PASS with the globs; originals imported again, strict PASS; counts equal; check_core PASS.
- Docs: developer guide section 12, decision D-129.
- Files: `core/tools/sync_apps.py`, `core/tools/test/test_sync_apps.py`, `core/tools/c04_allowlist.txt`, developer guide, `test-results.md`, `tasks.md`, `docs/decision-log.md`, work log.

## 2026-12-05 - Phase 03c T14: DEMO-FIN and DEMO-INV rebuilt as copies of the starter
- `samples/demo/apex/demo-fin` and `demo-inv` made again with `new_app.py` (same id, alias, name, `APP_CODE`; new salt; `ptl-app.json`), the demos' home pages kept, the placeholder pages regenerated (byte-identical); new `samples/demo/README.md`. Imported with `install_apex.sh`. Visible change for users: none, except that the demos now send the security headers (CSP) like the portal.
- Suite R (Run P11): all PASS after DEF-03c-03 (two 03b database tests not updated to D-117; tests updated, 26 PASS). C-04 differences only in the expected starter parts; `sync_apps.py --check` exit 0; counts equal to `p03c14`.
- Files: `samples/demo/apex/demo-fin/**`, `samples/demo/apex/demo-inv/**`, `samples/demo/README.md`, `core/database/tests/phase_03b_core_tests.sql`, `defects.md`, `test-results.md`, `tasks.md`, work log.

## 2026-12-05 - Phase 03c T21: documents
- Phase README: title, accepted decisions in the headings, sections "As built", "Exit criteria", "Open items for later phases" (Phase 04 shell into the starter and CR-03; Phase 05 switches, hooks, C-08; 03d C1; 03e external spikes, e-mail key, provider sign-out; Phase 08 residual D-116). Developer guide chapter 7 points to sections 11 and 12; phase plan status; `tools/test/README.md` (tool tests in `core/tools/test`).
- Checks: `check_docs_links.py` PASS, `rename_module.py --dry-run` 0 / 0 / 0, `check_core.sh` PASS (C-08 SKIPPED).
- Files: phase README, `docs/guides/developer-guide.md`, `docs/01-phase-plan.md`, `tools/test/README.md`, `tasks.md`, work log.

## 2026-12-05 - Phase 03c T22: full regression, results and review checklist
- Run P18 (15:01 to 16:05): database 124, check_core with snapshots and apps, upgrade proof 16, smoke 56, access 118, starter 23, landing fit 90, axe 10, Lighthouse 13 (A11y 100, BP 100, SEO 63), meta, login, login error, identity, css defaults, upgrade core 14, new_app 25, sync_apps 19, docs links, rename 0: all PASS; counts only the expected differences against `p03c`; secrets grep reviewed; 0 invalid, 0 `ZZ`, 0 `zz`.
- New `review-checklist.md` (16 items, doubts D1 to D6); README exit criteria; tag `phase-03c-ready` on this commit.
- Files: `test-results.md`, `review-checklist.md`, phase README, `tasks.md`, work log.

## 2026-12-05 - Phase 03c: DEF-03c-03 follow-up, review doubts decided (D-130), demo goal
- New `tools/test/suite_gate.py` (fail loudly: exit code and every FAIL line; `--selftest` 20 PASS; replay on Run P11 logs finds IV-01/IV-03) and `tools/test/run_suite_r.sh` (suite R in one command, stops at the first failing step, counts snapshot/compare per run; `--selftest` 3 PASS; first real run caught its own defect: `timeout` cannot run a shell function, exit 127; fixed with `bash -c` and an exported function; then PASS). Defect follow-up written in `defects.md`.
- Review checklist: D1 to D6 accepted, D4 condition C-03c-1 (Phase 08); browser item moved to the final combined checklist of the demo; T23 note. Decision D-130.
- Files: `tools/test/suite_gate.py`, `tools/test/run_suite_r.sh`, `tools/test/README.md`, phase `defects.md`, `tasks.md`, `review-checklist.md`, `docs/decision-log.md`, work log.

## 2026-12-05 - Demo ready: phase folder and task list (D-130)
- Branch `demo-ready` from `phase-03c`. New `docs/phases/demo-ready/` (README, `tasks.md` T01 to T14, test plan, results, defects); `docs/phases/CURRENT` points to it.

## 2026-12-05 - Demo ready T01: safe point, backup and baseline
- Tag `before-demo`; backup `~/dcm-backups/20261205-172447` (252 files, manifest OK); the first call without the prefix `ptl` produced an incomplete folder (renamed `.incomplete`; `backup_all.sh` still defaults to `dcm`, noted for the backup guide); counts snapshot `demo0`; suite R self-test PASS. Run D0.

## 2026-12-05 - Demo ready T02: in-app shell "Phase 04 lite" (D-131)
- New `ptl_shell_pkg` (app name, portal URL, app header, menu URL, breadcrumb) and view `ptl_app_menu_list_v` (Home, categories, the user's menus of the current app); manifest updated and applied with `upgrade_core.py`.
- Master: app items and computations `PTL_APP_HEADER_HTML`, `PTL_PORTAL_URL`; navigation bar entry "All apps"; dynamic list `ptl-app-menu`. Starter: logo = app header, side navigation from `ptl-app-menu` (expanded on desktop), breadcrumb region on Page 0; manifest core component `list ptl-app-menu`. `ptl-theme.css`: app name, breadcrumb, phone rules. DEMO-FIN/INV synced with `sync_apps.py` and imported.
- New `tools/test/check_app_shell.js`; `check_lighthouse.js` also judges the home of the first business app. Run D1 all PASS.
- Files: `core/database/packages/ptl_shell_pkg.*`, `core/database/ddl/views/ptl_app_menu_list_v.sql`, `core/database/baseline/manifest.txt`, master and starter sources, demo apps, `core/assets/css/ptl-theme.css`, tests, README, decision log, developer guide.

## 2026-12-05 - Demo ready T03: Coming soon page
- `ptl_shell_pkg`: `get_page_url` (the one rule for a link to a page of a business application: page, else its Coming soon page with the menu code, else home; page list cached 60 s), `render_coming_soon`, `record_page_visit`; `get_page_alias` maps Coming soon to the menu's page alias (left menu, breadcrumb). `ptl_portal_ui_pkg.app_url` uses `get_page_url` (Menus, Continue, Recent pages, search). Manifest: shell spec before the portal UI body.
- Starter page 9000 `COMING-SOON` (core file in the manifest), synced to DEMO-FIN/INV; master process `PTL_RECORD_PAGE_VISIT` calls the package (copies in portal, starter and demos updated); CSS `.ptl-soon`.
- `check_app_shell.js` part "Coming soon". Run D2 all PASS.
- Files: shell and portal UI packages, manifest, master/portal/starter/demo sources, `ptl-theme.css`, test, README, developer guide.

## 2026-12-05 - Demo ready T04: app home cards and standard menu set (D-132)
- `ptl_shell_pkg.render_app_home` (h1 = application name, a heading per category, one Universal Theme card per menu entry, links through `get_menu_url`); starter HOME and the DEMO-FIN/INV homes use it; CSS `.ptl-home*`. Standard menu set defined for the loader (T05). Run D3 all PASS.
- Files: `ptl_shell_pkg`, starter and demo home pages, `starter-manifest.json` (comment), `ptl-theme.css` and copies, `check_app_shell.js`, README, decision log.

## 2026-12-05 - Demo ready T05: loader of the client lists (D-133)
- New core package `ptl_loader_pkg` (apply_lists, remove_client for test clients, standard menu set) in the manifest; tool `core/tools/load_client_lists.py`; tests `core/tools/test/test_load_client_lists.py`.
- `clients/dcm`: README, `apps.template.csv`, `users.template.csv`, `database/scripts/set_demo_passwords.sql`; `.gitignore` keeps the real `apps.csv` / `users.csv` out of git. Run D4 all PASS.

## 2026-12-05 - Demo ready T06: dry run with the 30 sample applications
- New `tools/test/dry_run_apps.py` (load / generate / remove for the test client `zz`) and `tools/test/check_dry_run.js`. 30 applications generated from the starter, imported (ids 1140 to 1169, temporarily allowed), checked in the browser and removed again; the allowed ids are back to 1100-1103, 1110-1139. Run D5 all PASS.

## 2026-12-05 - Demo ready T07: demo settings (D-134)
- Debugging off (`runtime` and `deployments/default.json`), availability Available, error handler `ptl_error_pkg.handle_error` (new core package, friendly text with reference, logged) in master, portal, starter; starter manifest makes them core-owned; DEMO-FIN/INV synced; all imported. New `tools/test/check_demo_settings.js`. Phase plan note on DEF-03-09. Run D6 all PASS.

## 2026-12-05 - Demo ready T08: suite R before the client lists
- Full suite R with upgrade proof and Lighthouse: all PASS except the `new_app` step - DEF-demo-01 (T02 left the starter's `lists.apx` in a non-normalised order); fixed by storing it core-first, starter re-imported, the steps rerun PASS. Shell, demo settings and loader tests all PASS. Run D7.

## 2026-12-05 - Demo ready T09: the client lists (project lead)
- The project lead filled `clients/dcm/apps.csv` and `users.csv` (ignored by git). `load_client_lists.py --client dcm --check`: CHECK OK, PLAN 30 applications, 5 roles, 5 users. The project lead also chose icons for 24 applications (applied in T10); all 24 classes exist in Font APEX 2.5.1 of APEX 26.1.5 (checked in the browser: computed `::before` content, with a made-up class as the negative control).

## 2026-12-06 - Demo ready T10: load the lists and generate the applications (D-135)
- Loader keeps icon/colour of an existing application; DCM icons in `clients/dcm/data/ptl_app_icon_dcm_data.sql` (also in `install_client.sql`). Lists loaded (30 applications, 5 roles, 5 users). DEMO-FIN/INV removed from APEX; new core tool `core/tools/generate_client_apps.py` generated and imported DCM 1110 to 1139 (`clients/dcm/apex/`). Samples deactivated (`samples/demo/deactivate_samples.sql`, `reactivate_samples.sql`); DCM_ADMIN stays active. `backup_apex.sh` exports every installed application; restore note updated. Backups before and after verified. New `tools/test/check_demo.js` (for T11). Run D8.

## 2026-12-06 - Demo ready T11: full regression and demo check (D-136, DEF-demo-02)
- New `tools/test/check_demo.js` (every demo user as a temporary copy: tiles, applications, all 356 menu entries, refusal, sign-out, axe) all PASS. Suite R in the demo state fails where it needs the sample dataset (DEF-demo-02); run on the sample fixture in a reversible window (D-136) - all PASS after three tests were made data-aware (`phase_01_tests.sql` seed counts, `check_access.js` parts 4 and 5, `test_new_app.py` free ids and refusal text). Demo state restored and checked again. Run D9.

## 2026-12-06 - Demo ready T12: tag demo-ready
- Tag `demo-ready` on `8e39f78` (commit of T11), the named safe point of the demo. Backup of the loaded state: `~/dcm-backups/20261206-002820` (T10).

## 2026-12-06 - Demo ready T13: final combined browser checklist
- `docs/phases/demo-ready/final-browser-checklist.md`: preparation (demo password), the 03c T23 checks adapted to the demo data (inactive sample users, session switch between two demo users, sign-out, console), the checks per demo user (login, tiles, application with own menus and with the standard set, Coming soon, All apps, portal menus, refusal, phone 360, sign-out), a 10-minute demo script, the result template, the merge and push commands. `check_docs_links.py` PASS.

## 2026-12-07 - CR-02 safe-point preparation
- Branch/worktree checked (`demo-ready`, clean; no interrupted repository file); first backup attempt stopped before table-data export and is incomplete at `~/dcm-backups/20261207-094034`; next retry and verify a fresh backup; DEV database and demo remain safe because the attempt only exported data.
- Fresh backup `~/dcm-backups/20261207-094313` completed after resuming the table-data export; 33 APEX apps, 16 table data/count files, RESTORE.md, 1097/1097 checksums verified; next inspect theme implementation and copy-only build path; DEV database and demo remain safe (no database writes or APEX imports).
- Theme review found the current DCM token palette and that `ptl_user_pref` stores menu layout; its existing reset/apply-to-all behavior deletes global rows, so storing theme data there would violate the no-behavior-change rule; no source or DEV changes; next confirm a separate additive per-user theme preference table; demo remains safe.
- Project lead approved a separate additive `ptl_user_theme_pref` table to preserve existing `ptl_user_pref` behavior; no source or DEV changes yet; next design and contrast-check all 16 variants, then add schema/data/APIs; demo remains safe.
- Added and ran `core/tools/check_theme_variants.py`: 16 variants × 26 tokens pass AA checks; DCM Light matches the current palette; Original wireframe Light STATUS_ERROR is adjusted from `#e8553d` to `#cd4b36` (3.62:1 to 4.51:1). Found a C-09 conflict: core may not contain client names or colours, while CR-02 places DCM colours in core; next resolve ownership before continuing; no DEV writes, copies or imports, demo remains safe.
- Project lead resolved CR-02 ownership (D-137): DCM theme data stays under `clients/dcm/`; core contains only seven generic themes. Recorded D-137/D-138, clarified C-09's narrow allowance for generic theme references, and refactored the checker to 14 generic variants only; contrast checks and C-09 pass. Next add additive theme schema/core seeds and client DCM variants; no DEV writes, copies or imports, demo remains safe.
- Added client-owned DCM Light/Dark reference data and extended the contrast tool to validate core and client palettes together. All 16 variants × 26 tokens pass text/link/button/status and dual-band focus contrast; Original wireframe Light `STATUS_ERROR` is the only adjustment (`#e8553d` to `#cd4b36`, 3.62:1 to 4.51:1). Next add additive theme tables/APIs and OFF feature seed; no DEV writes, copies or imports, demo remains safe.
- Added audit triggers for the five additive tables and insert-only theme seed SQL generation; generated core generic and DCM-owned seed files. All 14 generic and all 16 combined variants pass contrast validation. Next add registry entries and the numbered additive migration; no DEV writes, copies or imports, THEME_SWITCHER remains OFF, demo remains safe.
- Completed the registry/snapshot entries, client-owned DCM default theme/mode seeds, OFF feature seed, and generated upgrade `0004_theme_catalogue.sql`; static C-01/C-06/C-09, manifest, generator tests and all 16 contrast checks pass. The registry/snapshot list is statically consistent; migration and client seeds are not applied. Next add the theme API; backup remains verified, no DEV writes or imports, THEME_SWITCHER is not enabled, demo remains safe.
- Added neutral core defaults (`ORIGINAL_WIREFRAME`/`LIGHT`) and DCM client configuration that selects DCM only while the neutral value remains (D-139); regenerated and tested `0004_theme_catalogue.sql`. Next implement the additive theme API; migration/client data remain unapplied, no DEV writes or imports, THEME_SWITCHER remains OFF, demo remains safe.
- Added `ptl_theme_pkg` as a new additive API in generated migration `0005_theme_api.sql`; it resolves shared user preferences, emits theme JSON/CSS, and saves preferences without committing or changing existing package APIs. Next validate generated migrations and core checks; no migration is applied, no DEV writes or imports, THEME_SWITCHER remains OFF, demo remains safe.
- Theme API source, generated migrations, focused tests, all 14 core variants × 26 contrast checks, C-01, C-06, manifest, and C-09 pass. Next add the accessible portal/application switcher and versioned static assets; no database changes or imports, THEME_SWITCHER remains OFF, demo remains safe.
- Added the gated Theme entry, accessible no-inline dialog, conditional CSS/data/save callbacks and new `ptl-theme-switcher.1.4.0` files; the old assets and all live app/database state are untouched. Next run final static checks and validate rendered 1190-series copies; no DEV writes/imports, switch remains OFF, demo remains safe.
- All 16 palette variants pass contrast; theme tests, C-01/C-06, manifest, C-09, JS syntax, sync-app tests and scanner self-tests pass. `test_new_app.py` cannot find a free 1110–1139 id in this full workspace; no ids or app sources were altered to work around it. Next render/validate only 1190-series copies; DEV and demo remain untouched, switch OFF.
- Rendered isolated master/portal/starter copies at IDs 1190/1191/1193; APEX source diagnostics report no errors. SQLcl 25.4 lacks `apex validate`, so official copy validation is blocked; fixed `apex_import.sh` to reject missing success markers and its regression test passes. Next requires an APEXLang-capable SQLcl before any DEV import; no DEV writes/imports, switch OFF, demo safe.
- Found SQLcl 26.3.2 in the installed VS Code SQL Developer extension; offline APEXLang validation passed for rendered copies 1190/1191/1193. Next reverify the pre-write backup before any additive DEV database work; no database writes or APEX imports, switch OFF, demo safe.
- Reverified backup `20261207-094313`: mode 700, RESTORE.md present, 1,097/1,097 checksums pass. Next perform read-only DEV preflight (version, feature switch, object state); no database writes or APEX imports, switch OFF, demo safe.
- Read-only DEV preflight confirms WKSP_TIPLERP on Oracle 19c; theme tables and API are absent and the existing portal UI package is VALID. The runner would replace that package before creating its new API, risking an invalid intermediate state; next make the switcher UI independent of the API during that stage, no writes/imports, demo safe.
- To preserve upgrade ordering, the baseline portal UI source now has an inert insertion point; the generated theme API migration installs `ptl_theme_pkg` before composing the updated portal UI body. Added the dependency-order regression assertion (D-140); next regenerate and run focused static tests, no DB writes/imports, switch OFF, demo safe.
- Regenerated `0005_theme_api.sql`; all 3 focused theme-data/order tests, generated-file check and `git diff --check` pass. Next rerun the database runner's read-only dry-run/C-06 lint before applying migrations; no DB writes/imports, switch OFF, demo safe.
- Upgrade runner dry-run confirms only the inert baseline UI body, additive catalogue migration and API migration are pending; C-06 passes. Next apply these through `upgrade_core.py` with the verified backup in place; THEME_SWITCHER seeds OFF, no app imports, demo safe.
- Upgrade runner recorded all 3 scripts OK, then C-07 failed: it reports six new `PTL_ACTIVITY_LOG` rows and several tables as new. No APEX app was imported; next inspect the checker and resulting DEV state before proceeding; THEME_SWITCHER is expected OFF, preserve the demo and do not roll back additive objects.
- Post-run read-only checks confirm THEME_SWITCHER=N, zero invalid objects, and all existing app/menu/role/user counts match the backup; only two declared config rows and the new theme tables were added. Seven new activity rows are normal page visits during the run; next repair C-07's handling of absent pre-upgrade tables, preserving strict log comparison; no app imports.
- Fixed C-07 to skip not-yet-created registered tables, allow only tables created by pending scripts, and reject incomplete snapshots; runner regression tests pass and a full 18-table snapshot succeeds. The original C-07 failure also recorded seven live page visits during deployment; next take a fresh post-migration backup before the DCM theme seed, no APEX imports, switch OFF.
- Fresh post-migration DEV backup created at `/home/nayan-dabhi/dcm-backups/20261207-105055`; directory is mode 700 and every manifest checksum passed. Next inspect the isolated-app import and seed steps before any further writes; switch OFF and all demo application IDs remain untouched.
- Import review confirms the client theme seed adds the DCM Light/Dark variants; the separate legacy token seed is not needed and will not be run. The switch is global in this DEV schema, so enabling it to browser-test copies could affect the live demo; next resolve whether an isolated test database is available, with DEV switch OFF and demo apps unchanged.
- The SQLcl saved-connection list has no isolated test alias (only TIPLERP and a production connection); no production connection was used. Paused before seeds or imports; next ask for a safely configured isolated alias or continue with shared DEV strictly OFF, demo unchanged.
- The attempted SQLcl commands were entered at the existing `SQL>` prompt; shell startup syntax and example placeholders were therefore rejected, and the isolated alias is not visible in the SQLcl connection list. Next confirm whether the connected database is an actual isolated clone; no database writes, THEME_SWITCHER remains OFF, demo unchanged.
- Project lead confirms only shared DEV is available. Continue on shared DEV with THEME_SWITCHER OFF; interactive switcher testing must wait until the final rollout, while isolated-ID import and compatibility checks proceed. Next verify copy IDs and current feature state before any seed/import; no demo app IDs touched.
- Read-only TIPLERP preflight confirms WKSP_TIPLERP on Oracle 19.33, THEME_SWITCHER=N, and no existing apps at 1190, 1191 or 1193. Next take the row-count baseline before the additive DCM theme/default seed; no demo app IDs changed.
- Row-count snapshot `theme-pre-seed` completed before the new theme rows; next verify the two theme-default parameters still hold their neutral values, then apply only the DCM variant and required config seeds. Switch remains OFF; demo safe.
- Inserted only DCM-owned theme reference rows (one theme, two variants, 52 tokens); read-only checks show totals 8/16/416 and THEME_SWITCHER=N. Next apply the DCM company default parameters and commit this seed transaction; legacy token seed and demo app IDs remain untouched.
- DCM config seed completed and committed: DCM default theme, Light default mode; existing company values were already DCM and were not changed. Next verify committed palette/defaults, switch OFF, demo-user counts and untouched app IDs before copy imports.
- Post-seed verification confirms DCM/LIGHT defaults, 8 themes, 16 variants, 416 tokens, zero theme preferences, five DEMO_ users, zero ZZ users, THEME_SWITCHER=N and no apps at the copy IDs. Next validate the complete palette and prepare copy imports; demo apps remain untouched.
- WCAG automation passes all 16 variants × 26 tokens, including dual-band focus rings; only the previously documented Original wireframe Light status-error adjustment is reported. Next render and validate the 1190-series master/portal/starter copies; switch OFF and demo apps unchanged.
- Rendered master 1190, portal 1191 and starter 1193 copies; all three pass APEXLang validation. Added temporary exact IDs to the import allowlist for these shared-DEV compatibility copies; next snapshot counts, then import master first. THEME_SWITCHER=N and demo apps unchanged.
- Row-count snapshot `theme-pre-copy` completed after the DCM seeds and before any APEX copy import. Next import only master 1190 as the portal/starter subscription dependency; switch OFF and demo apps untouched.
- Validated and imported master test copy 1190 successfully through `tools/apex_import.sh`; next verify the imported copy and switch state, then import portal 1191. No demo app IDs touched; switch remains OFF.
- Master copy 1190 is present as `PTL-MASTER1190` and THEME_SWITCHER=N; next import the portal test copy 1191, which subscribes to this master copy. Demo apps remain untouched.
- Validated and imported portal test copy 1191 successfully through `tools/apex_import.sh`; next verify the copy and switch state, then import starter 1193. No demo app IDs touched; switch OFF.
- Portal copy 1191 is present as `PTL-PORTAL1191` and THEME_SWITCHER=N; next import the starter test copy 1193, subscribed to master 1190. Demo apps remain untouched.
- Validated and imported starter test copy 1193 successfully through `tools/apex_import.sh`; next verify all three imported copies, page counts, and switch state, then run static/runtime compatibility checks. Demo apps remain untouched.
- APEX confirms test copies 1190/1191/1193 exist with 4/4/5 pages and THEME_SWITCHER=N. Next run focused theme/import regression tests; shared DEV has no isolated browser environment, so interactive switcher behavior remains untested until final rollout. Demo IDs unchanged.
- Focused theme/C-07 suite (4 tests) and APEX import validation guard tests pass; all 16 palettes pass contrast. Next verify the exact live-app sync and rollback procedure before touching any demo application; switch OFF and all demo IDs remain unchanged.
- Read-only sync preflight rejected the expanded 30-folder list because the CLI requires a separate `--app` flag for each path; it changed no files or database rows. Next rerun with the supported repeated-flag syntax; demo safe, switch OFF.
- Supported read-only preflight found expected source drift in 15 apps, then the local SQLcl connection hit a temporary DNS resolution error before finishing the 30-app check. No files or database rows changed; next verify the active DB session and finish source-only checks without repeated connections. Switch OFF; demo safe.
- Source-only sync check completed for all 30 DCM apps: each has the expected six core-owned paths to update, with no writes. Next check APEX subscription refresh state in one read-only query; switch OFF and demo safe.
- Read-only APEX metadata check found all 30 DCM apps and no subscribed authentication, authorization or application-item components needing refresh. Next make a fresh current-state backup and safe-point tag before any source sync or live imports; switch OFF, demo unchanged.
- Created local safe-point tag `before-demo-themes-live` at the pre-change `demo-ready` HEAD, as required before the 30-app sync. Next create/verify a fresh backup that includes the DCM seeds and temporary copies; switch OFF, no demo imports.
- Fresh current-state backup `/home/nayan-dabhi/dcm-backups/20261207-111525` is mode 700 with RESTORE.md and 1,222/1,222 checksums verified. Next prepare rollback sources and exact batch order before syncing/importing any live DCM app; switch OFF, demo unchanged.
- Exact pre-sync source folders for all 30 DCM apps are saved under `build/apex/theme-rollback/dcm/` and diff-verified. Next archive the old master/portal/starter APEXlang sources from the safe-point tag for rollback; no live app imports, switch OFF.
- Archived pre-feature master, portal and starter sources from `before-demo-themes-live` under the rollback workspace. Next validate those rollback sources and confirm which core apps the final switch requires; no live imports, switch OFF.
- Project lead confirms the goal is DEV browser testing with a route back to the known-good GitHub demo if it fails. `origin/demo-ready` still points to the pre-theme baseline; no live app IDs imported. Next continue the switch-OFF rollout using the verified backup/tag and rollback sources; no push, project lead controls GitHub.
- Master source review confirms app 1100 must be included for the sign-in theme loader, switch-gated assets and shared theme callbacks; omitting it would leave CR-02 incomplete. Next validate rollback sources, then rollout master, portal and DCM apps in controlled batches with the switch OFF and user demo checks.
- Old master, portal and starter rollback sources all pass APEXLang validation; local SQLcl connectivity to shared DEV is healthy again. Next import only master 1100 with THEME_SWITCHER still OFF, then pause for the user's demo check before further rollout.
- Imported master application 1100 successfully through the guarded APEXlang wrapper; next verify app identity and THEME_SWITCHER=N, then wait for the user's live demo check. No portal or DCM business app imports yet.
- Project lead confirms to continue the DEV rollout and perform browser checks personally, with the old demo ready to restore if needed. Master 1100 is the only live app imported so far and the switch is OFF; next verify its subscription state and import portal 1101, then continue DCM apps in 10-app batches with rollback sources ready.
- After master import, APEX marks 210 subscribed components (auth, authorization and five items per app) across the 30 DCM apps as needing refresh; this is pending sync, not yet tested in browser. Next import portal 1101 with the switch OFF, then sync apps 1110–1119; rollback sources and backup are ready.
- Portal 1101 validated and imported successfully through the guarded wrapper; next verify its identity and THEME_SWITCHER=N, then pause for the user's required post-portal demo check before DCM batch 1. No DCM business app imports yet.
- Portal 1101 is present with four pages and THEME_SWITCHER=N. Next wait for the user's five-user demo check (login, tiles, app/menu/Coming soon/sign-out) before importing batch 1; rollback sources remain ready.
- Project lead reports all five DEMO_ users pass the post-portal check with no failures. Next snapshot counts and sync/import DCM apps 1110–1119; keep THEME_SWITCHER OFF and stop after this batch for another browser check.
- Row-count snapshot `theme-batch-01` completed after the portal demo check and before business-app changes. Next sync/import only apps 1110–1119; all 30 pre-sync source backups and the full DEV backup are retained.
- Batch 1 stopped at app 1117 after a temporary SQLcl DNS failure: apps 1110–1116 synced/imported, 1117's source auto-restored by `sync_apps.py`, and 1118–1119 were not attempted. Per rollback rule, next restore 1110–1116 from saved pre-sync sources before retrying; switch OFF and remaining demo apps unchanged.
- Local SQLcl connectivity now responds again; no retry of the failed sync has started. Next re-import the seven changed apps from their exact pre-sync sources; keep the switch OFF and preserve all current demo data.
- Restored apps 1110–1116 through the guarded import path and restored their source folders to exact pre-sync copies; `theme-batch-01` row counts are unchanged and `THEME_SWITCHER=N`. Next retry the full 1110–1119 sync/import batch after a connectivity preflight; demo remains safe with the switch OFF.
- SQLcl connectivity and the 1110–1119 folder-to-ID mapping are verified; the first sync invocation used bare folder names and stopped before changing any source or app. Next retry with repository-relative application paths; switch OFF and demo safe.
- Apps 1110–1112 (DCM-IDEA, DCM-HWD, DCM-CMIS) synchronized, validated and imported successfully; no app-specific failure. Next sync apps 1113–1116, then finish the 1110–1119 batch before requesting the browser demo check; switch OFF and demo safe.
- During the 1113–1116 sub-batch, DNS failed before validation/import of DCM-RNRSS; `sync_apps.py` restored its source automatically and no later apps were attempted. Apps 1110–1112 remain successfully imported, THEME_SWITCHER=N; next wait for DEV DNS to recover before retrying 1113–1116, demo remains safe with the switch OFF.
- DEV hostname resolution has recovered; no app or database state changed during the probe. Next confirm a SQLcl session before retrying 1113–1116; switch OFF and demo safe.
- SQLcl is connected to WKSP_TIPLERP and confirms THEME_SWITCHER=N. Next retry sync/import for apps 1113–1116; switch OFF and demo safe.
- In the 1113–1116 retry, DCM-RNRSS validation passed but its guarded import then failed on another temporary DNS error; `sync_apps.py` restored its source and no app in this sub-batch was imported. Apps 1110–1112 remain successful, last confirmed THEME_SWITCHER=N; next pause rollout until SQLcl connectivity is stable, demo safe with the switch OFF.
- SQLcl connectivity has recovered and confirms WKSP_TIPLERP with THEME_SWITCHER=N; no app or database state changed during this check. Next retry DCM-RNRSS alone before continuing the remaining batch; switch OFF and demo safe.
- DCM-RNRSS (1113) synchronized, validated and imported successfully on the single-app retry. Next continue with DCM-VMS (1114), then apps 1115–1119; switch remains OFF and demo safe.
- DCM-VMS (1114) synchronized, validated and imported successfully. Next continue with DCM-VEHMS (1115), keeping each app isolated to reduce the impact of intermittent DEV DNS; switch OFF and demo safe.
- DCM-VEHMS (1115) sync stopped at validation after another temporary DNS failure; its source was restored automatically and it was not imported. Apps 1110–1114 remain successful, last confirmed THEME_SWITCHER=N; next check connectivity and retry only 1115, demo safe with the switch OFF.
- DEV hostname resolution has recovered; no app or database state changed during the DNS check. Next retry DCM-VEHMS alone; switch OFF and demo safe.
- DCM-VEHMS (1115) synchronized, validated and imported successfully on retry. Next continue with DCM-ILMS (1116), then the final four apps in batch 1110–1119; switch remains OFF and demo safe.
- DCM-ILMS (1116) synchronized, validated and imported successfully. Next sync DCM-TPMS (1117), then apps 1118–1119 to complete the ten-app checkpoint; switch OFF and demo safe.
- DCM-TPMS (1117) synchronized, validated and imported successfully. Next sync DCM-PAMA (1118), then DCM-RNRAPP (1119) to complete batch 1110–1119; switch remains OFF and demo safe.
- DCM-PAMA (1118) synchronized, validated and imported successfully. Next sync DCM-RNRAPP (1119), then verify the completed ten-app batch and pause for the user's browser demo check; switch OFF and demo safe.
- DCM-RNRAPP (1119) stopped at validation after another temporary DNS failure; its source was restored automatically and it was not imported. Apps 1110–1118 are successful, last confirmed THEME_SWITCHER=N; next check connectivity and retry only 1119 before the browser checkpoint, demo safe with the switch OFF.
- DEV DNS did not resolve during the connectivity probe; no database or app state changed. Next wait for name resolution to recover and retry only DCM-RNRAPP (1119), then verify the ten-app checkpoint; switch OFF and demo safe.
- DEV DNS and SQLcl connectivity have recovered; the connection is WKSP_TIPLERP and THEME_SWITCHER=N. No app or database state changed during the check. Next retry only DCM-RNRAPP (1119), with the feature OFF and demo safe.
- DCM-RNRAPP (1119) passed sync pre-validation, but the guarded import's SQLcl connection then failed on DNS; its source was restored automatically and it was not imported. The guarded wrapper performs APEX validation before import in one SQLcl session; next retry with `sync_apps.py --no-validate` to avoid its redundant pre-validation connection while retaining wrapper validation, switch OFF and demo safe.
- Retrying DCM-RNRAPP with `--no-validate` still hit the same DNS error before the guarded import could connect; diff confirms its source exactly matches the saved pre-sync copy. Apps 1110–1118 remain imported, THEME_SWITCHER last confirmed N; next pause until ADB DNS is stable, then retry only 1119, demo safe with the switch OFF.
- Project lead reports the connection is stable. The first SQLcl preflight still returned ORA-17868, although a DNS lookup immediately afterward resolved the ADB address; no app or database state changed. Next retry the read-only SQLcl preflight; switch remains last confirmed N and demo safe.
- SQLcl read-only preflight now connects as WKSP_TIPLERP and confirms THEME_SWITCHER=N. Next retry DCM-RNRAPP (1119) with guarded validation in one SQLcl session; switch OFF and demo safe.
- DCM-RNRAPP (1119) synchronized and imported successfully through the guarded wrapper, which validates before import; apps 1110–1119 are now complete. Next verify all ten source folders, counts and switch state, then pause for the user's browser demo check; switch OFF and demo safe.
- All ten apps 1110–1119 are present and in sync with starter 1.0.1; `theme-batch-01` count/hash comparison has no differences and THEME_SWITCHER=N. Next wait for the user's five-DEMO-user browser check (login, tiles, open app, menu, Coming soon, sign-out) before batch 1120–1129; demo safe.
- Project lead explicitly approved an early, limited DEV theme browser test before apps 1120–1139 are synced. Next enable THEME_SWITCHER for testing in the portal and updated apps 1110–1119; other applications remain on their previous source until the rollout continues.
- THEME_SWITCHER is now committed as `Y` in DEV and verified. Next pause for the user's limited browser test in the portal and one updated app (1110–1119); turn the switch OFF again if the test reveals a problem, and do not yet test theme continuity in apps 1120–1139.
- Project lead reports that theme selection did not take effect and clarifies the expected UX: a Theme item in the portal user dropdown opening a modal with ready-made APEX-style themes, applied to both portal and selected business app. Next turn the switch OFF to protect the demo, then inspect and correct the portal/app UX; no broader rollout until browser retest.
- Inspection confirms the generated DEV package includes the conditional Theme button in the portal's custom user dropdown and the modal code is present; no preference row was saved. The switch is currently OFF, so the subsequent suggested test could not show the option. Next re-enable the previously approved limited test after asserting the portal menu hook is installed; demo defaults remain DCM Light unless a user chooses otherwise.
- The re-enable script could not connect to DEV and therefore made no change; THEME_SWITCHER remains last confirmed OFF. Next retry only after DNS resolves, preserving the demo default.
- ADB hostname resolution has recovered, with no database changes during the probe. Next retry the asserted feature-enable transaction; switch remains OFF until it succeeds.
- Portal package assertion confirmed the Theme button hook is installed; THEME_SWITCHER is now Y and there are zero saved user theme preferences. Next ask the user to test the portal dropdown modal and apply a theme, then verify it in updated app 1110 before continuing the rollout.
- Project lead reproduced an APEX Server Error by clicking Theme in the portal as DEMO_HR; the feature is not functioning. Next capture the recent theme error details and disable the switch to protect the demo before diagnosis; do not continue the app rollout.
- Recent theme error-log query returned no package error; PTL_THEME_PKG and PTL_PORTAL_UI_PKG are VALID, THEME_SWITCHER=N, and no preference was saved. Next isolate the theme-data callback logic in a cleaned-up APEX test session before making code changes; demo remains on default theme.
- Row-count snapshot `theme-callback-debug` is recorded before the temporary callback diagnostic. Next run the diagnostic with DEMO_HR in a temporary 1101 session and force the switch back OFF before cleanup; demo remains on default theme.
- Temporary DEMO_HR session test generated valid switcher JSON with all eight themes; THEME_SWITCHER was restored to N and the temporary session was deleted. Next compare row counts and inspect imported AJAX process metadata to isolate the browser-only Server Error.
- The diagnostic count comparison found only the PTL_FEATURE data hash changed while its row count stayed one; all other tracked counts/hashes matched. This is from the intentional switch toggles during the diagnostic. Theme AJAX processes exist in apps 1100, 1101 and 1110, and the switch is N; next inspect APEX debug and static-file metadata for the browser-only failure.
- APEX debug identifies the failure: APEX rejected the theme AJAX response header `Cache-Control: no-store, no-cache, must-revalidate` as malicious. The theme data function itself returns valid JSON. Next replace theme response cache headers with the APEX-accepted `Cache-Control: no-cache` in a new 0006 upgrade and app callback sources; keep the switch OFF until fixed apps are imported.
- Added the generated 0006 response-header upgrade path and changed the master, starter and portal save callback sources to the APEX-accepted `no-cache` header; no DEV package or app has been changed yet, switch OFF. Next generate the immutable 0006 script and run focused tests.
- Generated and checked 0006; all five focused theme tests pass and C-06 reports zero violations. Next dry-run the upgrade runner to confirm only 0006 is pending before database deployment; switch OFF and demo safe.
- Upgrade dry-run confirms only 0006 is pending; no database changes were made. Next apply 0006 with THEME_SWITCHER still OFF, then verify the package and feature flag; demo remains on the existing path.
- Applied only 0006; the runner reports zero invalid objects and unchanged client-table counts/hashes. It contains no feature-switch DML, so the OFF state is preserved; next inspect the guarded import workflow before updating app sources.
- Confirmed 0006 is package-body-only and the guarded importer validates before import. Next import the updated master with the switch OFF, then portal/starter; no client application data is touched.
- Imported updated PTL-MASTER (1100); APEX validation and import succeeded, switch OFF. Next import PTL-PORTAL (1101); the current demo still follows its default DCM Light path.
- Imported updated PTL-PORTAL (1101); APEX validation and import succeeded, switch OFF. Next import PTL-STARTER (1103), then sync the first 10 demo applications.
- Imported updated PTL-STARTER (1103); APEX validation and import succeeded, switch OFF. Next identify the already-deployed first-ten demo source folders and sync only those, preserving the client portions.
- Confirmed branch `demo-ready`, no temporary/half-written path, and the 10 source mappings for apps 1110–1119. Next sync/import only those apps from the updated starter with THEME_SWITCHER OFF; other 20 stay untouched.
- Synced/imported DCM apps 1110–1119; each guarded APEX validation/import succeeded and only the core app-process component changed. Next check source drift and the supported switch-toggle path; switch remains OFF, old and new apps remain usable.
- The first ten sources pass sync drift checks; no feature-toggle helper exists, and the feature audit trigger will record any change. Next read THEME_SWITCHER directly before the approved temporary enable; no feature state has changed.
- A read-only local SQLcl check hit a transient DNS resolution failure; it made no database change. Next retry once when DEV resolves; switch remains OFF, with all demo apps working.
- Read-only check now confirms exactly one THEME_SWITCHER row with value N. Next enable it only for the already-approved browser check on the portal and DCM-IDEA (1110); if any UI action fails, immediately set it back to N.
- Enabled THEME_SWITCHER for the limited browser test; SQLcl confirms 1:Y. Portal and DCM apps 1110–1119 contain the header fix; no user preference was saved by deployment. Next have the user test portal → Theme → Apply → DCM-IDEA, and revert to N on any failure.
- Project lead confirms the switcher works and approves a revised DCM catalogue: DCM + original Wireframe + Stormy Teal; six options hidden but reference data retained, retired preferences move to DCM. Next back up this live state, disable the switch during implementation, and test before rollout; no code or database changes for this revision yet.
- The fresh backup attempt exported DB DDL/data and APEX apps through 1122, then stopped at 1123 on ORA-17868 DNS failure; it is incomplete and must not be used as a restore point. No DEV data/app was changed; next verify connectivity and complete a full backup before any rollout change.
- Read-only SQLcl has reconnected successfully as WKSP_TIPLERP; no state changed. Next retry a fresh full backup, including all APEX apps; THEME_SWITCHER remains Y until the backup is verified.
- Full backup completed at `/home/nayan-dabhi/dcm-backups/20261207-130832`; next verify private permissions, restore instructions, and every manifest checksum before changing the feature state.
- Backup verified: private mode 700, RESTORE.md present, 1,248/1,248 checksums pass. Next turn THEME_SWITCHER OFF and take the pre-migration row/hash snapshot; the demo will render its DCM Light default during implementation.
- THEME_SWITCHER is now N; the toggle transaction changed one existing feature row and committed. Next snapshot client counts/hashes before theme/config additions and preference migration; no theme schema/data rows changed yet.
- Baseline snapshot `stormy-before` completed (30 lines, includes row counts/hashes); next implement the DCM allow-list and insert-only Stormy Teal data as versioned sources while keeping the switch OFF.
- Current pre-migration state is backed up and switch OFF; next inspect only aggregate theme-preference counts/defaults (no usernames) to bound the explicit DCM migration, without changing any theme data.
- Aggregate check found one saved FOREST/LIGHT preference, which the project lead explicitly directed to move to DCM while preserving LIGHT. Next keep this as a separate DCM data migration, not a core upgrade overwrite.
- Added Stormy Teal Light/Dark variants using the requested three colors; the checker passes all 18 variants × 26 tokens, with only the pre-existing Original Wireframe STATUS_ERROR adjustment. Next regenerate DCM's insert-only theme seed, then implement the configured catalogue filter.
- Generated insert-only DCM theme seed SQL for DCM and Stormy Teal. Next base 0007 on a versioned copy of applied 0006, adding only allowed-list behavior and a missing-only generic config default; no DEV database change.
- Added versioned migration source and generated 0007; verified 0004-0006 byte-for-byte unchanged. C-01/C-02/C-05/C-06/C-09, manifest, self-test and docs links pass; 6 core and 2 DCM theme tests pass, JSON parses, all 18 variants pass AA, and the generator is current. Next take a fresh DEV row-count snapshot and run the pending-upgrade preflight; DEV remains unchanged for this redesign with the switch OFF.
- Verified the active DEV schema and defaults (DCM/LIGHT, THEME_SWITCHER=N); scripts 0004-0006 are applied and only 0007 is pending. `upgrade_core.py --dry-run` passes and `stormy-redesign-before-0007` row/hash snapshot is captured. Next apply 0007 through the numbered upgrade runner with the switch OFF.
- Applied 0007 through the runner (C-06/C-07 pass, 0 invalid objects), then the insert-only DCM theme seed and the approved retired-theme preference migration; the sole FOREST/LIGHT choice is now DCM/LIGHT. Exact row/hash deltas were reviewed and a fresh post-seed snapshot captured. `THEME_SWITCHER` stays OFF. Next run the five-user demo compatibility check before any APEX sync.
- The five-user demo check passed (47 checks, 356 menus, axe 0); the post-test count/hash comparison is identical and temporary users are gone. Next inspect remaining APEX drift and roll out only the outstanding 10-app batches with the switch OFF.
- Read-only `sync_apps.py --check` confirms all DCM apps 1110-1119 are in step and exactly the remaining DCM apps 1120-1139 need sync; inactive sample apps are not part of the rollout. Next snapshot and deploy 1120-1129 only, with the switch OFF.
- Batch 1120-1129 stopped at its first app because the default SQLcl 25.4 lacks APEXLang validate/import; `sync_apps.py` restored the current source and the row/hash comparison is unchanged, so no app was imported. Located the installed SQLcl 26.3.2 extension binary. Next validate with that binary and pass it via `PTL_SQLCL`; switch remains OFF.
- With `PTL_SQLCL` set to the installed SQLcl 26.3.2 binary, guarded validation of DCM-CMA succeeds; no app import occurred in the preflight. Next retry only apps 1120-1129 with the same binary and the switch OFF.
- Apps 1120-1129 imported successfully through `sync_apps.py` and the guarded importer; all ten now pass `sync_apps.py --check`. The pre/post snapshot differs only by two new append-only activity-log rows, which are preserved. Next run the five-user demo check for this batch.
- The five-user demo check after apps 1120-1129 passed for all access groups and 356 menu entries. The snapshot comparison reports only the two preserved append-only activity-log rows (95 vs. 93); no other table differs. Next deploy the correctly mapped final batch 1130-1139 (including DCM-CLM 1132 and DCM-TRAIN 1133, omitted from the earlier read-only selector), with THEME_SWITCHER OFF and the captured pre-batch snapshot.
- Read-only preflight confirms IDs 1130-1139 are all drifted as expected, THEME_SWITCHER=N and zero ZZ users. Next run the guarded sync/import for all ten final apps with SQLcl 26.3.2, keeping the feature OFF; demo remains on DCM Light.
- Verified pre-theme rollback source folders for all ten target apps, the full restore guide, and allowed IDs 1110-1139. Next execute the final guarded batch import; rollback sources and THEME_SWITCHER=N keep the demo recoverable at this checkpoint.
- Guarded sync/import completed successfully for all ten apps 1130-1139, including CLM and TRAIN; each imported through the APEX importer with six starter-owned paths rewritten. THEME_SWITCHER remains OFF. Next run targeted sync verification, the five-user demo check, and the post-batch row/hash comparison.
- All ten apps 1130-1139 pass `sync_apps.py --check` against starter 1.0.1. Captured `theme-batch-03-post-import-before-demo` immediately before the demo test. Next rerun the five-user demo compatibility check; switch remains OFF.
- Final validation passes: all 30 DCM apps are in sync, the five-user demo test reports all PASS (356 menus, axe 0, no JS errors), its count/hash comparison has no differences, THEME_SWITCHER=N and ZZ_USERS=0. Verified disposable copy aliases 1190/1191/1193 and captured `theme-test-copies-before-remove`. Next remove only those three test applications, then remove their temporary allowlist entries; demo remains safe.
- First copy-removal command stopped in local Python string formatting before connecting to DEV; no SQL was sent and no application changed. Next retry with the PL/SQL type marker escaped; switch OFF and all demo apps remain safe.
- Removed only verified APEX copies 1190/1191/1193 by guarded alias check and APEX API. Verification shows zero such copies, THEME_SWITCHER=N and zero ZZ users; counts comparison shows only the intended APEX application total decrease 36 to 33, with zero invalid objects. Next remove the three temporary ID allowlist entries and verify the final allowlist; demo remains safe.
- Removed temporary IDs 1190/1191/1193 from the import allowlist; only core 1100-1103 and business 1110-1139 remain. Import-guard tests pass; DEV confirms zero test copies, THEME_SWITCHER=N, zero ZZ users and zero invalid objects. Next enable the switch for the final automated demo check, then pause for the project lead's browser test.
- First enable attempt failed during PL/SQL compilation (`sql%%rowcount` typo), before the block could execute; the follow-up read-only check hit a transient DEV DNS failure. No successful DML occurred; switch is last known OFF. Next wait for SQLcl connectivity, verify N, then retry the guarded single-row update.
- DEV DNS resolution recovered; read-only SQLcl confirms THEME_SWITCHER=N and zero ZZ users. Next retry the exact-one-row enable transaction for final testing; demo remains on company-default DCM Light until that transaction succeeds.
- `THEME_SWITCHER` is now Y after an exact-one-row update; the feature is exposed only after all 30 apps passed sync and the five-user OFF-state check. Captured `theme-final-demo-on-before`. Next run the full five-user demo check with the switch ON; turn it OFF immediately if any check fails.
- Added D-142's client-owned palette source for the 11 supplied trios, a generator for their Light/Dark variants and 26 tokens, regenerated the insert-only DCM theme seed, and added an idempotent allow-list migration. No DEV database, APEX import, or test was run; DEV still has the prior three-choice catalogue with its switch enabled. Next record the revised scope and defer browser checks/deployment to the project lead; the existing demo remains unchanged.
- Recorded D-142 as superseding D-141, updated the client/phase guidance, test expectations and historical test results, and made T14 explicitly wait for a user-approved deployment. No tests or DEV changes were made. Next the project lead can review the generated source and decide whether/when to deploy; the live demo remains on its previous catalogue.
- Verified the private DEV backup manifest (1,193 checksummed files, 33 APEX exports, restore guide and row-count snapshot); an earlier DNS-interrupted attempt is incomplete and unused. Read-only preflight confirms the prior allow-list, switch Y, and baseline counts (9 themes, 18 variants, 468 tokens). Next apply only the insert-only DCM theme seed and exact-prior-list migration in one transaction; demo remains unchanged until that commit.
- Applied the DCM insert-only variant seed and exact-prior-list allow-list migration in one SQLcl transaction; SQLcl reports commit complete and one configuration row updated. No APEX import or test was run. Next perform a read-only confirmation of the catalogue and leave browser/functional testing to the project lead; portal and application sources remain untouched.
- Read-only DEV confirmation shows the requested 13-code allow-list, `THEME_SWITCHER=Y`, 19 theme rows, 38 variants and 988 token rows; the project lead's browser test remains next. Updated D-143, deployment results, rollback guidance and T14 handoff. No functional/browser tests or APEX imports were run; current demo remains available.

## 2026-12-09 - Module v1 (project lead's STEP 0 to STEP 6 brief)
- STEP 0 done: `tools/backup/backup_apex.sh` now exports every application of the workspace (not the allowed id ranges), retries a transient DNS failure (ORA-17868) and fails when an export produced no file; backup `~/dcm-backups/20261209-102455` verified (1,196 checksums, 33 applications, 21 `ptl_` tables, plus the other agent's uncommitted files as patch and archive); tag `before-module-v1`; branch `module-v1`; the other agent's uncommitted work committed as found (STEP 0a, not reviewed). Next STEP 1 (export DEV, capture manual changes). Demo safe (no database or application change).
- STEP 1 done: all 33 applications exported from DEV and compared with the repository and with the other agent's last export; the project lead's only manual change is in PTL-PORTAL: `portal.1.4.0.min.css` edited in App Builder (strip arrows at 40 %, laptop greeting 50 px, tiles 120 px high with gap 5 px) plus an empty substitution `APP_NAME`; moved into `core/assets/css/portal.css` (source, not only the minified file) and rebuilt; new read-only tool `tools/dev/apx_semantic_diff.py`. Next STEP 2 (audit of the other agent). Demo safe (no database or application change; DEV already runs this CSS).
- STEP 2 done: audit `docs/phases/module-v1/audit-other-agent.md` (F-01 no Universal Theme coverage, F-02 19 themes, F-03 live packages only inside generated upgrades); repaired F-03 (D-144: runner section `# after_upgrades`, `ptl_theme_pkg` and `ptl_portal_ui_pkg.pkb` as plain files equal to DEV, generator and `upgrade_sources/` removed, tests updated) and `check_upgrade_core.sh` (it applied pending scripts; it applied the three repaired files, text equal to DEV); C-01/C-05/C-06/C-09, manifest and runner tests PASS; demo check all PASS, counts equal. Next STEP 3 (13 applications, new access). Demo safe.
- STEP 3 done: 13 DCM applications kept, 17 removed cleanly (D-146: rows, APEX applications 1123 to 1139, source folders, icons); new access for the five demo users loaded (`users.csv` column `admin`, D-145, `ptl_loader_pkg` grants `ERP_ADMIN`); loader tests 26 PASS; demo check all PASS, counts equal. Next STEP 4 (7 themes, Universal Theme coverage, switcher). Demo safe.
- STEP 4 done: exactly 7 themes x Light/Dark (D-147; upgrade 0008 = core 1.1.0, DCM migration themes_module_v1.sql), full Universal Theme coverage by `ptl-ut.1.5.0.min.css`, new switcher (applies at once, saved, no flash), coverage page 9100 in PTL-STARTER and `tools/test/check_theme_coverage.js` (14 variants all PASS), static files 1.5.0 synced and imported into master, portal, starter and the 13 DCM applications; fixes found by the check (Theme menu entry in applications, button borders, header links, Continue chip, empty menu link); demo check all PASS, counts equal. Next STEP 5 (Admin Console). Demo safe.
- STEP 5a done: Admin Console foundation and Branding: upgrade `0009_admin_console.sql` (core 1.2.0: `ptl_change_log`, `ptl_config_param_rule`, `ptl_hook_point`, `ptl_hook`, `ptl_app.app_group_name`, insert-only defaults), `ptl_admin_pkg` (all validation, -20601 to -20608, optimistic locking), `ptl_change_pkg`, views `ptl_admin_*_v`; `PTL-ADMIN` 1102 generated by `core/tools/build_admin_console.py`; screen `BRANDING` (logo PNG/SVG/JPG/WebP max 500 KB checked by magic bytes and SVG script scan, names, white plate, preview); portal tile for administrators only (D-148). Next 5b. Demo safe (demo check all PASS, counts equal).
- STEP 5b done: screens `THEMES` (enable/disable, company default theme and mode) and `THEME-CUSTOMIZER` (26 tokens in 7 groups, presets, contrast check, single icon colour, copy a shipped theme, Save / Cancel / Reset / Copy CSS; shipped themes read only, AC-19). Next 5c. Demo safe.
- STEP 5c done: screens `APPLICATIONS`, `APPLICATION` (APEX application from the workspace list or an alias not built yet); `ptl_shell_pkg.get_page_url` falls back to the new portal page 9000 `COMING-SOON` (`render_portal_coming_soon`) when the application does not exist (D-150); business codes read only once saved. Next 5d. Demo safe.
- STEP 5d done: screens `MENUS`, `MENU`, `MENU-SYNC` (preview new / changed / removed, removed only deactivated; empty preview without an application). Next 5e. Demo safe.
- STEP 5e done: screens `CATEGORIES`, `CATEGORY`, `ROLES`, `ROLE`, `USERS`, `USER`, `RESET-PASSWORD` (activate/deactivate, lock/unlock, reset with a typed temporary password never shown or logged, D-149). Next 5f. Demo safe.
- STEP 5f done: screens `PARAMETERS`/`PARAMETER` (rules, D-151), `FEATURES`/`FEATURE` (`ptl_feature_pkg`; the portal now honours GLOBAL_SEARCH, QUICK_ACCESS, RECENT_PAGES, MOST_USED, MENU_CUSTOMIZE_DIALOG), `HOOKS`/`HOOK` (`ptl_hook_pkg`, D-152), `CHANGE-LOG`; tests `module_v1_admin_tests.sql` AC-01 to AC-20 PASS (two test queries corrected to the lower-case names the log stores), `check_admin_console.js` 22 screens + `--crud` PASS (dialog helper waits for a ready page; menu key `APP/MENU`), `check_demo.js` admin tile check; Admin Guide `core/docs/admin-guide.md`, Developer Guide section 14, D-148 to D-152 PROPOSED (autonomous). Fixed on the way: function `on` (reserved word) renamed `feature_on`. Next STEP 6. Demo safe (demo check all PASS 52, counts equal).
- STEP 6 done: WIP commit 1c3af95 reviewed (C-08 check kept, lighthouse console pages kept, theme-preference cleanup moved into `lib/users.js`, suite R `demo` step removed, checklist corrected); leftovers of the stopped run removed (4 `ZZT45_*` users), demo check PASS, counts equal; tag `before-mv1-s6-window`, backup `~/dcm-backups/20261209-191801`; new `tools/test/fixture_window.sh` (D-153); suite R `mv1-s6` 24/27, fixes (D-154): upgrade proof rows for `ptl_hook` and `ptl_change_log`, smoke and landing-fit expectations of STEP 1/STEP 5, Coming soon links skipped, C-04 export retry, `apex_import.sh` alias guard, real contrast defect of the nested side navigation fixed in `ptl-ut.css` (rebuilt 1.5.0, synced, imported into 1100-1103, 1110-1122, 1138, 1139); suite R `mv1-s6b` PASS 28/28 (66 min, Lighthouse A11y/BP 100); window closed (count check trimmed), demo check after the window PASS, counts equal; results in `docs/phases/module-v1/test-results.md`; tag `module-v1-ready`; final backup. Demo safe.

## 2026-12-09 - Module v2 (project lead's brief: decisions, premium themes, open items, Phase 04 full, finish)
- PART A done: D-144 to D-154 marked ACCEPTED by the project lead; the D-153 condition (never run suite R or `fixture_window.sh` while a client demo runs on DEV) written into CLAUDE.md section 9, D-153 and the final browser checklist. Next PART C (open items: sample ids, hooks wiring, suite R independence), then PART B (premium themes), PART D (Phase 04 full), PART E (finish). Demo safe (documents only).
- PART C2 done: the sample applications' `ptl-app.json` hold the fixture window ids (DEMO-FIN 1138, DEMO-INV 1139; never used by a client application of the demo, which uses 1110 to 1122); `fixture_window.sh` reads the ids from these files (one source). `sync_apps.py --check` and its tests PASS. Next C1. Demo safe (no database or application change).
- PART C1 (database) done: the core flows call the hook points: POST_AUTH in `ptl_auth_pkg.authenticate` (after the password matched; a denial is not a failed password), BEFORE_MENU_BUILD through `ptl_hook_pkg.prepare_menu_filter` (new master application process `PTL_MENU_HOOK`, before header, subscribed by portal, starter and console; and the menu search Ajax) with the filter in `ptl_portal_pkg.get_user_apps_json` (cache only, safe in SQL), AFTER_PAGE_VISIT in `ptl_portal_pkg.record_page_visit`, GREETING_DATA in `ptl_portal_ui_pkg.get_greeting_html` (at most 3 escaped figures); every call does nothing when HOOKS_ENABLED is off or no hook of the point is enabled. `ptl_portal_pkg.pkb` and `ptl_auth_pkg.pkb` moved after the upgrades in the manifest (they now use `ptl_hook_pkg`, D-144 pattern). Applied with `upgrade_core.py` (5 scripts, client data unchanged, 0 invalid); `core/database/tests/module_v2_hook_tests.sql` HK-01 to HK-14 PASS (no hook, disabled hook and switch off change nothing); counts equal (only `ptl_install_version` +5 from the runner). The applications with `PTL_MENU_HOOK` are imported with the next import batch. Next PART B (premium themes). Demo safe (check_demo.js SUMMARY all PASS, counts `mv2-c1-demo` no difference).
- PART B1 (database) done: upgrade `0010_design_profiles.sql` (core 1.3.0): tables `ptl_design_profile` (R), `ptl_design_token` (R, 34 tokens), `ptl_theme_design_token` (K), `ptl_theme.design_profile_code`; core themes ADVANCE and LIQUID_GLASS (Light/Dark, 26 colour + 34 design tokens each) generated by `core/tools/premium_themes.py` from `premium_themes.json` (contrast checked at the worst glass position: PASS 68 pairs, 29 recorded adjustments). `ptl_theme_pkg`: every variable block names theme, mode and profile (`--ptl-theme-code`, `--ptl-profile`, `--ptl-p-*`) and holds the design tokens, each value checked by its type (`is_valid_design_value`); `:root{--ptl-mode-choice:SYSTEM}` for mode SYSTEM. Backup `~/dcm-backups/20261210-061120` (checksums OK). Applied with `upgrade_core.py` (3 scripts, client data unchanged, 0 invalid); counts `mv2-b-0010`: only the declared additions. Allow-list unchanged (the premium themes are not visible yet). Assets 1.6.0 built (`ptl-design.css`, `ptl-theme-boot.js`, "/" search shortcut), app sources not imported yet. Next: Admin Console rebuild, sync, imports. Demo safe (check_demo.js SUMMARY all PASS).
- PART B2 done: Admin Console customizer for design tokens: `ptl_admin_pkg.copy_theme` keeps the design profile and copies the design tokens; new `save_design_tokens` (type check, change log, shipped themes read only) and `design_json_from_items`; `load_theme_items` loads `P21_D_<TOKEN>`; page 21 "Design (premium themes)" region (shown only for a theme with design tokens) generated from `premium_themes.json`. Tests `core/database/tests/module_v2_theme_tests.sql` DP-01 to DP-14 PASS (DP-13 after the allow-list), counts equal. Coverage check updated for 9 themes / 18 variants and the boot attributes; `tools/test/compare_shots.py`: classic proof DCM Light/Dark + Midnight Indigo (9 shots) SAME as before. Core apps 1100-1103 imported (1.6.0, faviconHtml boot script, PTL_MENU_HOOK); DCM apps being imported. Next: DCM allow-list migration, premium screenshots. Demo safe so far (demo check after 0010 PASS; the next demo check after the imports).
- PART B3 done: DCM applications 1110-1122 and the demo samples synced to starter 1.1.0 (assets 1.6.0, boot script, `PTL_MENU_HOOK`) and imported; demo check all PASS, counts equal. Next: DCM theme migration, premium screenshots, PART D. Demo safe: yes.
- PART B4 done: DCM migration `clients/dcm/migration/themes_module_v2.sql` run (theme allow-list + ADVANCE, LIQUID_GLASS; only THEME_ALLOWED_CODES changed); module_v2_theme_tests DP-01..DP-14 all PASS (DP-13 now PASS), counts equal; demo check all PASS. C-09 allow-list: window-button colours and the SVG namespace of ptl-design.css, test inputs. Next: PART D apply. Demo safe: yes.
- PART D done (Phase 04 full, D-158 PROPOSED): upgrade `0011_menu_shell.sql` (core 1.4.0, descriptions of positions and styles); `ptl_portal_pkg` (scope in the preference JSON, codes checked, -20209); new `ptl_shell_ui_pkg` (menu markup, dialog, Ajax save/reset/search); breadcrumb with the category; master processes `PTL_SAVE_MENU_PREF`, `PTL_RESET_MENU_PREF`, `PTL_APP_SEARCH`; starter 1.2.0 (Page 0 region, user menu entries, `ptl-shell.1.6.0` files, deep linking); `ptl-design.css` premium rules for the menu, button colour fix (hot/primary/success/warning/danger kept their colour), UT header stripe hidden for the floating header; all core and business applications imported. Bug found and fixed during the step: the search parameters are NUMBER (read with `get_number`); DCM-IDEA showed an error for about 10 minutes, the 4 error rows of the test run were removed. Tests: MS-01..12 PASS; check_menu_shell MN-01..12 PASS (quick). Backup `~/dcm-backups/20261210-072033`. Next: full matrix, demo check, PART E. Demo safe: pending the demo check.
- PART D tests: check_menu_shell.js full run MN-01..MN-12 all PASS (99 combinations: 9 themes x Light, + Dark for Advance and Liquid Glass, x 3 positions x 3 styles; axe 0, no JS error); demo check after all imports all PASS (52 PASS, 0 FAIL), counts mv2-d-final: no difference. Sample applications 1138/1139 (imported by the sync) removed again. `ptl_shell_ui_pkg` body re-run through upgrade_core (0 invalid). Next: PART E. Demo safe: yes.
- PART E regression (WIP commit 8074463, reviewed by the runner session before it was closed): suite R `mv2-e` 28 of 31 PASS; fixes: C-05 table lists (`uninstall_core.sql` `co_core_tables` + `ptl_design_profile`, `ptl_design_token`; `snapshot_client_data.sql` + `ptl_theme_design_token`, `ptl_theme.design_profile_code`; `check_registry.py` reads split literals), `check_access.js` part 4 expects the requested page after sign-in (CR-03 built, refusal check added), `check_theme_coverage.js` gives its user a saved menu choice; defect DEF-mv2-01 fixed (`ptl_shell_pkg`, `ptl_shell_ui_pkg` skip menu rows without a menu code, applied by upgrade_core). `mv2-e2` SUITE R PASS 7 of 7. Lighthouse 35 PASS. Files: `core/database/install/uninstall_core.sql`, `core/database/packages/ptl_shell_pkg.pkb`, `ptl_shell_ui_pkg.pkb`, `core/database/tests/snapshot_client_data.sql`, `core/tools/check_registry.py`, `tools/test/check_access.js`, `check_theme_coverage.js`, `docs/change-requests.md` (CR-03 built).
- PART E done (2026-12-10, after the project lead stopped the parallel sessions at about 12:55): leftover `ZZMN_1` of the stopped quick run removed with its 31 rows, `pw_menu` shredded, counts equal to `mv2-e-menu`; demo check 52 PASS (counts equal); check_menu_shell.js full MN-01..MN-12 PASS, 99 combinations (counts equal); screenshots `shoot_premium.js` premium (Advance 28, Liquid Glass 28 after a rerun for a 30 s navigation timeout), phone 9, classic 9; classic proof 3 SAME, 6 DIFF explained (greeting length; application menu of PART D, baseline predates it) - new baseline is an open item; suite R not rerun (mv2-e2 stands); backup `~/dcm-backups/20261210-140059` (manifest OK); 0 `ZZ` rows, 0 invalid objects, fixture window closed. Files: `docs/phases/module-v1/test-results.md`, `final-browser-checklist.md`, `README.md`, `premium-themes/*.png|json`, `docs/work-log.md`. Tag `module-v2-ready` (local). Demo safe: yes.

## 2026-12-10 - Module v2b (project lead's brief: sign-in layouts, logos, finish)
- Step 0: git status clean on `module-v1`; D-155 to D-159 marked ACCEPTED (project lead); tag `before-module-v2b`; backup `~/dcm-backups/20261210-151222` (842 checksums OK; the first call without the prefix `ptl` left an empty folder, renamed `20261210-150630.incomplete`).
- Step 1 (database) done: upgrade `0012_signin_layouts_logos.sql` (core 1.5.0): `ptl_signin_layout` (R, 5 layouts), `ptl_app_logo` (K, LIGHT/DARK), `ptl_brand_asset.image_width/height`, slots HEADER_LOGO_DARK and SIGNIN_BACKGROUND, parameters SIGNIN_LAYOUT_CODE (default SPLIT), SIGNIN_BG_MAX_SIZE_KB, SIGNIN_BG_ALLOWED_MIME_TYPES (insert only); new `ptl_brand_pkg` (logo markup and urls of the new master process PTL_ASSET, picture size reader, type detection by content, safe serving with version-bound cache); `ptl_admin_pkg` (type by magic bytes, stricter SVG rules, generic brand upload/remove, application logos, sign-in layout, previews); logos in the header, portal tiles/chips/panels, switcher, app search, app home and Coming soon (`ptl_portal_pkg`, `ptl_portal_ui_pkg`, `ptl_shell_pkg`, `ptl_shell_ui_pkg`). Applied with `upgrade_core.py` (client data unchanged except declared additions, 0 invalid); tests `module_v2b_brand_tests.sql` BR-01..BR-20 PASS, `module_v1_admin_tests.sql` 20 PASS, counts equal. Incident: the first test run committed its changes (`apex_session.detach` commits); the 4 rows were restored exactly (original update times found by matching the snapshot hash; counts `mv2b-brt` no difference) and the test now rolls back before detach and proves no row changed (BR-20). `check_demo.js --quick` added and PASS. Next: applications (PTL_ASSET process, sign-in CSS, Admin Console screens). Demo safe: yes.
- PART 1 and PART 2 (applications, WIP commit 8804fa4): sign-in layouts in `ptl-login.css` and console page 11 "Sign-in page" with preview; company logos (console page 10) and application logos (page 31); logo markup in the portal and shell; master process PTL_ASSET with the key in `x01` (D-161); assets 1.7.0, starter 1.3.0; new checks `check_signin_layouts.js`, `check_logos.js` and `lib/brand.js`; decisions D-160 to D-163. Core applications 1100-1103 imported. Business sync started (10 of 15 sources).
- Session stopped (VS Code froze) after `core/tools/sync_apps.py --apply` had finished with exit 0; the other five sources (RNRAPP, RNRSS, TPMS, VEHMS, VMS) were committed as WIP e250271 in the resumed session (2026-12-11). The sample applications 1138/1139 stay removed on purpose (sources kept, never imported).
- 2026-12-11 resume: 0 `ZZ` users, fixture window closed (13 client and 0 sample applications active), 1138/1139 not installed, 0 invalid objects; error log: 13 rows of 2026-12-10 16:51-17:00 (portal page 9999 ERR-1002 for unknown items `X02`/`V`, the ORDS probe of D-161), none since. Dictionary versus repository: 1100-1103 and DCM-CMA (1120) already at starter 1.3.0 / assets 1.7.0; the 12 other DCM applications at 1.2.0 / 1.6.0. `sync_apps.py --check` on the 13 DCM sources: all in step (no drift, no subscription needing a refresh).
- Imports one at a time (`tools/apex_import.sh`, SQLcl 26.3.2 of the VS Code extension through `PTL_SQLCL`; the default SQLcl 24 has no `apex` command, the first attempt imported nothing): 1110, 1111, 1112, 1113, 1114, 1115, 1116, 1117, 1118, 1119, 1121, 1122; after each the dictionary showed starter 1.3.0 and `check_demo.js --quick` was 13 PASS, 0 FAIL. Counts `mv2b-imports`: no difference. No step had to be undone.
- `check_logos.js`: 17 PASS, 1 FAIL (in-app search). Cause: the temporary user had no saved menu choice, so the modal first-visit dialog held the focus (same as `theme_coverage` in module-v2 PART E). Fix in the test (saved menu choice; the failure detail now shows term, list, Ajax answers and focus), then 18 PASS, 0 FAIL. Product code unchanged.
- `check_signin_layouts.js` full: 972 PASS, 0 FAIL (42 screenshots in `~/ptl-screenshots/module-v2b/signin/`); `check_demo.js` full: all PASS; counts compare no difference after each run. Intermittent DNS failures of the local resolver for the database host (ORA-17868) made two calls fail before they changed anything; they were repeated.
- Lighthouse (`check_lighthouse.js --console`): Accessibility and Best Practices 100 on sign-in, landing and four console screens, desktop and mobile; the business application part FAILS because the copied sample user is granted only the uninstalled DEMO applications. `check_theme_coverage.js`: all PASS (117).
- Suite R once without the fixture window (`mv2b`, 73 min): 15 of 30 steps failed. Fixed: C-09 allow-list (neutral scrim `#000000b8`, SVG namespace and example.org URIs of the brand tests); upgrade proof setup (counted all `ptl_user_pref` rows; the client tables `ptl_app_logo` and the CLIENT rows of `ptl_theme_design_token` were empty) with invisible test rows removed by the cleanup; two SQL steps had only failed on DNS. `module_v2b_brand_tests` added to suite R. Reruns `mv2b2`..`mv2b5` PASS. 11 steps need the sample users or DEMO applications and are not proved (open item). Files: `core/tools/core_clean_allowlist.txt`, `core/database/tests/upgrade_probe/proof_setup.sql`, `proof_cleanup.sql`, `tools/test/run_suite_r.sh`, `tools/test/check_logos.js`, `docs/phases/module-v1/README.md`, `test-results.md`.
- Close: backup `~/dcm-backups/20261211-163323` (`MANIFEST.sha256` 854 lines, `sha256sum -c` OK, 17 applications exported); final state 0 `ZZ` users, themes, roles and objects, 0 invalid objects, 0 error-log rows today, fixture window closed (13 client, 0 sample applications active), 1138/1139 not installed, 14 applications at starter 1.3.0 (starter and 13 DCM). Screenshots `~/ptl-screenshots/module-v2b/` (80). Tag `module-v2b-ready`. D-160 to D-163 stay PROPOSED for the project lead. Demo safe: yes (every import followed by a demo check; full demo check PASS).

## 2026-12-12 - Phase A (project lead's brief: grouped Admin Console menu, one sign-in picture per layout)
- Rules of the brief: development only; no test, demo check, suite R, Lighthouse, screenshot, fixture window or backup was
  run (the project lead tests in the browser). One Claude Code session was running (checked first).
- Decisions: D-160 to D-163 marked ACCEPTED (project lead, 2026-12-12); new D-164 (one picture per sign-in layout, placed
  per layout, phones too) and D-165 (console menu in five groups, links by page alias), both ACCEPTED; CR-04 records the
  change to the closed module-v2b work.
- Database (core 1.5.0 -> 1.6.0): `core/database/upgrade/0013_signin_background_per_layout.sql` - every layout
  `uses_background` = Y and new descriptions; slots `SIGNIN_BG_<layout>` in `ptl_brand_asset`; rule of
  `SIGNIN_BG_MAX_SIZE_KB` max/default 2048; reviewed migration block: the old `SIGNIN_BACKGROUND` picture copied to
  `SIGNIN_BG_HERO` (509,910 bytes, 1672 x 941), the old row removed after the proven copy, the parameter 1024 -> 2048.
  Two reviewed C-06 entries in `core/tools/c06_allowlist.txt` (the guarded delete; the scanner reads
  `ptl_signin_layout.uses_background` of a `comment on column` as a foreign name). `ptl_brand_pkg` (slot functions
  `get_signin_bg_asset_code`, `is_signin_bg_slot`; `get_asset_url`, `get_signin_background_html` and `serve_asset` use the
  layout slot; key pattern up to 50 characters), `ptl_admin_pkg` (`save_signin_background`, `remove_signin_background`;
  upload/remove accept the layout slots; size message in MB; the preview shows each layout's own picture), new view
  `ptl_admin_signin_layout_v` (baseline manifest, class code).
- Applied on DEV with `core/tools/upgrade_core.sh`: 0013 and the five code files OK, recorded in `ptl_install_version`;
  the runner's client snapshot (C-07) reported `PTL_BRAND_ASSET` (1 row removed) and `PTL_CONFIG_PARAM` (hash) as changed,
  exactly the two changes of D-164, so its exit code was 1. 0 invalid objects afterwards.
- CSS (assets 1.7.0 -> 1.8.0): `ptl-login.css` - SPLIT picture in the brand panel under a scrim, CENTERED_CARD picture
  behind the whole page with a soft scrim and a solid card, MINIMAL_CORPORATE 220 px band (gradient without a picture),
  phone banner of 170 px (CENTERED_CARD: page background); `ptl-admin.css` - miniatures with each layout's picture,
  card thumbnails (`ptl-slc-*`). Old 1.7.0 files removed from `core/assets/dist` and the core applications.
- Admin Console (`core/tools/build_admin_console.py`, regenerated): side navigation `NAV_GROUPS` (5 groups, 14 pages,
  links by page alias); page 11 "Sign-in page" = layout choice + preview + native Cards region (one card per layout,
  thumbnail, file and size, "Active layout" badge, action to page 12); new dialog page 12 `SIGN-IN-PICTURE` (preview,
  dropzone "JPG, PNG or WebP up to 2 MB, recommended 1920 x 1080", Upload / Replace / Remove, branch back to page 11).
  Starter 1.3.0 -> 1.4.0 (its sign-in CSS changed).
- Imports with `tools/apex_import.sh` (SQLcl 26.3.2 of the VS Code extension): 1102 PTL-ADMIN and 1101 PTL-PORTAL,
  validation and import successful (one ORA-17868 DNS failure of the validation, repeated). Dictionary: pages 11 and 12,
  19 menu entries (5 top level), 16 static files of version 1.8.0, 0 invalid objects.
- Not done in this step (follow-up): master 1100 and starter 1103 changed in source only (not imported); the 13 DCM
  applications and the two sample applications still carry the 1.7.0 sign-in CSS and starter 1.3.0 - until
  `core/tools/sync_apps.py` and their imports run, their own sign-in pages show a layout picture only for HERO and
  SIDE_PANEL from 761 px (as before), never a broken image. Upgrade proof (C-07) and suite R need to know the intended
  client changes of 0013 before the next regression run.
- Files: `core/database/upgrade/0013_signin_background_per_layout.sql`, `core/database/VERSION`,
  `core/database/baseline/manifest.txt`, `core/database/packages/ptl_brand_pkg.pks/.pkb`,
  `core/database/packages/ptl_admin_pkg.pks/.pkb`, `core/database/ddl/views/ptl_admin_signin_layout_v.sql`,
  `core/tools/c06_allowlist.txt`, `core/tools/core_clean_allowlist.txt` (neutral scrims of D-164, C-09 clean),
  `core/tools/build_admin_console.py`, `core/assets/VERSION`, `core/assets/css/ptl-login.css`,
  `core/assets/css/ptl-admin.css`, `core/assets/dist/*.1.8.0.*`, `core/apex/ptl-admin/` (generated),
  `core/apex/ptl-portal/`, `core/apex/ptl-master/`, `core/apex/ptl-starter/` (version and static files),
  `docs/decision-log.md`, `docs/change-requests.md`, `docs/work-log.md`.

## 2026-12-12 - Small fix 1 (project lead's brief: multi-select Combobox instead of shuttles, CR-05)
- Rules of the brief: development only; no test, check or backup was run. One Claude Code session was running.
- Shuttles found in PTL-ADMIN: page 61 "Role" item `P61_APP_CODES` and page 71 "User" item `P71_ROLE_CODES` (no others).
  Both are now native Combobox items with multiple values (chips): generator helper `multi_combobox` in
  `core/tools/build_admin_console.py`; label above (full width), list "Name (CODE)" sorted by name, the Combobox's own
  case-insensitive search, no manual entries item, inline help "Type to search, pick one or more. Remove one with its x.";
  session value unchanged (colon separated codes), so the form load and the save processes are unchanged. Labels: "Applications
  this role grants", "Roles of this user". APEXlang refuses `displayExtraValues` for a Combobox (first import attempt
  failed validation, nothing imported), so the property is not set.
- `ptl_admin_pkg.set_role_apps` and `set_user_roles` now refuse a code that is not a registered application / role
  ("Choose ... from the list only: X is not ..."), so a typed entry is never dropped silently (`first_unknown_app`,
  `first_unknown_role`); applied with `core/tools/upgrade_core.sh` (client data unchanged, 0 invalid objects).
- `core/assets/css/ptl-admin.css`: chips wrap, the whole name stays visible, remove control kept, focus ring; theme
  variables only (`--ptl-surf2`, `--ptl-ink`, `--ptl-line`, `--ptl-mute`, `--ptl-bad`, `--ptl-acc`). The asset version
  stays 1.8.0 (only the console's file changed; APEX serves application files under a per-import file version).
- Import of 1102 with `tools/apex_import.sh`: validation and import successful; dictionary shows both items as Combobox,
  0 shuttles, 0 invalid objects.
- Files: `core/tools/build_admin_console.py`, `core/apex/ptl-admin/` (generated: pages 61, 71, application salt, admin
  css), `core/assets/css/ptl-admin.css`, `core/assets/dist/ptl-admin.1.8.0.min.css`,
  `core/database/packages/ptl_admin_pkg.pkb`, `docs/change-requests.md`, `docs/work-log.md`.

## 2026-12-12 - Phase A finish (project lead's brief: sync sign-in CSS to all applications, import 1100/1103)
- Rules of the brief: development and deployment only; no test, check, backup or background job. One Claude Code session.
- `core/tools/sync_apps.py --apply --no-validate`: the core-owned parts of starter 1.4.0 (assets 1.8.0, sign-in CSS of
  D-164) written into the 13 DCM sources (`clients/dcm/apex/dcm-*`) and the sample sources demo-fin and demo-inv (18 core
  paths each; 1.7.0 static files replaced by 1.8.0). The sample applications 1138/1139 were not imported.
- Imports with `tools/apex_import.sh` (SQLcl 26.3.2), one by one: 1110, 1111, 1112, 1113, 1114, 1115, 1116, 1117, 1118,
  1119, 1120, 1121, 1122, 1100, 1103 - all "Import successful". 1117 failed once before importing ("could not read the alias
  of 1117", the database lookup of the alias; the intermittent DNS failure of the host), imported on the one retry; 1119
  needed one retry after ORA-17868. Dictionary: 0 invalid objects; starter and the 13 DCM applications at 1.4.0; all 17
  installed applications carry `ptl-login.1.8.0.min.css`; no 1.7.0 static file left; 1138/1139 not installed.
- Check C-07 expectations: new `core/database/upgrade/c07_expected.txt` lists the two intended client changes of 0013 (one
  `PTL_BRAND_ASSET` row removed, one `PTL_CONFIG_PARAM` row changed, D-164); `core/tools/c07.py` (`load_expected`, compare
  allows up to the listed number of removed / changed rows and still fails on more) and `core/tools/upgrade_core.py` (reads it
  for the pending scripts). The runner was not run again (DEV has 0013 applied); the file matters where 0013 is still pending
  (a client upgrade, the upgrade proof). `core/database/upgrade/README.md` explains the file.
- `docs/phases/module-v1/README.md`: Phase A section (CR-04, CR-05, finish).
- Files: `clients/dcm/apex/*/` (synced core parts), `samples/demo/apex/demo-fin/`, `samples/demo/apex/demo-inv/` (synced
  core parts), `core/database/upgrade/c07_expected.txt`, `core/database/upgrade/README.md`, `core/tools/c07.py`,
  `core/tools/upgrade_core.py`, `docs/phases/module-v1/README.md`, `docs/work-log.md`.

## 2026-12-12 - Phase C: App Admin / App User access (D-166, CR-06)

- Upgrade `0014_app_user_access.sql` (core 1.7.0): table `ptl_app_user` (class K) with sequence, audit trigger,
  unique key, foreign keys and index; registered in `ptl_table_owner.csv`. Applied on DEV with `upgrade_core.sh`
  (client data of 22 K/L tables unchanged, 0 invalid objects).
- New package `ptl_access_pkg` (the one access check: role access UNION direct access; write API with scope check,
  last-App-Admin protection and change log; empty hook `sync_app_users`). `ptl_portal_pkg.has_app_access`, `is_admin`
  and `get_user_apps_json` delegate to it; `ptl_admin_pkg.is_console_user` opens the console for App Admins while
  `assert_admin` stays Module Admin only; `ptl_portal_ui_pkg` shows the Admin Console tile to every console user.
- Views: `ptl_admin_user_v` (application count, direct lists, role applications), `ptl_admin_app_v` (users, App
  Admins), new `ptl_admin_app_user_v`. Manifest updated.
- Admin Console (generator `build_admin_console.py`): schemes PTL Module Admin and PTL App Admin; pages 73 User app
  access, 75 Users of my app, 76 App user; Users report column Applications and link App access; Applications report
  columns Users and App Admins; Roles renamed Roles (legacy) with a note; group My applications; Change log filtered
  for App Admins; dashboard shows "My applications" to an App Admin. Imported 1102 and 1101.
- C-06 allowlist: two reviewed false positives of 0014. Business applications, 1100 and 1103 not re-imported: the
  shared page check calls `ptl_portal_pkg.has_app_access` whose signature did not change.
- No tests run (project lead's rule for Phase C). Files: core/database/upgrade/0014_app_user_access.sql,
  core/database/packages/ptl_access_pkg.pks/.pkb, ptl_portal_pkg.pkb, ptl_portal_ui_pkg.pkb, ptl_admin_pkg.pkb,
  core/database/ddl/views/ptl_admin_user_v.sql, ptl_admin_app_v.sql, ptl_admin_app_user_v.sql, core/database/VERSION,
  core/database/baseline/manifest.txt, core/database/ptl_table_owner.csv, core/tools/build_admin_console.py,
  core/tools/c06_allowlist.txt, core/apex/ptl-admin/*, docs.

## 2026-12-12 - Fix C-1: User app access and Users of my app load without page reload

- Cause: page 73 used a form region; its items (the Popup LOV as primary key, status, lists) are kept per request
  only (APEX default for form-region items), so the submit and redirect after picking a user dropped the user and
  the form loaded an empty row.
- Page 73 rebuilt without a form region: Popup LOV (required, "Full name - e-mail (status)", returns the user name,
  the business key; CLAUDE.md rule 2 keeps surrogate ids out of the page and the URL); the Ajax callback
  LOAD_USER_ACCESS (`ptl_access_pkg.get_user_access_json`) fills status, both Comboboxes and the role chips; the
  access region is shown once a user is chosen (hint before); changing user with unsaved changes asks in an in-page
  dialog; Save keeps `set_user_apps` and reloads the same user. The Users report link loads the user at once.
- Page 75: the e-mail lookup is the Ajax callback FIND_USER (`ptl_access_pkg.find_user_json`), no page reload.
- New static file `core/assets/js/ptl-access.js` (dist `ptl-access.1.8.0.min.js`, a new name so no stale cache),
  linked by pages 73 and 75 only; build-assets.sh and the generator updated. Imported 1102; 0 invalid objects.
- No tests run (project lead's rule). Files: core/database/packages/ptl_access_pkg.pks/.pkb, core/assets/js/ptl-access.js,
  core/assets/dist/ptl-access.1.8.0.min.js, core/tools/build_admin_console.py, core/tools/build-assets.sh,
  core/apex/ptl-admin/*, docs/work-log.md.

## 2026-12-12 - Fix C-2: User app access page error, dashboard core version

- Error YNNRQ9RZ (ptl_error_log id 112, DEMO_ADMIN, page 73, rendering item P73_USER_APPS): APEX "Manual Entries
  Item needs to be set if the provided LOV has a display value configured". A multi-select Combobox whose list has a
  display column must name a Manual Entries Item; the same error hit pages 61 and 71 (ids 107, 108, CR-05 helper).
- Fix in the generator helper `multi_combobox` (pages 61, 71, 73): a hidden item `<item>_MANUAL` as Manual Entries
  Item and a validation that refuses typed text not in the list (displayExtraValues is not a Combobox property in
  APEXlang). Pages 75, 76, the Ajax callbacks, ptl_access_pkg and ptl-access.js reviewed: no error of this kind.
- Dashboard "Core version": `ptl_admin_summary_v` reads the module version of the last numbered upgrade script
  applied (class code rows are recorded with the baseline 1.0.0). Shows 1.7.0.
- Errors of the last 7 days: 13 x ERR-1002 on the PTL-PORTAL sign-in page (2026-12-10, unknown request items X02,
  X03, X04, FOO, P_X01, X1, V sent by APEX_PUBLIC_ROUTER: old probe/test noise, unchanged); 2 x pages 61/71 and
  4 x page 73 (fixed here).
- Imported 1102; 0 invalid objects. No tests run (project lead's rule). Files: core/tools/build_admin_console.py,
  core/apex/ptl-admin/*, core/database/ddl/views/ptl_admin_summary_v.sql, docs/work-log.md.

## 2026-12-12 - UI fix 1: professional layout for access pages

- Admin Console assets now carry their own version `core/assets/ADMIN_VERSION` = 1.9.0 (`ptl-admin.1.9.0.min.css/js`,
  `ptl-access.1.9.0.min.js`; the 1.8.0 copies removed); the other core assets stay on 1.8.0. New `docs/ui-standard.md`.
- All Admin Console pages: the hero has an icon (no empty coloured square) and a subtitle where useful.
- Page 73 User app access: narrow centred page (max about 1100 px). Card "User": full-width Popup LOV
  ("Full name - e-mail"; the status is added as text only when the user is not Active, a native Popup LOV cannot
  render a badge), then a summary row (initials avatar, full name, user name, e-mail, status badge, "N applications")
  and a warning note for an inactive or locked user. Card "Application access": sections "As App User" and
  "As App Admin" with a count badge and Select all / Clear, full-width Comboboxes with one-line options (tooltip) and
  chips that shorten with an ellipsis; help "An app in both lists makes the user App Admin of it."; "Through roles
  (read only)" collapsible with count, sorted neutral chips with a lock icon and "Change these in Roles (legacy)".
  Footer bar: Cancel (restores the last saved values) left, "Save access" right, disabled until something changed,
  with an "Unsaved changes" label. `ptl_access_pkg.get_user_access_json` returns the summary fields (full name,
  e-mail, status code, application count, all active applications).
- Page 75 Users of my app: cards Application / Users of the application / Add user; the report shows level and status
  as badges (`ptl_admin_app_user_v.status_code` added); Generate password left, Add user right.
- Page 76 dialog: stretched inputs; the role note is a `ptl-note` box.
- Pages 61 and 71: the multi-select Comboboxes take the full width with neat wrapping chips and one-line options.
- Database: `ptl_access_pkg.pkb` and the view `ptl_admin_app_user_v` applied with upgrade_core (2 rows in
  ptl_install_version); 1102 imported; 0 invalid objects.
- Visual self-review only (project lead's rule: no tests): screenshots at 1440 px and 390 px in
  `~/ptl-screenshots/ui-fix-1/` (temporary user ZZUI_1 removed afterwards; row counts unchanged apart from the two
  install records). Files: core/assets/ADMIN_VERSION, core/assets/css/ptl-admin.css, core/assets/js/ptl-admin.js,
  core/assets/js/ptl-access.js, core/assets/dist/*, core/tools/build-assets.sh, core/tools/build_admin_console.py,
  core/apex/ptl-admin/*, core/database/packages/ptl_access_pkg.pkb, core/database/ddl/views/ptl_admin_app_user_v.sql,
  docs/ui-standard.md, docs/work-log.md.

## 2026-12-12 - Phase D: theme preview + Apply, APEX styles, custom themes, app default theme

- Upgrade 0015 (`0015_theme_levels_custom.sql`, core 1.8.0), applied on DEV with upgrade_core (PASS, client data of 22 K/L
  tables unchanged, 0 invalid objects): `ptl_user_theme_pref.apex_style_code` and `.custom_theme_code`; new tables
  `ptl_user_custom_theme` (K, D-168) and `ptl_app_theme` (K, D-169) with audit triggers; parameters
  `THEME_USER_CHOICE_ALLOWED` (Y) and `THEME_CUSTOM_MAX` (10), inserted only when missing. C-06 allow-list: the known
  false positives of the comment and trigger lines (as for 0014).
- `ptl_theme_pkg`: `resolve_choice` (user's own when allowed > application default > portal default; source PTL, APEX
  or CUSTOM), `get_theme_css` per application, `save_choice` / `serve_save_choice`, `apply_session_style`
  (`apex_theme.set_session_style`, D-167), custom themes (`custom_preview_json`, `save_custom_theme`,
  `delete_custom_theme`, `serve_custom`, hook `custom_theme_tokens_json`), application default (`set_app_theme`,
  `get_app_theme_value`, `get_app_mode`, `get_app_choice_allowed`). Old signatures kept (`resolve`, `save_preference`,
  `serve_save`). Manifest: the theme body now installs after `ptl_access_pkg`. New view `ptl_admin_theme_choice_v`.
- D0 (D-166 addendum): `ptl_access_pkg.apps_left_without_admin_json`; page 73 asks it (Ajax CHECK_NO_ADMIN) before
  saving and warns "After saving, these applications will have no App Admin: ..." with Save anyway / Cancel.
- Theme drawer (`ptl-theme-switcher.js/.css`, rewritten): tabs TIPL themes (with design profile and colour strip),
  APEX styles (from the dictionary), My themes (list, Edit, Delete, New theme builder with colour pickers and hex fields,
  live preview, contrast check of Light and Dark); mode Light / Dark / System (an APEX style fixes it); a card only
  previews, Apply saves, Cancel / Esc / close restore; current theme marked; tabs with arrow keys; full screen on a phone.
  `ptl-theme-boot.js` sets `data-ptl-src="apex"`; every colour rule of `ptl-ut.css` is off for an APEX style and the
  `--ptl-*` names come from the Universal Theme variables.
- Application processes: PTL_THEME_SAVE calls `serve_save_choice` (x03 = source); new PTL_THEME_CUSTOM (Ajax) and
  PTL_THEME_STYLE (Before Header) in the master, subscribed by the portal and the starter.
- Admin Console: new page 77 App settings (APP-SETTINGS, group My applications; App Admin or Module Admin): default
  theme (TIPL theme or APEX style), default mode, switch "Users can choose their own theme in this app".
- Static files: core assets 1.9.0 (`core/assets/VERSION`), console assets 1.10.0 (`ADMIN_VERSION`); the old files were
  removed. Imported 1100, 1103, 1101, 1102; the 13 DCM applications synced from the starter (`sync_apps.py --apply`) and
  imported (all OK at the first attempt). The demo applications' sources were brought to 1.9.0, not imported.
- Visual self-review only (no tests, project lead's rule): screenshots at 1440 px and 390 px in
  `~/ptl-screenshots/phase-d/`; temporary users ZZPD_1 / ZZPD_2 and their rows removed afterwards (row counts compared:
  no difference). Decisions D-167, D-168, D-169 (ACCEPTED), D-166 addendum, CR-07.
- Files: core/database/upgrade/0015_theme_levels_custom.sql, core/database/packages/ptl_theme_pkg.pks/.pkb,
  ptl_access_pkg.pks/.pkb, core/database/ddl/views/ptl_admin_theme_choice_v.sql, core/database/VERSION,
  core/database/baseline/manifest.txt, core/database/ptl_table_owner.csv, core/tools/c06_allowlist.txt,
  core/assets/{VERSION,ADMIN_VERSION}, core/assets/css/{ptl-theme-switcher,ptl-ut}.css,
  core/assets/js/{ptl-theme-switcher,ptl-theme-boot,ptl-access}.js, core/assets/dist/*, core/tools/build_admin_console.py,
  core/apex/ptl-{master,portal,starter,admin}/*, clients/dcm/apex/*/ (core-owned parts), samples/demo/apex/*/ (file
  names), docs/decision-log.md, docs/change-requests.md, docs/ui-standard.md, docs/work-log.md.

## 2026-12-14 - Phase 4 (B1): application registration, status model, planned schema names

- Development only (project lead's rule: no tests, demo check, suite R, upgrade proof, Lighthouse or lint runs).
- Upgrade 0016 (core 1.9.0) applied on DEV with `upgrade_core.sh`: 10 scripts OK, 0 invalid objects, client data unchanged except the
  declared APP_ID_RANGE row. Status model D-170 (virtual `status_code` over `lifecycle_code` and `is_active`, so no existing row was
  updated: 13 DCM applications LIVE, 30 inactive rows DISABLED), schema and App ID planning D-171, linking an existing APEX application D-172.
- New package `ptl_registry_pkg`; changed `ptl_access_pkg` (status in `has_app_access`, set-up application first in
  `admin_app_or_default`), `ptl_portal_pkg` (status in the applications JSON), `ptl_portal_ui_pkg` (In setup badge, set-up banner, only
  live applications counted), `ptl_shell_ui_pkg` (switcher badge), views `ptl_user_app_v`, `ptl_admin_app_v`.
- Admin Console: new page 32 Register application; pages 30 and 31 reworked (CR-08); the e-mail lookup of `ptl-access.js` shared by
  pages 75 and 32; display items filled by the script are not sent on submit (fixes a session state protection error, also P75_FOUND).
- Assets: core 1.10.0, console 1.12.0, old files removed. Imported 1100, 1103, 1101, 1102 and the 13 DCM applications after
  `sync_apps.py --apply` (all OK at the first attempt); demo application sources brought to 1.10.0, not imported.
- Visual self-review only: screenshots at 1440 px and 390 px in `~/ptl-screenshots/phase-4/` (fixed: the tile badge squeezed the name,
  an empty button bar, the status buttons on the phone). Temporary users ZZP4_1 / ZZP4_2 and the registered ZZP4_FLEET application removed;
  row counts compared: no difference.
- Files: core/database/upgrade/0016_app_registration_status.sql, core/database/packages/ptl_registry_pkg.pks/.pkb,
  ptl_access_pkg.pks/.pkb, ptl_portal_pkg.pkb, ptl_portal_ui_pkg.pkb, ptl_shell_ui_pkg.pkb, core/database/ddl/views/ptl_user_app_v.sql,
  ptl_admin_app_v.sql, core/database/VERSION, core/database/baseline/manifest.txt, core/tools/c06_allowlist.txt,
  core/tools/build_admin_console.py, core/assets/{VERSION,ADMIN_VERSION}, core/assets/css/{portal,ptl-shell,ptl-admin}.css,
  core/assets/js/ptl-access.js, core/assets/dist/*, core/apex/ptl-{master,portal,starter,admin}/*, clients/dcm/apex/*/ (core-owned parts),
  samples/demo/apex/*/ (file names), docs/decision-log.md, docs/change-requests.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 1: one-time ADMIN setup scripts (written, not run)

- Files only, by the project lead's rule: nothing was run, no ADMIN connection, no database change, no tests, no imports.
- New folder `core/database/admin_setup/` for the DB administrator: `README.md` (plain English: what the scripts do and never
  do, order precheck -> setup -> send output, how to run in Database Actions > SQL with Run Script, undo), `precheck.sql`
  (read only; ends with PRECHECK RESULT OK / MISSING with what to do), `setup.sql` (robot user PTL_PROVISIONER with no
  password, direct grants, log tables, package PTL_PROVISION, EXECUTE for the portal schema only, self-test with
  ERP_ZZ_SETUP_TEST, ends with SETUP OK; idempotent, stops at the first error), `uninstall.sql` (refuses while a schema
  made by the robot exists; ends with UNINSTALL OK).
- Decision D-173 (PROPOSED): robot design and the APEX add_schema way (one-off scheduler job owned by the robot, which runs
  with its default role APEX_ADMINISTRATOR_ROLE).
- `core/tools/core_clean_allowlist.txt`: the `WKSP_` installation value is allowed in `core/database/admin_setup/*`.
- Files: core/database/admin_setup/{README.md,precheck.sql,setup.sql,uninstall.sql}, core/tools/core_clean_allowlist.txt,
  docs/decision-log.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 1 fix: robot package compiles with direct grants only

- Files only: nothing was run, no ADMIN connection, no database change, no tests, no imports.
- Cause (first ADMIN run on DEV: steps 1-3 done, package body PTL_PROVISION invalid, ORA-24344): the body read DBA_ views
  statically (ORA-00942: user_exists DBA_USERS; create_synonyms DBA_OBJECTS and DBA_SYNONYMS; drop_app_schema DBA_OBJECTS,
  DBA_INDEXES, DBA_LOBS, DBA_SYNONYMS; schema_info DBA_PROXIES, DBA_OBJECTS, DBA_TS_QUOTAS) - roles and, on this database,
  SELECT ANY DICTIONARY do not make them visible to definer-rights code at compile time - and used SQL `json_object` with
  PL/SQL values and FORMAT JSON (ORA-40654).
- `setup.sql`: body without static DBA_/APEX references (ALL_USERS; `dict_value` = dynamic SQL in the session, fallback
  in a one-off scheduler job; APEX calls only in jobs; `json_object_t` in schema_info); step 2 also grants the optional
  SELECT_CATALOG_ROLE (warning only when refused); step 4 compiles through `compile_unit`, which prints the dba_errors
  lines (type, line, position, text) on ORA-24344 before stopping; re-runnable on the half-finished state.
- `precheck.sql`: read-only checks for SELECT_CATALOG_ROLE and the state of an earlier run (package status, compile error
  count, roles of the robot). `README.md`: "Running it again" and "Direct grants, dictionary and APEX". D-173 text updated.
- The DB administrator runs `setup.sql` again; nothing has to be done before.
- Files: core/database/admin_setup/{README.md,precheck.sql,setup.sql}, docs/decision-log.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 1 fix 2: robot DDL on new schemas needs only direct grants; step-level log; no hard-coded app id

- Second ADMIN run: setup steps 1-5 OK; self-test failed at `table APP_USERS` with ORA-01031; the robot dropped the
  partly created schema again (no ERP_ZZ user left).
- Cause: CREATE TABLE ... PRIMARY KEY in another schema also creates the primary key index there, which needs CREATE ANY
  INDEX; the robot had only CREATE ANY TABLE. Reviewed every statement on a new schema (create user, developer grants,
  proxy, both tables, object grants, APEX job, synonyms, drop): only that privilege was missing.
- `core/database/admin_setup/setup.sql`: step 2 grants CREATE ANY INDEX; the tables stay plain (columns, primary key,
  check constraints); new `run_step` logs every statement on its own in ptl_provision_log (step, OK or error, SQL text
  up to 1000 characters) and the action's error names the failing SQL; workspace jobs are logged the same way;
  create_synonyms checks an existing synonym first instead of catching ORA-00955; the self-test removes a leftover
  ERP_ZZ_SETUP_TEST through the package and prints the robot's log lines of the test. `precheck.sql` checks CREATE ANY
  INDEX; `README.md` has a statement/privilege table and the updated "Running it again". D-173 updated.
- Point 6 (C-09): `ptl_registry_pkg.pkb` error text without a number; `install_core.sql` sets APP_ID_RANGE from
  app_id_base while it holds the default-base range; DCM's range in `clients/dcm/data/ptl_config_param_dcm_data.sql`
  (insert when missing, not run: DEV already holds it); 0016 (applied, immutable) allowlisted for that line. D-174.
  `upgrade_core.sh` applied only packages/ptl_registry_pkg.pkb as WKSP_TIPLERP: 0 invalid objects, client data
  unchanged. C-09 clean. No APEX import (no application changed). Nothing was run as ADMIN; no tests.
- Files: core/database/admin_setup/{README.md,precheck.sql,setup.sql}, core/database/packages/ptl_registry_pkg.pkb,
  core/database/install/install_core.sql, core/tools/core_clean_allowlist.txt,
  clients/dcm/data/ptl_config_param_dcm_data.sql, docs/decision-log.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 1 fix 3: separate self-test, honest result

- Files only: nothing was run, no ADMIN connection, no database change, no tests.
- Third ADMIN run: steps 1-5 done; the self-test block did not compile (PLS-00313 'P' not declared): its helper
  `print_log` called `p`, which was declared after it. The result section still said SETUP OK, because it trusted a
  state flag set at the start of the step block.
- New `core/database/admin_setup/selftest.sql`, runnable on its own as ADMIN (Run Script): removes a leftover
  ERP_ZZ_SETUP_TEST through the package, creates it through create_app_schema, checks no password, quota, the 10
  developer privileges, proxy, APEX workspace, tables and grants, schema_info, drops it through drop_app_schema and checks
  it is gone and out of the workspace, prints the robot log lines of the run; last line exactly `SELF-TEST OK` or
  `SELF-TEST FAILED at <step>: <error> / SQL: <statement>` (a block that did not run gives FAILED too). Every helper is
  declared before use; the package is called only dynamically; log lines are capped at 4000 characters.
- `setup.sql`: the self-test block is removed; a first block resets the state, only the end of step 5 sets STEPS_OK,
  and the result prints `SETUP OK (steps 1-5)` + `Robot not proven yet - run selftest.sql`, else `SETUP NOT OK (...)`.
- Review of precheck.sql, setup.sql (steps 1-5, package source) and uninstall.sql for the same kind of mistake: no
  other undeclared name, scope, END or quoting error found; the one more fix is the 4000-character cap of the log lines.
- README: script order precheck -> setup -> selftest; D-173 sentence on the self-test updated.
- Files: core/database/admin_setup/{README.md,setup.sql,selftest.sql}, docs/decision-log.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 2a: dynamic environment configuration

- Inventory of hard-coded environment values: `docs/status/2026-12-14-hardcoded-values.md` (untracked status folder).
- New core table `ptl_env_config` and package `ptl_env_pkg` (detect, get, get_number, get_range_part,
  load_robot_config, refresh_all, apply_app_id_base, set_value, redetect, render_robot_status), view
  `ptl_admin_env_v`; upgrade `0017_env_config.sql` (core 1.10.0) creates the table, inserts the defaults
  APP_SCHEMA_PREFIX and APP_SCHEMA_QUOTA_MB and moves APP_ID_RANGE from `ptl_config_param` (D-176).
- `ptl_registry_pkg` reads the schema prefix and the App ID range only through `ptl_env_pkg`; `install_core.sql` and
  the upgrade runner (`upgrade_core.py`, `refresh_env`) run `ptl_env_pkg.refresh_all` at the end; the DCM range is an
  update of the DEFAULT row in client data.
- Admin Console generator: pages 82 Environment settings and 83 Environment value, nav entry in System.
- Robot scripts: `PTL_ROBOT_CONFIG`, detection with override block, limits read at call time, `get_config`;
  new `upgrade_robot_001.sql`; precheck, selftest, uninstall and README without database-specific names; README
  sections "Installing on a new Oracle Cloud database" and "Environment keys". None of them was run.
- C-06 allowlist: three entries for 0017 approved by the project lead (comment-on-column and trigger false positives,
  the reviewed delete of the moved APP_ID_RANGE row). APP_ID_RANGE lives only in `ptl_env_config`.
- Applied with the upgrade runner (core 1.10.0): 0017 and the code OK; C-07: 1 expected removal in PTL_CONFIG_PARAM,
  every other client table unchanged. The first run stopped after the C-07 check because the robot's error text
  (the installed robot has no `get_config` yet: ROBOT_STATUS = ERROR until `upgrade_robot_001.sql` runs) was read as a
  database error; `refresh_env` now reports an error of `refresh_all` on its ENV line and fails only on an error of
  its own block. 18 keys detected; 0 invalid objects.
- Imported 1102 with `tools/apex_import.sh` (SQLcl 26.3.2 of VS Code through PTL_SQLCL). Visual self-review only:
  screenshots at 1440 px and 390 px in `~/ptl-screenshots/phase-7/` (fixed: the Re-detect button left the screen on the
  phone, now in the card header; the Changed by column was cut off, removed from the list). Temporary user ZZP7_1
  removed; row counts compared: no difference. No test, no admin_setup script run, PTL_PROVISION not called.
- Files: core/database/{upgrade/0017_env_config.sql,packages/ptl_env_pkg.pks,packages/ptl_env_pkg.pkb,
  ddl/views/ptl_admin_env_v.sql,packages/ptl_registry_pkg.pk[sb],install/install_core.sql,baseline/manifest.txt,
  ptl_table_owner.csv,upgrade/c07_expected.txt,VERSION,admin_setup/*}, core/tools/{upgrade_core.py,
  build_admin_console.py,c06_allowlist.txt}, core/apex/ptl-admin/*, clients/dcm/data/ptl_config_param_dcm_data.sql,
  docs/decision-log.md, docs/work-log.md.

## 2026-12-14 - Phase 7 step 2b: registration creates the schema and installs the app

- D-173 ACCEPTED (robot upgraded and proven on DEV by the project lead). New D-175 (provisioning flow, undo, removal).
- Upgrade `0018_app_provisioning.sql` (core 1.11.0): new core list table `ptl_app_schema_object` (class R; 12 packages
  EXECUTE + view `ptl_app_menu_list_v` SELECT, inserted when missing) with the audit trigger
  `ptl_app_schema_object_biu` (code file).
- New package `ptl_app_install_pkg`: robot calls (create/drop schema, synonyms, schema_info) found through
  `ptl_env_pkg`, grants and revokes from the list table, starter export + `apex_application_install` with the
  new_app.py post-install edits, APP_USERS sync, APP_SETTINGS.
- `ptl_registry_pkg`: `provision_app` (pre-checks, steps 1-6 each saved, undo in reverse order, FAILED with step and
  error), `remove_app`, `can_remove`, `render_schema_card`, `render_register_progress`, `render_remove_summary`;
  Retry also from REGISTERED. `ptl_access_pkg`: every direct access change syncs APP_USERS; `sync_app_users` real.
- `ptl_shell_pkg.get_home_url`; `ptl_app_menu_list_v` uses it (the view may now be granted; ORA-01720).
- `ptl_env_pkg`: constants for ROBOT_ALLOWED_WORKSPACE and ROBOT_PROXY_GRANTEE.
- Admin Console (assets 1.13.0): page 32 Create automatically really runs (progress panel while the request runs,
  then page 31); page 31 Schema card with live schema_info and the connect hint, Retry for FAILED and REGISTERED,
  Remove application; new modal page 34 Remove application (typed name); page 82 pencil only on editable rows (eye
  otherwise), Detected on one line, long values wrap, robot note stacked on the phone.
- Applied with the upgrade runner (0018 and the code OK; C-07: the 22 client tables unchanged; the runner's
  `refresh_all` read the robot's `get_config`, read only); 0 invalid objects. Imported 1102 with `tools/apex_import.sh`
  (SQLcl 26.3.2 of VS Code). Visual self-review only: pages 82, 31, 32 at 1440 px and 390 px in
  `~/ptl-screenshots/phase-7/`; temporary user ZZP7_1 removed; row counts compared: no difference.
- Not done (brief): no test, no registration, no call of PTL_PROVISION; page 34 not screenshotted (no removable
  application exists). The first real registration ("ZZ Test") is done by the project lead in the browser.
- Files: core/database/{upgrade/0018_app_provisioning.sql,ddl/triggers/ptl_app_schema_object_biu.sql,
  ddl/views/ptl_app_menu_list_v.sql,packages/ptl_app_install_pkg.pk[sb],packages/ptl_registry_pkg.pk[sb],
  packages/ptl_access_pkg.pk[sb],packages/ptl_shell_pkg.pk[sb],packages/ptl_env_pkg.pks,baseline/manifest.txt,
  ptl_table_owner.csv,VERSION,admin_setup/README.md}, core/assets/{ADMIN_VERSION,css/ptl-admin.css,js/ptl-admin.js,
  dist/*}, core/tools/build_admin_console.py, core/apex/ptl-admin/*, docs/{decision-log.md,work-log.md,
  change-requests.md}.

## 2026-12-14 - Phase 7 fix 2b-1: install step and undo

- Diagnosis (read only) of the first registration "ZZ Test" (FAILED at step 4, reference CJF137N6): the real error was
  "Workspace <id> has no privileges to parse as schema ERP_ZZ_TEST" from `apex_application_install.install` (APEX
  internal assert IS_WORKSPACE_SCHEMA), in the page request, seconds after the robot had added the schema to the
  workspace in its own job session; APEX put it on the page's error stack, so the page showed a generic error too.
  The undo's revoke failed with ORA-04021 (lock timeout on a portal package in use). State left: `ptl_app` ZZ_TEST
  FAILED with App ID 1123 reserved; no user ERP_ZZ_TEST, no APEX application 1123 / ZZ-TEST, no grants or synonyms
  left; the drop removed the grants.
- `ptl_registry_pkg`: the run moves to two scheduler jobs (`PTL_PROV_<code>_1` steps 2-3, `PTL_PROV_<code>_2` steps
  4-6, `run_provision`, only inside its own job); `provision_app` checks, sets PROVISIONING and starts part 1, never
  raises for a step; new `undo_run` (APEX application, schema drop with its grants, revoke only while the schema is
  still there, every part reported), `save_failure`, `provision_running`, `render_poll_marker`; Remove application
  drops without a separate revoke and also removes a PROVISIONING row whose run stopped.
- `ptl_app_install_pkg`: `revoke_objects` is a function that never raises for one object; `install_app` sets the
  workspace itself; new `in_workspace` (diagnostic in a failed step 4 message).
- `ptl_env_pkg`: the INSTANCE_URL message names the detected address instead of an `https://` literal (C-09).
- Admin Console (assets 1.13.1): pages 30 and 31 reload every 5 seconds while a run is going on; page 32 progress
  panel only after a real submit, hidden again (values kept) when errors come back; texts for the background run.
- Applied with the upgrade runner (5 code files OK; client data of 22 K/L tables unchanged; the runner's refresh read
  the robot's `get_config`); 0 invalid objects. Imported 1102 with `tools/apex_import.sh`. No test, no registration,
  no call of PTL_PROVISION, no static check, no screenshot (nothing new is visible without a run).
- Files: core/database/packages/{ptl_registry_pkg,ptl_app_install_pkg}.pk[sb], ptl_env_pkg.pkb,
  core/database/admin_setup/README.md, core/assets/{ADMIN_VERSION,js/ptl-admin.js,dist/*},
  core/tools/build_admin_console.py, core/apex/ptl-admin/*, docs/{decision-log.md,work-log.md}.

## 2026-12-14 - Phase 7 fix 2b-2: workspace context in the provisioning job

- Diagnosis (read only) of the Retry of "ZZ Test": job PTL_PROV_ZZ_TEST_1 and _2 both ended SUCCEEDED (the run
  catches its error); ptl_error_log 118/119: "ORA-20987: APEX - Invalid workspace ID." raised by
  `apex_application_install.set_workspace` (WWV_FLOW_APPLICATION_INSTALL line 104 -> 95, ptl_app_install_pkg line
  321), after `apex_util.set_workspace` and `apex_export.get_application` had passed. The job steps' change log rows
  and the error log show ORDS_PLSQL_GATEWAY as user: the job runs with the web gateway user as session user, no
  workspace schema, and without an APEX session. APEX listed ERP_ZZ_TEST in the workspace (fix 2b-1 worked); the
  undo dropped the schema cleanly. State: ZZ_TEST FAILED, no user ERP_ZZ_TEST, no application 1123, no job left.
- `ptl_app_install_pkg`: `open_apex_session` (apex_session.create_session on the Admin Console page HOME for the
  Module Admin who started the run, workspace checked against WORKSPACE_ID), `close_apex_session`,
  `workspace_context`; `install_app` and `remove_app` check the workspace first (no `apex_util.set_workspace`).
- `ptl_registry_pkg`: `run_provision` gets `p_requested_by` (third job argument), opens the APEX session before any
  apex_* call, closes it after the run and after the undo; a FAILED message ends with the job's context; new
  `app_exists` and `render_app_not_found`.
- Admin Console: page 31 branch "Stay on the application" passes P31_APP_CODE (Retry setup opened an empty page);
  "Application not found" region instead of an empty form. The other way into page 31 (Register, the list link)
  already passes the code.
- Applied with the upgrade runner (4 code files; client data unchanged; refresh read the robot's `get_config`);
  0 invalid objects; imported 1102. No test, no Retry, no registration, no static check of any kind.
- Files: core/database/packages/{ptl_app_install_pkg,ptl_registry_pkg}.pk[sb], core/tools/build_admin_console.py,
  core/apex/ptl-admin/{application.apx,pages/p00031-application.apx}, docs/{decision-log.md,work-log.md}.

## 2026-12-14 - Phase 7 fix 2b-3: install job runs as the portal schema

- Diagnosis (read only), reference 4B7E3KRK: ptl_error_log 120/121 (APEX error handling of the job's APEX session):
  "An API call has been prohibited" (debug id 140002) from `WWV_FLOW_IMP.CHECK_API_USE_ALLOWED`, called by
  `WWV_FLOW_IMP_SHARED.CREATE_PLUGIN_SETTING` / `CREATE_NATIVE_PLUGIN_SETTINGS` / `WWV_IMP_WORKSPACE.CREATE_FLOW`
  while `apex_application_install.install` ran the starter export, inside the APEX session of 1102 that fix 2b-2 had
  opened (1102 may not modify other applications). The "database session user ORDS_PLSQL_GATEWAY" of the message was
  read inside the job (the context is computed in the job's exception handler); the jobs were created from the page
  request, whose database user is ORDS_PLSQL_GATEWAY.
- New code file `core/database/ddl/jobs/ptl_provision_jobs.sql` (manifest after the registry body): the jobs
  PTL_PROV_PART_1, PTL_PROV_PART_2 and PTL_PROV_REMOVE, made by the portal schema (creator and owner WKSP_TIPLERP),
  disabled, three arguments; made again when another user made them.
- `ptl_app_install_pkg`: `set_workspace_context` (no APEX session, session user must be PORTAL_SCHEMA,
  `apex_util.set_workspace`, checked against WORKSPACE_ID) replaces the APEX session of 2b-2; `workspace_context`
  also names the current user and schema.
- `ptl_registry_pkg`: `start_part` sets the arguments of the permanent job and runs it (`run_job`, fallback `enable`);
  only one run per part at a time; `provision_running` from the running jobs and their first argument, or a step
  less than a minute ago; part R removes the APEX application for `remove_app`, which waits for it; Archive refused
  while PROVISIONING.
- Admin Console: page 31 shows no Archive while PROVISIONING (the other actions were already hidden); Remove
  application only for a run that stopped.
- Applied with the upgrade runner (5 + 1 scripts; client data unchanged; refresh read the robot's `get_config`);
  0 invalid objects; imported 1102; no job running, the three jobs disabled between runs. No test, no Retry, no
  registration, no static check.
- Files: core/database/{ddl/jobs/ptl_provision_jobs.sql,baseline/manifest.txt,admin_setup/README.md},
  core/database/packages/{ptl_app_install_pkg,ptl_registry_pkg}.pk[sb], core/tools/build_admin_console.py,
  core/apex/ptl-admin/{application.apx,pages/p00031-application.apx}, docs/{decision-log.md,work-log.md}.

## 2026-12-14 - Phase 6: health check and applications only through registration (D-177)

- Inventory of every insert into `ptl_app`: `ptl_registry_pkg.register_app` (kept), `ptl_admin_pkg.save_app` create
  branch (now refused), `ptl_loader_pkg.apply_lists` merge (now update, or `add_repo_app`), `core/tools/new_app.py`
  `register()` (now `add_repo_app`), `samples/demo/data/ptl_app_data.sql` (now 30 `add_repo_app` calls), the tests
  (`module_v1_admin_tests.sql` AC-07 with new AC-07a, `module_v2_menu_tests.sql`, `module_v2_hook_tests.sql`,
  `module_v2b_brand_tests.sql`, `tools/test/shoot_premium.js`, `tools/test/check_theme_coverage.js`, the JS cleanups
  also remove the change log row), `core/tools/restore_client_data.py` (trigger off during its merge), the historical
  `clients/dcm/migration/migrate_dcm_to_ptl.sql` (left, never run again). `ptl_app_icon_dcm_data.sql` only updates.
- `ptl_registry_pkg`: `insert_allowed`, `add_repo_app`, `made_by_portal`, `schema_step_text`; new trigger
  `ptl_app_entry_bi` (ORA-20706). Manifest: loader body after the registry spec.
- Upgrade `0019_health_check.sql` (core 1.12.0): `ptl_health_run`, `ptl_health_finding`, `ptl_health_known` with audit
  triggers; `ptl_health_pkg`, view `ptl_admin_health_v`; table registry updated.
- Admin Console: page 84 Health check, page 89 Mark as known, System nav entry, Dashboard tile; `ptl-admin.css`
  badges and summary (ADMIN_VERSION 1.14.0).
- Applied with the upgrade runner (0019 + code; client data unchanged; 0 invalid objects); imported 1102. No test,
  no check run, no registration, nothing provisioned.
- Files: core/database/{upgrade/0019_health_check.sql,ddl/triggers/ptl_app_entry_bi.sql,ddl/triggers/ptl_health_*_biu.sql,
  ddl/views/ptl_admin_health_v.sql,baseline/manifest.txt,ptl_table_owner.csv,VERSION},
  core/database/packages/{ptl_health_pkg,ptl_registry_pkg,ptl_admin_pkg}.pk[sb], ptl_loader_pkg.pkb,
  core/tools/{build_admin_console.py,new_app.py,restore_client_data.py}, core/assets (css, dist, ADMIN_VERSION),
  core/apex/ptl-admin, samples/demo/data/ptl_app_data.sql, core/database/tests, tools/test, core/docs/admin-guide.md,
  docs/{decision-log.md,change-requests.md,work-log.md}.

## 2026-12-16 - Phase 6 fix 6-1: config values, grouping, known reason (D-178)

- The project lead checked Phase 6 in the browser: all OK.
- Upgrade `0020_tuning_keys.sql` (core 1.12.1): eight editable keys in `ptl_env_config` with description and limits
  (README "Environment keys"); `ptl_env_pkg` has the key constants and the checks; `ptl_registry_pkg`,
  `ptl_health_pkg` and `ptl-access.js` (through a data attribute of page 32) read them instead of constants.
- Page 84: findings grouped by type with the count in the group header (`ptl_admin_health_v.type_group`, primary
  report with a control break), severity order inside a group. Page 89: the stored reason is filled in
  (`ptl_health_pkg.known_reason`). The environment group label is now "New applications and health check".
- Applied with the upgrade runner (client data unchanged but the eight declared rows; 0 invalid objects); imported
  1102 (ADMIN_VERSION 1.14.1). No test, no check, no registration. No screenshots: they need a temporary user.
- Files: core/database/{upgrade/0020_tuning_keys.sql,VERSION,ddl/views/ptl_admin_health_v.sql,
  ddl/views/ptl_admin_env_v.sql,admin_setup/README.md}, core/database/packages/{ptl_env_pkg,ptl_health_pkg,
  ptl_registry_pkg}.pk[sb], core/tools/build_admin_console.py, core/assets, core/apex/ptl-admin,
  core/docs/admin-guide.md, docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 8: desktop app ERP TIPL (D-179)

- New folder `desktop/`: Electron app that opens the portal sign-in, with server settings (profiles and per-user
  address), offline page, menu and shortcuts, downloads, window state; icons made from the master artwork.
- Built: `ERP TIPL-1.0.0.AppImage` and `erp-tipl_1.0.0_amd64.deb` in `desktop/dist/` (not in git).
- **Open: the Windows installer.** It needs Wine on the build computer (`sudo apt install wine wine32:i386`, run by
  the project lead), then `npm run build:win`. The portable Wine bundle of electron-builder 26.18 was tried and does
  not start (its Linux archive has no Windows libraries).
- Open: the PROD address; the company web address for the package data.
- No database or APEX change (one read of `ptl_env_config` for the DEV address). No test, no check; the app was not
  started. No repository tool needed an allowlist entry: the checks read `core/` only; `.gitignore` now keeps
  `desktop/build/` and leaves out `desktop/dist/`.
- Files: desktop/, .gitignore, CLAUDE.md (section 6), docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 8 fix 8-1: company web address

- The placeholder address is replaced by `https://www.tavishinfotech.com/`, kept only in `homepage` of
  `desktop/package.json`; About, the .deb and the Windows uninstall entry read it from there (the publisher from `author`).
- Help > About is now a small built-in page with the address as a link to the default browser (a message box cannot hold
  a link). Version stays 1.0.0.
- The project lead tried the first .deb on Ubuntu: all OK. Wine is installed and the Windows installer builds; it is not
  tried on a Windows PC yet. Still open: the PROD address.
- Both targets built again. No test, no check; the app was not started by the agent.
- Files: desktop/{package.json,electron-builder.yml,README.md}, desktop/src/{main.js,security.js,local-pages.js},
  desktop/src/pages/{about.html,about.js,page.css}, docs/work-log.md.

## 2026-12-16 - Phase 7B: portal-created applications in the repository and in updates (D-180)

- Upgrade `0021_app_source.sql` (core 1.13.0): `ptl_app.source_code`, `last_pulled_on`, `repo_path`. `ptl_registry_pkg`:
  `source_text`, `mark_pulled`, Source on the status card of page 31. `ptl_app_install_pkg`: `developer_change`, `refresh_app`,
  `robot_can_read`, `schema_ddl`. `ptl_health_pkg`: findings APP_NOT_IN_REPO and REPO_COPY_OLDER.
- Tools: new `portal_apps.py` and `pull_app.py`; `sync_apps.py` also updates applications that are only in the database
  (`--portal-only`, `--repo-only`); `tools/apex_import.sh` keeps the parsing schema of an application with its own schema.
- `tools/apex_allowed_ids.txt`: 1110-1199 instead of 1110-1139, the range Register application takes ids from; an import over
  another alias stays refused.
- `core/database/admin_setup/upgrade_robot_002.sql` written, **not run**: the DB administrator runs it once.
- Read only, for the design: exports of 1103 and 1120 were compared with their sources (other block order, other file name of
  page 9998, the parsing schema in deployments/default.json).
- C-06 allowlist: the column comments of 0021 (scanner limitation, as for 0016).
- Applied with the upgrade runner (8 scripts; client data unchanged; 0 invalid objects); imported 1102 (its source did not
  change). No test, no check; the new tools were not run, because no portal-created application exists. No screenshot: page 31
  would need a signed-in user.
- Files: core/database/{upgrade/0021_app_source.sql,VERSION,ddl/views/ptl_admin_app_v.sql,admin_setup/upgrade_robot_002.sql,
  admin_setup/README.md}, core/database/packages/{ptl_registry_pkg,ptl_app_install_pkg,ptl_health_pkg}.pk[sb],
  core/tools/{portal_apps.py,pull_app.py,sync_apps.py,c06_allowlist.txt}, tools/{apex_import.sh,apex_allowed_ids.txt},
  core/docs/admin-guide.md, docs/guides/developer-guide.md, clients/dcm/README.md, CLAUDE.md,
  docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 7B fix 7B-1: drift on new portal apps

- `sync_apps.py --check --portal-only` reported `application.apx` and `shared-components/lists.apx` of the new application
  ZZ-PULL as drift. Both files had the same contents as the starter; the rewrite only put the list `ptl-app-menu` before
  `navigation-menu` and left out the blank line before the last `)`. Provisioning was right and is unchanged.
- `portal_apps.py`: `application.apx` and the shared component files are compared component by component, without order and
  blank lines; a file that differs only in that is left as it is. A changed, missing or extra core component is still drift.
- Read-only check run on ZZ-PULL (allowed for this diagnosis). No database or APEX change, nothing imported.
- Files: core/tools/portal_apps.py, docs/guides/developer-guide.md, docs/work-log.md.

## 2026-12-16 - Phase 7B fix 7B-2: ORA-12838 in the schema refresh

- `sync_apps.py --apply --import --portal-only` failed in `ptl_app_install_pkg.sync_users`: the merge into APP_USERS ran in
  parallel, so the delete on the same table in the same transaction was refused. The SQLcl connection uses the HIGH
  service, where parallel DML is on; the provisioning jobs have the default job class, which names no such service.
- `ptl_app_install_pkg`: the four statements on APP_USERS and APP_SETTINGS run serially (hint `co_serial`); write_settings
  had the same pattern. `portal_apps.py`: parallel DML off for the sessions of the tools, before any transaction.
- ZZ-PULL checked read only: APP_USERS as provisioning wrote it, 13 of 13 grants and synonyms; the failed run left nothing.
- Applied with the upgrade runner; 0 invalid objects. 1102 not changed. No test; the sync was not run.
- Files: core/database/packages/ptl_app_install_pkg.pkb, core/tools/portal_apps.py, docs/work-log.md.

## 2026-12-16 - Phase 5: theme suggestion from the logo (D-181)

- Upgrade `0022_logo_theme.sql` (core 1.14.0): `ptl_theme.app_id` and 13 `LOGO_THEME_` keys. New `ptl_logo_theme_pkg`
  (suggestions, contrast, apply). `ptl_theme_pkg`: `is_available_in` (a theme of one application), `remove_app_theme`, change log
  and APP_SETTINGS in `set_app_theme`. `ptl_admin_pkg`: the App Admin changes the logo of the own application, written to
  APP_SETTINGS at once. `ptl_env_pkg`: limits of the new keys; numbers are read with a decimal point in every session.
- Admin Console (files 1.15.0): new `ptl-logo-theme.js`; card "Theme from the logo" on Branding (10) and App settings (77, which
  also has the logo now), suggestion in Register application (32); page 10 follows docs/ui-standard.md; an App Admin also
  sees the theme and logo changes of the own applications in the change log.
- Found while looking at real suggestions with a read-only query and fixed: a logo without usable colours ended in ORA-06502.
- Applied with the upgrade runner (client data unchanged; 0 invalid objects); imported 1102 only. No static file of another
  application changed, so no sync of the repository applications. C-06 allowlist: the column comment of 0022.
- No test. Screenshots in ~/ptl-screenshots/phase-5/ are of a local mock page (real script, styles and suggestions, no
  sign-in); the real pages were not opened.
- Files: core/database/{upgrade/0022_logo_theme.sql,VERSION,baseline/manifest.txt,ddl/views/ptl_admin_{env,theme,theme_choice}_v.sql},
  core/database/packages/{ptl_logo_theme_pkg,ptl_theme_pkg,ptl_env_pkg}.pk[sb], ptl_{admin,registry}_pkg.pkb, core/assets/,
  core/apex/ptl-admin/, core/tools/{build_admin_console.py,build-assets.sh,c06_allowlist.txt}, core/docs/admin-guide.md,
  core/database/admin_setup/README.md, core/database/ptl_table_owner.csv, docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 5 fix 5-1: suggestions follow the logo colours

- Seen by the user with the ERP TIPL icon: three nearly equal blue themes, the orange and cyan of the logo missing, lavender
  in the dark variants.
- `ptl-logo-theme.js`: colours are divided by hue before k-means; base colours (area) and accent colours (vivid, at least
  0.5 % of the logo) are sent separately; the swatch strip shows the accent.
- `ptl_logo_theme_pkg`: suggestions are pairs of base and accent with a minimum hue difference; the accent is used for
  buttons, links and highlights; tones keep their hue (OKLab); names of both colours, no numbers. The third suggestion of a
  one-colour logo is now Charcoal instead of Bold, which looked like Deep.
- Upgrade `0023_logo_theme_accent.sql` (core 1.14.1): 4 keys. Admin Console files 1.15.1; pages 10, 32 and 77.
- Applied with the upgrade runner (client data unchanged; 0 invalid objects); imported 1102 only; no other application uses
  the changed files. No test. Local mock page with the real script and the real suggestions, read only
  (~/ptl-screenshots/phase-5/mock-fix-5-1-*.png); the real pages were not opened.
- Files: core/database/{upgrade/0023_logo_theme_accent.sql,VERSION,admin_setup/README.md},
  core/database/packages/{ptl_logo_theme_pkg,ptl_env_pkg}.pk[sb], core/assets/, core/apex/ptl-admin/,
  core/tools/build_admin_console.py, core/docs/admin-guide.md, docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 5 fix 5-2: Material Color Utilities for the logo themes

- Why the real page differed from the mock of fix 5-1: it read the chosen file correctly, but the file was another one. The
  mock used the master picture; the uploaded copy has a reduced palette (same picture, fewer colours). With it the own colour
  grouping found only blue and orange, which gives exactly the names the user saw. Reproduced with that file.
- `@material/material-color-utilities` 0.4.0 (Apache-2.0) bundled by `build-assets.sh` from `core/tools/js-build/` into
  `ptl-material-color` (91 KB, 22 KB compressed); licence text as a static file; new THIRD_PARTY_NOTICES.md.
- `ptl-logo-theme.js`: own grouping removed; extraction, pairs and the 26 values of both variants with the library. A chosen file
  that can not be read is reported instead of reading the old logo; the message names the file that was read.
- The quantizer of the library starts at random places, so one file gave different themes each time: fixed sequence in the bundle.
- `ptl_logo_theme_pkg`: colour building removed; checks and stores the themes of the browser (`serve_checked_themes`).
- Upgrades 0024 and 0025 (core 1.15.0): 11 keys removed, 5 added (0025 removes a key of 0024 that turned out to be needless);
  both removals are declared in c07_expected.txt. Admin Console files 1.16.0; pages 10, 32 and 77.
- The first run stopped at ptl_theme_pkg (a type used before its declaration); corrected and run again at once.
- Applied with the upgrade runner (other client data unchanged; 0 invalid objects); imported 1102 only (the first try could not
  read the alias, nothing was imported). No other application uses the changed files.
- No test. Local mock with the shipped files, the real panel of the package and its real answers, read only:
  ~/ptl-screenshots/phase-5/mock-fix-5-2-*.png. The real pages were not opened.
- Files: core/database/{upgrade/{0024,0025}_*.sql,upgrade/c07_expected.txt,VERSION,admin_setup/README.md},
  core/database/packages/{ptl_logo_theme_pkg,ptl_env_pkg,ptl_theme_pkg}.pk[sb], core/assets/, core/apex/ptl-admin/,
  core/tools/{js-build/,build-assets.sh,build_admin_console.py,c06_allowlist.txt}, core/docs/admin-guide.md, README.md,
  THIRD_PARTY_NOTICES.md, docs/{decision-log.md,work-log.md}.

## 2026-12-16 - Phase 10A: security hardening

- Upgrade `0026_security_hardening.sql` (core 1.16.0): `ptl_user.is_demo`, `ptl_user_password_history`, `ptl_signin_log`, the 11
  keys of the group Security; the six old sign-in parameters removed (all had their shipped values, so nothing was carried over).
- `ptl_auth_pkg`: PBKDF2, old hashes still accepted and replaced at sign-in, password rules, history, expiry, sign-in log, demo
  users blocked in PROD, temporary passwords from `DBMS_CRYPTO` instead of `DBMS_RANDOM`.
- Environment badge in `ptl_portal_pkg.get_header_html` and `ptl_shell_pkg.get_app_header_html`, style with the theme css.
- Admin Console: Users (sign-in state, Locked badge, failed sign-ins, password format, demo user), User (state, Demo user switch),
  password rules on pages 32, 72 and 75, new page 78 Sign-in log.
- In PROD `install_demo.sql`, `reactivate_samples.sql`, `set_initial_passwords.sql`, `set_demo_passwords.sql`, `run_suite_r.sh` and
  `fixture_window.sh open` refuse to run.
- The first two runs stopped at compile errors (ptl_theme_pkg: constant after a function; ptl_auth_pkg: private function inside an
  insert); corrected at once. In between nobody could sign in on DEV for a few minutes.
- Applied with the upgrade runner (0 invalid objects); imported 1102 only. No source of another application changed, no sync needed.
- **No test was run and nobody has signed in yet.** Seen: the badge on the sign-in pages of 1101 and 1102
  (~/ptl-screenshots/phase-10/), the new keys and the views with read-only queries. `phase_02_db_tests.sql` was adapted to the new
  keys but not run. Suite R: every sign-in of a test now adds a row to `ptl_signin_log`, so the counts step will report that table.
- Files: core/database/{upgrade/0026_security_hardening.sql,upgrade/c07_expected.txt,VERSION,ptl_table_owner.csv,
  baseline/manifest.txt,admin_setup/README.md,install/set_admin_password.sql,tests/phase_02_db_tests.sql},
  core/database/ddl/views/ptl_{user_security,admin_signin,admin_user,admin_app_user,admin_summary,admin_env}_v.sql,
  core/database/packages/ptl_{auth,env,admin,access,portal,shell,theme}_pkg.pk[sb], core/apex/ptl-admin/,
  core/tools/{build_admin_console.py,c06_allowlist.txt}, core/docs/{admin,install}-guide.md, samples/demo/, tools/test/,
  clients/dcm/database/scripts/set_demo_passwords.sql, CLAUDE.md, docs/{01-phase-plan.md,decision-log.md,work-log.md}.

## 2026-12-16 - Phase 11: professional UI for the client demo (D-183)

- Audit of all pages (`docs/status/ui-audit-2026-12-16.md`), design system (`docs/ui-design-system.md`), new core files
  `ptl-ui.css` and `ptl-ui.js`; label above the field as theme default; page header, footer, report cards on a phone, drawers,
  dialogs, empty states, badges, sign-in layouts, change password, theme drawer and the local pages of the desktop app restyled.
- Console: the Menus page opens with the first live application and follows the selection; change log columns readable; names in the
  user menu instead of the login name. "PTL Admin Console" is now "Admin Console".
- Assets 1.11.1, console assets 1.17.1, starter 1.5.0. No numbered upgrade script; replaced packages: ptl_shell_pkg,
  ptl_portal_ui_pkg, ptl_portal_pkg (markup only). Imported 1100 to 1103; the 13 DCM applications (1110 to 1122) were updated one by one with
  `sync_apps.py --apply --import --app clients/dcm/apex/<folder>`; the two sample sources were updated.
- **No test, demo check, suite R, Lighthouse or lint was run** (rule of the brief); the pages were looked at in pictures
  (`tools/dev/shoot_ui.js`, `~/ptl-screenshots/phase-11/`). Tests that compare markup may need an update.
- Temporary picture user ZZUI_ADMIN created and removed with all its rows.- **Deviation:** the first sync used `--repo-only`, which also covers `samples/demo/apex`. It installed DEMO-FIN as application 1138,
  which was not installed before (against the brief: no installs). It was not removed, because the brief also forbids removing
  applications; its portal entry stays DISABLED. The project lead decides. DEMO-INV (1139) was not installed.

## 2026-12-16 - Phase 11 fix 11-1: 1138 removed, safe sync, Change password in the user menu (D-184)

- Application 1138 (DEMO-FIN), installed by mistake in Phase 11, removed with `apex_application_install.remove_application`
  (approved by the project lead for this fix only). The `ptl_app` row FIN is unchanged (DISABLED); 1139 is not installed.
- `sync_apps.py`: never installs an application unless `--install-missing` is given; samples are skipped unless `--include-samples`
  or `--app`; `--import` with `--no-db` is refused. Suite R checks the samples with `--include-samples`.
- User menu: entry Change password (fa-key, page CHANGE_PASSWORD of the current application) before Sign out, in the list
  `navigation-bar` of master, portal and starter, and in `ptl_portal_ui_pkg.get_header_html` for the portal home. Starter 1.5.1.
- Imported 1100 to 1103 and 1110 to 1122 (each application named with `--app`); sample sources updated, not imported; 0 invalid objects.
- No test was run. The new sync options were used only for installed applications; the NOT INSTALLED branch was not exercised.
  Pictures: `~/ptl-screenshots/phase-11/fix-11-1/`; temporary picture user created and removed again.

## 2026-12-17 - Fix round 1 (v1.0.1): Test pass 1 product defects (D-185)

- Safe point: tag `pre-fix-round-1`, backup `~/dcm-backups/20261217-141221`.
- Database (core 1.16.1): upgrade `0027_fix_round_1.sql` (key `DISPLAY_TIME_ZONE` = Asia/Kolkata, sign-in result THROTTLED)
  and `0028_fix_round_1_live_on.sql` (Live since written by the Enable defect set back to empty; 1 application on DEV, change
  log row of source UPGRADE). The runner reported C-07 FAIL for 0028 only because its header does not declare
  `-- adds-rows: ptl_change_log` for the one change log row it wrote; the script is applied and can not be edited.
  Replaced packages: `ptl_auth_pkg` (serial sign-in log, autonomous purge, `login` that logs THROTTLED), `ptl_env_pkg`
  (`apply_session_time_zone`), `ptl_registry_pkg` (only Go live sets Live since, date formats), `ptl_health_pkg`,
  `ptl_shell_pkg` (one h1 on the application home), `ptl_error_pkg`; view `ptl_admin_signin_v`. 0 invalid objects.
- Applications: change password page with Cancel (or only Sign out for a forced change), login process through
  `ptl_auth_pkg.login`, application process `PTL_TIME_ZONE`, text messages for the APEX login throttle (new core component
  `shared-components/messages.apx`); console: Reset password gets the user from the Users page and shows the rules above
  both fields, Dashboard heading, newest first in Latest changes and Sign-in log, sign-in log filters. Assets 1.11.2, console
  assets 1.17.2, starter 1.5.2. Imported 1100 to 1103; the 13 DCM applications with
  `sync_apps.py --apply --import --app clients/dcm/apex/<folder>`; both sample sources synced (not installed).
- CSS/JS: application home head, compact DEV badge on phones, page alert below the header, side menu width pinned when
  expanded, busy button restored after an error, access-denied button "Back to my applications"; a personal name removed
  from a comment of `ptl-ui.js`.
- Data: saved APEX sort preferences (oldest first) of the two console reports removed for 7 users; client data script
  `clients/dcm/migration/fix_round_1_test_users.sql` deactivated ZZTEST@, ZZDEMO@ and ZZPULL@GMAIL.COM (no roles or
  application access to remove; 3 change log rows, source DATA_FIX).
- Finding: the DCM_CMA change at "11:37" was on 2026-12-10 (not 12-17): `tools/test/fixture_window.sh` updated all 42
  application rows by SQL (test tool, D-136); no product path skips the change log.
- Only targeted checks of the fixed defects were run (brief); temporary ZZFR1_ users created and removed; pictures in
  `~/ptl-screenshots/fix-round-1/`. Test report: column "Fixed in v1.0.1" added.
- Docs: admin guide (throttle, reset password, time zone), decision D-185.
