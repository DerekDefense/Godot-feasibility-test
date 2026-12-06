#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
cd "$root"
dir=$(realpath -m "${1:-out/gate}")
mkdir -p "$dir"
exec > >(tee "$dir/gate.log") 2>&1
cat /etc/os-release
uname -m
"$godot" --version
timeout 30 "$godot" --headless --path gate --editor --import
timeout 20 "$godot" --headless --path gate --script probe.gd
for run in 1 2; do
    "$root/scripts/display.sh" timeout 30 "$godot" --display-driver x11 --audio-driver Dummy \
        --resolution 480x360 --path gate --script probe.gd -- "$dir/probe-$run.png"
done
python3 - "$dir" <<'PY'
from pathlib import Path
from PIL import Image
import sys

for path in sorted(Path(sys.argv[1]).glob("probe-*.png")):
    image = Image.open(path).convert("RGB")
    if image.size != (480, 360):
        raise ValueError(f"FAIL: unexpected gate screenshot size {image.size}")
    mask = image.point(lambda channel: int(channel > 150) * 255).getchannel("R")
    count = mask.histogram()[255]
    box = mask.getbbox()
    if not (2500 < count < 9000 and box[0] < 240 < box[2] and box[1] < 180 < box[3]):
        raise ValueError(f"FAIL: gate box coverage: {count}, {box}")
    red, green, blue = image.getpixel((240, 180))
    if not (red > 180 and green < 100 and blue < 80):
        raise ValueError(f"FAIL: gate centre colour {(red, green, blue)}")
    print(f"PASS {path.name}: {count} red pixels, bounding box {box}")
PY
