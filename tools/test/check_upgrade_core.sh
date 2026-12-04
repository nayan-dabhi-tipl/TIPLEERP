#!/usr/bin/env bash
# check_upgrade_core.sh - checks of the runner that change nothing in the database (Phase 03b T35):
#   status and "nothing pending" (twice), refusal of an edited applied script and of a planted upgrade script that breaks
#   check C-06 (in temporary copies of the sources, nothing runs), the manifest drift check (a planted file and a planted line are detected). Usage: bash tools/test/check_upgrade_core.sh
set -uo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"
scratch="$(bash "$repo/tools/test_scratch.sh" dir)/chk_upgrade"
rm -rf "$scratch"; mkdir -p "$scratch"
fail=0
ok() { echo "PASS $1"; }
bad() { echo "FAIL $1"; fail=1; }
run() { python3 "$repo/core/tools/upgrade_core.py" "$@"; }

out=$(run --status | tail -1); echo "$out" | grep -q ", 0 pending, 0 refused" && ok "status: no pending, no refused ($out)" || bad "status: $out"
for i in 1 2; do out=$(run); rc=$?; [ $rc -eq 0 ] && echo "$out" | grep -q "nothing pending" && ok "run $i: PASS nothing pending" || bad "run $i: rc=$rc $out"; done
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
python3 "$repo/core/tools/check_manifest.py" >/dev/null && ok "the repository manifest is in step with the script folders" || bad "manifest drift in the repository"
rm -r "$scratch"
exit $fail
