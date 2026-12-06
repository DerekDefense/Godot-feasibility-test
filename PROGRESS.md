# Progress

All local experiment milestones are complete. The recommendation is CONDITIONAL GO. See [RESULTS.md](RESULTS.md) for the F01–F28 matrix, timings and the remaining external dependency.

| Checkpoint | Commit | Verification |
|---|---|---|
| Environment and graphical gate | `a4c1519` | Godot installed, project imported, GDScript executed and two genuine coloured 3D captures passed. |
| GLB and runtime bone manipulation | `ba01b56` | Imported hierarchy and skin verified. Internal 90° rotation and rendered movement passed. |
| Camera and animation | `943de47` | Three orthographic directions maintained scale and elevation. Two linear keys yielded 0°, 30°, 60° and 90°. |
| Canvas, composition and PNG export | `0ec6c05` | Registration, nearest filter, pixel boundaries, draw/erase, independence and PNG assertions passed. X11 smoke input painted a known cell. |
| Automated verification | `16c723c` | X11 controls, independent window screenshots, image analysis, isolated negative controls and clean retests passed. |
| Results and evidence | Tip of `main` in the supplied bundle | Representative PNGs, logs, matrix, timings and setup instructions preserved. |

Last successful verification commands:

```bash
./scripts/verify.sh out/repeat-1
./scripts/verify.sh out/repeat-2
```

These consecutive runs exited 0 in 35.182 s and 34.843 s. Open `evidence/verify-run-1.log` and `evidence/verify-run-2.log` for preserved records. The four deliberately broken copies exited 1 at their intended checks and clean tests passed afterward.

## Resume and delivery

1. Restore the repo with `git clone -b main Godot-feasibility-test.bundle Godot-feasibility-test` if the current checkout is unavailable.
2. Run `./scripts/setup.sh`, `./scripts/docs.sh`, then `./scripts/verify.sh`. A fresh output directory is printed at completion.
3. Compare `out/<run>/graphics/` to `evidence/screens/`. If a check fails, start with the failing stage log and its captures.
4. When authorized GitHub credentials are provided to the Git executor, set `origin` to `https://github.com/DerekDefense/Godot-feasibility-test.git`, inspect remote refs, then use `git push origin main` under the repository's branch protections.

The Git executor could clone the initially empty remote but could not authenticate a push. `evidence/git-delivery.log` has the checkpoint failures. macOS and iPadOS deployment remain outside this Linux experiment. Current technical milestone: completed.
