# Phase 02 - Test results

Add one section per test run. Never edit a past run; add a new one.

The spikes S1 and S2 are recorded in README sections 5.1 and 5.2. Spikes S3 and S5 are still open.

## Run 1 - Part 1 (database only), 2026-12-02

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), for the project lead Nayan Dabhi |
| Environment | DEV, Oracle Autonomous Database 19.33.0.1.0, schema WKSP_TIPLERP, SQLcl MCP connection TIPLERP |
| Scope | Database addendum DBA-01 to DBA-08 and the login package. No APEX application is built or imported yet, so the browser tests (MA-01 to MA-22, MA-36 browser part, MA-40 to MA-42) are **not run**. |
| Installed with | `database/install/install_phase_02_db.sql` (run twice: first install, then a re-run, which skipped the change script and merged 0 rows) |
| Test scripts | `database/tests/phase_02_db_tests.sql` and, as regression, `database/tests/phase_01_tests.sql` |
| Not run on purpose | `database/install/set_initial_passwords.sql` (the project lead runs it). So MA-01 and MA-40 wait for that; the four sample users have no password yet (`password_hash` is null for all four). |

### Path to the final result (executions of the test scripts)

| Execution | Result | Cause | Fix |
|---|---|---|---|
| A | MA-23.3, 23.4, 23.5 FAIL | Test defects, not package defects. (1) `apex_escape.html_attribute` writes every character that is not a letter or digit as a hex entity (`f&#x3F;p&#x3D;...`); the test compared the text with plain `&amp;`. The html is correct and safe (a browser decodes it). (2) `serve_brand_asset` raised ORA-06502 because SQLcl has no OWA (web gateway) environment; in a web request it is initialised. | Tests compare with `apex_escape.html_attribute` output and check that no raw quote or `<` is present; the test calls `owa.init_cgi_env` before `htp.init`, as a web request does. |
| B | Part B stopped at MA-23.4 (ORA-06502 in the test); DB-09 FAIL in the phase 01 regression | (1) Test variable too small for the html text. (2) DB-09 counted all rows of `dcm_config_param` (expects 11); phase 02 adds 7 parameters, so the count is 18. | (1) Variable enlarged. (2) DB-09 now counts the 11 phase 01 codes (D-038, point 6). |
| C (final) | All PASS | | |

Execution A also wrote one row to `dcm_error_log` (the ORA-06502 above, module `dcm_portal_pkg.serve_brand_asset`). It came from the test, not from real use; it was deleted after the run (`dcm_error_log` has 0 rows now).

### Final run: phase_02_db_tests.sql (execution C)

```
=== part A: structure ===
"DB2-01","PASS","dcm_user has the 9 login columns"
"DB2-02","PASS","The 4 login check constraints exist, are enabled and validated"
"DB2-03","PASS","The 7 phase 02 configuration parameters exist with the right data type"
"DB2-04","PASS","The 4 packages (spec and body) are valid"
"DB2-05","PASS","Every dcm_user column has a comment"
"DB2-06","PASS","No invalid DCM objects"
=== part B: header html, brand asset, menu lookup, cache, page visit (rolled back) ===
MA-23.1  PASS  get_header_html with no logo shows the badge DCM and the company name, no image
MA-23.2  PASS  get_header_html escapes <, >, & and quotes in company name and short name
MA-23.3  PASS  get_header_html with a logo shows the image; url and alt text are escaped (no raw quote or <)
MA-23.4  PASS  a javascript: url is ignored (badge), an https url is accepted
MA-23.5  PASS  serve_brand_asset runs for an asset with content
MA-23.6  PASS  serve_brand_asset raises -20206 for an asset without file and for an unknown code
MA-23.7  PASS  log_page_visit finds the menu from the page alias (CHART_OF_ACCOUNTS); a page in no menu has none
MA-23.8  PASS  record_page_visit with an unknown user does not raise and logs one error row
MA-23.9  PASS  record_page_visit with a valid user writes the visit
MA-23.10  PASS  a change made outside the cache is not seen at once but is seen after CONFIG_CACHE_SECONDS
MA-23.11  PASS  part B changes rolled back (company name and cache seconds are back)
=== part C: login package (temporary users ZZTEST_*, removed at the end) ===
MA-34a  PASS  no password set: authenticate is false and nothing is counted
MA-25  PASS  correct password: true, count 0, not locked
INFO  one login check takes 0.332 s with 20000 rounds
MA-25b  PASS  user name is trimmed and case-insensitive
MA-26  PASS  wrong password: false, count 1 and still 1 after rollback, no error log row
MA-27  PASS  lock after 5 wrong passwords; correct password refused while locked
MA-28  PASS  set_password clears the lock and count, updates the date; old password refused, new works
MA-29  PASS  inactive user with the correct password: false, count not increased
MA-30  PASS  unknown user and null input: false, no exception, no row created
MA-31  PASS  count goes 1, 2 and back to 0; user not locked
MA-33  PASS  same password for two users: different salt and hash
MA-34  PASS  after set_password the user can log in (before it, false: MA-34a)
MA-35a  PASS  too short, no digit, no letter and null are rejected; the old password still works
MA-35c  PASS  a password of 10 characters with a letter and a digit is accepted
MA-35b  PASS  a password valid at length 10 is rejected after PASSWORD_MIN_LENGTH is set to 40 (then restored)
MA-37a  PASS  locked, one minute before the end of the lock: still refused
MA-37  PASS  lock older than 30 minutes: released, login true, count 0, locked_at null
MA-38  PASS  unlock_user clears the lock and the count; the old password still works
MA-39a  PASS  set_password sets must_change_password to Y (needs_password_change = Y)
MA-39b  PASS  wrong old password raises -20303 and counts as a failed attempt
MA-39c  PASS  a new password equal to the old one raises -20304
MA-39d  PASS  change_password applies the password rules
MA-39  PASS  valid change: flag N, date updated, old password refused, new password works
MA-36  PASS  is_active_user: active Y, inactive N, unknown N (portal and auth package agree)
MA-32a  PASS  none of the 6 test passwords appears in any character column of any DCM table
MA-32b  PASS  a stored hash is neither the password nor its unsalted SHA-512
MA-32c  PASS  no source line that names a password parameter also logs, prints or inserts
MA-32d  PASS  no dbms_output in any DCM package
MA-32e  PASS  no commit in the portal and config packages; only the 2 autonomous procedures of the auth package commit
MA-CLEAN  PASS  temporary users removed; sample users unchanged; no new error log rows
```

### Regression: phase_01_tests.sql (MA-24), run after the final install

DB-01 to DB-15 and DB-25 (part A) and DB-16 to DB-22 and DB-26 (part B): **all PASS** (24 of 24). DB-09 uses the narrowed
count described above.

### Summary

| Group | Tests | Result |
|---|---|---|
| Structure DB2-01 to DB2-06 | 6 | 6 PASS |
| Header html, brand asset, menu lookup, cache, page visit (MA-23.1 to MA-23.11) | 11 | 11 PASS |
| Login package (MA-25 to MA-39 database parts, MA-32a to e, MA-CLEAN) | 29 | 29 PASS |
| Regression phase 01 (MA-24) | 24 | 24 PASS |

Login check time with 20 000 rounds: 0.33 s to 0.43 s per check on DEV (target 0.3 to 0.5 s), so `PASSWORD_HASH_ROUNDS` stays 20 000.

### State of the database after the run (checked)
4 users, 0 `ZZTEST` users, 0 rows in `dcm_error_log`, 0 rows in `dcm_activity_log`, no logo uploaded, 0 users with a password, 0 invalid
DCM objects.

### Findings and limits
- **F1 (login retry) is still open.** The instance parameters `LOGIN_THROTTLE_DELAY` and `LOGIN_THROTTLE_METHODS` cannot be read by
  WKSP_TIPLERP (`PLS-00201` on `apex_instance_admin`, D-037). Decided in the browser by MA-41.
- The login tests insert and commit temporary users because the failed-login counter is an autonomous transaction (D-038); the user
  rows exist for a few minutes during the run and are removed at the end (MA-CLEAN).
- `serve_brand_asset` was run in the database with an OWA environment set up by the test. Its real output (headers and picture in a
  browser) is checked in MA-16.
- `database/install/set_initial_passwords.sql` was written but not run or syntax-tested against the database by the agent (by
  instruction). The package call it makes (`dcm_auth_pkg.set_password`) is covered by MA-28, MA-34 and MA-35.

## Note - first passwords set, 2026-12-02 (after Run 1)

Nayan Dabhi (project lead) ran `database/install/set_initial_passwords.sql` himself. Check by Claude Code in the database
(only flags, no password data): RAHUL, PRIYA, AMIT and DCM_ADMIN all show a password SET (`SHA512-CHAIN`, 20 000 rounds),
`must_change_password` = `Y`, `is_locked` = `N`, `failed_login_count` = 0. This satisfies the first part of MA-01 (the
browser-independent columns); MA-01 is closed together with the browser tests. Phase 02 part 1 was committed and pushed by the
project lead (commit `84ec5b6`).

## Run 2 - Part 2 (APEX applications), 2026-12-02

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), for the project lead Nayan Dabhi. No browser test was run (by instruction). |
| Environment | DEV, APEX 26.1.5, workspace TIPLERP, schema WKSP_TIPLERP. Applications `DCM-MASTER` 1100, `DCM-FIN` 1110, `DCM-INV` 1112 (D-039). |
| Scope | Build and deployment checks of the three applications, a database re-run of the phase 02 and phase 01 test scripts after the package additions (D-041), and HTTP checks of the deployed login pages. |

### Results

| Check | Test | Result |
|---|---|---|
| `apex validate` of the three source folders | MA-02 (part) | PASS. "Validation successful.", no warnings. Two problems were fixed first: a `process` inside Page 0 is not accepted by the compiler (D-040); regions on the standard page template need the slot `body`, not `contentBody`. |
| `apex import -id` of 1100, then 1110, then 1112 | MA-02 | PASS. "Import successful." for each. |
| Dictionary: ids, upper-case aliases, `APP_CODE` | MA-02 | PASS. 1100 `DCM-MASTER` (empty), 1110 `DCM-FIN` = FIN, 1112 `DCM-INV` = INV. Each has pages 0, 1 `HOME`, 9998 `CHANGE_PASSWORD`, 9999 `LOGIN`. |
| Dictionary: subscriptions | MA-02 | PASS. In `DCM-FIN` and `DCM-INV`: authentication, authorization, 1 application item, 1 computation and 4 processes are subscribed to 1100 with `subscription_needs_refresh` = No (10 of 10). `APP_CODE` shows "needs refresh" by design (own value). |
| Dictionary: authentication | MA-03, MA-42 (configuration) | PASS. Scheme "DCM User Login", type Custom, cookie name `&WORKSPACE_COOKIE.` in all three applications. |
| Dictionary: logo and css | MA-15, MA-19 (configuration) | PASS. Logo is `&DCM_HEADER_HTML!RAW.` (type Custom Logo); css file urls are the theme css process and `#APP_FILES#dcm-theme.css`. |
| Authorization expression per user (`has_app_access` with the app code of the application setting, in an APEX session of each application) | MA-06, MA-07, MA-08 (logic) | PASS. RAHUL: FIN allowed, INV refused. PRIYA and AMIT: INV allowed, FIN refused. DCM_ADMIN: both. `DCM-MASTER` (empty `APP_CODE`): everybody refused. The scheme itself (`apex_authorization.is_authorized`) in a fresh session: PRIYA on INV allowed. |
| Parse check of every PL/SQL snippet in the applications (login wrapper, authorization, header computation, logo and css processes, redirect and visit processes and their conditions, change-password process) with `dbms_sql.parse` | all | PASS. 10 of 10 parse. |
| Header html, page alias lookup, change-password url in an APEX session of `DCM-FIN` as RAHUL | MA-15, MA-11 (parts) | PASS. Badge `DCM` and `DCM Shriram`; `apex_page.get_url(p_page => 'CHANGE_PASSWORD')` gives `.../dcm-fin/change_password`; alias `HOME`, title `Home`; `APP_CODE` = FIN. |
| Login through `apex_authentication.login` of application 1110 with a temporary user (removed afterwards) | MA-26, MA-36 (part), MA-41 (preparation) | PASS for the wrong password: not authenticated, `failed_login_count` = 1, APEX access log shows `AUTH_UNKNOWN_USER` with the custom text "Invalid username or password.". **Open (F1):** the correct password for the same user name in a new session was not authenticated, `authenticate` was not called (count stayed 1) and APEX logged no second attempt. This is the S2 finding reproduced on the real application; MA-41 in the browser decides. |
| HTTP: `dcm-fin/login`, `dcm-inv/login`, `dcm-master/login` | MA-05 (part) | PASS. 200, login form with `P9999_USERNAME` and `P9999_PASSWORD`. `dcm-fin/home` without a session: 302 to the login page. |
| HTTP: theme css with the session cookie | MA-19 (plumbing), MA-21 | PASS. 200, `Content-Type: text/css`, `Cache-Control: no-cache`, body `:root{--dcm-hd:#1c1f24;...}`. Without the cookie: 302. (A first version with an `apex_page.get_url` url was double encoded and failed; fixed, D-041.) |
| HTTP: logo process with the session cookie (test logo uploaded by `dev_set_test_logo.sql`, then removed by `dev_remove_test_logo.sql`) | MA-16 (plumbing), MA-21 | PASS. 200, `Content-Type: image/png`, `Cache-Control: no-cache`, a valid 120 x 36 PNG; `Content-Security-Policy: default-src 'none'; sandbox`. Without the cookie: 302. |
| `phase_02_db_tests.sql` re-run after the package additions | MA-23, MA-25 to MA-39 | PASS. 6 + 12 + 30 = 48 of 48 (new: MA-23.12 `serve_theme_css`, MA-35d `get_password_rules_text`). One login check 0.39 s. |
| `phase_01_tests.sql` re-run | MA-24 | PASS. 24 of 24. |

### State of the database after the run (checked)
4 users unchanged (password set, `must_change_password` = `Y`, no failed logins, no lock), 0 `ZZTEST` users, 0 rows in `dcm_error_log`,
0 rows in `dcm_activity_log`, no logo uploaded, 0 invalid DCM objects.

### Not run (waiting for the browser tests, run sheet at the end of `test-plan.md`)
MA-01 (second part), MA-03 to MA-22 (browser parts), MA-36 (browser part), MA-40, MA-41, MA-42. Phase 02 stays open until they pass.

### Defects and findings
- No defect in the delivered applications is known. Findings during the build are in D-040 (Page 0 processes), D-041 (css url) and the
  README section 10 (F1 reproduced).
- The browser could show issues that no database check can: how the custom logo html is placed in the Universal Theme header, whether the
  custom login text is the only message on the login page, and the login retry (F1).

## Run 3 - Browser tests, first session, 2026-12-02

| Item | Value |
|---|---|
| Tester | Nayan Dabhi (project lead), in a browser. Claude Code only recorded the results below as reported. |
| Environment | DEV, applications `DCM-MASTER` 1100, `DCM-FIN` 1110, `DCM-INV` 1112 as imported in Run 2. |
| Users | RAHUL, AMIT, DCM_ADMIN (their own new passwords, set at the forced first-login change). PRIYA was not mentioned in the report. |

### Results

| Test | Result | Evidence given by the tester |
|---|---|---|
| MA-41 (finding F1) | **PASS** | After a wrong password APEX shows "Invalid username or password. Please wait 4 seconds to sign in again." After waiting, the correct password works. So **F1 is the built-in APEX login throttling, not a defect** (F1 and risk R7 closed, D-042). |
| MA-36 (browser part, partly) | PASS for two of four cases | A wrong password and a wrong user name (`XYZ123`) show the same generic message. **Not run:** a locked user and an inactive user in the browser. |
| MA-40 | **PASS** with observation OBS-02-01 | Empty fields, a 9-character password ("must have at least 10 characters"), a wrong current password ("The current password is incorrect.") and a different confirmation ("not the same") each show their message. A valid change shows "Your password has been changed." and opens Home with the header. |
| MA-42 and MA-03 | **PASS** | DCM_ADMIN logged in at DCM-FIN and opened DCM-INV with no second login (same session id). |
| MA-04 | **PASS** | Sign Out in DCM-INV, then DCM-FIN asked for a login. |
| MA-06 | **PASS** | RAHUL: DCM-INV refused with "You are not allowed to use this application."; DCM-FIN opens. |
| MA-07, MA-08 | **Not evidenced** | The report names only RAHUL. PRIYA does not appear in the visit log; AMIT's refusal at DCM-FIN was not reported. Treated as not run until the evidence exists. |
| MA-15, MA-16, MA-17 | **PASS** | Header shows the DCM badge and "DCM Shriram"; after `dev_set_test_logo.sql` the picture replaced the badge; after `dev_remove_test_logo.sql` the badge returned. |
| MA-11 | **PASS** | `dcm_activity_log` has only `HOME` rows: RAHUL / FIN, DCM_ADMIN / FIN and INV, AMIT / INV. |
| MA-13 | **PASS** | No row for the login page or the change-password page; the refused INV visit by RAHUL is not logged. |

### Observations

- **Observation OBS-02-01 (not a failure of access; proposal pending, README Q19).** While a password change is pending, typing the
  Home URL goes to the LOGIN page and not back to the change-password page. Access stays blocked. Likely cause (checked in the
  dictionary, not yet in the browser): `rejoin_existing_sessions` is `Disabled` in all three applications, so a URL typed without
  `session=` starts a new session, and a new session has to log in again; the forced redirect then sends the user to the change page.
  The redirect process itself was seen working (login ends on the change-password page). What is not yet shown is a redirect from another
  page *inside* the same session.
- **Observation OBS-02-02.** The login message is "Invalid username or password." followed by APEX's own throttle text "Please wait N
  seconds to sign in again." (4 seconds on the first failure; the wait grows with more failures). The text is added by APEX for every
  failed attempt, also for an unknown user name, so it does not tell the cases apart. D-033 asked for the one message; the extra sentence
  is accepted unless the project lead decides otherwise (README Q20).
- Closed: finding F1 and risk R7. The throttle wait delays a retry; a throttled attempt never reaches `dcm_auth_pkg.authenticate`, so it is
  not counted, and the lock rule (`MAX_FAILED_LOGINS` real failures, D-034) is unchanged. One earlier database-only result is not
  explained by a 4-second wait: spike S2 saw no processing of a retry for more than 8 minutes. It was measured without a browser through
  `apex_session.create_session`; this run shows the real behaviour, so S2's long wait is taken as a limit of that test method.

### State after Run 3
Tests not yet run are listed in the section below and in the answer to the project lead; Phase 02 stays open.

### Tests still NOT RUN after Run 3

| Needs a browser | Can be run by Claude Code (no browser) |
|---|---|
| MA-05 (new window, requested page opens after login) | MA-01 (read-only query; wording must be adjusted, see below) |
| MA-07 PRIYA, MA-08 AMIT (access at both applications) | MA-12 (`get_recent_pages_json`) |
| MA-09 inactive user | MA-22 (change in the master, import, subscription flags, re-import of the shells) |
| MA-10 authorization once per session | |
| MA-14 visit record fails, page still opens | |
| MA-18 company name cache across connections | |
| MA-19 and MA-20 theme colour change and reset | |
| MA-36 locked user and inactive user in the browser | |
| MA-40 second part: another page inside the same session (keep `session=` in the address) | |

Already passed and not repeated: MA-02, MA-21 (curl, Run 2), MA-23 to MA-39 database parts (Runs 1 and 2), MA-24 (re-run at phase close).
MA-01 note: after Run 3 RAHUL, AMIT and DCM_ADMIN have `must_change_password` = `N` (they changed it), so the plan's expected `Y` for all
four no longer holds; the check will be changed to "hash columns filled, not locked, count 0, flag `Y` for a user who has not logged in yet
(PRIYA) and `N` after the change".

## Run 4 - Self-run tests MA-01, MA-12, MA-22, 2026-12-02

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), for the project lead Nayan Dabhi. No browser. |
| Environment | DEV, applications 1100, 1110, 1112 as imported in Run 2. State of the database at the start: users as left by Run 3 (RAHUL, AMIT and DCM_ADMIN changed their passwords, PRIYA has not logged in yet). |
| Basis | Decisions D-043 (Q19, Q20, MA-01 reworded, MA-40 second part reworded). |

### Results

| Test | Result | Evidence |
|---|---|---|
| MA-01 (reworded) | **PASS** | All four users: `password_hash`, `password_salt`, `password_scheme` (`SHA512-CHAIN`), `password_rounds` (20 000) and `password_changed_at` filled; `is_locked` = `N`; `failed_login_count` = 0; `locked_at` null. `must_change_password` = `N` for AMIT (changed 17:08), RAHUL (17:14) and DCM_ADMIN (17:16); `Y` for PRIYA, who has not logged in since the script (password set 16:46). No workspace account is used. |
| MA-12 | **PASS** | `get_recent_pages_json('RAHUL')` returns one entry: app `FIN`, page `HOME`, title `Home`, visited `2026-12-02T11:54:23Z` (= 17:24:23 local, the newest of RAHUL's four `HOME` rows, which collapse to one entry). `menuCode` is empty because `HOME` belongs to no menu in `dcm_menu`; this is the "when the page belongs to a menu" case of the plan (the menu lookup itself is MA-23.7). |
| MA-22 | **PASS** | Baseline: refusal text identical in 1100, 1110, 1112, flag No. Step 1: text of `DCM-MASTER` changed to "... (v2)", validated and imported: 1100 shows v2; 1110 and 1112 keep the old text and show `subscription_needs_refresh` = **Yes**. Step 2: the same text put into the shell sources ("regenerated" from the master), validated and imported: 1110 and 1112 show v2 and the flag is **No**. |
| MA-22 restore | done | The three `authorizations.apx` files were copied back from a backup made before the test; `diff -r` of the three source folders against the backup: identical. Re-imported in order 1100, 1110, 1112 ("Import successful." for each). Final dictionary check: refusal text original in all three; in each shell 8 of 8 subscribed components in sync (authentication 1, authorization 1, item 1, computation 1, processes 4) and 0 needing refresh; `APP_CODE` needs refresh by design; `APP_CODE` values empty / FIN / INV. |

### Observation OBS-02-03 (found while checking the state afterwards)
`dcm_error_log` has one row, written at 17:28:02, module `dcm_portal_pkg.record_page_visit`, message "ORA-20202: Application not found or
inactive.", context `DCM_ADMIN / ` (empty application code). It is **not** from this run (no page was rendered by Claude Code) and not from
the earlier database tests (their own rows were removed, `dcm_error_log` had 0 rows at the end of Run 2). It fits a page view by DCM_ADMIN
in `DCM-MASTER` during the browser session: the master has an empty `APP_CODE`, so the visit process calls `record_page_visit` with no
application. The behaviour is as designed (D-026: the page opens, the error is logged), but the master is not a business application and
should not log an error for every page view. Proposal in README Q21. The row is kept as evidence.

### Correction to Run 2
Run 2 states "10 of 10" subscribed components in sync per shell. That count was taken before the theme-css item and computation were
removed again (D-041); the final design has 8 per shell (1 + 1 + 1 + 1 + 4), as now checked. The Run 2 text is not edited.

### Dry run of the browser checklist statements
All database statements of the browser checklist (theme token save and reset, company name, role off and on, user inactive and active, lock
and unlock, rename of a user and back) were executed inside one transaction and rolled back: 7 of 7 updates matched one row, the packages
accepted the calls, and the state afterwards is unchanged (4 users, PRIYA active and unlocked, role `STORE_OFFICER` active, header colour
`#1c1f24`, company name `DCM Shriram`).

### Tests still NOT RUN after Run 4 (all need a browser)
MA-05, MA-07, MA-08, MA-09, MA-10, MA-14, MA-18, MA-19, MA-20, MA-36 (locked and inactive user), MA-40 second part. Checklist: see the
answer to the project lead of 2026-12-02 and the browser run sheet in `test-plan.md`.

## Run 5 - Browser tests, second session, 2026-12-02 (recorded 2026-12-03)

| Item | Value |
|---|---|
| Tester | Nayan Dabhi (project lead), in a browser, with his own SQLcl for the DEV database changes. Claude Code only recorded the results below as reported. |
| Environment | DEV, applications `DCM-MASTER` 1100, `DCM-FIN` 1110, `DCM-INV` 1112 as imported in Run 2 (before the change of Run 6). |
| Users | RAHUL, PRIYA, AMIT, DCM_ADMIN. Every DEV change made for a test was undone by the tester (stated per test). |

### Results

| Group | Test | Result | Evidence given by the tester |
|---|---|---|---|
| A | MA-05 | **PASS** | `dcm-inv/home` opened without a session: login page; after login as AMIT the INV Home page opened. |
| A | MA-08 | **PASS** | AMIT: DCM-INV opens (see MA-05); DCM-FIN is refused. |
| B | MA-40 part 2 | **PASS** | PRIYA, on the change-password page, typed the Home address with `session=` kept: back on the change-password page. (MA-40 is now PASS in both parts: first part in Run 3.) |
| B | MA-07 | **PASS** | PRIYA: DCM-INV opens, DCM-FIN is refused. |
| B | MA-10 | **PASS** | Role `STORE_OFFICER` deactivated in the database; the user was refused after sign out and a new login; after the undo the login works again. |
| C | MA-36 (browser part) | **PASS** | A locked user and an inactive user both get "Invalid username or password." followed by the APEX wait sentence (accepted, D-043). With the unknown-user and wrong-password cases of Run 3 all four browser cases are now covered. |
| C | MA-09 | **PASS** | After `unlock_user` and `is_active = 'Y'` PRIYA logs in. |
| D | MA-19 | **PASS** | Header turned dark red after `save_theme_token` (`HEADER_BG`). |
| D | MA-20 | **PASS** | Back to `#1c1f24` after `reset_theme`. |
| D | MA-18 | **PASS** | After the company-name change "DCM Shriram TEST" appeared within 60 s and stayed; the undo restored "DCM Shriram". |
| D | MA-14 | **PASS** | With the user renamed the page still opened. `dcm_error_log` row: module `dcm_portal_pkg.record_page_visit`, message "ORA-20201 Portal user RAHUL not found or inactive.", context "RAHUL / FIN"; no password in it. Undo done. |

### Check by Claude Code afterwards (Run 6, 2026-12-03, read-only)
`dcm_error_log` holds exactly two rows: id 5 (17:28:02, OBS-02-03) and id 6 (17:59:35, the MA-14 row, as described above). The sample
users are back to normal (4 users, all active, none locked, no password flag `Y`). 0 invalid DCM objects.

### State after Run 5
All 42 tests of the plan now have a PASS in some run (list in Run 6). Phase 02 stays open for question Q21, the closing regression and the
review (Run 6).

## Run 6 - Q21 fix, closing regression, 2026-12-03

| Item | Value |
|---|---|
| Tester | Claude Code (AI agent), for the project lead Nayan Dabhi. No browser (an AI agent cannot sign in without the users' passwords). |
| Environment | DEV, APEX 26.1.5, workspace TIPLERP, schema WKSP_TIPLERP. |
| Basis | Q21 answered "yes" by the project lead (D-044). |

### Change (OBS-02-03 / Q21)
The server-side condition of the application process `DCM_RECORD_PAGE_VISIT` is now
`apex_authentication.is_authenticated and :APP_PAGE_ID <> 9998 and apex_app_setting.get_value('APP_CODE') is not null`
in `apex/dcm-master/`, `apex/dcm-fin/` and `apex/dcm-inv/` (`shared-components/app-processes.apx`). A backup of `apex/` was made before the edit
(scratchpad, outside the repository).

| Check | Result |
|---|---|
| `apex validate` of the three folders | PASS, "Validation successful." for each |
| `apex import -id` 1100, then 1110, then 1112 | PASS, "Import successful." for each |
| Dictionary: condition of `DCM_RECORD_PAGE_VISIT` | PASS. New text in all three applications; shells `is_subscribed` = Yes, `subscription_needs_refresh` = No |
| Existing `dcm_error_log` rows | Left as evidence: id 5 (OBS-02-03) and id 6 (MA-14), unchanged |

### MA-11 and MA-13 repeated by Claude Code (database simulation, not a browser)
Method: for each case an APEX session of the application was created with `apex_session.create_session`; the condition and the process code were
read from `apex_application_processes`, the condition was evaluated and, when true, the process code was executed, with `v('...')` in place of
the bind variables. Session sign-in was assumed true (`is_authenticated` cannot be true without a login); everything else is the deployed text.

| Case | Process ran? | Rows added to `dcm_error_log` | Rows added to `dcm_activity_log` | Result |
|---|---|---|---|---|
| `DCM-MASTER`, page 1, DCM_ADMIN (empty `APP_CODE`) | No | 0 | 0 | PASS - the OBS-02-03 noise is gone |
| `DCM-FIN`, page 1, RAHUL | Yes | 0 | 1 (FIN, HOME) | PASS (MA-11 behaviour kept) |
| `DCM-INV`, page 1, AMIT | Yes | 0 | 1 (INV, HOME) | PASS (MA-11 behaviour kept) |
| `DCM-FIN`, page 9998 (change password), RAHUL | No | 0 | 0 | PASS (MA-13: no row for the change-password page) |

The login page (9999) is not authenticated, so the same condition is false there; a refused page stops at the authorization scheme before the process.
Both are unchanged by this edit and were shown in Run 3 (MA-13).
**Side effect and clean-up:** the first attempts committed 4 `HOME` rows (ids 41 to 44, 2026-12-03 10:15, RAHUL/FIN and AMIT/INV) because the
test sessions were created one after another. They were deleted by id afterwards (`dcm_activity_log` is back to 27 rows, last id 40).
**Not done:** a click-through in a browser of the changed applications. One minute is enough to confirm it (see the closing report): sign in at
`dcm-fin/home` as RAHUL and check that a new `HOME` row appears.

### Closing regression
| Script | Result |
|---|---|
| `database/tests/phase_02_db_tests.sql` | **48 of 48 PASS** (DB2-01 to DB2-06, MA-23.1 to MA-23.12, MA-25 to MA-39 database parts, MA-32a to e, MA-CLEAN). One login check 0.35 s. |
| `database/tests/phase_01_tests.sql` (MA-24) | **24 of 24 PASS** (DB-01 to DB-15, DB-25; DB-16 to DB-22, DB-26) |

State after the run (checked): 4 users, 0 `ZZTEST` users, 2 rows in `dcm_error_log` (the evidence rows), 27 rows in `dcm_activity_log`, 91 DCM
objects, 0 invalid.

### Status of every test of the plan after Run 6

| Tests | Result | Run |
|---|---|---|
| MA-01, MA-12, MA-22 | PASS | 4 |
| MA-02, MA-21 | PASS | 2 |
| MA-03, MA-04, MA-06, MA-13, MA-15, MA-16, MA-17, MA-41, MA-42 | PASS | 3 |
| MA-05, MA-07, MA-08, MA-09, MA-10, MA-14, MA-18, MA-19, MA-20 | PASS | 5 |
| MA-11 | PASS | 3 (browser), repeated in 6 after the Q21 change (simulation) |
| MA-36, MA-40 | PASS (database part Run 1; browser parts Run 3 and 5) | 1, 3, 5 |
| MA-23, MA-24, MA-25 to MA-35, MA-37 to MA-39 | PASS | 1, 2, 6 |

42 of 42 tests PASS. No open defect. Open points are in the README (section 8 and 10) and in `review-checklist.md`.

## Phase close, 2026-12-03

Review (DB-23 equivalent) PASS, signed by Nayan Dabhi, 2026-12-03 (`review-checklist.md`). The optional browser check of the Q21 fix was skipped by the project lead (D-045); Run 6 simulation stands. 42 of 42 tests PASS. Phase 02 closed.
