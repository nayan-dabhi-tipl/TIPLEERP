#!/usr/bin/env bash
# backup_finish.sh - repository bundle, RESTORE.md, MANIFEST.sha256 and permissions of one backup folder.
# Usage: bash tools/backup/backup_finish.sh <backup folder>      (called last by backup_all.sh)
set -euo pipefail
dest="${1:?backup folder}"
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
git -C "$repo" bundle create "$dest/repo.bundle" --all > "$dest/bundle.log" 2>&1
cat > "$dest/RESTORE.md" <<'MD'
# Restore (written by tools/backup/backup_finish.sh)

This folder holds password hashes. Keep it private (mode 700); never copy it to a shared place or into git.

1. Verify: `cd <this folder> && sha256sum -c MANIFEST.sha256` (every line must say OK).
2. Drop what is partly there: run `tools/dev/drop_prefix.sql <prefix>` of the repository (prefix `dcm` or `ptl`), or drop only the damaged objects.
3. Objects: `sql -S -name TIPLERP @ddl/00_run_all.sql` (sequences, tables, foreign keys, indexes, views, packages, triggers).
4. Data: `sql -S -name TIPLERP @data/99_load_all.sql` (foreign-key order, ends with commit). Compare the counts with `data/row_counts.csv`.
5. Recompile: `exec dbms_utility.compile_schema(user, false)`; expect 0 invalid objects.
6. Applications: use the repository sources (`git clone repo.bundle <folder>`, then `git switch --detach <tag or commit of the release you restore>`; the tag `before-productization` is the state before Phase 03b), and
   import only with `tools/apex_import.sh <id> <folder>` in the order master 1100, starter 1103, the business applications
   (1110 and up, folders under `clients/<code>/apex/` or `samples/demo/apex/`), portal 1101. The exports in `apex/<id>/<name>/` can be
   copied to `build/apex/<name>/` of the repository and imported the same way.
7. Alternative to steps 2 to 4 on a freshly installed core (install_core.sql, install_demo.sql, install_client.sql): `python3 core/tools/restore_client_data.py <this folder> --replace` loads the client tables from `data/` with their ids (tested in Phase 03b T42).
8. Check with `docs/phases/phase-03b-productization/baseline.md`: counts, database test scripts, smoke suite.
MD
( cd "$dest" && find . -type f ! -name MANIFEST.sha256 ! -name '*.log' -print0 | sort -z | xargs -0 sha256sum > MANIFEST.sha256 )
chmod -R go-rwx "$dest"
