# Developer Guide (skeleton)

## 1. Product and ownership rules
The module is a product of Tavish Infotech; the first client is DCM Shriram. Every core object starts with `ptl_` (tables, packages, triggers, applications `PTL-...`, css classes `ptl-`). A client's own objects use the client's prefix. The class of every table (R reference, K client configuration, L client log, C control, T temporary) is listed in [ptl_table_owner.csv](../../core/database/ptl_table_owner.csv).

## 2. Never edit the core for one client
A client need is met by configuration, a feature switch, a theme token, a hook, or a core change that serves every client. The core release contains no client name, colour, host, application id or user (check C-09: `bash core/tools/check_core_clean.sh`).

## 3. Repository layout
`core/` (database, apex, assets, tools), `samples/demo/` (demo data and demo applications), `clients/<code>/` (the client's data, brand, hooks and applications), `tools/` (project and runner tools), `docs/`. The full layout is in [CLAUDE.md](../../CLAUDE.md) section 6.

## 4. Install the core
See the [Install Guide](install-guide.md). The parameters are schema, workspace, application id base, base URL, administrator and runner connection.

## 5. Upgrade: the runner and the checks
All database changes are numbered scripts in [core/database/upgrade/](../../core/database/upgrade/) (`NNNN_<what>.sql`, header `-- module_version:` and, when a script adds rows to a client table, `-- adds-rows: <table>`). The runner [upgrade_core.py](../../core/tools/upgrade_core.py) applies every script once and records it in `ptl_install_version`; an edited applied script is refused.

| Check | What it proves | Command |
|---|---|---|
| C-01 | core scripts touch only `ptl_` objects and never destroy client data | `python3 core/tools/check_c01_static.py` |
| C-02 | no `ptl_` object depends on a client object | `bash core/tools/check_c02.sh` |
| C-03 | objects that are not `ptl_` are unchanged | `bash core/tools/check_c03.sh snapshot <label>` then `compare <label>` |
| C-04 | client applications are untouched by a core change | `bash core/tools/check_c04_apps.sh snapshot <label>` then `compare <label>` |
| C-05 | every table is in the registry | `bash core/tools/check_registry.sh` |
| C-06 | an upgrade script uses only allowed statements | `python3 core/tools/check_c06_lint.py` |
| C-07 | client data (rows and hashes) is equal before and after | `bash core/tools/check_c07.sh snapshot <label>` then `compare <label>` |
| C-08 | hook registry (planned, Phase 03d) | - |
| C-09 | the core is clean of client values | `bash core/tools/check_core_clean.sh` |

The whole upgrade proof with client data present: `bash core/tools/upgrade_proof.sh` ([tool](../../core/tools/upgrade_proof.sh)).

## 6. New client (outline)
Folder `clients/<code>/` with `install_client.sql` and a data folder (as `clients/dcm/` today); the parameter file and load sheets are planned in Phase 03d. Business applications are copies of `PTL-STARTER` made with new_app (planned, Phase 03c).

## 7. Onboarding an application, hooks, starter, switches, authentication
The starter and new business applications: sections 11 and 12 (Phase 03c). Feature switches, hooks and the change log of the Admin Console came with module-v1 STEP 5: section 14. Authentication methods come with 03e.

## 8. Troubleshooting
| Symptom | Cause and action |
|---|---|
| Runner says REFUSED | an applied script was edited; undo the edit and add a new numbered script |
| Runner lint fails (C-06) | the script uses a statement upgrades may not use; see the rule printed with the line |
| ORA-12838 in a test script | parallel DML on a new table; run `alter session disable parallel dml;` first |
| ORA-17868 (unknown host) | a short network error on Autonomous Database; run the command again |
| SQLcl rejects an empty argument | write `-` for a parameter that is not given |

## 9. Landing page: fit mode (CR-01)
On windows of at least 961 px wide and 600 px high the landing page of `PTL-PORTAL` does not scroll; Quick access and the Menus list scroll inside their own areas. All rules sit in the media queries at the end of [portal.css](../../core/assets/css/portal.css); the three attributes of the scroll areas are written by `ptl_portal_ui_pkg`; the design is in [the CR-01 README](../phases/cr-01-one-screen-landing/README.md). To change the layout: edit the css, raise the version in `core/assets/VERSION`, run `bash core/tools/build-assets.sh`, update the file names in the four applications, import with `bash core/tools/install_apex.sh --base 1100 --samples`, then run `node tools/test/check_landing_fit.js --check <label>` (the baseline `before` of the old layout is needed for the stacked comparison) and `node tools/test/check_landing_axe.js`. Never add a rule outside the fit-mode media queries unless the stacked layout is meant to change too.

## 10. Sign-in and sessions (Phase 03c T03, D-115, D-116)
- APEX 26.1 keeps the session id at sign-in and only issues a new cookie value. So that a second user in the same browser never
  continues the first user's session, the sign-in page of **every** application (master, portal, starter, business applications)
  has two processes that call `ptl_session_pkg.end_signed_in_session`: `End Signed-in Session` (Before Header, sequence 5) and
  `End Signed-in Session at Submit` (before the login process, sequence 10). When the session is already signed in, the function
  deletes it and returns the URL of a fresh sign-in page; the process **commits** (a redirect rolls back what is not committed)
  and redirects. In a public session it returns null and nothing happens. A new business application gets them from the starter.
- Known residual (D-116): after a Back to `login?session=0` APEX starts the new session before the guard runs; the earlier
  session is left without its cookie (unreachable) until its idle timeout.
- Deep linking is disabled (APEX default): after sign-in the user lands on the application's home. CR-03 changes this in Phase 04.
- Tests: `tools/test/check_access.js` (switch after Back in every application and the portal, stale sign-in form, deep link),
  `tools/test/probe_session.js` (records what happens to the session; `--app <alias>`), helper `tools/test/lib/session.js`.
- Order when a release changes the guard: database first, applications second; keep the function's signature (D-117).
- **Sign-out (Phase 03c T08a, D-125, DEF-03c-02).** Never use `&LOGOUT_URL.`: `apex_authentication.logout` replaces the
  browser's cookie but leaves the session on the server, so an old cookie with the old session id stays signed in. Every
  Sign Out entry opens the application's own sign-in page in the current session: in a navigation bar list the target is
  `page: LOGIN`; in generated markup the URL comes from `ptl_session_pkg.get_sign_out_url`. The guard above then deletes the
  session (for every application of the shared session), commits and shows a fresh sign-in page. The starter has it; a new
  business application keeps the entry as it is. Test: `node tools/test/check_access.js --signout-only` (part 5 of the full run).


## 11. New business application from the starter (Phase 03c T12, D-128)
- Every business application is a copy of the core starter `PTL-STARTER` (`core/apex/ptl-starter/`), made with
  `python3 core/tools/new_app.py --code FIN --name "Finance & Accounts" --alias X-FIN --id <business id> --client x`.
  Optional: `--out <folder>` (default `clients/<client>/apex/<alias lower>`), `--import` (through `tools/apex_import.sh`),
  `--register --icon fa-... --color "#RRGGBB" [--seq N]` (inserts the `ptl_app` row only when no row has the code or alias;
  never updates), `--no-validate`, `--no-db` (skips the dictionary check).
- It refuses: an id outside `tools/apex_allowed_ids.txt` or a core id (base + 0 to 3); an alias `PTL-...`; an alias that another
  application folder of the repository uses; an id or alias that another application of the workspace uses (the same id with the
  same alias is a rebuild and allowed); an output folder that exists and is not empty.
- The copy gets the alias, name, `APP_NAME`, the value of `APP_CODE` and a **new random checksum salt**; `PTL_STARTER_VERSION`
  comes from the starter; `ptl-app.json` records id, alias, code, client and starter version for `sync_apps.py`.
- What the core owns inside the copy is listed in `core/apex/ptl-starter/starter-manifest.json` (README of Phase 03c, section
  "Starter"): never change those parts in the copy; build the client's pages and components next to them.
- Tests: `python3 core/tools/test/test_new_app.py` (copies under `build/apex`, nothing imported).

## 12. Core upgrade of client applications (Phase 03c T13, D-129)
- After a core release changed the starter (`core/apex/ptl-starter/`), every business application follows it in its core-owned
  parts only: `python3 core/tools/sync_apps.py --check` (lists drift per application; exit 1 when anything drifted, also when
  a subscribed component of the imported application needs a refresh), then `python3 core/tools/sync_apps.py --apply [--import]`.
- Applications: every folder under `samples/*/apex` and `clients/*/apex` with a `ptl-app.json`, then the applications that exist
  only in the database (section 12a), or `--app <folder>`.
- **A sync updates, it never installs** (D-184), in every mode, also `--repo-only` and `--app`: `--import` imports only an
  application that the workspace already has with the same id and alias. Otherwise the folder is updated and the line
  `NOT INSTALLED` says that nothing was imported; `--install-missing` installs it on purpose. Sample applications (alias prefix in
  the environment key `SAMPLE_APP_ALIAS_PREFIX`, default `DEMO-`) are skipped unless `--include-samples` is given or their folder
  is named with `--app`; installing one still needs `--install-missing`. `--import` can not be combined with `--no-db`.
- `--apply` never changes a client page, a client component (for example the list `navigation-menu`) or a client value (alias,
  name, `APP_CODE` value, salt): it compares the client fingerprint before and after and puts the folder back if anything would
  change. It validates every application and imports with `--import` (through `tools/apex_import.sh`).
- Check C-04 after a sync: `core/tools/check_c04_apps.sh snapshot <label>` before; after the import
  `core/tools/check_c04_apps.sh compare <label> $(python3 core/tools/sync_apps.py --c04-globs | sed 's/^/--allow /')`.
- Tests: `python3 core/tools/test/test_sync_apps.py` (copies under `build/apex`, nothing imported).

## 12a. Applications made with Register application (Phase 7B, D-180)
Such an application is a copy of the starter in its own schema `ERP_<NAME>` and exists only in the database at first. The
registry knows this: `ptl_app.source_code` is `PORTAL`, and `REPO` for every application that is in the repository.

Set these once per terminal (SQLcl 26.x of the VS Code extension):

```
cd ~/projects/ptl-erp-portal
export PTL_SQLCL=$(ls -d ~/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql | tail -1)
```

1. **Register and set up** in the Admin Console (Register application, users, settings, Go live).
2. **Copy it into the repository** when development starts: `python3 core/tools/pull_app.py <APP_CODE>` (`--check` first to
   see what it would write). It writes `clients/<client>/apex/<alias>/` and the DDL of the schema's objects to
   `clients/<client>/database/<schema>/`. Look at the files and commit them.
   - The DDL needs `core/database/admin_setup/upgrade_robot_002.sql`, run once by the DB administrator; without it a note
     says that the schema objects were left out. It is a copy for reading, comparing and building a new database: changes
     of the schema are made in the schema (`WKSP_TIPLERP[ERP_<NAME>]`), then pulled again.
3. **Develop** in the folder like any other application and import it with `tools/apex_import.sh <id> <folder>`. The
   import keeps the application's own parsing schema (the script reads it from the installed application).
4. **Changed something in App Builder?** Pull again. When the folder was changed too, the tool lists the files and stops;
   `--overwrite` takes the database version (only when Git has the changes of the folder).
5. **Core updates** reach every application with one command, pulled or not:
   `python3 core/tools/sync_apps.py --check`, then `--apply --import`. Order: database (`upgrade_core.sh`), core applications
   (`install_apex.sh`), applications (`sync_apps.py`).
   - `--portal-only`: only the applications that are not in the repository. `--repo-only`: only the folders (installed applications only,
     without the samples; see section 12).
   - The check compares the contents of the components, not their order in a file (an export sorts them by name).
   - Not in the repository: exported, core parts rewritten, imported again; its version before is in `build/portal-backup/`.
   - With its own schema (pulled or not): missing grants and synonyms of the portal objects, `APP_USERS` and
     `APP_SETTINGS` are written again after the import.
   - Left alone, with the reason: REGISTERED, PROVISIONING, FAILED and ARCHIVED applications; a linked application that is not
     a copy of the starter; a pulled application with a change in App Builder that was not pulled.
6. **Remove application** does not delete the folder: delete `clients/<client>/apex/<alias>` (and the schema folder) in Git.

## 13. In-app shell (demo-ready T02, D-131)
- Every business application made from the starter has the shell: header (company brand and application name), All apps,
  user menu with Sign Out, the application's menu on the left (from `ptl_menu` through `ptl_app_menu_list_v`, only what the user
  may see), breadcrumb Home > Application > Page. All of it is core-owned (manifest) and reaches the applications with
  `sync_apps.py --apply`.
- A client page needs nothing for the shell; it only has one content region with heading level 1 (one h1 per page) and the page
  alias of its menu entry.
- Test: `node tools/test/check_app_shell.js [--app <alias>]`.
- Coming soon (demo-ready T03): a menu entry whose page does not exist yet opens the application's `COMING-SOON` page (core page
  9000). Build the real page with the menu's page alias and the link switches to it by itself (page list cached 60 s). Every
  link to a page of a business application is made with `ptl_shell_pkg.get_page_url`, never with a hand-written URL.

## 14. Admin Console, feature switches and hooks (module-v1 STEP 5, D-148 to D-152)
- The Admin Console `PTL-ADMIN` (core id base + 2) is generated like a business application from `PTL-STARTER`; its source is
  `core/apex/ptl-admin/`, its API `ptl_admin_pkg` (every write checks `ERP_ADMIN`, validates, writes `ptl_change_log`). The
  administrator's screens are described in `core/docs/admin-guide.md`.
- **Applications are registered in the console, built with `new_app.py`.** An administrator may add an application whose APEX
  application does not exist yet (its tile and menus open the portal's Coming soon page, `PTL-PORTAL` page 9000). The
  developer then creates the real application with `python3 core/tools/new_app.py` (section 11) using **the same alias**;
  the links switch to it by themselves (page list cached 60 s). Never create a business application in the console or by
  copying in App Builder.
- **Menu sync** (console, Menus > Sync from APEX) compares the pages of the APEX application (with a page alias, not pages
  0, 1 or 9000+) with the menus: New, Changed (page name differs), Removed (only deactivated).
- **Feature switches:** `ptl_feature`, read with `ptl_feature_pkg.is_enabled(p_feature_code => ptl_feature_pkg.co_...)`
  (cached; an unknown code is logged and is off). Add a new switch with an upgrade script (merge on `feature_code`, insert
  only) and a constant in `ptl_feature_pkg`.
- **Hooks:** a client procedure `<client prefix>_..._pkg.<proc>` with the signature
  `(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob, p_result_json out clob)`, registered in the
  console (saved switched off; Test rolls back). The client prefix must be in parameter `CLIENT_PREFIXES`. The core calls
  `ptl_hook_pkg.run` (a function with `p_denied` and `p_message` out, or a procedure that ignores the result); a failing hook is logged and
  never breaks the core flow. Calls from the core flows to the four hook points are an open item of module-v1.
- **Change log:** `ptl_change_pkg.log_change` (one row per changed column, old and new value, never a password).
- Tests: `core/database/tests/module_v1_admin_tests.sql` (package API) and `node tools/test/check_admin_console.js`
  (every console screen: heading, no error, CSP, no JavaScript error, axe 0; tile and refusal; `--width 360`).

