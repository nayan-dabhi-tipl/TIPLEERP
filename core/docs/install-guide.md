# Install Guide (skeleton, Phase 03b)

The full guide is accepted in Phase 08. This skeleton records what is already decided and built.

## 1. Application ids
- The sources hold no application id. The id of an application is given at import (`tools/apex_import.sh <id> <folder>`).
- Id plan (D-078), for an **id base** N (default 1100): master N, portal N+1, admin console N+2, starter N+3, business and demo applications from N+10.
- The only ids written in the sources are the subscription references to the master (`@/1100/<component>`).
  `core/tools/render_apex.py --base N --out build/apex [--samples]` replaces them for another base (with 1100 the output equals the sources byte for byte).
- `core/tools/install_apex.sh --base N [--samples] [--validate-only]` renders, validates and imports in the order master, starter `PTL-STARTER` (base + 3, not registered in `ptl_app`, granted to nobody; the source of every new business application), demo applications, portal.
  `tools/apex_import.sh` refuses an id that is not in `tools/apex_allowed_ids.txt`: add the range of the new base there first.
- Tests and tools never contain an application id: they read the aliases from the parameter `PORTAL_APP_ALIAS` and from `ptl_app`.

## 2. Database
- `core/database/install/install_core.sql` (structure and neutral seed), then `samples/demo/install_demo.sql` (optional demo data), then the client's `install_client.sql`. Run with stdin closed.

## 2a. Upgrade order
Database first (`core/tools/upgrade_core.py`), applications second (`core/tools/install_apex.sh`); rollback in the reverse order.
The database code of a release stays compatible with the applications of the release before it: add, never change or remove
a subprogram, view or column that the previous applications use (a change gets a new name; the old one goes in a later release).
Details: the project's install guide (section 3a) and the header of `core/tools/upgrade_core.py`.

## 2b. Privileges for the sign-in

Passwords are hashed with `DBMS_CRYPTO` (D-182). Before the installation, or before an upgrade to core 1.16.0, the database
administrator runs once (the schema name is yours):

```sql
grant execute on sys.dbms_crypto to <PORTAL_SCHEMA>;
```

Without it `ptl_auth_pkg` does not compile and nobody can sign in.

On the live system set `ENV_TYPE` to PROD after the first administrator has a password (Admin Guide, section 7a).

## 3. To be written
Parameters of `install_core` (workspace, schema, id base, base URL, administrator), Autonomous Database prerequisites (network ACL, wallet), go-live checks per authentication method, troubleshooting.
