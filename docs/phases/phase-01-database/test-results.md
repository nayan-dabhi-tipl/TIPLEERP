# Phase 01 - Test results

Add one section per run. Paste the script output under "Raw output".

## Run 1

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP) |
| Database version | Oracle Database 19c Enterprise Edition 19.33.0.1.0 |
| Install log | 1 error: `dcm_portal_pkg` body compiled with errors (DEF-01-01). All 15 tables, 3 package specs, 2 package bodies and all seed scripts ran without error. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-02 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-03 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-04 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-05 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-06 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-07 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-08 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-09 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-10 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-11 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-12 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-13 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-14 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-15 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-16 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-17 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-18 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-19 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-20 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-21 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-22 | FAIL | Not evaluated: test script aborted with ORA-04063 (DEF-01-01) |
| DB-23 | NOT RUN | Manual review, done by the reviewer |
| DB-24 | NOT RUN | Manual test, run after DB-01 to DB-22 pass |

### Raw output

Install (`install_phase_01.sql`), condensed: the repeated "Comment created." and "1 row merged." lines are left out.
Row counts merged: dcm_menu_category 5, dcm_menu_position 3, dcm_menu_display 3, dcm_config_param 11,
dcm_theme_token 26, dcm_brand_asset 1, dcm_app 30, dcm_menu 280, dcm_role 4, dcm_role_app 65, dcm_user 4,
dcm_user_role 4.

```
Package DCM_LOG_PKG compiled
Package DCM_CONFIG_PKG compiled
Package DCM_PORTAL_PKG compiled
Package Body DCM_LOG_PKG compiled
Package Body DCM_CONFIG_PKG compiled
Package Body DCM_PORTAL_PKG compiled

Errors for PACKAGE BODY DCM_PORTAL_PKG:

LINE/COL ERROR
-------- -----------------------------------------------------------------
516/7    PL/SQL: SQL Statement ignored
526/10   PL/SQL: ORA-00904: : invalid identifier
526/10   PLS-00231: function 'GET_MENU_ID' may not be used in SQL

=== invalid objects (expect no rows) ===
"OBJECT_NAME","OBJECT_TYPE"
"DCM_PORTAL_PKG","PACKAGE BODY"
```

Tests (`phase_01_tests.sql`): part A aborted at its first statement, part B did not run.

```
=== part A: structure and seed data ===
Error report -
ORA-04063: package body "WKSP_TIPLERP.DCM_PORTAL_PKG" has errors
Rollback
```

### Defects

| Defect | Test | Description | Fix | Retest result |
|---|---|---|---|---|
| DEF-01-01 | DB-01 to DB-22 (all) | `log_page_visit` called the private function `get_menu_id` inside the `values` list of an insert. SQL cannot call a private package function, so the body did not compile (PLS-00231) and every test that touches `dcm_portal_pkg` failed with ORA-04063. | In `database/packages/dcm_portal_pkg.pkb` the menu id is now read into `l_menu_id` before the insert, like `l_user_id` and `l_app_id`. The insert uses `l_menu_id`. | PASS in Run 2 (package compiles, DB-01 to DB-22 pass) |
| DEF-01-02 | install | `install_phase_01.sql` reported a PL/SQL compile error but did not stop, although README section 6 said it did. Its `whenever sqlerror exit failure rollback` also ended the shared SQLcl MCP session when a later script failed. | `whenever sqlerror exit` removed; `show errors` after every package spec and body; a final PL/SQL block raises ORA-20900 if any DCM object is invalid; README section 6 describes this. | PASS: block run with all objects valid raised nothing; with a temporary invalid DCM procedure it raised ORA-20900; the session stayed alive. The temporary procedure was dropped. |

## Run 2

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP) |
| Database version | Oracle Database 19c Enterprise Edition 19.33.0.1.0 |
| Install log | Not a full re-install: tables, seed data and the other two packages from Run 1 were kept. `dcm_portal_pkg` spec and body were recompiled with `show errors`: "No errors." 89 of 89 DCM objects are VALID, none INVALID. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-23 | NOT RUN | Manual review by the reviewer; needed before the phase closes |
| DB-24 | NOT RUN | Manual test; it changes and commits a configuration value, so it was not run without a request |

### Raw output

```
Package DCM_PORTAL_PKG compiled
No errors.
Package Body DCM_PORTAL_PKG compiled
No errors.
(no invalid DCM objects)   DCM_OBJECTS 89, VALID_OBJECTS 89

=== part A: structure and seed data ===
"TEST_ID","RESULT","DESCRIPTION"
"DB-01","PASS","All 15 phase 01 tables exist"
"DB-02","PASS","No invalid DCM objects (tables, triggers, packages)"
"DB-03","PASS","Every foreign key is supported by an index"
"DB-04","PASS","Primary, unique and foreign keys have explicit names"
"DB-05","PASS","Every DCM table and column has a comment"
"DB-06","PASS","Seed: 30 sample applications"
"DB-07","PASS","Seed: 280 sample menus"
"DB-08","PASS","Seed: 26 theme colour tokens"
"DB-09","PASS","Seed: 11 configuration parameters"
"DB-10","PASS","Seed: 4 sample users and 4 roles"
"DB-11","PASS","Audit columns filled by the _biu trigger on insert"
"DB-12","PASS","has_app_access: Priya sees INV, not FIN; admin sees MIS"
"DB-13","PASS","get_user_apps_json: Priya 5, Rahul 10, Amit 20, Admin 30 apps"
"DB-14","PASS","get_theme_css returns a :root rule with the DCM header colour"
"DB-15","PASS","get_menu_pref_json: new user gets isSet N and default position TOP"

15 rows selected.

=== part B: behaviour (all changes rolled back) ===
DB-16  PASS  save_menu_pref per app is read back
DB-17  PASS  save_menu_pref with apply to all is used by another application
DB-18  PASS  log_page_visit then get_recent_pages_json shows it first
DB-19  PASS  get_most_used_apps_json counts the visit
DB-20  PASS  stale row_version is rejected (-20205)
DB-21  PASS  missing parameter raises -20101
DB-22  PASS  row_version increments on update
All part B changes rolled back.

PL/SQL procedure successfully completed.
```

### Other checks in Run 2

| Check | Result |
|---|---|
| Private routines called inside SQL statements (all three package bodies) | None found besides DEF-01-01. Private routines are `log_unexpected`, `get_user_id`, `get_app_id`, `get_menu_id` (portal) and `load_cache`, `get_param` (config); all are called from PL/SQL only. SQL statements call only public functions (`has_app_access`, `get_text`). `dcm_log_pkg` has no private routines. No new defect. |
| Index SYS_C0055865 | Primary key index of table `DBTOOLS$MCP_LOG`, created by the SQLcl MCP server (2026-12-02 09:31, after the DCM tables). Not a DCM object, so it is not renamed. DB-04 only looks at DCM tables and is not affected. |
| Install script final check (DEF-01-02) | All valid: no error. With temporary invalid procedure `dcm_tmp_invalid_check`: `ORA-20900: Phase 01 install failed: 1 invalid DCM object(s).` Procedure dropped afterwards (0 left). |

### Defects

No new defect in Run 2. DEF-01-01 and DEF-01-02 are closed (see Run 1 table).

## Run 3 (clean re-install)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), no real data |
| Database version | Oracle Database 19c Enterprise Edition 19.33.0.1.0 |
| Uninstall | `uninstall_phase_01.sql`: all packages, 15 tables and 15 sequences dropped. Afterwards 0 DCM objects in `user_objects` and 0 in the recycle bin. |
| Install log | `install_phase_01.sql` from scratch: no SQL error; "No errors." after all 3 package specs and 3 bodies; invalid-objects list empty; final check raised no ORA-20900; 89 of 89 DCM objects VALID. Seed rows merged: dcm_menu_category 5, dcm_menu_position 3, dcm_menu_display 3, dcm_config_param 11, dcm_theme_token 26, dcm_brand_asset 1, dcm_app 30, dcm_menu 280, dcm_role 4, dcm_role_app 65, dcm_user 4, dcm_user_role 4. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-23 | NOT RUN | Manual review by the reviewer |
| DB-24 | NOT RUN | Manual test, not run without a request |

### Raw output

```
=== part A: structure and seed data ===
"TEST_ID","RESULT","DESCRIPTION"
"DB-01","PASS","All 15 phase 01 tables exist"
"DB-02","PASS","No invalid DCM objects (tables, triggers, packages)"
"DB-03","PASS","Every foreign key is supported by an index"
"DB-04","PASS","Primary, unique and foreign keys have explicit names"
"DB-05","PASS","Every DCM table and column has a comment"
"DB-06","PASS","Seed: 30 sample applications"
"DB-07","PASS","Seed: 280 sample menus"
"DB-08","PASS","Seed: 26 theme colour tokens"
"DB-09","PASS","Seed: 11 configuration parameters"
"DB-10","PASS","Seed: 4 sample users and 4 roles"
"DB-11","PASS","Audit columns filled by the _biu trigger on insert"
"DB-12","PASS","has_app_access: Priya sees INV, not FIN; admin sees MIS"
"DB-13","PASS","get_user_apps_json: Priya 5, Rahul 10, Amit 20, Admin 30 apps"
"DB-14","PASS","get_theme_css returns a :root rule with the DCM header colour"
"DB-15","PASS","get_menu_pref_json: new user gets isSet N and default position TOP"

15 rows selected.

=== part B: behaviour (all changes rolled back) ===
DB-16  PASS  save_menu_pref per app is read back
DB-17  PASS  save_menu_pref with apply to all is used by another application
DB-18  PASS  log_page_visit then get_recent_pages_json shows it first
DB-19  PASS  get_most_used_apps_json counts the visit
DB-20  PASS  stale row_version is rejected (-20205)
DB-21  PASS  missing parameter raises -20101
DB-22  PASS  row_version increments on update
All part B changes rolled back.

PL/SQL procedure successfully completed.
```

### Defects

None. The clean install confirms the Run 2 fixes (DEF-01-01, DEF-01-02).

## Run 3 addendum - DB-24 (manual)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), requested by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP) |

| Id | Result | Notes |
|---|---|---|
| DB-24 | PASS | COMPANY_NAME set to "DB-24 Test Company" with `dcm_config_pkg.set_value` and committed; `dcm_config_param_data.sql` re-run (11 rows merged, committed); value still "DB-24 Test Company". Then set back to "DCM Shriram" and committed. 11 parameters remain. |

Observation (no defect): the seed re-run raised `row_version` of the row from 2 to 3. The merge updates `data_type` and
`description` on a matched row, even when they are unchanged, and the audit trigger counts that as an update. The value
is not touched. The final `row_version` of COMPANY_NAME is 4 (was 1 before the test).

### Raw output

```
--- step 0: value before
"DCM Shriram",1
--- step 1: set_value to a test value and commit
"DB-24 Test Company",2
--- step 2: re-run the seed script
(11 rows merged, Commit complete.)
--- step 3: value after the seed re-run
"DB-24 Test Company",3
"DB_24"
"PASS"
--- step 4: set back to DCM Shriram and commit
"DCM Shriram",4
"PARAM_COUNT"
11
```

## Run 4 (after seed script fix OBS-01-01)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), no real data |
| Database version | Oracle Database 19c Enterprise Edition 19.33.0.1.0 |
| Install log | Clean re-install (uninstall, then `install_phase_01.sql`) with the changed seed scripts: 0 DCM objects after uninstall; no SQL error; "No errors." after all 3 specs and 3 bodies; invalid-objects list empty; no ORA-20900; 89 of 89 DCM objects VALID. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-23 | PASS | Signed by Nayan Dabhi (project lead) on 2026-12-02 in `review-checklist.md`: 17 items accepted; D1 approved as is (D-016); D2 to D5 accepted. |
| DB-24 | PASS (Run 3 addendum) | Not repeated in Run 4. The seed change makes a re-run keep the value as before; the `row_version` effect is covered by OBS-01-01 below. |

### Observation OBS-01-01 - seed re-run raised `row_version`

| Item | Value |
|---|---|
| Found | 2026-12-02, during DB-24 (Run 3 addendum) |
| Description | Every seed script's `when matched then update` rewrote `data_type`, `description`, names and so on even when the values were the same. The audit trigger counts each update, so every re-run raised `row_version` of every seeded row (for example COMPANY_NAME went from 2 to 3). The values were not changed, but `row_version` is used for optimistic locking (DB-20), so a re-run could make a user's open screen look stale. |
| Fix | In the 10 seed scripts that update on match (367 merge statements: `dcm_app`, `dcm_brand_asset`, `dcm_config_param`, `dcm_menu`, `dcm_menu_category`, `dcm_menu_display`, `dcm_menu_position`, `dcm_role`, `dcm_theme_token`, `dcm_user`) a `where` clause was added to the update: `where decode(t.col, s.col, 0, 1) = 1 or ...` for every updated column. `decode` treats two nulls as equal, so the test is null-safe. `dcm_role_app_data.sql` and `dcm_user_role_data.sql` only insert and needed no change. D-015. |
| Retest 1 (existing data) | `row_version` sum per table taken before any run (S0), after seed run 1 (S1) and after seed run 2 (S2): identical in all three snapshots for all 12 tables. |
| Retest 2 (real change is still applied) | `dcm_app` FIN description changed by hand (`row_version` 2), seed run: description restored, `row_version` 3 (+1 for the one real change). Same for `dcm_menu` CHART_OF_ACCOUNTS `display_seq` 999: restored to 10, `row_version` 3, and a second run left it at 3. |
| Retest 3 (fresh data) | After the clean re-install of Run 4 and two more runs of all 12 seed scripts, every table has `sum(row_version) = row count`, that is every row is still at `row_version` 1. |
| Note | The null-safe case could not be shown with `dcm_menu.icon_class` because that column is NOT NULL. `decode` null handling is Oracle documented behaviour. The hand edits of Retest 2 were repaired by the seed itself and the final state was reset by the clean re-install. |

### Raw output

```
=== part A: structure and seed data ===
"TEST_ID","RESULT","DESCRIPTION"
"DB-01","PASS","All 15 phase 01 tables exist"
"DB-02","PASS","No invalid DCM objects (tables, triggers, packages)"
"DB-03","PASS","Every foreign key is supported by an index"
"DB-04","PASS","Primary, unique and foreign keys have explicit names"
"DB-05","PASS","Every DCM table and column has a comment"
"DB-06","PASS","Seed: 30 sample applications"
"DB-07","PASS","Seed: 280 sample menus"
"DB-08","PASS","Seed: 26 theme colour tokens"
"DB-09","PASS","Seed: 11 configuration parameters"
"DB-10","PASS","Seed: 4 sample users and 4 roles"
"DB-11","PASS","Audit columns filled by the _biu trigger on insert"
"DB-12","PASS","has_app_access: Priya sees INV, not FIN; admin sees MIS"
"DB-13","PASS","get_user_apps_json: Priya 5, Rahul 10, Amit 20, Admin 30 apps"
"DB-14","PASS","get_theme_css returns a :root rule with the DCM header colour"
"DB-15","PASS","get_menu_pref_json: new user gets isSet N and default position TOP"

15 rows selected.

=== part B: behaviour (all changes rolled back) ===
DB-16  PASS  save_menu_pref per app is read back
DB-17  PASS  save_menu_pref with apply to all is used by another application
DB-18  PASS  log_page_visit then get_recent_pages_json shows it first
DB-19  PASS  get_most_used_apps_json counts the visit
DB-20  PASS  stale row_version is rejected (-20205)
DB-21  PASS  missing parameter raises -20101
DB-22  PASS  row_version increments on update
All part B changes rolled back.

PL/SQL procedure successfully completed.
```

`row_version` snapshot (sum of `row_version` per table), before and after two seed runs on the existing data
(`dcm_config_param` is 24 because of the earlier DB-24 test; the others equal their row count):

```
TBL                N    S0   S1   S2
dcm_menu_category  5    5    5    5
dcm_menu_position  3    3    3    3
dcm_menu_display   3    3    3    3
dcm_config_param   11   24   24   24
dcm_theme_token    26   26   26   26
dcm_brand_asset    1    1    1    1
dcm_app            30   30   30   30
dcm_menu           280  280  280  280
dcm_role           4    4    4    4
dcm_role_app       65   65   65   65
dcm_user           4    4    4    4
dcm_user_role      4    4    4    4
```

### Defects

None. OBS-01-01 is fixed and retested.

## Phase 01 closing summary

| Id | Result | Run |
|---|---|---|
| DB-01 to DB-22 | PASS | Run 4 (clean re-install, 2026-12-02) |
| DB-23 | PASS | Reviewer sign-off, 2026-12-02 |
| DB-24 | PASS | Run 3 addendum, 2026-12-02 |

All 24 tests of the phase 01 test plan have passed. Defects: DEF-01-01 and DEF-01-02 fixed; observation OBS-01-01 fixed.

## Run 5 (regression after alias convention D-017)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), no real data |
| Change under test | Application aliases upper case (D-017): `apex_app_alias` of the 30 sample applications (`DCM-FIN`, ...) in `dcm_app_data.sql`; `PORTAL_APP_ALIAS` = `DCM-PORTAL` in `dcm_config_param_data.sql` and in DEV through `dcm_config_pkg.set_value`; column comment of `dcm_app.apex_app_alias`. |
| Steps | `set_value` (PORTAL_APP_ALIAS `dcm-portal` to `DCM-PORTAL`, committed); all 12 seed scripts re-run on the existing data; `phase_01_tests.sql`. |

Seed re-run effect (sum of `row_version`, before to after): `dcm_app` 30 to 60 (the 30 aliases were really changed, +1 each);
every other table unchanged (`dcm_config_param` stays 12: PORTAL_APP_ALIAS was changed by `set_value`, not by the seed).
Lower-case aliases in `dcm_app`: 30 before, 0 after. COMPANY_NAME untouched (D-010).

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS |  |
| DB-02 | PASS |  |
| DB-03 | PASS |  |
| DB-04 | PASS |  |
| DB-05 | PASS |  |
| DB-06 | PASS |  |
| DB-07 | PASS |  |
| DB-08 | PASS |  |
| DB-09 | PASS |  |
| DB-10 | PASS |  |
| DB-11 | FAIL | DEF-01-03: test expected row_version = 1 on every seeded dcm_app row |
| DB-12 | PASS |  |
| DB-13 | PASS |  |
| DB-14 | PASS |  |
| DB-15 | PASS |  |
| DB-16 | PASS |  |
| DB-17 | PASS |  |
| DB-18 | PASS |  |
| DB-19 | PASS |  |
| DB-20 | PASS |  |
| DB-21 | PASS |  |
| DB-22 | PASS |  |
| DB-23 | PASS (Phase 01 sign-off) | Not repeated |
| DB-24 | PASS (Run 3 addendum) | Not repeated |

Raw output: part A rows DB-01 to DB-10 and DB-12 to DB-15 PASS, `"DB-11","FAIL","Audit columns filled by the _biu trigger on insert"`;
part B DB-16 to DB-22 PASS, "All part B changes rolled back."

### Defects

| Defect | Test | Description | Fix | Retest result |
|---|---|---|---|---|
| DEF-01-03 | DB-11 | The test failed if any seeded `dcm_app` row had `row_version <> 1`. After the alias change the seed correctly updated the 30 rows, so `row_version` became 2. The data was right; the test was too strict, because any legitimate update of seed data would break it (increments are tested by DB-22). | `database/tests/phase_01_tests.sql`: DB-11 now fails only when `created_by`, `created_at` or `row_version` is null, or `row_version` is below 1. | PASS in Run 6 |

## Run 6 (regression, after fix of DEF-01-03)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), same data as Run 5 (no re-install) |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-23 | PASS (Phase 01 sign-off) | Not repeated |
| DB-24 | PASS (Run 3 addendum) | Not repeated |

```
"DB-01" to "DB-15"  PASS (15 rows selected)
DB-16  PASS  save_menu_pref per app is read back
DB-17  PASS  save_menu_pref with apply to all is used by another application
DB-18  PASS  log_page_visit then get_recent_pages_json shows it first
DB-19  PASS  get_most_used_apps_json counts the visit
DB-20  PASS  stale row_version is rejected (-20205)
DB-21  PASS  missing parameter raises -20101
DB-22  PASS  row_version increments on update
All part B changes rolled back.
```

Result: 22 of 22 PASS. Phase 01 stays closed; this regression run only confirms the alias change did not break it.
Open point (not tested here): `apex_page_alias` and `home_page_alias` in the seed data are lower case (for example
`chart-of-accounts`, `home`), while APEX page aliases in APEXlang are written upper case (`alias: HOME`). Whether the
page alias also has to be upper case must be checked in phase 02 or 03 before the page aliases are generated.

## Run 7 (regression after page aliases D-018 and alias constraints D-019, existing DEV data)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), existing data, no re-install |
| Changes under test | Page aliases upper case in `dcm_app_data.sql` (`home_page_alias`, 30 rows) and `dcm_menu_data.sql` (`apex_page_alias`, 280 rows); default of `dcm_app.home_page_alias` is `HOME`; three check constraints in `database/ddl/constraints/`; new tests DB-25 and DB-26. |
| Steps | All 12 seed scripts re-run (lower-case home aliases 30 to 0, lower-case menu aliases 280 to 0; `row_version` sum of `dcm_app` 60 to 90, `dcm_menu` 280 to 560, all other tables unchanged); `alter table dcm_app modify (home_page_alias default 'HOME')`; the three constraint files run; `phase_01_tests.sql`. The three constraints are ENABLED and VALIDATED. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-25 | PASS | |
| DB-26 | PASS | |
| DB-23 | PASS (Phase 01 sign-off) | Not repeated |
| DB-24 | PASS (Run 3 addendum) | Not repeated |

Raw output: part A DB-01 to DB-15 and DB-25 PASS (16 rows); part B DB-16 to DB-22 and DB-26 PASS, "All part B changes rolled back."
Result: 24 of 24 automated tests PASS.

## Run 8 (regression after a clean re-install with the new install script)

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Claude Code through the SQLcl MCP server (connection TIPLERP), reviewed by the developer |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), no real data |
| Install log | `uninstall_phase_01.sql` (0 DCM objects left), then `install_phase_01.sql` with the new "constraints" step between tables and packages: no SQL error, "No errors." after all 6 package units, invalid-objects list empty, no ORA-20900, 3 constraint scripts ran, 89 of 89 DCM objects VALID. After install: DCM_CK_APP_APEX_APP_ALIAS, DCM_CK_APP_HOME_PAGE_ALIAS, DCM_CK_MENU_APEX_PAGE_ALIAS ENABLED and VALIDATED; FIN = `DCM-FIN` / `HOME` / `row_version` 1; PORTAL_APP_ALIAS = `DCM-PORTAL`. |

| Id | Result | Notes |
|---|---|---|
| DB-01 | PASS | |
| DB-02 | PASS | |
| DB-03 | PASS | |
| DB-04 | PASS | |
| DB-05 | PASS | |
| DB-06 | PASS | |
| DB-07 | PASS | |
| DB-08 | PASS | |
| DB-09 | PASS | |
| DB-10 | PASS | |
| DB-11 | PASS | |
| DB-12 | PASS | |
| DB-13 | PASS | |
| DB-14 | PASS | |
| DB-15 | PASS | |
| DB-16 | PASS | |
| DB-17 | PASS | |
| DB-18 | PASS | |
| DB-19 | PASS | |
| DB-20 | PASS | |
| DB-21 | PASS | |
| DB-22 | PASS | |
| DB-25 | PASS | |
| DB-26 | PASS | |
| DB-23 | PASS (Phase 01 sign-off) | Not repeated |
| DB-24 | PASS (Run 3 addendum) | Not repeated |

Raw output: identical to Run 7 (16 rows in part A, 8 PASS lines in part B). Result: 24 of 24 automated tests PASS.
Phase 01 stays closed; the tests now cover DB-01 to DB-26.

### Defects

None.

