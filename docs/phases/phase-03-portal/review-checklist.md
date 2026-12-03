# Phase 03 - Review checklist (code review of the portal)

**DRAFT - not signed.** Source: section 8 "Code review checklist" of `docs/standards/oracle-plsql-apex-coding-standards.pdf` (same 17 items as phases 01 and 02).
Scope: every file of phase 03:
- database: `data/dcm_config_param_phase_03_data.sql`, `data/dcm_theme_token_data.sql`, `data/dcm_theme_token_phase_03_data.sql`, views `ddl/views/dcm_user_app_v.sql`,
  `dcm_user_menu_v.sql`, `dcm_recent_page_v.sql`, `dcm_most_used_app_v.sql`, package `dcm_portal_ui_pkg` (spec and body), `install/install_phase_03_db.sql`,
  `tests/phase_03_db_tests.sql`, `tests/phase_03_xss_setup.sql`, `tests/phase_03_xss_cleanup.sql` (DEV only, browser test PO-47);
- APEXlang: `apex/dcm-portal/` (1101), and the changes in `apex/dcm-master/` (1100), `apex/dcm-fin/` (1110), `apex/dcm-inv/` (1112): sign-in page, static files,
  application processes, authorization `dcm-is-active-user`, 26 placeholder pages and the build option `DCM_PLACEHOLDER`;
- static files: `assets/css/portal.css`, `assets/css/dcm-login.css`, `assets/js/portal.js`, `assets/dist/*`, `assets/fonts/`; tools `tools/build-assets.sh`,
  `tools/generate_placeholder_pages.py`.

**Status of the review: OPEN. Reviewer and date are blank.** The author's self-check below was prepared on 2026-12-03 by Claude Code (an AI tool, author of the code)
and is evidence for the reviewer; it was not re-run after the browser tests of the run sheet, so the reviewer or the author updates it if a test changes the code.

Self-check legend: **OK** = evidence found, nothing doubtful. **DOUBTFUL** = evidence found but the reviewer should decide (section 3).
**N/A** = the phase adds nothing of that kind (reason given).

## 1. Checklist

### Data model

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 1 | Every table has a named primary key on a sequence-backed `id` | N/A | Phase 03 creates no table. It adds four views and data scripts. | | |
| 2 | Every business table has a named unique key on its business identifier | N/A | No new table. The seed scripts merge on `param_code` and `token_code` (existing unique keys). | | |
| 3 | Every foreign key is a named constraint with a supporting index | N/A | No new foreign key. Phase 01 test DB-03 passes in the regression. | | |
| 4 | Audit columns and `row_version` present, or the table is on the exemption list | N/A | No new table. The two XSS test scripts update 4 rows of existing tables; their audit triggers run as usual and the cleanup restores the values. | | |
| 5 | Every table and column has a comment; index map at the top of the script | OK | The four views are documented in their file header (columns, source functions). Test PO-05 and phase 01 DB-05 pass in the regression. | | |
| 6 | Syntax matches the confirmed target Oracle version | OK | Target 19c (D-013). 0 invalid DCM objects on 19.33.0.1.0 after the install (`phase_03_db_tests.sql` PO-05a). `json_table` with `nested path` is 12.1 syntax; no 21c/23ai syntax. The four applications import on APEX 26.1.5. | | |

### Logic

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 7 | No surrogate id literals or id-based decisions in logic | OK | Greps over `dcm_portal_ui_pkg.pkb` and the views: no `id = <number>`. Logic uses `app_code`, `user_name`, `menu_code`. The XSS scripts find rows by business key. Application ids appear only in `subscription` lines, as required by APEXlang (D-022). | | |
| 8 | No hardcoded rates, limits, emails, URLs, paths or error numbers; values come from configuration or named constants | DOUBTFUL | Limits come from `dcm_config_param` (`RECENT_PAGE_COUNT`, `MOST_USED_APP_COUNT`, `SEARCH_MAX_RESULTS`, `SEARCH_MIN_CHARS`, `GREETING_AFTERNOON_HOUR`, `GREETING_EVENING_HOUR`) through `dcm_config_pkg`. Presentation constants (`co_login_icon_count` 18, `co_bar_steps_total` 20, time units) are `co_` constants in the package body. Doubts D1 and D2. | | |
| 9 | Business logic is in packages; APEX processes are thin | OK | Page 1 regions call one `dcm_portal_ui_pkg` function each; the reset-preferences process calls `dcm_portal_pkg.reset_menu_pref`; the sign-in process calls the Phase 02 wrapper. No business SQL in any page source (PO-10). The markup is built in the package (route R3, D-063). | | |
| 10 | No standalone procedures or functions; no public globals | OK | Only the package `dcm_portal_ui_pkg` holds new code; `user_objects` for `DCM%` shows no standalone PROCEDURE or FUNCTION. Package-level variables are private. The spec holds functions, procedures and documentation only. | | |

### SQL and PL/SQL

| # | Item | Self-check | Evidence per file | Reviewer | Date |
|---|---|---|---|---|---|
| 11 | Naming and file conventions followed (section 2) | OK | File names equal object names, lowercase (`dcm_portal_ui_pkg.pks`/`.pkb`, `dcm_user_app_v.sql`). Views end in `_v`. APEXlang aliases upper case (D-017, D-018), folders lower case. Static files carry the version in the name (`portal.1.1.0.min.css`). No quoted identifiers. | | |
| 12 | No `select *`; explicit insert columns; ANSI joins; aliased, qualified columns; `exists` for existence checks; `coalesce` not `nvl` | OK | Grep over `dcm_portal_ui_pkg.pk?`, the four views, the seed scripts, the test scripts and `apex/dcm-portal`: no `select *`, no `nvl`, no `(+)`. Seeds merge with column lists. | | |
| 13 | Set-based SQL or bulk collect / forall for volume; no commits in loops | OK | The views are single `json_table` queries; the region functions read the views once and build the text with `apex_string`/`clob` appends in cursor loops over at most 30 applications and 280 menus (DCM_ADMIN). No commit in the package (test PO-05). Server time for 30 applications is measured in PO-52. | | |
| 14 | Bind variables in all dynamic SQL | OK | No dynamic SQL in `dcm_portal_ui_pkg` (grep `execute immediate`, `dbms_sql`: no hit). APEX snippets use bind variables (`:APP_USER`). | | |
| 15 | Named exceptions; unexpected errors logged with backtrace and re-raised; no `when others then null` | OK | Every `when others` in `dcm_portal_ui_pkg.pkb` (11 handlers) calls `log_unexpected` (which uses `dcm_log_pkg.log_error`) and `raise;`. No `when others then null`. | | |
| 16 | No `dbms_output`; no unapproved autonomous transactions | OK | No `dbms_output` and no `commit` in `dcm_portal_ui_pkg` (grep; test PO-05). `dbms_output` appears only in test and install scripts. The only autonomous transaction is the approved `dcm_log_pkg.log_error` (D-016). | | |
| 17 | Formatting: lowercase, 3-space indent, at most 120 characters, one column per line | DOUBTFUL | Script check on every file under `database/` for phase 03: no tab, no line over 120 characters except one comment line (line 4) of `dcm_portal_ui_pkg.pks` (125 characters). In the APEXlang sources of `apex/dcm-portal` 2 lines are longer than 120 characters (single-line values). `assets/css/portal.css` has long lines (one rule per line, ported from the wireframe; the minified file is what runs). Doubt D3. | | |

### Phase 03 rules not in the 17 items (D-046)

| # | Item | Self-check | Evidence | Reviewer | Date |
|---|---|---|---|---|---|
| 18 | No Static Content region; no HTML in page sources | OK | Test PO-10 and PO-74 (Run 3, App Builder): five regions on page 1, none of type Static Content. | | |
| 19 | No inline CSS or JS; CSP without `unsafe-inline`; no CSP violation | OK | PO-13, PO-44, PO-45 (Run 1, Run 2): 0 `style=`, 0 `<style>`, inline scripts only with the nonce, 0 handlers, 0 violation events, 0 console errors. Browser console check of the project lead: run sheet. | | |
| 20 | All output escaped; no sensitive data in URLs | DOUBTFUL | `apex_escape` on every value in the package (database test PO-05g with hostile strings). The real-browser check with XSS strings is run sheet step 13 (PO-47) and is not done yet. Doubt D4. | | |
| 21 | No external host, no CDN, fonts self-hosted with their licence | OK | PO-12, PO-15, PO-17 (Run 1). | | |

## 2. Exemptions used by phase 03

| Table | Exempt from | Where recorded |
|---|---|---|
| none new | Phase 03 adds no table. `dcm_activity_log` and `dcm_error_log` keep the phase 01 exemption. | CLAUDE.md section 5, D-009 |

## 3. Doubts for the reviewer

| Id | Item | Doubt | Suggested resolution | Decision |
|---|---|---|---|---|
| D1 | 8 | The texts of the wireframe ("Good morning", "No recent pages yet.", "No menu found in your applications.", button names) are literals in `dcm_portal_ui_pkg`. They are user messages, not business values (same as D1 of phase 02). | Accept; text messages come with the multi-language question if it is ever asked. | |
| D2 | 8 | Presentation constants `co_login_icon_count` (18) and `co_bar_steps_total` (20) are `co_` constants in the package body, not rows of `dcm_config_param`. They shape the markup, not the business rules. | Accept as named constants, or move to `dcm_config_param` if the reviewer wants every number configurable. | |
| D3 | 17 | One comment line of 125 characters in `dcm_portal_ui_pkg.pks`, two long lines in the APEXlang sources and the long source lines of `portal.css` (D3 of phase 02 accepted long APEXlang lines). | Shorten the comment line (docs only); accept the others. | |
| D4 | 20 | The real-browser XSS check (PO-47) has not been run yet. | Leave the item open until step 13 of the run sheet is PASS, then accept. | |
| D5 | rule 1 of D-046 | Five regions of `HOME`, the header and the sign-in brand panel are generated by package functions (route R3) because the built-in components could not match the wireframe (README 15.1, 5.1). Approved as an exception in D-063. | Accept; revisit in a later phase if native components become usable (README 15.5). | |

## 4. Reviewer sign-off

| Field | Value |
|---|---|
| Reviewer name | |
| Date | |
| Decision (accept / return) | |
| Decisions on D1 to D5 | |
| Comments | |

When the review is PASS the README exit criterion "review checklist signed" is ticked and the phase can be closed (all tests of `test-plan.md` PASS first).
