# core/database/baseline - release 1.0.0 of the core database

`manifest.txt` lists the scripts of the first release in run order (kind, class, path relative to `core/database`):
the 16 tables (the version table first), the constraints, the login columns of `ptl_user`, the packages (specifications first), the
14 audit triggers, the views and the neutral core seed. Files are not copied: the manifest points at `../ddl`, `../packages`
and `../data`, so there is one copy of every script. `core/tools/check_manifest.py` checks that the manifest and the folders agree.

- A fresh install is the manifest followed by `../upgrade/*.sql`, run by `core/tools/upgrade_core.sh` (the same run as an upgrade).
- An install that was made before the runner existed is recorded once with `upgrade_core.sh --adopt-baseline` (no script runs).
- Class `once` scripts (tables, constraints, seed) must not be edited after they were applied; class `code` scripts (packages,
  views, triggers) are applied again when their text changes.
