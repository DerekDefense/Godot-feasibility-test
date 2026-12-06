# Experiment results

## Recommendation — CONDITIONAL GO

Godot passed the core Linux experiment. A locally generated GLB imported with its original two joints and normalized weights. Godot's built-in skinning, runtime bone pose controls, orthographic camera, AnimationPlayer, SubViewport, and Image APIs supported the requested feature set. The app draws into one 16 × 16 RGBA8 image and composites that image above a separate 640 × 640 proxy texture.

Codex Cloud supported unattended Linux development, graphical execution and automated checking through Xvfb and Mesa llvmpipe. OS-level input and independently captured window pixels proved the app's behaviour. The complete suite caught four deliberate defects and retested the original. This establishes a usable feedback loop for the experiment's small scene and fixed window.

Direct incremental pushes were blocked. Anonymous clone worked, and the GitHub connector reported repository write permission, but the executor's Git transport had no authenticated identity. Normal pushes were attempted for the checkpoints. The repository bundle preserves the actual Git history. Before starting production work, configure an authorized write-capable Git transport and verify a fast-forward push under the repository's branch protections.

Apple platforms remain outside the empirical results. Before production MVP development, run a small signed device build using Godot's iOS templates and macOS with Xcode. Validate touch and Apple Pencil handling, the iPad file workflow, and real-device viewport rendering. Run the desktop project on macOS and validate input, compositing and filesystem behaviour there. [Godot iOS export requirements](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_ios.html) · [Godot macOS export requirements](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_macos.html)

## Acceptance criteria

Evidence paths are relative to the repository root. See [evidence/](evidence/) for preserved outputs.

| ID | Status | Verification and expected outcome | Actual outcome and evidence | Limitation |
|---|---|---|---|---|
| F01 | PASS | Verify the release archive hash and run the exact Godot build | Official `4.6.3.stable.official.7d41c59c4` executed. `evidence/setup-cold.log`, `evidence/environment.log` | Debian x86_64 |
| F02 | PASS | Import the gate and main project, run GDScript and launch the app | Both imported. Gate vector test and standalone startup passed. `evidence/gate.log`, `evidence/import.log`, `evidence/godot-ui.log` | — |
| F03 | PASS | Require a real OpenGL context and coloured 3D output through Xvfb on consecutive launches | Godot reported Compatibility on Mesa llvmpipe. Two 3D box shots contained 3,768 red pixels each. `evidence/gate.log`, `evidence/probe-1.png`, `evidence/probe-2.png` | Software renderer and virtual display |
| F04 | PASS | Capture the rendered standalone X11 window at 800 × 570 and require model pixels | Real rendered window and model captured through X11. `evidence/screens/rest.png`, `evidence/analysis.log` | Virtual X11 window |
| F05 | PASS | Import the generated GLB and resolve scene, mesh and skin | Imported PackedScene with a skinned mesh and two inverse binds. `app/assets/arm.glb`, `evidence/import-clean.log`, `evidence/rig.log` | Original segmented arm fixture |
| F06 | PASS | Check exactly two bones, names, parents, rest transforms and weights | UpperArm → Forearm, identity rest bases, expected translations and bind transforms. 408 upper-arm and 540 forearm rigid-weighted vertices. `evidence/rig.log` | Rigid, normalized weights |
| F07 | PASS | Turn local +X to +Y at 90° about +Z, hold elbow pivot and shoulder, then reset | Vector, pivot, shoulder and reset checks passed. `evidence/rig.log` | Tested local +Z control |
| F08 | PASS | Drag the actual rotation slider and require a visible silhouette shift | Amber centroid shifted from (339.2, 291.7) to (243.2, 203.5) in canvas coordinates. `evidence/screens/slider-90.png`, `evidence/analysis.log` | Unlit test materials |
| F09 | PASS | Require fixed elevation, target, scale, same instances, and three distinct projections at 60° | All camera transforms and model reuse passed. Three rendered silhouettes and projected centroids passed. `evidence/rig.log`, `evidence/screens/up.png`, `evidence/screens/left.png`, `evidence/screens/down.png` | Three predefined directions |
| F10 | PASS | Evaluate four independent angle expectations and two linear engine keys, then click four samples | 0°, 30°, 60°, 90° measured internally, with four corresponding rendered poses. `evidence/rig.log`, `evidence/screens/sample-1.png` through `sample-4.png` | Samples share one artwork buffer |
| F11 | PASS | Require registered equal display rectangles, a 16 × 16 image and 640 × 640 proxy, plus visible overlap | Artwork cell (4, 9) rendered in front of teal proxy pixels. `evidence/studio_logic.log`, `evidence/screens/artwork.png` | Fixed viewport and canvas size |
| F12 | PASS | Verify half-open coordinate boundaries and X11 draw, drag and erase at known screen points | Exact rows, cells and erased pixel checked internally and in window RGB. `evidence/studio_logic.log`, `evidence/screens/painted.png`, `evidence/screens/artwork.png` | Mouse tested |
| F13 | PASS | Check nearest-filter flag and each painted 30 × 30 screen cell without interpolation spill | Exact pink-pixel masks matched all expected cell rectangles. `evidence/studio_logic.log`, `evidence/analysis.log` | 1× test display scale |
| F14 | PASS | Drive opacity and hide proxy, compare render against opaque and empty canvas | Reduced proxy retained 21.9% of opaque RGB contrast. Hidden proxy contributed zero pixels. `evidence/screens/opacity.png`, `evidence/screens/hidden.png`, `evidence/analysis.log` | One intermediate opacity level tested |
| F15 | PASS | Compare artwork bytes and window pixel positions across proxy changes | RGBA bytes stayed identical after opacity, visibility, direction and pose changes. Authored cell masks matched across opacity and hide. `evidence/studio_logic.log`, `evidence/analysis.log` | — |
| F16 | PASS | Click Export PNG and decode it in Pillow at exact dimensions | The button wrote a 16 × 16 PNG. `evidence/screens/exported-art.png`, `evidence/analysis.log` | One export destination |
| F17 | PASS | Compare all 256 exported pixels with an independent RGBA array | Four expected RGBA ink pixels and 252 zero-alpha, zero-RGB pixels. `evidence/screens/exported-art.png`, `evidence/analysis.log` | One ink colour |
| F18 | PASS | Require every non-authored PNG pixel to be clear | No proxy, grid, controls or overlays in the decoded file. `evidence/screens/exported-art.png`, `evidence/analysis.log` | — |
| F19 | PASS | Use X11/XTEST rather than application callbacks to exercise visible controls | Dragged slider, used reset, clicked directions and samples, painted and erased, changed opacity, toggled proxy and exported. `scripts/ui.py`, `evidence/ui.log`, `evidence/analysis.log` | X11 automation on Linux |
| F20 | PASS | Analyse real screenshot regions, geometry, projections, opacity and pixel boundaries | Centroids, colour masks, silhouettes, composition and placement checked in Pillow. `evidence/analysis.log` | Thresholds scoped to fixture colours |
| F21 | PASS | Directly open rendered captures and inspect layout, clipping, registration and motion | Inspected the original rest drawing, 60° pose, Left view, opacity and hidden screenshots. All controls fit. Pixel edges were crisp and layered as intended. Joint facets overlapped without detached geometry. Proxy edges showed minor aliasing. `evidence/screens/` | Visual sample set and software renderer |
| F22 | PASS | Require a failed check for each deliberately incorrect sample angle, pixel map, export size and missing model, then pass clean retests | Each disposable mutation exited 1 with the intended diagnostic. Clean logic and graphics passed afterward. `evidence/negative.log`, `evidence/negative-details/`, `evidence/verify-run-2.log` | Four scoped defect checks |
| F23 | PASS | Run one command from configured Linux, preserve diagnostics, return meaningful status | `./scripts/verify.sh` runs display/environment validation, gate, docs, import, state and graphical checks, mutations and clean retests. `evidence/verify-run-1.log` | Setup is separate |
| F24 | PASS | Run the entire suite twice in sequence and require two successful exits | Both consecutive commands exited 0 and preserved distinct evidence directories. `evidence/verify-run-1.log`, `evidence/verify-run-2.log` | One Codex Cloud host |
| F25 | PASS | Use incremental Git checkpoints with verified stages | Gate, GLB, camera/animation, artwork/export, automation, and final results are separate commits. `git log --oneline`, `PROGRESS.md` | Local commit history in the bundle |
| F26 | BLOCKED | Make ordinary non-force pushes directly to the requested `main` | Executor Git reported it could not read a GitHub username. `gh auth status` confirmed no logged-in host. `evidence/git-delivery.log` | Authenticated Git write transport required |
| F27 | PASS | Preserve instructions, ordered plan, checkpoint IDs, status, exact next commands and evidence | `AGENTS.md`, `PLAN.md`, `PROGRESS.md`, `RESULTS.md`, and `README.md` record the workflow and resume commands. Bundle contains these files and the full history. | External credentials are provisioned separately |
| F28 | PASS | Download and parse patch-matched official class references | All 19 tagged XML files validated. `scripts/docs.sh`, `evidence/docs.log`, `README.md` | First download needs access to raw GitHub |

## Image methods and tolerances

The gate captures the Godot root viewport after real frame completion. The application UI driver uses xdotool/XTEST to send operating-system mouse events. ImageMagick independently reads the X11 window. Test scripts do not inject Godot input events. The headless suite exercises engine APIs directly for state and export checks.

The image analyser projects a point 0.64 units along the forearm using the recorded orthographic scale and camera basis. The amber silhouette centroid must be within 13 screen pixels of that analytic prediction. A point and a filled silhouette have different centroids because of the hand, facet shading and partial occlusion. The tolerance allows those differences and raster edges while separating adjacent sample poses. Geometry checks require at least 18 pixels of canvas clearance and thousands of changed silhouette pixels. Opacity accepts 15–35% of full-frame proxy RGB contrast because the actual simulated slider click lands near 22% and blending/rounding can shift the result. For pixel artwork the expected RGB rectangles and decoded PNG RGBA values are exact. The reset comparison uses the same window, same driver, same run, and the canvas crop.

The visual review showed the faceted rigid joint held together at 60° and the upper arm foreshortened in the Left view. The full window showed the grid, controls, slider thumb and markers with no clipping. The single pink cell over the upper arm stayed registered as the proxy faded and disappeared. Small step edges occur on the 3D silhouette. The native canvas filter preserved hard pixel edges.

## Performance

| Measurement | Observed result | Evidence and scope |
|---|---:|---|
| Environment setup with an empty local tool cache | 28 s | `evidence/setup-cold.log`. Download, hash checks and extraction, with host libraries and Pillow present. |
| Clean Godot project import | 4.356 s | `evidence/import-clean.log`. Fresh source tree with no Godot import cache. |
| Repeated project import | 3.138 s / 2.956 s | Two preserved suite logs. |
| Startup to first captured canvas | 0.549–0.556 s | X11 driver, four good application launches across the two suite runs and their retests. Includes window discovery and screenshot polling. |
| Headless logic and integration | 0.294–0.388 s | Two suite runs and retests, including both Godot invocations. |
| Standalone graphical controls, captures and analysis | 4.124–4.202 s | Two suite runs and retests. Includes Xvfb creation, UI settle intervals, capture, and Python analysis. |
| Negative controls | 18.114 s / 18.268 s | Per-run disposable project import and expected test failures. |
| Full verification | 35.182 s / 34.843 s | Two consecutive runs with exit 0. `evidence/verify-run-1.log`, `evidence/verify-run-2.log`. |
| Slider interaction to first observed changed screenshot | 0.111–0.132 s | Includes synthetic mouse drag and capture polling. This is an end-to-end observation under automation. |
| Godot process peak resident memory | 215,024–215,832 kB, 24 threads | Linux `/proc` VmHWM and Threads from four good UI runs. Xvfb and Python memory are excluded. |

A software-rendered single arm and a tiny canvas provide an early development-loop measurement. For the production MVP, retain this Linux check and add a separate GPU and input pass with a representative character rig, larger model and more complex animation before making performance commitments.
