#!/usr/bin/env bash
# upgrade_proof.sh - the upgrade proof with client data present (see upgrade_proof.py).
# Usage: core/tools/upgrade_proof.sh [--cleanup]
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/upgrade_proof.py" "$@"
