#!/bin/bash
# Builds Mesa's KosmicKrisp Vulkan driver for macOS and installs it into $DESTDIR.
#   ARCH       arm64, the only architecture KosmicKrisp runs on
#   MESA_SRC   the Mesa source, by default the checkout this script is in
#   BUILD_DIR  the build tree, by default build/mesa-$ARCH under the current folder
#   DESTDIR    the install tree
# Needs the Homebrew packages llvm, libclc, spirv-llvm-translator, spirv-tools, meson, ninja and
# pkg-config. The Homebrew libraries the driver links are copied beside it and named by @loader_path.
set -euo pipefail

ARCH="${ARCH:-arm64}"
MESA_SRC="${MESA_SRC:-$(cd "$(dirname "$0")/../.." && pwd)}"
BUILD_DIR="${BUILD_DIR:-$PWD/build/mesa-$ARCH}"
DESTDIR="${DESTDIR:?DESTDIR is the install tree}"

if [ "$ARCH" != arm64 ]; then
  echo "error: ARCH is $ARCH, KosmicKrisp builds only for arm64" >&2
  exit 1
fi

brew_prefix="$(brew --prefix)"
mkdir -p "$BUILD_DIR"
if [ ! -x "$BUILD_DIR/venv/bin/python3" ]; then
  python3 -m venv "$BUILD_DIR/venv"
  "$BUILD_DIR/venv/bin/pip" install -q mako packaging pyyaml
fi
export PATH="$BUILD_DIR/venv/bin:$PATH"
cat > "$BUILD_DIR/native.txt" <<NATIVE
[binaries]
llvm-config = '$(brew --prefix llvm)/bin/llvm-config'
NATIVE

if [ ! -f "$BUILD_DIR/mesa/build.ninja" ]; then
  meson setup "$BUILD_DIR/mesa" "$MESA_SRC" --native-file "$BUILD_DIR/native.txt" --prefix / \
    -Dbuildtype=release -Dplatforms=macos -Dvulkan-drivers=kosmickrisp -Dgallium-drivers= \
    -Dopengl=false -Dzstd=disabled -Dbuild-tests=false -Dprefer_static=true \
    -Dc_args="-ffile-prefix-map=$HOME=/home" -Dcpp_args="-ffile-prefix-map=$HOME=/home"
fi
meson compile -C "$BUILD_DIR/mesa"
rm -rf "$DESTDIR"
meson install -C "$BUILD_DIR/mesa" --destdir "$DESTDIR"

driver="$DESTDIR/lib/libvulkan_kosmickrisp.dylib"
install_name_tool -id @rpath/libvulkan_kosmickrisp.dylib "$driver"
otool -L "$driver" | awk 'NR > 1 {print $1}' | { grep "^$brew_prefix/" || true; } | while read -r dep; do
  name="$(basename "$dep")"
  cp -f "$(python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$dep")" "$DESTDIR/lib/$name"
  chmod u+w "$DESTDIR/lib/$name"
  install_name_tool -id "@rpath/$name" "$DESTDIR/lib/$name"
  install_name_tool -change "$dep" "@loader_path/$name" "$driver"
done
if grep -q "^[[:space:]]*$brew_prefix/" < <(otool -L "$DESTDIR"/lib/*.dylib); then
  echo "error: a library in $DESTDIR/lib still names a path under $brew_prefix" >&2
  otool -L "$DESTDIR"/lib/*.dylib >&2
  exit 1
fi
codesign -f -s - "$DESTDIR/lib"/*.dylib

# The driver file names the driver relative to itself, so the tree works wherever it is unpacked.
for icd in "$DESTDIR"/share/vulkan/icd.d/*.json; do
  jq '.ICD.library_path = "../../../lib/libvulkan_kosmickrisp.dylib"' "$icd" > "$icd.new"
  mv "$icd.new" "$icd"
done
