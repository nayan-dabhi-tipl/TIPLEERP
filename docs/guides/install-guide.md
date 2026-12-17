# Install Guide (skeleton)

The ERP Portal is a product of Tavish Infotech. This guide installs the **core** in one database schema and one APEX workspace. A client is configured afterwards; the core is never edited for a client.

## 1. Prerequisites
| Item | Needed |
|---|---|
| Database | Oracle Database 19c (Autonomous Database used so far), no newer syntax |
| Oracle APEX | 26.1 or newer; a workspace that owns one schema |
| Schema | one schema for core and client objects (here `WKSP_TIPLERP`) |
| SQLcl | a saved connection to the schema; SQLcl 26.x for the APEX validate and import steps (25.4 is enough for the database scripts) |
| Tools | Python 3, Bash, Node.js (only for the test suite) |
| Repository | clone of the repository; run every command from the repository root unless stated |

## 2. Parameters
| Parameter | Meaning |
|---|---|
| schema | database user you are connected as; the install refuses another schema |
| workspace | APEX workspace name |
| app_id_base | first application id, default 1100 (master = base, portal = base + 1, admin console = base + 2, starter = base + 3, business applications from base + 10) |
| base_url | address of the portal, stored in `PORTAL_BASE_URL` while it is still `NOT_SET` |
| admin_user | first administrator, created only when nobody holds the role `ERP_ADMIN` |
| runner_connection | saved SQLcl connection the upgrade runner uses |

A parameter that is not given is written `-`. A new application id base must first be added to `tools/apex_allowed_ids.txt`.

## 3. Commands in order
1. Back up when the schema already holds data: `bash tools/backup/backup_all.sh ptl` (see section 6).
2. Database core (fresh install and upgrade are the same run):
   `cd core/database/install && sql -S -name <connection> @install_core.sql <schema> <workspace> <app_id_base|-> <base_url|-> <admin_user|-> <runner_connection|-> < /dev/null`
   Script: [install_core.sql](../../core/database/install/install_core.sql). It runs the upgrade runner [upgrade_core.py](../../core/tools/upgrade_core.py) (baseline and numbered upgrade scripts, each once, recorded in `ptl_install_version`).
3. Administrator password, typed by the installer at a hidden prompt: `sql -name <connection> @set_admin_password.sql <ADMIN_USER>` in `core/database/install` ([script](../../core/database/install/set_admin_password.sql)). Never give the password to a tool or a chat.
4. Core applications: `bash core/tools/install_apex.sh --base <app_id_base>` ([script](../../core/tools/install_apex.sh); add `--samples` for the demo applications, `--validate-only` or `--dry-run` to look first). It also imports the starter application `PTL-STARTER` (id base + 3): it is the source of every new business application (`core/tools/new_app.py`), is not listed in the portal and nobody may use it.
5. Optional demo data: `cd samples/demo && sql -S -name <connection> @install_demo.sql < /dev/null`.
6. A client's own data (brand, colours): `cd clients/<code> && sql -S -name <connection> @install_client.sql < /dev/null`.

## 3a. Upgrade of an existing install (TEST, PROD): order and compatibility rule
An upgrade must never break sign-in or a page while it runs (Phase 03c, DEF-03c-01: on DEV the sign-in was broken for about three
minutes because a package changed before the pages that call it were imported).
1. Backup (section 6).
2. **Database first:** `python3 core/tools/upgrade_core.py` (or `install_core.sql`, section 3 step 2). The new database code
   still serves the applications of the previous release.
3. **Applications second:** `bash core/tools/install_apex.sh --base <app_id_base>` (master, starter, business applications, portal).
4. Checks of section 4.

**Compatibility rule (what makes this order safe):** the database code of a release stays compatible with the applications of
the release before it. A release may add packages, subprograms, parameters with a default value, views and columns; it never
changes or removes the signature or the meaning of a subprogram, view or column that a page, process or another package of the
previous release uses. Such a change is made under a **new name**; the old name is removed only in a **later** release, after
no application calls it any more. A reviewer checks every changed package specification against this rule.

**Rollback** (the reverse order): first import the applications of the older release, then run the runner with the sources of
the older release; it applies again every package, view and trigger whose file differs from the last applied version, also an
older text, and records a new row. Then record which versions were taken back:
`python3 core/tools/upgrade_core.py --mark-rolled-back <script>:<checksum> --reason "<why>"` (one added `ROLLED_BACK` row per
version; `ptl_install_version` stays insert only). A numbered upgrade script (class `once`) is never rolled back by the runner:
restore from the backup (section 6).

## 4. Checks after the install
| Check | Command | Expected |
|---|---|---|
| Runner state | `python3 core/tools/upgrade_core.py --status` | every script `applied`, 0 pending, 0 refused |
| Invalid objects | `install_core.sql` prints them | none |
| Ownership registry | `bash core/tools/check_registry.sh` | 0 problems |
| Dependencies | `bash core/tools/check_c02.sh` | 0 violations |
| Core is clean | `bash core/tools/check_core_clean.sh` | 0 hits |
| Smoke suite | `cd tools/test && node run_smoke.js` | all PASS |

## 5. When a check fails
Stop; do not edit a script that was already applied (the runner refuses it: add a numbered upgrade script). Read the failing line, fix the cause and run the same command again: the runner skips what was applied. A client data difference (check C-07) means the upgrade is rejected and rolled back from the backup.

## 6. Backup and restore
Backup: `bash tools/backup/backup_all.sh ptl` writes `~/dcm-backups/<timestamp>/` (private, holds password hashes) with a `RESTORE.md`. On a freshly installed core the client tables are loaded back with `python3 core/tools/restore_client_data.py <backup folder> --replace` ([tool](../../core/tools/restore_client_data.py)); the business data is then equal to the backup (rehearsed in Phase 03b T42). The development-only removal of the core is [uninstall_core.sql](../../core/database/install/uninstall_core.sql) (`YES YES` after a backup).

## 7. Go-live checklist (placeholders)
- [ ] Client code and parameters file created (planned, Phase 03d)
- [ ] Authentication method configured and an emergency local administrator tested (planned, Phase 03e)
- [ ] Client data loaded and checked (planned, Phase 03d)
- [ ] Backup made and restore rehearsed
- [ ] Browser pass and accessibility pass signed off
