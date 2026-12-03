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
- Default rows are inserted only when missing and never update an existing value (D-010, D-087).
