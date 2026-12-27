# The Red Canopy

Cross the pool deck through the central north opening at X = 64, Z = 20. The tiled floor continues into the conservatory without a level switch. The [route test](../../tests/physics.goose) walks from the deck to the grove and back.

| Early model | Revised anatomy and scale shading | Understory |
|---|---|---|
| ![First pass](../../screenshots/canopy/firstgreen.png) | ![Second pass](../../screenshots/canopy/junglegreen.png) | ![Plants](../../screenshots/canopy/jungleorchid.png) |

[Bird poses](../../arena/bird_pose.goose), [marchers](../../arena/procession.goose), [trees](../../arena/garden.goose) and circus performers use the same [skinning pass](../../engine/skinning.goose). The CPU evaluates joint transforms and prepares each palette. Vulkan compute blends two influences per vertex. The resulting buffer feeds shadow draws, surface rendering, hit records and acceleration structures. Skin construction does not reduce bounce count or resolution. The [campaign after moving the birds to compute](../../results/fifth/skin-campaign.log) still ended with 12 kills, 60 boss hits and 45 player health. The CPU geometry fallback retains the older bird poses.

The procession uses six lanes and 216 marchers by default. Per-character phase, gaze, blink, face proportions, pigmentation and arm motion vary. Near and distant meshes contain 17,322 and 1,458 vertices respectively. The [cloth solver](../../engine/fabric.goose) integrates 20 pinned 11 × 7 grids on the CPU and sends their displacements to the GPU. It approximates transverse waves, drag and sag. There is no self-collision. The canopy chant uses the same offline voice as the [story recordings](../game/VOICE.md). Goose mixes seven delayed and pitch-shifted voices.

## Celestial lighting

| Three suns | Eclipse | Five moons |
|---|---|---|
| ![Day](../../screenshots/canopy/day2.png) | ![Eclipse](../../screenshots/canopy/totality.png) | ![Night](../../screenshots/canopy/skyfinal.png) |

The [orbital clock](../../engine/sky.goose) repeats every 60 seconds. Three independently projected depth maps feed the surface and atmospheric lighting. The two additional moons contribute unshadowed fill. Clouds are advected procedural sky layers. The [leaf model](../../engine/organic.goose) uses a thickness-dependent transmission approximation. Neither cloud transport nor tissue scattering is a full volumetric simulation.

For a fixed camera set GOOSE_SHOT=32, GOOSE_PASS=10, GOOSE_QUALITY=3, GOOSE_RT=3 and GOOSE_SKY_MS=11800, 15000 or 45000. Shot 26 looks along the floor. At 12000 ms, inspection passes [16](../../screenshots/canopy/sun16.png), [17](../../screenshots/canopy/sun17.png) and [18](../../screenshots/canopy/sun18.png) isolate each sun's contribution to surfaces. Use [day](../../screenshots/canopy/noon.png) and [night](../../screenshots/canopy/nightfill.png) to compare the same view. The camera controls use the capture setup in the [README](../../README.md).

## Measurements

With the [Stage 5 setup](STAGE5.md) use GOOSE_GARDEN=1 GOOSE_FRAMES=240 and unset GOOSE_REPLAY. The e43a423 build used SnowWing 0.3.6, 3840 × 2160 Ultra, RTX 4070, Xvfb and 30 warmup frames. The camera stays at the entrance. The interval covers 4 seconds of simulation, not an entire day.

| Mode | FPS | 1% low | P99 ms | Max ms |
|---|---:|---:|---:|---:|
| [Raster](../../results/fifth/canopy216-raster.log) |93.18|72.28|12.895|15.243|
| [RT Shadows](../../results/fifth/canopy216-shadows.log) |91.10|69.38|13.145|15.224|
| [Hybrid](../../results/fifth/canopy216-hybrid.log) |95.79|75.65|11.525|14.128|
| [Path X3](../../results/fifth/canopy216-path.log) |42.98|37.70|26.315|26.762|
| [RT Probes](../../results/fifth/canopy216-probes.log) |94.88|70.98|13.725|14.480|

Path X3 missed 235 deadlines. A separate earlier center-of-crowd test at 58e4c26, before the celestial lighting update, processed 1,455,918 skinned vertices at [93.05 FPS in Hybrid](../../results/fifth/inner-hybrid.log) and [38.72 in Path X3](../../results/fifth/inner-path.log). These numbers describe different builds and viewpoints.
