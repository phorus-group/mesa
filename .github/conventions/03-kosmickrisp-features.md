# KosmicKrisp features

The Vulkan features vkd3d-proton needs for Direct3D 12 that upstream KosmicKrisp lacks, in the
order of the plan of the tannin engine. A feature is done when its check passes on the reference
Mac, an M2 Pro, and on an M3 or later.

## Rules

- Each feature has one row. A change that adds or fixes one updates its row in the same pull
  request.
- The check of a row is run on the test Macs, and its result goes into `compat-data/records/` of
  the tannin monorepo.

| Feature | State in `main` | Check |
|---|---|---|
| 64-bit atomics | "kk: Implement 64-bit atomics" from Mach9. `shaderBufferInt64Atomics`, `shaderSharedInt64Atomics` and `VK_EXT_shader_image_atomic_int64` are advertised. `VK_KHR_shader_atomic_int64` is still off in `kk_physical_device.c`. | The conformance group of `VK_KHR_shader_atomic_int64` passes on M2 and M3, and `docs/features.txt` lists `kk` for it |
| Sparse binding | "kk: Add sparse resources" from Mach9. `sparseBinding` is advertised. | vkd3d-proton reports 12_0 without `VKD3D_FEATURE_LEVEL`, and `d3d12_sparse.c` passes |
| Min and max filters on M1 to M4 | "kk,nir: Emulate sampler min/max reduction before Apple family 10" from Mach9 | The conformance group of `VK_EXT_sampler_filter_minmax` passes on M2 |
| Transform feedback | "kk: Add VK_EXT_transform_feedback" from Mach9 | `d3d12_streamout.c` passes |
| Mesh shaders | Not started. Only when a game of the list needs them. | `d3d12_mesh_shader.c` passes |
| Ray tracing | Not started. Only when a game of the list needs it, on M3 or later. | `d3d12_raytracing.c` passes |
