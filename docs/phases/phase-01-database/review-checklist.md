# Phase 01 - Review checklist (test DB-23)

Source: section 8 "Code review checklist" of `docs/standards/oracle-plsql-apex-coding-standards.pdf`.
Scope: every file of phase 01 under `database/`: 15 table scripts in `ddl/tables/`, 3 package specs and 3 bodies in
`packages/`, 12 seed scripts in `data/`, and the install, uninstall and test scripts.

**Status of DB-23: PASS. Signed by Nayan Dabhi (project lead) on 2026-12-02.** The author's self-check below was
done on 2026-12-02 by Claude Code (an AI tool) and is evidence for the reviewer. The reviewer accepted all 17 items and
decided the doubts D1 to D5 (section 3 and 4).

Self-check legend: **OK** = evidence found, nothing doubtful. **DOUBTFUL** = evidence found but the reviewer should
decide (see section 3).

## 1. Checklist

### Data model

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 1 | Every table has a named primary key on a sequence-backed `id` | OK | All 15 files in `ddl/tables/`: `constraint dcm_pk_<table> primary key (id)`, `id number default <table>_seq.nextval not null`, own sequence in the same file. Test DB-04 (no SYS_ names); dictionary check: 15 tables, 1 PK each, `id` column on each. | Nayan Dabhi | 2026-12-02 |
| 2 | Every business table has a named unique key on its business identifier | OK | 13 business tables have 1 or 2 `dcm_uk_*` keys (dictionary check; for example `dcm_app`: `app_code`, `apex_app_alias`; `dcm_role_app`: `role_id, app_id`). `dcm_activity_log` and `dcm_error_log` are on the exemption list (CLAUDE.md section 5, D-009). Test DB-04. | Nayan Dabhi | 2026-12-02 |
| 3 | Every foreign key is a named constraint with a supporting index | OK | Test DB-03 (index with the FK column leading) and DB-04 (names `dcm_fk_*`). Index map in `dcm_menu.sql`, `dcm_role_app.sql`, `dcm_user_role.sql`, `dcm_user_pref.sql`, `dcm_activity_log.sql`. | Nayan Dabhi | 2026-12-02 |
| 4 | Audit columns and `row_version` present, or the table is on the exemption list | OK | 13 tables have all 5 columns (`created_by`, `created_at`, `updated_by`, `updated_at`, `row_version`) and a `<table>_biu` trigger (dictionary check). Exempt: `dcm_activity_log`, `dcm_error_log` (0 audit columns, 0 triggers). Tests DB-11, DB-22. | Nayan Dabhi | 2026-12-02 |
| 5 | Every table and column has a comment; index map at the top of the script | OK | Test DB-05 (comments). Every file in `ddl/tables/` has an "index map:" block in the header (checked by grep, 15 of 15). | Nayan Dabhi | 2026-12-02 |
| 6 | Syntax matches the confirmed target Oracle version | OK | Target 19c (D-013). All 89 DCM objects compile on 19.33.0.1.0 (Run 4 install, no errors, DB-02). No boolean columns, no `if not exists`. Features used: `fetch first`, `json_object`, `json_arrayagg`, `json_table` (12c to 18c). | Nayan Dabhi | 2026-12-02 |

### Logic

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 7 | No surrogate id literals or id-based decisions in logic | OK | Grep for `id = <number>` in `packages/*.pkb`: no hit. Ids are read into `l_user_id`, `l_app_id`, `l_menu_id` from business keys (`dcm_portal_pkg.pkb` lines 42-89) and only used to join. Seed scripts resolve ids at run time from codes (`data/dcm_menu_data.sql`, `dcm_role_app_data.sql`, `dcm_user_role_data.sql`). | Nayan Dabhi | 2026-12-02 |
| 8 | No hardcoded rates, limits, emails, URLs, paths or error numbers; values come from configuration or named constants | DOUBTFUL | Limits and names come from `dcm_config_param` through `dcm_config_pkg` (`dcm_portal_pkg.pkb` lines 252, 321-322, 402-403, 544, 561-565); error numbers are `co_err_*` constants; `Y`/`N` are `co_yes`/`co_no`. See doubts D3, D4 and D5 in section 3. | Nayan Dabhi | 2026-12-02 |
| 9 | Business logic is in packages; APEX processes are thin | OK | All logic is in `dcm_portal_pkg`, `dcm_config_pkg`, `dcm_log_pkg`. No APEX pages exist yet (phase 02 onward). Only SQL in `ddl/` is DDL and the audit triggers. | Nayan Dabhi | 2026-12-02 |
| 10 | No standalone procedures or functions; no public globals | OK | `packages/*.pks` declare only functions, procedures, `co_*` constants and `e_*` exceptions (grep: no public variable). Dictionary check: `user_objects` for `DCM_%` holds no PROCEDURE or FUNCTION, only 3 packages and 3 bodies besides tables, sequences, indexes and triggers. The only package-level variables are private (`g_*` in `dcm_config_pkg.pkb`). | Nayan Dabhi | 2026-12-02 |

### SQL and PL/SQL

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 11 | Naming and file conventions followed (section 2) | OK | File name equals object name, lowercase (`packages/dcm_portal_pkg.pks`, `ddl/tables/dcm_app.sql`, ...). Names: `dcm_pk_/uk_/fk_/ck_` constraints, `<table>_idxN`, `<table>_biu`, `<table>_seq`, `p_`/`l_`/`co_`/`e_`/`g_` prefixes (grep for deviating declarations: none). No quoted identifiers. Tests DB-04. | Nayan Dabhi | 2026-12-02 |
| 12 | No `select *`; explicit insert columns; ANSI joins; aliased, qualified columns; `exists` for existence checks; `coalesce` not `nvl` | OK | Grep over `packages/*.pk?`: no `select *`, no `nvl`, no comma join, no `(+)`. All inserts and merges list their columns (`data/*.sql`, `dcm_portal_pkg.pkb`). Existence checks use `exists` (`dcm_portal_pkg.pkb` line 636); the two `count(...)` uses are a visit total (line 326) and a JSON row count (line 667), not existence checks. | Nayan Dabhi | 2026-12-02 |
| 13 | Set-based SQL or bulk collect / forall for volume; no commits in loops | OK | The only loop is the cache load in `dcm_config_pkg.pkb` lines 33-36 (no commit, no SQL inside). Seed scripts are single-row merges by design (they are re-runnable and small). The commit in `dcm_log_pkg.pkb` line 28 is not in a loop. | Nayan Dabhi | 2026-12-02 |
| 14 | Bind variables in all dynamic SQL | OK | No dynamic SQL: grep for `execute immediate` and `dbms_sql` in `database/packages`: no hit. | Nayan Dabhi | 2026-12-02 |
| 15 | Named exceptions; unexpected errors logged with backtrace and re-raised; no `when others then null` | OK | 19 `when others` handlers (2 in `dcm_config_pkg.pkb`, 17 in `dcm_portal_pkg.pkb`): each calls `dcm_log_pkg.log_error` (directly or through `log_unexpected`, which passes `dbms_utility.format_error_backtrace`) and then `raise;` (script check). Named exceptions in the specs: `e_config_param_missing`, `e_config_param_wrong_type`, `e_row_changed`, and the others in `dcm_portal_pkg.pks`. Tests DB-20, DB-21. | Nayan Dabhi | 2026-12-02 |
| 16 | No `dbms_output`; no unapproved autonomous transactions | DOUBTFUL | No `dbms_output` in `packages/` or `ddl/`. It is used only in `tests/phase_01_tests.sql` (test script, not production code). `dcm_log_pkg.log_error` uses `pragma autonomous_transaction` with a commit (`dcm_log_pkg.pkb` lines 11 and 28). The spec comment calls it an approved case, but no approval is recorded. See doubt D1. | Nayan Dabhi | 2026-12-02 |
| 17 | Formatting: lowercase, 3-space indent, at most 120 characters, one column per line | OK | Script check on `packages/`, `ddl/tables/`, `data/`, `install/`, `tests/`: no line over 120 characters, no tab characters, no upper-case keywords in code (string literals and comments excepted). | Nayan Dabhi | 2026-12-02 |

## 2. Exemptions used by phase 01

| Table | Exempt from | Where recorded |
|---|---|---|
| `dcm_activity_log` | business unique key, audit columns | CLAUDE.md section 5, D-009 |
| `dcm_error_log` | business unique key, audit columns | CLAUDE.md section 5, D-009 |

## 3. Doubts for the reviewer

| Id | Item | Doubt | Suggested resolution | Decision |
|---|---|---|---|---|
| D1 | 16 | `dcm_log_pkg.log_error` is an autonomous transaction with its own commit, so the error row survives a rollback of the caller. The standard calls for approval of autonomous transactions. The spec comment says "approved case: logging" but there is no entry in `docs/decision-log.md`. | Reviewer or team lead approves it, and a decision (D-0xx) is added. Alternative: remove the autonomous transaction (error rows would then be lost on rollback). | Approved as is (D-016). Standard section 6.6 names logging as the usual approved case. |
| D2 | 13 | Seed scripts are one `merge` per row (367 statements), not one set-based statement per table. | Accept: they are re-runnable data scripts, not production logic, and the row counts are small. | Accepted: re-runnable data scripts, small row counts. |
| D3 | 8 | `dcm_portal_pkg.pkb` line 397 orders by `case when up.app_id is null then 2 else 1 end`. The 1 and 2 are sort ranks, not business values, but they are literals in logic. | Accept, or replace them with named constants. | Accepted: sort ranks, not business values. |
| D4 | 8 | `ddl/tables/dcm_app.sql` has column defaults `'home'` (`home_page_alias`) and `'Y'` (`is_active`); other tables have similar defaults and check constraints with `'Y'`/`'N'` and the colour pattern `^#[0-9a-fA-F]{6}$`. They are in DDL, not in logic, and they define the data model. | Accept as data model definition, or move the default page alias to `dcm_config_param`. | Accepted: data model definition in DDL. |
| D5 | 8 | `install_phase_01.sql` raises `-20900` as a literal in its final check block. It is an install script, not a package. | Accept. | Accepted: install script, not a package. |

## 4. Reviewer sign-off

| Field | Value |
|---|---|
| Reviewer name | Nayan Dabhi, project lead |
| Date | 2026-12-02 |
| Decision (accept / return) | Accept |
| Decisions on D1 to D5 | D1 approved as is (D-016); D2, D3, D4, D5 accepted as proposed |
| Comments | None |

DB-23 is PASS in `test-results.md` and the review item is ticked in the phase README.
