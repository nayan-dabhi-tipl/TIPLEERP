# Phase 02 - Test plan

Users and access (checked in DEV on 2026-12-02 with `dcm_portal_pkg.has_app_access`):

| User | DCM-FIN (`FIN`) | DCM-INV (`INV`) |
|---|---|---|
| RAHUL | allowed | refused |
| PRIYA | refused | allowed |
| AMIT | refused | allowed |
| DCM_ADMIN | allowed | allowed |

Passwords: the project lead sets the four passwords with the password script (README 4.3). Browser tests use the passwords the
tester types; no password is written in this plan, in a test script or in a result file. Database tests (MA-25 to MA-36) create
their own temporary test user and a random password inside the test and roll everything back.

Database tests (MA-23 to MA-39, database parts) run in `phase_02_db_tests.sql`. The login tests insert and commit temporary users `ZZTEST_*` and delete them at the end (D-038); MA-CLEAN checks that nothing is left.

Type: `auto` = SQL or SQLcl script, `manual` = browser. The plan may be refined after the spikes S2, S3 and S5 (README section 5).

| Id | Requirement | Type | Steps | Expected result |
|---|---|---|---|---|
| MA-01 | setup | auto | Query `dcm_user` for the four sample users. | Each has `password_hash`, `password_salt`, `password_scheme`, `password_rounds` and `password_changed_at` filled, `is_locked` = `N`, `failed_login_count` = 0, `locked_at` null. `must_change_password` is `Y` for a user who has not logged in since the script ran and `N` for a user who has changed the password (reworded 2026-12-02 after Run 3). No workspace account is needed for them. |
| MA-02 | setup | auto | Query `apex_applications`. | `DCM-MASTER` (1100), `DCM-FIN` (1110), `DCM-INV` (1112, D-039) exist; aliases upper case; `DCM-FIN` and `DCM-INV` have application setting `APP_CODE` = `FIN` and `INV`; the shared components of both are subscribed to application 1100 (`is_subscribed` = Yes, `subscription_needs_refresh` = No, except `APP_CODE`). |
| MA-03 | FR-01 | manual | As DCM_ADMIN log in to DCM-FIN with the DCM password. Open DCM-INV by typing its URL (the shells have no link to another application yet; the app switcher comes in phase 04). | DCM-INV opens at once with no login page; the user name in the header is the same; no application id was typed by hand. |
| MA-04 | FR-01 | manual | Log out of DCM-INV, then open DCM-FIN. | DCM-FIN also asks for a login (the shared session ended). |
| MA-05 | FR-01 | manual | Open DCM-INV by its URL in a new browser tab with no session. | The login page appears; after login the requested page opens. |
| MA-06 | FR-03 | manual | Log in as RAHUL. Open DCM-FIN. Then type the URL of DCM-INV. | DCM-FIN opens. DCM-INV shows "You are not allowed to use this application." and no page content. |
| MA-07 | FR-03 | manual | Log in as PRIYA. Open DCM-INV, then type the URL of DCM-FIN. | DCM-INV opens. DCM-FIN is refused. |
| MA-08 | FR-03 | manual | Log in as AMIT; open DCM-INV and DCM-FIN. | DCM-INV opens, DCM-FIN is refused. |
| MA-09 | FR-03 | manual | Set `dcm_user.is_active` of PRIYA to `N` (DEV only), log in as PRIYA with the correct password. Restore `Y`. | The login is refused with the generic message. After restoring, the login works. |
| MA-10 | FR-03, D-024 | manual | Log in as PRIYA and open DCM-INV. In the database remove the grant of INV from her role (DEV only). Reload DCM-INV in the same session; then log out, log in again. Restore the grant. | In the open session DCM-INV still opens (authorization is evaluated once per session). After the new login DCM-INV is refused. |
| MA-11 | FR-25 | auto + manual | As RAHUL open the home page of DCM-FIN. Query `dcm_activity_log` for RAHUL. | A new row: user RAHUL, app FIN, page alias `HOME`, the page title, `visited_at` within one minute. |
| MA-12 | FR-25 | auto | Call `dcm_portal_pkg.get_recent_pages_json('RAHUL')` after MA-11. | The first entry is the FIN home page, with the menu code when the page belongs to a menu (DBA-03). |
| MA-13 | FR-25 | manual | Open the login page, the logo request and the theme css request. A refused page. | None of them adds a row to `dcm_activity_log`. |
| MA-14 | FR-25, D-026 | manual | Make the visit record fail in DEV (for example rename the `dcm_user` row of a user who is already logged in), open an allowed page. | The page opens; the failure is in `dcm_error_log` with the module `dcm_portal_pkg.record_page_visit`; no password or session secret in the log. |
| MA-15 | FR-04 | manual | With no logo uploaded, open the home page and a second page of DCM-FIN and DCM-INV. | A badge with the short name `DCM` and the company name `DCM Shriram` show at the left of the header on every page of both applications. |
| MA-16 | FR-04 | manual | Upload a small PNG with `dcm_portal_pkg.save_brand_asset` (DEV), reload. | The logo image replaces the badge on every page of both applications; the company name stays. |
| MA-17 | FR-04 | manual | Remove the logo (`save_brand_asset` with null content), reload. | The badge shows again. |
| MA-18 | FR-04, R1, D-025 | manual | Change `COMPANY_NAME` with `dcm_config_pkg.set_value`, commit, reload repeatedly so that different database connections serve the requests. | The new name shows in both applications within `CONFIG_CACHE_SECONDS` (60) on every request. |
| MA-19 | theme | manual | Change `HEADER_BG` with `dcm_portal_pkg.save_theme_token`, commit, reload. | The header colour changes in both applications. |
| MA-20 | theme | manual | Call `reset_theme`, commit, reload. | The default header colour `#1c1f24` returns. |
| MA-21 | security | manual | Request the logo and theme css URLs without a session. | They are served only inside a session (also the public session of the login page, D-041); without the session cookie the answer is a redirect to the login page. No other data is returned. (Checked with curl in Run 2: theme css with cookie 200 `text/css`, without cookie 302.) |
| MA-22 | subscription, D-029 | manual | Change the refusal text in DCM-MASTER and import it. Check `subscription_needs_refresh` of the subscribers. Regenerate DCM-FIN and DCM-INV from the master and import them. | Before regenerating: flag = Yes. After: both show the new text and the flag is No. |
| MA-23 | DBA | auto | New DB tests for DBA-01 to DBA-08 in `database/tests/phase_02_db_tests.sql` (reported as MA-23.1 to MA-23.11; structure checks DB2-01 to DB2-06): header html escapes `<`, `&` and quotes in the name; badge when no logo; logo `img` when a logo exists; menu code found from the page alias; cache refreshed after the configured seconds; `is_active_user`; `record_page_visit` does not raise and logs. | All PASS. |
| MA-24 | regression | auto | Run `database/tests/phase_01_tests.sql`. | DB-01 to DB-26 PASS (after every change to a phase 01 package). |
| MA-25 | D-020 | auto | `dcm_auth_pkg.authenticate` with the correct password of a temporary test user. | Returns `true`; `failed_login_count` = 0; `is_locked` = `N`. |
| MA-26 | D-020, D-031 | auto | Same user, wrong password. | Returns `false`; `failed_login_count` = 1; no exception; no row in `dcm_error_log`. After a `rollback` of the calling transaction the count is still 1 (autonomous update). |
| MA-27 | D-020 | auto | Same user: `MAX_FAILED_LOGINS` wrong passwords in a row, then the correct password. | After the last wrong one `is_locked` = `Y` and `locked_at` is set; the correct password is then also refused (`false`). The refusal is the same as for a wrong password. |
| MA-28 | D-020 | auto | `set_password` (administrator reset) on the locked user with a new random password. | `is_locked` = `N`, `failed_login_count` = 0, `password_changed_at` updated; the old password is refused; the new one works. |
| MA-29 | D-020 | auto | Inactive test user with the correct password. | Returns `false`; `failed_login_count` is not increased. |
| MA-30 | D-020 | auto | A user name that does not exist. | Returns `false`; no exception; no row is created; the answer is the same as for a wrong password. |
| MA-31 | D-020 | auto | Two wrong passwords, then the correct one. | `failed_login_count` goes 1, 2, then back to 0; the user is not locked. |
| MA-32 | D-020 | auto | After the tests above, search every character column of every DCM table (including `dcm_error_log` and `dcm_activity_log`) for each test password, and the source of `dcm_auth_pkg`, `dcm_portal_pkg`, `dcm_config_pkg`, `dcm_log_pkg` for the parameter names `p_password` and `p_new_password` next to logging or insert statements. | No plain-text password anywhere. `password_hash` is neither the password nor an unsalted hash of it. Nothing in the source writes a password to a table, to the log or to `dbms_output`. |
| MA-33 | D-020 | auto | Set the same password for two test users. | Different `password_salt` and different `password_hash`. |
| MA-34 | D-020 | auto | Test user whose `password_hash` is null tries to log in; then `set_password`, then log in. | First `false`, then `true`. |
| MA-35 | D-020, D-033 | auto | `set_password` with a password shorter than `PASSWORD_MIN_LENGTH`, one with no digit, one with no letter. | The named exception of the package is raised each time; the old password is unchanged. A password with 10 or more characters, a letter and a digit is accepted. Changing `PASSWORD_MIN_LENGTH` in `dcm_config_param` changes the rule without a deployment. |
| MA-36 | D-020, D-023 | auto + manual | `dcm_portal_pkg.is_active_user` for an active, an inactive and an unknown user. In the browser a wrong password, a locked user and an unknown user. | `Y`, `N`, `N`. The login page shows the same generic message "Invalid username or password." for all three browser cases and for a locked and an inactive user (D-033). |
| MA-37 | D-034 | auto | Lock a test user (MA-27). Set its `locked_at` back by `LOGIN_LOCK_MINUTES` plus one minute (test only). Log in with the correct password. | The lock expires: `authenticate` returns `true`, `is_locked` = `N`, `failed_login_count` = 0, `locked_at` null. Just before the time (minus one minute) the user is still refused. |
| MA-38 | D-034 | auto | Lock a test user, call `unlock_user`. | `is_locked` = `N`, `failed_login_count` = 0, password unchanged (the old password still works). |
| MA-39 | D-032 | auto | `set_password` on a test user, then read `must_change_password`. Call `change_password` with a wrong old password, then with the right old password and a valid new one. | After `set_password` the flag is `Y`. The wrong old password raises the named exception and counts as a failed attempt. After a valid change the flag is `N`, `password_changed_at` is updated, the old password no longer works and the new one does. A new password equal to the old one is rejected. |
| MA-40 | D-032 | manual | Log in as a user with the password set by the script (flag `Y`). First part: the change-password page opens at once. Second part (reworded 2026-12-02, Q19): in the same session open another page with `session=` kept in the address, for example the Home page copied from the change-password address with only the page alias changed. | Login succeeds and the change-password page opens; every other page opened inside the same session redirects to it until the password is changed. A Home address typed without `session=` shows the login page (Rejoin Sessions is off, accepted) and after login the change-password page opens. After the change the user reaches the application and the flag is `N`. |
| MA-41 | S2 finding F1 | manual | At the login page type a wrong password, then the correct one (same user, same application), without waiting. Repeat in a second application. | Expected: the second attempt succeeds. If APEX blocks the retry (see README 5.2, finding F1), the block time and the reason are recorded and the design of the lock (D-034) is adjusted. |
| MA-42 | S2, FR-01 | manual | Log in at DCM-FIN, then open DCM-INV in the same browser (same cookie) with and without `session=` in the URL. | One login serves both applications; the cookie name is the workspace cookie. |


## Browser run sheet (for the project lead)

Base URL: `https://<host>/ords/r/tiplerp/` (the host of the Autonomous Database). Pages: `dcm-fin/login`, `dcm-fin/home`, `dcm-inv/login`,
`dcm-inv/home`, `dcm-fin/change_password`. Use a private window per user. Every user's first login ends on the change-password page
(password set by the script, `must_change_password` = `Y`); choose a new password of at least 10 characters with a letter and a digit.
`PRIYA` and `AMIT` must make their first login at DCM-INV (at DCM-FIN they are refused before the password page).

| Step | Tests | User and URL | Do | Expect |
|---|---|---|---|---|
| 1 | MA-41, MA-36 | AMIT at `dcm-inv/login`, then RAHUL at `dcm-fin/login` | Wrong password, then at once the right one. Also once a wrong user name. | Only "Invalid username or password." shows. The second try works and lands on the change-password page. If the second try is blocked: write down the time and for how long. |
| 2 | MA-40 | the same two users, on the change-password page | Type the Home URL; try a 9-character password; a wrong current password; confirmation different; then a valid one. | Home URL goes back to the change page; each error shows its own message; the valid one lands on Home. Check: `select user_name, must_change_password from dcm_user;` gives `N`. |
| 3 | MA-42, MA-03, MA-04, MA-05 | DCM_ADMIN at `dcm-fin/login` (first login: change password) | Then in the same browser open `dcm-inv/home`, also with `?session=` removed. Sign Out in INV, open `dcm-fin/home`. Then a new private window: `dcm-inv/home`. | INV opens without a second login. After Sign Out, FIN asks for a login. The new window shows the login page and after login opens the Home page. |
| 4 | MA-06, MA-07, MA-08 | RAHUL, then PRIYA (first login at `dcm-inv/login`, change password), then AMIT | RAHUL: `dcm-fin/home` then `dcm-inv/home`. PRIYA and AMIT: `dcm-inv/home` then `dcm-fin/home`. | RAHUL: FIN opens, INV shows "You are not allowed to use this application." PRIYA and AMIT: INV opens, FIN is refused. |
| 5 | MA-15, MA-16, MA-17 | any user on `dcm-fin/home` and `dcm-inv/home` | Look at the header. In SQLcl run `@dev_set_test_logo.sql` (folder `database/install`), reload. Run `@dev_remove_test_logo.sql`, reload. | Badge `DCM` and `DCM Shriram` on both. After the first script a picture replaces the badge. After the second the badge is back. |
| 6 | MA-11, MA-12, MA-13 | RAHUL on `dcm-fin/home` | Open Home, then run: `select u.user_name, a.app_code, l.page_alias, l.page_title, l.visited_at from dcm_activity_log l join dcm_user u on u.id = l.user_id join dcm_app a on a.id = l.app_id order by l.visited_at desc fetch first 5 rows only;` | A row RAHUL, FIN, HOME, Home, within a minute. No rows for the login page, the change-password page or a refused page. |

After the run: send the results (and for step 1 any block time) so they are written to `test-results.md` as Run 3.
