# 04 - Environment setup

How a developer connects to the DCM ERP database and builds APEX applications from VS Code.

## 1. Prerequisites

- Visual Studio Code.
- Extension **Oracle SQL Developer for VS Code** (includes SQLcl). Enable auto update.
- The Autonomous Database **instance wallet** (`Wallet_<db>.zip`) from the client. Keep it outside the repository.
- The password of schema `WKSP_TIPLERP`, or ADMIN credentials for a proxy connection (see 3.2).
- Optional: Claude Code or another AI agent extension, with the APEXlang skills (section 5).

## 2. Open the project

1. Clone the repository and open the folder in VS Code (File > Open Folder).
2. Read `CLAUDE.md` and `README.md`.

## 3. Create the database connection

1. Open the SQL Developer panel and click **Create Connection**.
2. Connection name: `TIPLERP`.
3. Connection type: **Cloud Wallet**.
4. Configuration file: choose the wallet `.zip` (do not unzip it).
5. Service: choose `<db>_low` or `<db>_tp` for development (`_high` uses more resources).
6. Authentication type and role: Default.
7. Username `WKSP_TIPLERP` and its password. Tick Save Password on your own machine only.
8. **Test**, then **Save** and **Connect**.

### 3.1 Known problem: "The database username or password is incorrect"

Seen on 2 Dec 2026. `WKSP_TIPLERP` is the schema APEX creates for the workspace. Its database password is not the
APEX login password, and it may never have been set. Fix with one of:

- An administrator sets a password:
  `alter user wksp_tiplerp identified by "<strong password>" account unlock;`
  (Autonomous Database needs at least 12 characters with upper case, lower case and a digit.)
- Or use a proxy connection, section 3.2.

### 3.2 Proxy connection through ADMIN

1. An administrator runs once: `alter user wksp_tiplerp grant connect through admin;`
2. In the connection: username `ADMIN` with the ADMIN password; in the **Proxy User** tab enter `WKSP_TIPLERP`.

## 4. Verify the connection

Run in a SQL worksheet:

```sql
select version_no from apex_release;     -- expected 26.1.5
select banner_full from v$version;       -- database version; record it in docs/decision-log.md
select sys_context('USERENV', 'CURRENT_SCHEMA') from dual;   -- expected WKSP_TIPLERP
```

`v$instance` is not visible to the workspace schema (ORA-00942); use `v$version` instead.

## 5. APEXlang and AI agent setup (optional but recommended)

1. Right-click the connection > **Open SQLcl**, then run `skills sync -skill-name apex,db --force` and `skills list`.
2. Tell the agent where SQLcl is, in its user instruction file (for Claude Code `~/.claude/CLAUDE.md`):
   `<home>/.vscode/extensions/oracle.sql-developer-<version>/dbtools/sqlcl/bin/sql`.
3. Never store passwords in project files or agent instruction files.

## 6. Install the database layer

From SQLcl connected as `WKSP_TIPLERP`, in the repository folder:

```sql
cd database/install
@install_phase_01.sql
cd ../tests
@phase_01_tests.sql
```

## 7. APEX application workflow (from phase 02)

Proven in phase 00 (test ENV-06) with a throw-away application. Release 26.1.5, so the `apexlang-26-1-*` skills apply.

1. Applications live as APEXlang source in `apex/<alias in lower case>/`, for example `apex/demo-fin/`. The folder name
   is lower case (file naming rule); the application alias inside is upper case (D-017).
2. **Generate.** Load the `apex` skill (the router picks `apexlang-26-1-inventory`). Start from the `example-0`
   template in `~/.claude/skills/apex/apexlang-26-1-example-applications/assets/example-0` (copy it to
   `apex/<alias>/`) and change the name, titles, region names and the app identifier. Look up every component in the
   inventory before writing it. Always generate a new random `checksumSalt` for a new application.
   - The application alias is the application identifier on the first line, and it must be upper case:
     `app DEMO-FIN (`. There is no `alias:` property on `app`.
   - Keep a login page (page 9999) while the application uses Oracle APEX Accounts authentication. In phase 02 the
     application authenticates through the master application instead.
3. **Validate.** In SQLcl (no database connection needed):
   `apex validate -input "<full path>/apex/<alias>"`. The result must be `Validation successful.`. Errors name the file,
   line and property. The helper script `apexlang-compile/scripts/validate-apex-app.sh` does the same and needs
   `SQLCL_BIN`.
4. **Import.** Connected as `WKSP_TIPLERP`: `apex import -input "<full path>/apex/<alias>"`. SQLcl prints the application
   id that was assigned (or taken from `deployments/default.json`) and `Import successful.`. Check with
   `select application_id, application_name, alias from apex_applications;`. Before importing, check that the
   alias and id are free. The helper script `apexlang-deploy/scripts/deploy-apex-app.sh` needs `SQLCL_BIN` and
   `SQLCL_CONNECTION_STRING`.
5. **Test** in the browser: open the application from App Builder, log in, open each page.
6. **Remove a test application** (never a real one): in SQLcl
   `begin apex_application_install.set_workspace('TIPLERP'); apex_application_install.remove_application(<id>); end;`
   and delete its folder under `apex/`.
7. Edit in VS Code; the extension validates `.apx` files and shows errors in the Problems panel. If something was changed
   in App Builder, export it back to `apex/` the same day.

Phase 00 result: `apex/ptl-setup-test/` (application 133, alias `DEMO-SETUP-TEST`) was validated, imported, run in the
browser at `/ords/r/tiplerp/ptl-setup-test/home` and then removed.

## SQLcl MCP server (`.mcp.json`)

The file `.mcp.json` in the repository root registers the SQLcl MCP server (`sql -mcp`) for Claude Code. It holds a
**machine-specific absolute path** to the SQLcl binary, for example
`/home/<user>/.vscode/extensions/oracle.sql-developer-<version>-linux-x64/dbtools/sqlcl/bin/sql`.

- **Each developer must adjust the `command` path** to the SQLcl binary on their own machine after cloning.
- **Update the path whenever the SQL Developer extension updates.** The version number is part of the extension folder name,
  so after an update the old path no longer exists and the `sqlcl` MCP server fails to start. Find the new path with
  `ls ~/.vscode/extensions | grep oracle.sql-developer`, edit `.mcp.json`, then restart Claude Code (or run `/mcp`).
- `.claude/settings.local.json` (enabled MCP servers) is personal and not shared. The database connection itself lives in
  the SQLcl saved connection (`~/.dbtools`), never in `.mcp.json`; no password or wallet path belongs in this file.
