#!/usr/bin/env bash
set -euo pipefail
COMMIT=231fff3d84657fd4e36282e32c099d048bbe6b68
git clone --filter=blob:none --no-checkout https://github.com/openai/math.git
cd math && git sparse-checkout set lean && git checkout "$COMMIT"
cd lean
lake exe cache get
lake build OAI.Geometry.SmoothPoincare 2>&1 | tee build.log
lake env leanchecker --fresh OAI.Geometry.SmoothPoincare 2>&1 | tee check.log
echo "leanchecker EXIT=${PIPESTATUS[0]}" | tee exit.txt
for p in belyi formal-schemes elliptic-curves tempered-fundamental-groups oka orbicurve-cores pi1 heights genl tate-curves-theta iut; do
  d=.lake/packages/$p; f=$PWD/patches/$p-lean4341.patch
  if git -C "$d" apply --check -R "$f" 2>/dev/null; then r=OK; else r=FAIL; fi
  echo "$p $r changed=$(git -C "$d" status --short | wc -l | tr -d ' ') patch=$(grep -c '^diff --git' "$f")"
done | tee patchcheck.log
git rev-parse HEAD
git status --short --untracked-files=no
printf 'import OAI.Geometry.SmoothPoincare\n#print axioms OAI.Geometry.SmoothPoincare.smooth_dimension_four_false\n' > Axioms.lean
lake env lean Axioms.lean 2>&1 | tee axioms.log
{ lean --version; lake --version; shasum -a 256 build.log exit.txt check.log patchcheck.log axioms.log Axioms.lean lake-manifest.json lean-toolchain lakefile.lean; } | tee hashes.txt
