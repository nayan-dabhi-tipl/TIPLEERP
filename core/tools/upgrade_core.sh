#!/usr/bin/env bash
# upgrade_core.sh - the one runner for a fresh install and an upgrade of the core database (see upgrade_core.py).
# Usage: core/tools/upgrade_core.sh [--status | --dry-run | --adopt-baseline] [--connection NAME] [--root DIR]
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/upgrade_core.py" "$@"
