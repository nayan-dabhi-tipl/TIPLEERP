# core/database/upgrade - numbered upgrade scripts

One file per change, applied in file name order by `core/tools/upgrade_core.sh` after the baseline (`../baseline/manifest.txt`).

- Name: `NNNN_<what>.sql`, four digits, lower case, for example `0001_add_feature_table.sql`. A fresh install runs the same files.
- Optional header line `-- module_version: 1.1.0`; without it the script belongs to the version in `../VERSION`.
- Class `once`: a script is applied once. **Never edit an applied script** - the runner refuses the run (its checksum is recorded in
  `ptl_install_version`); add a new numbered script instead.
- Allowed (check C-06, T37): `create table` of new `ptl_` tables, `alter table ptl_... add`, `create index`, `create sequence`,
  `create or replace` of packages, views and triggers, `merge ... when not matched then insert` for default rows, `comment on`.
  Not allowed: `drop`, `truncate`, `delete`, `rename`, an `update` of a client table, anything on an object that is not `ptl_`.
- Every new table gets a row in `../ptl_table_owner.csv` in the same change (check C-05).
- Check C-07 skips registered tables that do not exist yet in the pre-upgrade schema, and permits a new table only when a pending script explicitly creates that `ptl_` table. Snapshot SQL errors or a missing completion marker fail the check; existing client rows remain strictly compared.
- Default rows are inserted only when missing and never update an existing value (D-010, D-087).
- Theme migration source fragments live in `../upgrade_sources/`; regenerate `0004_theme_catalogue.sql`,
  `0005_theme_api.sql`, `0006_theme_response_headers.sql` and `0007_theme_available_themes.sql` with
  `python3 core/tools/build_theme_upgrade.py` and verify them with `--check`. The numbered outputs are the only
  files executed. Upgrade 0007 inserts `THEME_ALLOWED_CODES=ALL` only when missing, then replaces only the
  `ptl_theme_pkg` body; its public package signature remains unchanged.
- Reviewed exceptions of C-06 (a comment line directly above the statement): `-- c06-allow: widen <reason>`, `-- c06-allow: block
  <reason>`, and since Phase 03c `-- c06-allow: constraint <reason>` (replace a constraint of a control table, class C only).
- `0002_install_version_reapply.sql` drops and adds constraints: like every class `once` script it runs once; after a failure in
  the middle it is not re-runnable as it is (restore the two constraints by hand from the script, then run the runner again).

## Class code, order and rollback (Phase 03c, DEF-03c-01)
- Packages, views and triggers (class `code` in `../baseline/manifest.txt`) are applied again whenever the file differs from the
  **last** applied version, also when it goes back to an older text; every application is one row of `ptl_install_version`.
- **Order of an upgrade:** database first (this runner), applications second (`core/tools/install_apex.sh`). **Rollback:** the
  reverse order, then `upgrade_core.py --mark-rolled-back <script>:<checksum> --reason "<why>"`.
- **Compatibility rule:** database code of a release stays compatible with the applications of the release before it: add new
  subprograms, parameters with defaults, views and columns; never change or remove the signature or meaning of one that the
  previous applications use. A change gets a new name; the old one is removed in a later release.
