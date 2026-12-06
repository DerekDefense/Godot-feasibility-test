#!/usr/bin/env python3
"""Drive the standalone app over X11/XTEST; capture pixels from its X11 window."""
import os
from pathlib import Path
import subprocess
import sys
import time

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
TITLE = "^Pixel Reference Lab"
BACKGROUND = (23, 33, 49)


def run(*command):
    return subprocess.run(command, text=True, capture_output=True, check=True, timeout=8).stdout


class Window:
    def __init__(self, identifier, output):
        self.identifier = identifier
        self.output = output

    def move(self, x, y):
        run("xdotool", "mousemove", "--window", self.identifier, str(x), str(y))

    def click(self, x, y):
        self.move(x, y)
        run("xdotool", "click", "--delay", "0", "1")

    def capture(self, name):
        path = self.output / f"{name}.png"
        run("import", "-silent", "-window", self.identifier, str(path))
        return path

    def settle(self, name):
        self.move(790, 550)
        time.sleep(.12)
        return self.capture(name)

    def slider_end(self):
        self.move(556, 175)
        run("xdotool", "mousedown", "1")
        self.move(652, 175)
        self.move(750, 175)
        run("xdotool", "mouseup", "1")


def exercise(window, app, output, started, exported):
    for _ in range(25):
        shot = window.capture("startup")
        with Image.open(shot) as image:
            if image.convert("RGB").getpixel((40, 65)) == BACKGROUND:
                break
        time.sleep(.04)
    else:
        raise AssertionError("FAIL: window never rendered its canvas")
    print(f"METRIC startup_to_canvas_s={time.monotonic() - started:.3f}")

    window.settle("rest")
    window.click(735, 398)
    window.settle("empty-canvas")
    window.click(735, 398)

    start = time.monotonic()
    window.slider_end()
    for _ in range(20):
        screenshot = window.capture("slider-90")
        with Image.open(screenshot) as image:
            if image.convert("RGB").getpixel((275, 240))[0] > 150:
                print(f"METRIC slider_to_observed_change_s={time.monotonic() - start:.3f}")
                break
        time.sleep(.025)
    # The separate image analyser checks the pose and reports geometry failures.
    window.settle("slider-90")
    window.click(650, 215)
    window.settle("reset")

    for sample, x in enumerate((572, 626, 680, 734), 1):
        window.click(x, 290)
        window.settle(f"sample-{sample}")

    window.click(680, 290)
    for name, x in (("up", 581), ("left", 653), ("down", 725)):
        window.click(x, 102)
        window.settle(name)
    window.click(581, 102)

    window.click(600, 455)
    window.move(107, 161)  # artwork cell (2, 3)
    run("xdotool", "mousedown", "1")
    time.sleep(.05)
    window.move(197, 161)  # artwork cell (5, 3), bridging cells (3, 3) and (4, 3)
    time.sleep(.05)
    run("xdotool", "mouseup", "1")
    window.click(167, 341)  # artwork cell (4, 9), over the upper arm
    window.settle("painted")
    window.click(710, 455)
    window.click(137, 161)  # erase cell (3, 3)
    window.settle("artwork")

    window.click(599, 360)  # 22% of the slider's usable track, approximately
    window.settle("opacity")
    window.click(735, 398)
    window.settle("hidden")
    window.click(656, 501)
    window.settle("export")
    if not exported.is_file():
        raise AssertionError("FAIL: export button did not create a PNG")
    (output / "exported-art.png").write_bytes(exported.read_bytes())

    status = Path(f"/proc/{app.pid}/status")
    if status.is_file():
        for line in status.read_text().splitlines():
            if line.startswith(("VmHWM:", "Threads:")):
                print("METRIC", line)
    print("X11 input sequence and independent window capture complete")


def main():
    output = Path(sys.argv[1]).resolve()
    output.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["XDG_DATA_HOME"] = str(output / "xdg-data")
    exported = Path(env["XDG_DATA_HOME"]) / "godot/app_userdata/Pixel Reference Lab/pixel-art.png"
    exported.unlink(missing_ok=True)
    with (output / "godot-ui.log").open("w") as log:
        started = time.monotonic()
        app = subprocess.Popen(
            [ROOT / "scripts/launch.sh", "--display-driver", "x11", "--audio-driver", "Dummy", "--max-fps", "60"],
            stdout=log, stderr=subprocess.STDOUT, env=env,
        )
        try:
            identifier = run("xdotool", "search", "--sync", "--onlyvisible", "--name", TITLE).splitlines()[0]
            exercise(Window(identifier, output), app, output, started, exported)
            if app.poll() is not None:
                raise AssertionError(f"FAIL: application exited during UI exercise ({app.returncode})")
        finally:
            if app.poll() is None:
                app.terminate()
                try:
                    app.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    app.kill()
                    app.wait()
    log_text = (output / "godot-ui.log").read_text()
    if "SCRIPT ERROR" in log_text or "\nERROR:" in log_text or "Compatibility - Using Device" not in log_text:
        raise AssertionError("FAIL: graphical engine log, see godot-ui.log")


if __name__ == "__main__":
    main()
