# tools/test - regression tooling

| File | Purpose |
|---|---|
| `counts.sh` | Row-count rule (D-102). `bash tools/test/counts.sh snapshot <label>` stores rows and a data hash per `ptl_`/`ptl_` table, object counts by type, invalid objects and the APEX application count in `~/.cache/ptl-test/<label>.counts` (mode 600). `compare <label>` prints every difference and exits 1 on any. Read-only (uses `tools/backup/baseline_counts.sql`). |
| `run_smoke.js` | Suite S, headless Chrome. `--selfcheck` starts Chrome and axe-core without any database or portal access. Without it: creates temporary users, signs in as each, checks tiles, greeting, Quick access, hover, FIN and INV menu pages, CSP events, server HTML rules, axe-core, region heights, sign out; removes the users (also after a failure). Writes `~/.cache/ptl-test/smoke-result.json`; exit 1 on any FAIL. |
| `check_landing_fit.js` | CR-01. `--measure <label>` writes the layout numbers of the landing page (9 fit-mode windows incl. real laptop sizes, 1024x768, widths 360 / 400 / 768; 3 temporary users, with and without history) to `~/.cache/ptl-test/landing-<label>.json`; `--check <label>` measures, compares the stacked layout with the baseline `before` and applies the fit-mode rules and the behaviour checks (keyboard, zoom, panel switch, live refresh). Add `--only-behaviour` for a quick run. Phase 03c T01 (D-114): `--baseline <label>` compares with another baseline (default `before`; a check never overwrites its own baseline); the greeting heading (text, height, lines) is recorded and its height is taken out only when text and line count differ by whole lines, so the result does not depend on the time of day; `--selftest` checks these rules without browser or database. |
| `check_landing_axe.js` | CR-01. axe-core, console and CSP on the landing page in the fit-mode states (scrolled, focused scroll areas, 1280x600, 1920x1080, 200% zoom, phone). |
| `check_access.js` | Phase 03b. Every imported application x every sample user against `ptl_role_app`, user switching in one browser, Recent pages. Phase 03c T03 (D-115, D-116): after Back and a sign-in as another user (every business application and the portal, both orders) a new session id and cookie, the new user's APP_USER and PTL_USER_NAME, none of the earlier user's state; a control that the last session is valid, then every earlier id shows the sign-in page; a stale sign-in form does not continue the other user's session; a deep link through the sign-in page lands on the application's home (deep linking disabled, CR-03). |
| `measure_authz.js` | Phase 03c T04 (doubt D8). Server time of 50 page renders each of the portal home and a FIN page for one session (median, p95 from `apex_workspace_activity_log`), and with `--revoke` what the next FIN page does after a temporary user's roles are removed during the session. `--label <mode>` names the result file `~/.cache/ptl-test/authz-<label>.json`. Temporary users `ZZD8_*`. |
| `probe_session.js` | Phase 03c T02 (D-115). Records what happens to the APEX session at a second sign-in in one browser (scenarios back, direct, stale): session id, a short hash of the session cookie, and inside the database (`apex_session.attach`) `APP_USER`, `PTL_USER_NAME` and a marker collection planted in the first user's session; then the first user's old id in the same and a new browser. `--app <alias>` (default the portal), `--json <file>`. A probe: it records and always exits 0; the pass rules are in `check_access.js` (T03). |
| `check_lighthouse.js` | Phase 03b T45. Lighthouse on the sign-in and landing page, desktop and mobile. |
| `lib/db.js` | Runs SQL through SQLcl (saved connection `TIPLERP`, override `PTL_CONNECTION`, `PTL_SQLCL`). SQL goes on stdin, output is never logged. Detects the object prefix (`dcm` or `ptl`) so the tools survive the rename. |
| `lib/session.js` | Phase 03c T03. Session facts for the session tests: session id (pInstance or URL), session cookie (name and a short hash, never the value), and through `apex_session.attach` APP_USER, PTL_USER_NAME and a marker collection planted in an earlier user's session; whether a session id still exists. No application id in a test (looked up by alias). |
| `lib/users.js` | Temporary users `ZZ<run>_<RAHUL|PRIYA|AMIT|DCM_ADMIN>`: profile and roles copied, one random password written only to `~/.cache/ptl-test/pw` (folder 700, file 600), removed with `shred -u` at the end. |

## Setup
- `cd tools/test && npm install` (puppeteer-core and axe-core only; `node_modules` is git-ignored). Chrome: `/usr/bin/google-chrome` (override `PTL_CHROME`).
- Base URL of the portal, once: `bash tools/test_scratch.sh file base_url` and put `https://<host>/ords/r/<workspace>/` in it (or set `PTL_BASE_URL`). It is not stored in the repository.

## Run
```
bash tools/test/counts.sh snapshot before
node tools/test/run_smoke.js
bash tools/test/counts.sh compare before
```
Region heights are compared with the measured values of the landing page in the fit-mode layout of CR-01 at 1366x768 with no history (58 / 56 / 126 / 508 / 508, tolerance 4 px; before CR-01: 58 / 100 / 203 / 301 / 460), and the page must not scroll. Never print or store a password.
