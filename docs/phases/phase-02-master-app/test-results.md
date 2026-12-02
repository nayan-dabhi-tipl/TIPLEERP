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
