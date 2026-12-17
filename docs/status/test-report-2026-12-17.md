# Test pass 1 - release v1.0.0 on DEV (2026-12-17)

Report only: nothing was fixed. Tester: Claude Code (automated browser walkthroughs with Puppeteer and headless Chrome, the existing
`tools/test` scripts, suite R). Environment: DEV, core 1.16.0, APEX 26.1.5, branch `module-v1` at `6933d7e`.
Screenshots: `~/ptl-screenshots/test-pass-1/` (sub-folders A to G). Logs of suite R: `~/.cache/ptl-test/suite-tp1/`.

**How the users were tested.** The real demo users' passwords are not stored locally and were not used. As the existing tools do, the
walkthroughs used temporary copies with the same roles and a random local password: ZZTP1_ADMIN (copy of DEMO_ADMIN), ZZTP1_PLANT,
ZZTP1_HR, ZZTP1_SAFETY, ZZTP1_EMP and ZZTP1_DCMADM (copy of DCM_ADMIN), plus ZZ_TESTER and the App Admin ZZ_APPADMIN@EXAMPLE.COM
(see section 4). The checks on DEMO_EMP (lockout, PROD block) and on RAHUL, PRIYA and AMIT (inactive) need no password.

**Not run.** The sample fixture window (`tools/test/fixture_window.sh open`) was refused by the session's permission check, so suite R ran
on the current demo state. Its steps that need the sample users and DEMO applications are "not proved", not "passed".

## 1. Summary

### Parts A to G

| Part | Result | Notes |
|---|---|---|
| A Sign-in and security | **Fail** | 5 layouts OK (each 1366 + 390 px, axe 0; HERO restored); generic message; old hash re-hashed to PBKDF2-SHA512; RAHUL/PRIYA/AMIT refused (INACTIVE logged); lockout after 5 wrong passwords, Locked badge, Unlock + change log row; password rules on change (length, user name, digit, same, history, wrong old password); Change password in the portal, console and DCM-MOC user menus; sign-in log rows, filters, IP. **Fails:** Reset password from the User dialog does not work (TP1-01); sign-in rows lost during suite R (TP1-02). The forced change for a temporary password was proved in Part D (App Admin first sign-in), because the reset could not set one. |
| B Portal as App User (DEMO_PLANT, DEMO_HR, DEMO_SAFETY) | Pass | Greeting, exactly the granted tiles (8 / 6 / 5), no Admin Console tile, links only to own apps, tile opens the app, Quick access, search finds own menus and not others, bell, profile menu (Esc closes), theme drawer (preview, Esc, Cancel, Apply + Dark + reload, System, custom theme create/delete). A not granted app and the Admin Console are refused cleanly after sign-in ("You are not allowed to use this application" / "The Admin Console is only for the Module Admin and App Admins"). Typing any app URL without a session shows that app's sign-in page first (see suggestions). |
| C Admin Console as DEMO_ADMIN (copy) | Pass with minor defects | 22 pages: header, labels above fields, no error, no JS error, axe 0, named controls, no overflow; row dialogs open/close (Menus, Categories, Users, Roles, Parameters, Environment, Features, Users of my app). Dashboard numbers plausible (13 active apps, 0 invalid objects). Applications status filter; DCM_MOC page with Status / Schema / Source "In repo"; Disable hides the tile and refuses the URL, Enable brings it back; Register preview; User app access add / change / remove a level and the "no App Admin" warning; Branding refuses a 620 KB PNG and a GIF (logo unchanged); Environment Re-detect and an invalid ENV_TYPE refused; Health check: ERP_CMS = External (Info), 0 errors, 0 warnings. Minor defects TP1-08 to TP1-11, TP1-15, TP1-16, TP1-19. |
| D Full life cycle (ZZ Test) | Pass | Empty form and a bad e-mail / short password refused; name CMS plans ERP_CMS_2 (existing ERP_CMS is not reused); preview App ID 1123, ERP_ZZ_TEST, ZZ-TEST; progress to In setup in about 35 s; Schema card and Source line; App Admin first sign-in forced to change the password; App Admin sees only My applications and is refused on Users; adds ZZ_TESTER as App User; App settings logo -> Suggest (4 suggestions) -> Apply theme; App User sees no tile while the app is In setup (never Go live, as instructed); health check with no ZZ_TEST finding; Remove application (wrong confirmation name refused) removed the row, APEX app 1123, schema ERP_ZZ_TEST, access, logos, menus, theme, with a DELETE in the change log. |
| E All 13 DCM apps (1110-1122) | Pass with one defect | Each opens from its portal link, home with its menu cards, first menu entry opens its Coming soon page with the menu name as title, user menu has All apps / Theme / Change password / Sign out, theme drawer opens, no overflow at 390 px, no JS error. Defect TP1-06 (group label inside the h1), also reported by `check_demo.js`. |
| F ENV_TYPE | Pass | DEV badge on sign-in, portal, console and DCM-MOC; ENV_TYPE set to PROD in the console: no badge, DEMO_EMP refused with DEMO_BLOCKED ("Blocked demo user" on the Sign-in log page), DCM_ADMIN copy signs in; set back to DEV in the console. |
| G Responsive, themes, accessibility | Pass with minor defects | 168 page views (portal, DCM-MOC home, console Dashboard, Applications, Users, Sign-in log, Health check) x 390 / 768 / 1366 / 1920 px x Light / Dark x DCM / ADVANCE / LIQUID_GLASS, plus the sign-in page at 4 widths: no horizontal overflow, no overlap, axe 0 (contrast included) at 390 and 1366, no JS error, every icon button named, keyboard focus visible (the side menu shows focus as a border on the row). Print style of the Applications report: header and side menu hidden, report shown (`G/print-applications.pdf`). Defects TP1-11 and TP1-12. The automated "cut text" hits were all the hidden phone labels and the visually hidden class; they are not defects. |
| H Desktop app | Skipped | Out of scope by instruction. |

### Suite R (`run_suite_r.sh tp1 --keep-going`, 41 min, result SUITE R FAIL, 18 of 31 steps failed)

| Step | Result | Reason |
|---|---|---|
| gate_selftest | Pass | |
| phase_01_tests | Not proved | Needs the sample fixture (PRIYA inactive, ORA-20201). |
| phase_02_db_tests | Not proved | Sample fixture (RAHUL inactive). |
| phase_03_db_tests | Not proved | Sample fixture (ORA-01403 on sample rows). |
| phase_03b_core_tests | Not proved | AD-05 and SS-99 fail on sample rows (ORA-01403). |
| module_v1_admin_tests | **Fail (test out of date)** | Calls `add_repo_app`, which is now refused with ORA-20701 (TP1-04). |
| module_v2_hook_tests | Pass | |
| module_v2_theme_tests | Pass | |
| module_v2_menu_tests | Pass | |
| module_v2b_brand_tests | **Fail (test out of date)** | BR-04/08/10/13/ERR expect one SIGNIN_BACKGROUND slot, default SPLIT and a 1 MB background limit; the product now has one slot per layout, HERO and 2048 KB (TP1-04). The 500 KB logo limit itself works. |
| check_core | **Fail** | C-01, C-05, manifest, C-08, C-09, selftest (TP1-03). C-02, C-03, C-04, C-06, C-07 and the runner pass. |
| upgrade_core | **Fail** | `test_theme_data`: expected `Cache-Control: no-cache` on the theme save callbacks; manifest drift (TP1-03 / TP1-04). |
| smoke | Pass | |
| access | Not proved | FIN sample application needed (deep link, recent pages). |
| starter | Pass | |
| landing_fit | Not proved | Needs an application whose menu list overflows (sample data); keyboard step also failed. |
| landing_axe | Not proved | Selector `.ptl-r-menu .mpb .mgrid` not found (sample data or the Phase 11 layout; cause not isolated). |
| meta | Not proved | DEMO-FIN / DEMO-INV sign-in pages (samples). |
| login | Pass | |
| login_error | Not proved | DEMO-FIN sign-in page (sample). |
| identity | Not proved | FIN panel (sample). |
| css_defaults | **Fail (test out of date + samples)** | Sign-in panel colour transparent with the new layouts; DEMO-FIN parts need samples (TP1-04). |
| admin_console | **Fail (test out of date)** | Expects the Applications row to open a dialog; it opens the Application page (TP1-04). |
| theme_coverage | **Fail (test out of date)** | Its temporary `ptl_app` row is refused: ORA-20702 "Give the APEX alias" (TP1-04). |
| new_app, sync_apps, sync_check, docs_links, rename | Pass | |
| counts | Fail (expected) | Only append-only logs grew (sign-in log, error log, change log) plus audit columns; the error log rows are TP1-02. |

### Other check scripts (run after suite R)

| Script | Result |
|---|---|
| check_signin_layouts.js --quick | Fail at start (looks for the removed SIGNIN_BACKGROUND slot, nothing changed); replaced by my own walkthrough of the 5 layouts (Part A). |
| check_demo.js | 92 PASS, 10 FAIL: all the h1 group label (TP1-06). |
| check_menu_shell.js | 16 PASS, 0 FAIL. |
| check_logos.js | 18 PASS, 0 FAIL. |
| check_demo_settings.js | 25 PASS, 1 FAIL (DEMO-FIN debug check; sample application not imported). |
| check_app_shell.js | Not proved (needs sample users for the DCM apps). |
| check_lighthouse.js --console | Accessibility and Best Practices targets met; "fails" because SEO is 66 instead of the expected exact 63 (only is-crawlable failing) and the copied user has no business app. Landing page mobile Performance 64 (desktop 100). |
| check_dry_run.js, probe_contrast.js | Skipped: they need the dry-run ZZ apps and the FIN sample. |

## 2. Defects

Paths are under `~/ptl-screenshots/test-pass-1/`. "Admin" = ZZTP1_ADMIN (copy of DEMO_ADMIN). Default device: desktop Chrome 1366 x 768,
theme DCM Light.

| ID | Severity | Part | Page / app | User | Device / theme | Steps to reproduce | Expected | Actual | Screenshot | Fixed in v1.0.1 |
|---|---|---|---|---|---|---|---|---|---|---|
| TP1-01 | Major | A | Admin Console > Users > User dialog > Reset password (pages 71 / 72) | Admin | 1366, DCM Light | Users > edit ZZ_TESTER > Reset password > type any new password twice > Set password | The password is set as temporary (must change = Y) | The dialog opens with `reset-password?clear=72` and no user (User "-"); every attempt gives "User does not exist." The Module Admin cannot reset a password in the console. | A/a7-reset-short.png, A/a7-reset-dialog.png | Yes: the Reset password button passes the user; rules apply; must change at next sign-in |
| TP1-02 | Major | A | `ptl_auth_pkg.log_signin` (sign-in log) | any | - | Run suite R (many sign-ins); look at Dashboard > Latest errors and `ptl_error_log` | Every attempt has a sign-in log row | 37 attempts (OK, WRONG_PASSWORD, LOCKED, INACTIVE, UNKNOWN_USER, NO_PASSWORD) failed with ORA-12839 "cannot modify an object in parallel after modifying it" at the purge DELETE after the INSERT in one autonomous transaction, so those rows are missing from the audit log. Not reproduced in the browser walkthroughs (0 new errors there). | C/dashboard.png | Yes: serial insert, separate autonomous purge; every attempt logged on the HIGH service, 0 errors |
| TP1-03 | Major | Suite R | `core/tools/check_core.sh` (release checks C-01..C-09) | - | - | `bash core/tools/check_core.sh --with-snapshots --with-apps` | All checks pass (CLAUDE.md 5.2.5) | C-01: 84 violations (79 "foreign-object" for newer ptl_ tables the checker does not know, 5 "client-destructive" deletes in 0013 and 0026); C-05: uninstall list misses `ptl_app_schema_object`, `snapshot_client_data.sql` misses 8 K/L tables (ptl_app_theme, ptl_app_user, ptl_env_config, ptl_health_known, ptl_health_run, ptl_signin_log, ptl_user_custom_theme, ptl_user_password_history); manifest: `c07_expected.txt` has a bad name; C-08: 14 dynamic SQL hits (12 in `ptl_app_install_pkg`, accepted by D-175 but not known to the checker; 2 in `ptl_env_pkg`); C-09: 39 hits (`#00000080` in minified CSS, `1100` in the material-color bundle, "Rahul" in a comment of `core/assets/js/ptl-ui.js:184`, licence URLs, `#000000` in a test). | - | No (test tooling, not in this round) |
| TP1-04 | Major | Suite R | Test scripts | - | - | Run suite R | Tests follow the product | Out of date after later phases: `module_v1_admin_tests` (add_repo_app), `module_v2b_brand_tests` (per-layout background, 2048 KB), `core/tools/test/test_theme_data.py` (Cache-Control), `check_css_defaults.js`, `check_admin_console.js` (Applications dialog), `check_theme_coverage.js` (ORA-20702), `check_signin_layouts.js` (SIGNIN_BACKGROUND), `check_lighthouse.js` (SEO exactly 63). With these and the sample steps, suite R cannot pass. | - | No (test tooling, not in this round) |
| TP1-05 | Major | Suite R | Sample fixture | - | - | `run_suite_r.sh` without the fixture window | Suite R proves every step | 11 steps (phase 01-03b, access, landing fit/axe, meta, login error, identity, css defaults parts) still need the sample users and DEMO apps (open item since module-v2b). In this pass the fixture window could not be opened, so these steps are not proved for v1.0.0. | - | No (test tooling, not in this round) |
| TP1-06 | Major (breaks the demo check) | E | Home page of all 13 DCM apps | Admin and all demo copies | all sizes | Open any DCM app home | h1 = application name | The group label is inside the h1 ("Idea Management Portal" + "Innovation", read as one heading); `check_demo.js` fails 10 checks on it. | E/dcm-rnrss-home.png, E/dcm-idea-home.png | Yes: h1 = application name, group label in a separate line; 13 DCM apps and starter synced |
| TP1-07 | Minor | A | Portal sign-in | DEMO_EMP | 1366 | 6 wrong passwords about 7 s apart | Same generic message every time; every attempt in the sign-in log | APEX's own throttle answers "The login attempt has been blocked. Please wait N seconds" (different text), and attempts it blocks never reach the portal check, so they get no sign-in log row (e.g. no LOCKED row for the 6th attempt). | A/a5-locked-message.png | Yes: throttled attempts logged as "Too many attempts"; APEX text messages give the same generic message |
| TP1-08 | Minor | C | Sign-in log, Dashboard (Latest changes / errors), Change log | Admin | 1366 | Sign in at 11:26 IST, open Sign-in log | Local time, or the zone shown | Times are UTC without a label (05:56 for 11:26 IST). | A/a10-signin-log.png, C/dashboard.png | Yes: all times in DISPLAY_TIME_ZONE (default Asia/Kolkata) |
| TP1-09 | Minor | C | Dashboard > Latest changes | Admin | 1366 | Open Dashboard | Newest change first | Oldest first (2026-12-16 rows above today's). | C/dashboard.png | Yes: newest first by default; old saved sort preferences removed |
| TP1-10 | Cosmetic | A | Sign-in log filters | Admin | 1366 | Open the Result and Days lists | Each value once, same case, logical order | "OK" listed twice; "password expired" lower case; Days: "Last 30 days" before "Last 7 days". | A/a10-signin-log.png | Yes |
| TP1-11 | Minor | C / G | Admin Console side menu | Admin | 1366, DCM Light | Open console pages, move in the side menu with the keyboard | Labels in full | Intermittently the side menu is narrower and cuts labels ("Users & ac...", "User app acc...", "O..."); `<body>` carries both `js-navExpanded` and `js-navCollapsed`. Cause not isolated (also seen in full-page captures). | G/focus-sidenav-next-DCM.png, C/dashboard.png | Yes: menu width pinned when expanded (the narrow menu was the width animation caught mid-way) |
| TP1-12 | Minor | F / G | Admin Console header (and app header) at phone width | Admin | 390, DCM Light and ADVANCE Dark | Open the console at 390 px in DEV | DEV badge shown, as on the portal | No environment badge in the console header at 390 px. | G/DCM-LIGHT/console-dashboard-390.png, G/ADVANCE-DARK/console-applications-390.png | Yes: compact badge on phones in every application |
| TP1-13 | Cosmetic | A | Change password page; Reset password dialog | ZZ_TESTER, Admin | 1366 | Submit a password that breaks a rule | Button back to normal | The submit button keeps a spinner glyph "(" ("( Change password", "( Set password") after the error. | A/a6-change-short.png, A/a7-reset-short.png | Yes |
| TP1-14 | Minor | A | Portal Change password page (user menu) | any | 1366 | User menu > Change password | A way back (All apps / user menu / Cancel) | No navigation and no Cancel; only submit or the browser Back button. | A/a6-change-short.png | Yes: Cancel in every application; a forced change offers only Sign out |
| TP1-15 | Cosmetic | C | Dashboard | Admin | 1366 | Open Dashboard | Heading "Dashboard" like the menu entry | Heading is "Admin Console". | C/dashboard.png | Yes |
| TP1-16 | Cosmetic | C | Health check | Admin | 1366 | Open Health check | Same date format as elsewhere | "Last run 16-DEC-2026 03:43" (other pages: 2026-12-16 05:00). | C/health-check.png | Yes: YYYY-MM-DD HH24:MI |
| TP1-17 | Cosmetic | B | Access denied page (apps, console) | App Users | 1366 | Sign in on a not granted app | Friendly text in the theme | Technical second line "Access denied by Application security check" / "Page security check" and a default blue OK button. | B/plant-signin-on-idea.png, B/plant-signin-on-console.png | Yes: friendly text only, primary button "Back to my applications" |
| TP1-18 | Cosmetic | A / B | Portal header | ZZ_TESTER | 1366 | Change the password; see the success message | Message does not hide controls | The success toast covers the header search box and the avatar until closed. | A/a6-change-ok.png | Yes: page messages start below the header |
| TP1-19 | Minor | C | Application page, Disable / Enable | Admin | 1366 | Disable DCM_MOC, then Enable | "Live since" unchanged | Enable sets `live_on` to the moment of the enable (DCM_MOC now shows Live since 2026-12-17 11:36; before it was empty); the change log records only the status change. | C/application-dcm-moc.png | Yes: only Go live sets Live since; DCM_MOC set back to empty (upgrade 0028, logged) |
| TP1-20 | Minor | C | Data on DEV | - | - | Users page | No test users left in DEV | Three earlier test users are active: ZZDEMO@GMAIL.COM, ZZPULL@GMAIL.COM (must change password), ZZTEST@GMAIL.COM; they count in "Active users" and "old format" passwords. Not created by this pass; left untouched. | G/LIQUID_GLASS-LIGHT/console-users-1920.png | Yes: the 3 users deactivated (they had no access rows), logged as DATA_FIX |
| TP1-21 | Cosmetic | A | Reset password dialog | Admin | 1366 | Open Reset password | Rules above or below both password fields | "Password rules" sits between "New password" and "New password again". | A/a7-reset-short.png | Yes: rules above both fields |

## 3. Suggestions (not defects)

- Typing the URL of any application (even a granted one) without a session id shows that application's sign-in page; consider
  carrying the portal session to the applications (shared session cookie), so links in e-mails or bookmarks open directly.
- On a phone (390 px) the first-visit "How do you want the menu" dialog has its Apply / Skip buttons below the fold; a sticky footer
  would help.
- The Users and Applications lists count the 30 disabled DEMO applications and inactive sample users; a default filter "active only"
  would make the numbers easier to read.
- The logo theme name for a green and amber logo was "Orange & teal"; the naming of the hues could be checked.
- Landing page mobile Lighthouse Performance is 64 (FCP 5.9 s headless); desktop is 100.
- Health check shows ERP_CMS as External / Info; marking it as Known would keep the summary clean for demos.
- `tools/test/check_demo.js` and the `lib/users.js` copies treat every active user with an access role as a demo user (my temporary
  copies were picked up); a ZZ filter would make the check independent of other test runs.

## 4. Clean-up

Done (verified in the database after the run):

- Temporary users deleted with their roles, app access, preferences, theme preferences, custom themes, password history and activity:
  ZZTP1_ADMIN, ZZTP1_PLANT, ZZTP1_HR, ZZTP1_SAFETY, ZZTP1_EMP, ZZTP1_DCMADM, ZZ_TESTER, ZZ_APPADMIN@EXAMPLE.COM (0 left). Their
  password files in `~/.cache/ptl-test` were shredded. The temporary users of the existing scripts (ZZDM_, ZZMN_, ZZDS_, ZZLG_, ZZT45_
  and others) were removed by the scripts themselves.
- ZZ Test removed with Remove application: no `ptl_app` row, APEX application 1123 gone (17 applications, highest 1122), schema
  ERP_ZZ_TEST dropped (only ERP_CMS remains), no logo, theme, access or menu rows; the provisioning jobs are back to DISABLED.
- DEMO_EMP: unlocked in the console (is_locked N, failed count 0, password unchanged).
- ENV_TYPE: back to DEV (in the console). SIGNIN_LAYOUT_CODE: back to HERO. DEFAULT_THEME_CODE / MODE unchanged (DCM / LIGHT).
- DCM_MOC: enabled again (LIVE, 13 live applications). DCM_VMS: the temporary access of ZZ_TESTER removed again.
- No DCM application logo or theme was changed: the logo-theme check was done on ZZ Test (Suggest + Apply), so the allowed change on
  one DCM app was not needed. `check_logos.js` set and removed its own test logos (18 PASS).
- Row counts against the snapshot taken at the start of suite R: equal for every table except the append-only logs
  (`ptl_signin_log` +143, `ptl_change_log` +31, `ptl_error_log` +37, `ptl_health_run` +1) and audit columns (`ptl_app`,
  `ptl_user`, `ptl_config_param`, `ptl_env_config`, `ptl_health_finding`).

Could not restore or explain:

- DCM_MOC `live_on` is now 2026-12-17 11:36 (it was empty). Putting it back needs a direct update of a client row, which this pass
  must not do (see TP1-19).
- DCM_CMA `updated_at` / `row_version` changed at 11:37 by WKSP_TIPLERP without a change-log row; the cause was not found.
  **Fix round 1 (v1.0.1):** the change was on 2026-12-10 11:37, not on the test day: `tools/test/fixture_window.sh` (closing
  the fixture window) updated all 42 application rows by SQL, a test tool accepted in D-136. No product path skips the change log.
- The sign-in log, change log and error log keep the rows written by the tests (append-only by design).
- My own start-of-pass counts snapshots (`tp1-start`, `tp1-parts`) were removed by mistake together with the password files; the
  comparison above uses the suite R start snapshot `suite-tp1`, taken before any test data was created.
