# mesa

[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg?style=flat)](../docs/license.rst)

Fork of [Mesa](https://gitlab.freedesktop.org/mesa/mesa) for KosmicKrisp, its Vulkan driver for
macOS. Used by the Apple silicon engine of [Tannin](https://github.com/phorus-group/tannin).

---

## Table of contents

- [Getting started](#getting-started)
- [Building](#building)
- [Building and contributing](#building-and-contributing)
- [Authors and acknowledgment](#authors-and-acknowledgment)

---

## Getting started

Download the latest build from the [releases](https://github.com/phorus-group/mesa/releases).

For Mesa itself, see its [README](../README.rst).

## Building

With Xcode and its Metal toolchain:

```bash
brew install meson ninja cmake pkg-config llvm libclc spirv-llvm-translator spirv-tools
pip3 install mako packaging pyyaml
meson setup build --native-file .github/native.txt --buildtype=release -Dplatforms=macos \
  -Dvulkan-drivers=kosmickrisp -Dgallium-drivers= -Dopengl=false -Dzstd=disabled \
  -Dbuild-tests=true --prefer-static
meson compile -C build
meson test -C build
```

## Building and contributing

See [Contributing guidelines](CONTRIBUTING.md).

## Authors and acknowledgment

Mesa is developed by its authors, and KosmicKrisp by LunarG and its contributors, with changes from
[Mach9](https://github.com/athei/mesa). The fork is maintained by the
[Phorus Group](https://phorus.group) team.
