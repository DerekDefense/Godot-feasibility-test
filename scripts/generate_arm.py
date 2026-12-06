#!/usr/bin/env python3
"""Generate the original two-joint arm directly as glTF 2.0 binary."""
import json
import math
from pathlib import Path
import struct

output = Path(__file__).resolve().parents[1] / "app/assets/arm.glb"
data = bytearray()
views = []
accessors = []


def accessor(code, component_type, shape, values, bounds=False):
    data.extend(b"\0" * (-len(data) % 4))
    raw = b"".join(struct.pack("<" + code * len(value), *value) for value in values)
    views.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(raw)})
    data.extend(raw)
    item = {
        "bufferView": len(views) - 1, "componentType": component_type,
        "count": len(values), "type": shape,
    }
    if bounds:
        item.update(min=list(map(min, zip(*values))), max=list(map(max, zip(*values))))
    accessors.append(item)
    return len(accessors) - 1


def segment(rings, joint, material, y_offset=0, z_offset=0):
    """Build octagonal rings. Face tint distinguishes facets even in unlit rendering."""
    vertices = [
        (x, y_offset + ry * math.cos(i * math.tau / 8 + math.pi / 8),
         z_offset + rz * math.sin(i * math.tau / 8 + math.pi / 8))
        for x, ry, rz in rings for i in range(8)
    ]
    positions, colors = [], []

    def face(indices, tint):
        positions.extend(vertices[index] for index in indices)
        colors.extend([(tint, tint, tint)] * len(indices))

    for ring in range(len(rings) - 1):
        for side, tint in enumerate((1, .84, .69, .62, .74, .83, .92, 1)):
            a = 8 * ring + side
            b = 8 * ring + (side + 1) % 8
            face((a, b, b + 8, a, b + 8, a + 8), tint)
    cap = len(vertices) - 8
    for i in range(1, 7):
        face((0, i + 1, i), .72)
        face((cap, cap + i, cap + i + 1), .88)

    count = len(positions)
    return {
        "attributes": {
            "POSITION": accessor("f", 5126, "VEC3", positions, bounds=True),
            "COLOR_0": accessor("f", 5126, "VEC3", colors),
            "JOINTS_0": accessor("H", 5123, "VEC4", [(joint, 0, 0, 0)] * count),
            "WEIGHTS_0": accessor("f", 5126, "VEC4", [(1., 0., 0., 0.)] * count),
        },
        "material": material,
    }


def inverse_bind_x(x):
    return (1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, -x, 0, 0, 1)


primitives = [
    segment([(-1.16, .23, .24), (-1.04, .31, .30), (-.76, .28, .27),
             (-.17, .20, .21), (-.01, .14, .15)], 0, 0),
    segment([(-.21, .13, .13), (-.12, .235, .23), (.10, .235, .23),
             (.21, .135, .14)], 0, 2),
    segment([(-.13, .13, .15), (.055, .225, .19), (.28, .205, .18),
             (.76, .125, .11), (.83, .115, .10)], 1, 1),
    segment([(.73, .115, .10), (.85, .17, .115), (1.06, .14, .11),
             (1.24, .085, .085)], 1, 1, -.045, .025),
    segment([(.84, .055, .065), (.99, .09, .065), (1.10, .045, .05)],
            1, 1, -.17, .055),
]
binds = accessor("f", 5126, "MAT4", [inverse_bind_x(-.95), inverse_bind_x(0)])
materials = [
    {
        "name": name, "doubleSided": True,
        "pbrMetallicRoughness": {"baseColorFactor": color},
        "extensions": {"KHR_materials_unlit": {}},
    }
    for name, color in [
        ("Upper arm teal", [.025, .52, .46, 1]),
        ("Lower arm amber", [.90, .25, .035, 1]),
        ("Elbow slate", [.12, .19, .28, 1]),
    ]
]
gltf = {
    "asset": {"version": "2.0", "generator": "Godot feasibility arm generator"},
    "extensionsUsed": ["KHR_materials_unlit"],
    "scene": 0, "scenes": [{"nodes": [0, 2]}],
    "nodes": [
        {"name": "UpperArm", "translation": [-.95, 0, 0], "children": [1]},
        {"name": "Forearm", "translation": [.95, 0, 0]},
        {"name": "ArmMesh", "mesh": 0, "skin": 0},
    ],
    "meshes": [{"name": "Arm", "primitives": primitives}],
    "skins": [{"joints": [0, 1], "skeleton": 0, "inverseBindMatrices": binds}],
    "materials": materials,
    "buffers": [{"byteLength": len(data)}], "bufferViews": views, "accessors": accessors,
}
metadata = json.dumps(gltf, separators=(",", ":")).encode()
metadata += b" " * (-len(metadata) % 4)
chunks = struct.pack("<I4s", len(metadata), b"JSON") + metadata
chunks += struct.pack("<I4s", len(data), b"BIN\0") + data
output.write_bytes(struct.pack("<4sII", b"glTF", 2, 12 + len(chunks)) + chunks)
print(f"Generated {output.name}: {output.stat().st_size} bytes")
