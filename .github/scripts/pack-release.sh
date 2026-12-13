#!/bin/bash
# Packs an install tree of build-macos.sh into mesa-<version>-<arch>.tar.xz: the tree in stage/, the
# licence files of Mesa and of the Homebrew libraries copied beside the driver in src/, and the
# version, architecture and commit in release.json.
#   pack-release.sh <version> <install tree> <output folder>
set -euo pipefail

version="$1" stage="$2" dist="$3"
ARCH="${ARCH:-arm64}"
MESA_SRC="${MESA_SRC:-$(cd "$(dirname "$0")/../.." && pwd)}"
mkdir -p "$dist"
out="$(mktemp -d "$dist/.pack.XXXXXX")"
mkdir -p "$out/src"
cp -R "$stage" "$out/stage"
cp "$MESA_SRC/docs/license.rst" "$out/src/"
for lib in "$stage"/lib/*.dylib; do
  name="$(basename "$lib" .dylib)"
  name="${name#lib}"
  case "$name" in
    vulkan_kosmickrisp | EGL | EGL.* | gallium-*) continue ;;
  esac
  keg="$(compgen -G "$(brew --prefix)/opt/*/lib/lib$name.dylib" | head -1 || true)"
  if [ -z "$keg" ]; then
    echo "error: no Homebrew formula has lib$name.dylib" >&2
    exit 1
  fi
  keg="$(dirname "$(dirname "$keg")")"
  mkdir -p "$out/src/$(basename "$keg")"
  find "$keg/" -maxdepth 1 -type f \( -name 'LICENSE*' -o -name 'COPYING*' \) -exec cp {} "$out/src/$(basename "$keg")/" \;
done
jq -n --arg version "$version" --arg arch "$ARCH" --arg commit "$(git -C "$MESA_SRC" rev-parse HEAD)" \
  '{version: $version, arch: $arch, commit: $commit}' > "$out/release.json"
file="$dist/mesa-$version-$ARCH.tar.xz"
rm -f "$file"
tar -cf - -C "$out" . | xz -T0 > "$file"
rm -rf "$out"
echo "$file"
