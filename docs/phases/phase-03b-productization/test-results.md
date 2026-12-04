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

## Run B1b - data migration `dcm_` to `ptl_` (T17), 2026-12-03

`database/install/migrate_dcm_to_ptl.sql` then `database/tests/migration_dcm_to_ptl_check.sql`: **21 PASS, 0 FAIL**.

| Table | Rows `dcm_` | Rows `ptl_` | Hash |
|---|---|---|---|
| activity_log | 50 | 50 | equal |
| app | 30 | 30 | equal (alias mapped `DCM-<CODE>` to `DEMO-<CODE>` on the source side) |
| brand_asset | 1 | 1 | equal |
| config_param | 22 | 22 | equal (`PORTAL_APP_ALIAS` mapped to `PTL-PORTAL`) |
| error_log | 2 | 2 | equal |
| menu | 280 | 280 | equal |
| menu_category | 5 | 5 | equal |
| menu_display | 3 | 3 | equal |
| menu_position | 3 | 3 | equal |
| role | 4 | 4 | equal |
| role_app | 65 | 65 | equal |
| theme_token | 26 | 26 | equal (`css_variable` mapped `--dcm-` to `--ptl-`) |
| user | 4 | 4 | equal; password hash, salt and rounds equal for 4 of 4 |
| user_pref | 0 | 0 | equal |
| user_role | 4 | 4 | equal |

Also PASS: all 15 `ptl_` sequences above the maximum id; 0 invalid objects; 13 audit triggers enabled; no alias starts with `DCM-`. A run without argument is refused (ORA-20910) while `ptl_user` holds password hashes; `FORCE` repeats it with the same result. After the migration the three database scripts give 24 + 48 + 26 PASS, and the counts compare (both prefixes) shows no difference.

## Run B1c - smoke suite S on the renamed system (T19), 2026-12-03
(The task text calls this "Run B1b"; B1b was already used for the data migration, so it is B1c.)

| Item | Value |
|---|---|
| Tester | Claude Code, `tools/test/run_smoke.js --label b1` (headless Chrome 158, axe-core 4.10.2) |
| Environment | DEV; applications PTL-MASTER 1100, PTL-PORTAL 1101, DEMO-FIN 1110, DEMO-INV 1112 on the `ptl_` objects (static files 1.3.0) |
| Row counts | snapshot `t19` before and compare after: **no difference** |

**Result: 55 PASS, 0 FAIL, identical to Run B0** (same checks: tile counts 10 / 5 / 20 / 30, greeting, Quick access, hover, 0 CSP events, server HTML without inline code, admin region heights 58 / 100 / 203 / 301 / 460, axe-core 0 violations on landing, FIN and INV pages, sign-out, 0 console errors, temporary users removed).

**HTML check:** the signed-in portal page (139,672 bytes) contains 3 occurrences of "dcm", all client brand text or test data: the meta description "DCM ERP portal ..." (hardcoding H-02, removed in T24), the brand badge and company name "DCM" / "DCM Shriram" (client data in `ptl_config_param`, moves to client data in T23), and the name of the temporary user `ZZ...DCM_ADMIN` (copied from the sample user). No `dcm_` or `dcm-` identifier, class, file name or alias remains.

## Run B1d - after dropping the old `dcm_` objects (T20), 2026-12-03

| Item | Value |
|---|---|
| Preconditions checked | backup `~/dcm-backups/20261203-165620` (LATEST): `sha256sum -c MANIFEST.sha256` 238 of 238 OK; its `row_counts.csv` equals the `dcm_` counts of snapshot `t19` (15 tables); T17 comparison recorded (21 PASS); T19 PASS; `grep -rIl dcm_ apex database assets` lists only the two one-time migration scripts; a fresh export of the four applications contains no `dcm_` or `dcm-` text (149 files); no `ptl_` object depends on a `dcm_` object |
| Action | `tools/dev/drop_prefix.sql dcm`: 52 statements (4 views, 5 packages, 13 triggers, 15 tables with purge, 15 sequences) |
| Final inventory | `DCM%` objects: 0; recycle bin: 0 `DCM%`; other objects: `DBTOOLS$MCP_LOG` and its identity sequence only; `ptl_`: 15 tables, 15 sequences, 13 triggers, 4 views, 5 packages and 5 bodies, 60 constraints, 40 indexes (equal to T15 / T17); invalid objects 0 |
| Database scripts | 24 + 48 + 26 = 98 PASS, 0 FAIL |
| Smoke suite S | 55 PASS, 0 FAIL (the first attempt aborted after 44 checks with a Chrome "Target closed" error, a transient browser crash; the temporary users were cleaned and the repeated run passed 55 of 55) |
| Row counts | snapshot `t20` after the drop; compare after the database scripts and after each smoke run: no difference |

`database/tests/migration_dcm_to_ptl_check.sql` can no longer run (its source tables are gone); its result is recorded in Run B1b. Both migration scripts move to `clients/dcm/migration/` in T22.

## Run B1 - regression suite R after the rename (T21), 2026-12-03

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent) |
| Environment | DEV; only `ptl_` objects; applications 1100, 1101, 1110, 1112 imported from the renamed sources; static files 1.3.0 |
| Row counts | snapshot `t21` before; compare after the smoke run: no difference |

| Test (README section 15) | Result |
|---|---|
| PB-01 rename report and grep | PASS: `rename_module.py --dry-run` after the rename: 0 files with replacements, 0 renames, 0 uncovered lines (the two one-time migration scripts and `drop_prefix.sql` are allow-listed with a reason); self-test PASS |
| PB-02 object inventory | PASS: 15 tables, 15 sequences, 13 triggers, 4 views, 5 packages, 5 bodies, 60 constraints, 40 indexes, all `ptl_`; 0 `DCM%` objects; 0 invalid |
| PB-04 database regression | PASS: 24 + 48 + 26 = 98, 0 FAIL |
| PB-05 import and subscriptions | PASS: four imports OK (T18); dictionary check: 26 subscribed components with `subscription_needs_refresh` = No (3 authentication, 3 authorization, 3 items, 14 processes, 3 computations), 0 `Yes`, 0 application processes named `DCM%` |
| PB-06 portal regression (suite S) | PASS: 55 of 55 (identical to Run B0) |
| Counts compared with `baseline.md` | PASS: rows per table equal for all 15 tables (50, 30, 1, 22, 2, 280, 5, 3, 3, 4, 65, 26, 4, 0, 4). Hashes equal for 12 tables; the 3 tables with a mapped column differ as intended: `app` (alias `DCM-<CODE>` to `DEMO-<CODE>`), `config_param` (`PORTAL_APP_ALIAS`), `theme_token` (`css_variable`); their equality with the mapping applied is proven by Run B1b (21 PASS) |
| 0 invalid objects | PASS |
| PB-03 install from zero, PB-07 browser pass | not part of this run: PB-03 comes with the baseline and runner (T35, T42), PB-07 is the project lead's browser pass (T47) |

## Run B1f - seed split (T23), 2026-12-03

| Test | Result |
|---|---|
| `install_core.sql`, `install_demo.sql`, `install_client.sql` run twice on the live system | PASS: 0 errors; snapshot `t23` compare after each pass: **no difference** (rows, hashes of all scalar columns including `row_version`, audit columns, object counts), 0 invalid |
| Fresh-install proof of the client files | PASS: on empty `zz_` copies of `ptl_theme_token` and `ptl_config_param`, the core seed gives `HEADER_BG` #1f2937 and `COMPANY_NAME` "Your company"; after the DCM files `HEADER_BG` #1c1f24 and "DCM Shriram"; the result equals the live tables: 26 of 26 tokens (value and default) and 22 of 22 parameters, 0 differences; the `zz_` tables were dropped |
| `grep -rIi dcm core/` | PASS: 0 files |
| `core/tools/check_contrast.py` | PASS: 23 pairs, 0 failed, for the neutral core palette and for the core palette plus the DCM override file |
| Database scripts | PASS: 24 + 48 + 26 = 98 (the first run showed 36 for `phase_02`: a compile error in my edited test, PLS-00405 subquery in an expression, aborted a block without a FAIL line; fixed with a variable and re-run to 48) |
| Applications | four imports successful (text of the meta descriptions and of `ptl-theme.css` changed) |
| Smoke suite S | PASS: 55 of 55 |
| Rename tool | self-test PASS; dry run 0 changes, 0 uncovered |

## Run B1g - hardcoding H-02, meta descriptions (T24), 2026-12-03

`node tools/test/check_meta.js`: **13 PASS, 0 FAIL**.

| Check | Result |
|---|---|
| Sign-in pages of PTL-MASTER, PTL-PORTAL, DEMO-FIN, DEMO-INV and the landing page: description contains the company name from the data ("Sign in to the DCM Shriram portal.", "DCM Shriram portal: your applications, recent pages and menus.") | PASS (5) |
| Company name set to `A"><script>alert(1)</script>&`: in the HTML the attribute holds `A&#x22;&#x3E;&#x3C;script&#x3E;...` (no `<` and no `"`), the browser reads it as plain text, no raw script tag in the head, on the landing page and on all four sign-in pages | PASS (6) |
| Parameter restored (value, `row_version`, audit columns; trigger disabled only for the restore, enabled again) and temporary users removed | PASS (2); counts compare `t24`: no difference |
| Source grep: `grep -rIi dcm core samples/demo/apex` | 0 files |
| Subscriptions: item and computation `PTL_COMPANY_NAME` in 1101, 1110, 1112 with `subscription_needs_refresh` = No (32 subscribed components, 0 `Yes`) | PASS |
| Regression: database scripts 24 + 48 + 26 PASS, smoke suite S 55 PASS | PASS |

Test note: the first version of the check compared the escaped attribute text with a plain `includes` and then waited for the config cache of the database session for every page, so it ran longer than its timeout and was terminated after it had set the hostile name. The database was found restored and clean; the script now decodes the entities before comparing, restores on SIGTERM and SIGINT as well, and runs in about one minute.

## Run B1h - hardcoding H-03, sign-in texts from parameters (T25), 2026-12-03

| Test | Result |
|---|---|
| Database script `phase_03_db_tests.sql` | PASS: 28 (26 + new PO-05n: headline and text read from the parameters, hostile values `<b>"head" & x</b>` and `<script>alert(1)</script> text` shown escaped; PO-05o: changes rolled back); PO-05k reads the expected headline from the parameter |
| `node tools/test/check_login.js` | **9 PASS, 0 FAIL**: the sign-in page of the portal shows `PORTAL_TITLE`, `LOGIN_HEADLINE`, `LOGIN_TEXT` as stored; with hostile values the HTML holds `&lt;i&gt;&quot;t&quot;...`, `&lt;script&gt;...` (no `<`, no `"`), the browser reads plain text, no raw tag in the page; the three rows are restored exactly (`lib/params.js`) |
| Row counts | the seed added the three parameters (`ptl_config_param` 22 to 25 rows, insert only, the only difference in snapshot `t25a`); snapshot `t25` taken after, compare after the browser check and after the smoke run: no difference |
| Regression | database scripts 24 + 48 + 28 PASS, smoke suite S 55 PASS, 0 invalid objects, `grep -rIil dcm core` 0 |

New baseline of `ptl_config_param`: 25 rows.

## Run B1i - hardcoding H-05, css fallbacks from the core default theme (T26), 2026-12-03

| Test | Result |
|---|---|
| `grep -E '#[0-9a-fA-F]{6}' core/assets/css/*.css` outside the generated block | PASS: 0 lines (49 fallback literals removed; the generated block, one `@layer ptl-default` line per file, is the only place); `gen_theme_defaults.py --check`: up to date; the minified files keep the layer |
| `node tools/test/check_css_defaults.js` | **13 PASS, 0 FAIL**: on the sign-in pages of PTL-PORTAL, PTL-MASTER and DEMO-FIN the custom property `--ptl-hd` is the database value (#1c1f24) and the panel is rgb(28, 31, 36); with the request of `PTL_THEME_CSS` blocked it is the generated default (#1f2937) and the panel rgb(31, 41, 55) (each probe in a fresh browser context: a stylesheet in the memory cache of an earlier page bypasses the request block) |
| Smoke suite S with the live DCM theme | PASS: 55 of 55, axe-core 0 violations, region heights unchanged (58 / 100 / 203 / 301 / 460) |
| Database scripts | PASS: 24 + 48 + 28; counts snapshot `t25` compare: no difference; four applications imported (static files 1.3.1) |

## Run B1j - hardcoding H-09, application id base and renderer (T27), 2026-12-03

| Test | Result |
|---|---|
| `render_apex.py --base 1100 --samples` against the sources | PASS: 0 files changed; `diff -r` identical for ptl-master, ptl-portal, demo-fin, demo-inv |
| `render_apex.py --base 2100 --samples` | PASS: 18 files changed, 35 references `@/2100/`, 0 left of `@/1100/`; id plan 2100 / 2101 / 2110 / 2112 |
| `install_apex.sh --base 2100 --samples --validate-only` and `--base 1100 --samples --validate-only` | PASS: "Validation successful" for all four applications in both bases; a real import of 2100 is refused by `tools/apex_import.sh` (id not in `tools/apex_allowed_ids.txt`), as designed |
| `grep -rn "1110\|1112" core/database` | PASS: empty (the test reads the application id from the dictionary by the alias of `ptl_app`) |
| Database scripts | PASS: 24 + 48 + 28 |
| Test tools without ids (`lib/apps.js`) | PASS: `check_css_defaults.js` 13 PASS, smoke suite S 55 PASS; counts `t25` equal |

## Run B1k - hardcoding H-11 and H-12, administrator and role constant (T28), 2026-12-03

| Test | Result |
|---|---|
| New script `core/database/tests/phase_03b_core_tests.sql` (part A, AD-01 to AD-09) | **9 PASS, 0 FAIL**: with an administrator present `ensure_admin` returns N and creates nothing (also through `install_core.sql ZZ_ADM1`: "an administrator already exists, nothing changed"); with the administrator grants removed inside the transaction it creates `ZZ_ADM1` (active, must change password, no password hash, role granted, `is_admin` Y), a second call changes nothing; an existing user gets the role without other changes; `is_admin` Y / N / inactive N / null N; an empty name raises `e_user_name_required`; everything rolled back (users and holders as before) |
| Literal `'ERP_ADMIN'` in packages and APEX sources | PASS: only `ptl_portal_pkg.co_role_admin` (the seed data file and the SQL-only tests keep the business key as data) |
| Authorization scheme `ptl-is-erp-admin` in the master (per session, not assigned to a page) | PASS: present in application 1100 next to the two existing schemes; master, DEMO-FIN, DEMO-INV and the portal imported; 32 subscribed components `No`, 0 `Yes` (the portal had to be re-imported once after the master: its three components showed `Yes`) |
| Install | PASS: `install_core.sql` twice, 0 errors, 0 invalid; the invalid-object checks of the phase scripts first recompile invalid `ptl_` objects (`_compile_invalid.sql`): a change of a package specification had made the check of an earlier script fail |
| Regression | database scripts 24 + 48 + 28 + 9 PASS, smoke suite S 55 PASS; counts snapshot `t28` compare after every step: no difference; no `ZZ` user left |

## Run B1l - hardcoding H-18, XSS helper scripts without literals (T29), 2026-12-03

| Test | Result |
|---|---|
| Setup, then cleanup | PASS: setup changed 4 rows (application PUR, menu FIN / BALANCE_SHEET, unit of RAHUL, COMPANY_NAME) and saved values plus `row_version`, `updated_by`, `updated_at` in `zz_xss_backup`; cleanup restored them exactly: snapshot `t29` compare **no difference** (hash of all columns of every table, audit columns included), `zz_xss_backup` gone, the four audit triggers `ENABLED` |
| Guards | PASS: a second setup is refused (ORA-20998) and keeps the backup; a second cleanup is refused (ORA-20998, nothing to restore) |
| `grep -n 'Purchase\|Balance Sheet\|Corporate Office\|New Delhi\|DCM Shriram' core/database/tests/*.sql` | PASS: 0 lines |
| Regression | database scripts 24 + 48 + 28 + 9 PASS; smoke suite S 55 PASS; no `zz_` table left |

**Defect found and fixed during this task (my own, in the first version of the new setup script).** The error handler of `phase_03_xss_setup.sql` dropped `zz_xss_backup` on any failure, so the refused second run deleted the backup written by the first run: the four rows kept their test strings and the originals were lost; the first cleanup then correctly stopped with "nothing to restore". The originals were recovered from the pre-migration data backup `~/dcm-backups/20261203-165620/data/` (the four rows were migrated unchanged, so their values and audit columns are exact), restored with the audit triggers disabled only for the restore, and proven by the snapshot compare `t29` (identical hash). Fix: the handler drops the table only when this run created it (`l_created`). The full sequence was then repeated successfully.

## Run B1m - check C-09, the core is clean (T30), 2026-12-04

| Test | Result |
|---|---|
| `core/tools/check_core_clean.sh` on the repository | PASS: "core is CLEAN: 0 hit(s)" (without allow-list: 149 hits in 9 groups; fixed in code: `WKSP_` in 8 comments, the DCM example colour in two package comments, the DCM palette assertions PO-18a / PO-18b moved to `clients/dcm/tests/dcm_client_tests.sql` as DCM-01 and DCM-02; allow-listed with a reason: the neutral theme seed, font licence texts, the renderer / installer / guide ids, the demo user names and two invented inputs in the database tests) |
| Planted violations in temporary copies of `core/` (`~/.cache/ptl-test/c09/`, removed afterwards) | PASS: `DCM` (rule client, exit 1), `Shriram` (client), `#123456` in the css (hex), `http://evil.example/x` in a page (host), `1110` in a package (appid), `RAHUL` (name), `WKSP_TIPLERP` (wksp): all exit 1 with the right rule and file; the unchanged copy exit 0; a colour inside the generated `@layer ptl-default` block is not a hit |
| DCM client test `clients/dcm/tests/dcm_client_tests.sql` | PASS: 3 of 3 |
| Database scripts | PASS: 24 + 48 + 26 + 9 (phase 03 has 26: PO-18a and PO-18b moved); counts snapshot `t29` compare: no difference |
| Rename tool | PASS: self-test 11 files; a bug found while adding the new files (see work log): overlapping allow-list entries left a placeholder in the file text; fixed and covered by a new fixture file (the self-test fails with the old code) |

## Run B1n - identity seam ptl_session_pkg (T31), 2026-12-04

| Test | Result |
|---|---|
| `phase_03b_core_tests.sql` part B (SS-01 to SS-07), with `apex_session.create_session` for temporary copies `ZZT31_<n>` of the four existing users | **7 PASS**: no session raises `e_no_session_user`; `resolve_login_user` trims and upper-cases, null stays null; `get_user_name` equals the user name for all 4 copies (item empty, session identity used); the item value wins when set; the public user `NOBODY` raises; temporary users removed, user count as before. Whole script now 16 PASS (part A 9, part B 7) |
| `node tools/test/check_identity.js` (real sign-in in the browser) | **4 PASS**: after login the master computation has set `PTL_USER_NAME` in the portal session to the portal user; after following a menu link the shared session shows the same value in the finance sample application (read with `apex_session.attach` and `v()`); temporary users removed |
| Subscriptions | PASS: 38 subscribed components `No`, 0 `Yes` (new item and computation in 1101, 1110, 1112) |
| Regression | `install_core.sql` 0 errors, 0 invalid objects; database scripts 24 + 48 + 26 + 16 PASS; smoke suite S 55 PASS; check C-09 clean; counts snapshot `t31` compare: no difference after each step |

Observation, not explained: the smoke suite failed twice in a row with "Navigation timeout of 30000 ms exceeded" at its very first page right after `install_core.sql` had recompiled the packages and the four applications had been imported; a login of each of the four user copies in isolation took about 2 seconds, the sign-in page answered in 2 seconds, and the third run passed 55 of 55 with the same code. The likely cause is a cold cache after the recompilation; it is watched in the next runs (if it recurs after a recompile, the runner should warm the portal once before the suite).

## Run B1o - direct APP_USER reads removed from the database code (T32), 2026-12-04

| Test | Result |
|---|---|
| `grep -rniI APP_USER core/database` | PASS: only `ptl_session_pkg` (the one read of `sys_context('APEX$SESSION','APP_USER')` in the body and its comments). Dictionary check: 13 of 13 audit triggers call `ptl_session_pkg.get_audit_user`, 0 triggers, views or packages outside the seam read `APP_USER` |
| `install_core.sql` twice | PASS: 0 errors, 0 invalid objects, 13 triggers, 6 packages; counts snapshot `t32` compare: no difference |
| `phase_03b_core_tests.sql` part B (SS-01 to SS-11) | PASS: 11 (new SS-08 to SS-10: without a session `find_user_name` is null, `get_audit_user` the database user and the view raises ORA-20201 as before; in a session an update through the trigger writes `updated_by` = the portal user and `get_audit_user` agrees; the public user gives the database user; the view returns 10 rows for a signed-in copy). Whole script 19 PASS |
| Regression | database scripts 24 + 48 + 26 + 19 PASS; smoke suite S 55 PASS; `check_identity.js` 4 PASS; C-09 clean |

Notes: (1) the first test run after a direct recompile of the package specification showed DB-02 FAIL (invalid objects: the dependents of the changed specification were not yet recompiled); after `install_core.sql` it passed, which is the documented install path. (2) The view comments claimed "no row returns without a session"; the package has always raised ORA-20201 for a null user, the comments were corrected.

## Run B1p - APP_USER reads removed from the APEX sources (T33), 2026-12-04

| Test | Result |
|---|---|
| `grep -rn ":APP_USER" core/apex samples` | PASS: empty. 31 replacements in 17 files: 23 `p_user_name` / `p_username` arguments now `ptl_session_pkg.get_user_name`, 4 error-log contexts `ptl_session_pkg.find_user_name` (an error handler must not raise again), 4 computations `ptl-user-name` now `return ptl_session_pkg.get_user_name` (the item is empty at "after authentication", so the seam returns the identity of the session) |
| Display-only `&APP_USER.` (kept, listed) | `core/apex/ptl-master/shared-components/lists.apx`, `core/apex/ptl-portal/shared-components/lists.apx`, `samples/demo/apex/demo-fin/shared-components/lists.apx`, `samples/demo/apex/demo-inv/shared-components/lists.apx` (label of the user entry of the navigation bar); welcome text in `core/apex/ptl-master/pages/p00001-home.apx`, `samples/demo/apex/demo-fin/pages/p00001-home.apx`, `samples/demo/apex/demo-inv/pages/p00001-home.apx` |
| `node tools/test/check_login_error.js` | **9 PASS, 0 FAIL**: on the sign-in pages of PTL-MASTER, PTL-PORTAL, DEMO-FIN and DEMO-INV a wrong password and an unknown user both show "Invalid username or password." and stay on the page; temporary users removed |
| Imports | four imports successful in the order 1100, 1110, 1112, 1101; 38 subscribed components `No`, 0 `Yes` |
| Regression | smoke suite S 55 PASS for the four user types; `check_identity.js` 4 PASS; database scripts 24 + 48 + 26 + 19 PASS; C-09 clean; counts snapshot `t33` compare: no difference |

## Run B1q - version table and ownership registry, check C-05 (T34), 2026-12-04

| Test | Result |
|---|---|
| `core/tools/check_registry.sh` on the schema | PASS: "registry OK: 16 table(s) in the schema, 25 registry row(s), 0 problem(s)" (16 active + 9 planned) |
| Planted temporary table `ptl_zz_unlisted` | PASS: the check FAILED (exit 1: "table ptl_zz_unlisted is not in the registry"); the table was dropped and the check passed again (no `zz` table left) |
| Registry fixtures (`--tables` file) | PASS (each exit 1): an active row without a table, a planned row whose table exists, an unknown class, a duplicate row; the clean fixture exit 0 |
| `phase_03b_core_tests.sql` part C (IV-01 to IV-07) | **7 PASS**: five named constraints, no audit columns, every column commented; a valid row; script + checksum unique, an edited script (other checksum) is another row; unknown kind or status refused (ORA-02290); update and delete refused (-20310); all test rows rolled back (0 rows). Whole script 26 PASS (A 9, B 10, C 7) |
| Install | PASS: `install_core.sql` 0 errors; counts snapshot compare: only the new table `PTL_INSTALL_VERSION` (0 rows) and the object totals (+1 table, sequence, trigger, 3 indexes, 1 LOB) differ; new baseline snapshot `t34b`, compare after the smoke run: no difference |
| Regression | database scripts 24 + 48 + 26 + 26 PASS (phase 01 still passes "every ptl_ table and column has a comment"); smoke suite S 55 PASS; C-09 clean; link check 0 broken |

Note: my first version of part C had a compile error (`exists` inside a PL/SQL expression). The script printed 19 PASS 0 FAIL, which equalled the earlier total: a block that does not compile prints no FAIL line, so each run of this script is checked against its expected total (26), not only against "0 FAIL".

## Run B1r - baseline, upgrade layout and the runner (T35), 2026-12-04

| Test | Result |
|---|---|
| Back-fill on the live database: `upgrade_core.sh --adopt-baseline` | PASS: 59 baseline scripts recorded (INSTALL 50, SEED 9, all OK, first row `ddl/tables/ptl_install_version.sql`); a second `--adopt-baseline` is REFUSED (exit 2, "already holds 59 row(s)") |
| `upgrade_core.sh` with nothing pending, run twice | **PASS** both times ("nothing pending, 59 script(s) applied"); counts snapshot `t35` compare: the only difference is `ptl_install_version` 0 to 59 rows; new baseline `t35b`, compare after the whole task: no difference |
| Edited applied `once` script (temporary copy, `ptl_app.sql` plus one comment line) | PASS: REFUSED, exit 2, "nothing was run", version table unchanged (59) |
| Failing script (temporary copy with `data/zz_fail.sql`, `select * from` a missing table) | PASS: one FAILED row with the first error (ORA-00942), run stopped (exit 1); a second run failed again and recorded no second row |
| Changed code script (temporary copy: comment added to `ptl_session_pkg.pkb`) | PASS: 1 script applied (4,193 ms) and recorded OK, package valid, 0 invalid objects, interim client data snapshot of 13 K/L tables: no row changed or removed. Documented limit confirmed: after this run the repository text (older recorded checksum) counts as applied |
| Cleanup of the two mutating tests | PASS: the real body of `ptl_session_pkg` re-applied from the repository, the two test rows deleted with the insert-only trigger disabled only for that statement (trigger `ENABLED` afterwards), version rows 59, counts equal `t35b`, scratch copies removed |
| `bash tools/test/check_upgrade_core.sh` (changes nothing) | **7 PASS**: status, two PASS runs, refusal, planted file and planted line detected by `check_manifest.py`, repository manifest in step |
| Regression | database scripts 24 + 48 + 26 + 26 PASS (0 compile errors), smoke suite S 55 PASS, C-05 and C-09 clean, links 0 broken, rename dry run 0 changes; `ptl_install_version` unique key changed to (script, checksum, status) and test IV-03 updated |

Not tested here (planned): a fresh install from an empty schema through the runner is rehearsed in T42; the strict client data snapshot is T39.

## Run B1s - install_core and uninstall_core with guards (T36), 2026-12-04

Safety step first: before any uninstall script was run against the live schema, a full backup was made with `tools/backup/backup_all.sh ptl` (folder `~/dcm-backups/20261204-041915`, `LATEST`): `sha256sum -c MANIFEST.sha256` 244 of 244 OK, 16 tables in `row_counts.csv` (for example `ptl_install_version` 59, `ptl_app` 30, `ptl_user` 4), four application exports, mode 700.

| Test (live schema) | Result |
|---|---|
| `uninstall_core.sql YES YES YES` (dry run with force) | PASS: "DRY RUN, nothing is dropped (client rows: 496, force: YES)", 56 statements listed (4 views, 6 packages, 14 triggers, 16 tables, 16 sequences), nothing dropped (counts `t36` compare: no difference) |
| `uninstall_core.sql YES` (no force) | **PASS: refused**, ORA-20971 "client tables hold 496 row(s) (ptl_activity_log 50, ptl_app 30, ptl_brand_asset 1, ptl_config_param 25, ..."; nothing dropped |
| `uninstall_core.sql` (no confirm) and `uninstall_core.sql NO YES` | PASS: refused, ORA-20970, nothing dropped; counts unchanged |
| `install_core.sql WKSP_TIPLERP TIPLERP - - ZZ_ADM1 TIPLERP`, first run | PASS: guards, runner applied the pending numbered script `0001_add_portal_base_url.sql` (6.6 s; "PTL_CONFIG_PARAM: 1 row(s) added (default rows)", client data of 13 K/L tables otherwise unchanged), checks passed (60 version rows), `ensure_admin`: "an administrator already exists, nothing changed". Differences against snapshot `t36`: the new parameter row and the version row only; new baseline `t36b` |
| `install_core.sql`, second run | **PASS: changes nothing** ("nothing pending (60 script(s) applied, version 1.0.1)"; counts `t36b` compare: no difference) |
| Guards of `install_core.sql` | PASS: wrong schema (ORA-20961), id base `abc` (ORA-20962), no schema (ORA-20960): each refused before the runner started |
| Base address | PASS: with a url the value `NOT_SET` is replaced ("PORTAL_BASE_URL stored"); a second url is not applied ("already set, not changed"); the parameter row was restored exactly (`lib/params.js`), counts `t36b` equal |
| Regression | database scripts 24 + 48 + 26 + 26 PASS (0 compile errors), smoke suite S 55 PASS, `check_upgrade_core.sh` 7 PASS, C-05 (now also comparing the core tables of `uninstall_core.sql` with the registry), manifest check, C-09 (one allow-list entry for the default id base in `install_core.sql`), links: all clean |

Findings: SQLcl refuses an empty command-line argument (Java exception), so `-` means "not given"; the start time of the install is taken with `localtimestamp` (the version table compares session-local time), not `systimestamp`.

## Run B1t - checks C-01 and C-06 (T37), 2026-12-04

| Test | Result |
|---|---|
| `check_c01_static.py` on the real core scripts | PASS: 33 files (ddl, packages, data, install, upgrade), 0 violations, empty allow-list (false positives found while building it and handled in the scanner: `update set` inside `merge`, common table expression names, `extract(... from localtimestamp)`) |
| `check_c06_lint.py` on the real upgrade script `0001_add_portal_base_url.sql` | PASS: 1 script, 0 violations |
| Fixtures `core/tools/test/fixtures/` run by `selftest_c01_c06.py` | **PASS 11 of 11 plus the two real-script runs** (CORRECTED in T41: this record first said a passing C-06 fixture was among them; it was not, see the correction below): one passing C-01 script and ten failing scripts with the exact rules and lines expected (drop of a K table, foreign insert, update of a parameter value, narrowing `alter ... modify`, delete and truncate, anonymous block / rename / grant / `host`, merge update of a value and update of the control table, missing header and `create or replace table`) |
| Planted violations on copies of the real upgrade script (spec test) | PASS: `drop table ptl_app;` (rules `c01-client-destructive` and `drop`), `insert into acme_x ...` (`c01-foreign-object`), `update ptl_config_param set param_value = 'x';` (`update-client-column`), `alter table ptl_app modify (app_name varchar2(5 char));` (`alter-modify`): each exit 1 with file and line |
| Runner integration | PASS: a pending numbered script with `drop table ptl_app` is REFUSED before anything runs (exit 2, version table unchanged, 60 rows); with the test flag `--skip-lint` the same run would proceed (dry run); `check_upgrade_core.sh` now 8 PASS |
| Regression | database scripts 24 + 48 + 26 + 26 PASS, counts snapshot `t36b` compare: no difference; C-09, C-05, manifest check, links and rename dry run clean |

Notes: the fixture's foreign name is `acme_x`, not `dcm_x` as named in the task, so that the fixtures do not trip check C-09 or the rename tool; any non-`ptl_` name tests the rule equally. The line numbers of the first fixture expectations were wrong (the checkers were right); I corrected the expectations after checking each statement's real line.

## Run B1u - checks C-02 and C-03 (T38), 2026-12-04

| Test | Result |
|---|---|
| C-02 on the real schema | PASS: 0 violations, 161 dependencies (owners seen: own schema `ptl_` objects, `SYS`, `PUBLIC`, `APEX_260100`) |
| Probes created: table `dcm_zz_client_probe` (2 rows), package `dcm_zz_client_pkg` (reads it) | C-02 still PASS (client code may depend on the client table; core may not) |
| Planted `ptl_zz_bad_v` (select from `dcm_zz_client_probe`) | **C-02 FAIL**: "PTL_ZZ_BAD_V (VIEW) depends on WKSP_TIPLERP.DCM_ZZ_CLIENT_PROBE (TABLE)", exit 1; view dropped, C-02 PASS again |
| C-03 snapshot with the probes (3 foreign objects: package, body, table with 2 rows), then a core install run (`install_core.sql`: nothing pending) and compare | **PASS: no change** |
| Probe table altered (`alter table ... add (x number)`) | **C-03 FAIL**: the last DDL time of the table differs, exit 1 |
| A new foreign table appears and the other probes are removed | C-03 FAIL listing the removed and the added object |
| Cleanup | all probes and the planted view dropped; C-03 snapshot "0 foreign object(s)"; counts snapshot `t38` compare: no difference; `dcm_%` tables 0 |

Defect found and fixed during this task (my own): the first version of `check_c03.sh compare` printed the differences but returned PASS, because with `set -o pipefail` the pipeline `diff | grep` has the exit status of `diff` (1) when `grep` finds lines, so the `if` took the wrong branch. The differences are now collected in a variable and tested for being non-empty; the sequence above was repeated with fresh probes.

## Run B1v - check C-07, client data snapshot (T39), 2026-12-04

| Test | Result |
|---|---|
| Snapshot of the 13 K and L tables (counts and hashes), 0 `UNCOVERED` columns | PASS: for example `ptl_activity_log` 50, `ptl_app` 30, `ptl_menu` 280, `ptl_config_param` 26, `ptl_brand_asset` 1 |
| Two snapshots in a row | **PASS: identical** (`compare` PASS, the two snapshot files equal) |
| A script that updates one `ptl_config_param` row, takes the snapshot in the same session and rolls back | **PASS: reported**: "C-07 CHANGED PTL_CONFIG_PARAM: rows 26 -> 26, hash ... -> ..." and FAIL exit 1; after the rollback `compare` PASS and counts snapshot `t39`: no difference |
| BLOB path (`ptl_brand_asset.content`) | PASS: a 1 KB logo set in a session changes the hash of `PTL_BRAND_ASSET` and the snapshot runs without error; with the audit trigger disabled for the test only, a 4,500-byte logo and the same logo with one different byte in the last chunk give different hashes (158216906 vs 1342366231) and identical content gives identical hashes; the logo was set back to null, the trigger enabled, `compare` PASS (exact restore) |
| Runner integration | PASS: `upgrade_core.py` takes the C-07 snapshot before and after: a changed code script (temporary copy) applied with "client data of 13 K/L table(s): no row changed or removed"; cleaned up (package restored from the repository, the one test row deleted, version rows 60, counts equal); `check_upgrade_core.sh` 8 PASS |
| Regression | database scripts 24 + 48 + 26 + 26 PASS, smoke suite S 55 PASS, C-05 (now also comparing the snapshot table list with the registry), C-09, C-01 and the rename dry run clean |

## Run B1w - check C-04, client applications untouched (T40), 2026-12-04

| Test | Result |
|---|---|
| Snapshot of the client applications | PASS: DEMO-FIN (44 files) and DEMO-INV (40 files) found automatically (alias not `PTL-%`): 84 files, 34 pages, 42 shared components and static files; a compare right after it passes; two exports of an unchanged application are byte-identical |
| Re-import of the master (`tools/apex_import.sh 1100 core/apex/ptl-master`), then compare | **PASS: every file unchanged** (the subscribers' "needs refresh" flag is not part of the export) |
| Planted change: a temporary copy of DEMO-FIN with the title of page 101 changed, imported with `apex_import.sh 1110` from `build/apex/` | **FAIL as required**: "C-04 CHANGED page demo-fin/pages/p00101-journal-voucher.apx", exit 1 |
| Restore: the real DEMO-FIN imported again from the repository | PASS: compare passes; the temporary copy was removed |
| Cleanup and state | DEMO-INV and the portal re-imported to clear the "needs refresh" flags: 38 subscribed components `No`, 0 `Yes`; counts snapshot `t40` compare: no difference |
| Regression | database scripts 24 + 48 + 26 + 26 PASS, smoke suite S 55 PASS, C-09 clean |


**Correction of Run B1t (found in T41, 2026-12-04).** The passing C-06 fixture `c06_pass_ok.sql` was never created in T37: its `cat` was part of a command chain that stopped at the first failing command, and I moved only the files that existed. The record above therefore overstated the fixtures (10 files, one passing C-01 script, no passing C-06 script). It was created and verified in T41 (it holds create table, index, sequence, `alter table ... add`, comment, insert, a declared merge insert, a core-owned update, a view and the two annotated exceptions, with the forbidden words only inside comments and strings), and a new failing fixture for undeclared row additions was added: `selftest_c01_c06.py` now runs 12 fixtures, all PASS.

## Run B1x - upgrade proof with client data present (T41), 2026-12-04

`bash core/tools/upgrade_proof.sh`: **PASSED, 16 of 16 checks** (run three times: the first two runs found defects of the proof itself, listed below).

| Step | Result |
|---|---|
| Start | counts snapshot and C-07 snapshot of the real state; setup: temporary user `ZZ_UPG_USER` with a preference row, a 1 KB logo in `ptl_brand_asset` (audit trigger disabled for that statement only), client probe table `acme_zz_client_probe`; C-07 snapshot: all 13 client tables hold a row; C-03 snapshot (2 foreign objects: the probe and the saved-state table) |
| Probe upgrade `upgrade_probe/0001_zz_probe.sql` (creates `ptl_zz_upg_probe`, inserts the missing default parameter `ZZ_PROBE`, header `-- adds-rows: ptl_config_param`) | PASS: applied by the runner (5.2 s), runner C-07: "client data of 13 K/L table(s): unchanged (declared additions: PTL_CONFIG_PARAM)"; external C-07 with the declared table PASS; strict C-07 (nothing declared) FAILS naming `PTL_CONFIG_PARAM` (rows 26 to 27); C-03 PASS |
| Planted upgrade `upgrade_probe_bad/0002_zz_probe_update.sql` (`update ptl_config_param set param_value = '8' ...`) | PASS: C-06 refuses it (`update-client-column`), exit 2, nothing runs, version table and value unchanged; with `--skip-lint` it runs and the runner reports "client data changed (check C-07): PTL_CONFIG_PARAM" (exit 1); external C-07 FAILS: "1 existing row(s) changed (ids 1)" |
| Cleanup | PASS: probe table, `ZZ_PROBE`, the two `zz_probe/` version rows (the one allowed deletion), temporary user, preference row, logo (back to null) and the exact audit columns of `RECENT_PAGE_COUNT` restored; counts snapshot of the start: **no difference**; C-07 strict against the start snapshot: PASS (rows and hashes of all client tables, the logo bytes included) |
| Regression afterwards | database scripts 24 + 48 + 26 + 26 PASS, smoke suite S 55 PASS, C-02, C-05, C-07, runner "nothing pending", no `zz` table left |

Defects of the proof found and fixed during this task:
1. **First run, setup failed (ORA-12838, parallel DML on the new save table) and the cleanup then could not restore `RECENT_PAGE_COUNT`**: the forced test had changed the value to 8 and the saved state did not exist. Recovery: the original row (value 7, `row_version` 1, update time 02-DEC-26 03.45.51.889628 PM) was read from the verified backup `~/dcm-backups/20261204-041915/data/ptl_config_param.sql` and restored with the audit trigger disabled for that statement only; counts snapshot `t41` compare and C-07 compare then showed no difference. Fixes: the setup disables parallel DML; the proof stops before any change when the setup check fails; the cleanup restores a row only when its saved state exists.
2. Two assertions of mine were wrong: the number of foreign objects (the save table is one too) and the baseline of the final C-07 compare (a snapshot taken before the setup is now used).
3. The probe client table was first called `dcm_zz_client_probe`, which tripped check C-09 and the rename tool in `core/`; renamed to `acme_zz_client_probe` and the proof run again (the green run above).

## T42 - Install-from-zero rehearsal and restore (2026-12-04)
Backup before: `~/dcm-backups/20261204-075948` (244 of 244 files OK), snapshots `t42` (counts and objects), `t42full` and `t42biz` (C-07 full and business), foreign-object snapshot `t42`.

| Step | Result |
|---|---|
| `uninstall_core.sql YES YES` | PASS: every `ptl_` object dropped; `DBTOOLS$MCP_LOG` untouched |
| First install attempt | REFUSED by the runner lint (the released script `0001` is on `c06_allowlist.txt`, the runner ignored the list); runner fixed (nothing had run) |
| Second and third attempt | Incident (mine): a first background install was still running when I started the second, so two installs overlapped and the second stopped in the snapshot step. Both were stopped, the schema was uninstalled again (0 objects) and **one** install ran alone |
| `install_core.sql WKSP_TIPLERP TIPLERP - - DCM_ADMIN TIPLERP` | PASS: 60 of 60 scripts, 0 invalid, 60 `OK` rows in `ptl_install_version`, administrator created |
| `install_demo.sql`, `install_client.sql` | PASS, no error |
| `restore_client_data.py` (backup folder, default mode) | STOPPED by design, nothing changed: 52 rows (config_param 8, role 4, user 4, role_app 36) carry other surrogate ids than the backup (sequence order of the seeds differs) |
| Fix 1: option `--replace` (fresh install only: delete the seeded client rows, children first, load every backup row with its own ids) | PASS: 13 tables restored (menu_category 5, config_param 26, theme_token 26, brand_asset 1, app 30, role 4, user 8, menu 280, role_app 65, user_role 8, user_pref 0, activity_log 50, error_log 2) |
| C-07 business compare `t42biz` | PASS: 13 tables, rows and hashes equal (this includes the password hash columns) |
| C-07 full compare `t42full`, `counts.sh compare t42` | Row counts equal in every table; hashes differ only in the audit columns of restored rows (the audit trigger writes new created/updated values), as the task allows |
| C-03 compare `t42`, C-02, C-05, C-09 | PASS (0 foreign objects changed; 161 dependencies; 16 tables / 25 registry rows; core clean) |
| Invalid objects, `zz` tables, `ZZ` users | 0, 0, 0 (temporary users `ZZT42_*` removed with `users.removeAll('T42')`, then 0 left; password file shredded) |
| Smoke suite S | 55 PASS, 0 FAIL (DCM_ADMIN signs in with the restored hash); `check_login.js` 9 PASS |

Not tested separately: a sign-in of the four `ZZT42_*` users themselves (they were removed in the same step; their hash columns were proven equal by the business compare, and the administrator sign-in in the smoke suite uses a restored hash).

## T43 - Developer Guide and Install Guide skeletons (2026-12-04)
| Test | Result |
|---|---|
| `python3 tools/check_docs_links.py` (new; relative links and repository paths in backticks of `docs/guides/*.md`) | PASS: 3 files, 0 problems; the first run found one wrong path (`data/`), reworded, then PASS |
| Reader check: each command of the install chapter exists as a script (17 scripts listed in the guides) | PASS: none missing |
| C-09 core clean | PASS (guides are outside `core/`) |
Commands in the guides are the ones run in tasks T36 to T42; chapters for hooks, starter, onboarding, authentication and the client parameter file are marked planned with their phase.

## T44 - Living documents, CLAUDE.md and mapping note (2026-12-04)
| Test | Result |
|---|---|
| `grep -rIil dcm docs README.md` outside `docs/reference`, history phases and logs | remaining hits are the client name "DCM Shriram" (first client), the client prefix `dcm_` in the mapping notes, and the wireframe file name: PASS by the rule |
| Mapping note (old name -> new name) added to `docs/00` to `05`, `docs/04`, and `README.md` (rewritten for the product); `docs/03` module key line and path corrected | PASS |
| CLAUDE.md re-read against the built state: removed "until T14 to T20" and "while the old prefix is in use", `ptl_install_version` no longer planned, layout is no longer "target", C-08 noted for 03d | PASS |
| Superseded `install_phase_01/02_db/03_db.sql` and their helpers `_run_if_missing.sql`, `_skip.sql`, `skip_change.sql` removed (no remaining reference; header comments of the three test scripts now name `install_core.sql`) | PASS |
| Regression: database scripts 24 + 48 + 26 + 26 PASS, C-01, C-02, C-05, C-09, manifest check, docs link check PASS | PASS |

## Run B2 - T45 quality check (2026-12-04, after the T42 rebuild)
| Test | Result |
|---|---|
| Suite S (live DCM theme), 4 temporary users | 55 PASS, 0 FAIL, identical to Run B0: axe 0 violations on landing, FIN, INV and admin pages; 0 CSP events; no console error; server HTML without inline code |
| Layout metrics at 1366 wide (admin, no history) | header 58, greeting 100, strip 203, Quick access 301, menus 460: unchanged from the CR-01 baseline |
| Lighthouse (new `tools/test/check_lighthouse.js`, Lighthouse 13.7.0, headless, `throttlingMethod provided`) | sign-in desktop and mobile, landing desktop and mobile: Accessibility 100, Best Practices 100, SEO 63 with only `is-crawlable` failing (the noindex decision, D-058), Performance 99 / 100 / 94 / 100 (LCP was measurable this time) |
| Counts `t45` before and after | no difference (temporary user removed) |

Notes: the first Lighthouse versions of the script failed for reasons of the script, not of the portal: my SEO filter listed unrelated insight audits, the signed-in run attached to an open browser hung (now the session cookie is passed with `--extra-headers` from a private temp file that is deleted), and one run reported "page did not paint" once (transient; a retry is built in, up to 3 attempts). No difference from Run B0 remains unexplained.

## Run B3 - full regression at the end of the phase (T46, 2026-12-04)
| Test | Result |
|---|---|
| Database scripts `phase_01_tests`, `phase_02_db_tests`, `phase_03_db_tests`, `phase_03b_core_tests` | 24 + 48 + 26 + 26 = 124 PASS, 0 FAIL (baseline 98 plus 26 new) |
| Suite S (smoke), 4 temporary users | 55 PASS, 0 FAIL |
| Other browser checks: `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 4, `check_css_defaults` 13 | all PASS (check_login failed twice with a navigation timeout while the portal answered in 0.3 s, then passed 9 of 9 on a repeat; parameters verified equal) |
| `core/tools/check_core.sh --with-snapshots` (new): C-01, C-02, C-05, C-06, manifest, C-09, self-test, runner "nothing pending", C-03, C-07 | all PASS; C-08 SKIPPED (no hook registry until 03d). One run printed "C-07 candidate snapshot incomplete" (network error), the repeat passed |
| C-04 with `--with-apps` | PASS: 84 files of applications 1110 and 1112 unchanged |
| Upgrade proof (`core/tools/upgrade_proof.sh`) | 16 of 16 PASS on the third run. Run 1 crashed in my report line (`IndexError` on an empty output after a network error; the cleanup had run and counts equalled the start), run 2 failed one check because a `scalar` read returned a network error text. Fixed in the tool (safe output lines, retry of `scalar`); the database was checked equal to the T45 counts after each run |
| Grep for old names: `rename_module.py --dry-run` | 0 files with replacements, 0 uncovered lines (allow-list now protects the mapping notes, `clients/dcm/` and `~/dcm-backups`) |
| Dictionary check of subscriptions | 4 applications (1100, 1101, 1110, 1112); 38 subscribed components (3 authentication, 3 authorization, 9 items, 14 processes, 9 computations), 0 with `subscription_needs_refresh` = Yes; 0 processes named `DCM%` |
| Counts compared with `baseline.md` | every table equal except `ptl_config_param` 22 to 26 (PORTAL_TITLE, LOGIN_HEADLINE, LOGIN_TEXT, PORTAL_BASE_URL added by T25 and T36, absent in the baseline); `ptl_install_version` is new (60 rows). Counts snapshot `t45` equal after all runs |
| Invalid objects, `zz` objects, `ZZ` users | 0, 0, 0 |
| `git grep` for secrets | reviewed, no literal secret, wallet or key tracked |
| Phase test IDs in scope: PB-01 to PB-10, PB-15, PB-17 to PB-26 | PASS as recorded in the results column of the README test table and in the runs above; PB-16, PB-18 and the browser pass are for the project lead (T47) |

## Run B4 - RETURN of T47: defects DEF-03b-01 and DEF-03b-02 (2026-12-04)
The project lead's browser pass returned the phase: `demo-inv/home` refused for four users (DEF-03b-01) and a question about Recent pages (DEF-03b-02). Details and causes are in `defects.md` and decision D-109.

**Why the earlier suites did not see DEF-03b-01:** suite S signs in at the portal and follows the menu links of a fresh session for each user, and its "open a page" check only tests that the URL is not a sign-in page (an "access denied" page passes it). None of them signed in twice in one APEX session. In a fresh session every answer was correct (verified with temporary users: RAHUL FIN allowed, INV refused; PRIYA and AMIT INV allowed, FIN refused; DCM_ADMIN both allowed), so the data, aliases (`DEMO-FIN` 1110, `DEMO-INV` 1112) and the `APP_CODE` settings were never wrong.

| Test | Result |
|---|---|
| Reproduction (temporary users, one browser context): refused user signs in on the application's sign-in page, Back, other user signs in | reproduced: the session id stays and PRIYA, AMIT, DCM_ADMIN are refused for INV; the workspace activity log of the project lead's run shows one session id for four users |
| After the fix (computation from the login, authorization reset at sign-in; master and three apps re-imported with `core/tools/install_apex.sh --base 1100 --samples`, 4 imports OK) | PASS: all four users get the right answer in the same session |
| New `tools/test/check_access.js` (28 checks, then 30 with the mapping checks): matrix of every imported application x four sample users against `ptl_role_app`, user switching in one session in both orders for both applications, Recent pages after two visits, alias to `APP_CODE` mapping, temporary users removed | 30 PASS, 0 FAIL |
| The same test with the old computation planted (sources reverted, re-imported) | 8 FAIL, including users allowed into an application their roles do not grant (PRIYA into FIN, RAHUL into INV); the fix was then restored and re-imported |
| DEF-03b-02 Recent pages | not a defect: wireframe `renderQA` and FR-14 show the newest visit in Continue and the earlier pages in the list. With two visits: Continue "Cost Centres", first list entry "Chart of Accounts" shown "just now", list changed (3 checks of `check_access.js`) |
| Full regression after the fix: database scripts 24 + 48 + 26 + 26, suite S 55, `check_core.sh --with-snapshots` (C-01, C-02, C-05, C-06, manifest, C-09, self-test, runner, C-03, C-07; C-08 skipped), `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 4, `check_css_defaults` 13, `check_upgrade_core` 8, upgrade proof 16, docs links, rename dry run 0, counts `a1` equal | all PASS. The upgrade proof failed once in the regression run (6 checks, 3 failed, a transient connection error at its setup; counts were equal afterwards) and passed 16 of 16 on the repeat |
| Not repeated | C-04 (the four applications were changed on purpose: one core-owned computation); Lighthouse (no page markup changed) |
