#!/usr/bin/env python3
"""Prove that known defects are caught, using separately imported project copies."""
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
UI = "scripts/graphics.sh"
LOGIC = "scripts/logic.sh"

CASES = (
    ("sample-angle", "reference.gd", "2.0 / 3.0", "0.5", LOGIC,
     "FAIL sample 3 expected 60°"),
    ("pixel-coordinate", "pixel_canvas.gd", "return Vector2i((point / size * SIDE).floor())",
     "return Vector2i((point / size * SIDE).floor()) + Vector2i(1, 0)", LOGIC,
     "FAIL pixel coordinate (0.0, 0.0)"),
    ("export-size", "pixel_canvas.gd", "artwork.save_png(path)",
     "artwork.get_region(Rect2i(0, 0, 15, 16)).save_png(path)", LOGIC,
     "FAIL export dimensions"),
    ("missing-reference", "reference.gd", '\telbow = skeleton.find_bone("Forearm")',
     '\tmesh.hide()\n\telbow = skeleton.find_bone("Forearm")', UI,
     "FAIL: rest has visible arm geometry (amber 0, teal 0)"),
)


def run_logged(command, directory, log_name, cwd):
    with (directory / log_name).open("w") as log:
        return subprocess.run(command, cwd=cwd, stdout=log, stderr=subprocess.STDOUT,
                              check=False, timeout=55)


def main(output):
    output.mkdir(parents=True, exist_ok=True)
    for name, file, before, after, test, message in CASES:
        result_dir = output / name
        result_dir.mkdir(exist_ok=True)
        with TemporaryDirectory(prefix="mutation-", dir=output) as temporary:
            clone = Path(temporary)
            shutil.copytree(ROOT / "app", clone / "app", ignore=shutil.ignore_patterns(".godot"))
            shutil.copytree(ROOT / "scripts", clone / "scripts", ignore=shutil.ignore_patterns("__pycache__"))
            (clone / ".tools").symlink_to((ROOT / ".tools").resolve(), target_is_directory=True)
            changed = clone / "app" / file
            source = changed.read_text()
            if source.count(before) != 1:
                raise AssertionError(f"FAIL: {name} mutation anchor did not match exactly once")
            changed.write_text(source.replace(before, after))
            imported = run_logged(["scripts/import.sh"], result_dir, "import.log", clone)
            if imported.returncode or "ERROR:" in (result_dir / "import.log").read_text():
                raise AssertionError(f"FAIL: {name} import failed, see {result_dir}")
            checked = run_logged([test, str(result_dir)], result_dir, "failure.log", clone)
            if checked.returncode == 0 or message not in (result_dir / "failure.log").read_text():
                raise AssertionError(f"FAIL: {name} did not trigger its intended check, see {result_dir}")
            print(f"PASS negative control {name}: exit {checked.returncode}, observed {message}", flush=True)
    print("All deliberate defects were confined to disposable copies.")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
