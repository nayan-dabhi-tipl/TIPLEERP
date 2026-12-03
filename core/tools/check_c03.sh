#!/usr/bin/env bash
# check_c03.sh - check C-03: an install or upgrade of the core leaves every foreign (non-ptl_) object unchanged.
# Usage: core/tools/check_c03.sh snapshot [label]    store the list of foreign objects in ~/.cache/ptl-test/foreign[-label].snap
#        core/tools/check_c03.sh compare  [label]    list every difference to the snapshot; exit 1 on any
# Connection: $PTL_SQLCL_CONNECTION (default TIPLERP), $PTL_SQLCL. The snapshot never leaves the scratch folder.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
mode="${1:-}"; label="${2:-}"
dir="$(bash "$repo/tools/test_scratch.sh" dir)"
file="$dir/foreign${label:+-$label}.snap"
take() {
   "$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" @"$here/../database/tests/check_c03_foreign_objects.sql" < /dev/null 2>&1 \
      | sed 's/[[:space:]]*$//' | grep -E '^(FOREIGN\||END\|)'
}
case "$mode" in
   snapshot)
      tmp="$(mktemp "$dir/.c03.XXXXXX")"
      take > "$tmp"
      grep -q '^END|' "$tmp" || { rm -f "$tmp"; echo "C-03 snapshot incomplete" >&2; exit 1; }
      mv "$tmp" "$file"; chmod 600 "$file"
      echo "C-03 snapshot: $(grep -c '^FOREIGN|' "$file") foreign object(s) saved" ;;
   compare)
      [ -f "$file" ] || { echo "C-03: no snapshot $file" >&2; exit 2; }
      now="$(mktemp "$dir/.c03now.XXXXXX")"
      take > "$now"
      changes="$(diff -u --label snapshot --label now "$file" "$now" | grep -E '^[-+]FOREIGN' || true)"
      rm -f "$now"
      if [ -n "$changes" ]; then
         echo "$changes"; echo "C-03 RESULT: FAIL (foreign objects changed)"; exit 1
      fi
      echo "C-03 RESULT: PASS ($(grep -c '^FOREIGN|' "$file") foreign object(s) unchanged)" ;;
   *) echo "usage: $0 snapshot|compare [label]" >&2; exit 2 ;;
esac
