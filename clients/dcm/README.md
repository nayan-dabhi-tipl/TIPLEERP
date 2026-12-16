# DCM Shriram - client folder

What the core needs from DCM Shriram, as configuration (CLAUDE.md section 5.1: the core code never changes per client).

| Path | What | In git |
|---|---|---|
| `install_client.sql`, `data/` | company name, short name, theme colours | yes |
| `apps.template.csv`, `users.template.csv` | the two list formats with two example rows each | yes |
| `apps.csv`, `users.csv` | **the real lists** (application names, user names) | **no** (`.gitignore`, D-084) |
| `database/scripts/set_demo_passwords.sql` | one demo password for the users of the list, typed by the project lead | yes (no password inside) |
| `apex/` | DCM's business applications, made from PTL-STARTER with `core/tools/new_app.py`, or with Register application and copied here with `core/tools/pull_app.py` | yes |
| `database/<schema>/` | DDL of the objects in an application's own schema, written by `pull_app.py` | yes |
| `migration/`, `tests/` | the dcm_ to ptl_ migration (Phase 03b), retired-theme preference migration and client checks | yes |

## Loading the application and user lists (demo-ready T05, D-132)

1. Copy the templates: `cp apps.template.csv apps.csv` and `cp users.template.csv users.csv` (in this folder), replace the
   example rows with the real ones. Save as UTF-8 CSV (Excel: "CSV UTF-8"). Lines starting with `#` are ignored.
2. `apps.csv` - one row per application:

   | Column | Required | Meaning |
   |---|---|---|
   | `app_name` | yes | the name users see, at most 200 characters, unique |
   | `short_code` | no | 2 to 10 letters or digits, starting with a letter (for example `FIN`); generated from the name when empty. The application gets the code `DCM_<short_code>` and the alias `DCM-<short_code>` |
   | `category` | no | a free text such as `Finance`; shown as the description on the portal |
   | `menus` | no | the screens of the application separated by `;`. A screen may start with a menu category and a colon: `Masters:`, `Transactions:`, `Approvals:`, `Reports:` or `Setup:` (for example `Masters: Item master`). Without it the category is guessed from the words (report, register, approval, setup, master ...) and `--check` prints the guess. Empty: the standard set Dashboard, Masters, Transactions, Approvals, Reports, Setup |

   A value with a comma must be in double quotes (Excel does this by itself).
3. `users.csv` - one row per user:

   | Column | Required | Meaning |
   |---|---|---|
   | `username` | yes | the sign-in name, stored in upper case, unique; `ZZ...` is reserved for test users |
   | `full_name` | yes | shown in the header and the greeting |
   | `designation`, `unit` | no | shown on the profile |
   | `apps` | yes | the `short_code`s or `app_name`s of `apps.csv` separated by `;`, or `ALL` |
   | `admin` | no (optional last column, module-v1, D-145) | `Y` grants the core role `ERP_ADMIN` (Admin Console); the loader never takes it away |

   Users with the same set of applications share one role `DCM_ACCESS_nn` (`ALL`: `DCM_ACCESS_ALL`).
4. Check (changes nothing): `python3 core/tools/load_client_lists.py --client dcm --check`
   Every error is printed with file and line; fix the files and check again.
5. Load (all or nothing, one transaction): `python3 core/tools/load_client_lists.py --client dcm --apply`.
   A second load merges: names and menus are updated, menus, applications and users that left the lists are deactivated,
   the access roles are rebuilt. A user name that already exists with a role outside these lists is refused.
6. Passwords are **never** in a CSV. The project lead sets one demo password for the loaded users in SQLcl:
   `cd clients/dcm/database/scripts` and `@set_demo_passwords.sql` (hidden prompt; choose whether the users must change it at
   the first sign-in).
7. Screens: every menu entry opens the "Coming soon" page of its application until the real page with the menu's page alias
   exists.

## Themes (module-v1 STEP 4, D-147)

DCM users choose from exactly 7 themes, each in Light and Dark (and System, which follows the device): **DCM** (the
company default, client configuration in `data/ptl_theme_variant_dcm_data.sql`) and the six shipped core themes Original
wireframe, Midnight Indigo, Mocha Mousse, Crimson Charcoal, Navy & Gold and Olive Sage (core upgrade 0008, read-only).
`THEME_ALLOWED_CODES` lists the 7 codes; `DEFAULT_THEME_CODE` = DCM, `DEFAULT_THEME_MODE` = LIGHT.

For an existing installation: apply the core upgrade first (`core/tools/upgrade_core.py`), then
`migration/themes_module_v1.sql` (also run by `install_client.sql`): it moves preferences for themes no longer offered to
DCM (the mode is kept), deletes the 12 extra client themes of the earlier catalogue (D-142, superseded), sets the
allow-list and corrects the DCM Light status colours for 4.5:1. Check the contrast of every active theme in the database
with `python3 core/tools/theme_tokens.py check --db`.

## Applications kept for module-v1 (STEP 3, D-146, 2026-12-09)
13 DCM applications (ids 1110 to 1122, aliases and menus unchanged): IDEA, HWD, CMIS, RNRSS, VMS, VEHMS, ILMS, TPMS, PAMA,
RNRAPP, CMA, DPID, MOC. The other 17 (PTW, INCIDENT, SIA, PPE, ENVMON, PMS, WOM, STORES, PRP, CLM, TRAIN, SHIFTLOG, PROD,
QCLAB, ENERGY, DCS, CANTEEN; ids 1123 to 1139) were removed: portal rows by `migration/remove_apps_module_v1.sql`, the APEX
applications by id and alias check, their source folders from `apex/`. Access (users.csv):

| User | Applications |
|---|---|
| DEMO_ADMIN | all 13 + Admin Console (`admin` = Y) |
| DEMO_PLANT | DPID, MOC, ILMS, TPMS, CMIS, HWD, VEHMS, CMA |
| DEMO_HR | IDEA, RNRSS, RNRAPP, VMS, PAMA, VEHMS |
| DEMO_SAFETY | ILMS, MOC, TPMS, HWD, CMA |
| DEMO_EMP | IDEA, RNRSS, VMS, PAMA |
