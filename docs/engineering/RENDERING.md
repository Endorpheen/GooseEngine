# Rendering Fried Goose Arena

## Frame data

Each vertex contains three vec4 values with 32-bit components. They store homogeneous position, color and procedural surface parameters. Smooth lofts reuse attribute lanes for interpolated normals. [Mesh generation](../../engine/mesh.goose) writes batches of 4,096 vertices into mapped Vulkan memory. Static triangles are generated when the graphics mode starts. The first three vertices form a fullscreen triangle. The game updates the skeletal anchors, feathers, mechanisms, effects, weapon and interface each frame.

For two-slot MIT-SHM presentation, dynamic vertices alternate at a stride of 180,000 vertices. The CPU can simulate and build the next frame while the GPU renders the previous one. The [GPU culling pass](../../engine/indirect.goose) processes 192-vertex packets and writes indirect commands. [Detail pages](../../engine/stream.goose) use projected size to select the parent, coarse geometry or fine geometry. The current cache has 128 slots of 1,024 vertices. Cosmetic pages are separate from collision and acceleration structures.

The [Goose encoder](../../engine/shaders.goose) emits SPIR-V words directly. Raster shaders originally used SPIR-V 1.0. The compute and ray-query paths use newer module versions. Four dot products transform each vertex using the camera rows. The remaining 64 bytes of push constants hold camera position, time, local and projectile lights, projection data and per-frame parameters.

## Lighting and materials

1. [Lighting](../../engine/light.goose) writes RGBA16F and D32. Alpha stores distance, with zero reserved for UI and a negative sign identifying lava. Opaque triangles use EarlyFragmentTests. Flames use a separate pipeline with animated density cutouts.
2. The microfacet model combines GGX distribution, a Schlick geometry term and angle-dependent Fresnel reflection. Procedural world-space noise supplies normal detail, roughness and metallic variation. Material values are artist-selected and have no photometric calibration.
3. Boss and projectile lights attenuate with distance. [Directional shadows](../../engine/shadows.goose) use a filtered depth map. The roof is excluded to admit light. The engine integrates airborne density along the camera ray, using a moving field for smoke without fluid simulation.
4. [Hardware ray queries](../../engine/acceleration.goose) use a static bottom-level structure for the arena, a rebuilt one for moving geometry and a top-level structure for both. [Secondary paths](../../engine/paths.goose) fetch triangle data on the GPU. Mode 1 traces local visibility, mode 2 adds a secondary ray for selected surfaces, and mode 3 traces up to three secondary interactions. The first hit is rasterized. The estimator is approximate and can produce noise. [Spatial reconstruction](../../engine/reconstruct.goose) filters indirect radiance separately using depth and surface orientation. No previous color frame is blended into the result.
5. [Post-processing](../../engine/post.goose) uses nearby distances for approximate screen-space occlusion. Floor reflections in raster modes trace projected rays against depth and cannot see offscreen geometry. The [radiance pyramid](../../engine/pyramid.goose) replaces sparse displaced highlight samples. Heat distortion is confined to the lava mask. Spatial edge filtering, an ACES-style curve and approximate gamma encoding produce SDR output from the HDR pipeline.

## Presentation

[WSI](../../engine/present.goose) uses GPU blits, semaphores and a swapchain. The application does not read frame pixels on the CPU in this mode. The driver controls the transfer to a virtual X server. [MIT-SHM](../../engine/shared.goose) imports a host buffer into Vulkan. The GPU writes into it and the X server reads it without another application-side copy. This path still transfers data to RAM. Two slots increase throughput at the cost of a frame of latency. The engine waits before reusing a displayed slot and calls drainFrames before teardown.

## Presets

| Feature | Low | Medium | High | Ultra |
|---|---|---|---|---|
| Material noise | Base | Extra layer | Extra layer | Extra layer |
| Directional shadow map | Off | 1024² | 2048² | 4096² |
| Screen-space reflection | Off | 5 steps | 8 steps | 11 steps |
| Volumetric integration | Off | 2 steps | 4 steps | 6 steps |
| Edge filtering | Off | Spatial | Spatial | Spatial |

The [stage 2 measurements](../history/BENCHMARKS.md) predate depth-map shadows and the radiance pyramid. That version used analytical shadows for the body, then wings and columns as quality increased. Its glare filter used 4, 8, 8 and 16 spiral taps from Low through Ultra. Contrast filtering increased with the preset. The initial roadmap called for independent material parameters, spatial culling, scene shadow maps, temporal reconstruction and per-pass GPU timestamps.

## Comparing engines

A controlled comparison needs the same assets, camera, lighting, image quality, simulation, presentation method and hardware. Current results compare Goose Engine configurations only. Whole-program timings include CPU and presentation work. The newer benchmark also reports the GPU command interval.
