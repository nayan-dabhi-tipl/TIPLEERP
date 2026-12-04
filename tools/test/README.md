# tools/test - regression tooling

| File | Purpose |
|---|---|
| `counts.sh` | Row-count rule (D-102). `bash tools/test/counts.sh snapshot <label>` stores rows and a data hash per `ptl_`/`ptl_` table, object counts by type, invalid objects and the APEX application count in `~/.cache/ptl-test/<label>.counts` (mode 600). `compare <label>` prints every difference and exits 1 on any. Read-only (uses `tools/backup/baseline_counts.sql`). |
| `run_smoke.js` | Suite S, headless Chrome. `--selfcheck` starts Chrome and axe-core without any database or portal access. Without it: creates temporary users, signs in as each, checks tiles, greeting, Quick access, hover, FIN and INV menu pages, CSP events, server HTML rules, axe-core, region heights, sign out; removes the users (also after a failure). Writes `~/.cache/ptl-test/smoke-result.json`; exit 1 on any FAIL. |
| `lib/db.js` | Runs SQL through SQLcl (saved connection `TIPLERP`, override `PTL_CONNECTION`, `PTL_SQLCL`). SQL goes on stdin, output is never logged. Detects the object prefix (`dcm` or `ptl`) so the tools survive the rename. |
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
Region heights are compared with the measured values of the landing page at 1366 px wide with no history (58 / 100 / 203 / 301 / 460, tolerance 4 px). Never print or store a password.
