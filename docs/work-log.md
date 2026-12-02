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
