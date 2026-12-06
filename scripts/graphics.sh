#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
dir=$(realpath -m "${1:-$root/out/graphics}")
mkdir -p "$dir"
"$root/scripts/ui.sh" "$dir"
python3 "$root/scripts/analyse.py" "$dir" 2>&1 | tee "$dir/analysis.log"
