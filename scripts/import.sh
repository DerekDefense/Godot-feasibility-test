#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
timeout 45 "$godot" --headless --path "$root/app" --editor --import
