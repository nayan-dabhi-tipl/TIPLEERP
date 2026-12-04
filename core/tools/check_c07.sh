#!/usr/bin/env bash
# check_c07.sh - check C-07: an upgrade leaves client configuration and data untouched (rows and a hash per K and L table).
# Usage: core/tools/check_c07.sh snapshot [label]            store the snapshot in ~/.cache/ptl-test/client[-label].snap
#        core/tools/check_c07.sh compare  [label]            take a new snapshot now and list every table that differs
#        add --business to leave the audit columns out of the hash (a rebuilt system, task T42); use it on both sides
#        core/tools/check_c07.sh compare  [label] --file F   compare the snapshot file F (output of snapshot_client_data.sql)
#        ... --allow-added table,table     the tables an upgrade declared with "-- adds-rows:": old rows must be unchanged, extra rows are allowed
# Exit 1 when a table differs. The tables and columns are listed in core/database/tests/snapshot_client_data.sql; the snapshot
# holds counts and hashes only, never data, and never leaves the scratch folder. Connection: $PTL_SQLCL_CONNECTION (TIPLERP).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
mode="${1:-}"; shift || true
label=""; cand=""; allow_added=""; business=""
while [ $# -gt 0 ]; do
   case "$1" in
      --file) cand="${2:?--file needs a path}"; shift 2 ;;
      --business) business="BUSINESS"; shift ;;
      --allow-added) allow_added="${2:?--allow-added needs tables}"; shift 2 ;;
      *) label="$1"; shift ;;
   esac
done
dir="$(bash "$repo/tools/test_scratch.sh" dir)"
file="$dir/client${label:+-$label}.snap"
take() {
   "$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" @"$here/../database/tests/snapshot_client_data.sql" $business < /dev/null 2>&1 \
      | sed 's/[[:space:]]*$//' | grep -E '^(CLIENT\||ROW\||UNCOVERED\||END\|)'
}
case "$mode" in
   snapshot)
      tmp="$(mktemp "$dir/.c07.XXXXXX")"; take > "$tmp"
      grep -q '^END|' "$tmp" || { rm -f "$tmp"; echo "C-07 snapshot incomplete" >&2; exit 1; }
      mv "$tmp" "$file"; chmod 600 "$file"
      echo "C-07 snapshot: $(grep -c '^CLIENT|' "$file") client table(s) saved"
      grep '^UNCOVERED|' "$file" | sed 's/^UNCOVERED|/C-07 NOTE column not in the manifest: /' || true ;;
   compare)
      [ -f "$file" ] || { echo "C-07: no snapshot $file" >&2; exit 2; }
      now="$(mktemp "$dir/.c07now.XXXXXX")"
      if [ -n "$cand" ]; then grep -E '^(CLIENT\||ROW\||UNCOVERED\||END\|)' "$cand" | sed 's/[[:space:]]*$//' > "$now"; else take > "$now"; fi
      grep -q '^END|' "$now" || { rm -f "$now"; echo "C-07 candidate snapshot incomplete" >&2; exit 2; }
      changed="$(python3 "$here/c07.py" "$file" "$now" ${allow_added:+--allow-added "$allow_added"} | grep '^C-07 CHANGED')" || true
      python3 "$here/c07.py" "$file" "$now" ${allow_added:+--allow-added "$allow_added"} | grep '^C-07 NOTE' || true
      rm -f "$now"
      if [ -n "$changed" ]; then echo "$changed"; echo "C-07 RESULT: FAIL ($(echo "$changed" | wc -l) table(s) changed)"; exit 1; fi
      echo "C-07 RESULT: PASS ($(grep -c '^CLIENT|' "$file") client table(s): rows and hashes unchanged)" ;;
   *) echo "usage: $0 snapshot|compare [label] [--file F]" >&2; exit 2 ;;
esac
