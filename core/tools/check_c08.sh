#!/usr/bin/env bash
# check_c08.sh - check C-08: enabled client hooks valid, dynamic SQL only in ptl_hook_pkg (database check).
# Usage: core/tools/check_c08.sh     Exit 0 on PASS, 1 on FAIL. Connection: $PTL_SQLCL_CONNECTION (default TIPLERP), $PTL_SQLCL.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
out=$("$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" @"$here/../database/tests/check_c08_hooks.sql" < /dev/null 2>&1)
echo "$out" | grep "^C-08"
echo "$out" | grep -q "^C-08 RESULT: PASS" || exit 1
