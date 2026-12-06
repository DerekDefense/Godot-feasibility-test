#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
dir=$(realpath -m "${1:-$root/out/logic}")
mkdir -p "$dir"
for test in rig studio_logic; do
    args=()
    if [[ $test == studio_logic ]]; then args=(-- "$dir/logic-export.png"); fi
    timeout 20 "$godot" --headless --path "$root/app" --script "tests/$test.gd" "${args[@]}" \
        2>&1 | tee "$dir/$test.log"
    if rg -q 'SCRIPT ERROR|^ERROR:' "$dir/$test.log"; then
        echo "FAIL: Godot runtime errors in $test" >&2
        exit 1
    fi
done
