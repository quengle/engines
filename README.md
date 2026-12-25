# Quengle engines

The interpreter engines that [Quengle](https://quengle.app), an interactive fiction player for iPad and Mac, runs as
WebAssembly. Quengle loads each engine as a separate `.wasm` module in a web view and talks to it through Glk
messages; this repository builds those modules.

## Sources

Quengle's changes live in forks of the upstream projects, each on a branch named `quengle`: the upstream commit
Quengle builds from, plus Quengle's changes as separate commits (general fixes first, Quengle-specific ones marked
as such). TADS builds from `quengle-html` branches of emglken, remglk-rs and tads-runner, which add Spatterlight's
HTML TADS layer; emglken's `quengle-qlevel9` branch adds dMagnetic2 and Level 9's own interpreter on top, and is the
one `build.sh` builds.

| Fork | Upstream | Engines |
|---|---|---|
| [quengle/emglken](https://github.com/quengle/emglken) | [curiousdannii/emglken](https://github.com/curiousdannii/emglken) `v0.7.2` | build setup; its submodules point at the forks below |
| [quengle/garglk](https://github.com/quengle/garglk) | [garglk/garglk](https://github.com/garglk/garglk) `6d6a8ca` | Bocfel, Magnetic, ScottFree, TaylorMade, Plus, AGiliTy, Scarier (one branch per engine: `quengle-bocfel` …; ScottFree, TaylorMade and Plus from Spatterlight `4b5aba4`) |
| [quengle/remglk-rs](https://github.com/quengle/remglk-rs) | [curiousdannii/remglk-rs](https://github.com/curiousdannii/remglk-rs) `34e0ed9` | RemGlk-rs (the Glk library; Glk state save/restore for autosave) |
| [quengle/tads-runner](https://github.com/quengle/tads-runner) | [tads-intfic/tads-runner](https://github.com/tads-intfic/tads-runner) `82c3438` | TADS 2 and 3 |
| [quengle/hugo-unix](https://github.com/quengle/hugo-unix) | [hugoif/hugo-unix](https://github.com/hugoif/hugo-unix) `df0ce19` | Hugo |
| [jeremybernstein/dMagnetic2](https://github.com/jeremybernstein/dMagnetic2) | dMagnetic2 by Thomas Dettbarn | dMagnetic (branch `jb/quengle`) |

| Engine | Plays | License |
|---|---|---|
| Bocfel | Z-code version 6 | MIT |
| TADS | TADS 2 and 3 | TADS freeware license |
| Hugo | Hugo | BSD-2-Clause |
| Magnetic | Magnetic Scrolls | GPL-2.0 |
| dMagnetic | Magnetic Scrolls (dMagnetic2) | BSD-2-Clause |
| ScottFree (Spatterlight's) | Scott Adams | GPL-2.0 |
| TaylorMade (Spatterlight's) | Adventure Soft UK | GPL-2.0 |
| Plus (Spatterlight's) | Scott Adams Graphic Adventures Plus | GPL-2.0 |
| AGiliTy | AGT | GPL-2.0 |
| Level 9 (Level 9 Computing's interpreter, in emglken's `qlevel9/`) | Level 9 | Apache-2.0 |
| Scarier (Spatterlight's) | ADRIFT 3.9, 4 and 5 | GPL-2.0 |

Each engine's license and copyright notices are in its source; Quengle's changes are under the same license as the
code they change.

## Building

Needs Docker. From this repository:

```sh
./build.sh     # first run builds the image and the toolchains: it takes a while
./clean.sh     # removes build/emglken and the image
```

`build.sh` clones `quengle/emglken` at the commit Quengle ships (`EMGLKEN_REF`) with its submodules and builds the
eleven engines above (targets `bocfel tads hugo magnetic dmagnetic scott taylor plus agility qlevel9 scarier`; the fork's other
targets, such as glulxe, git and scare, aren't built); the `.wasm` and `.js` files land in `vendor/emglken/`. Inside a Quengle checkout, where this repository is
`Scripts/bocfel`, they go to Quengle's own `vendor/emglken/`.

The complete source for each release of Quengle is also attached to this repository's releases.

Quengle's own code is not public yet; its own interpreters (Quill/PAW, GAC) are MIT/BSD-licensed and not covered here.
