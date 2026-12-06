#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
cd "$root"
mkdir -p out
dir=$(realpath -m "${1:-out/run-$(date -u +%Y%m%dT%H%M%SZ)-$$}")
mkdir -p "$dir"
start=$(date +%s%N)
stage=initialization
report_exit() {
    local status=$?
    local end
    end=$(date +%s%N)
    awk -v start="$start" -v end="$end" -v status="$status" -v stage="$stage" \
        'BEGIN { printf "Verification: %s, %.3f s, stage %s, exit %d\n", (status ? "INCOMPLETE" : "PASS"), (end-start)/1e9, stage, status }'
    printf 'Diagnostics: %s\n' "$dir"
}
trap report_exit EXIT
exec > >(tee "$dir/verify.log") 2>&1

run() {
    stage="$1"
    shift
    local began status ended
    began=$(date +%s%N)
    printf '\n[%s]\n' "$stage"
    status=0
    "$@" 2>&1 | tee "$dir/$stage.log" || status=$?
    ended=$(date +%s%N)
    awk -v stage="$stage" -v start="$began" -v end="$ended" \
        'BEGIN { printf "%s duration: %.3f s\n", stage, (end-start)/1e9 }'
    if ((status)); then
        printf '%s exited %s. See %s/%s.log\n' "$stage" "$status" "$dir" "$stage"
    fi
    return "$status"
}

run environment scripts/validate.sh
run gate scripts/gate.sh "$dir/gate"
run docs scripts/docs.sh
run import scripts/import.sh
if rg -q 'SCRIPT ERROR|^ERROR:' "$dir/import.log"; then
    echo 'FAIL: project import emitted a Godot error'
    exit 1
fi
run logic scripts/logic.sh "$dir/logic"
run graphics scripts/graphics.sh "$dir/graphics"
run negative python3 scripts/negative.py "$dir/negative"
printf '\n[retest after negative controls]\n'
run retest-logic scripts/logic.sh "$dir/retest-logic"
run retest-graphics scripts/graphics.sh "$dir/retest-graphics"
stage=complete
