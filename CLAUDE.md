# CLAUDE.md - ERP Portal (a Tavish Infotech product; DCM Shriram is the first client)

Instructions for any AI coding agent (Claude Code, Codex or other) working in this repository.
Read this file, `docs/01-phase-plan.md` and the README and `tasks.md` of the current phase (`docs/phases/CURRENT`) before changing anything.

## 1. Project in one paragraph

The module is a **reusable product of Tavish Infotech (TIPL)**, designed by the project lead (D-071). DCM Shriram, which has about 30 Oracle APEX business
applications, is the **first client**. After login a user lands on one portal page that shows only their applications, their recent pages and the menus
of each application; opening a menu takes the user into that application, which then shows only its own menu, in the position and style the user chose.
For every new client we only **configure** the module and build that client's business applications; **the module code itself does not change per client**.
The approved HTML wireframe `docs/reference/wireframe-dcm-erp-landing.html` is the functional specification; the APEX build must match it feature for
feature (changes to it are recorded in `docs/change-requests.md`). `docs/05-functional-spec.md` lists every feature with an id (FR-xx).

## 2. Environment

| Item | Value |
|---|---|
| Oracle APEX | 26.1.5 (APEXlang supported) |
| Database | Oracle Autonomous Database, region ap-mumbai-1, connected with a cloud wallet |
| Workspace | TIPLERP |
| Schema | WKSP_TIPLERP (**one schema** for core and client objects, D-086) |
| Module key | core: `ptl` (D-072); client business objects: the client's own prefix (DCM: `dcm_`). The core objects carry `ptl_` since Phase 03b (the old prefix was `dcm_`; mapping notes in the living documents) |
| Oracle database version | 19c Enterprise Edition 19.33.0.1.0 (D-013). No 21c/23ai syntax. |
| Git | remote https://github.com/nayan-dabhi-tipl/TIPLEERP (private). **Claude Code makes local commits** (one per task, message `phase-03b Txx: <title>` or the phase of the task) and **never pushes**; the project lead pushes (D-103). |
| Working location | `~/projects/ptl-erp-portal` after task T08 (D-101); never inside OneDrive, no space in the path |
| Backups | `~/dcm-backups/<timestamp>/` (outside the repository, private, contains password hashes) |

Never write syntax newer than the confirmed database version.

## 3. Language rule

Everything in this repository and in the APEX applications is in English: documents, code comments,
commit messages, object comments, page names, labels, help text, messages and test records.
The developer may talk to you in Hindi or Hinglish. You still write every artefact in English.

## 4. How the work is organised

- Work happens phase by phase. `docs/01-phase-plan.md` is the master plan. Order: 03b, CR-01, 03c, 04, 05, 06, 03d, 03e, 07, 08 (D-092, D-093; order after 03c changed by D-127).
- Each phase has a folder `docs/phases/phase-NN-<name>/` with:
  - `README.md` - objectives, scope (FR ids), what was built and how, how to install or reproduce it.
  - `tasks.md` - the numbered tasks (T01 ...), each AUTO or STOP-USER, with status; **read by the continuous runner**.
  - `test-plan.md` - test cases with ids, steps and expected results.
  - `test-results.md` - actual results, date, tester, defects. `defects.md` - defects with cause and proposed fix.
- A phase is closed only when every test in its test plan has passed and its README is complete.
- Every piece of work is recorded in `docs/work-log.md` (date, phase, what changed, files).
- Every design decision is recorded in `docs/decision-log.md` (id, decision, reason, alternatives).
- Every change to the approved wireframe or to a closed phase is a **change request** in `docs/change-requests.md` (id CR-nn, owner decision).
- New phase folders are created from `docs/phases/_template/`.
- **Continuous runner (D-103).** The project lead's decisions are final; there is no external approval step. `/next-step` does the next PENDING task, runs its
  tests, makes a local commit and continues; a failing test gets up to 2 fix attempts, then the task is undone, marked FAILED and a defect is written;
  the runner stops only at a failed task, a STOP-USER task, the end of the phase, or when it truly cannot continue safely. `/phase-status` prints the state.
  The rules of the runner are in `.claude/commands/next-step.md`; permissions and the guard hook are in `.claude/settings.json` and `tools/hooks/guard.py`.

## 5. Coding standards (mandatory)

The full standard is `docs/standards/oracle-plsql-apex-coding-standards.pdf`, summarised in
`docs/03-coding-standards.md`. Code that breaks it is rejected in review. The four core rules:

1. Every table has a named primary key on a sequence-backed `id`, a named unique key on its business identifier,
   and an index on every foreign key.
2. Surrogate `id` values never appear in business logic. Use business keys and codes held in `co_` constants.
3. No hardcoded values in logic. Values that can change live in `ptl_config_param` and are read through
   `ptl_config_pkg`.
4. Names follow the conventions with no exceptions (lowercase, underscores, no quoted identifiers). The module key is `ptl` for the core.

Also: business logic only in packages; APEX processes call a package API; no `select *`; explicit insert column
lists; ANSI joins; `coalesce` not `nvl`; named exceptions; unexpected errors logged with `ptl_log_pkg.log_error`
and re-raised; never `when others then null`; no `dbms_output` in production code; no commits in packages
(the caller controls the transaction); 3-space indent, lowercase, at most 120 characters per line.
**Dynamic SQL is allowed only for hooks** (section 5.1): `dbms_assert`, bind variables, allow-listed client prefix, savepoint, errors logged.

### Exemption list

| Table | Exempt from | Reason |
|---|---|---|
| `ptl_activity_log` | business unique key, audit columns | append-only log, written once, never edited |
| `ptl_error_log` | business unique key, audit columns | append-only log written by `ptl_log_pkg` |
| `ptl_change_log` (planned, Phase 03d) | business unique key, audit columns | append-only log |
| `ptl_install_version` | audit columns | insert-only control table |
| `ptl_signin_log` | business unique key, audit columns | append-only log written and purged by `ptl_auth_pkg` (D-182) |
| `ptl_user_password_history` | business unique key, audit columns | append-only hashes written and trimmed by `ptl_auth_pkg` (D-182) |


### 5.1 Core versus client ownership (D-087)
1. **Every core object starts with `ptl_`** (tables, sequences, triggers, constraints, indexes, views, packages, jobs; applications `PTL-...`; application items and processes `PTL_...`; static files and css classes `ptl-`). Client business objects use the **client's own prefix**.
2. Core install and upgrade scripts may **only create, alter or replace `ptl_` objects** and never read or write client business objects. Core packages **never reference client objects**; a client rule is reached only through a registered **hook** (name from configuration, fixed JSON signature, allow-listed client prefix, errors logged, never breaks the core flow).
3. **Never edit core for one client.** A client need is met by configuration, a feature switch, a theme token, a hook, or a core change that serves every client.
4. A core release never contains a client's configuration (client name, colours, logo, users, applications, menus, roles, hooks, authentication settings). Core defaults are neutral.
5. The folders under `core/` contain no client name or client-specific colour literal, host, application id (except the install parameter default) or user name. Generic shipped-theme colours are allowed only in their dedicated reference data/checker files; `core/tools/check_core_clean.sh` must pass.

### 5.2 Upgrade rules (D-087)
1. Packages, views, triggers, static files and the core applications may be replaced on upgrade.
2. Tables that hold client configuration or client data (applications, menus, categories, roles, role access, users, user roles, preferences, config parameters, theme tokens, brand assets, authentication settings, feature switches, hook registry, activity, error and change logs) are **never dropped, truncated, recreated or overwritten** by an upgrade. The class of every table is in `core/database/ptl_table_owner.csv`.
3. Upgrades are **numbered, idempotent scripts** (`core/database/upgrade/NNNN_<what>.sql`) with additive or safe changes only: add column, add index, new `ptl_` table, `create or replace` code. Default rows are inserted **only when missing** (merge on the business key, never update an existing value). Fresh install = baseline + all upgrade scripts through the same runner.
4. Every applied script is recorded in `ptl_install_version` (module version, script, checksum, date, user, result).
5. An upgrade is accepted only when the checks C-01 to C-09 pass, including the **client data snapshot comparison** (row counts and a hash per client table before and after must be equal) and the foreign-object check (non-`ptl_` objects unchanged).

## 6. Repository layout

Layout (reached by Phase 03b task T22):

```
core/
  database/  baseline/ upgrade/ ddl/ packages/ data/ (core seed only) install/ tests/ ptl_table_owner.csv
  apex/      ptl-master/ ptl-portal/ ptl-starter/ ptl-admin/   APEXlang sources of the core applications
  assets/    css/ js/ fonts/ dist/    static files (source and minified)
  tools/     product tools: build-assets.sh, render_apex.py, install_apex.sh, new_app.py, pull_app.py, sync_apps.py, check_*.sh, generators
  docs/      product documentation (guides)
samples/demo/   demo dataset (30 applications, menus, roles, sample users) and demo business applications (apex/demo-fin, demo-inv)
clients/<code>/ client.parameters, data/ (load sheets), brand/, hooks/ (client packages), apex/ (the client's business applications), migration/
desktop/        desktop app ERP TIPL (Electron, D-179): src/, config/ (server profiles), build/ (icons), scripts/; dist/ is not in git
tools/          project and runner tools: apex_import.sh, apex_allowed_ids.txt, phase_tasks.py, hooks/guard.py, backup/, test/, dev/, rename_module.py
docs/           project documents: plan, decision log, work log, change requests, phase folders, guides
.claude/        settings.json (permissions, guard hook) and commands (/next-step, /phase-status)
```

File names are lowercase and equal to the object name.

## 7. APEX conventions

- Applications are built and changed as APEXlang source in the repository, validated, then imported. No manual change in App Builder without exporting it back the same day.
- **Importing:** the **only** allowed way is `tools/apex_import.sh <app_id> <folder>`. It refuses to run without an explicit application id from `tools/apex_allowed_ids.txt` (core 1100 to 1103, business 1110 to 1199), validates first, and logs every import. **A raw `apex import` is not allowed** (without `-id` APEX creates a stray application); the guard hook blocks it.
- Application alias: upper case. Core applications `PTL-MASTER`, `PTL-PORTAL`, `PTL-ADMIN`, `PTL-STARTER`; the alias of a client's business application is the client's choice and is stored in `ptl_app` (demo applications `DEMO-FIN`, `DEMO-INV`; DCM's own `DCM-<CODE>`, D-077). The source folder is lower case. Page aliases are upper case too, for example `HOME` (D-018). Links use aliases and page aliases, never application ids or page numbers.
- **No hard-coded application ids.** Ids come from the install parameter (default base 1100: master = base, portal = base + 1, admin console = base + 2, starter = base + 3, business range from base + 10, D-078); sources are rendered for another base by `core/tools/render_apex.py`.
- Every business application is a **copy of `PTL-STARTER`** made with `core/tools/new_app.py` and kept in sync with core upgrades by `core/tools/sync_apps.py` (core-owned parts only; client pages are never touched). An application made with Register application exists only in the database until `core/tools/pull_app.py` copies it into the repository (D-180); sync_apps.py updates both kinds. It subscribes to the master application for authentication, authorization, Page 0, theme style and shared files.
- Page processes, validations and Ajax callbacks call `ptl_portal_pkg` or another package. No business SQL in pages. The signed-in portal user is read only through `ptl_session_pkg.get_user_name` (since Phase 03b task T31), never directly from `APP_USER`.
- Icons use Font APEX classes (`fa-...`) stored in the data, not hardcoded in pages.
- **Page build rules (D-046, all phases):**
  - No HTML copied into Static Content regions. Use native APEX components first (Cards, Template Components, Lists,
    Universal Theme templates and template options); where nothing native fits, generate escaped markup in a package (route R3, D-063).
  - No inline CSS or JS in pages: no `<style>`, no `<script>` with code, no `style=""` attribute, no inline event handler
    (`onclick=` and similar), no page-level CSS or JavaScript code. All CSS and JS live in versioned, minified static files
    linked by URL (source in `core/assets/`, minified file committed too).
  - Security-audit ready: Content-Security-Policy without `unsafe-inline`, authorization and session state protection on every
    page, all output escaped, no sensitive data in URLs, secure HTTP headers.
  - No external CDN and no Google Fonts: fonts are self-hosted static files (Montserrat, Inter).
  - Lighthouse targets: Accessibility 100, Best Practices 100, SEO 100 (63 with only the noindex audit failing, D-058), Performance as high as APEX allows; WCAG 2.1 AA
    (keyboard, focus, labels, contrast, ARIA). Record the scores in the phase test results.

## 8. Security

- Never commit the wallet, passwords, connection strings with passwords, or `.env` files. See `.gitignore`.
- Never paste production data or credentials into any AI tool.
- Sample users are for development only. Passwords are typed by the project lead in SQLcl (D-020); test passwords are random, live only in `~/.cache/ptl-test/` (folder mode 700, files mode 600, created by `tools/test_scratch.sh`) and are never printed.
- **Authentication (D-088):** login only answers "who is this". The identity is matched to a `ptl_user` row (username, e-mail or external id); **roles and application access always come from `ptl_` tables**. Client secrets (client id/secret, LDAP bind password) live only in APEX Web Credentials, never in tables, files or the repository. An emergency local administrator must always be able to sign in with the own-table method.

## 9. Testing rules

- **Row-count rule (D-102):** before any test that adds or removes rows, record the row counts of the affected tables (`bash tools/test/counts.sh snapshot <label>`); after the cleanup compare (`compare <label>`). Any difference is a failure. Cleanup runs also when the test failed.
- Test users are temporary `ZZ...` users with roles copied from sample users; they and all their rows are removed afterwards.
- The regression suite R (database scripts, smoke suite, checks C-01 to C-09, grep for old names, dictionary check of subscriptions, counts compare) runs before a phase is closed; a failing test is never skipped or weakened.
- **Demo rule (D-153 condition):** DEV is also the client demo system. Never run suite R or `tools/test/fixture_window.sh` while the project lead is showing a client demo on DEV (the fixture window switches the client applications off); the project lead says when a demo runs. The demo check (`tools/test/check_demo.js`) runs after every database or application change, and a step that breaks it is undone.

## 10. Safety and working rules

- Work on a phase branch (`phase-03b`), never directly on `main`; `main` receives a phase only when the project lead merges it.
- Before a mass change create a git tag (a safe point) and a backup (`tools/backup/backup_all.sh`, stored in `~/dcm-backups/`). The rollback is described in `tasks.md`.
- Only objects starting with `dcm_` or `ptl_` (and `zz` test objects) may be created, changed or dropped. `DBTOOLS$MCP_LOG` and everything else is never touched.
- Never `git push`; never `git reset --hard` on `main` without a tag on HEAD; never `rm -r` outside the repository (and `~/dcm-backups/`, the scratch folders); the guard hook enforces these.
- The working location is `/home/nayan-dabhi/projects/ptl-erp-portal` (moved by T08, verified by T09). The repository lives under `~/projects/`, not in OneDrive: paths with a space and OneDrive sync can break Git and SQLcl.

## 11. Before you finish any task

1. Code compiles and follows section 5; `core/` follows 5.1 and 5.2 (checks C-01 to C-09; C-08 hooks follows with Phase 05, D-127).
2. Tests for the change exist and pass, or the test plan says how to test it manually; the row-count rule was applied.
3. `docs/work-log.md` has a new entry; the phase README, `tasks.md` and test results are updated; guides are updated when a step is not a screen.
4. Any decision you made is in `docs/decision-log.md`; any change to the wireframe or a closed phase is in `docs/change-requests.md`.
5. One local commit per task was made (never pushed).
