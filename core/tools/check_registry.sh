#!/usr/bin/env bash
# check_registry.sh - check C-05: every ptl_ table is in core/database/ptl_table_owner.csv and the registry has no stale
# entry (see check_registry.py). Usage: core/tools/check_registry.sh [--registry FILE] [--tables FILE]
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check_registry.py" "$@"
