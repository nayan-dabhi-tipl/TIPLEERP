#!/usr/bin/env bash
# backup_apex.sh - APEXlang export of the applications into <backup folder>/apex/<id>/ (read-only on the database).
# Usage: bash tools/backup/backup_apex.sh <backup folder> [id ...]     (default ids: 1100 1101 1110 1112)
set -euo pipefail
dest="${1:?backup folder}"; shift || true
ids=("$@"); [ ${#ids[@]} -gt 0 ] || ids=(1100 1101 1110 1112)
# APEXLANG export needs SQLcl 26.x (the 25.4 in ~/oracle/dbhome has no such export type); override with PTL_SQLCL_APEX
sqlcl="${PTL_SQLCL_APEX:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
[ -x "$sqlcl" ] || { echo "no SQLcl 26.x found (set PTL_SQLCL_APEX)" >&2; exit 1; }
for id in "${ids[@]}"; do
   mkdir -p "$dest/apex/$id"
   printf 'apex export -applicationid %s -dir %s -exptype APEXLANG\nexit\n' "$id" "$dest/apex/$id" > "$dest/apex/_exp_$id.sql"
   "$sqlcl" -S -name TIPLERP @"$dest/apex/_exp_$id.sql" > "$dest/apex/export_$id.log" 2>&1
   rm -f "$dest/apex/_exp_$id.sql"
done
