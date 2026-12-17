# Cel Shader

A soft cel-shading post-process for Outer Wilds.

## Screenshots

![Cel-shaded screenshot of the sun on Ember Twin](images/outer-wilds-cel-shader-sun.png)

![Cel-shaded screenshot of the ship](images/outer-wilds-cel-shader-ship.png)


<a href="owmods://install-url/https://github.com/coderkearns/outer-wilds-cel-shader/releases/latest/download/CoderKearns.CelShader.zip"><img src="https://img.shields.io/badge/Install%20in-OWML-6842c2?style=for-the-badge" alt="Install in OWML"></a>

GitHub blocks clickable links to custom protocols. If the button does not open OWML Mod Manager, copy this link into your browser's URL bar and press Enter:

`owmods://install-url/https://github.com/coderkearns/outer-wilds-cel-shader/releases/latest/download/CoderKearns.CelShader.zip`

## Install

Requires Outer Wilds **1.1.16.1372** and OWML **2.16.3**.

1. Close Outer Wilds.
2. Download [`CoderKearns.CelShader.zip`](https://github.com/coderkearns/outer-wilds-cel-shader/releases/latest/download/CoderKearns.CelShader.zip). Do not download GitHub's **Source code (zip)**; it contains project files, not an installable mod.
3. Drag the ZIP into OWML Mod Manager and install it.
4. Enable **Cel Shader**, then launch Outer Wilds.

The release ZIP contains the mod and shader bundle. You do not need Unity, Mono, or a compiler to install it. For manual installation, extract the ZIP into `OWML/Mods/CoderKearns.CelShader/`.

## Settings

Change these in OWML Mod Manager. The effect toggle, sliders, and band count update the running camera effect without restarting:

- **Effect enabled** — compare the game with and without the post-process.
- **Cel strength** — blend between the original image (`0`) and full effect (`1`).
- **Cel smoothing** — soften transitions between cel bands; `0` keeps hard bands, `1` gives smooth transitions.
- **Cel bands** — number of luminance bands, from `2` to `6`.
- **Outline strength** — amount of dark edge shading, from `0` to `1`.

## Build and release

Developers need Unity **2019.4.39f1** with **Windows Build Support (Mono)**, OWML assemblies, Mono `mcs`, `jq`, `zip`, and GitHub CLI `gh`.

1. In `unity/`, open Unity and run **Tools → Build Cel Shader AssetBundle**. This targets the game's Windows x64 renderer and writes `assets/cel-shader`.
2. From the repository root, run `scripts/build.sh` to compile the mod into `bin/Debug/`.
3. Bump `version` in `manifest.json`, commit and push, then run `scripts/release.sh "Release notes"`. It creates a release ZIP with install files at its root.

On this Fedora workstation, launch the Hub-managed editor with:

```sh
LD_LIBRARY_PATH="$HOME/.local/share/unity-2019-compat/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" unity projects open "$PWD/unity" --editor-version 2019.4.39f1
```

## Limits

This is a full-frame post-process. It can affect HUD elements rendered by the same camera, and its outlines do not use scene depth. The earlier shader build ran in-game; the first public release's live settings still need a fresh in-game check.

Reference studied: [Vesper's Assorted Outer Wilds Shaders](https://github.com/Vesper-Works/Vesper-s-Assorted-OuterWilds-Shaders). This mod does not reuse its code or assets.
