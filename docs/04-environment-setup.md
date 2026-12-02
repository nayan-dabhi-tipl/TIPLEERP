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

1. Applications live as APEXlang source in `apex/<alias>/`.
2. Edit in VS Code; the extension validates `.apx` files and shows errors in the Problems panel.
3. Import with **Import Application** in the editor toolbar (or SQLcl), then test in the browser.
4. If something was changed in App Builder, export it back to `apex/` the same day.
