#!/bin/bash
# builds a patched bocfel.wasm for z6, tads.wasm (TADS 2/3), hugo.wasm, magnetic.wasm (Magnetic Scrolls), scott.wasm
# (Scott Adams), level9.wasm (Level 9) and scarier.wasm (ADRIFT; the last four GPL-2, bundled only with
# QUENGLE_MAGNETIC / QUENGLE_SCOTT / QUENGLE_LEVEL9 / QUENGLE_SCARIER), and copies them into vendor/emglken: emglken v0.7.2's
# build setup, bocfel from garglk master, plus garglk.patch / emglken.patch / remglk.patch (shared by both).
# everything heavy lives in build/emglken + one docker image; Scripts/bocfel/clean.sh removes both.
# needs docker (OrbStack here). first run: image build + rust/emscripten, takes a while.
set -euo pipefail

EMGLKEN_TAG=v0.7.2
# garglk master 2026-11-16 (bocfel 2.6+): its v6 support is built for glk library autosave (window rocks,
# forget/recover), which 2.5.1 lacks. its arthur placement assumes gargoyle overlays; garglk.patch covers that
GARGLK_REF=6d6a8ca1ea7c134b6a95fc91ae7728078425b1aa
root="$(cd "$(dirname "$0")/../.." && pwd)"
src="$root/build/emglken"

if [ ! -d "$src/.git" ]; then
    git clone --depth 1 --branch "$EMGLKEN_TAG" --recurse-submodules --shallow-submodules \
        https://github.com/curiousdannii/emglken.git "$src"
fi

# fresh patches every time, so editing the .patch files is all it takes
git -C "$src/garglk" fetch --depth 1 origin "$GARGLK_REF" 2>/dev/null || git -C "$src/garglk" fetch origin
git -C "$src/garglk" checkout -q -f "$GARGLK_REF"
# files a patch adds stay behind untracked, and the next apply refuses them
git -C "$src/garglk" clean -fdq
git -C "$src/garglk" apply "$root/Scripts/bocfel/garglk.patch"
# magnetic scrolls: autosave at each turn's input (emu.c), continue right after load (glk.c)
git -C "$src/garglk" apply "$root/Scripts/bocfel/magnetic.patch"
# scott adams (scottfree): autosave at each line input, continue without title screens (scott.c, scott_meta.c, parser.c)
git -C "$src/garglk" apply "$root/Scripts/bocfel/scott.patch"
git -C "$src/garglk" apply "$root/Scripts/bocfel/taylor.patch"
# level 9: autosave at each line input, continue without banner (level9.c), pictures as one png each (glk.c)
git -C "$src/garglk" apply "$root/Scripts/bocfel/level9.patch"
# adrift (scarier): autosave at each prompt into /autosave/scarier.sav, continue without the opening (glk/os_glk*.cpp)
git -C "$src/garglk" apply "$root/Scripts/bocfel/scarier.patch"
git -C "$src" checkout -- CMakeLists.txt src/asyncify-remove-list-bocfel.txt
git -C "$src" reset -q -- src/quengle-heglk.c src/quengle-magstdio.h src/quengle-stdio.h
rm -f "$src/src/quengle-heglk.c" "$src/src/quengle-magstdio.h" "$src/src/quengle-stdio.h" "$src/src/quengle-scottstdio.h" # new in emglken.patch
git -C "$src" apply "$root/Scripts/bocfel/emglken.patch"
# remglk-rs: glk library autosave (glkunix_*_library_state), see the patch's autosave.rs files
# hugo: FindResource reads one resource by range (QUENGLE_RESOURCES, see quengle-heglk.c), not the whole file;
# autosave before each command, continue by restoring in place of init (herun.c)
git -C "$src/hugo" checkout -- .
git -C "$src/hugo" apply "$root/Scripts/bocfel/hugo.patch"
# tads: autosave before each line of input, continue via -r at startup (glk/t23run.cpp, glk/osglk.c)
git -C "$src/tads" checkout -- .
git -C "$src/tads" apply "$root/Scripts/bocfel/tads.patch"
# reset first: regenerating the patch leaves `git add -N` entries, which clean would keep
git -C "$src/remglk" reset -q
git -C "$src/remglk" checkout -- .
git -C "$src/remglk" clean -fdq
git -C "$src/remglk" apply "$root/Scripts/bocfel/remglk.patch"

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
        emmake make -j\$(nproc) --no-print-directory -C build bocfel tads hugo magnetic scott taylor level9 scarier
    "

cp "$src/build/bocfel.js" "$src/build/bocfel.wasm" "$src/build/tads.js" "$src/build/tads.wasm" "$src/build/hugo.js" "$src/build/hugo.wasm" \
    "$src/build/magnetic.js" "$src/build/magnetic.wasm" "$src/build/scott.js" "$src/build/scott.wasm" \
    "$src/build/taylor.js" "$src/build/taylor.wasm" \
    "$src/build/level9.js" "$src/build/level9.wasm" "$src/build/scarier.js" "$src/build/scarier.wasm" "$root/vendor/emglken/"
echo "copied patched bocfel, tads, hugo, magnetic, scott, taylor, level9 + scarier into vendor/emglken; bump the rebuilt engines' versions in Engine.swift"
