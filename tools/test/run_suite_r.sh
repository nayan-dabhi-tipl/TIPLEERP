#!/usr/bin/env bash
# run_suite_r.sh - the regression suite R in one command (DEF-03c-03: a failing test must stop the run, not hide in a log).
# Every step writes a log; tools/test/suite_gate.py judges it (exit code AND every FAIL line). The first failing step makes the
# whole run FAIL: the run stops there (default) and exits 1. Counts: a snapshot at the start, a compare at the end (counts rule).
# Usage: bash tools/test/run_suite_r.sh --selftest   (proves the stop rule, no database)
#        bash tools/test/run_suite_r.sh <label> [--keep-going] [--with-proof] [--with-lighthouse] [--only "step step ..."]
#   <label>            names the logs (~/.cache/ptl-test/suite-<label>/) and the counts snapshot (suite-<label>)
#   --keep-going       run every step and report all failures (the result is still FAIL)
#   --with-proof       also core/tools/upgrade_proof.sh (when an upgrade script was added)
#   --with-lighthouse  also tools/test/check_lighthouse.js --console (sign-in, landing, one application, 4 console screens)
#   --only "a b"       only these steps (names as printed); the gate self-test always runs first
# Data: run inside the sample fixture window (D-136): bash tools/test/fixture_window.sh open ... close; then check_demo.js.
# SQLcl: $PTL_SQLCL (26.x for the APEX steps; default the one of the VS Code extension). Connection $PTL_SQLCL_CONNECTION.
set -uo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$repo"
if [ "${1:-}" = "--selftest" ]; then
   # proves the stop rule (DEF-03c-03) without the database: a step that prints a database-style FAIL line and exits 0 must make
   # the run FAIL, stop it before the next step and exit 1; an all-PASS run must exit 0
   tmp="$(mktemp -d)"; bad=0
   printf 'set -uo pipefail\nout=%s; keep=0; only=""; failed=0; t_start=$(date +%%s)\n' "$tmp" > "$tmp/run.sh"
   sed -n '/^run_step() {/,/^}/p;/^finish() {/,/^}/p' "$0" >> "$tmp/run.sh"
   printf 'cd %s\nrun_step one printf "IV-01  PASS  a\\n"\nrun_step two printf "IV-02  FAIL  b\\n"\nrun_step three touch %s/three-ran\nfinish\n' "$repo" "$tmp" >> "$tmp/run.sh"
   bash "$tmp/run.sh" > "$tmp/out.txt" 2>&1; rc=$?
   if [ "$rc" = 1 ] && grep -q "SUITE R FAIL" "$tmp/out.txt"; then echo "PASS selftest: a FAIL line with exit 0 fails the run (exit 1)"; else echo "FAIL selftest: run did not fail (rc $rc)"; bad=1; fi
   if [ ! -e "$tmp/three-ran" ]; then echo "PASS selftest: the run stops at the failing step"; else echo "FAIL selftest: a step after the failure ran"; bad=1; fi
   printf 'set -uo pipefail\nout=%s; keep=0; only=""; failed=0; t_start=$(date +%%s)\n' "$tmp" > "$tmp/ok.sh"
   sed -n '/^run_step() {/,/^}/p;/^finish() {/,/^}/p' "$0" >> "$tmp/ok.sh"
   printf 'cd %s\nrun_step one printf "PASS a\\nSUMMARY all PASS\\n"\nfinish\n' "$repo" >> "$tmp/ok.sh"
   bash "$tmp/ok.sh" > "$tmp/ok.txt" 2>&1; rc=$?
   if [ "$rc" = 0 ] && grep -q "SUITE R PASS" "$tmp/ok.txt"; then echo "PASS selftest: an all-PASS run passes (exit 0)"; else echo "FAIL selftest: clean run failed (rc $rc)"; bad=1; fi
   rm -rf "$tmp"
   python3 tools/test/suite_gate.py --selftest | tail -1
   [ "$bad" = 0 ] && echo "SUMMARY all PASS" || echo "SUMMARY $bad FAIL"
   exit "$bad"
fi
label="${1:?usage: run_suite_r.sh <label> [--keep-going] [--with-proof] [--with-lighthouse] [--only \"steps\"]}"; shift
keep=0; proof=0; lh=0; only=""
while [ $# -gt 0 ]; do
   case "$1" in
      --keep-going) keep=1 ;;
      --with-proof) proof=1 ;;
      --with-lighthouse) lh=1 ;;
      --only) only=" ${2:?--only needs step names} "; shift ;;
      *) echo "unknown option $1" >&2; exit 2 ;;
   esac
   shift
done
export PTL_SQLCL="${PTL_SQLCL:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
conn="${PTL_SQLCL_CONNECTION:-TIPLERP}"
out="$(bash tools/test_scratch.sh dir)/suite-$label"
mkdir -p "$out"
failed=0
t_start=$(date +%s)

run_step() {   # name command...
   local name="$1"; shift
   if [ -n "$only" ] && [[ "$only" != *" $name "* ]]; then return 0; fi
   local t0 rc verdict
   t0=$(date +%s)
   # through bash -c so that a step may also be an exported function (sql_script)
   timeout 4000 bash -c '"$@"' step "$@" > "$out/$name.log" 2>&1; rc=$?
   verdict="$(python3 tools/test/suite_gate.py "$out/$name.log" "$rc")"
   printf '%-18s %-5ss %s\n' "$name" "$(( $(date +%s) - t0 ))" "$verdict"
   if [[ "$verdict" != "GATE PASS" ]]; then
      failed=$(( failed + 1 ))
      if [ "$keep" = 0 ]; then finish; fi
   fi
}

sql_script() {   # runs one database test script from its folder
   (cd core/database/tests && printf '@%s.sql\nexit\n' "$1" | "$PTL_SQLCL" -S -name "${PTL_SQLCL_CONNECTION:-TIPLERP}")
}
export -f sql_script

finish() {
   if [ -n "${counted:-}" ]; then
      bash tools/test/counts.sh compare "suite-$label" > "$out/counts.log" 2>&1
      verdict="$(python3 tools/test/suite_gate.py "$out/counts.log" $?)"
      printf '%-18s %-5ss %s\n' "counts" "0" "$verdict"
      [[ "$verdict" == "GATE PASS" ]] || failed=$(( failed + 1 ))
   fi
   echo "logs: $out   run time $(( ($(date +%s) - t_start) / 60 )) min"
   if [ "$failed" -gt 0 ]; then echo "SUITE R FAIL ($failed step(s) failed)"; exit 1; fi
   echo "SUITE R PASS"; exit 0
}

# Phase 10A (D-182): the suite makes test users and opens the sample window; never on a live system
bash tools/test/refuse_prod.sh "run_suite_r.sh" || exit 1
run_step gate_selftest python3 tools/test/suite_gate.py --selftest
bash tools/test/counts.sh snapshot "suite-$label" > "$out/counts-snapshot.log" 2>&1 && counted=1
for s in phase_01_tests phase_02_db_tests phase_03_db_tests phase_03b_core_tests module_v1_admin_tests; do run_step "$s" sql_script "$s"; done
# module-v2 (PART B, C1, D): independent of the sample data (temporary ZZ rows, rolled back or removed)
for s in module_v2_hook_tests module_v2_theme_tests module_v2_menu_tests module_v2b_brand_tests; do run_step "$s" sql_script "$s"; done
run_step check_core   bash core/tools/check_core.sh --with-snapshots --with-apps
[ "$proof" = 1 ] && run_step upgrade_proof bash core/tools/upgrade_proof.sh
run_step upgrade_core bash tools/test/check_upgrade_core.sh
run_step smoke        node tools/test/run_smoke.js
run_step access       node tools/test/check_access.js
run_step starter      node tools/test/check_starter.js
run_step landing_fit  node tools/test/check_landing_fit.js --check "suite-$label"
run_step landing_axe  node tools/test/check_landing_axe.js
run_step meta         node tools/test/check_meta.js
run_step login        node tools/test/check_login.js
run_step login_error  node tools/test/check_login_error.js
run_step identity     node tools/test/check_identity.js
run_step css_defaults node tools/test/check_css_defaults.js
[ "$lh" = 1 ] && run_step lighthouse node tools/test/check_lighthouse.js --console
# module-v1: Admin Console (STEP 5) and 7 themes x 2 modes (STEP 4). The demo check (check_demo.js) is NOT a step: suite R
# runs on the sample fixture (D-136, tools/test/fixture_window.sh open), the demo check after the window is closed.
# module-v2 PART D: check_menu_shell.js works on the client demo state (a copy of a client access user), so it also runs
# after the window is closed, together with check_demo.js.
run_step admin_console node tools/test/check_admin_console.js --crud
run_step theme_coverage node tools/test/check_theme_coverage.js
run_step new_app      python3 core/tools/test/test_new_app.py
run_step sync_apps    python3 core/tools/test/test_sync_apps.py
run_step sync_check   python3 core/tools/sync_apps.py --check --include-samples
run_step docs_links   python3 tools/check_docs_links.py
run_step rename       python3 tools/rename_module.py --dry-run
finish
