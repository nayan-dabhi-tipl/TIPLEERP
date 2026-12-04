# Phase 03b - Task list (the continuous runner reads this file)

| Item | Value |
|---|---|
| Phase | 03b Productization foundation (plan: `README.md` of this folder; decisions D-071 to D-103) |
| Work branch | `phase-03b` (created in T01); `main` stays at the closed Phase 03 until the project lead merges at the end (T47) |
| Commits | one local commit per task, message `phase-03b Txx: <title>`, never pushed (the project lead pushes) |
| Status values | PENDING, DONE, FAILED, SKIPPED |
| Types | **AUTO** = Claude Code does it and continues; **STOP-USER** = needs the project lead (only T08 and T47) |
| Commands | `/next-step` (does the next task and continues), `/phase-status` (counts, next task, open defects), `python3 tools/phase_tasks.py status|next|show|dry-run` |
| Failures | a failing test gets up to 2 fix attempts; then the task's Undo is run, the task is FAILED, a defect is written to `defects.md`, and the runner stops |

## Rules every task obeys
1. **Prefixes:** only objects starting with `dcm_` or `ptl_` (and `zz`/`dcm_zz`/`ptl_zz` test objects) are created, changed or dropped. The SQLcl tool table `DBTOOLS$MCP_LOG` and everything else is never touched.
2. **Import only with `tools/apex_import.sh <id> <folder>`** (allowed ids in `tools/apex_allowed_ids.txt`); never a raw `apex import`.
3. **Row-count rule (D-102):** before any test that adds or removes rows, record the row counts of the affected tables (`bash tools/test/counts.sh snapshot <label>`, available from T10; before that take them by hand); after the cleanup compare (`compare <label>`); any difference is a FAIL.
4. **Test users** are temporary `ZZ...` users with one random password in `~/.cache/ptl-test/` (folder mode 700, file mode 600, both created only with `bash tools/test_scratch.sh dir|file <name>`, outside the repository; `shred -u` is allowed only there); passwords of real users are never used; no password, secret or connection string in a file, a commit or the chat; temporary data is removed also after a failure.
5. **No push**, no change outside the repository except `~/dcm-backups/`, `~/.cache/ptl-test/` and `~/projects/`.
6. Docs are updated in the same task (work log entry per task with files and results; decisions in `docs/decision-log.md` when a design choice is made).

## Regression suite R (used in T11, T19, T21, T46)
Database scripts (`phase_01_tests.sql` 24, `phase_02_db_tests.sql` 48, `phase_03_db_tests.sql` 26 plus the tests added in this phase) + smoke suite S (`tools/test/run_smoke.js`: sign-in of four user types, tile counts, panel switch, menu links in two applications, sign-out, console and CSP clean, no inline code in the HTML, axe 0, layout metrics) + checks C-01 to C-09 once they exist + `grep` for old names + dictionary check of subscriptions + counts compare with `baseline.md`.

## Backup convention
`~/dcm-backups/<yyyymmdd-hhmmss>/` (mode 700, outside OneDrive and the repository): `ddl/`, `data/`, `apex/<id>/`, `repo.bundle`, `MANIFEST.sha256`, `RESTORE.md`; `~/dcm-backups/LATEST` names the newest. It holds password hashes: never copy it to a shared place or into git.

## Rollback
**R1 - go back in git.** `main` is untouched until T47. To abandon the phase: `git switch main`. To return to the safe point on the branch: `git switch -c phase-03b-retry before-productization` (tag `before-productization`; `after-rename` after T21). A single task: `git revert <task commit>` or the task's own Undo line. `git reset --hard` on `main` is blocked unless HEAD has a tag.

**R2 - restore the database from the backup** (use only if objects or data were lost; every restore command is in `~/dcm-backups/<timestamp>/RESTORE.md`, written in T07):
1. `cd ~/dcm-backups/$(cat ~/dcm-backups/LATEST)`; verify `sha256sum -c MANIFEST.sha256`.
2. Drop what is partly there: `@tools/dev/drop_prefix.sql <prefix>` for the prefix being restored (`dcm` or `ptl`).
3. Objects: `@ddl/00_run_all.sql`; then data: `@data/99_load_all.sql` (foreign-key order, ends with commit); recompile (`exec dbms_utility.compile_schema(user, false)`), expect 0 invalid.
4. Applications: use the repository sources of the tag (`git switch --detach before-productization`, or `git show before-productization:apex/dcm-master` exported into `build/apex/`) and `tools/apex_import.sh <id> <folder>` in the order 1100, 1110, 1112, 1101; or the exports in `apex/<id>/` copied to `build/apex/<name>/` (the script accepts that folder).
5. Check with the baseline: `docs/phases/phase-03b-productization/baseline.md` counts, database scripts, smoke suite.

**R3 - before T20 nothing is lost:** the `dcm_` objects and data are intact until T20; to abandon, `@tools/dev/drop_prefix.sql ptl` removes the `ptl_` objects and the old applications are re-imported from the tag.

## Tasks

### T01 - Create the working branch and commit the planning and runner setup
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A clean, committed starting point on a work branch; `main` stays at the closed Phase 03 state.
- **Touches:** git branch `phase-03b`; all planning documents, `.claude/`, `tools/` setup files.
- **Do:**
  1. `git switch -c phase-03b` (from main).
  2. `git add -A` then check with `git status --short` that no secret, wallet, `.env` or log file is staged.
  3. `git commit -m "phase-03b T01: planning documents and continuous runner setup"` with the attribution line required by the session.
- **Test / pass rule:** `git branch --show-current` = `phase-03b`; `git status --short` prints nothing; `python3 tools/phase_tasks.py status` runs.
- **Undo:** `git switch main && git branch -D phase-03b` (the commit stays in the reflog).
- **Docs:** work log entry.

### T02 - Safety tag before-productization
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A named safe point to return to.
- **Touches:** git tag `before-productization` on the T01 commit.
- **Do:**
  1. `git tag before-productization`.
- **Test / pass rule:** `git tag -l before-productization` prints it; `git rev-parse before-productization` equals `git rev-parse HEAD` (before the T02 commit).
- **Undo:** `git tag -d before-productization`.
- **Docs:** work log; the Rollback section below names this tag.

### T03 - Record the baseline: object inventory, row counts, existing database tests
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Numbers to compare with at the end (the proof that nothing was lost).
- **Touches:** `tools/backup/baseline_counts.sql` (new), `docs/phases/phase-03b-productization/baseline.md` (new).
- **Do:**
  1. Write `tools/backup/baseline_counts.sql`: row count of every `dcm_` table, object count by type (`user_objects`), invalid object count, `apex_applications` count of the workspace, sample hash per table with `ora_hash` over all scalar columns.
  2. Run it: `$HOME/oracle/dbhome/bin/sql -S -name TIPLERP @tools/backup/baseline_counts.sql` and keep the output.
  3. Run the three existing test scripts (`database/tests/phase_01_tests.sql`, `phase_02_db_tests.sql`, `phase_03_db_tests.sql`) through SQLcl, taking the counts before and after.
  4. Write `baseline.md` with all numbers.
- **Test / pass rule:** Counts before and after the three scripts are identical; PASS totals 24 + 48 + 26 (the script holds 26 checks; "30" in the first plan was a miscount, see baseline.md); 0 invalid objects.
- **Undo:** Delete the two new files (`git restore` / `rm`).
- **Docs:** baseline.md, work log.

### T04 - Backup: DDL of every database object
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A complete DDL copy of all `dcm_` objects, outside the repository.
- **Touches:** `tools/backup/backup_ddl.sql`, `tools/backup/backup_all.sh` (new); output `~/dcm-backups/<timestamp>/ddl/`.
- **Do:**
  1. `mkdir -p ~/dcm-backups && chmod 700 ~/dcm-backups`; make `~/dcm-backups/<yyyymmdd-hhmmss>/` (mode 700) and write its name to `~/dcm-backups/LATEST`.
  2. Write the DDL with `dbms_metadata.get_ddl` (tables with constraints, indexes, triggers, sequences, views, package specs and bodies) one file per object, named `NN_<type>_<name>.sql`, plus `00_run_all.sql` that runs them in dependency order (tables parents first, then constraints, views, packages).
  3. Make `tools/backup/backup_all.sh` call the DDL, data (T05), APEX (T06) and extras (T07) steps so a later backup is one command (parameter: object name prefix, default `dcm`).
- **Test / pass rule:** The number of DDL files equals the number of objects of the prefix (from `user_objects`, indexes of constraints excluded) and every file is non-empty; `00_run_all.sql` lists every file once.
- **Undo:** `rm -r ~/dcm-backups/<timestamp>` (allowed by the guard).
- **Docs:** work log (backup path, no secrets).

### T05 - Backup: data of every dcm_ table
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A loadable copy of all rows, including password hashes (so the folder is private).
- **Touches:** `~/dcm-backups/<timestamp>/data/`.
- **Do:**
  1. For each `dcm_` table spool an INSERT script with `set sqlformat insert` (explicit column lists, ids kept), file `<table>.sql`; write `row_counts.csv` (table, rows).
  2. Write `99_load_all.sql` loading the files in foreign-key order (parents first) and ending with a commit.
  3. Check BLOB columns: `dcm_brand_asset.content` must be null today; if it is not, also write the file to `data/blobs/` and record its checksum.
- **Test / pass rule:** For each table: number of `insert` statements in the file equals the table row count (`row_counts.csv`).
- **Undo:** `rm -r ~/dcm-backups/<timestamp>/data`.
- **Docs:** work log.

### T06 - Backup: APEX export of all four applications
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The applications as they are in the database, in case the repository sources and the database differ.
- **Touches:** `~/dcm-backups/<timestamp>/apex/<id>/`.
- **Do:**
  1. For ids 1100, 1101, 1110, 1112: `$HOME/oracle/dbhome/bin/sql -S -name TIPLERP` with `apex export -applicationid <id> -dir ~/dcm-backups/<timestamp>/apex/<id> -exptype APEXLANG` (an export does not change the database).
  2. Compare each export with the repository source `apex/<folder>` (`diff -rq`) and list differences in the work log (information, the repository stays the source).
- **Test / pass rule:** Four export folders, each with `application.apx` whose alias is DCM-MASTER, DCM-PORTAL, DCM-FIN, DCM-INV.
- **Undo:** `rm -r ~/dcm-backups/<timestamp>/apex`.
- **Docs:** work log (differences if any).

### T07 - Backup: repository bundle, checksums, restore rehearsal
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A verified backup and proof that the data file can be loaded.
- **Touches:** `~/dcm-backups/<timestamp>/repo.bundle`, `MANIFEST.sha256`, `RESTORE.md`; temporary table `dcm_zz_restore_test` (dropped again).
- **Do:**
  1. `git bundle create ~/dcm-backups/<timestamp>/repo.bundle --all`; `sha256sum` of every backup file into `MANIFEST.sha256`; `chmod -R go-rwx` on the folder.
  2. Write `RESTORE.md` with the exact restore commands (see Rollback section R2).
  3. Rehearsal: `create table dcm_zz_restore_test as select * from dcm_config_param where 1=0;` load the `dcm_config_param.sql` insert file into it (replace the table name with `sed` in a temporary copy), compare the count with `row_counts.csv`, then `drop table dcm_zz_restore_test purge;`.
  4. Apply the row-count rule to all `dcm_` tables around the rehearsal. Row-count rule: `bash tools/test/counts.sh snapshot <label>` before and `compare <label>` after cleanup must show no difference (until T10 exists, take the numbers by hand with the query of `tools/backup/baseline_counts.sql` and write them in the work log).
- **Test / pass rule:** `sha256sum -c MANIFEST.sha256` OK; rehearsal count equals; `dcm_zz_restore_test` no longer exists; counts of all `dcm_` tables unchanged.
- **Undo:** Drop `dcm_zz_restore_test` if it exists; remove the backup folder.
- **Docs:** work log; `docs/phases/phase-03b-productization/README.md` safety steps ticked.

### T08 - Move the repository out of OneDrive (the project lead)
- **Type:** STOP-USER
- **Status:** DONE
- **Goal:** The repository lives in `~/projects/ptl-erp-portal` (no space, no OneDrive sync) before the mass rename (D-101).
- **Touches:** A new clone; nothing in the old folder is changed.
- **Do:**
  - **Print these instructions to the project lead and STOP.** Steps (copy and paste in a terminal):
  - 1. In the old folder: `cd "/home/nayan-dabhi/OneDrive/Office Work/DCM/DCM_ERP"` then `git status --short` (must print nothing), `git branch --show-current` (must print `phase-03b`), `git tag -l before-productization` (must print the tag).
  - 2. `mkdir -p ~/projects && git clone "/home/nayan-dabhi/OneDrive/Office Work/DCM/DCM_ERP" ~/projects/ptl-erp-portal`
  - 3. `cd ~/projects/ptl-erp-portal && git remote set-url origin https://github.com/nayan-dabhi-tipl/TIPLEERP.git && git switch phase-03b && git log --oneline -3 && git remote -v`
  - 4. In VS Code: File > Open Folder > `~/projects/ptl-erp-portal`. Close the window of the old folder. Open a **new** Claude Code conversation in the new window (the old conversation belongs to the old path).
  - 5. Optional: rename the old folder to `DCM_ERP.archived-do-not-use` (it is not used any more; it still holds the Phase 03 files and the backup bundle source).
  - 6. In the new conversation type `/next-step`.
  - Result template to fill in (paste it back if the new conversation asks): `pwd=` ; `branch=` ; `remote=` ; `git status clean (Y/N)=` ; `VS Code opened in new folder (Y/N)=` ; `notes=`
- **Test / pass rule:** Checked by T09.
- **Undo:** Nothing to undo (the old folder is untouched).
- **Docs:** work log by T09.

### T09 - Verify the new location and the tools
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Everything the runner needs works from `~/projects/ptl-erp-portal`.
- **Touches:** No file changes except the work log and CLAUDE.md note.
- **Do:**
  1. `pwd` must not contain `OneDrive` or a space; `git branch --show-current` = `phase-03b`; `git remote -v` shows the GitHub URL; `git tag -l before-productization`; `git status --short` clean.
  2. `python3 tools/phase_tasks.py status`; `tools/apex_import.sh 1100 apex/dcm-master --dry-run`; `echo '{"tool_name":"Bash","tool_input":{"command":"git push"}}' | python3 tools/hooks/guard.py` must exit 2.
  3. `mcp__sqlcl__connect` TIPLERP and `select user from dual` = `WKSP_TIPLERP`; `node --version`; `python3 --version`.
  4. Add the new path to the work log and set the working location sentence in CLAUDE.md section 10.
- **Test / pass rule:** All checks print the expected result.
- **Undo:** `git restore` the two doc files.
- **Docs:** work log, CLAUDE.md section 10.

### T10 - Regression tooling: row counts and the headless smoke harness
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A repeatable regression suite R that can run before and after every risky task, and the row-count rule as a script.
- **Touches:** `tools/test/counts.sh`, `tools/test/package.json`, `tools/test/lib/*.js`, `tools/test/run_smoke.js`, `tools/test/README.md`; scratch folder `~/.cache/ptl-test/` (mode 700, outside the repository).
- **Do:**
  1. `counts.sh snapshot <label>` writes row counts of every `dcm_`/`ptl_` table, the object counts by type and the number of invalid objects to `~/.cache/ptl-test/<label>.counts`; `compare <label>` prints every difference and exits 1 on any.
  2. `cd tools/test && npm install` (puppeteer-core and axe-core only; `node_modules` is git-ignored). Chrome is `/usr/bin/google-chrome`.
  3. `lib/users.js`: creates temporary users `ZZ<run>_<NAME>` as copies of RAHUL, PRIYA, AMIT and DCM_ADMIN (profile and roles) with one random password written only to the file made by `bash tools/test_scratch.sh file pw` (`~/.cache/ptl-test/pw`, folder 700, file 600; `tools/test_scratch.sh check` must print OK), and removes users, roles, preferences and activity rows by user id at the end, also after a failure (`finally`).
  4. `run_smoke.js` (suite S): for each temporary user: sign in at the portal; tile count 10 / 5 / 20 / 30 (read from the database, not hard-coded); greeting; Quick access present; hover a tile switches the panel; open a menu of FIN and of INV (the application aliases are read from `dcm_app` / `ptl_app`); sign out. On every page: no console error, no `securitypolicyviolation` event, server HTML without `style=`, `<style>`, inline handlers and `<script>` without nonce; axe-core 0 violations on landing, FIN home and one menu page; region heights of the landing page (58 / 100 / 203 / 301 / 460 at 1366 wide with no history).
  5. Print one summary line per check (`PASS`/`FAIL`) and write the same to a JSON file; exit 1 on any FAIL.
  6. Never print or log a password; never write it into the repository.
- **Test / pass rule:** `bash tools/test/counts.sh snapshot a && bash tools/test/counts.sh compare a` prints no difference; `node tools/test/run_smoke.js --selfcheck` starts Chrome headless and closes it (no database access).
- **Undo:** `git restore`/remove `tools/test`; remove `~/.cache/ptl-test`.
- **Docs:** tools/test/README.md, work log.

### T11 - Baseline smoke run on the unchanged build (Run B0)
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The reference result of suite R on the old names.
- **Touches:** `docs/phases/phase-03b-productization/test-results.md` (new, Run B0).
- **Do:**
  1. `bash tools/test/counts.sh snapshot b0`; `node tools/test/run_smoke.js --label b0`; `bash tools/test/counts.sh compare b0` after cleanup.
  2. Run the three database scripts again (counts rule).
  3. Write Run B0 (date, tester, environment, every check result, row counts before and after).
- **Test / pass rule:** Every check of suite R is PASS; counts equal after cleanup; database scripts 24 + 48 + 26 PASS.
- **Undo:** None (read-only apart from the cleaned test users).
- **Docs:** test-results.md.

### T12 - Rename tool with self-test
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A safe, repeatable `dcm` to `ptl` text rename (rules of README section 2.4).
- **Touches:** `tools/rename_module.py`, `tools/rename_allowlist.txt`, `tools/test/rename_fixture/` (new).
- **Do:**
  1. Rules in order: `dcm_`->`ptl_`, `DCM_`->`PTL_`, `DCM-MASTER`->`PTL-MASTER`, `DCM-PORTAL`->`PTL-PORTAL`, `DCM-<APP_CODE>` (any other) ->`DEMO-<APP_CODE>`, `--dcm-`->`--ptl-`, `dcm-`->`ptl-` (but `dcm-fin`/`dcm-inv` folders -> `demo-fin`/`demo-inv`), `dcmPortal`->`ptlPortal`. Prefix is a parameter (`--prefix ptl`).
  2. Never touch: `.git`, `node_modules`, `docs/reference/`, `docs/work-log.md`, `docs/decision-log.md`, `docs/phases/phase-0[0-3]*`, binary files, `fonts`; the allow-list holds file/line patterns that keep the client name (`DCM Shriram`, `DCM ERP` in brand seed lines and sample user `DCM_ADMIN`).
  3. Options: `--dry-run` (no change), `--report <file>` (count per rule and file, list of uncovered lines containing `dcm` that no rule or allow-list entry covers), `--apply` (content and `git mv` of files and folders), `--selftest`.
  4. Write a fixture with one SQL, APEXlang, CSS, JS, shell and markdown sample and the expected result; `--selftest` compares.
- **Test / pass rule:** `python3 tools/rename_module.py --selftest` PASS; running `--apply` twice on the fixture changes nothing the second time; `python3 -m py_compile tools/rename_module.py`.
- **Undo:** `git restore`/remove the new files.
- **Docs:** work log.

### T13 - Dry-run rename report
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Know exactly what the rename will change, and that nothing is left uncovered.
- **Touches:** `docs/phases/phase-03b-productization/rename-dry-run.md` (new), `tools/rename_allowlist.txt`.
- **Do:**
  1. `python3 tools/rename_module.py --dry-run --report docs/phases/phase-03b-productization/rename-dry-run.md`.
  2. Read the uncovered lines; add rules or allow-list entries (with a reason) until the list is empty. Compare the counts with README section 2.1 (about 5,700 hits).
- **Test / pass rule:** Report shows 0 uncovered lines; counts per rule are listed; the allow-list entries each have a reason; no file outside the repository is named.
- **Undo:** `git restore tools/rename_allowlist.txt`; delete the report.
- **Docs:** work log; README section 2.

### T14 - Apply the rename in the repository and rebuild the static files
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The repository uses `ptl`, `PTL-`, `--ptl-` and `DEMO-` names; static files rebuilt with a new version.
- **Touches:** all of `database/`, `apex/`, `assets/`, `tools/`, living docs.
- **Do:**
  1. `python3 tools/rename_module.py --apply` (uses `git mv` for files and folders: `apex/dcm-master`->`apex/ptl-master`, `apex/dcm-portal`->`apex/ptl-portal`, `apex/dcm-fin`->`apex/demo-fin`, `apex/dcm-inv`->`apex/demo-inv`).
  2. Set `assets/VERSION` to `1.3.0`; `bash tools/build-assets.sh` (esbuild through npx, dev only); update the static file names in each `application.apx` and `static-files.apx`.
  3. Update `tools/apex_allowed_ids.txt` comments and `tools/placeholder_menus.tsv` references if they named old aliases.
- **Test / pass rule:** `grep -rIi dcm` over the repository (excluding the allow-list and history paths) prints nothing; `python3 -m py_compile` and `bash -n` pass for every tool; number of files equals before (renames only); `tools/apex_import.sh <id> <folder> --validate-only` PASS for the four renamed folders.
- **Undo:** `git revert <this commit>` on the branch (or abandon the branch: `git switch main`, main is untouched).
- **Docs:** work log, rename-dry-run.md counts vs applied counts.

### T15 - Install the renamed database objects next to the old ones
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The `ptl_` objects exist in the same schema while the `dcm_` objects still serve the running applications (no downtime).
- **Touches:** database objects `ptl_*`; helper `tools/dev/drop_prefix.sql` (new, generates the drop script for one prefix).
- **Do:**
  1. Write `tools/dev/drop_prefix.sql <prefix>`: lists and drops only objects whose name starts with `<prefix>_` (tables with `cascade constraints purge`, sequences, views, packages, triggers) and refuses any other prefix than `ptl` or `dcm`.
  2. Record counts (counts rule).
  3. Run `$HOME/oracle/dbhome/bin/sql -S -name TIPLERP @database/install/install_phase_01.sql`, `install_phase_02_db.sql`, `install_phase_03_db.sql` (renamed; no `whenever sqlerror exit`; read `show errors`).
  4. Check the object inventory: 15 tables, 15 sequences, 13 triggers, 4 views, 5 packages and bodies with prefix `ptl_`; constraints 60; indexes 40.
- **Test / pass rule:** 0 invalid objects in the whole schema; inventory equals README 2.1 with the new prefix; every `dcm_` table count unchanged (counts rule, `dcm_` side).
- **Undo:** `@tools/dev/drop_prefix.sql ptl` removes every `ptl_` object; `dcm_` is untouched.
- **Docs:** work log.

### T16 - Run the renamed database test scripts
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The three database test scripts pass on the `ptl_` objects.
- **Touches:** `database/tests/phase_0[123]_*.sql` (renamed).
- **Do:**
  1. Counts snapshot; run `phase_01_tests.sql`, `phase_02_db_tests.sql`, `phase_03_db_tests.sql`; counts compare.
- **Test / pass rule:** 24 + 48 + 26 PASS; counts equal before and after (both prefixes); 0 invalid.
- **Undo:** Fix the renamed test or code (up to 2 attempts); else `@tools/dev/drop_prefix.sql ptl` and `git revert` T14/T15.
- **Docs:** test-results.md (Run B1a).

### T17 - Migrate the data from dcm_ to ptl_
- **Type:** AUTO
- **Status:** DONE
- **Goal:** All client data (users with password hashes, roles, preferences, parameters, theme, brand, logs) now lives in the `ptl_` tables; ids and audit columns are kept.
- **Touches:** `database/install/migrate_dcm_to_ptl.sql` (one-time, moved to `clients/dcm/migration/` in T22).
- **Do:**
  1. Write the script with explicit column lists: disable the `ptl_` audit triggers, `delete` the seed rows of the `ptl_` tables, `insert ... select` from the `dcm_` tables in foreign-key order, reset every `ptl_` sequence to `max(id)+1`, enable the triggers, `commit`.
  2. Map aliases in `ptl_app`: `DCM-<CODE>` to `DEMO-<CODE>` (`apex_app_alias` only); set parameter `PORTAL_APP_ALIAS` to `PTL-PORTAL`.
  3. Run it once. A second run must be harmless (it refuses when `ptl_user` already has rows unless `force=YES`).
- **Test / pass rule:** For every table: row count equal; hash of all columns equal to the `dcm_` table except the two mapped columns (compared with the mapping applied on the source side); password hashes equal; sequences above the maximum id; 0 invalid; triggers enabled.
- **Undo:** Re-run T15 undo (`drop_prefix ptl`) and T15; or `delete` the `ptl_` rows and rerun the script; the `dcm_` data is not touched.
- **Docs:** work log with the per-table comparison.

### T18 - Import the renamed applications
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The four applications run on `ptl_` objects with the new aliases.
- **Touches:** APEX applications 1100, 1110, 1112, 1101.
- **Do:**
  1. Import in this order only with the safe script: `tools/apex_import.sh 1100 apex/ptl-master`, `1110 apex/demo-fin`, `1112 apex/demo-inv`, `1101 apex/ptl-portal`.
  2. Dictionary check: aliases PTL-MASTER, PTL-PORTAL, DEMO-FIN, DEMO-INV; `apex_application_auth` / shared component views: `subscription_needs_refresh` = N except the by-design `APP_CODE`; application count of the workspace equals the baseline (no stray application, nothing outside the allowed ids).
- **Test / pass rule:** Four `import successful`; dictionary check as above; `tools/logs/apex_import.log` has four OK lines.
- **Undo:** Re-import the previous applications from the backup exports (Rollback R2 step 4) through `tools/apex_import.sh`.
- **Docs:** work log.

### T19 - Smoke suite on the renamed system
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Suite S on the renamed build equals Run B0.
- **Touches:** test-results.md (Run B1b).
- **Do:**
  1. Counts snapshot; `node tools/test/run_smoke.js --label b1`; counts compare.
  2. Fetch the portal HTML once with a temporary user and grep it for `dcm` (must be absent except the client brand text).
- **Test / pass rule:** Every check PASS exactly as in B0 (same tile counts, region heights, axe 0, no CSP event, no console error).
- **Undo:** Fix (2 attempts) or revert T18 by importing from the backup; keep the `ptl_` objects.
- **Docs:** test-results.md.

### T20 - Drop the old dcm_ objects
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The schema holds only `ptl_` objects of this module (plus the SQLcl tool table).
- **Touches:** database: every object whose name starts with `DCM_`.
- **Do:**
  1. Preconditions asserted by the task (stop if any fails): `~/dcm-backups/LATEST` exists and `sha256sum -c MANIFEST.sha256` is OK; T17 comparison is recorded; T19 PASS; `grep -rIl dcm_ apex/ database/ assets/` over the repository prints nothing outside allow-listed history; the four exports in the database contain no `dcm_` text (`select count(*) ... where source like '%dcm_%'` over `apex_application_*` views of the four applications = 0 where the view allows, else a grep over a fresh export).
  2. Run `$HOME/oracle/dbhome/bin/sql -S -name TIPLERP` with `@tools/dev/drop_prefix.sql dcm` (dictionary-driven, only `DCM\_%` names).
  3. Final inventory: `select object_name from user_objects where object_name like 'DCM%'` = 0 rows; `DBTOOLS$MCP_LOG` and any non-`dcm_`/`ptl_` object untouched.
- **Test / pass rule:** 0 `DCM%` objects; `ptl_` counts equal T17; 0 invalid; smoke suite PASS again.
- **Undo:** Restore from the backup (Rollback R2): `00_run_all.sql` then `99_load_all.sql` of `~/dcm-backups/<timestamp>/`.
- **Docs:** work log; README 2.3 step 4 ticked.

### T21 - Regression after the rename (Run B1) and safe-point tag
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Proof that the rename changed names only.
- **Touches:** test-results.md; git tag `after-rename`.
- **Do:**
  1. Run suite R: database scripts, smoke suite S, `grep` for old names, dictionary check of subscriptions, counts compare with `baseline.md` (rows per table equal to T03, `dcm_` renamed to `ptl_`).
  2. `git tag after-rename`.
- **Test / pass rule:** All PASS; counts equal the baseline per table; 0 invalid.
- **Undo:** None.
- **Docs:** test-results.md Run B1, README tests PB-01 to PB-07.

### T22 - Restructure the repository into core, samples and clients
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The folder layout of CLAUDE.md section 6 (target layout).
- **Touches:** `git mv` of folders; install, build and test paths; `tools/apex_allowed_ids.txt` and `.claude/settings.json` path patterns.
- **Do:**
  1. Moves: `database/` -> `core/database/`; `apex/ptl-master`, `apex/ptl-portal` -> `core/apex/`; `apex/demo-fin`, `apex/demo-inv` -> `samples/demo/apex/`; `assets/` -> `core/assets/`; `tools/build-assets.sh`, `tools/generate_placeholder_pages.py`, `tools/placeholder_menus.tsv` -> `core/tools/`; create `clients/dcm/{migration,brand,data,hooks,apex}/` and move `migrate_dcm_to_ptl.sql` to `clients/dcm/migration/`. `tools/` keeps the project and runner tools (apex_import.sh, phase_tasks.py, hooks, backup, test, dev).
  2. Fix every relative path (`@@../ddl/...` in install scripts, `build-assets.sh` target folders, the generator, tests, docs links, `tools/apex_import.sh` allowed roots already include the new ones).
  3. Create `core/database/ptl_table_owner.csv` placeholder (filled in T34).
- **Test / pass rule:** Re-run the three install scripts from the new location twice: no error, 0 invalid, counts unchanged; `bash core/tools/build-assets.sh` runs and changes nothing (same hashes); `tools/apex_import.sh <id> <folder> --validate-only` PASS for all four apps in their new folders; a link check over `docs/` finds no broken relative link.
- **Undo:** `git revert` the commit.
- **Docs:** CLAUDE.md section 6 (already describes the target), README, work log.

### T23 - Split the seed data: core, demo, client
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The core seed is neutral; demo data and DCM data are separate and loaded on top.
- **Touches:** `core/database/data/` (core seed), `samples/demo/data/`, `clients/dcm/data/`, `core/database/install/install_core.sql`, `install_demo.sql`, `clients/dcm/install_client.sql`.
- **Do:**
  1. Core seed: lookups, default parameters with neutral values (`COMPANY_NAME` = `Your company`, short name `ERP`), default menu categories, default theme tokens (a neutral palette, every text/background pair checked for 4.5:1 by `core/tools/check_contrast.py`), role `ERP_ADMIN`. Every merge inserts missing rows only and **never updates a value** (D-010, D-087).
  2. Demo data: 30 applications, 280 menus, 4 roles (FINANCE_CONTROLLER, PLANT_HEAD, STORE_OFFICER and the role grants), 4 sample users with their roles (no passwords).
  3. DCM data: brand parameters (`DCM Shriram`, `DCM`), theme token overrides of D-049/D-066.
  4. `install_core.sql` runs tables, packages, views, core seed; `install_demo.sql` runs the demo files; `install_client.sql` the DCM files. The old `install_phase_0x` scripts become the baseline pieces called by `install_core.sql`.
- **Test / pass rule:** Run `install_core.sql`, `install_demo.sql`, `install_client.sql` on the live database: **no row of any `ptl_` table changes** (snapshot compare with the T21 numbers incl. `row_version`); a second run changes nothing; `grep -rIi dcm core/` empty; contrast check PASS.
- **Undo:** `git revert`; data in the database was not changed.
- **Docs:** README 4 and 11.3, work log.

### T24 - Hardcoding H-02: meta descriptions from the company name
- **Type:** AUTO
- **Status:** DONE
- **Goal:** No `DCM` text in page sources.
- **Touches:** master: application item `PTL_COMPANY_NAME` and computation; the five pages (4 sign-in pages, portal HOME) meta description.
- **Do:**
  1. Add item and computation in the master (value from `ptl_config_pkg.get_text('COMPANY_NAME')`); meta descriptions use `&PTL_COMPANY_NAME.` with escaping `HTML`.
  2. Import master and the three others with `tools/apex_import.sh` (1100, 1110, 1112, 1101).
- **Test / pass rule:** Fetched sign-in and landing HTML shows `DCM Shriram` in the description (from data); with the parameter temporarily set to a hostile text the output is escaped and restored afterwards (counts rule); source grep: no `DCM`.
- **Undo:** `git revert` and re-import.
- **Docs:** README 3 (H-02 closed).

### T25 - Hardcoding H-03: login texts from parameters
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Headline, text and portal title are data.
- **Touches:** `ptl_config_param` rows `PORTAL_TITLE`, `LOGIN_HEADLINE`, `LOGIN_TEXT` (core seed, neutral); `ptl_portal_ui_pkg`; page 9999 of the portal.
- **Do:**
  1. Add the three parameters to the core seed; the package reads them (`ptl_config_pkg`), no literal text left in `co_txt_login_*`; the portal sign-in subtitle parameter instead of the literal in the page.
  2. Import the portal.
- **Test / pass rule:** DB test: values escaped and returned; HTML shows the texts; hostile value test escaped and restored; counts rule.
- **Undo:** `git revert`; delete the three added parameter rows only if the revert needs it (insert-only rows, harmless).
- **Docs:** README 3 (H-03 closed), `phase_0x` tests.

### T26 - Hardcoding H-05: static css fallbacks from the core default theme
- **Type:** AUTO
- **Status:** DONE
- **Goal:** No DCM colour literal in core css.
- **Touches:** `core/assets/css/ptl-theme.css`, `portal.css`, `build-assets.sh`.
- **Do:**
  1. Generate the fallback `:root` block from the core default theme seed file during the build; remove hex literals elsewhere; rebuild; bump `assets/VERSION` to 1.3.1 and update file names.
- **Test / pass rule:** `grep -E '#[0-9a-fA-F]{6}' core/assets/css/*.css` shows only the generated default block; smoke suite axe 0 with the live DCM theme; landing page region heights unchanged.
- **Undo:** `git revert`; rebuild.
- **Docs:** README 3 (H-05 closed).

### T27 - Hardcoding H-09: application id base and renderer
- **Type:** AUTO
- **Status:** DONE
- **Goal:** No application id is fixed; ids come from an install parameter (default 1100).
- **Touches:** `core/tools/render_apex.py`, `core/tools/install_apex.sh`, `database/tests` that used `p_app_id => 1110`.
- **Do:**
  1. `render_apex.py --base N --out build/apex` copies the core application sources and replaces every `@/1100/` master reference and the ids by the base (master = N, portal = N+1, admin = N+2, starter = N+3); with `--base 1100` the output equals the committed source byte for byte.
  2. `install_apex.sh --base N` renders, validates and imports in order through `tools/apex_import.sh`.
  3. Change the tests so that application ids are looked up from the dictionary by alias.
- **Test / pass rule:** Render with 1100 equals the sources; render with 2100: no `@/1100/` left and `tools/apex_import.sh 2100 build/apex/ptl-master --validate-only` PASS; `grep -rn "1110\|1112" core/database` empty; DB tests PASS.
- **Undo:** `git revert`.
- **Docs:** README 3 (H-09 closed), install guide skeleton.

### T28 - Hardcoding H-11 and H-12: administrator and role constant
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The first administrator is an install parameter; `ERP_ADMIN` is a named constant used by one authorization scheme.
- **Touches:** `ptl_portal_pkg` (`co_role_admin`, `ensure_admin`), master authorization scheme `ptl-is-erp-admin`, `install_core.sql` (`admin_user` parameter).
- **Do:**
  1. `ensure_admin(p_user_name)` creates the user (active, `must_change_password` Y, no password) with role `ERP_ADMIN` only when no user holds that role yet; the password is set by `set_initial_passwords.sql` (typed in SQLcl by the project lead, never by the agent).
  2. Scheme `ptl-is-erp-admin` in the master (per session) built on `co_role_admin`; not yet assigned to a page (the console comes in Phase 05).
  3. Import the master and the shells.
- **Test / pass rule:** DB test with a temporary name `ZZ_ADM1`: created once, second call no change, removed at the end; on the live DB `ensure_admin` creates nothing (an `ERP_ADMIN` user exists); counts rule; no literal `'ERP_ADMIN'` outside the constant (grep).
- **Undo:** `git revert`; delete `ZZ_ADM1` if left.
- **Docs:** README 3 (H-11, H-12 closed).

### T29 - Hardcoding H-18: tests without literal names
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The XSS setup and cleanup scripts and the database tests restore what they changed, whatever the value was.
- **Touches:** `core/database/tests/phase_03_xss_setup.sql`, `phase_03_xss_cleanup.sql`, `phase_03_db_tests.sql`.
- **Do:**
  1. Setup stores the current values in `zz_xss_backup` (temporary table) before changing; cleanup restores from it and drops it; remove the literals `Purchase`, `Balance Sheet`, `Corporate Office`, `New Delhi`, `DCM Shriram`.
- **Test / pass rule:** Run setup then cleanup: all affected rows equal before/after (hash of the rows) and `zz_xss_backup` is gone; DB test scripts PASS; grep for the literals empty.
- **Undo:** Run cleanup; `git revert`.
- **Docs:** README 3 (H-18 closed).

### T30 - Check C-09: the core is clean
- **Type:** AUTO
- **Status:** DONE
- **Goal:** An automatic check that the core folders hold nothing of a client.
- **Touches:** `core/tools/check_core_clean.sh` (+ python helper), `core/tools/core_clean_allowlist.txt`.
- **Do:**
  1. Scan `core/` for: `dcm` (any case), the client name, hex colours outside `core/database/data/ptl_theme_token_default*.sql` and the generated css block, hosts (`https?://` except licence texts), application ids 1100-1139 outside `install_apex` defaults and the renderer, sample user names, `WKSP_`.
  2. Exit 1 with file and line on any hit.
- **Test / pass rule:** Passes on the repository; copies of `core/` with a planted `DCM`, a planted `#123456`, a planted host and a planted `1110` each FAIL (temporary copy under `~/.cache/ptl-test/`).
- **Undo:** `git revert`.
- **Docs:** CLAUDE.md check list, work log.

### T31 - Identity seam: ptl_session_pkg
- **Type:** AUTO
- **Status:** DONE
- **Goal:** One function returns the signed-in portal user.
- **Touches:** `core/database/packages/ptl_session_pkg.pks/.pkb`, master item `PTL_USER_NAME` and computation (after authentication), registry.
- **Do:**
  1. `get_user_name` returns the value of item `PTL_USER_NAME`; when the item is empty it returns `sys_context('APEX$SESSION','APP_USER')` (own-table login: they are equal); named exception when there is no session user.
  2. Computation in the master sets the item for each session; import the master and shells.
- **Test / pass rule:** DB tests with `apex_session.create_session` for the four sample-user copies: `get_user_name` = the user name; no session -> null/exception as specified; 0 invalid.
- **Undo:** `git revert`; drop the package.
- **Docs:** README 7.2.

### T32 - Replace direct APP_USER reads in views and packages
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Database code reads the user only through `ptl_session_pkg`.
- **Touches:** 4 views (`sys_context('APEX$SESSION','APP_USER')`), packages with `:APP_USER` or `sys_context` of the user.
- **Do:**
  1. Replace each read; keep user names passed as parameters (`p_user_name`) as they are; recompile.
- **Test / pass rule:** `grep -rn "APP_USER" core/database` shows only `ptl_session_pkg`; DB tests 24 + 48 + 26 (+ new) PASS; smoke suite PASS.
- **Undo:** `git revert`; recompile.
- **Docs:** work log.

### T33 - Replace APP_USER reads in the APEX sources
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Processes, schemes and computations use the seam.
- **Touches:** `core/apex/*`, `samples/demo/apex/*` (about 25 files).
- **Do:**
  1. Replace `:APP_USER` in processes, computations, authorization and authentication code with `ptl_session_pkg.get_user_name`; keep `&APP_USER.` only where it is a display value and list those places in the work log.
  2. Import in order with `tools/apex_import.sh` (1100, 1110, 1112, 1101).
- **Test / pass rule:** `grep -rn ":APP_USER" core/apex samples` empty (display `&APP_USER.` entries listed); smoke suite PASS for the four users; sign-in with a wrong password still shows the one message; counts rule.
- **Undo:** `git revert` and re-import.
- **Docs:** README PB-19.

### T34 - ptl_install_version table and the ownership registry
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Version history and the class of every table.
- **Touches:** `core/database/ddl/tables/ptl_install_version.sql`, `core/database/ptl_table_owner.csv`, `core/tools/check_registry.sh` (check C-05).
- **Do:**
  1. Table (class C): `id`, `module_version`, `script_name`, `script_checksum`, `kind`, `status`, `applied_at`, `applied_by`, `duration_ms`, `notes`; named primary key, unique key on (`script_name`,`script_checksum`), audit-free (insert only).
  2. Registry rows for every `ptl_` table: class R/K/L/C, core-owned columns; the registry also names planned tables as `planned`.
  3. `check_registry.sh`: every `ptl_` table in `user_tables` must be in the registry and vice versa (except `planned`).
- **Test / pass rule:** Check passes; a temporary table `ptl_zz_unlisted` makes it FAIL and is then dropped; counts rule.
- **Undo:** `git revert`; drop the table.
- **Docs:** README 5.2.

### T35 - Baseline, upgrade layout and the runner
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Fresh install and upgrade share one path.
- **Touches:** `core/database/baseline/`, `core/database/upgrade/`, `core/tools/upgrade_core.sh`, `core/database/install/install_core.sql`.
- **Do:**
  1. Baseline 1.0.0 = the existing table, package, view and core seed scripts; upgrade scripts are numbered `NNNN_<what>.sql`.
  2. `upgrade_core.sh`: reads `ptl_install_version`, computes the sha256 of each pending script, takes the pre-snapshot (T38/T39 tools when they exist), runs the script, records it (OK/FAILED), takes the post-snapshot, prints PASS/FAIL; refuses an already applied script whose checksum changed.
  3. Back-fill: record the existing install as baseline 1.0.0 (one insert per baseline script, `kind` INSTALL).
- **Test / pass rule:** On the live database `upgrade_core.sh` with nothing pending prints PASS and changes no row except the back-filled version rows; run twice: second run changes nothing.
- **Undo:** Delete the back-filled version rows (only `kind = INSTALL` of this task) and `git revert`.
- **Docs:** README 5.3.

### T36 - install_core, uninstall_core and their guards
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Parameterised install and a guarded uninstall.
- **Touches:** `core/database/install/install_core.sql` (parameters workspace, schema check, `app_id_base`, `base_url`, `admin_user`), `uninstall_core.sql`.
- **Do:**
  1. `install_core.sql` checks the connected user equals the `schema` parameter, runs baseline + upgrades through the runner, `ensure_admin(&admin_user)`, stores `base_url` in `PORTAL_BASE_URL`.
  2. `uninstall_core.sql` asks for `confirm=YES`, refuses when client tables hold rows unless `force=YES`, drops only `ptl_` objects.
- **Test / pass rule:** Dry checks only here: the live `uninstall_core.sql` run **without** `force` prints the refusal and drops nothing (counts rule); `install_core.sql` rerun on the live database changes nothing.
- **Undo:** `git revert`.
- **Docs:** README 11.3.

### T37 - Checks C-01 and C-06: static scan and upgrade script lint
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A script that breaks the ownership rules is rejected before it runs.
- **Touches:** `core/tools/check_c01_static.py`, `core/tools/check_c06_lint.py`, `core/tools/test/fixtures/`.
- **Do:**
  1. C-01: scan `core/database/**` statements; flag a non-`ptl_` object name (allow `dual`, `sys`, `apex_*`, `dbms_*`, `utl_*`, `owa_*`, `htp`) and `drop`, `truncate`, `delete`, `create or replace table` on a table of class K or L (from the registry).
  2. C-06: upgrade scripts may only use the allowed statements of README 5.3; a K-table `update` is allowed only for the registry's core-owned columns.
  3. Fixtures with one passing and several failing scripts.
- **Test / pass rule:** Real scripts pass; each planted violation (drop of a K table, insert into `dcm_x`, update of a parameter value, narrowing `alter ... modify`) FAILS with file and line.
- **Undo:** `git revert`.
- **Docs:** README PB-20, PB-23.

### T38 - Checks C-02 and C-03: dependencies and foreign objects
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The database proves that core code does not reference client objects and that an install leaves other objects untouched.
- **Touches:** `core/database/tests/check_c02_dependencies.sql`, `check_c03_foreign_objects.sql`.
- **Do:**
  1. C-02: from `user_dependencies` every `ptl_` object may depend only on `ptl_`, SYS, PUBLIC and APEX objects.
  2. C-03: snapshot of all non-`ptl_` objects (name, type, created, last_ddl_time, status; row count of tables) to `~/.cache/ptl-test/foreign.snap`, and a compare mode.
  3. Test objects: `dcm_zz_client_probe` (a table) and `dcm_zz_client_pkg` (a package that reads it).
- **Test / pass rule:** C-02 passes on the real schema; a planted `ptl_` view that selects from `dcm_zz_client_probe` FAILS and is dropped; C-03 compare after a core install run shows no change in the probe and FAILs when the probe is altered; all probes removed at the end.
- **Undo:** Drop the probes and the planted view.
- **Docs:** README PB-21.

### T39 - Check C-07: client data snapshot and compare
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The proof that an upgrade leaves client configuration and data untouched.
- **Touches:** `core/database/tests/snapshot_client_data.sql`, `core/tools/check_c07.sh`.
- **Do:**
  1. For every table of class K and L in the registry: row count and one hash per table (`ora_hash` summed over a fixed column manifest per table; a BLOB is hashed as its length plus `ora_hash` of fixed 2000-byte `dbms_lob.substr` chunks; `standard_hash` does not accept a BLOB, ORA-00902); written to `~/.cache/ptl-test/client.snap`.
  2. `check_c07.sh compare` prints every table whose count or hash differs and exits 1.
  3. The manifest uses explicit column lists so a column added later does not change the hash; audit columns (`row_version`, `updated_at`) are included.
- **Test / pass rule:** Two snapshots in a row are identical; a script that updates one K row (in a single run with a rollback at the end) is reported with the table name; counts rule.
- **Undo:** `git revert`.
- **Docs:** README PB-25.

### T40 - Check C-04: client applications untouched by a core change
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A core import does not change a client application.
- **Touches:** `core/tools/check_c04_apps.sh`.
- **Do:**
  1. Export the client applications (the demo shells) with `apex export` to a temporary folder, normalise generated timestamps, and write a hash per page, per shared component and per static file.
  2. Compare before and after a core import (master re-import).
- **Test / pass rule:** Re-importing the master leaves every page hash of `DEMO-FIN` and `DEMO-INV` equal (core-owned parts may be listed in an allow-list file); a planted change to one page is detected.
- **Undo:** `git revert`; re-import the demo shells from the repository.
- **Docs:** README PB-26.

### T41 - Upgrade proof with client data present
- **Type:** AUTO
- **Status:** DONE
- **Goal:** A real dummy upgrade, run with data in every client table, changes nothing of the client.
- **Touches:** `core/database/tests/upgrade_probe/0001_zz_probe.sql` (test only, never shipped), `core/tools/upgrade_proof.sh`.
- **Do:**
  1. `upgrade_proof.sh`: C-07 and C-03 snapshots; make sure every K/L table has at least one row (logo: a 1 KB test file is stored in `ptl_brand_asset` for the test and the original is restored; a preference row for a temporary user); run `upgrade_core.sh` with the probe script (creates `ptl_zz_upg_probe`, inserts a missing default parameter `ZZ_PROBE`); post snapshots; compare.
  2. Second run: a planted probe that `update`s a parameter value must be rejected by the lint (C-06); then force it (a test flag) and show that C-07 reports the changed table.
  3. Cleanup: drop `ptl_zz_upg_probe`, delete the `ZZ_PROBE` row and the probe rows of `ptl_install_version` (the one allowed exception, only for `zz_` rows), restore the logo and remove temporary users. Row-count rule: `bash tools/test/counts.sh snapshot <label>` before and `compare <label>` after cleanup must show no difference (until T10 exists, take the numbers by hand with the query of `tools/backup/baseline_counts.sql` and write them in the work log).
- **Test / pass rule:** First run: upgrade applied, C-07 and C-03 report no difference; second run: C-06 rejects it, forced run makes C-07 FAIL naming `ptl_config_param`; after cleanup all counts and hashes equal the start.
- **Undo:** Run the cleanup part; `git revert` if needed.
- **Docs:** README PB-25, test-results.md.

### T42 - Install-from-zero rehearsal and restore
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Prove that the product installs from nothing and that client data can be restored from the backup.
- **Touches:** all `ptl_` objects of the schema (dropped and rebuilt); backup folder `~/dcm-backups/<timestamp2>/`.
- **Do:**
  1. Back up the `ptl_` objects and data with `tools/backup/backup_all.sh ptl` (DDL, data, APEX exports of the four applications, bundle, checksums); verify the manifest; write the new folder name to `~/dcm-backups/LATEST`.
  2. C-07 and C-03 snapshots.
  3. `uninstall_core.sql` with `confirm=YES force=YES` (the backup exists), then `install_core.sql` with `admin_user` set to an existing sample administrator name, `install_demo.sql`, `install_client.sql` (DCM brand).
  4. Restore the data that seeds do not hold (users with hashes, preferences, activity, error and change logs, brand asset) from the backup `data/` files; re-run the four app imports only if an import is needed (the applications were not dropped).
  5. Compare with the pre-snapshot on **business columns** (audit timestamps of re-created seed rows differ and are listed in the report).
- **Test / pass rule:** 0 invalid; every table count equal to the pre-snapshot; business-column hashes equal for every table; password hashes equal (a temporary user can sign in with its old password); smoke suite PASS; `ptl_install_version` has the install rows.
- **Undo:** Restore everything from the backup of this task (Rollback R2 with prefix `ptl`) and mark FAILED.
- **Docs:** README PB-03, PB-15, test-results.md.

### T43 - Developer Guide and Install Guide skeletons
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The first guides exist and tell the truth about what is built.
- **Touches:** `docs/guides/developer-guide.md`, `docs/guides/install-guide.md`, `docs/guides/README.md`, `tools/check_docs_links.py`.
- **Do:**
  1. Developer Guide chapters: product and ownership rules; the rule **never edit core per client**; repository layout; install the core (parameters); upgrade (runner, checks C-01 to C-09); new client (folders, load files planned in 03d); onboarding outline; hooks, starter, switches, authentication (marked planned with the phase); troubleshooting.
  2. Install Guide: prerequisites (workspace, schema, APEX version, ADB), parameters, commands in order, post-install checks, what to do when a check fails, go-live checklist placeholders.
  3. Every command in the guides is one that was run in this phase (copy from the task logs).
- **Test / pass rule:** `python3 tools/check_docs_links.py` PASS (relative links and file names exist); a reader check by the task: each command of the install chapter exists as a script.
- **Undo:** `git revert`.
- **Docs:** guides, work log.

### T44 - Living documents, CLAUDE.md and mapping note
- **Type:** AUTO
- **Status:** DONE
- **Goal:** The documents describe the new state; history stays as it was (D-083).
- **Touches:** `docs/02-architecture.md`, `docs/03-coding-standards.md` (module key line), `docs/04-environment-setup.md`, `docs/05-functional-spec.md` (no change expected), root `README.md`, `CLAUDE.md` (check against the built state), phase READMEs (mapping note only).
- **Do:**
  1. Replace `dcm` names by `ptl` in living documents with `rename_module.py` rules (history paths excluded); add the mapping note (old name -> new name) to each living document.
  2. Re-read CLAUDE.md sections 5 to 10 against the built state and correct drift.
- **Test / pass rule:** `grep -rIi dcm docs/` shows only history files, the wireframe and the mapping notes; link check PASS.
- **Undo:** `git revert`.
- **Docs:** work log.

### T45 - Quality check: axe, CSP, Lighthouse, layout metrics
- **Type:** AUTO
- **Status:** DONE
- **Goal:** No quality regression from the rename and the split.
- **Touches:** test-results.md (Run B2).
- **Do:**
  1. Suite S with the live DCM theme: axe 0 violations (landing, FIN/DEMO-FIN home and menu page, sign-in pages), no CSP event, no console error, server HTML without inline code.
  2. Lighthouse CLI desktop and mobile on the sign-in page and the landing page (`npx lighthouse` with the headless Chrome): Accessibility 100, Best Practices 100, SEO 63 with only the noindex audit failing; Performance recorded (NO_LCP in headless is accepted as in Phase 03).
  3. Layout metrics: header 58, greeting 100, strip 203, Quick access 301, Menus 460 px at 1366 wide (the CR-01 baseline) unchanged.
- **Test / pass rule:** All as stated; any difference from Run B0 is explained or the task FAILS.
- **Undo:** None (read-only apart from temporary users, counts rule).
- **Docs:** test-results.md.

### T46 - Full regression, results, review checklist and phase documents
- **Type:** AUTO
- **Status:** DONE
- **Goal:** Everything that can be proven by machine is proven; the project lead gets a short list.
- **Touches:** `test-results.md` (Run B3), `review-checklist.md` (new), README of 03b (as built), `docs/01-phase-plan.md` status board, `docs/decision-log.md`, `docs/work-log.md`; git tag `phase-03b-ready`.
- **Do:**
  1. Run: database scripts (all), suite S, checks C-01 to C-09 through `core/tools/check_core.sh`, the upgrade proof (T41), grep for old names, dictionary subscription check, counts compare with `baseline.md`.
  2. Write Run B3 with every result; write the review checklist (items: ownership rules, hardcoding list, checks, guides, rollback tested, CLAUDE.md, no secrets in git: `git grep -i -E 'password|secret'` reviewed) and the doubts list.
  3. README as built; status board; `git tag phase-03b-ready`.
- **Test / pass rule:** All tests in test-plan scope PASS (PB-01 to PB-30 that belong to 03b: PB-01 to PB-10 where applicable, PB-15, PB-17 to PB-26); 0 invalid; counts equal baseline.
- **Undo:** None.
- **Docs:** all phase documents.

### T47 - Browser pass, guide read-through, review signature and merge (the project lead)
- **Type:** STOP-USER
- **Status:** PENDING
- **Goal:** The only manual test of the phase, then the project lead decides and pushes.
- **Touches:** Nothing is changed by Claude Code.
- **Do:**
  - **Print these instructions and STOP.** In Chrome (Incognito, no extensions), base `https://<host>/ords/r/tiplerp/`:
  - 1. `ptl-portal/login`: sign in as RAHUL (your own password; hashes were migrated, so the old passwords work). Check: 10 application tiles, greeting, Quick access, Menus panel as before (compare with the wireframe in a second tab). Open **Finance and Accounts > Chart of Accounts**; the application alias is now `demo-fin`.
  - 2. Press Back: counts and Quick access update. Type `demo-inv/home` in the address bar (the application shows its own sign-in page; sign in there): **RAHUL is refused** (his roles hold only Finance), **PRIYA is allowed** (Inventory). Type `demo-fin/home`: RAHUL is allowed, PRIYA is refused. Also try Back to a sign-in page and sign in as another user: the answer must follow the new user (DEF-03b-01). Sign out.
  - 3. Sign in as AMIT: 20 tiles. Sign in as DCM_ADMIN: 30 tiles. Sign out each time.
  - 4. F12 Console: no red error on any page; Network: no blocked request.
  - 5. Open `docs/guides/install-guide.md` and read the install chapter: can you follow it? (do not run it) Note unclear steps.
  - 6. Open `docs/phases/phase-03b-productization/review-checklist.md`, read the items and doubts, fill in reviewer name and date, decide the doubts, set the decision.
  - 7. If the decision is PASS, in the terminal: `git switch main && git merge --no-ff phase-03b -m "Phase 03b closed" && git push origin main --tags` (only you push). Then type `/next-step` for the next phase (CR-01).
  - Result template: `RAHUL ok (Y/N)=` ; `PRIYA refused for demo-fin and allowed for demo-inv (Y/N)=` ; `AMIT 20 tiles (Y/N)=` ; `ADMIN 30 tiles (Y/N)=` ; `console clean (Y/N)=` ; `install guide understandable (Y/N, notes)=` ; `review decision (PASS/RETURN)=` ; `merged and pushed (Y/N)=`
- **Test / pass rule:** Checked by the results the project lead enters.
- **Undo:** Nothing to undo; RETURN reopens tasks.
- **Docs:** test-results.md Run B4, review-checklist.md, decision log entry for the closure.
