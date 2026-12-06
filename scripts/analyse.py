#!/usr/bin/env python3
"""Image assertions against the real X11 captures and independent pixel oracles."""
import math
from pathlib import Path
import sys

from PIL import Image, ImageChops

CANVAS = (32, 56, 512, 536)
CELL = 30
INK = (255, 71, 148)
PAINTED = {(2, 3), (3, 3), (4, 3), (5, 3), (4, 9)}
FINAL = PAINTED - {(3, 3)}


def require(condition, message):
    if not condition:
        raise AssertionError(f"FAIL: {message}")
    print("PASS", message)


def shot(directory, name):
    with Image.open(directory / f"{name}.png") as image:
        require(image.size == (800, 570), f"{name} is an 800 × 570 window capture")
        return image.convert("RGB").crop(CANVAS)


def pixels(image):
    # Pillow versions prior to 12 do not expose get_flattened_data.
    return iter(image.get_flattened_data() if hasattr(image, "get_flattened_data") else image.getdata())


def mask(image, predicate):
    width = image.width
    return {(index % width, index // width) for index, rgb in enumerate(pixels(image)) if predicate(*rgb)}


def amber(r, g, b):
    return r > 145 and r > g + 36 and g > b + 20


def teal(r, g, b):
    return g > 90 and g > r + 35 and b > r + 30


def centroid(points):
    return tuple(sum(axis) / len(points) for axis in zip(*points))


def expected_forearm(angle, direction):
    # World-space interior landmark at 0.64 units from the elbow along the forearm.
    # Use analytic orthographic basis for a camera 4 units out and 2 units above.
    x = .64 * math.cos(math.radians(angle))
    y = .64 * math.sin(math.radians(angle)) - .35
    scale = 480 / 3.1
    right = {"up": x, "down": -x, "left": 0}[direction]
    vertical = (4 * y + (2 * x if direction == "left" else 0)) / math.sqrt(20)
    return 240 + scale * right, 240 - scale * vertical


def assert_pose(image, name, angle, direction="up"):
    lower = mask(image, amber)
    upper = mask(image, teal)
    require(3500 < len(lower) < 15500 and 4500 < len(upper) < 17500,
            f"{name} has visible arm geometry (amber {len(lower)}, teal {len(upper)})")
    # Stay at least 18 screen pixels inside every canvas edge.
    require(all(18 < x < 462 and 18 < y < 462 for x, y in lower | upper),
            f"{name} arm geometry stays within the canvas")
    actual = centroid(lower)
    predicted = expected_forearm(angle, direction)
    require(math.dist(actual, predicted) < 13,
            f"{name} forearm centroid {tuple(round(v, 1) for v in actual)} near "
            f"orthographic prediction {tuple(round(v, 1) for v in predicted)}")
    return lower | upper


def cells_mask(cells):
    return {(x * CELL + dx, y * CELL + dy) for x, y in cells
            for dy in range(CELL) for dx in range(CELL)}


def check_ink(image, cells, name):
    ink = mask(image, lambda *rgb: rgb == INK)
    expected = cells_mask(cells)
    require(ink == expected, f"{name} exact, sharp artwork cells {sorted(cells)} ({len(ink)} pixels)")
    return expected


def analyse(directory):
    rest = shot(directory, "rest")
    rest_model = assert_pose(rest, "rest", 0)
    rotated = shot(directory, "slider-90")
    rotated_model = assert_pose(rotated, "slider-90", 90)
    require(len(rest_model ^ rotated_model) > 9000, "slider moves rendered mesh substantially")
    require(ImageChops.difference(shot(directory, "reset"), rest).getbbox() is None,
            "reset restores the rest canvas")

    samples = []
    for index, angle in enumerate((0, 30, 60, 90), 1):
        name = f"sample-{index}"
        samples.append(assert_pose(shot(directory, name), name, angle))
    require(all(len(a ^ b) > 5000 for a, b in zip(samples, samples[1:])),
            "adjacent samples produce distinct visible poses")

    views = [assert_pose(shot(directory, direction), direction, 60, direction)
             for direction in ("up", "left", "down")]
    require(all(len(a ^ b) > 9000 for index, a in enumerate(views) for b in views[index + 1:]),
            "orthographic directions give three distinct silhouettes")

    painted = shot(directory, "painted")
    check_ink(painted, PAINTED, "mouse drag and over-proxy click")
    artwork = shot(directory, "artwork")
    final = check_ink(artwork, FINAL, "eraser")
    require((135, 285) in views[0] and artwork.getpixel((135, 285)) == INK,
            "artwork composites in front of teal reference at cell (4, 9)")

    opacity = shot(directory, "opacity")
    check_ink(opacity, FINAL, "reduced opacity")
    hidden = shot(directory, "hidden")
    check_ink(hidden, FINAL, "hidden proxy")
    empty = shot(directory, "empty-canvas")
    full_delta = ImageChops.difference(artwork, hidden)
    low_delta = ImageChops.difference(opacity, hidden)
    non_ink_differences = ImageChops.difference(hidden, empty)
    changes = mask(non_ink_differences, lambda *rgb: any(rgb))
    require(changes == final, "hiding proxy completely removes its contribution and preserves grid and art")

    def energy(image):
        return sum(sum(rgb) for rgb in pixels(image))

    ratio = energy(low_delta) / max(energy(full_delta), 1)
    require(.15 < ratio < .35, f"opacity slider leaves {ratio:.1%} of opaque proxy RGB contrast")

    with Image.open(directory / "exported-art.png") as exported:
        require(exported.size == (16, 16), f"exported PNG is 16 × 16 (got {exported.size})")
        require(exported.mode == "RGBA", "export retains RGBA transparency")
        expected_rgba = [
            (*INK, 255) if (x, y) in FINAL else (0, 0, 0, 0)
            for y in range(16) for x in range(16)
        ]
        require(list(pixels(exported)) == expected_rgba,
                "export matches all authored and transparent pixels and excludes reference and UI")


if __name__ == "__main__":
    try:
        analyse(Path(sys.argv[1]))
    except (AssertionError, OSError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
