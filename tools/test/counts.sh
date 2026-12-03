#!/usr/bin/env bash
# counts.sh - row-count rule (D-102): snapshot and compare of dcm_/ptl_ tables, objects and invalid objects.
# Usage: bash tools/test/counts.sh snapshot <label>   write ~/.cache/ptl-test/<label>.counts (mode 600)
#        bash tools/test/counts.sh compare  <label>   print every difference, exit 1 on any
# The snapshot holds rows and a data hash per table (tools/backup/baseline_counts.sql), read-only.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
cmd="${1:-}"; label="${2:-}"
case "${label}" in ''|*[!A-Za-z0-9_-]*) echo "usage: $0 snapshot|compare <label> (letters, digits, _ -)" >&2; exit 2 ;; esac
dir="$(bash "${here}/../test_scratch.sh" dir)"
file="${dir}/${label}.counts"
take() {
   "${sqlcl}" -S -name TIPLERP @"${here}/../backup/baseline_counts.sql" | sed 's/[[:space:]]*$//' | grep -v '^$'
}
case "${cmd}" in
   snapshot)
      tmp="$(mktemp "${dir}/.snap.XXXXXX")"
      take > "${tmp}"
      grep -q '^APEX APPLICATIONS:' "${tmp}" || { rm -f "${tmp}"; echo "snapshot incomplete" >&2; exit 1; }
      mv "${tmp}" "${file}"; chmod 600 "${file}"
      echo "snapshot ${label}: $(grep -c ' | ' "${file}") lines saved" ;;
   compare)
      [ -f "${file}" ] || { echo "no snapshot ${label}" >&2; exit 2; }
      now="$(mktemp "${dir}/.now.XXXXXX")"
      take > "${now}"
      if diff -u --label "before:${label}" --label "after" "${file}" "${now}"; then
         echo "compare ${label}: no difference"; rm -f "${now}"
      else
         rm -f "${now}"; echo "compare ${label}: DIFFERENCES FOUND" >&2; exit 1
      fi ;;
   *) echo "usage: $0 snapshot|compare <label>" >&2; exit 2 ;;
esac
