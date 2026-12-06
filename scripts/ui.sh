#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
dir=$(realpath -m "${1:-$root/out/ui}")
mkdir -p "$dir"
"$root/scripts/display.sh" timeout 50 python3 "$root/scripts/ui.py" "$dir" 2>&1 | tee "$dir/ui.log"
