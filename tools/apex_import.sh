#!/usr/bin/env bash
# apex_import.sh - the ONLY allowed way to import an APEXlang application (CLAUDE.md section 7).
# A raw "apex import" in SQLcl is not allowed: without -id APEX creates a stray application (happened in Phase 03).
#
# Usage:  tools/apex_import.sh <app_id> <application_folder> [--dry-run] [--validate-only]
#   <app_id>              must be listed in tools/apex_allowed_ids.txt (not needed for --validate-only)
#   <application_folder>  an APEXlang folder under apex/ (or core/apex, samples/*/apex, clients/*/apex, build/apex) of this repository
#   --dry-run             print what would run, run nothing
#   --validate-only       run "apex validate" only
# Connection: the saved SQLcl connection named by $PTL_SQLCL_CONNECTION (default TIPLERP); no password is read or printed here.
# Log: tools/logs/apex_import.log (ignored by git): time, user, id, folder, git commit, result.
set -uo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
conn="${PTL_SQLCL_CONNECTION:-TIPLERP}"
log="${repo}/tools/logs/apex_import.log"
mkdir -p "${repo}/tools/logs"

die() { echo "apex_import.sh: $*" >&2; exit 2; }
record() { printf '%s | %s | id=%s | %s | commit=%s | %s\n' "$(date -Is)" "${USER:-?}" "${app_id:-?}" "${folder:-?}" \
   "$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo none)" "$1" >> "$log"; }

app_id="${1:-}"; folder="${2:-}"; shift $(( $# >= 2 ? 2 : $# )) || true
dry=0; validate_only=0
for a in "$@"; do
   case "$a" in
      --dry-run) dry=1 ;;
      --validate-only) validate_only=1 ;;
      *) die "unknown option: $a" ;;
   esac
done

[[ -n "$app_id" && -n "$folder" ]] || die "usage: tools/apex_import.sh <app_id> <application_folder> [--dry-run] [--validate-only]"
[[ "$app_id" =~ ^[0-9]{3,6}$ ]] || { record "REFUSED bad id"; die "application id must be a number, got '$app_id'"; }

allowed=0
# --validate-only changes nothing, so any numeric id is accepted for it (used to check rendered applications of another id base)
(( validate_only == 1 )) && allowed=1
while read -r line; do
   line="${line%%#*}"; line="${line//[[:space:]]/}"
   [[ -z "$line" ]] && continue
   if [[ "$line" =~ ^([0-9]+)-([0-9]+)$ ]]; then
      (( app_id >= BASH_REMATCH[1] && app_id <= BASH_REMATCH[2] )) && allowed=1
   elif [[ "$line" =~ ^[0-9]+$ ]]; then
      (( app_id == line )) && allowed=1
   fi
done < "${repo}/tools/apex_allowed_ids.txt"
(( allowed == 1 )) || { record "REFUSED id not in allowed list"; die "application id $app_id is not in tools/apex_allowed_ids.txt"; }

[[ -d "$folder" ]] || { record "REFUSED folder missing"; die "folder not found: $folder"; }
abs="$(cd "$folder" && pwd)"
case "$abs" in
   "$repo"/apex/*|"$repo"/core/apex/*|"$repo"/samples/*/apex/*|"$repo"/clients/*/apex/*|"$repo"/build/apex/*) ;;
   *) record "REFUSED folder outside repo apex roots"; die "folder must be an application folder under apex/, core/apex, samples/*/apex, clients/*/apex or build/apex of this repository" ;;
esac
[[ -f "$abs/application.apx" ]] || { record "REFUSED no application.apx"; die "no application.apx in $abs"; }

cmds=$'apex validate -input "'"$abs"$'"\n'
(( validate_only == 1 )) || cmds+=$'apex import -input "'"$abs"'" -id '"$app_id"$'\n'
cmds+=$'exit\n'

if (( dry == 1 )); then
   echo "[dry-run] connection: $conn"; echo "[dry-run] SQLcl: $sqlcl"; echo "[dry-run] commands:"; printf '%s' "$cmds" | sed 's/^/   /'
   record "DRY-RUN ok"; exit 0
fi

[[ -x "$sqlcl" ]] || die "SQLcl not found at $sqlcl (set PTL_SQLCL)"

# module-v1 STEP 6: never import over another application. The id must be free or hold the same alias as the folder
# (sample applications still record 1110/1112 in ptl-app.json, ids that now belong to DCM applications).
if (( validate_only == 0 )); then
   folder_alias="$(sed -n '1s/^app \([A-Za-z0-9_-]*\) .*/\1/p' "$abs/application.apx" | tr '[:lower:]' '[:upper:]')"
   [[ -n "$folder_alias" ]] || { record "REFUSED no alias in application.apx"; die "no 'app <ALIAS> (' line in $abs/application.apx"; }
   installed="$(printf 'set heading off feedback off pagesize 0\nselect alias from apex_applications where application_id = %s;\nexit\n' \
      "$app_id" | "$sqlcl" -S -name "$conn" 2>&1)" || { record "REFUSED alias lookup failed"; die "could not read the alias of $app_id"; }
   installed="$(grep -E '^[[:space:]]*[A-Za-z0-9_-]+[[:space:]]*$' <<<"$installed" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]' | head -1)"
   if [[ -n "$installed" && "$installed" != "$folder_alias" ]]; then
      record "REFUSED id holds $installed, folder is $folder_alias"
      die "application $app_id is $installed; the folder is $folder_alias. Nothing imported."
   fi
fi
out="$(printf '%s' "$cmds" | "$sqlcl" -S -name "$conn" 2>&1)"; rc=$?
printf '%s\n' "$out"
if (( rc != 0 )) || grep -qiE "validation (failed|error)|^error|ORA-[0-9]+|Import (failed|error)" <<<"$out"; then
   record "FAILED rc=$rc"; exit 1
fi
if (( validate_only == 1 )) && ! grep -qi "Validation successful" <<<"$out"; then
   record "FAILED validation (no success marker)"
   echo "apex_import.sh: no validation success message found; check the output above" >&2
   exit 1
fi
if (( validate_only == 0 )) && ! grep -qi "import successful\|Application imported\|successfully" <<<"$out"; then
   record "UNCONFIRMED (no success text)"; echo "apex_import.sh: no success message found; check the output above" >&2; exit 1
fi
record "OK$([[ $validate_only == 1 ]] && echo ' validate-only')"
