# Phase 02 - Review checklist (code review of the master application)

Source: section 8 "Code review checklist" of `docs/standards/oracle-plsql-apex-coding-standards.pdf` (same 17 items as phase 01).
Scope: every file of phase 02:
- database: `ddl/changes/phase_02_dcm_user_login.sql`, `data/dcm_config_param_phase_02_data.sql`, new package `dcm_auth_pkg` (spec and body),
  changed packages `dcm_portal_pkg` and `dcm_config_pkg` (spec and body), `install/install_phase_02_db.sql`, `skip_change.sql`,
  `set_initial_passwords.sql`, `dev_set_test_logo.sql`, `dev_remove_test_logo.sql`, `tests/phase_02_db_tests.sql`, `tests/phase_01_tests.sql`;
- APEXlang: `apex/dcm-master/` (1100), `apex/dcm-fin/` (1110), `apex/dcm-inv/` (1112);
- static file `assets/css/dcm-theme.css`.

**Status of the review: PASS. Signed by Nayan Dabhi (project lead) on 2026-12-03.** The author's self-check below was done on 2026-12-03 by
Claude Code (an AI tool, author of the code) and is evidence for the reviewer. The reviewer accepted all 17 items and decided the doubts D1 to D5
(sections 3 and 4).

Self-check legend: **OK** = evidence found, nothing doubtful. **DOUBTFUL** = evidence found but the reviewer should decide (section 3).
**N/A** = the phase adds nothing of that kind (reason given).

## 1. Checklist

### Data model

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 1 | Every table has a named primary key on a sequence-backed `id` | N/A | Phase 02 creates no table. `dcm_user` (phase 01) is changed only by `ddl/changes/phase_02_dcm_user_login.sql` (9 columns, 4 constraints); its key is untouched. | Nayan Dabhi | 2026-12-03 |
| 2 | Every business table has a named unique key on its business identifier | N/A | No new table; the `dcm_user` business key `user_name` is unchanged (phase 01 test DB-04 still passes in the regression). | Nayan Dabhi | 2026-12-03 |
| 3 | Every foreign key is a named constraint with a supporting index | N/A | No new foreign key; the change script says so in its header ("Index map: no foreign key is added"). Phase 01 test DB-03 passes in the regression. | Nayan Dabhi | 2026-12-03 |
| 4 | Audit columns and `row_version` present, or the table is on the exemption list | OK | `dcm_user` keeps its 5 audit columns and the `dcm_user_biu` trigger; the change script does not touch them (README 4.3: every counter update raises `row_version`, accepted). No exemption is added. | Nayan Dabhi | 2026-12-03 |
| 5 | Every table and column has a comment; index map at the top of the script | OK | The change script has 9 `comment on column` statements for the 9 new columns and the index-map line in its header. Test DB2-05: every `dcm_user` column has a comment. Test DB-05 (regression): every DCM table and column. | Nayan Dabhi | 2026-12-03 |
| 6 | Syntax matches the confirmed target Oracle version | OK | Target 19c (D-013). All 91 DCM objects are valid on 19.33.0.1.0 (DB2-06, DB-02). `standard_hash` is used as `select ... into ... from dual` (PL/SQL on 19c). No `dbms_crypto`, no 21c/23ai syntax. The APEXlang applications import on APEX 26.1.5 ("Import successful.", Run 6). | Nayan Dabhi | 2026-12-03 |

### Logic

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 7 | No surrogate id literals or id-based decisions in logic | OK | Grep `id = <number>` in `database/packages/*.pkb`: no hit. Package code works with `user_name`, `app_code`, `param_code` and resolves ids inside the query. The only application id in the APEX source is the master id 1100 inside `subscription { master: @/1100/... }`, which APEXlang requires (D-022). | Nayan Dabhi | 2026-12-03 |
| 8 | No hardcoded rates, limits, emails, URLs, paths or error numbers; values come from configuration or named constants | DOUBTFUL | Limits, rounds, lock minutes and password rules come from `dcm_config_param` (7 new codes, `dcm_config_param_phase_02_data.sql`) through `dcm_config_pkg`; error numbers are `co_err_*`; `Y`/`N` are `co_yes`/`co_no`; algorithm names, regular expressions and the dummy salt are `co_*` constants (`dcm_auth_pkg.pkb` lines 5-24). Doubts D1 and D2 (page numbers and message texts). | Nayan Dabhi | 2026-12-03 |
| 9 | Business logic is in packages; APEX processes are thin | DOUBTFUL | Every process calls a package (`dcm_auth_pkg`, `dcm_portal_pkg`). Two small pieces of code live in the applications: the login wrapper `dcm_authenticate` and the page alias/title lookup in `DCM_RECORD_PAGE_VISIT` (a select on `apex_application_pages`, APEX metadata, not business data). Doubt D2. | Nayan Dabhi | 2026-12-03 |
| 10 | No standalone procedures or functions; no public globals | OK | Only 4 packages hold code; `dcm_auth_pkg.pks` declares functions, procedures, `co_*` constants and `e_*` exceptions only. `user_objects` for `DCM%` shows no standalone PROCEDURE or FUNCTION (91 objects, 0 invalid). Package-level variables are private (`g_*`). The login wrapper in the application is an anonymous block inside the scheme, not a database object. | Nayan Dabhi | 2026-12-03 |

### SQL and PL/SQL

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 11 | Naming and file conventions followed (section 2) | OK | File names equal object names, lowercase (`packages/dcm_auth_pkg.pks`/`.pkb`, `ddl/changes/phase_02_dcm_user_login.sql`). New constraints `dcm_ck_user_is_locked`, `dcm_ck_user_must_change_password`, `dcm_ck_user_failed_login_count`, `dcm_ck_user_password_set` (test DB2-02). Declarations in the packages use `p_`, `l_`, `co_`, `g_`, `e_` (grep: only record fields lack a prefix, which is allowed). No quoted identifiers. APEXlang aliases are upper case (D-017, D-018); folders are lower case. | Nayan Dabhi | 2026-12-03 |
| 12 | No `select *`; explicit insert columns; ANSI joins; aliased, qualified columns; `exists` for existence checks; `coalesce` not `nvl` | OK | Grep over `database/packages/*.pk?` and `apex/**/*.apx`: no `select *`, no `nvl`, no `(+)`. The seed file merges on `param_code` with a column list. | Nayan Dabhi | 2026-12-03 |
| 13 | Set-based SQL or bulk collect / forall for volume; no commits in loops | DOUBTFUL | No commit in any loop. `dcm_auth_pkg.hash_password` calls `select standard_hash(...) into ... from dual` once per round in a loop of `PASSWORD_HASH_ROUNDS` (20 000), so 20 000 SQL context switches per login check (0.33 to 0.39 s measured). Doubt D4. | Nayan Dabhi | 2026-12-03 |
| 14 | Bind variables in all dynamic SQL | OK | No dynamic SQL in the packages (grep `execute immediate`, `dbms_sql`: no hit). APEX snippets use bind variables (`:APP_USER`, `:APP_PAGE_ID`, `:APP_ID`). | Nayan Dabhi | 2026-12-03 |
| 15 | Named exceptions; unexpected errors logged with backtrace and re-raised; no `when others then null` | OK | `dcm_auth_pkg.pkb` has 8 `when others` handlers, all call `log_unexpected` (message, `format_error_backtrace`) and `raise;`. `dcm_portal_pkg.record_page_visit` is the one approved exception that logs and does not raise (D-026, comment in the code); the APEX process `DCM_RECORD_PAGE_VISIT` also logs and does not raise, for the same reason. Named exceptions: `e_password_rule_violated`, `e_user_not_found`, `e_wrong_old_password` and others in `dcm_auth_pkg.pks`. Tests MA-26, MA-30, MA-35, MA-39, MA-23.6, MA-23.8, MA-14 (browser). | Nayan Dabhi | 2026-12-03 |
| 16 | No `dbms_output`; no unapproved autonomous transactions | OK | No `dbms_output` in `packages/` (test MA-32d; grep). It is used only in the test and install scripts. Autonomous transactions: `dcm_log_pkg.log_error` (approved, D-016) and two private procedures of `dcm_auth_pkg`, `record_failure` and `reset_counter` (approved, D-031, D-038). Test MA-32e proves that these are the only commits: none in the portal and config packages. | Nayan Dabhi | 2026-12-03 |
| 17 | Formatting: lowercase, 3-space indent, at most 120 characters, one column per line | DOUBTFUL | Script check on every file under `database/` (packages, change script, seed, install, dev, tests): no line over 120 characters, no tab. Upper-case SQL keywords: none in the packages (grep). In the APEXlang sources 12 lines are longer than 120 characters (single-line `plsqlExpression` and `customHtml` values, see D3). | Nayan Dabhi | 2026-12-03 |

## 2. Exemptions used by phase 02

| Table | Exempt from | Where recorded |
|---|---|---|
| none new | Phase 02 adds no table. `dcm_activity_log` and `dcm_error_log` keep the phase 01 exemption. | CLAUDE.md section 5, D-009 |

## 3. Doubts for the reviewer

| Id | Item | Doubt | Suggested resolution | Decision |
|---|---|---|---|---|
| D1 | 8 | Message texts are literals in code: "Invalid username or password." (login wrapper), "You are not allowed to use this application." (authorization scheme) and the `raise_application_error` texts in `dcm_auth_pkg`. They are user messages, not business values. | Accept. A message table or APEX text messages may come with the later multi-language question, not now. | Accepted: user messages stay as literals for now; APEX text messages if multi-language comes. |
| D2 | 8, 9 | The APEX conditions name the page numbers 9998 (change password) and 9999 (login) (`DCM_FORCE_PASSWORD_CHANGE`, `DCM_RECORD_PAGE_VISIT`), and the visit process reads the page alias and title from `apex_application_pages` inside the application. CLAUDE.md section 7 says links use page aliases and no business SQL in pages. | Accept: 9998 and 9999 are fixed technical pages of the application template (D-032, D-040), and the lookup reads APEX metadata, not business data. Alternative: compare with the page aliases through a package function. | Accepted: pages 9998 and 9999 are fixed technical pages of the application template. |
| D3 | 17 | 12 lines in the APEX sources exceed 120 characters (conditions in `app-processes.apx`, the header computation, the authorization). APEXlang takes these as one-line values. One of them was lengthened today by the Q21 condition (D-044). In addition, five scratch files of spike S2 (`database/install/tmp/claude-1000/.../deployments/default.json`) were committed by mistake in `84ec5b6`. | Accept the long APEXlang lines unless a multi-line form is allowed. `git rm -r database/install/tmp` (needs the project lead's go-ahead; not done by the author). | Accepted for the long APEXlang lines. Scratch files removed (`git rm -r database/install/tmp`) and `database/install/tmp/` added to `.gitignore` (D-045). |
| D4 | 13 | The password hash is a chain of 20 000 single-row selects (option A, D-030). It is slow by design (0.35 s) and not set-based. | Accept for DEV; option B (PBKDF2 on `dbms_crypto`, after the client grant) replaces it before TEST and PROD (D-030). | Accepted for DEV; option B (`dbms_crypto`) replaces it before TEST and PROD (D-030). |
| D5 | 8 | `dcm_auth_pkg.co_dummy_salt` is a fixed salt used to do the same hashing work for an unknown user as for a known one (same answer, same time). It is not a secret. | Accept, with the comment that already sits in the package. | Accepted with the existing comment. |

## 4. Reviewer sign-off

| Field | Value |
|---|---|
| Reviewer name | Nayan Dabhi, project lead |
| Date | 2026-12-03 |
| Decision (accept / return) | Accept |
| Decisions on D1 to D5 | All accepted as proposed; for D3 the scratch files are removed and ignored (D-045) |
| Comments | README reviewed and confirmed. The `dbms_crypto` grant request does not block Phase 02; moved to Phase 08 (D-045). |

The review is PASS and the README exit criterion is ticked. Phase 02 was closed on 2026-12-03.
