# Phase 01 - Test plan

Automated tests are in `database/tests/phase_01_tests.sql`. Run after `install_phase_01.sql`.

| Id | Requirement | Type | What is checked | Expected |
|---|---|---|---|---|
| DB-01 | standard 3 | auto | 15 phase 01 tables exist | PASS |
| DB-02 | standard | auto | No invalid DCM objects | PASS |
| DB-03 | standard 3.3 | auto | Every foreign key has an index with the FK column leading | PASS |
| DB-04 | standard 3.1 | auto | No system-generated names on primary, unique or foreign keys | PASS |
| DB-05 | standard 3.5 | auto | Every DCM table and column has a comment | PASS |
| DB-06 | FR-02 | auto | 30 sample applications loaded | PASS |
| DB-07 | FR-12 | auto | 280 sample menus loaded | PASS |
| DB-08 | FR-26 | auto | 26 theme tokens loaded | PASS |
| DB-09 | standard 5 | auto | 11 configuration parameters loaded | PASS |
| DB-10 | FR-02 | auto | 4 sample users and 4 roles loaded | PASS |
| DB-11 | standard 3.5 | auto | Audit columns filled on insert by the _biu trigger | PASS |
| DB-12 | FR-03 | auto | has_app_access: PRIYA has INV, not FIN; DCM_ADMIN has MIS | PASS |
| DB-13 | FR-02, FR-10 | auto | get_user_apps_json returns 5 / 10 / 20 / 30 apps for PRIYA / RAHUL / AMIT / DCM_ADMIN (same as wireframe) | PASS |
| DB-14 | FR-26 | auto | get_theme_css returns `:root{...}` with `--dcm-hd:#1c1f24;` | PASS |
| DB-15 | FR-18 | auto | get_menu_pref_json for a user with no choice: isSet N, position TOP | PASS |
| DB-16 | FR-18 | auto | save_menu_pref for one app is read back | PASS |
| DB-17 | FR-18 | auto | save_menu_pref "apply to all" is used by another application | PASS |
| DB-18 | FR-13, FR-14, FR-25 | auto | log_page_visit then get_recent_pages_json shows the page first | PASS |
| DB-19 | FR-15 | auto | get_most_used_apps_json counts the visit | PASS |
| DB-20 | standard 6.8 | auto | save_theme_token with a stale row_version raises -20205 | PASS |
| DB-21 | standard 5.3 | auto | dcm_config_pkg raises -20101 for a missing parameter | PASS |
| DB-22 | standard 3.5 | auto | row_version increments on update | PASS |
| DB-23 | standard 8 | manual | Reviewer ticks the review checklist (section 8 of the standard) for every file | All items ticked |
| DB-24 | D-010 | manual | Change COMPANY_NAME with `dcm_config_pkg.set_value`, commit, re-run `dcm_config_param_data.sql`; value is kept | Value unchanged |
| DB-25 | D-017, D-018 | auto | The check constraints `dcm_ck_app_apex_app_alias`, `dcm_ck_app_home_page_alias`, `dcm_ck_menu_apex_page_alias` exist, are enabled and validated, and all seeded aliases are upper case | PASS |
| DB-26 | D-017, D-018 | auto | Updating an application alias, a home page alias or a menu page alias to lower case is rejected with ORA-02290 (rolled back) | PASS |
