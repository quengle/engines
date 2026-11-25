# Quengle engines

The interpreter engines that [Quengle](https://quengle.app), an interactive fiction player for iPad and Mac, runs as
WebAssembly, with the changes Quengle makes to them. Quengle loads each engine as a separate `.wasm` module in a web
view and talks to it through Glk messages; this repository is how those modules are built.

`Scripts/bocfel/build.sh` fetches the upstream sources at fixed versions, applies the patches in this folder and
builds every engine with Docker:

- [emglken](https://github.com/curiousdannii/emglken) `v0.7.2` (its build setup, RemGlk-rs, TADS, Hugo)
- [garglk](https://github.com/garglk/garglk) at commit `6d6a8ca1ea7c134b6a95fc91ae7728078425b1aa` (Bocfel and the
  terps in `garglk/terps`)

| Engine | Plays | License | Patch |
|---|---|---|---|
| Bocfel | Z-code version 6 | MIT | `garglk.patch` |
| TADS | TADS 2 and 3 | TADS freeware license | `tads.patch` |
| Hugo | Hugo | BSD-2-Clause | `hugo.patch`, `emglken.patch` |
| Magnetic | Magnetic Scrolls | GPL-2.0 | `magnetic.patch` |
| ScottFree (Spatterlight's) | Scott Adams | GPL-2.0 | `scott.patch` |
| TaylorMade (Spatterlight's) | Adventure Soft UK | GPL-2.0 | `taylor.patch` |
| Level 9 | Level 9 | GPL-2.0 | `level9.patch` |
| Scarier (Spatterlight's) | ADRIFT 3.9, 4 and 5 | GPL-2.0 | `scarier.patch` |

`emglken.patch` (build setup, new targets) and `remglk.patch` (RemGlk-rs: Glk library state for autosave) are shared
by all of them. Each engine's own license and copyright notices are in its upstream source; the patches are under the
same license as the code they change.

What the patches do, in short: autosave at each turn and continue without the opening screens (so a game picks up
where you left it), Glk library state saved and restored with it, and the fixes each engine needed to run inside
emglken (details at the top of `build.sh` and in each patch).

## Building

Needs Docker. From the repository root:

```sh
Scripts/bocfel/build.sh     # first run builds the image and the toolchains: it takes a while
Scripts/bocfel/clean.sh     # removes build/emglken and the image
```

The `.wasm` and `.js` files land in `vendor/emglken/`.

## Source

The complete patched source trees for each release of Quengle are attached to this repository's releases. Quengle's
own code is not public yet; its interpreters of its own (Quill/PAW, GAC) are MIT/BSD-licensed and not covered here.
