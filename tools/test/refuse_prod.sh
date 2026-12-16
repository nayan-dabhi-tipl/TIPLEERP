#!/usr/bin/env bash
# refuse_prod.sh - stops a demo or test tool on a live system (Phase 10A, D-182): exit 1 when ENV_TYPE is PROD, or when the
# environment type can not be read. Usage: bash tools/test/refuse_prod.sh "<what is refused>"
# Connection: $PTL_SQLCL_CONNECTION (default TIPLERP), $PTL_SQLCL. Read only.
set -euo pipefail
what="${1:?usage: refuse_prod.sh \"<what>\"}"
case "$what" in *[!A-Za-z0-9_.\ -]*) echo "refuse_prod.sh: letters, digits, _ . - and spaces only" >&2; exit 2 ;; esac
sqlcl="${PTL_SQLCL:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
out="$(printf "whenever sqlerror exit failure\nset serveroutput on feedback off\nbegin\n   ptl_env_pkg.assert_not_prod(p_what => '%s');\n   dbms_output.put_line('PTL_NOT_PROD');\nend;\n/\nexit\n" "$what" |
   "$sqlcl" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}" 2>&1 || true)"
if ! grep -q '^PTL_NOT_PROD' <<< "$out"; then
   echo "REFUSED: $what: $(grep -m1 'ORA-' <<< "$out" || echo 'the environment type could not be read')" >&2
   exit 1
fi
