#!/usr/bin/env bash
# check_c07.sh - check C-07: an upgrade leaves client configuration and data untouched (rows and a hash per K and L table).
# Usage: core/tools/check_c07.sh snapshot [label]            store the snapshot in ~/.cache/ptl-test/client[-label].snap
#        core/tools/check_c07.sh compare  [label]            take a new snapshot now and list every table that differs
#        core/tools/check_c07.sh compare  [label] --file F   compare the snapshot file F (output of snapshot_client_data.sql)
# Exit 1 when a table differs. The tables and columns are listed in core/database/tests/snapshot_client_data.sql; the snapshot
# holds counts and hashes only, never data, and never leaves the scratch folder. Connection: $PTL_SQLCL_CONNECTION (TIPLERP).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
mode="${1:-}"; shift || true
label=""; cand=""
while [ $# -gt 0 ]; do
   case "$1" in
      --file) cand="${2:?--file needs a path}"; shift 2 ;;
      *) label="$1"; shift ;;
   esac
done
dir="$(bash "$repo/tools/test_scratch.sh" dir)"
file="$dir/client${label:+-$label}.snap"
take() {
   "$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" @"$here/../database/tests/snapshot_client_data.sql" < /dev/null 2>&1 \
      | sed 's/[[:space:]]*$//' | grep -E '^(CLIENT\||UNCOVERED\||END\|)'
}
case "$mode" in
   snapshot)
      tmp="$(mktemp "$dir/.c07.XXXXXX")"; take > "$tmp"
      grep -q '^END|' "$tmp" || { rm -f "$tmp"; echo "C-07 snapshot incomplete" >&2; exit 1; }
      mv "$tmp" "$file"; chmod 600 "$file"
      echo "C-07 snapshot: $(grep -c '^CLIENT|' "$file") client table(s) saved"
      grep '^UNCOVERED|' "$file" | sed 's/^UNCOVERED|/C-07 NOTE column not in the manifest: /' ;;
   compare)
      [ -f "$file" ] || { echo "C-07: no snapshot $file" >&2; exit 2; }
      now="$(mktemp "$dir/.c07now.XXXXXX")"
      if [ -n "$cand" ]; then grep -E '^(CLIENT\||UNCOVERED\||END\|)' "$cand" | sed 's/[[:space:]]*$//' > "$now"; else take > "$now"; fi
      grep -q '^END|' "$now" || { rm -f "$now"; echo "C-07 candidate snapshot incomplete" >&2; exit 2; }
      changed="$(python3 - "$file" "$now" <<'PY'
import sys
def load(p):
    d = {}
    for l in open(p):
        if l.startswith('CLIENT|'):
            _, t, n, h = l.strip().split('|')
            d[t] = (int(n), int(h))
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])
for t in sorted(set(a) | set(b)):
    if t not in b:
        print('C-07 CHANGED %s: table is missing now' % t)
    elif t not in a:
        print('C-07 CHANGED %s: table is new' % t)
    elif a[t] != b[t]:
        print('C-07 CHANGED %s: rows %d -> %d, hash %d -> %d' % (t, a[t][0], b[t][0], a[t][1], b[t][1]))
PY
)"
      rm -f "$now"
      if [ -n "$changed" ]; then echo "$changed"; echo "C-07 RESULT: FAIL ($(echo "$changed" | wc -l) table(s) changed)"; exit 1; fi
      echo "C-07 RESULT: PASS ($(grep -c '^CLIENT|' "$file") client table(s): rows and hashes unchanged)" ;;
   *) echo "usage: $0 snapshot|compare [label] [--file F]" >&2; exit 2 ;;
esac
