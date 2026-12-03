#!/usr/bin/env bash
# backup_all.sh - one command backup of the database objects (and, from T05 to T07, data, APEX and repository).
# Usage: bash tools/backup/backup_all.sh [prefix]     (default prefix: dcm)
# Output: ~/dcm-backups/<yyyymmdd-hhmmss>/ (mode 700, outside the repository; holds password hashes, never share it).
set -euo pipefail

prefix="${1:-dcm}"
case "$prefix" in dcm|ptl) ;; *) echo "prefix must be dcm or ptl" >&2; exit 2 ;; esac

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
root="$HOME/dcm-backups"
sqlcl="$HOME/oracle/dbhome/bin/sql"
stamp="$(date +%Y%m%d-%H%M%S)"
dest="$root/$stamp"

mkdir -p "$root" && chmod 700 "$root"
mkdir -p "$dest" && chmod 700 "$dest"
printf '%s\n' "$stamp" > "$root/LATEST"

step_ddl() {
   mkdir -p "$dest/ddl"
   "$sqlcl" -S -name TIPLERP @"$repo/tools/backup/backup_ddl.sql" "$prefix" "$dest/ddl" > "$dest/ddl.log" 2>&1
   rm -f "$dest/ddl/_driver.sql"
   # run order file: the numeric prefix of each file name gives the order
   {
      echo "-- run from this folder: sql -name TIPLERP @00_run_all.sql"
      ( cd "$dest/ddl" && ls [1-9]*.sql | sort ) | sed 's/^/@/'
   } > "$dest/ddl/00_run_all.sql"
}

step_ddl
[ -f "$repo/tools/backup/backup_data.sh" ] && bash "$repo/tools/backup/backup_data.sh" "$prefix" "$dest"
[ -f "$repo/tools/backup/backup_apex.sh" ] && bash "$repo/tools/backup/backup_apex.sh" "$dest"
[ -f "$repo/tools/backup/backup_finish.sh" ] && bash "$repo/tools/backup/backup_finish.sh" "$dest"
echo "backup written to $dest"
