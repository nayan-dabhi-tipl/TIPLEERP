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
