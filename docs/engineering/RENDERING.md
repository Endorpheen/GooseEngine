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

## Stage 3 implementation details

The [scene adapter](../../arena/session.goose) builds the world between beginGraphics and endGraphicsSetup. It also supplies emitter placement, input dispatch and the connection between game controls and window events. New scenes can use the engine's triangle, volume, collision, navigation, light and page APIs. The builder still combines modules into a single game compilation unit. Shader color choices and procedural material conventions remain tuned to the foundry.

### Geometry and scheduling

A logical detail page has two mesh representations in CPU memory. The stage 3 level contains 112 page IDs. Stage 4 uses 108 after opening the adjoining halls. A projected radius above 57 pixels selects the finer representation, 17–57 selects the coarser one, and smaller features use the parent surface. The draw cache maps logical IDs onto up to 128 physical slots. It evicts the least recently used slot outside the current draw list. Each slot holds at most 1,024 vertices. This is a bounded working set for decorative details, with CPU memory backing. The main structural mesh remains resident. A scene that needs more than 128 simultaneous detail pages must extend the cache.

The GPU computes conservative view-frustum tests on static draw packets from the camera rows. A compute-to-indirect barrier makes the resulting instance counts visible to vkCmdDrawIndirect. In the [packet test](../../results/third/indirect.log), 695 of 940 packets remained visible. A [single draw](../../results/third/direct-draw.log) produced the same final image with similar throughput. The packet implementation demonstrated culling, with no established FPS advantage for this level.

The engine uses a persistent [Goose audio worker](../../engine/workers.goose) with pthread and semaphore interfaces. While it mixes a block, the main thread builds geometry, submits Vulkan commands and presents the previous frame. Both synchronize before gameplay can mutate the next block's state. GOOSE_THREADS=1 disables the worker. GOOSE_INDIRECT=0 disables compute culling. Neither changes render resolution.

### Lighting

[Acceleration structures](../../engine/acceleration.goose) use a static BLAS, a dynamic BLAS and a two-instance TLAS. The CPU describes geometry using Vulkan device addresses. Vulkan builds acceleration structures on the GPU. Static geometry is built once per graphics configuration, moving geometry and the top level every frame. The Vulkan ray-query shader uses opaque triangle traversal. It does not include UI, viewmodels, flame volumes or streamed ornaments in the acceleration structures.

The [path integrator](../../engine/paths.goose) reconstructs secondary normals from triangle edges and looks up vertex colors and procedural material parameters. The primary hit comes from rasterization. Diffuse paths use cosine-weighted directions. A rough specular approximation and refracted direction model polished and transmissive surfaces. Thin inspection panes in the side rooms use a nominal index of refraction of 1.48. The model omits a second physical glass boundary, dispersion and caustics. The three-interaction path mode supports local next-event visibility and stochastic diffuse bounces. It is a bounded hybrid estimator with clamping, approximate material sampling and an ambient term. It is not a converged, unbiased reference renderer.

[Probe mode](../../engine/probes.goose) evaluates a 32 × 44 × 8 grid every frame in stage 4, up from 32 × 24 × 8. Each of the 11,264 probes samples 12 spherical directions and traces up to two interactions per direction. A compute-to-fragment barrier precedes trilinear interpolation at the shaded point. Direct visibility is still evaluated per fragment. Probe interpolation approximates low-frequency transport and may leak through thin partitions. Probe mode is a separate lighting method, not per-pixel Path X3. It does not rescale the color or depth buffers.

The [volume shader](../../engine/volume.goose) intersects a tilted ellipsoid, then integrates emission and transmission along the ray with 3, 5, 7 or 9 midpoint samples. Premultiplied color blending preserves the underlying distance attachment. Airborne density uses a separate animated field with a rising component over the lava channels. These are procedural density models with no combustion or fluid solver.

The HDR camera uses a nominal f/4 aperture, 1/60 s exposure and ISO 800. The reference luminance of 144 cd/m² gives a neutral multiplier for these settings. Each EV of compensation doubles the linear input to the tone curve. The output remains SDR. No instrument-based scene luminance calibration was performed.
