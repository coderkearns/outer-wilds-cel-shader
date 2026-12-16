#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OWML="${OWML:-$HOME/.local/share/OuterWildsModManager/OWML}"
OUT="$ROOT/bin/Debug"

for assembly in \
  netstandard.dll Assembly-CSharp.dll OWML.Common.dll OWML.ModHelper.dll \
  OWML.ModHelper.Assets.dll UnityEngine.dll UnityEngine.CoreModule.dll \
  UnityEngine.AssetBundleModule.dll; do
  if [[ ! -f "$OWML/$assembly" ]]; then
    printf 'Missing reference assembly: %s/%s\n' "$OWML" "$assembly" >&2
    exit 1
  fi
done

mkdir -p "$OUT"
mcs -target:library -langversion:latest \
  -out:"$OUT/BotWCelShader.dll" \
  -r:"$OWML/netstandard.dll" \
  -r:"$OWML/Assembly-CSharp.dll" \
  -r:"$OWML/OWML.Common.dll" \
  -r:"$OWML/OWML.ModHelper.dll" \
  -r:"$OWML/OWML.ModHelper.Assets.dll" \
  -r:"$OWML/UnityEngine.dll" \
  -r:"$OWML/UnityEngine.CoreModule.dll" \
  -r:"$OWML/UnityEngine.AssetBundleModule.dll" \
  "$ROOT/BotWCelShader.cs"

cp "$ROOT/manifest.json" "$ROOT/default-config.json" "$OUT/"
if [[ -f "$ROOT/assets/botw-cel" ]]; then
  mkdir -p "$OUT/assets"
  cp "$ROOT/assets/botw-cel" "$OUT/assets/botw-cel"
else
  printf 'Warning: assets/botw-cel is absent; Unity must build it before installing this mod.\n' >&2
fi
