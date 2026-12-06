#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
base=https://raw.githubusercontent.com/godotengine/godot/4.6.3-stable
mkdir -p .tools/docs
classes=(Skeleton3D Skin MeshInstance3D BoneAttachment3D AnimationPlayer Animation Camera3D
    SubViewport SubViewportContainer GLTFDocument GLTFState Image ImageTexture Control
    InputEvent InputEventMouseButton InputEventMouseMotion InputEventScreenTouch InputEventScreenDrag)
printf '%s\n' "${classes[@]}" | xargs -P 8 -I CLASS sh -ec '
    dest=".tools/docs/CLASS.xml"
    if [ ! -s "$dest" ]; then
        case CLASS in
            GLTFDocument|GLTFState) folder=modules/gltf/doc_classes ;;
            *) folder=doc/classes ;;
        esac
        if ! curl -fsSL --retry 2 --max-time 40 "$1/$folder/CLASS.xml" -o "$dest.part"; then
            echo "BLOCKED: could not download exact-version documentation for CLASS" >&2
            exit 1
        fi
        mv "$dest.part" "$dest"
    fi
' sh "$base"
python3 - "${classes[@]}" <<'PY'
import sys
import xml.etree.ElementTree as ET
for name in sys.argv[1:]:
    root = ET.parse(f".tools/docs/{name}.xml").getroot()
    if root.attrib["name"] != name:
        raise ValueError(name)
print(f"Validated {len(sys.argv) - 1} Godot 4.6.3 class references")
PY
