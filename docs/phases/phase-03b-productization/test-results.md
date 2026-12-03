# Phase 03b - Test results

## Run B0 - baseline on the unchanged build (old prefix `dcm_`), 2026-12-03

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), `tools/test/run_smoke.js` (headless Chrome 158, puppeteer-core, axe-core 4.10.2), SQLcl for the database scripts |
| Environment | DEV, Autonomous Database 19.33, workspace TIPLERP, applications 1100, 1101, 1110, 1112; temporary users `ZZ<run>_RAHUL`, `_PRIYA`, `_AMIT`, `_DCM_ADMIN` (roles copied, one random password, shredded at the end) |
| Row counts | snapshot `b0` before; after every run (suite S and the database scripts) `counts.sh compare b0`: **no difference** (24 table lines, objects by type, 0 invalid) |

### First run (before the heading fix): 53 PASS, 2 FAIL
Both failures: axe rule `page-has-heading-one` on a FIN and an INV menu page (admin user). The shells had no `h1` (region titles are `h2`). Phase 03 never ran axe on the shells (only on the portal). Fixed by D-104 (region template option `js-headingLevel-1` on 32 pages of `DCM-FIN` and `DCM-INV`, placeholder generator updated, both applications re-imported with `tools/apex_import.sh`).

### Final run (after the fix): suite S 55 PASS, 0 FAIL
| Check (per user RAHUL, PRIYA, AMIT, DCM_ADMIN) | Result |
|---|---|
| Tile count equals the database count (10 / 5 / 20 / 30) | PASS |
| Greeting present; Quick access present | PASS |
| Hover on a tile switches the panel (users with more than one tile) | PASS |
| No `securitypolicyviolation` event on the landing page and on each menu page | PASS |
| Server HTML: no `<style>`, no `style=`, no inline handler, no `<script>` without nonce | PASS |
| FIN menu page opens for the users granted FIN; users without FIN do not see FIN | PASS |
| INV menu page opens | PASS |
| Sign out ends the session | PASS |
| No browser console error | PASS |
| Admin: region heights at 1366 wide, no history: header 58, greeting 100, strip 203, Quick access 301, menus 460 (tolerance 4 px) | PASS (exact) |
| Admin: axe-core 0 violations on landing, FIN menu page and INV menu page | PASS |
| Temporary users removed | PASS (0 left) |

### Database scripts
| Script | PASS | FAIL |
|---|---|---|
| `phase_01_tests.sql` | 24 | 0 |
| `phase_02_db_tests.sql` | 48 | 0 |
| `phase_03_db_tests.sql` | 26 | 0 |

Total 98 PASS, 0 FAIL (equals `baseline.md`).

### Notes
- The cloud host name sometimes fails to resolve for a moment (ORA-17868, temporary failure in name resolution); `tools/test/lib/db.js` now retries that one error (up to 6 times).
- `tools/apex_import.sh` needs SQLcl 26.x (`PTL_SQLCL` set to the VS Code extension's `sql`); the 25.4 in `~/oracle/dbhome` has no `apex validate`.

## Run B1a - renamed database scripts on the `ptl_` objects, 2026-12-03

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), SQLcl 25.4 |
| Environment | DEV; `ptl_` objects installed next to the `dcm_` objects (T15); the applications still use `dcm_` |
| Row counts | snapshot `t16` (both prefixes, 39 lines) before; compare after: **no difference** |

| Script | PASS | FAIL |
|---|---|---|
| `phase_01_tests.sql` | 24 | 0 |
| `phase_02_db_tests.sql` | 48 | 0 |
| `phase_03_db_tests.sql` | 26 | 0 |

Total 98 PASS, 0 FAIL (equals Run B0). Invalid objects in the schema: 0.
