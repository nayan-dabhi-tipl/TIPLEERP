#!/usr/bin/env bash
# check_c04_apps.sh - check C-04: a core import or upgrade leaves the client applications untouched (Phase 03b T40).
# Usage: core/tools/check_c04_apps.sh snapshot [label] [--apps "id id"]   export the client applications and store one hash per file
#        core/tools/check_c04_apps.sh compare  [label] [--apps "id id"] [--allow GLOB]...   export again, list every change; exit 1
# Client applications: every application of the workspace whose alias does not start with PTL- (the core applications), or the
# ids given with --apps. Each application is exported with "apex export -exptype APEXLANG" (SQLcl 26.x: $PTL_SQLCL_APEX or the
# one of the VS Code extension) into a temporary folder; every file (page, shared component, static file, ...) gets a SHA-256.
# Parts that a core change is allowed to change in a client application (for example the static files that the core build copies
# into it) are listed in core/tools/c04_allowlist.txt or given with --allow (globs on "<alias>/<path>", lower case).
# The snapshot holds names and hashes only, in ~/.cache/ptl-test/apps[-label].snap. Connection: $PTL_SQLCL_CONNECTION (TIPLERP).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
sqlcl="${PTL_SQLCL:-$HOME/oracle/dbhome/bin/sql}"
apex_sqlcl="${PTL_SQLCL_APEX:-$(ls -d "$HOME"/.vscode/extensions/oracle.sql-developer-*/dbtools/sqlcl/bin/sql 2>/dev/null | tail -1)}"
conn="${PTL_SQLCL_CONNECTION:-TIPLERP}"
mode="${1:-}"; shift || true
label=""; ids=""; allow=()
while [ $# -gt 0 ]; do
   case "$1" in
      --apps) ids="${2:?--apps needs ids}"; shift 2 ;;
      --allow) allow+=("${2:?--allow needs a glob}"); shift 2 ;;
      *) label="$1"; shift ;;
   esac
done
[ -x "$apex_sqlcl" ] || { echo "no SQLcl 26.x found (set PTL_SQLCL_APEX)" >&2; exit 2; }
dir="$(bash "$repo/tools/test_scratch.sh" dir)"
file="$dir/apps${label:+-$label}.snap"
if [ -z "$ids" ]; then
   printf "set heading off\nset feedback off\nset pagesize 0\nselect application_id from apex_applications where workspace = (select workspace from apex_applications where rownum = 1) and alias not like 'PTL-%%' order by 1;\nexit\n" > "$dir/.c04ids.sql"
   ids="$("$sqlcl" -S -name "$conn" @"$dir/.c04ids.sql" < /dev/null 2>&1 | grep -E '^[[:space:]]*[0-9]+[[:space:]]*$' | tr -d ' ' | tr '\n' ' ')"
   rm -f "$dir/.c04ids.sql"
fi
[ -n "$ids" ] || { echo "C-04: no client application found" >&2; exit 2; }

# export every client application and print "<sha256>  <alias>/<path>"
take() {
   work="$(mktemp -d "$dir/.c04work.XXXXXX")"
   local before attempt
   for id in $ids; do
      # every application must add one folder; a failed export (network error) is repeated once, then the whole take fails
      # (module-v1 STEP 6: a silently missing application made a later compare report all its files as NEW)
      before="$(find "$work" -mindepth 1 -maxdepth 1 -type d | wc -l)"
      for attempt in 1 2; do
         printf 'apex export -applicationid %s -dir %s -exptype APEXLANG\nexit\n' "$id" "$work" > "$work/.exp.sql"
         "$apex_sqlcl" -S -name "$conn" @"$work/.exp.sql" < /dev/null > "$work/.exp.log" 2>&1
         [ "$(find "$work" -mindepth 1 -maxdepth 1 -type d | wc -l)" -gt "$before" ] && break
         if [ "$attempt" = 2 ]; then
            echo "C-04: export of application $id failed twice" >&2; rm -r "$work"; return 1
         fi
      done
   done
   rm -f "$work/.exp.sql" "$work/.exp.log"
   # generated timestamps would be normalised here (the export of APEXLANG holds none: two exports are byte-identical)
   ( cd "$work" && find . -type f | sed 's#^\./##' | sort | while read -r f; do printf '%s  %s\n' "$(sha256sum "$f" | cut -d' ' -f1)" "$f"; done )
   rm -r "$work"
}
kind() {
   case "$1" in
      */pages/*) echo page ;;
      */shared-components/static-files/*) echo static-file ;;
      */shared-components/*) echo shared-component ;;
      *) echo other ;;
   esac
}
case "$mode" in
   snapshot)
      tmp="$(mktemp "$dir/.c04.XXXXXX")"; take > "$tmp"
      [ -s "$tmp" ] || { rm -f "$tmp"; echo "C-04 snapshot is empty" >&2; exit 1; }
      mv "$tmp" "$file"; chmod 600 "$file"
      echo "C-04 snapshot: $(wc -l < "$file") file(s) of application(s) $ids ($(grep -c '/pages/' "$file") page(s), $(grep -c '/shared-components/' "$file") shared component / static file(s))" ;;
   compare)
      [ -f "$file" ] || { echo "C-04: no snapshot $file" >&2; exit 2; }
      now="$(mktemp "$dir/.c04now.XXXXXX")"; take > "$now"
      [ -s "$now" ] || { rm -f "$now"; echo "C-04: the export is empty" >&2; exit 2; }
      allow_file="$here/c04_allowlist.txt"
      changes="$(python3 - "$file" "$now" "$allow_file" "${allow[@]:-}" <<'PY'
import fnmatch, sys
def load(p):
    d = {}
    for l in open(p):
        h, _, n = l.rstrip('\n').partition('  ')
        if n:
            d[n] = h
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])
globs = [g for g in sys.argv[4:] if g]
try:
    globs += [l.strip() for l in open(sys.argv[3]) if l.strip() and not l.lstrip().startswith('#')]
except OSError:
    pass
def kind(n):
    return 'page' if '/pages/' in n else 'static-file' if '/shared-components/static-files/' in n else 'shared-component' if '/shared-components/' in n else 'other'
for n in sorted(set(a) | set(b)):
    if any(fnmatch.fnmatch(n.lower(), g) for g in globs):
        continue
    what = 'removed' if n not in b else 'new' if n not in a else 'changed' if a[n] != b[n] else None
    if what:
        print('C-04 %-8s %-16s %s' % (what.upper(), kind(n), n))
PY
)"
      rm -f "$now"
      if [ -n "$changes" ]; then echo "$changes"; echo "C-04 RESULT: FAIL ($(echo "$changes" | wc -l) file(s) differ)"; exit 1; fi
      echo "C-04 RESULT: PASS (every file of application(s) $ids unchanged: $(wc -l < "$file") file(s))" ;;
   *) echo "usage: $0 snapshot|compare [label] [--apps \"id id\"] [--allow GLOB]..." >&2; exit 2 ;;
esac
