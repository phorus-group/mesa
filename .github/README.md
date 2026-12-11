# mesa

[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg?style=flat)](../docs/license.rst)

Fork of Mesa for KosmicKrisp, Vulkan on Metal, with the Vulkan features vkd3d-proton needs for
Direct3D 12.

---

## Table of contents

- [What this fork is](#what-this-fork-is)
- [What the fork changes](#what-the-fork-changes)
- [Branches](#branches)
- [Building](#building)
- [Releases](#releases)
- [Sending a change upstream](#sending-a-change-upstream)
- [Building and contributing](#building-and-contributing)

---

## What this fork is

Mesa from https://gitlab.freedesktop.org/mesa/mesa with its whole history, the KosmicKrisp commits
of Mach9's branch `macos-patched` of https://github.com/athei/mesa with their authors, and Phorus
Group's own commits. The root of the repository is Mesa's tree. Phorus Group's files are this
folder apart from `copilot-instructions.md` and `workflows/macos.yml`, which are Mesa's.

The core of Mesa is under the MIT licence, and each file keeps its own licence, as
`docs/license.rst` says. Mesa's `AGENTS.md` and `CLAUDE.md` at the root stay as Mesa wrote them.

## What the fork changes

Everything outside this list is upstream Mesa. The changes are KosmicKrisp commits copied from
Mach9's branch `macos-patched` of `athei/mesa`, with their authors, in `git log upstream..main`.
They add the Vulkan features that vkd3d-proton needs to run Direct3D 12 on KosmicKrisp and that
upstream KosmicKrisp does not have yet:

- 64-bit atomics
- sparse resources
- min and max sampler reduction, emulated before Apple GPU family 10
- `VK_EXT_transform_feedback`
- `VK_EXT_device_generated_commands`, with geometry shaders
- `VK_KHR_compute_shader_derivatives`
- pipeline statistics queries
- denormal preserve and flush-to-zero modes for 32-bit floats
- single-texel alignment for texel buffer views
- timestamp queries that share counter heaps and resolve in fewer calls, and barriers and query
  writes ordered after the work they belong to

[conventions/03-kosmickrisp-features.md](conventions/03-kosmickrisp-features.md) has the state and
the check of each feature.

## Branches

| Branch | What it has |
|---|---|
| `upstream` | Mesa's `main` |
| `main` | `upstream`, the copied KosmicKrisp commits and Phorus Group's commits. The default branch. |
| `merge/<upstream tag>` | One merge of Mesa into `main`, merged by pull request |

## Building

KosmicKrisp alone, from Mesa's `docs/drivers/kosmickrisp.rst`, with full Xcode and the Metal
toolchain:

```bash
brew install meson ninja cmake pkg-config llvm libclc spirv-llvm-translator spirv-tools
pip3 install mako packaging pyyaml
meson setup build --native-file .github/native.txt --buildtype=release -Dplatforms=macos \
  -Dvulkan-drivers=kosmickrisp -Dgallium-drivers= -Dopengl=false -Dzstd=disabled \
  -Dbuild-tests=true --prefer-static
meson compile -C build
meson test -C build
```

## Releases

A release is named by the Mesa version in `VERSION` and the CalVer of the day, such as
`27.0.0-devel-2026.12.1-<short sha>`. "Draft Release" in the Actions tab makes the draft on `main`,
and publishing it runs "Release Build". That workflow builds KosmicKrisp for arm64 with
`scripts/build-macos.sh` and uploads `mesa-<tag>-arm64.tar.xz` and `SHA256SUMS`. The file has the
driver, the Homebrew libraries it links and its driver file in `stage`, the licence files in `src`
and the commit it was built from in `release.json`. Run by hand with a tag, "Release Build" builds a
draft from the commit the draft targets and a published release from its tag, and builds the file
only when the release does not have it.

## Sending a change upstream

Mesa's `AGENTS.md` asks that no merge request or comment is posted to Mesa's GitLab by an agent. A
person sends each KosmicKrisp change to Mesa as a merge request, tested against the Vulkan
conformance suite as `docs/drivers/kosmickrisp.rst` asks, and the change stays in `main` whatever
the reply.

## Building and contributing

See [Contributing guidelines](CONTRIBUTING.md).

## Authors and acknowledgment

Mesa is written by the authors in its history. KosmicKrisp is written by LunarG and its
contributors. The fork is maintained by the [Phorus Group](https://phorus.group) team.
