#!/usr/bin/env bash
# check_upgrade_core.sh - checks of the runner that change nothing in the database (Phase 03b T35):
#   status and "nothing pending" (twice), refusal of an edited applied script and of a planted upgrade script that breaks
#   check C-06 (in temporary copies of the sources, nothing runs), the manifest drift check (a planted file and a planted line are detected).
#   Phase 03c (DEF-03c-01): the classification rules on made-up rows (a class code file that goes back to an older text is
#   pending again), a changed package file is pending in a copy, and --mark-rolled-back refuses what it must (it reads only).
#   Usage: bash tools/test/check_upgrade_core.sh
set -uo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"
scratch="$(bash "$repo/tools/test_scratch.sh" dir)/chk_upgrade"
rm -rf "$scratch"; mkdir -p "$scratch"
fail=0
ok() { echo "PASS $1"; }
bad() { echo "FAIL $1"; fail=1; }
run() { python3 "$repo/core/tools/upgrade_core.py" "$@"; }

out=$(run --status | tail -1)
if echo "$out" | grep -q ", 0 pending, 0 refused"; then
   ok "status: no pending, no refused ($out)"
   for i in 1 2; do out=$(run); rc=$?; [ $rc -eq 0 ] && echo "$out" | grep -q "nothing pending" && ok "run $i: PASS nothing pending" || bad "run $i: rc=$rc $out"; done
else
   # module-v1 STEP 2: never run the real runner here when something is pending (that would apply it to the database)
   bad "status: $out (pending scripts: apply them with upgrade_core.py first; the two real runs were skipped)"
fi
mkdir -p "$scratch/a/core"; cp -r "$repo/core/database" "$scratch/a/core/database"
echo "-- edited after it was applied" >> "$scratch/a/core/database/ddl/tables/ptl_app.sql"
out=$(run --root "$scratch/a"); rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -q "REFUSED ddl/tables/ptl_app.sql" && echo "$out" | grep -q "nothing was run" && ok "an edited applied script is refused (exit 2, nothing run)" || bad "refusal: rc=$rc $out"
mkdir -p "$scratch/l/core"; cp -r "$repo/core/database" "$scratch/l/core/database"
printf -- '-- module_version: 1.0.2\ndrop table ptl_app;\n' > "$scratch/l/core/database/upgrade/0002_planted_drop.sql"
out=$(run --root "$scratch/l"); rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -q "REFUSED C-06" && echo "$out" | grep -q "nothing was run" && ok "a planted upgrade script with drop table is refused by the lint (exit 2, nothing run)" || bad "lint refusal: rc=$rc $out"
mkdir -p "$scratch/b/core"; cp -r "$repo/core/database" "$scratch/b/core/database"
echo "-- planted" > "$scratch/b/core/database/data/zz_planted.sql"
python3 "$repo/core/tools/check_manifest.py" --root "$scratch/b" >/dev/null; [ $? -eq 1 ] && ok "a script file that is not in the manifest is detected" || bad "planted file not detected"
cp "$repo/core/database/baseline/manifest.txt" "$scratch/b/core/database/baseline/manifest.txt"; rm "$scratch/b/core/database/data/zz_planted.sql"
printf 'SEED\tonce\tdata/zz_missing.sql\n' >> "$scratch/b/core/database/baseline/manifest.txt"
python3 "$repo/core/tools/check_manifest.py" --root "$scratch/b" >/dev/null; [ $? -eq 1 ] && ok "a manifest line without a file is detected" || bad "planted line not detected"
out=$(python3 "$repo/tools/test/check_upgrade_classify.py"); [ $? -eq 0 ] && ok "classification rules ($(echo "$out" | grep -c '^PASS') cases, incl. rollback of class code)" || { echo "$out" | grep '^FAIL'; bad "classification rules"; }
out=$(python3 "$repo/core/tools/test/test_theme_data.py"); [ $? -eq 0 ] && ok "theme migration and C-07 declared-table checks" || { echo "$out"; bad "theme migration and C-07 checks"; }
mkdir -p "$scratch/c/core"; cp -r "$repo/core/database" "$scratch/c/core/database"
echo "-- changed text" >> "$scratch/c/core/database/packages/ptl_session_pkg.pkb"
out=$(run --root "$scratch/c" --status); echo "$out" | grep -q "^pending .*packages/ptl_session_pkg.pkb" && echo "$out" | tail -1 | grep -q ", 1 pending, 0 refused" && ok "a changed class code file is pending (and nothing else)" || bad "changed code file: $(echo "$out" | tail -1)"
now=$(sha256sum "$repo/core/database/packages/ptl_session_pkg.pkb" | cut -c1-64)
out=$(run --mark-rolled-back "packages/ptl_session_pkg.pkb:$now"); [ $? -eq 2 ] && echo "$out" | grep -q "text of the file now" && ok "--mark-rolled-back refuses the current text" || bad "mark current: $out"
out=$(run --mark-rolled-back "packages/ptl_session_pkg.pkb:abc"); [ $? -eq 2 ] && echo "$out" | grep -q "full SHA-256" && ok "--mark-rolled-back refuses a short checksum" || bad "mark short: $out"
out=$(run --mark-rolled-back "upgrade/0001_add_portal_base_url.sql:$now"); [ $? -eq 2 ] && echo "$out" | grep -q "not a class code script" && ok "--mark-rolled-back refuses a class once script" || bad "mark once: $out"
out=$(run --mark-rolled-back "packages/ptl_session_pkg.pkb:$(printf '0%.0s' $(seq 64))"); [ $? -eq 2 ] && echo "$out" | grep -q "never applied" && ok "--mark-rolled-back refuses a version that was never applied" || bad "mark never: $out"
python3 "$repo/core/tools/check_manifest.py" >/dev/null && ok "the repository manifest is in step with the script folders" || bad "manifest drift in the repository"
rm -r "$scratch"
exit $fail
