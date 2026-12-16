# One-time ADMIN setup of the ERP portal (the provisioning "robot")

For the database administrator. Signed in as **ADMIN**. Decisions D-173 (the robot) and D-176 (no value of a
particular database in any script: everything is detected or kept in the robot's own configuration table).

## Why

The portal schema (the owner of the core table `PTL_APP`, for example `WKSP_<WORKSPACE>`) cannot create schemas, and
it should not be able to. When the Module Admin registers a new application in the portal, that application needs its
own schema `<PREFIX><NAME>` (prefix `ERP_` unless set otherwise). These scripts install a small,
locked "robot" that can do exactly that and nothing more. The portal calls the robot; nobody can sign in as it.

## What the scripts do

- `precheck.sql`: **reads only**. It shows who you are, the database and APEX versions, ADMIN's privileges and roles,
  the portal it found (schema, APEX workspace and its schemas, tablespace), the robot's configuration table if the
  robot is installed, and the existing users with the robot's schema prefix. It ends with
  `PRECHECK RESULT: OK` or `PRECHECK RESULT: MISSING -> ...` with what to do for each missing item.
- `setup.sql`: creates the user `PTL_PROVISIONER` **with no password** (`NO AUTHENTICATION`). It gives the user only the
  privileges it needs, as direct grants, plus `APEX_ADMINISTRATOR_ROLE` and (optional) `SELECT_CATALOG_ROLE` for its
  scheduler jobs only (see "Direct grants, dictionary and APEX" below). It detects the portal (step 0, see "Where the
  values come from"), creates two log tables, the configuration table `PTL_ROBOT_CONFIG` and the package
  `PTL_PROVISIONER.PTL_PROVISION`, and grants EXECUTE on that package to the portal schema only. It ends
  with `SETUP OK (steps 1-5)` and `Robot not proven yet - run selftest.sql`, or with `SETUP NOT OK (...)`. It prints OK
  only when all five steps ran to the end. It is safe to run again, also after a run that stopped half way (see
  "Running it again").
- `upgrade_robot_001.sql`: brings an installed robot to the design of D-176 (configuration table, limits read at
  call time, `get_config`). It is setup.sql in UPGRADE mode: it refuses when there is no robot yet, keeps every
  existing value of `PTL_ROBOT_CONFIG`, is safe to run again and ends with exactly `RESULT OK` or `RESULT FAILED`.
- `upgrade_robot_002.sql` (Phase 7B, D-180): gives an installed robot the read-only package `PTL_PROVISION_READ`, which
  returns the DDL of the objects in a schema the robot made. `core/tools/pull_app.py` uses it to copy an application's
  schema into the repository. Run it once, after setup.sql or upgrade_robot_001.sql; it does not touch `PTL_PROVISION`, the
  log or the limits, reads no table data, leaves out database links and scheduler jobs, and ends with exactly
  `RESULT OK (robot can read)` or `RESULT FAILED (...)`. Without it everything else works; only that export is left out.
- `selftest.sql`: proves the robot. It finds the robot, reads its limits with `get_config`, creates the schema
  `<PREFIX>ZZ_SETUP_TEST` through the package, checks it (no password, quota, developer privileges, proxy through the
  portal schema, the portal's APEX workspace, both tables and their grants, `schema_info`), drops it again through the package and checks that it is gone and out of the workspace. It
  prints the robot's log lines of the run and ends with exactly `SELF-TEST OK` or
  `SELF-TEST FAILED at <step>: <error> / SQL: <statement>`. It can be run on its own, as often as needed, without
  running setup.sql again.
- `uninstall.sql`: removes the robot and everything it owns. It refuses while an application schema made by the robot
  still exists (it lists them).

The robot can do only these things:

1. Create a schema whose name is the schema prefix + capital letters, digits or `_` (at most 30 characters). The
   schema gets no password, a quota (at most `MAX_QUOTA_MB`) on the configured tablespace, the normal developer
   privileges and the tables `APP_USERS` and `APP_SETTINGS` (read and write for the portal). It is added to the
   portal's APEX workspace, and developers reach it through the portal schema (proxy).
2. Create synonyms in such a schema that point to the portal's own `PTL_` objects.
3. Drop such a schema, but only one it made itself, and only while that schema holds nothing else.
4. Report the status of such a schema.
5. Return the definitions (DDL, no data) of the objects in such a schema (only after `upgrade_robot_002.sql`).
6. Report its own limits (`get_config`, JSON; read by the portal's Environment settings page).

## What they will never do

- Create, store or print a password. Every schema is `NO AUTHENTICATION`; developers connect as
  `<PORTAL_SCHEMA>[<PREFIX><NAME>]` with the portal's existing credentials.
- Grant anything to `PUBLIC`, or share any schema with anyone other than the portal schema.
- Touch a schema the robot did not create, or a schema whose name does not start with the schema prefix.
- Let the portal change its limits: `PTL_ROBOT_CONFIG` belongs to the robot; only ADMIN changes it (with the override
  block of setup.sql, or by an update as ADMIN).
- Drop an application schema during uninstall.

## How to run (OCI Database Actions > SQL)

1. Sign in to Database Actions as **ADMIN** and open **SQL**.
2. Open `precheck.sql` (or paste its content), then click **Run Script** (F5), not "Run Statement".
3. Copy the whole **Script Output** and send it to the portal team. Continue only when it says `PRECHECK RESULT: OK`.
4. Do the same with `setup.sql`. It should end with `SETUP OK (steps 1-5)`. Send the output back.
5. Do the same with `selftest.sql`. It should end with `SELF-TEST OK`. Send the output back. Only then is the robot
   proven.

Run each script as one script, with Run Script. If it stops, it says at which step and why. Nothing after that step is
done. Fix the cause or send the output, then run it again.

## How to undo

Run `uninstall.sql` the same way. It ends with `UNINSTALL OK`, or with a list of the application schemas that must be
removed first (through the portal's Admin Console).

## Running it again

Just run `setup.sql` again; nothing needs to be removed first. An existing `PTL_PROVISIONER` is kept (it is made sure
it has no password and its quota), the grants are given again (no harm), the two tables are kept with their rows, and
the package is compiled again with `create or replace`. If the package does not compile, the script prints every
compile error itself (type, line, position, text from `dba_errors`) and stops with `SETUP STOPPED`; send that output.
`precheck.sql` also shows the state of an earlier run (package status, number of compile errors, roles of the robot).

When setup.sql already said `SETUP OK (steps 1-5)`, only `selftest.sql` needs to run (again). It removes a test schema
`<PREFIX>ZZ_SETUP_TEST` left by an earlier run first, through the package (so only when the robot made it). Every statement the robot runs on a new schema is written to `PTL_PROVISIONER.PTL_PROVISION_LOG` on its own
line (step, `OK` or the error, and the SQL text, at most 1000 characters); selftest.sql prints these lines, so a failure
shows the exact statement.

## Which privilege each statement on a new schema uses

Only direct grants count inside the package. Every statement it runs on a new schema `ERP_<NAME>`:

| Statement | Privilege of `PTL_PROVISIONER` |
|---|---|
| `create user ... no authentication ... quota` | CREATE USER |
| `grant create session, ... to ERP_<NAME>` | each of these privileges WITH ADMIN OPTION |
| `alter user ERP_<NAME> grant connect through <PORTAL_SCHEMA>` | ALTER USER |
| `create table ERP_<NAME>.app_users / app_settings (... primary key ...)` | CREATE ANY TABLE, and CREATE ANY INDEX for the primary key index (plus the new schema's quota) |
| `grant select, insert, update, delete on ERP_<NAME>.<table> to <PORTAL_SCHEMA>` | GRANT ANY OBJECT PRIVILEGE |
| `apex_instance_admin.add_schema` / `remove_schema` | APEX_ADMINISTRATOR_ROLE, in a scheduler job (CREATE JOB) |
| `create synonym ERP_<NAME>.PTL_... for <PORTAL_SCHEMA>.PTL_...` | CREATE ANY SYNONYM |
| `drop user ERP_<NAME> cascade` | DROP USER |

The tables have plain columns, a primary key and check constraints only: no comments, triggers, identity columns or
sequences, which would need further ANY privileges. The second setup run stopped at `table APP_USERS` with ORA-01031
because CREATE ANY INDEX was missing; setup.sql now grants it (step 2) and precheck.sql checks that ADMIN can grant it.

## Direct grants, dictionary and APEX

Inside a definer-rights package **only direct privileges count; roles are switched off**, also at compile time. The
package therefore names no `DBA_` view and no APEX object in its code, so it always compiles:

- whether a user exists is read from `ALL_USERS`, which needs no privilege;
- the other dictionary views (`DBA_OBJECTS`, `DBA_SYNONYMS`, `DBA_PROXIES`, `DBA_TS_QUOTAS`, ...) are read with
  dynamic SQL, first in the calling session with the direct grant `SELECT ANY DICTIONARY`; if the database refuses
  that, the same query runs in a one-off scheduler job (below), which also has `SELECT_CATALOG_ROLE`. If both fail,
  the call stops with a clear error (ORA-20807) instead of a wrong answer;
- every APEX call runs only in such a job.

`apex_instance_admin.add_schema` needs `APEX_ADMINISTRATOR_ROLE`. The package therefore starts a **one-off scheduler
job owned by `PTL_PROVISIONER`**. A job runs with the default roles of its owner, and the role is a default role of
`PTL_PROVISIONER`. The job does only that one call (`add_schema`, `remove_schema`, reading `apex_workspace_schemas`, or one
dictionary query), writes its result to the table `PTL_PROVISION_JOB_RESULT`, and is dropped automatically. The package waits up to
120 seconds for the result.

Nobody can use the role in any other way: the robot has no password and no session of its own. selftest.sql proves
that the job approach works on this database. If the self-test fails at the APEX step, send the output; do not
work around it.

## Where the values come from (D-176)

No script holds a value of a particular database. setup.sql step 0 finds them and prints them:

| Value | Found as | Override at the top of setup.sql |
|---|---|---|
| Portal schema | the owner of the core table `PTL_APP` (stops when there is none or more than one) | `co_set_portal_schema` |
| APEX workspace | the workspace of the application `PTL-PORTAL`, else the only workspace of the portal schema | `co_set_workspace` |
| Tablespace | the default tablespace of the portal schema | `co_set_tablespace` |
| Schema prefix | `ERP_` on the first run | `co_set_schema_prefix` |
| Largest quota | 102400 MB on the first run | `co_set_max_quota_mb` |
| Default quota | 1024 MB on the first run | `co_set_default_quota_mb` |

They are written to `PTL_PROVISIONER.PTL_ROBOT_CONFIG` (keys `PROXY_GRANTEE`, `ALLOWED_WORKSPACE`,
`DEFAULT_TABLESPACE`, `ALLOWED_SCHEMA_PREFIX`, `MAX_QUOTA_MB`, `DEFAULT_QUOTA_MB`). A later run of setup.sql or
upgrade_robot_001.sql inserts a missing key and keeps every existing value; it changes a value only when the override
is set at the top (it prints a warning when the detected value differs from the stored one). The package reads the table
at every call, so a change takes effect at once. The portal has no grant on the table: it reads the limits only
through `get_config`. The only fixed names are product names: the robot user `PTL_PROVISIONER`, the core table
`PTL_APP` and the application alias `PTL-PORTAL`.

## Upgrading an installed robot

A robot installed before D-176 has its values written into the package. Run `upgrade_robot_001.sql` once (as ADMIN,
Run Script). It ends with `RESULT OK` or `RESULT FAILED at <step>`. Then run `selftest.sql` again; it must end with
`SELF-TEST OK`. In the portal, open Admin Console > System > Environment settings and press **Re-detect**: the robot
line then shows "reachable" and the `ROBOT_` keys show the robot's limits.

## Installing on a new Oracle Cloud database

No file needs to be edited for a new database or APEX instance.

1. **Portal** (portal team): install the core with `core/database/install/install_core.sql` (or the upgrade runner
   `core/tools/upgrade_core.sh` on an existing install) and the APEX applications with `core/tools/install_apex.sh`.
   At the end the installer detects the environment (`ptl_env_pkg.refresh_all`) and fills `PTL_ENV_CONFIG`; the robot
   is shown as "not installed" until step 2.
2. **Database administrator** (as ADMIN, Run Script, send every output back): `precheck.sql` until it says
   `PRECHECK RESULT: OK`, then `setup.sql` (`SETUP OK (steps 1-5)`), then `selftest.sql` (`SELF-TEST OK`).
3. **Module Admin** (portal team): Admin Console > System > Environment settings > **Re-detect**. Check the values;
   set the editable ones (schema prefix, default quota, App ID range, instance URL) if the defaults do not fit.

Every upgrade of the portal runs the detection again (the upgrade runner calls `ptl_env_pkg.refresh_all` at the end).
A value set by the Module Admin (source `ADMIN_SET`) is never overwritten by a detection.

## How the portal uses the robot (D-175)

The portal calls the robot only from `ptl_app_install_pkg` (dynamic calls to `<ROBOT_OWNER>.PTL_PROVISION`, the owner
read from `PTL_ENV_CONFIG`), and only when the Module Admin registers an application with **Create automatically**,
presses **Retry setup**, opens the **Schema** card of an application or removes an application. A registration runs
in the background in two scheduler jobs of the portal schema (`PTL_PROV_PART_1` for steps 2-3, `PTL_PROV_PART_2` for
steps 4-6; `PTL_PROV_REMOVE` removes an APEX application). The portal team's installer or upgrade runner makes them,
connected as the portal schema, so they run as it - like SQLcl when it installs an application. Nothing for the DB
administrator to do.

| Portal action | Robot call | What else the portal does |
|---|---|---|
| Pre-check before a run | `get_config` (through `ptl_env_pkg.load_robot_config`) | robot reachable, same prefix and workspace, quota at most `MAX_QUOTA_MB`, schema not yet there |
| Step 2 | `create_app_schema(<schema>, APP_SCHEMA_QUOTA_MB)` | - |
| Step 3 | `create_synonyms(<schema>, <list>)` | grants EXECUTE/SELECT on the rows of `PTL_APP_SCHEMA_OBJECT` to the schema first |
| Step 4 | - | exports the starter application and installs it with the schema as parsing schema |
| Step 5 | - | writes `APP_USERS` and `APP_SETTINGS` in the schema (the robot granted the portal DML on them) |
| Schema card (page 31) | `schema_info(<schema>)` | shows exists, made by the robot, workspace, proxy, objects, quota |
| Undo after an error / Remove application | `drop_app_schema(<schema>)` | removes the APEX application first; the drop takes the grants and synonyms with it |

The robot keeps its own limits: a schema without its prefix, one it did not make, or one that holds more than its
two tables and the synonyms is refused, and the portal shows the refusal as it is. Every step of a run is in the
application's change log (column `provision_step`) and the robot's own `PTL_PROVISION_LOG`.

Developers open a new schema without a password through the proxy: user `<PORTAL_SCHEMA>[<schema>]` with the
`<PORTAL_SCHEMA>` password (SQL Developer, SQLcl).

## Environment keys

All in the portal table `PTL_ENV_CONFIG`, shown on Admin Console > System > Environment settings, read in code only
through `ptl_env_pkg.get` / `get_number`. Source: `DETECTED` (found by `ptl_env_pkg.detect`), `ROBOT` (copied from the
robot's `get_config`), `DEFAULT` (shipped default), `ADMIN_SET` (changed on the page; never overwritten).

| Key | Category | Source | Editable | Meaning |
|---|---|---|---|---|
| `DB_NAME` | ENVIRONMENT | DETECTED | no | database name |
| `DB_VERSION` | ENVIRONMENT | DETECTED | no | full database version |
| `DB_CLOUD_SERVICE` | ENVIRONMENT | DETECTED | no | Autonomous Database workload (OLTP, DWCS, ...) |
| `DB_SERVICE_NAME` | ENVIRONMENT | DETECTED | no | service name of the session |
| `DB_REGION` | ENVIRONMENT | ROBOT / DETECTED | no | cloud region (the portal schema cannot read it; the robot reports it) |
| `PORTAL_SCHEMA` | ENVIRONMENT | DETECTED | no | schema of the portal |
| `DEFAULT_TABLESPACE` | ENVIRONMENT | DETECTED | no | default tablespace of the portal schema |
| `APEX_VERSION` | APEX | DETECTED | no | APEX release |
| `WORKSPACE_NAME`, `WORKSPACE_ID` | APEX | DETECTED | no | the portal's workspace |
| `MASTER_APP_ID`, `PORTAL_APP_ID`, `ADMIN_APP_ID`, `STARTER_APP_ID` | APEX | DETECTED | no | ids of the core applications, found by alias |
| `INSTANCE_URL` | APEX | DETECTED (in an APEX session) | yes | base URL of the APEX instance |
| `APP_ID_RANGE` | PROVISIONING | DEFAULT (install base + 10 to + 99) | yes | App ID range of new business applications |
| `APP_SCHEMA_PREFIX` | PROVISIONING | DEFAULT `ERP_` | yes | prefix of new application schemas; must equal the robot's prefix |
| `APP_SCHEMA_QUOTA_MB` | PROVISIONING | DEFAULT `1024` | yes | quota of a new application schema; at most the robot's largest quota |
| `HEALTH_STUCK_MINUTES` | PROVISIONING | DEFAULT `5` | yes | health check: minutes without a running job before Provisioning counts as stopped (1 to 1440) |
| `SAMPLE_APP_ALIAS_PREFIX` | PROVISIONING | DEFAULT `DEMO-` | yes | health check: unregistered APEX applications with this alias prefix are reported as Info |
| `PROVISION_POLL_SECONDS` | PROVISIONING | DEFAULT `5` | yes | refresh interval of pages 30 and 31 while a provisioning run is going on (1 to 300) |
| `PROVISION_START_GRACE_SECONDS` | PROVISIONING | DEFAULT `60` | yes | a run still counts as going on this long after its last step when no job is seen (10 to 3600) |
| `REMOVE_WAIT_SECONDS` | PROVISIONING | DEFAULT `120` | yes | longest wait of Remove application for its job (10 to 600) |
| `REMOVE_START_GRACE_SECONDS` | PROVISIONING | DEFAULT `5` | yes | time Remove application gives its job to start (1 to 60) |
| `REMOVE_CHECK_SECONDS` | PROVISIONING | DEFAULT `1` | yes | interval at which Remove application looks whether its job is done (1 to 10) |
| `REGISTER_PREVIEW_DELAY_MS` | PROVISIONING | DEFAULT `300` | yes | page 32: pause in typing before the preview is refreshed, in milliseconds (100 to 5000) |
| `LOGO_THEME_SUGGESTIONS` | PROVISIONING, shown as Theme from the logo | DEFAULT `3` | yes | theme from the logo: largest number of suggestions shown (1 to 6) |
| `LOGO_THEME_MIN_CONTRAST` | PROVISIONING, shown as Theme from the logo | DEFAULT `4.5` | yes | theme from the logo: contrast every text of a suggestion must reach, light and dark (4.5 to 7) |
| `LOGO_THEME_MAX_IMAGE_KB` | PROVISIONING, shown as Theme from the logo | DEFAULT `500` | yes | theme from the logo: largest file whose colours the browser reads (10 to 10000); the upload limit is the parameter `LOGO_MAX_SIZE_KB` |
| `LOGO_THEME_SAMPLE_PX` | PROVISIONING, shown as Theme from the logo | DEFAULT `160` | yes | theme from the logo: length of the reduced logo whose pixels are read (32 to 512) |
| `LOGO_THEME_MIN_ALPHA_PCT` | PROVISIONING, shown as Theme from the logo | DEFAULT `50` | yes | theme from the logo: more transparent pixels are ignored (1 to 100) |
| `LOGO_THEME_MIN_DIFFERENCE_DEG` | PROVISIONING, shown as Theme from the logo | DEFAULT `25` | yes | theme from the logo: least hue difference between two suggestions, and between base and accent, degrees (10 to 90) |
| `LOGO_THEME_MAX_COLOURS` | PROVISIONING, shown as Theme from the logo | DEFAULT `128` | yes | theme from the logo: the largest number of colours the logo is reduced to before they are ranked (16 to 256) |
| `LOGO_THEME_SOURCE_COLOURS` | PROVISIONING, shown as Theme from the logo | DEFAULT `12` | yes | theme from the logo: how many ranked colours of the logo are considered, the most different hues first (2 to 20) |
| `LOGO_THEME_SCHEME_STYLE` | PROVISIONING, shown as Theme from the logo | DEFAULT `FIDELITY` | yes | theme from the logo: the Material scheme: FIDELITY or CONTENT stay closest to the logo, TONAL_SPOT is calm, VIBRANT is strong |
| `LOGO_THEME_CONTRAST_LEVEL` | PROVISIONING, shown as Theme from the logo | DEFAULT `0` | yes | theme from the logo: the contrast level of the Material scheme for surfaces and neutral texts (0 = normal to 1 = highest) |
| `LOGO_THEME_MIN_CHROMA_PCT` | PROVISIONING, shown as Theme from the logo | DEFAULT `35` | yes | theme from the logo: a colour must be at least so vivid, in percent of the most vivid colour of the logo (0 to 90) |
| `ENV_TYPE` | PROVISIONING, shown as Security | DEFAULT `DEV` | yes | DEV, TEST or PROD: badge in every header for DEV and TEST; in PROD demo users can not sign in and the demo scripts refuse to run |
| `SECURITY_HASH_ITERATIONS` | PROVISIONING, shown as Security | DEFAULT `50000` | yes | iterations of PBKDF2-HMAC-SHA512 (10000 to 1000000); existing hashes follow at the next sign-in |
| `SECURITY_MAX_FAILED_LOGINS` | PROVISIONING, shown as Security | DEFAULT `5` | yes | wrong passwords in a row that lock a user (3 to 20) |
| `SECURITY_LOCK_MINUTES` | PROVISIONING, shown as Security | DEFAULT `15` | yes | minutes until such a lock ends by itself (1 to 1440) |
| `SECURITY_PASSWORD_MIN_LENGTH` | PROVISIONING, shown as Security | DEFAULT `10` | yes | least number of characters (8 to 64) |
| `SECURITY_PASSWORD_CLASSES` | PROVISIONING, shown as Security | DEFAULT `LETTER,DIGIT` | yes | characters a password must contain: LETTER, UPPER, LOWER, DIGIT, SPECIAL separated by commas, or NONE |
| `SECURITY_PASSWORD_HISTORY` | PROVISIONING, shown as Security | DEFAULT `3` | yes | a new password must not be one of this many last ones, the current one included (0 to 24; 0 = no check) |
| `SECURITY_PASSWORD_EXPIRY_DAYS` | PROVISIONING, shown as Security | DEFAULT `0` | yes | days after which a password must be changed (0 to 1095; 0 = never) |
| `SECURITY_SIGNIN_LOG_DAYS` | PROVISIONING, shown as Security | DEFAULT `90` | yes | days a row of the sign-in log is kept (1 to 3650) |
| `SECURITY_SIGNIN_PURGE_ROWS` | PROVISIONING, shown as Security | DEFAULT `500` | yes | most rows one sign-in purges from the sign-in log (10 to 10000) |
| `SECURITY_DEMO_USER_PREFIX` | PROVISIONING, shown as Security | DEFAULT `DEMO_` | yes | users whose name starts with this are demo users, besides those with the switch Demo user; NONE = only the switch |
| `ROBOT_OWNER` | ROBOT | DETECTED | no | owner of the robot package the portal may execute |
| `ROBOT_STATUS` | ROBOT | ROBOT | no | REACHABLE, NOT_INSTALLED or ERROR (with the error text) |
| `ROBOT_ALLOWED_SCHEMA_PREFIX`, `ROBOT_MAX_QUOTA_MB`, `ROBOT_...` | ROBOT | ROBOT | no | the robot's limits from `get_config` |
