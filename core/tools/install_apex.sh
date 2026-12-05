#!/usr/bin/env bash
# install_apex.sh - renders the core applications for an id base, validates and imports them in order (Phase 03b T27).
# Usage:  core/tools/install_apex.sh --base N [--samples] [--validate-only] [--dry-run]
#   --base N          application id base (default 1100): master N, portal N+1, admin N+2, starter N+3, demo N+10, N+12 (D-078)
#   --samples         also install the demo applications (DEMO-FIN, DEMO-INV)
#   --validate-only   validate every rendered application, import nothing
#   --dry-run         print what would run, run nothing
# Order: master, demo applications, portal (the master first, D-029). Every import goes through tools/apex_import.sh, which
# refuses an id that is not listed in tools/apex_allowed_ids.txt: add the range of a new base there first (and say why in the
# work log). SQLcl 26.x is needed (PTL_SQLCL). Output of the render: build/apex/ (ignored by git).
set -euo pipefail
repo="$(cd "$(dirname "$0")/../.." && pwd)"
base=1100; samples=0; flags=()
while [ $# -gt 0 ]; do
   case "$1" in
      --base) base="${2:?--base needs a number}"; shift 2 ;;
      --samples) samples=1; shift ;;
      --validate-only|--dry-run) flags+=("$1"); shift ;;
      *) echo "install_apex.sh: unknown option $1" >&2; exit 2 ;;
   esac
done
case "$base" in ''|*[!0-9]*) echo "install_apex.sh: base must be a number" >&2; exit 2 ;; esac
render=(python3 "$repo/core/tools/render_apex.py" --base "$base" --out build/apex)
[ "$samples" = 1 ] && render+=(--samples)
( cd "$repo" && "${render[@]}" )
# the starter (base + 3, Phase 03c T11) subscribes to the master like the business applications; never in ptl_app
order=(ptl-master ptl-starter)
[ "$samples" = 1 ] && order+=(demo-fin demo-inv)
order+=(ptl-portal)
declare -A off=( [ptl-master]=0 [ptl-portal]=1 [ptl-starter]=3 [demo-fin]=10 [demo-inv]=12 )
for name in "${order[@]}"; do
   id=$(( base + off[$name] ))
   echo "== $name (id $id)"
   "$repo/tools/apex_import.sh" "$id" "$repo/build/apex/$name" "${flags[@]}"
done
echo "install_apex finished (base $base)"
