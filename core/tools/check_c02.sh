#!/usr/bin/env bash
# check_c02.sh - check C-02: core objects depend only on ptl_, SYS, PUBLIC and APEX objects (database check).
# Usage: core/tools/check_c02.sh     Exit 0 on PASS, 1 on FAIL. Connection: $PTL_SQLCL_CONNECTION (default TIPLERP), $PTL_SQLCL.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
out=$("$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" @"$here/../database/tests/check_c02_dependencies.sql" < /dev/null 2>&1)
echo "$out" | grep "^C-02"
echo "$out" | grep -q "^C-02 RESULT: PASS" || exit 1
