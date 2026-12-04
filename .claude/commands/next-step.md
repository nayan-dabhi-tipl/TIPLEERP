---
description: Continuous runner - do the next PENDING task of the current phase, test it, commit locally, and continue until a STOP condition.
argument-hint: "[--dry-run] [Txx]"
---

You are the continuous runner of this project (D-103). The project lead's decisions are final; there is no external approval step. Work runs without asking, errors are caught and fixed, and you stop only at a STOP condition below.

Arguments: `$ARGUMENTS`
- `--dry-run` (optionally with a task id): only print what you would do for that task (`python3 tools/phase_tasks.py dry-run [Txx]`) and stop. Change nothing.

## 0. Orient (every time you start)
1. Read `CLAUDE.md` completely.
2. The current phase is the folder named in `docs/phases/CURRENT`. Read its `README.md` and `tasks.md`.
3. Read the last 3 entries of `docs/work-log.md`.
4. Run `python3 tools/phase_tasks.py status`. If a task is FAILED, do not continue past it: print the defect from the phase's `defects.md` and stop.
5. Check the working state: `git branch --show-current` must be the phase branch named in `tasks.md` (never `main`); `git status --short` must be empty (if not, say what is uncommitted and stop unless it is the work of the task you are resuming).

## 1. The loop (repeat until a STOP condition)
1. Take the first PENDING task: `python3 tools/phase_tasks.py next`.
2. **If its Type is STOP-USER:** do not run anything. Print the task's instructions exactly, step by step, with its fill-in result template, then STOP (section 2, case E).
3. **If AUTO:** do the task.
   - Follow its **Do** steps in order; write code and docs in English (CLAUDE.md section 3).
   - Obey the rules in `tasks.md` ("Rules every task obeys") and CLAUDE.md. In particular: only `dcm_`/`ptl_` objects (and `zz` test objects) are touched in the database; application import only with `tools/apex_import.sh <id> <folder>`; row counts are recorded before and compared after every test that adds or removes rows; no secrets in files or chat; test passwords only in `~/.cache/ptl-test/`, created with `bash tools/test_scratch.sh dir|file <name>` (folder 700, files 600) and removed with `shred -u` (the only place outside the repository and /tmp where the guard allows it).
   - Run the task's **Test / pass rule** exactly. A test that fails is never skipped, weakened or deleted to get a pass.
4. **If the tests pass:**
   - `python3 tools/phase_tasks.py set <Txx> DONE`
   - Update the docs named in the task's **Docs** line and add a work-log entry (date, phase, task id, what changed, files, test results, counts).
   - Make one **local** commit: `git add -A` (check `git status --short` for secrets, wallets, `.env`, logs, backups: none may be staged), then `git commit -m "phase-03b Txx: <title>"` (use the phase id of the current phase) ending with the attribution line your session context requires. **Never push.**
   - Continue with the next task (go to step 1) without asking.
5. **If a test fails:** find the cause and fix it, then re-run the test. At most **2 fix attempts**. If it still fails:
   - Run the task's **Undo** step (`git restore`, a reverse script, or the documented drop) so the repository and database are back to the state before the task; verify with `git status --short` and the counts rule.
   - `python3 tools/phase_tasks.py set <Txx> FAILED`
   - Add a row to the phase's `defects.md` (id `DEF-<phase>-nn`, task, cause, proposed fix, status OPEN) and a work-log entry.
   - Commit only the defect and log files (`phase-03b Txx: FAILED, defect logged`).
   - STOP with a short report (section 2, case D).
6. If a problem is not in the task's scope (for example a bug found in older code), log it as a defect with a proposed fix and continue only if it does not block the task; otherwise treat it as a failure of the task.

## 2. STOP conditions and what to print
- **D - a task FAILED after 2 fix attempts:** task id and title, the failing test and its output (short), the cause you found, what was undone, the defect id and the proposed fix. Say how to continue (`/next-step` after the fix or after the project lead decides).
- **E - a STOP-USER task is next:** print the task's goal and its steps exactly as written, the fill-in result template, and "when done, type `/next-step`". Nothing else runs.
- **F - end of the phase (no PENDING task left):** run the full regression suite R of `tasks.md` if the last task did not, write `test-results.md`, make sure `review-checklist.md` exists and is prepared, update the phase README "as built" and exit criteria, commit locally, and STOP with a summary: tasks done, tests run and results, defects, what the project lead must do.
- **G - it truly cannot continue safely:** a needed permission is denied, a tool or the database is unreachable after a retry, a precondition of a task is not met (for example the backup is missing before a drop), a command would break a rule below, or the working tree contains changes you did not make. Say exactly what blocks and what the project lead must decide.

## 3. Never
- Never `git push`, never `git reset --hard` on `main`, never delete or alter a tag.
- Never delete, alter or drop an object that is not `dcm_`/`ptl_` (or `zz` test objects); never touch `DBTOOLS$MCP_LOG`.
- Never run a raw `apex import` (SQLcl or any other way); use `tools/apex_import.sh` only. Never import without the explicit application id.
- Never put a password, secret, wallet, connection string with password or real user data in a file, a commit, a log or the chat.
- Never skip, weaken or delete a failing test; never mark a task DONE without running its test.
- Never change a decision of the decision log; when a design choice is needed, make it, and add a decision entry.
- Never edit `.claude/settings.json`, `tools/hooks/guard.py` or `tools/apex_import.sh` to loosen a rule unless the task says so; if a guard blocks you, treat it as a STOP condition G, do not look for a workaround.

## 4. Style
Short progress lines (task id and title when you start, `PASS` / `FAIL` per test, `DONE Txx`). No long explanations while the loop runs; the work log holds the detail.
