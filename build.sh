#!/bin/bash
# builds the engines Quengle runs as WebAssembly: bocfel.wasm (Z-code v6), tads.wasm (TADS 2/3), hugo.wasm, and the
# GPL-2 ones: magnetic.wasm (Magnetic Scrolls), scott.wasm (Scott Adams), taylor.wasm (TaylorMade), plus.wasm
# (S.A.G.A. Plus), agility.wasm (AGT), scarier.wasm (ADRIFT); and dmagnetic.wasm (Magnetic Scrolls, dMagnetic2) and
# qlevel9.wasm (Level 9). sources: Quengle's emglken fork (branch quengle-qlevel9) with its submodules, which point
# at Quengle's forks of garglk, remglk-rs, tads-runner and hugo-unix; each fork's quengle branch is upstream plus
# Quengle's changes as separate commits (see README.md).
# in a Quengle checkout (this repo as Scripts/bocfel) the output goes to Quengle's vendor/emglken; on its own, to
# vendor/emglken here. everything heavy lives in build/emglken + one docker image; clean.sh removes both.
# needs docker. first run: image build + rust/emscripten, takes a while.
set -euo pipefail

EMGLKEN_REPO=https://github.com/quengle/emglken.git
# the emglken fork at the commit Quengle ships (branch quengle-qlevel9: quengle-html's tads with spatterlight's html
# layer, dmagnetic and qlevel9 on top); bump to rebuild from newer fork commits
EMGLKEN_REF=936199beca6a5dd02c70317b5869813aefb3a6e7
here="$(cd "$(dirname "$0")" && pwd)"
# Scripts/bocfel inside Quengle: build into Quengle's tree, as before
if [ -d "$here/../../Quengle.xcodeproj" ]; then root="$(cd "$here/../.." && pwd)"; else root="$here"; fi
src="$root/build/emglken"

if [ ! -d "$src/.git" ]; then
    git clone "$EMGLKEN_REPO" "$src"
fi
# a checkout from before the forks (upstream emglken, cloned from its tag) points elsewhere and fetches only that
# tag: follow the fork, every branch
git -C "$src" remote set-url origin "$EMGLKEN_REPO"
git -C "$src" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$src" fetch -q origin
git -C "$src" checkout -q -f "$EMGLKEN_REF"
git -C "$src" clean -fdq -e .cargo-registry -e build
git -C "$src" submodule sync -q --recursive
git -C "$src" submodule update -q --init --recursive --force

tag="emglken-quengle:$(shasum "$src/src/Dockerfile" | cut -c1-8)"
if [ -z "$(docker images -q "$tag" 2>/dev/null)" ]; then
    docker build -f "$src/src/Dockerfile" --tag "$tag" "$src/src"
fi

# cargo registry kept inside build/emglken, not ~/.cargo, so clean.sh gets it too
mkdir -p "$src/.cargo-registry"
docker run --rm -t -u "$(id -u):$(id -g)" \
    -v "$src":/src -v "$src/.cargo-registry":/.cargo/registry \
    "$tag" /bin/bash -c -e "
        RUSTFLAGS=-Csymbol-mangling-version=v0 cargo build --release --target=wasm32-unknown-emscripten
        emcmake cmake -DCMAKE_BUILD_TYPE=Release -S . -B build
        emmake make -j\$(nproc) --no-print-directory -C build bocfel tads hugo magnetic dmagnetic scott taylor plus agility qlevel9 scarier
    "

mkdir -p "$root/vendor/emglken"
cp "$src/build/bocfel.js" "$src/build/bocfel.wasm" "$src/build/tads.js" "$src/build/tads.wasm" "$src/build/hugo.js" "$src/build/hugo.wasm" \
    "$src/build/magnetic.js" "$src/build/magnetic.wasm" "$src/build/scott.js" "$src/build/scott.wasm" \
    "$src/build/taylor.js" "$src/build/taylor.wasm" "$src/build/plus.js" "$src/build/plus.wasm" \
    "$src/build/agility.js" "$src/build/agility.wasm" "$src/build/dmagnetic.js" "$src/build/dmagnetic.wasm" \
    "$src/build/qlevel9.js" "$src/build/qlevel9.wasm" "$src/build/scarier.js" "$src/build/scarier.wasm" "$root/vendor/emglken/"
echo "copied bocfel, tads, hugo, magnetic, dmagnetic, scott, taylor, plus, agility, qlevel9 + scarier into $root/vendor/emglken"
echo "in Quengle: bump the rebuilt engines' versions in Engine.swift"
