# Phase 01 - Database foundation

| Item | Value |
|---|---|
| Status | Closed - all tests DB-01 to DB-24 passed |
| Started | 2026-12-02 |
| Closed | 2026-12-02 |
| Requirements | Data and API for FR-02 to FR-31 (see docs/05-functional-spec.md) |

## 1. Objective
Create every table, package and seed row the portal needs, following the coding standard, so that phases 02 to 06
only build APEX pages on top of a tested API.

## 2. Entry criteria
- A working connection as WKSP_TIPLERP (phase 00, ENV-02). SQL Developer desktop or APEX SQL Workshop is enough
  to install.

## 3. Scope
In scope: tables, sequences, constraints, indexes, comments, audit triggers, three packages, seed data from the
wireframe, install, uninstall and test scripts.
Out of scope: APEX applications (phase 02 onward), scheduler job for purging (phase 08), real client data (phase 07).

## 4. What was built

### Tables (`database/ddl/tables/`, one bundle per file)
| Table | Business key | Holds |
|---|---|---|
| dcm_config_param | param_code | Changeable parameters |
| dcm_error_log | - (log, exempt) | Unexpected errors |
| dcm_brand_asset | asset_code | Header logo |
| dcm_theme_token | token_code, css_variable | 26 theme colours |
| dcm_menu_category | category_code | 5 menu categories |
| dcm_menu_position | position_code | TOP, LEFT, RIGHT |
| dcm_menu_display | display_code | ICON_LABEL, LABEL, ICON |
| dcm_app | app_code, apex_app_alias | Applications |
| dcm_menu | app_id + menu_code | Menus |
| dcm_role | role_code | Roles |
| dcm_role_app | role_id + app_id | Applications per role |
| dcm_user | user_name | Users |
| dcm_user_role | user_id + role_id | Roles per user |
| dcm_user_pref | user_id + app_id | Menu layout choice (null app = all) |
| dcm_activity_log | - (log, exempt) | Page visits |

Constraints added after the first table scripts (`database/ddl/constraints/`, one file each, D-019): `dcm_ck_app_apex_app_alias`,
`dcm_ck_app_home_page_alias`, `dcm_ck_menu_apex_page_alias` (aliases must be upper case, D-017, D-018).

Each bundle contains: sequence `<table>_seq`; table with `id` defaulted from the sequence; named primary, unique,
foreign and check constraints; an index on every foreign key that is not already the leading column of a unique key;
an index map at the top; a comment on the table and on every column; the compound audit trigger `<table>_biu`
(not on the two exempt log tables).

### Packages (`database/packages/`)
| Package | Public API |
|---|---|
| dcm_log_pkg | log_error |
| dcm_config_pkg | get_number, get_text, get_date, set_value, refresh_cache; e_config_param_missing (-20101), e_config_param_wrong_type (-20102) |
| dcm_portal_pkg | has_app_access, get_user_profile_json, get_user_apps_json, get_recent_pages_json, get_most_used_apps_json, get_menu_pref_json, save_menu_pref, reset_menu_pref, log_page_visit, purge_activity_log, get_branding_json, get_theme_css, get_theme_tokens_json, save_theme_token, save_theme_tokens, reset_theme, save_brand_asset; exceptions -20201 to -20206 |

### Seed data (`database/data/`)
| Script | Rows | Source |
|---|---|---|
| dcm_menu_category_data.sql | 5 | wireframe categories |
| dcm_menu_position_data.sql | 3 | customize dialog |
| dcm_menu_display_data.sql | 3 | customize dialog |
| dcm_config_param_data.sql | 11 | see table below |
| dcm_theme_token_data.sql | 26 | wireframe theme customizer defaults (DCM Shriram website colours) |
| dcm_brand_asset_data.sql | 1 | HEADER_LOGO slot, no file yet |
| dcm_app_data.sql | 30 | SAMPLE - wireframe applications |
| dcm_menu_data.sql | 280 | SAMPLE - wireframe menus, icons chosen by the same keyword rules as the wireframe |
| dcm_role_data.sql | 4 | SAMPLE - FINANCE_CONTROLLER, STORE_OFFICER, PLANT_HEAD, ERP_ADMIN |
| dcm_role_app_data.sql | 65 | SAMPLE - 10, 5, 20 and 30 applications |
| dcm_user_data.sql | 4 | SAMPLE - RAHUL, PRIYA, AMIT, DCM_ADMIN |
| dcm_user_role_data.sql | 4 | SAMPLE |

Configuration parameters:

| Code | Value | Used by |
|---|---|---|
| RECENT_PAGE_COUNT | 7 | Recent pages (1 continue card + 6 list rows) |
| MOST_USED_APP_COUNT | 5 | Most used applications |
| MOST_USED_DAYS | 90 | Most used applications |
| ACTIVITY_LOG_RETENTION_DAYS | 365 | purge_activity_log |
| DEFAULT_MENU_POSITION | TOP | Layout before the user chooses |
| DEFAULT_MENU_DISPLAY | ICON_LABEL | Layout before the user chooses |
| COMPANY_NAME | DCM Shriram | Header |
| COMPANY_SHORT_NAME | DCM | Header badge without logo |
| APP_ICON_SINGLE_COLOUR | N | Theme customizer option |
| LOGO_MAX_SIZE_KB | 500 | Logo upload |
| PORTAL_APP_ALIAS | DCM-PORTAL | Links back to the landing page |

## 5. How it was built
- Followed docs/03-coding-standards.md for every object. Decisions D-003 to D-012 in docs/decision-log.md.
- Table bundles and seed scripts were generated from one specification so names, comments and audit triggers are
  consistent; the generated files are the source of truth and are edited directly from now on.
- Seed data was extracted from the approved wireframe so the APEX build shows exactly the same applications, menus,
  icons, users and colours.
- Seed scripts are re-runnable: `merge` on the business key; ids are resolved from codes at run time; values an
  administrator can change are inserted once and never overwritten (D-010); a matched row is updated only when a
  column really changed, so a re-run does not raise `row_version` (D-015).
- Only syntax available in Oracle 19c is used until the database version is confirmed (D-012).

## 6. How to install or reproduce
Connected as WKSP_TIPLERP (SQLcl, SQL Developer "Run Script" F5, or VS Code SQLcl), from the repository root:

```sql
cd database/install
@install_phase_01.sql
```

The script does not stop at the first error (it has no `whenever sqlerror exit`, so it cannot end the session that
runs it). Read the output while it runs:
- an SQL error is printed where it happens and the script carries on;
- `show errors` after each package spec and body lists PL/SQL compile errors;
- at the end the script lists invalid DCM objects (expect none) and a final block raises ORA-20900 if any DCM
  object is invalid. No ORA-20900 and an empty list means the install is good.
To start again in DEV only: `@uninstall_phase_01.sql`, then install again.

In APEX SQL Workshop (no `@` support): upload and run the files in the order listed in `install_phase_01.sql`.

## 7. Testing
`database/tests/phase_01_tests.sql` runs tests DB-01 to DB-22, DB-25 and DB-26 (see test-plan.md). Part A prints a PASS/FAIL table;
part B prints PASS/FAIL lines and rolls back all its changes. Record the output in test-results.md.

## 8. Exit criteria
- [x] install_phase_01.sql completes with no errors and no invalid objects (clean re-install, 89 of 89 DCM objects valid, Run 4)
- [x] DB-01 to DB-22 all PASS (Run 4 after clean re-install, 2026-12-02)
- [x] Review checklist of the coding standard (section 8 of the PDF) ticked by a reviewer - signed by Nayan Dabhi, 2026-12-02 (DB-23, `review-checklist.md`)
- [x] Database version confirmed (19c, D-013) and syntax checked against it - all objects compile on 19.33

## 9. Known limits and follow-ups
- Sample applications, menus, roles and users must be replaced by the client lists in phase 07.
- Sample users must also exist as APEX workspace users with the same names to log in (phase 02).
- Scheduler job for `purge_activity_log` is created in phase 08.
- Font APEX icon names in the seed data must be checked visually in phase 03; any missing icon is changed in data only.
