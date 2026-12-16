#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 'release notes'" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE="${PACKAGE:-/tmp/CoderKearns.CelShader.zip}"
NOTES="$1"

if [[ ! -s "$ROOT/assets/cel-shader" ]]; then
  echo "Missing assets/cel-shader; build the Unity AssetBundle first." >&2
  exit 1
fi

"$ROOT/scripts/build.sh"
VERSION="$(jq -er '.version | strings | select(length > 0)' "$ROOT/manifest.json")"
mkdir -p "$(dirname "$PACKAGE")"
rm -f "$PACKAGE"
(cd "$ROOT/bin/Debug" && zip -qr "$PACKAGE" manifest.json default-config.json CelShader.dll assets/cel-shader)
python3 - "$PACKAGE" <<'PY'
import json
import sys
import zipfile

expected = {
    "manifest.json",
    "default-config.json",
    "CelShader.dll",
    "assets/cel-shader",
}
with zipfile.ZipFile(sys.argv[1]) as archive:
    names = set(archive.namelist())
    if names != expected:
        raise SystemExit(f"Unexpected release ZIP contents: {sorted(names)}")
    manifest = json.loads(archive.read("manifest.json"))
    if manifest.get("filename") != "CelShader.dll":
        raise SystemExit("Release manifest filename does not match the packaged DLL")
    for name in expected:
        if not archive.getinfo(name).file_size:
            raise SystemExit(f"Empty required release file: {name}")
PY
gh release create "$VERSION" "$PACKAGE" --title "Cel Shader $VERSION" --notes "$NOTES"
