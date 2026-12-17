#!/usr/bin/env bash
# backup_apex.sh - APEXlang export of the applications into <backup folder>/apex/<id>/ (read-only on the database).
# Usage: bash tools/backup/backup_apex.sh <backup folder> [id ...]
# Default ids: EVERY application of the workspace (module-v1 STEP 0: an application outside the allowed import ranges, for
# example one made by hand in App Builder, must be in the backup too). Each export is checked: a folder without files fails.
set -euo pipefail
dest="${1:?backup folder}"; shift || true
ids=("$@")
# APEXLANG export needs SQLcl 26.x (the 25.4 in ~/oracle/dbhome has no such export type); override with PTL_SQLCL_APEX
sqlcl="${PTL_SQLCL_APEX:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
[ -x "$sqlcl" ] || { echo "no SQLcl 26.x found (set PTL_SQLCL_APEX)" >&2; exit 1; }
if [ ${#ids[@]} -eq 0 ]; then
   mapfile -t ids < <(printf 'set heading off\nset feedback off\nset pagesize 0\nselect application_id from apex_applications order by 1;\nexit\n' |
                      "$sqlcl" -S -name TIPLERP | grep -E '^ *[0-9]+ *$' | tr -d ' ')
   [ ${#ids[@]} -gt 0 ] || { echo "no application found in the workspace" >&2; exit 1; }
fi
printf '%s\n' "${ids[@]}" > "$dest/apex_ids.txt"
for id in "${ids[@]}"; do
   mkdir -p "$dest/apex/$id"
   printf 'apex export -applicationid %s -dir %s -exptype APEXLANG\nexit\n' "$id" "$dest/apex/$id" > "$dest/apex/_exp_$id.sql"
   # up to 4 attempts: the ADB host name sometimes fails to resolve for a moment (ORA-17868)
   for attempt in 1 2 3 4; do
      "$sqlcl" -S -name TIPLERP @"$dest/apex/_exp_$id.sql" > "$dest/apex/export_$id.log" 2>&1 || true
      [ "$(find "$dest/apex/$id" -type f -name '*.apx' | wc -l)" -gt 0 ] && break
      sleep $((attempt * 15))
   done
   rm -f "$dest/apex/_exp_$id.sql"
done
failed=0
for id in "${ids[@]}"; do
   n=$(find "$dest/apex/$id" -type f -name '*.apx' | wc -l)
   if [ "$n" -eq 0 ]; then echo "export of application $id produced no file" >&2; failed=1; fi
done
[ "$failed" -eq 0 ] || exit 1
