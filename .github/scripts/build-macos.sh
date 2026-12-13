#!/bin/bash
# Builds KosmicKrisp, libEGL and the gallium library with Zink from $MESA_SRC into $DESTDIR, in the two stages of Mach9's bin/build-mesa.sh
set -euo pipefail
MESA_SRC="${MESA_SRC:-$(cd "$(dirname "$0")/../.." && pwd)}"; BUILD_DIR="${BUILD_DIR:-$PWD/build/mesa-arm64}"; DESTDIR="${DESTDIR:?DESTDIR is the install tree}"; floor="${MACOSX_DEPLOYMENT_TARGET:-27.0}"
brew_prefix="$(brew --prefix)"; NINJA="$(command -v ninja)"; export NINJA
jobs="${JOBS:-$(sysctl -n hw.ncpu)}"
mkdir -p "$BUILD_DIR"
if [ ! -x "$BUILD_DIR/venv/bin/python3" ]; then
  python3 -m venv "$BUILD_DIR/venv"
  "$BUILD_DIR/venv/bin/pip" install -q mako==1.4.3 markupsafe==3.0.4 meson==1.12.1 packaging==26.4 pyyaml==6.0.4
fi
export PATH="$BUILD_DIR/venv/bin:$PATH"
meson=("$BUILD_DIR/venv/bin/python3" -m mesonbuild.mesonmain)
map="-ffile-prefix-map=$HOME=/home"
tools="$BUILD_DIR/tools"
cat > "$BUILD_DIR/tools.ini" <<N
[binaries]
c = '/usr/bin/clang'
cpp = '/usr/bin/clang++'
objc = '/usr/bin/clang'
objcpp = '/usr/bin/clang++'
llvm-config = '$(brew --prefix llvm)/bin/llvm-config'
N
(
  unset MACOSX_DEPLOYMENT_TARGET
  export PKG_CONFIG_PATH="$brew_prefix/lib/pkgconfig"
  [ -f "$tools/build.ninja" ] || "${meson[@]}" setup "$tools" "$MESA_SRC" --native-file "$BUILD_DIR/tools.ini" --buildtype=release \
    -Dplatforms=macos -Dvulkan-drivers=kosmickrisp -Dgallium-drivers= -Dopengl=false -Dzstd=disabled \
    -Dmesa-clc=enabled -Dprecomp-compiler=enabled
  "$NINJA" -j"$jobs" -C "$tools" src/compiler/clc/mesa_clc src/compiler/spirv/vtn_bindgen2 src/kosmickrisp/clc/kk_clc
)
min="'-mmacosx-version-min=$floor'"
cat > "$BUILD_DIR/driver.ini" <<N
[binaries]
c = '/usr/bin/clang'
cpp = '/usr/bin/clang++'
objc = '/usr/bin/clang'
objcpp = '/usr/bin/clang++'
mesa_clc = '$tools/src/compiler/clc/mesa_clc'
vtn_bindgen2 = '$tools/src/compiler/spirv/vtn_bindgen2'
kk_clc = '$tools/src/kosmickrisp/clc/kk_clc'
bison = '$(brew --prefix bison)/bin/bison'
flex = '/usr/bin/flex'
cmake = 'false'

[built-in options]
c_args = [$min, '$map']
cpp_args = [$min, '$map']
objc_args = [$min, '$map']
c_link_args = [$min, '-framework', 'CoreGraphics']
cpp_link_args = [$min, '-framework', 'CoreGraphics']
objc_link_args = [$min, '-framework', 'CoreGraphics']
N
driver="$BUILD_DIR/driver"
(
  export PKG_CONFIG_LIBDIR='' MACOSX_DEPLOYMENT_TARGET="$floor"
  export PATH="$BUILD_DIR/venv/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  [ -f "$driver/build.ninja" ] || "${meson[@]}" setup "$driver" "$MESA_SRC" --native-file "$BUILD_DIR/driver.ini" --prefix / --buildtype=release \
    -Dplatforms=macos -Dvulkan-drivers=kosmickrisp -Dgallium-drivers=zink \
    -Dopengl=true -Degl=enabled -Dgles1=disabled -Dgles2=disabled -Dglx=disabled -Dgbm=disabled -Ddraw-use-llvm=false \
    -Dvulkan-loader-rpath=@loader_path -Dmesa-clc=system -Dprecomp-compiler=system -Dllvm=disabled -Dspirv-tools=disabled \
    -Dzstd=disabled -Ddisplay-info=disabled -Dexpat=disabled -Dxmlconfig=disabled -Dvalgrind=disabled -Dlibunwind=disabled \
    -Dlmsensors=disabled -Dglvnd=disabled -Dgallium-va=disabled
  "$NINJA" -j"$jobs" -C "$driver"
  rm -rf "$DESTDIR"
  DESTDIR="$DESTDIR" "$NINJA" -C "$driver" install > /dev/null
)
cd "$DESTDIR/lib"
gallium="$(ls libgallium-*.dylib)"
old="$(otool -L libEGL.1.dylib | awk '/libgallium/ {print $1}')"
chmod u+w ./*.dylib
install_name_tool -change "$old" "@loader_path/$gallium" libEGL.1.dylib
for lib in libvulkan_kosmickrisp.dylib libEGL.1.dylib "$gallium"; do
  install_name_tool -id "@rpath/$lib" "$lib"
  codesign -f -s - "$lib"
done
for icd in "$DESTDIR"/share/vulkan/icd.d/*.json; do
  jq '.ICD.library_path = "../../../lib/libvulkan_kosmickrisp.dylib"' "$icd" > "$icd.new"
  mv "$icd.new" "$icd"
done
otool -L ./*.dylib
