#!/usr/bin/env bash
# check_core.sh - runs the checks C-01 to C-09 of the core one after the other and prints one line per check (Phase 03b T46).
# Usage: core/tools/check_core.sh [--with-snapshots] [--with-apps]
#   (default)          the static checks and the read-only database checks:
#                      C-01 static scan, C-02 dependencies, C-05 registry, C-06 lint, manifest, C-09 core clean, the self-test of
#                      C-01 and C-06 (12 fixtures); C-08 hooks is not built yet (Phase 05, D-127) and is reported as SKIPPED
#   --with-snapshots   also C-03 and C-07: snapshot, runner (must find nothing pending), compare
#   --with-apps        also C-04: export of the client applications before and after (SQLcl 26.x, several minutes)
# Exit 1 when a check fails. Nothing is changed in the database.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
snap=0; apps=0
for a in "$@"; do case "$a" in --with-snapshots) snap=1 ;; --with-apps) apps=1 ;; *) echo "check_core.sh: unknown option $a" >&2; exit 2 ;; esac; done
fail=0
run() {   # run <id> <command...>
   local id="$1"; shift
   local out rc
   out="$("$@" 2>&1)"; rc=$?
   if [ $rc -eq 0 ]; then echo "PASS $id  $(printf '%s\n' "$out" | tail -1)"; else echo "FAIL $id  $(printf '%s\n' "$out" | tail -3 | tr '\n' ' ')"; fail=1; fi
}
run C-01 python3 "$here/check_c01_static.py"
run C-02 bash "$here/check_c02.sh"
run C-05 bash "$here/check_registry.sh"
run C-06 python3 "$here/check_c06_lint.py"
run manifest python3 "$here/check_manifest.py"
run C-09 bash "$here/check_core_clean.sh"
run selftest python3 "$here/test/selftest_c01_c06.py"
echo "SKIPPED C-08  hook allow-list: no hook registry yet (Phase 05, D-127)"
if [ $snap -eq 1 ]; then
   lbl="core$$"
   bash "$here/check_c03.sh" snapshot "$lbl" >/dev/null 2>&1; bash "$here/check_c07.sh" snapshot "$lbl" >/dev/null 2>&1
   run runner python3 "$here/upgrade_core.py" --connection "${PTL_SQLCL_CONNECTION:-TIPLERP}"
   run C-03 bash "$here/check_c03.sh" compare "$lbl"
   run C-07 bash "$here/check_c07.sh" compare "$lbl"
fi
if [ $apps -eq 1 ]; then
   lbl="core$$"
   bash "$here/check_c04_apps.sh" snapshot "$lbl" >/dev/null 2>&1
   run C-04 bash "$here/check_c04_apps.sh" compare "$lbl"
fi
[ $fail -eq 0 ] && echo "check_core: all checks PASS" || echo "check_core: FAILED"
exit $fail
