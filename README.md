# Godot feasibility test

Pixel Reference Lab is a standalone Godot 4.6.3 runtime application. It puts a transparent 16 × 16 drawing layer over a 640 × 640 render of a skinned arm. The four sample buttons seek the reference animation at four instants. The experiment uses one artwork buffer across reference samples and views.

## Reproduce on Codex Cloud Linux

```bash
./scripts/setup.sh
./scripts/docs.sh
./scripts/verify.sh
```

The setup downloads the official Linux x86_64 Godot build and the pinned Debian Xvfb, xdotool, libxdo3, and Mesa utility packages. It verifies hashes before extracting them under `.tools/`. Engine builds, dependency downloads, shader caches, imported resource caches, and per-run outputs are ignored by Git.

The tested host was Debian 13.7 x86_64. The base image supplied Bash, Python 3.12 with Pillow 13.0.0, curl, unzip, dpkg-deb, xauth, xdpyinfo, ImageMagick's `import`, ripgrep, Git, the X11 runtime libraries and Mesa. On a minimal Debian 13 system, install the missing host dependencies through the system package manager before running setup. On a host with the Debian tools already installed, setup still installs the specifically pinned test tools locally.

```bash
sudo apt-get update
sudo apt-get install bash coreutils util-linux git curl unzip dpkg python3 python3-pil \
  ripgrep xauth x11-utils imagemagick xvfb xdotool mesa-utils libgl1-mesa-dri libglx-mesa0
```

Cloud execution used no root privileges. The existing proxy allowed the required downloads from Debian, GitHub release assets and raw GitHub documentation. The sandbox refused Unix-domain sockets and did not initially provide `/tmp`. The display wrapper creates `/tmp` for Xvfb’s lock when needed and, when Unix sockets are unavailable, uses a per-run Xauthority cookie with X11 TCP in the isolated cloud environment. Use the default Unix-socket path on a local machine that supports it. Xvfb runs at 1024 × 768 × 24. Godot uses the Compatibility renderer with Mesa llvmpipe, dummy audio and a 60 FPS cap during UI testing. Xvfb does not support Godot's VSync change request.

## Run or test a specific stage

| Task | Command |
|---|---|
| Validate engine, display and rendering driver | `./scripts/validate.sh` |
| Repeat the minimal graphical gate | `./scripts/gate.sh` |
| Regenerate the original arm GLB | `python3 scripts/generate_arm.py` |
| Import resources for standalone runtime | `./scripts/import.sh` |
| Launch the app on a desktop | `./scripts/launch.sh` |
| Launch inside a virtual display | `./scripts/display.sh ./scripts/launch.sh --display-driver x11 --audio-driver Dummy` |
| Test internal logic and scene integration | `./scripts/logic.sh` |
| Run X11 input automation and capture genuine window screenshots | `./scripts/ui.sh out/ui` |
| Analyse existing captures and exported artwork | `python3 scripts/analyse.py out/ui` |
| Run the X11 UI and image analysis together | `./scripts/graphics.sh out/graphics` |
| Check temporary defects in independent project copies | `python3 scripts/negative.py out/negative` |
| Run the complete suite with a chosen output directory | `./scripts/verify.sh out/my-run` |

Run the import before launching or testing the standalone project on a fresh checkout. The project runs outside the editor after import. The desktop Export PNG button writes `user://pixel-art.png`; the Linux UI test redirects user data into its own run directory and copies the PNG next to the captures. Each full verification creates a fresh output directory by default, returns nonzero on a failed or blocked required check, and retains logs, timings and screenshots.

## Engine references

- `./scripts/docs.sh` creates a searchable local library in `.tools/docs/`. It downloads 19 XML class references from the exact `4.6.3-stable` engine tag and checks each XML class name. Search with `rg 'set_bone_pose_rotation|rotation_track_insert_key|name="seek"' .tools/docs`. [Godot engine tag](https://github.com/godotengine/godot/tree/4.6.3-stable)
- The online docs and documentation source use the 4.6 series. The docs repository branch was observed at `b10b7ed373c2d15555186914b82e167169b5b87b`. [Godot 4.6 documentation](https://docs.godotengine.org/en/4.6/) · [Versioned docs source](https://github.com/godotengine/godot-docs/tree/b10b7ed373c2d15555186914b82e167169b5b87b)
- The official 3D-in-2D demo is a supplemental example of viewport composition. It is identified by repository revision and is independent of the patch-matched class references and tests. [Official viewport demo](https://github.com/godotengine/godot-demo-projects/tree/281a99f02178db944bcddef39aa694e3bfbe354a/viewport/3d_in_2d)
- The Linux binary and its SHA-512 checksum come from the official stable release. [Godot 4.6.3 release archive](https://godotengine.org/download/archive/4.6.3-stable/) · [Official release checksums](https://github.com/godotengine/godot-builds/releases/download/4.6.3-stable/SHA512-SUMS.txt)

## Results and handoff

[RESULTS.md](RESULTS.md) has the criterion matrix, timings and conclusions. [PROGRESS.md](PROGRESS.md) records checkpoints and how to resume. [evidence/](evidence/) contains representative captures, exported PNG, and diagnostics.

The supplied remote was empty. The cloud Git command lacked GitHub credentials. The Git bundle includes the committed project, evidence and complete incremental history. Restore it with:

```bash
git clone -b main Godot-feasibility-test.bundle Godot-feasibility-test
cd Godot-feasibility-test
git remote set-url origin https://github.com/DerekDefense/Godot-feasibility-test.git
```

An authenticated Git transport with write permission to `main` is required to push the restored history. Existing remote changes, if any, must be reconciled before a normal push. Follow branch protections.
