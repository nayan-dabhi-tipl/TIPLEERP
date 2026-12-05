#!/usr/bin/env bash
# backup_apex.sh - APEXlang export of the applications into <backup folder>/apex/<id>/ (read-only on the database).
# Usage: bash tools/backup/backup_apex.sh <backup folder> [id ...]
# Default ids: every application of the workspace whose id is in tools/apex_allowed_ids.txt (core and business; demo-ready
# T10: the former fixed list 1100 1101 1110 1112 missed the starter and the client's business applications).
set -euo pipefail
dest="${1:?backup folder}"; shift || true
ids=("$@")
# APEXLANG export needs SQLcl 26.x (the 25.4 in ~/oracle/dbhome has no such export type); override with PTL_SQLCL_APEX
sqlcl="${PTL_SQLCL_APEX:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
[ -x "$sqlcl" ] || { echo "no SQLcl 26.x found (set PTL_SQLCL_APEX)" >&2; exit 1; }
if [ ${#ids[@]} -eq 0 ]; then
   repo="$(cd "$(dirname "$0")/../.." && pwd)"
   ranges=$(sed 's/#.*//' "$repo/tools/apex_allowed_ids.txt" | tr -s ' \t' '\n' | grep -E '^[0-9]+(-[0-9]+)?$' |
            awk -F- '{ b = ($2 == "" ? $1 : $2); printf "%s(application_id between %s and %s)", (NR > 1 ? " or " : ""), $1, b }')
   mapfile -t ids < <(printf 'set heading off\nset feedback off\nset pagesize 0\nselect application_id from apex_applications where %s order by 1;\nexit\n' "$ranges" |
                      "$sqlcl" -S -name TIPLERP | grep -E '^ *[0-9]+ *$' | tr -d ' ')
   [ ${#ids[@]} -gt 0 ] || { echo "no application found in the allowed id ranges" >&2; exit 1; }
fi
for id in "${ids[@]}"; do
   mkdir -p "$dest/apex/$id"
   printf 'apex export -applicationid %s -dir %s -exptype APEXLANG\nexit\n' "$id" "$dest/apex/$id" > "$dest/apex/_exp_$id.sql"
   "$sqlcl" -S -name TIPLERP @"$dest/apex/_exp_$id.sql" > "$dest/apex/export_$id.log" 2>&1
   rm -f "$dest/apex/_exp_$id.sql"
done
