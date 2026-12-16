#!/usr/bin/env bash
# fixture_window.sh - the reversible sample fixture window of D-136 (module-v1 STEP 6): suite R proves the product code on
# the sample dataset, while DEV normally holds the client demo. Before this script the window was opened by hand.
# Usage: bash tools/test/fixture_window.sh open | close | status | imports
#   open    refuses when a window is already open or an id is taken; records the active client applications in
#           ~/.cache/ptl-test/fixture-window.state (mode 600); samples active (samples/demo/reactivate_samples.sql);
#           those client applications inactive; DEMO-FIN imported at 1138 and DEMO-INV at 1139 (free ids of the business
#           range since module-v1 STEP 3, so tools/apex_allowed_ids.txt does not change)
#   close   removes 1138 and 1139 only when their alias is DEMO-FIN / DEMO-INV; samples inactive (deactivate_samples.sql);
#           exactly the recorded client applications active again; the state file is removed. Then run check_demo.js.
#   status  prints the state, changes nothing
#   imports finishes an open whose two imports failed (data toggles already done)
# Row counts are equal after close; the hashes of ptl_app and ptl_user differ only in the audit columns of the toggles
# (accepted in D-136). Connection: $PTL_SQLCL_CONNECTION (default TIPLERP), $PTL_SQLCL.
set -euo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$repo"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
# the APEX imports need SQLcl 26.x (the one of the VS Code extension, as in run_suite_r.sh)
apex_sqlcl="${PTL_SQLCL_APEX:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
conn="${PTL_SQLCL_CONNECTION:-TIPLERP}"
state="$(bash tools/test_scratch.sh dir)/fixture-window.state"
# the ids come from the sample ptl-app.json files (1138 and 1139 since module-v2 PART C2: they never collide with a
# client application of the demo, which uses 1110 to 1122)
json_id() { python3 -c 'import json,sys; print(int(json.load(open(sys.argv[1]))["id"]))' "$1"; }
fin_id="$(json_id samples/demo/apex/demo-fin/ptl-app.json)"; inv_id="$(json_id samples/demo/apex/demo-inv/ptl-app.json)"

sql() { printf '%s\nexit\n' "$1" | "$sqlcl" -S -name "$conn"; }
query() {   # one value per line, no heading
   sql "set heading off feedback off pagesize 0 trimspool on
$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$' || true
}
alias_of() { query "select alias from apex_applications where application_id = $1;"; }
in_list() { local s="" c; for c in "$@"; do s="${s:+$s,}'$c'"; done; echo "$s"; }
remove_app() {   # id expected-alias
   local a; a="$(alias_of "$1")"
   if [ -z "$a" ]; then echo "application $1 not installed"; return 0; fi
   [ "$a" = "$2" ] || { echo "REFUSED: application $1 has alias $a, expected $2; nothing removed" >&2; exit 1; }
   sql "begin
   apex_application_install.set_workspace('TIPLERP');
   wwv_flow_imp.remove_application(p_application_id => $1);
   commit;
end;
/" > /dev/null
   [ -z "$(alias_of "$1")" ] || { echo "FAIL: application $1 still installed" >&2; exit 1; }
   echo "removed application $1 ($2)"
}

import_app() {   # id folder; skipped when the application is already there (a repeated open after a failed import)
   [ -n "$(alias_of "$1")" ] && { echo "application $1 already installed"; return 0; }
   [ -x "$apex_sqlcl" ] || { echo "FAIL: no SQLcl 26.x found (set PTL_SQLCL_APEX); run close to undo" >&2; exit 1; }
   PTL_SQLCL="$apex_sqlcl" bash tools/apex_import.sh "$1" "$2"
}

case "${1:-}" in
   imports)   # finish an open whose imports failed (the state file exists, the data toggles are done)
      [ -e "$state" ] || { echo "REFUSED: no open window" >&2; exit 1; }
      import_app $fin_id samples/demo/apex/demo-fin
      import_app $inv_id samples/demo/apex/demo-inv
      [ "$(alias_of $fin_id)" = "DEMO-FIN" ] && [ "$(alias_of $inv_id)" = "DEMO-INV" ] || { echo "FAIL: imports not found" >&2; exit 1; }
      echo "window OPEN: DEMO-FIN $fin_id, DEMO-INV $inv_id"
      ;;
   open)
      bash tools/test/refuse_prod.sh "fixture_window.sh" || exit 1   # Phase 10A (D-182)
      [ ! -e "$state" ] || { echo "REFUSED: a window is already open ($state); close it first" >&2; exit 1; }
      for id in $fin_id $inv_id; do
         [ -z "$(alias_of "$id")" ] || { echo "REFUSED: application id $id is taken" >&2; exit 1; }
      done
      mapfile -t codes < <(query "select a.app_code from ptl_app a
 where a.is_active = 'Y' and a.apex_app_alias not like 'DEMO-%' order by a.app_code;")
      [ "${#codes[@]}" -gt 0 ] || { echo "REFUSED: no active client application (is the window open already?)" >&2; exit 1; }
      for c in "${codes[@]}"; do [[ "$c" =~ ^[A-Z0-9_]+$ ]] || { echo "REFUSED: unexpected code $c" >&2; exit 1; }; done
      printf '%s\n' "${codes[@]}" > "$state"; chmod 600 "$state"
      (cd samples/demo && printf '@reactivate_samples.sql\nexit\n' | "$sqlcl" -S -name "$conn") > /dev/null
      sql "update ptl_app a set a.is_active = 'N' where a.app_code in ($(in_list "${codes[@]}"));
commit;" > /dev/null
      import_app $fin_id samples/demo/apex/demo-fin
      import_app $inv_id samples/demo/apex/demo-inv
      [ "$(alias_of $fin_id)" = "DEMO-FIN" ] && [ "$(alias_of $inv_id)" = "DEMO-INV" ] ||
         { echo "FAIL: imports not found; run close to undo" >&2; exit 1; }
      echo "window OPEN: samples active, ${#codes[@]} client application(s) inactive, DEMO-FIN $fin_id, DEMO-INV $inv_id"
      ;;
   close)
      [ -e "$state" ] || { echo "REFUSED: no open window ($state missing)" >&2; exit 1; }
      mapfile -t codes < "$state"
      for c in "${codes[@]}"; do [[ "$c" =~ ^[A-Z0-9_]+$ ]] || { echo "REFUSED: unexpected code $c in $state" >&2; exit 1; }; done
      remove_app $fin_id DEMO-FIN
      remove_app $inv_id DEMO-INV
      (cd samples/demo && printf '@deactivate_samples.sql\nexit\n' | "$sqlcl" -S -name "$conn") > /dev/null
      sql "update ptl_app a set a.is_active = 'Y' where a.app_code in ($(in_list "${codes[@]}"));
commit;" > /dev/null
      n="$(query "select count(*) from ptl_app a where a.is_active = 'Y' and a.app_code in ($(in_list "${codes[@]}"));")"
      [ "$n" = "${#codes[@]}" ] || { echo "FAIL: $n of ${#codes[@]} client applications active; state kept" >&2; exit 1; }
      rm -f "$state"
      echo "window CLOSED: samples inactive, $n client application(s) active, $fin_id and $inv_id removed; now run check_demo.js"
      ;;
   status)
      if [ -e "$state" ]; then echo "window OPEN ($(wc -l < "$state") client application(s) recorded)"; else echo "window closed"; fi
      query "select 'active apps: client ' || sum(case when apex_app_alias not like 'DEMO-%' then 1 else 0 end)
       || ', sample ' || sum(case when apex_app_alias like 'DEMO-%' then 1 else 0 end) from ptl_app where is_active = 'Y';"
      echo "$fin_id: $(alias_of $fin_id)   $inv_id: $(alias_of $inv_id)"
      ;;
   *) echo "usage: $0 open|close|status|imports" >&2; exit 2 ;;
esac
