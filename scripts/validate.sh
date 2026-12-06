#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
for command in Xvfb xauth mcookie xdpyinfo glxinfo.x86_64-linux-gnu xdotool import timeout git python3 rg; do
    if ! command -v "$command" >/dev/null; then
        echo "BLOCKED: missing $command. Run ./scripts/setup.sh and check README host prerequisites." >&2
        exit 1
    fi
done
if [[ ! -x $godot ]]; then
    echo 'BLOCKED: pinned Godot binary missing. Run ./scripts/setup.sh.' >&2
    exit 1
fi
version=$("$godot" --version)
if [[ $version != 4.6.3.stable.official.7d41c59c4 ]]; then
    echo "BLOCKED: expected pinned Godot 4.6.3, found $version" >&2
    exit 1
fi
cat /etc/os-release
uname -m
printf '%s\n' "$version"
xdotool --version
if ! python3 -c 'import sys, PIL; print("Python", sys.version.split()[0], "| Pillow", PIL.__version__)'; then
    echo 'BLOCKED: install Pillow for the selected python3 (see README).' >&2
    exit 1
fi
"$root/scripts/display.sh" bash -ec '
    xdpyinfo | sed -n "/X.Org version:/p; /dimensions:/p; /depth of root window:/p"
    glxinfo.x86_64-linux-gnu -B
'
