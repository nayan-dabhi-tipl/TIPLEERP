# One-time ADMIN setup of the ERP portal (the provisioning "robot")

For the database administrator. Four scripts, run in this order, signed in as **ADMIN**. Decision D-173.

## Why

The portal schema (`WKSP_TIPLERP`) cannot create schemas, and it should not be able to. When the Module Admin registers
a new application in the portal, that application needs its own schema `ERP_<NAME>`. These scripts install a small,
locked "robot" that can do exactly that and nothing more. The portal calls the robot; nobody can sign in as it.

## What the scripts do

- `precheck.sql`: **reads only**. It shows who you are, the database and APEX versions, ADMIN's privileges and roles,
  the APEX workspace `TIPLERP` and its schemas, the tablespace `DATA` and existing `ERP_` users. It ends with
  `PRECHECK RESULT: OK` or `PRECHECK RESULT: MISSING -> ...` with what to do for each missing item.
- `setup.sql`: creates the user `PTL_PROVISIONER` **with no password** (`NO AUTHENTICATION`). It gives the user only the
  privileges it needs, as direct grants, plus `APEX_ADMINISTRATOR_ROLE` and (optional) `SELECT_CATALOG_ROLE` for its
  scheduler jobs only (see "Direct grants, dictionary and APEX" below). It creates two log tables
  and the package `PTL_PROVISIONER.PTL_PROVISION`, and grants EXECUTE on that package to `WKSP_TIPLERP` only. It ends
  with `SETUP OK (steps 1-5)` and `Robot not proven yet - run selftest.sql`, or with `SETUP NOT OK (...)`. It prints OK
  only when all five steps ran to the end. It is safe to run again, also after a run that stopped half way (see
  "Running it again").
- `selftest.sql`: proves the robot. It creates the schema `ERP_ZZ_SETUP_TEST` through the package, checks it (no
  password, quota, developer privileges, proxy through `WKSP_TIPLERP`, APEX workspace `TIPLERP`, both tables and their
  grants, `schema_info`), drops it again through the package and checks that it is gone and out of the workspace. It
  prints the robot's log lines of the run and ends with exactly `SELF-TEST OK` or
  `SELF-TEST FAILED at <step>: <error> / SQL: <statement>`. It can be run on its own, as often as needed, without
  running setup.sql again.
- `uninstall.sql`: removes `PTL_PROVISIONER` and everything it owns. It refuses while an `ERP_` schema made by the robot
  still exists (it lists them).

The package can do only four things:

1. Create a schema whose name matches `ERP_` + 1 to 26 capital letters, digits or `_`. The schema gets no password, a
   quota on `DATA`, the normal developer privileges and the tables `APP_USERS` and `APP_SETTINGS` (read and write for
   the portal). It is added to the APEX workspace `TIPLERP`, and developers reach it through `WKSP_TIPLERP` (proxy).
2. Create synonyms in such a schema that point to the portal's own `PTL_` objects.
3. Drop such a schema, but only one it made itself, and only while that schema holds nothing else.
4. Report the status of such a schema.

## What they will never do

- Create, store or print a password. Every schema is `NO AUTHENTICATION`; developers connect as
  `WKSP_TIPLERP[ERP_<NAME>]` with the portal's existing credentials.
- Grant anything to `PUBLIC`, or share any schema with anyone other than `WKSP_TIPLERP`.
- Touch a schema the robot did not create, or a schema whose name does not start with `ERP_`.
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
`ERP_ZZ_SETUP_TEST` left by an earlier run first, through the package (so only when the robot made it). Every statement the robot runs on a new schema is written to `PTL_PROVISIONER.PTL_PROVISION_LOG` on its own
line (step, `OK` or the error, and the SQL text, at most 1000 characters); selftest.sql prints these lines, so a failure
shows the exact statement.

## Which privilege each statement on a new schema uses

Only direct grants count inside the package. Every statement it runs on a new schema `ERP_<NAME>`:

| Statement | Privilege of `PTL_PROVISIONER` |
|---|---|
| `create user ... no authentication ... quota` | CREATE USER |
| `grant create session, ... to ERP_<NAME>` | each of these privileges WITH ADMIN OPTION |
| `alter user ERP_<NAME> grant connect through WKSP_TIPLERP` | ALTER USER |
| `create table ERP_<NAME>.app_users / app_settings (... primary key ...)` | CREATE ANY TABLE, and CREATE ANY INDEX for the primary key index (plus the new schema's quota) |
| `grant select, insert, update, delete on ERP_<NAME>.<table> to WKSP_TIPLERP` | GRANT ANY OBJECT PRIVILEGE |
| `apex_instance_admin.add_schema` / `remove_schema` | APEX_ADMINISTRATOR_ROLE, in a scheduler job (CREATE JOB) |
| `create synonym ERP_<NAME>.PTL_... for WKSP_TIPLERP.PTL_...` | CREATE ANY SYNONYM |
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

## Installation values

They are at the top of each script: workspace `TIPLERP`, portal schema `WKSP_TIPLERP`, robot `PTL_PROVISIONER`,
tablespace `DATA`, default quota 1024 MB per application schema. Change them only when the portal team asks.
