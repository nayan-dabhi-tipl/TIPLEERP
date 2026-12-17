# Phase 03c - Test plan

Test ids by area. Results are written per run in `test-results.md` (runs P0 to P19). A transient network error is repeated once and recorded, never counted as a pass.

| Id | Area (task) | Type | Steps | Expected result |
|---|---|---|---|---|
| R-01 | Regression suite R (T01, T14, T22) | auto | database scripts, `check_core.sh --with-snapshots --with-apps`, smoke, `check_access`, landing fit and axe, meta, login, identity, css defaults, upgrade 8, docs links, rename dry run, counts compare | all PASS, counts equal |
| SF-01 | Session fixation reproduced (T02) | auto | sign in A, Back, sign in B, record session id, cookie, items | result recorded per item |
| SF-02 | Option chosen proven on DEV (T02) | auto | try each option as a probe | at least one gives a new session id with no state of A, or a recorded mitigation |
| SF-03 | New session id at second sign-in (T03) | auto | `check_access.js`, every app, both orders | id differs; FAILS on the old build, PASSES on the fix |
| SF-04 | No state of the earlier user (T03) | auto | `PTL_USER_NAME`, items, page item, history, authorization | all belong to the new user |
| SF-05 | Old session id shows sign-in (T03) | auto | open the old URL | sign-in page, nothing of the earlier user |
| SF-06 | First sign-in, deep link, logout, session sharing unchanged (T03) | auto | smoke, `check_login`, `check_login_error`, `check_identity`, `check_meta` | PASS |
| D8-01 | Cost per page view, per session vs every view (T04) | auto | 50 views each, median and p95 | numbers recorded |
| D8-02 | Revocation behaviour (T04) | auto | revoke a role during a session | per session: open until next sign-in; every view: refused at the next page |
| AU-01 | AU-S1 switch in session (T05, T09) | auto | probe scheme and button | all points PASS or fallback decided |
| AU-02 | AU-S2 settings at runtime, write-only credential (T06, T09) | auto | API search, credential probe | result and fallback recorded |
| AU-03 | AU-S3 login name to portal user (T07, T09) | auto | e-mail login | user sees exactly the matched user's data |
| ST-01 | ST-S1 rewrite only core-owned parts (T10) | auto | rewrite a copy, hash a client page | client page unchanged |
| ST-02 | ST-S2 copy imports without stray application (T10) | auto | import a copy | allowed ids only, subscriptions to master |
| ST-03 | ST-S3 static files refreshed from dist (T10) | auto | refresh a copy | files equal dist |
| ST-04 | PTL-STARTER built (T11) | auto | validate, import, dictionary, `ptl_app` | 0 stale subscriptions, no row, axe 0, CSP clean |
| NA-01 | `new_app.py` (T12) | auto | tool tests in a temporary folder | id, alias, name, `APP_CODE`, salt set; refusals; starter unchanged |
| SA-01 | `sync_apps.py` (T13) | auto | planted drift, client page edit | drift repaired in core-owned parts only; C-04 differences only manifest paths |
| SA-02 | DEMO apps as copies (T14) | auto | rebuild, import, suite R | access matrix unchanged, `sync_apps --check` exit 0 |
| FS-01 | `ptl_feature` seed and package (T15) | auto | defaults, unknown code, cache | `NOTIFICATIONS` off, all others on; `THEME_SWITCHER` on |
| HK-01 | Hook tables and constraints (T16) | auto | constraint tests | `DENY_ON_ERROR` only for `POST_AUTH`; unique keys |
| HK-02 | `ptl_hook_pkg` safe call (T17) | auto | probe hook package | allow-list, `ptl_` refused, fail open, auto-disable, rollback |
| HK-03 | Hook points wired (T18) | auto | probe hook per point | a hook only hides; invalid output ignored |
| C8-01 | Check C-08 (T19) | auto | planted rows | FAIL on each, PASS clean, no SKIPPED line |
| FS-02 | Switches enforced (T20) | auto | `check_features.js` per switch | no trace of the region, endpoint refuses, axe 0, no page scroll |
| UP-01 | Upgrade proof for new scripts (T15, T16, T22) | auto | `upgrade_proof.sh` | PASS, only declared rows added |
| DOC-01 | Documents (T21) | auto | links check, rename dry run | PASS, 0 |
| BR-01 | Browser check (T08, T23) | manual | steps of the STOP-USER tasks | results returned |
