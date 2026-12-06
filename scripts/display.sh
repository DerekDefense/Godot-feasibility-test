#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
mkdir -p /tmp
run_dir=$(mktemp -d "$root/.tools/x11.XXXXXXXX")
server=
cleanup() {
    if [[ -n $server ]]; then
        kill "$server" 2>/dev/null || true
        wait "$server" 2>/dev/null || true
    fi
    rm -rf "$run_dir"
}
trap cleanup EXIT
export XAUTHORITY="$run_dir/auth"
touch "$XAUTHORITY"
chmod 600 "$XAUTHORITY"
number=$((100 + RANDOM % 1000))
transport=(-nolisten tcp)
export DISPLAY=":$number"
if ! python3 - "$run_dir/socket" <<'PY'
import socket
import sys
try:
    with socket.socket(socket.AF_UNIX) as listener:
        listener.bind(sys.argv[1])
except OSError:
    sys.exit(1)
PY
then
    echo 'Unix socket unavailable. Using authenticated X11 over TCP inside the cloud sandbox.'
    transport=(-nolisten local -nolisten unix -listen tcp)
    export DISPLAY="127.0.0.1:$number"
fi
xauth -q add "$DISPLAY" MIT-MAGIC-COOKIE-1 "$(mcookie)"
Xvfb ":$number" -screen 0 1024x768x24 -auth "$XAUTHORITY" -noreset "${transport[@]}" \
    >"$run_dir/xvfb.log" 2>&1 &
server=$!
ready=false
for ((attempt=0; attempt<100; attempt++)); do
    kill -0 "$server" 2>/dev/null || break
    if xdpyinfo >/dev/null 2>&1; then
        ready=true
        break
    fi
    sleep 0.05
done
if [[ $ready == false ]]; then
    tail -n 30 "$run_dir/xvfb.log" >&2
    echo 'BLOCKED: Xvfb did not start' >&2
    exit 1
fi
"$@"
