# Project instructions

This repository contains an OWML C# post-processing mod and a small Unity AssetBundle project.

## Build

- The installed game is Unity 2019.4.39f1 and its executable is Windows x64. Build shader bundles with that editor and `StandaloneWindows64`.
- Build the mod with the workstation's Mono compiler: `scripts/build.sh`. The default OWML assembly directory is `$HOME/.local/share/OuterWildsModManager/OWML`; set `OWML` to override it.
- `dotnet` is not installed in the current workstation environment. Keep the `.csproj` aligned with OWML 2.16.3 and OuterWildsGameLibs 1.1.16.1372 for SDK-based builds elsewhere.
- Unity is only needed to generate `assets/cel-shader`. Windows Build Support (Mono) is required for `StandaloneWindows64`; do not install unrelated modules.
- Use the Hub-managed Unity 2019.4.39f1 editor through `unity projects open`; on Fedora, pass `LD_LIBRARY_PATH="$HOME/.local/share/unity-2019-compat/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"` for missing `libgconf-2.so.4`. Do not create another manual editor installation under `~/.local/opt`.

## Changes and checks

- Keep manifest DLL name, mod class, bundle path, and shader asset path synchronized.
- After C# changes, run `scripts/build.sh`. After shader or bundle-builder changes, rebuild the bundle in Unity and test it in-game before claiming runtime success.
- Do not deploy into OWML or replace live game files unless the user asks.
- Do not add Unity `Library`, `Temp`, generated bundles, game binaries, or local absolute paths to source control.
