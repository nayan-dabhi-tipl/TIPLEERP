#!/usr/bin/env bash
# check_core_clean.sh - check C-09: the core folder holds nothing of a client (see check_core_clean.py for the rules).
# Usage: core/tools/check_core_clean.sh [--root DIR]     exit 1 on any hit, with file, line and rule.
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check_core_clean.py" "$@"
