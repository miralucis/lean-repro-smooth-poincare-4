# Independent kernel re-check: `smooth_dimension_four_false` (openai/math)

This repo records an independent local re-check of one Lean theorem from
[openai/math](https://github.com/openai/math), pinned at commit
`231fff3d84657fd4e36282e32c099d048bbe6b68`.

**What we report:** the Lean statement
`OAI.Geometry.SmoothPoincare.smooth_dimension_four_false` builds, passes
`leanchecker --fresh` (EXIT=0), and depends only on the standard axioms
`[propext, Classical.choice, Quot.sound]`.

**What we do not claim:** we do not claim any mathematical problem is
solved. We did not audit whether the Lean definitions and statement
faithfully capture the intended mathematics. We copied no OpenAI code;
this repo holds only our scripts, logs and hashes.

A kernel check establishes that the proof is valid for this formal
statement; it does not establish that the statement means what its name
suggests.

## The checked statement (quoted verbatim from the pinned commit, `lean/OAI/Geometry/SmoothPoincare.lean`, Apache-2.0)
```lean
/-- Every Hausdorff smooth manifold of dimension `n` homotopy equivalent to the
standard sphere is diffeomorphic to it. -/
def SmoothConjectureFor (n : ℕ) : Prop :=
  ∀ (M : Type u) [TopologicalSpace M] [T2Space M] [ChartedSpace (ℝ^n) M]
    [IsManifold (𝓡 n) ∞ M], M ≃ₕ 𝕊ⁿ → Nonempty (M ≃ₘ⟮𝓡 n, 𝓡 n⟯ 𝕊ⁿ)

/-- The smooth Poincaré conjecture fails in dimension four. -/
theorem smooth_dimension_four_false : ¬ SmoothConjectureFor.{u} 4
```
Provenance: the file's header states that the statement is adapted from
`FormalConjectures.Millennium.Poincare` (Formal Conjectures project), based on
Junyan Xu's formalization in `Mathlib.Geometry.Manifold.PoincareConjecture`,
and that the file was modified. The definition of the conjecture is therefore
community-sourced, not written by OpenAI; we did not compare it line by line
with those upstream sources.

(`ℝ^n` and `𝕊ⁿ` are local notations in that file for `EuclideanSpace ℝ (Fin n)`
and the unit sphere in `EuclideanSpace ℝ (Fin (n+1))`.)

## Environment
- Machine: Apple M4 Max, macOS (arm64)
- Lean 4.34.1 (commit 5045d0056413266e57c625dcd7c365b10e377c52)
- Lake 5.0.0-src+5045d00
- Date: 2026-12-06

## Steps (see `reproduce.sh`)
1. Sparse-checkout `lean/` of openai/math at the pinned commit.
2. `lake exe cache get` (8908 cached files), then
   `lake build OAI.Geometry.SmoothPoincare` (6440 jobs, success).
3. `lake env leanchecker --fresh OAI.Geometry.SmoothPoincare` → EXIT=0,
   recorded in `logs/exit.txt` by a re-run (2026-12-06 07:16:59 to 07:27:48
   EET). The exit code is `$?` taken inside `zsh -c` directly after
   leanchecker. Its output, `logs/check2.log`, is byte-identical to the first
   run's `check.log` (same SHA-256): only the 11 "local changes" warnings;
   leanchecker prints nothing on success.
4. 11 dependency packages report "local changes". We checked each one:
   the repo's own `patches/<pkg>-lean4341.patch` reverse-applies cleanly
   (`git apply --check -R` OK), and the number of changed files equals the
   number of files in the patch. File names were not compared one by one.
   See `logs/patchcheck.log`.
5. Main repo HEAD = pinned commit, tracked files clean.
6. `#print axioms` → `[propext, Classical.choice, Quot.sound]`.

## Scope notes
- `reproduce.sh` has not itself been run end to end; the steps above were
  run by hand with the same commands.
- `leanchecker --fresh` replays every imported declaration through the
  kernel, including declarations from cached dependency `.olean` files.
  Dependencies were not re-elaborated from source.

## Hashes (SHA-256)
See `hashes.txt`. Verify with `cd logs && shasum -a 256 -c` against the
matching lines.

## License
MIT for our scripts, logs and text (see `LICENSE`). The quoted Lean statement
above remains under its original Apache-2.0 license.

## Changes from v0.3 (v0.3.1, README only; logs, script and hashes unchanged)
- Added the statement's provenance (Formal Conjectures / Mathlib, Junyan Xu),
  quoted from the file header.
- Fixed the v0.1 changelog entries to point to `exit.observed-v0.2.txt`.

## Changes from v0.2
- Re-ran leanchecker with the exit code written to a file: `logs/exit.txt`
  now holds the recorded start time, `EXIT=0` and end time. The v0.2
  screen-observation note is kept as `logs/exit.observed-v0.2.txt`.
- Added `logs/check2.log` (re-run output, identical to `check.log`).
- Noted that `reproduce.sh` has not been run end to end.

## Changes from v0.1
- Added the run logs (`check.log`, `patchcheck.log`, `axioms.log`,
  `Axioms.lean`, `build.log`) to `logs/`; all four originally hashed files
  match `hashes.txt`. `build.log` ends with "Build completed successfully
  (6440 jobs)." Its hash and that of the v0.2 `exit.txt` (now
  `exit.observed-v0.2.txt`) were added afterwards. The
  original `hashes.txt` from the run is kept as `logs/hashes.original.txt`.
- Added `logs/exit.txt` (renamed in v0.3 to `logs/exit.observed-v0.2.txt`):
  leanchecker exit code was observed on screen, not logged.
- Reworded the patch check: count match plus clean reverse-apply, not a
  file-by-file name comparison.
- Quoted the checked Lean statement verbatim and added the sentence on what a
  kernel check does not establish.
- `reproduce.sh` now writes the leanchecker exit code to `exit.txt` and
  hashes `build.log` (for future runs).
- Added `LICENSE` (MIT).
