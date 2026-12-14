# One-time ADMIN setup of the ERP portal (the provisioning "robot")

For the database administrator. Three scripts, run once, signed in as **ADMIN**. Decision D-173.

## Why

The portal schema (`WKSP_TIPLERP`) cannot create schemas, and it should not be able to. When the Module Admin registers
a new application in the portal, that application needs its own schema `ERP_<NAME>`. These scripts install a small,
locked "robot" that can do exactly that and nothing more. The portal calls the robot; nobody can sign in as it.

## What the scripts do

- `precheck.sql`: **reads only**. It shows who you are, the database and APEX versions, ADMIN's privileges and roles,
  the APEX workspace `TIPLERP` and its schemas, the tablespace `DATA` and existing `ERP_` users. It ends with
  `PRECHECK RESULT: OK` or `PRECHECK RESULT: MISSING -> ...` with what to do for each missing item.
- `setup.sql`: creates the user `PTL_PROVISIONER` **with no password** (`NO AUTHENTICATION`). It gives the user only the
  privileges it needs, as direct grants, plus `APEX_ADMINISTRATOR_ROLE` (see "APEX" below). It creates two log tables
  and the package `PTL_PROVISIONER.PTL_PROVISION`, and grants EXECUTE on that package to `WKSP_TIPLERP` only. Then it
  runs a self-test: it creates the schema `ERP_ZZ_SETUP_TEST` through the package, checks it and drops it again. It ends
  with `SETUP OK`. It is safe to run twice.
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
4. Do the same with `setup.sql`. It should end with `SELF-TEST OK` and `SETUP OK`. Send the output back.

Run each script as one script, with Run Script. If it stops, it says at which step and why. Nothing after that step is
done. Fix the cause or send the output, then run it again.

## How to undo

Run `uninstall.sql` the same way. It ends with `UNINSTALL OK`, or with a list of the application schemas that must be
removed first (through the portal's Admin Console).

## APEX: how a schema is added to the workspace

`apex_instance_admin.add_schema` needs `APEX_ADMINISTRATOR_ROLE`. Roles are switched off inside a definer-rights
package, so the package cannot call it directly. The package therefore starts a **one-off scheduler job owned by
`PTL_PROVISIONER`**. A job runs with the default roles of its owner, and the role is a default role of
`PTL_PROVISIONER`. The job does only that one APEX call (`add_schema`, `remove_schema`, or reading
`apex_workspace_schemas`), writes its result to a table, and is dropped automatically. The package waits up to
120 seconds for the result.

Nobody can use the role in any other way: the robot has no password and no session of its own. The self-test proves
that the job approach works on this database. If the self-test fails at the APEX step, send the output; do not
work around it.

## Installation values

They are at the top of each script: workspace `TIPLERP`, portal schema `WKSP_TIPLERP`, robot `PTL_PROVISIONER`,
tablespace `DATA`, default quota 1024 MB per application schema. Change them only when the portal team asks.
