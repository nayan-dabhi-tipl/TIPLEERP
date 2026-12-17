# Phase 03c - Test results

One section per run. Never edit a past run; add a new one.

## Run P0 - baseline before the first change (T01, 2026-12-04) - COMPLETE
Commit `ec53db8`, tag `before-03c` on it. Counts snapshot `p03c` (17:36) and **the T01 backup `~/dcm-backups/20261204-173629`** (manifest 244 lines OK, 252 files, mode 700, 0 `ZZ` rows) taken with no other session running. Earlier attempts (16:41 to 17:30) ran while a second runner session was active and are not counted; the partial backup `20261204-171414` was renamed `.incomplete`; `20261204-171812` passes its manifest and has 0 `ZZ` rows but was taken while the other session was still open, so it is not the T01 backup. Both other folders are kept as they are (project lead's decision).

Suite R, 17:38 to 18:52 (74 minutes; earlier runs took about 20):

| Test | Result |
|---|---|
| Database scripts `phase_01` 24, `phase_02_db` 48, `phase_03_db` 26, `phase_03b_core` 26 | 124 PASS, 0 FAIL |
| `check_core.sh --with-snapshots --with-apps` | all PASS (C-01 to C-07, C-09, manifest, self-test, runner); C-08 SKIPPED (built in T19) |
| Smoke suite S | 56 PASS, 0 FAIL |
| `check_access.js` | all PASS |
| `check_landing_fit.js --check p03c` | **6 FAIL**: stacked layout 360x800 only (RAHUL, PRIYA, AMIT, with and without history); greeting 26 to 27 px lower than the baseline `before`, every later top and the page height shifted by the same amount. All fit-mode cells and behaviour checks PASS. Cause (analysis, not yet fixed): the baseline `landing-before.json` (14:16) has no greeting heading record, so the time-of-day correction of the script does not apply; at 360 px "Good afternoon, <name>" wraps to two lines and "Good evening, <name>" does not. The run started 17:49 (evening); CR-01 Run C4 ran in the afternoon |
| `check_landing_axe.js` | all PASS |
| `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 4, `check_css_defaults` 13, `check_upgrade_core.sh` 8 | all PASS |
| `check_docs_links.py` | PASS |
| `rename_module.py --dry-run` | **FAIL**: 1 file with a replacement (`docs/phases/cr-01-one-screen-landing/test-results.md`, rule R3a `dcm_`) and 5 uncovered lines (`docs/01-phase-plan.md:139`, `docs/change-requests.md:77, 98, 99, 100`: the CR-02 text that names the DCM theme and wireframe, written after the last clean dry run of CR-01 T11) |
| Counts compare `p03c` | no difference |

Re-run of the two failed checks only (19:15 to 19:25), after the fixes decided by the project lead:

| Test | Reason for the re-run and fix | Result |
|---|---|---|
| `check_landing_fit.js --selftest` (new) | the comparison rules on made-up numbers: same text strict; other time of day with one line less taken out (29 px); same text but lower heading, old baseline without heading record, other text with the same line count but taller heading, a line difference that is not whole lines, and a taller strip with a taken-out heading all FAIL as they must | 7 of 7 PASS |
| `check_landing_fit.js --check before` | must refuse to overwrite its own baseline (new guard) | refused, exit 2 |
| `check_landing_fit.js --measure before` (baseline refreshed) | the old `before` (CR-01, 14:16, kept as `~/.cache/ptl-test/landing-before-cr01.json`) had no greeting record. New baseline 19:15 records text, height and lines. Against the old file every stacked cell is equal (0 px) except the greeting heading at 360x800: one line of 26 to 27 px less, with the same shift of every later top and the page height; no other difference, so the refresh hides no layout change | written; counts `t01lf` no difference |
| `check_landing_fit.js --check p03c` | the 6 FAIL of the first run (greeting wraps differently in the evening) | 90 PASS, 0 FAIL: 60 fit cells, 18 stacked comparisons (strict, same greeting text), behaviour checks; counts `t01lf2` no difference; 253 s |
| `rename_module.py --dry-run` | CR-02 text names the client DCM (theme preset, its source site, wireframe history) and CR-01 Run C4 names the client prefix `dcm_`; 8 narrow entries (file and phrase, with reason) added to `tools/rename_allowlist.txt`; the CR-01 past run is not edited | 0 files with replacements, 0 renames, 0 uncovered lines; `--selftest` PASSED |

Change to `tools/test/check_landing_fit.js`: the uncommitted change of the other (closed) session (greeting heading recorded, `--baseline <label>`) was reviewed line by line and kept. Added: the number of rendered lines of the heading; the shift is taken out only when text **and** line count differ and the height difference equals whole lines of the baseline (2 px) (`greetingShift`); the comparison moved to `stackedDiff` so that `--selftest` tests the same code; the guard against `--check <baseline>`; usage text.

All parts of suite R now PASS; Run P0 is the baseline of Phase 03c.

## Run P1 - session fixation spike (T02, 2026-12-04)
Tool: `tools/test/probe_session.js` (portal; scenarios back, direct, stale; temporary users `ZZSF_*`; result files `~/.cache/ptl-test/sf-portal-*.json`). Imports with `tools/apex_import.sh 1101 build/apex/ptl-portal` after `render_apex.py`, SQLcl 26.3.2 (`PTL_SQLCL`; the default SQLcl 25.4 has no APEXlang import, two such attempts are logged UNCONFIRMED and changed nothing).

| Id | Build | Result |
|---|---|---|
| SF-01 | unchanged (`ec53db8`) | reproduced in all three scenarios: id unchanged at first and second sign-in, cookie value changes, A's marker collection in B's session, A's old id gives B's page in the same browser, sign-in page in a new browser |
| SF-02 (a) | - | no built-in attribute in APEX 26.1 |
| SF-02 (b1) | logout in Before Header | HTTP 404 on the sign-in page |
| SF-02 (c) | new session at submit | new id, no state of A, but B ends on the sign-in page (second sign-in needed) |
| SF-02 (b2) | delete session and redirect in Before Header | back and direct: new id, marker 0, A's id gives the sign-in page; stale: id unchanged, marker 1 (not covered) |
| SF-02 (b2) + guard | Before Header and submit | back and direct: new id, marker 0, one sign-in; stale: new id, marker 0, sign-in page again; A's id gives the sign-in page in all three |
| Side effects of (b2) + guard | probe build | `check_identity` 4, `check_login` 9, `check_login_error` 9, smoke 56 of 56: PASS |
| Removal | restored from git and re-imported, `zz_sf_probe` dropped | probe again shows the original behaviour (marker 1, id unchanged); 0 `zz` objects, 0 invalid objects, no `ZZ` process on the portal; `check_core --with-snapshots --with-apps` PASS (C-03, C-04, C-07); counts equal after every run and equal to `p03c` |

## Run P2 - session fixation fix (T03, 2026-12-04) - FAILED (2 fix attempts), undone, DEF-03c-01
Outputs kept in `~/.cache/ptl-test/` (`acc-old.out`, `acc-new2.out`, `acc-t03-attempt2.out`). Imports with `install_apex.sh --base 1100 --samples` and SQLcl 26.3.2.

| Run | Build | Result |
|---|---|---|
| check_access, old build | before the fix (`676c767`) | 60 PASS, 40 FAIL: the new session checks FAIL as required (new id 10, no state of the earlier user 10, earlier session deleted 10, old id shows the sign-in page 6, stale form 2); the 2 deep link FAIL were a wrong expectation (deep linking is disabled, APEX default) and the check was corrected to the unchanged behaviour |
| check_access, fix | procedure deletes the session and redirects | 89 PASS, 11 FAIL: the earlier session still existed (the redirect rolled back the deletion) |
| probe and check_access, fix attempt 1 | function + commit in the page process before the redirect | probe: new id, marker 0 and the first user's session deleted in all three scenarios; check_access 96 PASS, 4 FAIL ("earlier session deleted" at the third and later sign-in: Back goes to `login?session=0`, APEX starts a new session before the guard runs) |
| check_access, fix attempt 2 | same build; check changed to "every earlier id shows the sign-in page" plus a control | 94 PASS, 6 FAIL: only the new control check (it runs after the visits to the earlier ids, which replace the browser cookie): a defect of the test order. 6 earlier sessions deleted, 4 left without cookie |
| Undo | `git stash`, re-import of the four applications, T02 package compiled directly (the runner reported nothing pending) | probe shows the original behaviour (id unchanged, marker 1); 0 guard processes, 0 invalid, 0 `zz` objects, 0 `ZZ` users; counts against `p03c`: only `ptl_install_version` 62 to 66 (runner records of the T03 package, insert-only) |

Sign-in on DEV was broken for about 3 minutes during attempt 1 (package changed to a function before the pages were re-imported); restored by the import.

## Run P2b - session fixation fix, redo after DEF-03c-01 (T03, 2026-12-04)
Build: the T03 work restored from the stash, the control check moved before the visits to the earlier ids; package applied by the
fixed runner (`ptl_session_pkg` pending again because its last OK row was the T02 text; 2 rows recorded), then the four
applications imported (`install_apex.sh --base 1100 --samples`, SQLcl 26.3.2): database first, applications second (D-117). Each
test with its own counts snapshot: no difference in any.

| Id | Test | Result |
|---|---|---|
| SF-03 | `check_access.js`: new session id after the sign-in (URL), new cookie, every application and the portal, both orders | PASS (10 switches). Old build (Run P2): the same id checks FAIL 10 of 10 |
| SF-04 | no state of the earlier user (marker collection), APP_USER and PTL_USER_NAME of the new user; outcome follows the new user's roles | PASS. Old build: marker check FAIL 10 of 10 |
| SF-05 | control: the last user's own session still opens the application; every earlier id shows the sign-in page | PASS (control 6, earlier ids 10). Old build: the old id gave the other user's page (FAIL 6 of 6) |
| SF-05 | stale sign-in form (second tab) does not continue the other user's session; that session is ended | PASS 2 of 2. Old build: FAIL 2 of 2 |
| - | earlier sessions after a switch | 6 deleted by the guard, 4 left without cookie (Back to `login?session=0`, D-116) |
| SF-06 | deep link through the sign-in page (FIN, INV): sign-in, then the application's home (deep linking disabled, CR-03) | PASS 2 of 2 |
| SF-06 | first sign-in, matrix of every application x user, Recent pages | PASS (part of the 100) |
| - | `check_access.js` total | **100 PASS, 0 FAIL** (642 s) |
| - | `probe_session.js` (portal, back, direct, stale) | new id at the second sign-in, marker 0 in all three |
| SF-06 | smoke 56, `check_login` 9, `check_login_error` 9, `check_identity` 4 (shared session portal to FIN), `check_meta` 13 | all PASS |
| - | `check_core.sh --with-snapshots --with-apps` | PASS (C-04 unchanged for 1110 and 1112) |
| - | invalid objects, `zz` objects, `ZZ` users, password file | 0, 0, 0, removed |

The old-build evidence is Run P2 (same session-id, state and old-id checks against the build before the fix); the only check
changed since then is the order of the control, which is not one of the checks that must fail.

## Run P3 - D8 measurement (T04, 2026-12-04)
`tools/test/measure_authz.js --label <mode> --revoke`; counts snapshot before each run, no difference after.

| Id | Mode | Result |
|---|---|---|
| D8-01 | once per session | portal home 50 views median 592.81 / p95 602.77 ms; FIN `chart-of-accounts` 50 views median 27.54 / p95 29.67 ms |
| D8-01 | once per page view (probe on `ptl-has-app-access` and `ptl-is-active-user`) | portal home median 595.81 / p95 615.78 ms; FIN median 27.58 / p95 29.74 ms |
| D8-01 | one evaluation in the database (5000 calls, no parallel query) | `has_app_access` 0.042 ms, `is_active_user` 0.010 ms (with the HIGH service and parallel query: 13.33 ms) |
| D8-02 | revocation during a session | once per session: next FIN page **allowed**; once per page view: next FIN page **refused** |
| - | probe removed | four authorization sources restored and imported; dictionary: every scheme "Once per session"; `check_core --with-snapshots --with-apps` PASS (C-04 unchanged); counts equal to `p03c` except `ptl_install_version` (runner rows of T03 and DEF-03c-01) |

First timing run counted 150 / 100 rows: the activity log also holds the CSS application processes each page calls; the tool was
corrected to page renders only (`page_view_type = 'Rendering'` and no request) and both modes were measured with that filter.

## Run P4 - spike AU-S1, switch in session (T05, 2026-12-04 and 2026-12-05)
Probe script in the scratch folder (not kept), temporary users `ZZS1_*`, probe objects `zz_s1_probe`, `zz_s1_log`; counts snapshot before
every run, no difference after any.

| Id | Point | Result |
|---|---|---|
| AU-01 | control: a normal sign-in is done by the current scheme | PASS (no probe log row) |
| AU-01 | the button starts the non-current scheme | PASS with "Redirect to Page in this Application" (page `LOGIN`, request `APEX_AUTHENTICATION=PTL ZZ Switch Probe`): log rows `AUTH CALLED` and `POST_AUTH` for the session. Earlier forms: `f?p=` URL HTTP 404; relative URL `/ords/login` |
| AU-01 | deep link | lands on home, as with the current scheme (deep linking disabled, CR-03) |
| AU-01 | FIN and INV without a second sign-in | PASS 2 of 2 |
| AU-01 | logout ends the session | browser PASS; server FAIL (session row stays, old cookie and id still open the portal) for the probe AND the current scheme: DEF-03c-02 |
| AU-01 | no CSP event | PASS |
| - | probe removed | sources restored, four applications imported; dictionary: only `PTL User Login`; 0 probe buttons, 0 `zz` objects, 0 invalid, 0 `ZZ` users; check_core with snapshots and apps PASS (C-03, C-04) |

Script errors corrected during the spike (not product results): the button selector (APEX gives a generated id; the button name is
in `data-otel-label`), and the log check after the probe package also logged the authentication call (count the `POST_AUTH` row).

## Run P4b - spike AU-S2, settings at runtime and write-only credentials (T06, 2026-12-05)

| Id | Check | Result |
|---|---|---|
| AU-02 | API search: a call that changes authentication scheme attributes | none; found `APEX_APPLICATION_ADMIN.SET_AUTHENTICATION_SCHEME` (changes the current scheme only) |
| AU-02 | substitutions in scheme attributes | not determinable without a provider; T09 |
| AU-02 | secret in `APEX_WORKSPACE_CREDENTIALS` | not present (22 columns read; client id not present either) |
| AU-02 | secret through `GET_CREDENTIAL_DETAILS` | refused, ORA-20987, before and after an allowed URL was set |
| AU-02 | `SET_ALLOWED_URLS` with a wrong secret | accepted (the secret is taken again, not checked) |
| - | probe credential removed | 0 credentials with static id `ZZ%`, 0 credentials in the workspace |

The fake secret was an obviously fake test string; no real secret was used, written or printed.

## Run P4c - spike AU-S3, login name mapped to the portal user (T07, 2026-12-05)
Probe script in the scratch folder (not kept), temporary users `ZZS3_*`, probe objects `zz_s3_probe`, `zz_s3_conf`; counts equal.

| Id | Case | Result |
|---|---|---|
| AU-03 | user name (control) | PASS 8 of 8 (APP_USER and PTL_USER_NAME the user name, 30 tiles, greeting, FIN page, INV, visit written, no error row) |
| AU-03 | e-mail with `apex_custom_auth.set_user` in the post-authentication step | PASS 8 of 8 (same as the control) |
| AU-03 | e-mail, seam only | refused at sign-in (APP_USER and PTL_USER_NAME the e-mail; no error row): the seam does not map e-mails today |
| - | probe removed | four authentication sources restored and imported; post-authentication procedure empty in every application; 0 `zz` objects, 0 invalid, 0 `ZZ` users |
| AU-03 | `check_identity.js` extended (e-mail as login refused cleanly until 03e) | 7 PASS, 0 FAIL; counts equal; check_core with snapshots and apps PASS |

## Run P5 - batched stop T08, answers of the project lead (2026-12-05)
| Item | Answer |
|---|---|
| OIDC provider and Web Credential ready | LATER: BLOCKED for 03c, external part of the spikes moved to 03e (`test-identities-result.md`) |
| Other identities (sections 1, 2, 4, 5, 6) | LATER |
| Browser check of the session fix (T03): new session id, no data of the earlier user, old address shows sign-in, console clean | **DEFERRED** to T23 (the project lead does it together with the final browser check); the automated checks of Run P2b stand until then |
| D8 decision | every page view for `ptl-has-app-access` (D-119 accepted, D-123) |
| AU-S1 to AU-S3 outcomes | accepted: D-120, D-121 with the setup-script fallback F2, D-122 (D-123) |
| DEF-03c-02 (sign-out keeps the server session) | fix in 03c, new task before T22 (placed as T08a, D-124) |

## Run P5b - sign-out ends the server session (T08a, DEF-03c-02, 2026-12-05)
Reproduced first (probe in the scratch folder, not kept): `apex_authentication.logout?p_app_id=..&p_session_id=..` redirects to
`home` and then to `login` with a new cookie value, but the session row stays (APP_USER and PTL_USER_NAME still set) and a fresh
browser with the old cookie and the old id opens the portal. Counts snapshot `p03c08a`.

| Id | Check | Old build | With the fix |
|---|---|---|---|
| SF-OUT | `check_access.js --signout-only` (portal, DEMO-FIN, DEMO-INV: Sign Out link, sign-in page shown, session row gone, old cookie and old id show the sign-in page in each of the three applications) | **6 FAIL** (session row left 3, portal opened with the old cookie 3), 15 PASS | **all PASS** (21 checks) |
| R | `check_access.js` full | - | 118 PASS (100 before, + part 5) |
| R | smoke suite S (sign-out check now also checks the server) | - | 56 PASS |
| R | `check_login` / `check_login_error` / `check_identity` / `check_meta` | - | 9 / 9 / 7 / 13 PASS |
| R | `check_core.sh --with-snapshots --with-apps` | - | PASS (C-02, C-03, C-04, C-07 ...) |
| - | counts compare `p03c08a` | - | equal except `ptl_install_version` +2 (runner rows of `ptl_session_pkg.pks/.pkb`) |
| - | 0 `ZZ` users, 0 `zz` objects, 0 invalid objects, 0 sessions of `ZZ` users | - | PASS |

Deployment order D-117: `upgrade_core.py` (2 scripts, client data unchanged), then `install_apex.sh --base 1100 --samples`
(validated first). Run time of the batch: 24 minutes (check_access 12, smoke 3.2).

## Run P6 - external spike part, D8 applied, starter shape (T09, 2026-12-05)
| Id | Check | Result |
|---|---|---|
| AU-01 / AU-02 / AU-03 external part (OIDC scheme, setting used at next sign-in, real e-mail identity) | **BLOCKED** (identities LATER, D-123); moved to Phase 03e; T05 to T07 results stand |
| D8 | dictionary after import: `PTL Has Application Access` "Once per page view" in PTL-MASTER, DEMO-FIN, DEMO-INV; `PTL Is Active User`, `PTL Is ERP Administrator` "Once per session" | PASS |
| D8 | revocation (`measure_authz.js --label t09-per-view --revoke`): before allowed, next FIN page after the revocation refused; FIN page median 29.2 ms, portal home 595.5 ms (T04: 27.6 / 595.8) | PASS |
| R | `check_access.js` / `check_login.js` / `check_identity.js` | 118 / 9 / 7 PASS |
| - | counts compare `p03c09` | no difference |
| - | 0 `ZZ` users, 0 `zz` objects, 0 invalid | PASS |

## Run P7 - starter design and spikes ST-S1 to ST-S3 (T10, 2026-12-05)
| Id | Check | Result |
|---|---|---|
| ST-S1 | rewrite of a DEMO-FIN copy with planted core drift and client changes: client fingerprint (24 items) unchanged; core files and blocks equal the starter; client values kept; css drift repaired; second rewrite empty | PASS (9 checks) |
| ST-S1 | rewritten copy validated and imported as 1110; smoke suite S | 56 PASS (CSP now sent by DEMO-FIN, no CSP event) |
| ST-S1 | C-04 compare after the import | only `demo-fin/application.apx`, `demo-fin/pages/p09999-login.apx` (core-owned); after DEMO-FIN was imported again from the repository: PASS, 84 files unchanged |
| ST-S2 | probe starter validated and imported as 1103 `PTL-STARTER` | PASS: applications 1100, 1101, 1103, 1110, 1112 (no stray); scheme, authorization and 3 items subscribed to 1100, 0 need refresh; no `ptl_app` row; title "PTL Starter - Log In", CSP header sent |
| ST-S3 | old versioned static file and stale core file replaced, client file kept | PASS (4 checks) |
| - | parser round trip on the four applications: `application.apx` byte-exact; 48 shared-component files byte-exact except the blank lines inside `static-files.apx` (normalised) | PASS |
| - | `check_core.sh` | PASS (C-08 SKIPPED, D-127) |
| - | counts compare `p03c10` | every table equal; APEX applications 4 -> 5 (the starter at 1103, kept for T11) |
| - | 0 `ZZ` users, 0 `zz` objects, 0 invalid; probe folders under `build/apex` removed | PASS |

## Run P8 - PTL-STARTER built (T11, 2026-12-05)
| Id | Check | Result |
|---|---|---|
| ST-01 | `install_apex.sh --base 2100 --samples --validate-only` (render for another base) | 5 applications valid (starter 2103) |
| ST-01 | `install_apex.sh --base 1100 --samples` | master, starter 1103, DEMO-FIN, DEMO-INV, portal imported |
| ST-02 | `check_starter.js`: dictionary (subscribed, 0 refresh, version 1.0.0, no `ptl_app` row, no stray application); sign-in page CSP header without `unsafe-inline`, title, server HTML without inline code, axe 0; 4 sample users refused; no CSP event or page error | 23 PASS. First run: 1 FAIL of the test itself (it read the live DOM, where Universal Theme adds style attributes); fix attempt 1: server HTML as in the smoke suite |
| - | `check_core.sh` (C-09 clean: no client name in the starter) | PASS (C-08 SKIPPED, D-127) |
| - | counts compare `p03c11` | no difference; 0 `ZZ` users |

## Run P9 - new_app.py (T12, 2026-12-05)
| Id | Check | Result |
|---|---|---|
| NA-01 | `core/tools/test/test_new_app.py`: copy made and validated; alias, name, APP_NAME, APP_CODE set; new salt; `ptl-app.json`; version; no manifest in the copy; core files equal the starter; a sync of a fresh copy changes nothing; two copies have different salts; refused: id outside the list, core id, alias of a repository folder, id used in the dictionary, `PTL-` alias, `--register` without icon and colour, non-empty output folder (each writes nothing); starter source unchanged; temporary folders removed | 25 PASS. First run: 1 FAIL "a sync of the fresh copy changes nothing" (the starter's `static-files.apx` had a double blank line that the rewrite normalises); fix attempt 1: the starter file stored normalised, starter re-imported |
| - | `check_core.sh` | first run C-09 FAIL (application id literals in `new_app.py` and its test); fixed by taking the default base from `render_apex.py` and computing the test ids; then PASS (C-08 SKIPPED) |
| - | rows | no row written (no import, no `--register`) |

## Run P10 - sync_apps.py and C-04 (T13, 2026-12-05)
| Id | Check | Result |
|---|---|---|
| SA-01 | `core/tools/test/test_sync_apps.py`: fresh copy in step; planted drift (old css version, changed security header, changed Page 0, old static file) reported with exit 1 and no client path; `--check` changes nothing; `--apply` repairs all four; edited client page, client page added by hand and client navigation-menu entry unchanged (hash, fingerprint); `--check` afterwards exit 0; `--c04-globs`; the starter refused as a client application; starter source unchanged | 19 PASS |
| C4-01 | C-04 on exports: snapshot `p03c13`; copies of DEMO-FIN and DEMO-INV synced with `--apply --import` (3 core paths each: `application.apx`, `pages/p09999-login.apx`, `static-files.apx`) | strict compare: 4 files differ, all core-owned (`application.apx`, `p09999-login.apx` of each); with the globs of `--c04-globs`: PASS (84 files) |
| C4-01 | DEMO-FIN and DEMO-INV imported again from the repository | C-04 strict PASS (84 files unchanged) |
| - | `check_core.sh`; counts compare `p03c13` | PASS (C-08 SKIPPED); no difference |

## Run P11 - DEMO-FIN and DEMO-INV rebuilt as copies of the starter, suite R (T14, 2026-12-05)
Rebuild: old folders moved aside; `new_app.py` with the same id, alias, name and `APP_CODE` (new salt, `ptl-app.json`); the demos'
own home pages copied back; `generate_placeholder_pages.py` (FIN 15, INV 11 pages): the generated pages and the build option
are byte-identical to the old ones. Differences to the old sources: `application.apx` (the `security` block, the new salt,
`PTL_STARTER_VERSION`), `pages/p09999-login.apx` (title `&APP_NAME. - Log In`, rendered as before), `static-files.apx` (blank
line), new `ptl-app.json`. Imported with `install_apex.sh --base 1100 --samples`.

| Test | Result |
|---|---|
| `sync_apps.py --check` (with the dictionary) | exit 0: DEMO-FIN and DEMO-INV in step with starter 1.0.0, no subscription needs refresh |
| C-04 compare `p03c14` | strict: 4 files differ, exactly the expected starter additions: `demo-fin/application.apx`, `demo-fin/pages/p09999-login.apx`, `demo-inv/application.apx`, `demo-inv/pages/p09999-login.apx`; with the globs of `--c04-globs`: PASS (84 files) |
| Database scripts `phase_01` 24, `phase_02_db` 48, `phase_03_db` 26, `phase_03b_core` 26 | 122 PASS and **2 FAIL** in the first run (IV-01, IV-03: tests not updated to D-117, DEF-03c-03); after the fix 124 PASS |
| `check_core.sh --with-snapshots --with-apps` | PASS (C-01 to C-07, C-09, runner nothing pending, self-test); C-08 SKIPPED (Phase 05, D-127) |
| Smoke suite S | 56 PASS (the demos now send CSP; no CSP event) |
| `check_access.js` | 118 PASS (access matrix unchanged, switch, sign-out) |
| `check_starter.js` | 23 PASS |
| `check_landing_fit.js --check p03c14` / `check_landing_axe.js` | 90 PASS / 10 PASS (axe took 125 s, not 51 minutes as in Run P0) |
| `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 7, `check_css_defaults` 13, `check_upgrade_core.sh` 14 | all PASS |
| `test_new_app.py` 25, `test_sync_apps.py` 19 | all PASS |
| `check_docs_links.py`; `rename_module.py --dry-run` | PASS; 0 / 0 / 0 |
| counts compare `p03c14` | no difference (`ptl_app` rows unchanged) |
| counts compare `p03c` (phase start) | `ptl_install_version` 62 -> 78 (runner rows of DEF-03c-01 and T08a), APEX applications 4 -> 5 (the starter); every client table equal |

Run time of suite R: about 49 minutes (14:00 to 14:48).

## Run P18 - full regression before the review (T22, 2026-12-05)
From a clean state (commit `0418db3` plus the T22 documents), 15:01 to 16:05.

| Test | Result |
|---|---|
| Database scripts `phase_01` 24, `phase_02_db` 48, `phase_03_db` 26, `phase_03b_core` 26 | 124 PASS, 0 FAIL |
| `check_core.sh --with-snapshots --with-apps` | PASS: C-01, C-02, C-03, C-04, C-05, C-06, C-07, C-09, manifest, self-test, runner nothing pending (62 scripts, version 1.0.2); C-08 SKIPPED (Phase 05, D-127) |
| `upgrade_proof.sh` (upgrade scripts 0002 and 0003 were added in this phase) | 16 PASS: C-07 with the declared row, C-03, C-06 refuses the planted bad upgrade, cleanup equals the start |
| Smoke suite S | 56 PASS |
| `check_access.js` | 118 PASS (matrix, switch after Back, stale form, every earlier id, deep link, sign-out) |
| `check_starter.js` | 23 PASS |
| `check_landing_fit.js --check p03c22` / `check_landing_axe.js` | 90 PASS / 10 PASS |
| `check_lighthouse.js` | 13 PASS: sign-in and landing, desktop and mobile: Accessibility 100, Best Practices 100, SEO 63 with only `is-crawlable` failing (D-058) |
| `check_meta` 13, `check_login` 9, `check_login_error` 9, `check_identity` 7, `check_css_defaults` 13, `check_upgrade_core.sh` 14 | all PASS |
| `test_new_app.py` 25, `test_sync_apps.py` 19 | all PASS |
| `check_docs_links.py`; `rename_module.py --dry-run` | PASS; 0 files, 0 renames, 0 uncovered lines |
| counts compare `p03c` (phase start), before and after the proof | only the expected differences: `ptl_install_version` 62 -> 78 (runner rows of DEF-03c-01 and T08a), APEX applications 4 -> 5 (PTL-STARTER); every client table equal |
| `git grep` for secrets (password, secret, private key, client secret, test password pattern); wallet, `.env`, key files | 1 hit reviewed: a test description in `docs/phases/phase-03/test-results.md` (not a secret); no such file tracked |
| 0 invalid objects, 0 `ZZ` users, 0 `zz` or probe objects; applications 1100, 1101, 1103, 1110, 1112 only | PASS |
