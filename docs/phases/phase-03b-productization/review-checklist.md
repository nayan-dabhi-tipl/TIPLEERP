# Phase 03b - Review checklist (productization foundation)

For the project lead (T47). Prepared by Claude Code (author of the code) on 2026-12-04 from Run B3 in `test-results.md`. **Status of the review: CLOSED on 2026-12-04, PASS WITH CONDITIONS** (after the RETURN of the same day: DEF-03b-01 fixed, DEF-03b-02 closed as by design; Run B4).
Legend: **OK** = evidence found; **DOUBTFUL** = evidence found but you should decide (section 2).

## 1. Checklist
| # | Item | Self-check | Evidence |
|---|---|---|---|
| 1 | Ownership rules (D-087): every core object starts with `ptl_`; core scripts touch only `ptl_` objects; no client object referenced by core | OK | C-01 27 files 0 violations; C-02 161 dependencies 0 violations; C-03 0 foreign objects changed |
| 2 | Registry: every table has a class (R, K, L, C, T) | OK | C-05 16 tables, 25 registry rows, 0 problems |
| 3 | Hardcoding list H-01 to H-14 closed | OK (H-14 UI text stays neutral English, doubt D3) | C-09 core clean 0 hits; README section 5 |
| 4 | Upgrade rules (5.2): tables of client data never dropped, truncated, recreated or overwritten by an upgrade | OK | C-06 lint, upgrade proof 16 of 16 (client data unchanged, planted update refused), C-07 13 tables equal |
| 5 | One path for fresh install and upgrade; applied scripts recorded once with checksum; an edited applied script is refused | OK | 60 `ptl_install_version` rows, runner "nothing pending", `check_upgrade_core.sh`, `core_tests` IV-01 to IV-03 |
| 6 | Install from zero and restore rehearsed | OK | T42: uninstall, install, demo, client, restore; business snapshot equal, 0 invalid, smoke 55 PASS |
| 7 | Rollback tested | OK | backup `20261204-075948` verified 244 of 244 files; restore tool exercised on the real schema (T42) |
| 8 | Identity seam: no direct `APP_USER` read in core code | OK | PB-19, `check_identity.js` 4 PASS |
| 9 | Quality: axe 0, no CSP event, Lighthouse A11y 100, BP 100, SEO 63 (is-crawlable only), layout 58/100/203/301/460 | OK | Run B2 (T45) |
| 10 | Guides: install guide and developer guide skeletons; every command was run in this phase; every link and path exists | OK | `check_docs_links.py` PASS; T43 |
| 11 | CLAUDE.md and living documents match the built state; old names only in history, mapping notes in place | OK | T44; rename dry run 0 files, 0 uncovered lines |
| 12 | No secrets in git: `git grep -i -E 'password\|secret'` reviewed | OK | hits are code (parameter and column names, prompts); no literal secret value, no wallet, `.env` or key file tracked (T46 review) |
| 13 | Database and browser regression equal to the baseline | OK | scripts 24 + 48 + 26 + 26 PASS, smoke 55 PASS, counts equal baseline except `ptl_config_param` 22 to 26 (four parameters added in this phase: PORTAL_TITLE, LOGIN_HEADLINE, LOGIN_TEXT, PORTAL_BASE_URL) |
| 14 | Access control in a real browser: every imported application x every sample user equals `ptl_role_app`; a second sign-in in one APEX session cannot inherit the earlier user's identity or authorization results | OK | `check_access.js` 30 PASS; fails 8 when the old computation is planted; DEF-03b-01, D-109 |

Reviewer: Nayan Dabhi  Date: 2026-12-04  Decision: PASS WITH CONDITIONS (C1: D2 - restore_client_data.py must not be run on TEST/PROD until its guard is added in 03d; C2: D9 - session fixation fix planned in 03c)

## 2. Doubts for the project lead
| # | Doubt | Proposal |
|---|---|---|
| D1 | C-08 (hook allow-list) is not built: there is no hook registry before Phase 03d. `check_core.sh` prints SKIPPED. | Accept; implement with 03d |
| D2 | `restore_client_data.py --replace` deletes the rows of the 13 client tables before loading the backup. It is meant for a freshly installed schema and has no guard that proves the schema is fresh. | Accept for now (development tool, needs a backup folder); add a guard (refuse when any client table holds a non-seed row) in 03d |
| D3 | UI texts in `ptl_portal_ui_pkg` are neutral English constants (H-14); no text table. | Accept (Q61) |
| D4 | The test environment shows short network errors (ORA-17868 name resolution, browser navigation timeouts) about once per full run; a repeat run passes. Seen again in T46 (proof, C-07 snapshot, check_login). The tools now retry where it was safe. | Accept; none of them was a portal fault (the portal answered in under 0.3 s) |
| D5 | The sign-in of the four temporary `ZZT42_*` users was not tested one by one after the restore (their password hash columns are proven equal; the administrator sign-in works with the restored hash). | Accept |
| D6 | SQLcl 26.x is needed for APEX validate, import and export (C-04, install_apex); 25.4 is enough for the database scripts. | Accept; stated in the Install Guide |
| D7 | `uninstall_core.sql` is a development tool and must never be run on a client system without a backup. | Accept; it refuses without `YES` and, with client rows, without `force` |
| D8 | Authorization results are cached per session (`perSession`) and are reset at every sign-in; a role change takes effect at the next sign-in, not in the middle of a session. Evaluating on every request is possible (one more database call per request). | Accept for now; decide in 03c |
| D9 | DEF-03b-01 showed that signing in again keeps the same APEX session id (session fixation risk). | Do not fix in 03b; evaluate APEX 26.1 options and fix in 03c (or Phase 08 security). |

## 3. Decisions of the project lead (2026-12-04)
PASS WITH CONDITIONS. Doubts D1, D3 to D8: accepted as proposed. **C1** (from D2): `restore_client_data.py` must not be run on TEST or PROD until its guard is added in Phase 03d. **C2** (from D9): the session fixation fix is planned in Phase 03c. Browser pass (T47): RAHUL, PRIYA, AMIT, DCM_ADMIN and the user switch in one session as expected, console clean, install guide understandable.
