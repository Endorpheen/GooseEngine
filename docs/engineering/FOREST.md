# The northern woodland

Leave the conservatory through the [north portal](../../screenshots/forest/clearing.png) at X = 64, Z = 60. The [woodland](../../arena/woodland.goose) is a continuous one-kilometre-square exploration region. The [terrain and climate](../../engine/ecology.goose) evaluate deterministic 32 m tiles in a moving window. Tree seeds and collision use the same positions. Tree geometry has two distance levels. The GPU deforms branches and evaluates terrain elevation from the same analytic field used for movement. Newly visible terrain reuses resident bind geometry, without a separate level load.

[Summer](../../screenshots/forest/spruce.png) · [Snow cover](../../screenshots/forest/powder.png) · [Remote hillside](../../screenshots/forest/outpost.png) · [Early tufts](../../screenshots/forest/closehare.png) · [Revised coat](../../screenshots/forest/tufts.png)

[Hares](../../arena/hares.goose) use twelve pose transforms each. The [coat](../../engine/fur.goose) uses tapered geometry and bind-space shading, not a separate hair simulation for every strand. All 118,803 vertices per animal, including the coat, enter the depth and acceleration builds. Their jump controller samples trunk clearance, chooses a landing site and integrates ballistic flight. Landing impulses perturb the camera and branches, scatter particles and compact snow. No kill objective is associated with these creatures.

The [snow pass](../../engine/snow.goose) renders six-arm translucent profiles over camera-facing geometry, transports flakes in wind and adds atmospheric extinction. Ground, branches and coats have distinct settling rates. Footprints use a bounded history of 64 stamps, with up to 16 affecting a terrain tile. The deposition model is approximate. It does not resolve individual ice crystals or conserve precipitation across every surface.

## Full-geometry blizzard stress test

Use the [Stage 5 setup](STAGE5.md) on an RTX 4070, with the [0.3.7 compiler](SNOWWING037.md), Xvfb at 3840 × 2160 and a fresh configuration. Unset the other route and capture overrides. Repeat with GOOSE_HERD set to 8, 16, 32 and 48.

```sh
GOOSE_FOREST=2 GOOSE_HERD=32 GOOSE_STORM=1 GOOSE_SEASON_MS=90000 GOOSE_SKY_MS=11900 \
GOOSE_WIDTH=3840 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_FIXED=1 GOOSE_FRAMES=420 \
GOOSE_CAPTURE_LAST=1 GOOSE_AUDIO=null ./FriedGooseArena
```

The elevated test camera holds the same view. The sky is fixed for the comparison, while precipitation, gusts, deposition, jumps and deformation advance. Each trial has 30 warmup frames and 420 measured intervals at 60 simulation steps per second. The frustum column counts final-frame centers inside the camera frustum before occlusion. Trees can still hide animals. The default group of eight uses the roaming spawn layout. Higher counts use staggered rows. See the [native 4K capture](../../screenshots/forest/blizzard-32.png).

| Hares and log | Centers | Landings | Final vertices | FPS | 1% low | 0.1% low | P99 ms | Worst ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](../../results/fifth/blizzard-8.log) |5|8|2,342,589|44.67|39.35|38.07|24.905|26.264|
| [16](../../results/fifth/blizzard-16.log) |13|16|3,293,013|40.65|35.55|34.82|27.615|28.718|
| [32](../../results/fifth/blizzard-32.log) |29|32|5,193,861|33.86|29.46|28.99|33.765|34.488|
| [48](../../results/fifth/blizzard-48.log) |43|48|7,094,709|29.26|25.27|25.08|39.205|39.865|

| Hares | CPU % | GPU % | GPU build and RT data ms | GPU HDR and rays ms | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|
| 8 |44.10|99.13|3.720|14.504|709.78|1,139.41|
| 16 |40.60|100|4.983|15.452|798.64|1,268.47|
| 32 |35.74|100|7.946|16.474|1,015.00|1,526.85|
| 48 |31.29|100|10.989|17.368|1,156.38|1,785.16|

Each run missed 419 of 420 deadlines. The largest growing component was GPU skinning and acceleration preparation. This test does not meet the sustained 60 FPS goal. [Regression output](../../results/fifth/forest-tests.log) includes a return trip through the portal, separate deposition rates, stamp layout and jump trajectories.

## Thaw, ice and traction

[Surface water](../../engine/phase_change.goose) transfers water-equivalent mass between snow, liquid and ice. The conservation check applies to internal phase changes. Precipitation and drainage are external terms. Temperature follows the accelerated year, with a second short-period variation. Analytic depressions retain meltwater and lower grip when frozen. CPU motion and GPU vertices use the same basin centers and radii. Ice affects acceleration, braking and lateral drift. The fixed terrain mesh interpolates the water boundary, so small shore details can differ from the analytic collision surface.

| Snow | Meltwater | Refrozen |
|---|---|---|
| ![](../../screenshots/forest/thaw-0.png) | ![](../../screenshots/forest/thaw-1.png) | ![](../../screenshots/forest/thaw-2.png) |

These are controlled states using GOOSE_SHOT=50, GOOSE_THAW=0, 1 or 2, GOOSE_SEASON_MS=90000, GOOSE_SKY_MS=12000, GOOSE_BATH_TICK=90, GOOSE_PASS=10 and Path X3. The second and third snapshots seed the same winter reservoir, advance the phase solver through a warm interval and optionally apply a freeze. They do not measure real-time melting speed. The [56 checks](../../results/fifth/phase-tests.log) include conservation and the traction response.

The 420-frame storm workload above was repeated after the change. Every hare used the full 118,803-vertex mesh. Each mode used the same wind, snow, 162 trees and camera. The four Path X3 runs missed 419 deadlines apiece. The 0.1% low describes a single frame here.

| Path X3 | FPS | 1% low | 0.1% low | P99 ms | Max ms | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [8](../../results/fifth/phase-8-3.log) |45.32|39.31|38.27|24.885|26.129|45.91|99.62|709.52|1,139.41|
| [16](../../results/fifth/phase-16-3.log) |39.71|34.84|34.76|28.665|28.767|40.83|100|798.35|1,268.47|
| [32](../../results/fifth/phase-32-3.log) |33.56|29.28|28.56|33.795|35.012|36.01|100|1,015.14|1,526.85|
| [48](../../results/fifth/phase-48-3.log) |29.54|25.08|24.87|39.335|40.200|30.99|100|1,155.15|1,785.16|

| 32 hares | FPS | 1% low | 0.1% low | P99 ms | Late | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/fifth/phase-32-0.log) |110.49|82.49|73.98|11.125|0|105.37|96.07|869.17|1,112.66|
| [RT Shadows](../../results/fifth/phase-32-1.log) |64.52|52.44|47.01|17.945|45|67.17|99.12|1,008.16|1,323.66|
| [Hybrid](../../results/fifth/phase-32-2.log) |63.07|52.31|48.47|18.415|72|65.75|99.00|1,012.34|1,387.47|
| [Path X3](../../results/fifth/phase-32-3.log) |33.56|29.28|28.56|33.795|419|36.01|100|1,015.14|1,526.85|
| [RT Probes](../../results/fifth/phase-32-4.log) |63.38|53.36|50.05|18.305|82|65.17|99.00|1,016.55|1,323.85|

## Forest floor and water

The near stem uses 23 intervals and 36 samples around a fluted cross section. Roots split into two tapered segments. Branch weight now follows distance from the trunk, keeping foliage and twigs on the same transform. Each 4 m ground patch contains 79 clumps of nine grass blades, fallen leaves and a seven-frond fern. Patches repeat at different rotations and heights within 15.7 m of the camera. The GPU evaluates ground elevation and snow impressions for these meshes. Moss is a material layer. The terrain mesh still uses 1.33 m spacing, so small gaps are possible on steep slopes.

The visible and refracted ground share a world-space material function. The bark relief combines longitudinal channels and fine grain. A height-dependent extinction term varies the fog density. In Hybrid and Path X3 a reflected ray that escapes the forest samples the animated sky. The first transmission hit includes sediment variation. Later bounces use the compact hit material.

| Shot | Before | After |
|---|---|---|
| Hybrid, after flash | [Bank](../../screenshots/forest/snellafter.png) | [Ground cover](../../screenshots/forest/groveafter.png) |
| Path X3, lightning | [Bank](../../screenshots/forest/snellflood.png) | [Ground cover](../../screenshots/forest/groveflood.png) |
| Hybrid, hillside | [Trees](../../screenshots/forest/outpost.png) | [New stems](../../screenshots/forest/groveout.png) |

For the first two rows use GOOSE_SHOT=51, GOOSE_RAIN=1, GOOSE_PASS=10, GOOSE_FIXED=1, GOOSE_WIDTH=1920, GOOSE_QUALITY=3, GOOSE_SKY_MS=9000. Set GOOSE_RT=2 with GOOSE_BATH_TICK=292 or GOOSE_RT=3 with GOOSE_BATH_TICK=95. The hillside uses shot 48, Hybrid, season 30000 ms, sky 11900 ms and tick 66.

All [58 checks](../../results/fifth/grove-tests.log) passed with an 8192 KiB stack. The [reentry protocol](HYDROLOGY.md) again produced byte-identical final frames for the [primed](../../results/fifth/grove-1.log) and [returning](../../results/fifth/grove-2.log) observers. These images match across routes within each build. Window preparation took 7.362 ms on frame 6 of the returning run. The crossing occurred on frame 85.

| 4K Path X3, return | Final vertices | FPS | 1% low | P99 ms | GPU HDR and rays ms |
|---|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/reentry-2.log) |1,948,905|30.58|25.37|39.105|24.753|
| [After](../../results/fifth/grove-2.log) |2,115,765|25.89|22.39|44.365|30.010|

GPU utilization reached 100% in both trials. The added cost is present even with a primed window. These runs combine changes to coverage, geometry and shading and cannot isolate a single cause.

### Repeat of the 32-hare storm

Use the full-geometry blizzard command above with the same five GOOSE_RT values. The previous phase-change measurements predate regional runoff.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/fifth/grove-32-0.log) |103.70|63.30|62.07|15.615|16.108|105.93|93.33|869.26|1112.60|
| [RT Shadows](../../results/fifth/grove-32-1.log) |61.09|50.12|47.24|18.965|21.164|68.60|99.26|1008.73|1323.66|
| [Hybrid](../../results/fifth/grove-32-2.log) |59.87|52.01|50.40|18.965|19.839|67.16|99.55|1010.70|1387.47|
| [Path X3](../../results/fifth/grove-32-3.log) |33.91|29.68|28.94|33.305|34.545|39.39|100.00|978.08|1526.85|
| [RT Probes](../../results/fifth/grove-32-4.log) |60.59|49.57|47.15|19.285|21.206|70.11|99.42|1005.64|1323.85|

Each run drew 162 trees and 32 hares with 29 centres in the final frustum. Only Raster met every 16.67 ms deadline. The 0.1% low represents a single frame in this sample.

## Dynamic acceleration structures

The [Vulkan builder](../../engine/acceleration.goose) keeps the static BLAS and rebuilds the top-level structure each frame. The main dynamic BLAS can update in place. The final skin job separates the stable prefix from variable geometry such as landing debris. A suffix of up to 65,536 triangles gets a separate build. A larger suffix stays in the main build. Each instance carries its first triangle in the custom index, so [ray queries](../../engine/paths.goose) can address both the full vertex stream and compact hit records across frame slots.

These historical runs used GOOSE_REFIT=4. The current [automatic interval](#scaling-the-dynamic-blas-build-interval) depends on the triangle count. A changed triangle count, job count, bind mesh or slot-relative output layout forces a new build. An early build also occurs if the root moves more than 0.5 m or the horizontal component of its first basis vector changes by more than 0.3 in Euclidean distance. This is a heuristic for traversal cost. Refit still processes the current full geometry and no triangle count, resolution or ray depth is reduced. Set GOOSE_REFIT=0 for the single dynamic BLAS rebuild control.

### Interval selection

Repeat the 32-hare storm command above. Each row represents one 420-frame run on the RTX 4070, with 30 warmup frames included in BLAS counters. The interval sweep preceded the motion guard. The GPU preparation column includes transfers, skinning, hit data and acceleration structures. The slowest frame is the 0.1% low sample.

| Path X3 build | FPS | 1% low | P99 ms | Worst ms | GPU preparation ms | HDR and rays ms |
|---|---:|---:|---:|---:|---:|---:|
| [edf331a](../../results/fifth/preRefit-32-3.log) |33.35|28.67|33.995|36.412|8.429|16.231|
| [0](../../results/fifth/trial0-32-3.log) |33.60|29.25|33.925|34.584|8.347|16.180|
| [4](../../results/fifth/trial4-32-3.log) |38.18|30.65|32.095|33.259|4.443|16.430|
| [8](../../results/fifth/trial8-32-3.log) |38.65|28.83|33.785|36.552|3.792|16.778|
| [16](../../results/fifth/trial16-32-3.log) |37.16|22.11|42.595|48.716|3.441|18.087|
| [4 with motion guard](../../results/fifth/motion-32-3.log) |38.83|30.11|32.215|33.883|4.623|16.144|

The interval of 16 had a 38.930 ms peak HDR and ray pass. With the motion guard the peak was 17.585 ms, versus 21.123 ms at the same interval of four without the guard. The guarded version did not improve every percentile. It performed 311 refits, 139 full dynamic builds including 47 early pose rebuilds, and 156 separate suffix builds. VRAM increased from 1526.85 to 1540.29 MiB compared with edf331a.

### Final build

With GOOSE_REFIT=0 the [same executable](../../results/fifth/control-32-3.log) reached 34.26 FPS, 29.42 FPS at 1% low, P99 33.535 ms and 8.136 ms for GPU preparation. Its last frame matched edf331a exactly. The default run differed from that frame in 12 channel values, each by one 8-bit step. The [comparison](../../results/fifth/refit-images.log) lists SHA-256 hashes followed by byte positions and octal values from cmp -l. This checks a single endpoint. [Regression checks](../../results/fifth/refit-tests.log) exercise slot rotation, periodic rebuilds, layout changes and sudden turns.

| Mode and hares | FPS | 1% low | 0.1% low | P99 ms | Worst ms | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Raster 32](../../results/fifth/motion-32-0.log) |105.57|64.77|62.32|15.095|16.045|104.85|96.73|865.83|1112.60|
| [RT Shadows 32](../../results/fifth/motion-32-1.log) |79.89|52.46|47.32|18.165|21.130|83.42|98.10|1004.26|1337.10|
| [Hybrid 32](../../results/fifth/motion-32-2.log) |77.00|53.89|52.96|18.305|18.878|82.91|97.38|1016.34|1400.91|
| [Path X3 32](../../results/fifth/motion-32-3.log) |38.83|30.11|29.51|32.215|33.883|45.48|100|977.94|1540.29|
| [RT Probes 32](../../results/fifth/motion-32-4.log) |78.18|53.71|50.27|17.875|19.892|81.05|97.80|1010.46|1337.29|
| [Path X3 8](../../results/fifth/motion-8-3.log) |48.66|41.45|40.47|23.685|24.708|53.94|99.21|709.76|1148.47|
| [Path X3 48](../../results/fifth/motion-48-3.log) |34.47|27.17|26.87|36.525|37.202|40.43|100|1157.67|1801.41|

Only Raster met every 16.67 ms deadline. The 48-hare run ended at 7,348,611 vertices with 43 hare centres in the frustum. All 48 landed during the test.

### Combat regression

For the [combat replay](STAGE5.md) use GOOSE_REPLAY=1, GOOSE_FRAMES=1657, GOOSE_RT=3 and GOOSE_CAPTURE_LAST=1 with the same 4K Ultra fixed-step setup and no forest overrides. Both runs ended with 97 shots, 12 pelicans killed, zero Warden HP, 45 player HP and byte-identical final BMP files.

| GOOSE_REFIT | FPS | 1% low | P99 ms | Worst ms | GPU preparation ms | Over 16.67 ms |
|---|---:|---:|---:|---:|---:|---:|
| [0](../../results/fifth/refit-combat-0.log) |60.25|49.69|19.815|21.343|1.424|848|
| [4](../../results/fifth/refit-combat-4.log) |60.88|50.32|19.445|21.191|0.983|751|

This replay covers the final fight. Mean throughput alone does not demonstrate a sustained 60 FPS.

## Per-view rejection of animated meshes

The [visibility pass](../../engine/skin_visibility.goose) builds bind-space boxes per joint from the same vertex positions and joint pairs that the skin kernel consumes. Each frame the CPU transforms those boxes using the uploaded palette and encloses their union. The convex blend of any two transformed positions stays inside this box. The fur displacement has an extra wind margin. Terrain and ground cover use a separate height function and always pass this test. Missing bounds fall back to drawing the mesh.

The camera and each orbital shadow map test their own clip planes. Surviving draws retain their original order, including non-skinned gaps between jobs. Off-screen objects can still cast shadows. Skinning, acceleration structure construction, ray visibility and projector passes still see the full geometry.

Repeat the 420-frame 4K Ultra Path X3 blizzard command above with GOOSE_SKIN_CLIP set to 0 (off), 1 (solar maps), 2 (camera depth and HDR), or 3 (both, default). The vertex counters include warmup and count repeated submissions across passes. Each run drew 162 trees. These are individual runs, not a significance test.

| Hares and mask | FPS | 1% low | P99 ms | GPU shadow ms | CPU other mesh ms | GPU total ms |
|---|---:|---:|---:|---:|---:|---:|
| [32, ae82e6d](../../results/fifth/baseClip-32-3.log) |37.73|27.96|35.315|2.605|8.550|25.508|
| [32, 0](../../results/fifth/clip0-32-3.log) |37.59|28.98|34.105|2.620|8.658|25.638|
| [32, 1](../../results/fifth/clip1-32-3.log) |38.45|29.69|33.005|2.169|8.940|24.953|
| [32, 2](../../results/fifth/clip2-32-3.log) |37.67|28.91|33.835|2.595|8.766|25.457|
| [32, 3](../../results/fifth/clip3-32-3.log) |38.32|29.42|33.515|2.192|8.810|24.851|
| [48, 0](../../results/fifth/clip0-48-3.log) |33.32|25.64|38.415|3.257|8.697|28.984|
| [48, 3](../../results/fifth/clip3-48-3.log) |34.13|25.71|38.205|2.308|8.922|27.893|

The shadow pass showed the clearest saving. Mask 3 skipped 4.37 million solar vertex submissions per frame with 32 hares and 8.93 million with 48. Both workloads remained GPU-bound. Mask 1 recorded the highest mean throughput with 32 hares. The additional camera test saved about 828,000 vertex submissions per frame across its two passes but had little effect on this wide shot.

The [63 checks](../../results/fifth/clip-tests.log) ran with an 8192 KiB stack. [Final image hashes](../../results/fifth/clip-images.log) matched within each herd size. For the six additional paired captures use GOOSE_WIDTH=1920, GOOSE_RT=3, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_PASS=10 and GOOSE_BATH_TICK=106. Use shot/sky millisecond pairs 26/11900, 29/26000, 35/45000, 47/700, 48/18000 and 51/45000. Each pair matched byte for byte with masks 0 and 3. These checks cover selected images only.

The same 1657-frame combat replay with [mask 0](../../results/fifth/clip-combat-0.log) and [mask 3](../../results/fifth/clip-combat-3.log) ended in victory with identical final images. The camera rejected 457,019,616 submissions across the full run including warmup. There were no orbital shadow passes. Mean FPS changed from 59.22 to 59.14 and P99 from 20.175 to 20.325 ms. These results show no measurable speedup in combat.

## Branch structure and seasonal growth

The [woodland](../../arena/woodland.goose) uses two branching profiles each for conifers and deciduous trees. A continuous tapered section joins each main branch at its elbow. Nearby conifers use nine shoots per spray with twelve tapered needle triangles on each shoot. Near broad leaves have a raised midrib and eight triangles. Both detail levels sample the same primary branch angles. The transition still changes the number of branches and the foliage silhouette.

The [skinning kernel](../../engine/skinning.goose) supports an optional one-based attachment vertex in the fourth weight lane. All vertices of an attached leaf share the branch influence at the petiole. The kernel applies staggered growth around that pivot before the normal two-joint deformation. The wind and seasonal controls are independent. In winter the woody structure retains its span. Foliage contracts to small buds. Falling particles remain separate from the attached geometry. This is a seasonal approximation.

The additional templates occupy 724,143 of 753,664 bind vertices. The preallocated buffer grew by 10 MiB per copy. The [65 checks](../../results/fifth/bough-tests.log) include the pivot index and shared weights. [Image hashes](../../results/fifth/bough-images.log) matched with default clipping and GOOSE_SKIN_CLIP=0 across five views.

Use GOOSE_WIDTH=1920, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_PASS=10 and GOOSE_SKY_MS=11900. Previews are reduced to 860 pixels per view.

- [Conifer comparison](../../screenshots/forest/conifer.png) uses shot 48, Path X3, tick 66 and season 30000 ms. The previous build is on the left.
- [Winter comparison](../../screenshots/forest/leaf-fall.png) uses shot 45, Path X3, tick 37 and season 90000 ms. The previous build is on the left.
- [Summer and autumn](../../screenshots/forest/seasonal-growth.png) use shot 45 and tick 37 of the new build at 30000 and 60000 ms. Set GOOSE_BATH_TICK and GOOSE_SEASON_MS respectively. The gate check uses shot 47, Hybrid, tick 15 and season 14500 ms.

### Native 4K Ultra blizzard

Repeat the 420-frame command above. Each run drew 162 trees. At 32 hares the additional geometry raised the final vertex count by 209,952 and GPU HDR and ray time from 16.272 to 17.307 ms. Hybrid missed 93 deadlines and Path X3 remained below 60 FPS.

| Build and herd | Final vertices | FPS | 1% low | 0.1% low | P99 ms | Worst ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [024a479 Path X3, 32](../../results/fifth/priorTree-32-3.log) |5,447,763|38.55|28.76|28.34|34.285|35.280|46.90|100|1024.67|1540.29|
| [Path X3, 8](../../results/fifth/bough-8-3.log) |2,806,443|45.52|36.94|36.43|26.735|27.445|52.32|99.31|719.91|1158.47|
| [Path X3, 32](../../results/fifth/bough-32-3.log) |5,657,715|36.98|27.82|26.98|35.145|37.063|43.44|100|1014.50|1550.29|
| [Path X3, 48](../../results/fifth/bough-48-3.log) |7,558,563|33.18|25.27|24.99|39.205|40.011|40.54|100|1166.88|1811.41|
| [Hybrid, 32](../../results/fifth/bough-32-2.log) |5,657,715|72.92|45.90|45.02|21.425|22.209|81.66|98.13|987.28|1410.91|

## Ground contact on deformed terrain

The [terrain sampler](../../engine/terrain_follow.goose) reads the three actual GPU positions under each ground-cover vertex after terrain deformation. The terrain pass stores snow depression in the unused fourth color lane. A compute barrier makes both attributes available before the vegetation dispatch. The same geometry then feeds rasterization, shadows and ray queries. Grass no longer evaluates a separate set of snow tracks. Shrubs no longer use a single height for an entire patch.

For the [capture audit](../../tests/terrain_follow.goose), use the fixed 1920-wide Ultra captures above with GOOSE_GROUND_AUDIT=1, GOOSE_PASS=10 and GOOSE_SKY_MS=11900. The audit reads completed Vulkan buffers and solves the triangle plane independently using the three world positions. It checks zero-weight foliage vertices against that plane after subtracting their authored vertical offset. Samples include repeated triangle corners. The previous-model column reconstructs the earlier placement rule on the CPU at the same positions. It is an estimate, not a readback from the earlier executable.

| Shot | Mode | Season ms | Tick | Samples | Previous model max mm | GPU max µm |
|---|---|---:|---:|---:|---:|---:|
| [48, ridge](../../results/fifth/contactridge.log) |Path X3|30000|66|92212|1182.291|22|
| [49, snow imprint](../../results/fifth/contactsnow.log) |Path X3|90000|6|85408|1186.273|8|
| [49, bare ground](../../results/fifth/contactsoil.log) |Path X3|30000|6|85408|1186.273|8|
| [47, entrance](../../results/fifth/contactgate.log) |Hybrid|14500|15|20713|545.610|1|

The audit fails above 0.25 mm or with no samples. [Frame hashes](../../results/fifth/contact-images.log) matched with and without readback. The [66 checks](../../results/fifth/contact-tests.log) include independent plane reconstruction on both sides of the diagonal.

Readback is disabled for play and timing. In the 420-frame 32-hare Path X3 blizzard, [ad681da](../../results/fifth/contactOld-32-3.log) recorded 37.39 FPS and P99 33.375 ms. The [terrain sampler](../../results/fifth/contactNew-32-3.log) recorded 37.09 FPS and P99 34.415 ms. Both reached 5,657,715 vertices and 1550.29 MiB VRAM.

## Understory geometry

The [plant geometry routines](../../engine/ecology.goose) generate curved blades with a raised midrib and rolled edges, paired fern pinnae with a continuous stalk, and bent grass ribbons. Each meadow tuft uses three ribbons and six short blades. The shrub patch now contains eight differently sized rosettes with nine leaves each. Wind displaces leaf tips relative to their roots. Each change affects the geometry used by shadows and ray queries.

Compare the old geometry on the left with the new geometry on the right in [fern detail](../../screenshots/forest/fronds.png) and [ridge vegetation](../../screenshots/forest/ground-cover.png). Both use the ground contact views above. The first is a 550 × 342 crop from (145, 461) in shot 49 on bare ground. The second is a 650 × 372 crop from (100, 650) in shot 48. Both sides already use terrain sampling.

[All 66 checks](../../results/fifth/herbs-tests.log) passed. The [ridge](../../results/fifth/herbsridge.log), [snow](../../results/fifth/herbssnow.log), [bare ground](../../results/fifth/herbssoil.log) and [gate](../../results/fifth/herbsgate.log) audits checked 281,605 vertex samples in total. The largest reported error was 23 µm. This measures attachment accuracy at sampled vertices, not intersection-free leaves over their entire length.

In the 420-frame native 4K Ultra Path X3 blizzard, [32 hares](../../results/fifth/herbs-32-3.log) reached 36.28 FPS with a 27.26 FPS 1% low and P99 35.895 ms. This adds 99,216 vertices compared with the same view at e467669. [48 hares](../../results/fifth/herbs-48-3.log) reached 32.78 FPS with a 24.68 FPS 1% low and P99 40.115 ms. GPU use reached 100% in both runs.

## Takeoff and landing continuity

A counted landing used to hide a broken trajectory. In the [original motion test](../../results/fifth/oldMotion.log), the first flight started at elapsed time −1.226413 s. The [SnowWing reproducer](COMPILER_ISSUES.md#fg-ge-012--native-f64-value-lost-across-a-call-on-snowwing-037) isolates a lost duration. The [jump controller](../../arena/hares.goose) now stores duration and remaining time before sampling destination height. It reserves a landing point up to 1.24 s ahead, checks again at launch and uses the [shortest-arc turn and ballistic helpers](../../engine/rig.goose). The body turns during preparation while the neck tracks the observer at a bounded speed. Foot lift alternates during the pivot. Launch extension and landing compression blend over time. Destination reservation does not test all possible midair collisions.

The [67 checks](../../results/fifth/jump-motion-tests.log) ran on an 8192 KiB stack. The herd test covers 980 steps of 8 ms at X=64, Z=91 in forced winter. Across 32 animals the largest single-step yaw change dropped from 2.809319 to 0.035484 radians. The test recorded 34 starts, 31 landings and 4,710 airborne samples. It checks takeoff heading, horizontal range, predicted endpoint and height relative to the chord. Peak lift was 2.066 m above the chord.

[Jump comparison](../../screenshots/forest/jump-motion.png) shows 59cf4cd above and the corrected motion below. Use GOOSE_SHOT=45, GOOSE_WIDTH=1920, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_RT=3, GOOSE_PASS=10, GOOSE_SEASON_MS=30000 and GOOSE_SKY_MS=11900. Set GOOSE_BATH_TICK to 330, 405 and 500. Each panel crops 800 × 920 at (604, 60) and scales to 415 pixels wide.

The 420-frame 4K Ultra Path X3 blizzard command uses the same camera and settings as above. Motion changes the visible workload, so these runs cannot isolate the cost of smoothing. At 32 hares the early pose rebuild count fell from 47 to zero. GPU preparation fell from 4.959 to 4.682 ms while HDR and rays rose from 17.289 to 18.099 ms. Total throughput did not improve.

| Build and herd | Landings | Final centres in view | FPS | 1% low | P99 ms | Worst ms | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|
| [59cf4cd, 32](../../results/fifth/preTurn-32-3.log) |32|29|35.96|27.20|36.615|36.934|1550.29|
| [Corrected, 32](../../results/fifth/jumpNew-32-3.log) |31|30|35.21|26.41|37.235|39.460|1550.29|
| [Corrected, 48](../../results/fifth/jumpNew-48-3.log) |46|46|33.50|23.84|41.355|42.934|1811.41|

## Coat attachment and illumination

The [coat generator](../../engine/fur.goose) places ribbon roots on the rendered oval triangles using the same latitude bands and diagonal. Projecting the comb direction onto the tangent plane before adding outward lift keeps tufts on the exterior. The ribbon width follows the cross product of the normal and the tangent. The [neck](../../arena/hares.goose) now blends between the torso and head along a rest-space line. The old UV-based weight always received zero from the smooth vertex writer.

The previous fur response tested a surface mode overwritten by smooth normal packing. The [material shader](../../engine/light.goose) now uses the surviving coat attribute, two footprint-filtered noise scales and a directional sheen evaluated with the [celestial lights](../../engine/sky.goose). The shading direction uses the projected comb and the rest field. Individual hairs within a ribbon and multiple scattering between hairs remain approximations.

The [original unit sphere](../../results/fifth/preGroom-check.log) had 56 inward tufts out of 640. The [69 checks](../../results/fifth/silk-tests.log) found none after the change. The largest ribbon midpoint gap from the convex test hull was 54 nm in bind space. This does not measure animated character accuracy. [Control image hashes](../../results/fifth/groom-images.log) matched for shots 3, 18, 26 and 35 at 1920-wide Ultra Path X3, tick 106, sky 11900 ms and pass 10.

The [close crop](../../screenshots/forest/groom-close.png) uses shot 45, tick 500 and season 30000 ms. The [winter view](../../screenshots/forest/groom-snow.png) uses shot 46, tick 111 and season 90000 ms. Use the same fixed-step settings as the jump comparison. Each pair shows 6bd808b on the left. The first is a native crop of 610 × 455 at (710, 282). The second reduces each 940 × 1020 crop at (460, 20) to 570 pixels wide.

### Blizzard cost

Use the full 420-frame native 4K Ultra command above. Each animal still uses 118,803 vertices. The two 32-hare Path X3 runs both ended at 5,756,931 vertices and 31 landings. The combined HDR and ray time rose from 17.960 to 20.177 ms. The geometry and material changed together, so this does not isolate a single cost.

| Build and herd | FPS | 1% low | 0.1% low | P99 ms | Worst ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [6bd808b Path X3, 32](../../results/fifth/preGroom-32-3.log) |36.06|27.73|25.91|34.565|38.581|44.56|99.93|1036.02|1550.29|
| [Path X3, 32](../../results/fifth/silk-32-3.log) |33.16|25.79|25.36|38.135|39.431|39.38|100|1026.83|1550.29|
| [Path X3, 48](../../results/fifth/silk-48-3.log) |30.48|23.34|23.11|42.495|43.263|36.73|100|1165.99|1811.41|
| [Hybrid, 32](../../results/fifth/silk-32-2.log) |73.69|50.69|49.84|19.465|20.060|84.25|98.09|1016.23|1410.91|

## Separating coat geometry from shader cost

The trial uses the same fixed 32-hare storm, RTX 4070, native 3840 × 2160 Ultra, Path X3, 420 measured frames and GOOSE_GPU_WINDOWS=1. Each row is one run. The two intermediate builds are diagnostic controls only.

| Geometry | Material | FPS | GPU preparation ms | HDR and rays ms |
|---|---|---:|---:|---:|
| [6bd808b](../../results/fifth/coatBase-32-3.log) |6bd808b|36.71|4.293|17.941|
| [466fb67](../../results/fifth/coatForm-32-3.log) |6bd808b|35.45|4.498|18.192|
| [6bd808b](../../results/fifth/coatLight-32-3.log) |466fb67|33.16|4.571|20.057|
| [466fb67](../../results/fifth/coatBoth-32-3.log) |466fb67|32.97|4.533|20.231|

For the middle rows use the 466fb67 builder and select the geometry revision for arena/hares.goose, coat and fiberPoint. Include coatAnchor when required. Use the material revision for engine/light.goose, engine/sky.goose, engine/paths.goose and the fragment functions in engine/fur.goose. Keep the shared helpers in engine/mesh.goose and engine/skinning.goose. The geometry comparison includes the neck weights. The larger cost increase follows the shader change.

### Material-specific draws

Hybrid and Path X3 build a second opaque pipeline during startup. The [mesh classifier](../../engine/skinning.goose) rejects a batch from this variant if any material code falls below −0.66. This conservative cutoff includes fur and packed scale attributes. A mixed mesh retains the general shader. The static indirect stream must pass in full. Unclassified gaps, detail pages and direct static draws retain the general shader too. The [range emitter](../../engine/skin_visibility.goose) keeps the original primitive order. Both pipelines use the same scene buffers, depth, rays, shadow maps and attachment formats.

Set GOOSE_MATERIAL_BATCHES=0 for the control or 1 for the default. Keep GOOSE_GPU_WINDOWS=1. Use the same blizzard test as above and the [combat replay](STAGE5.md) with 1657 measured frames. The forest geometry was identical in the paired runs at 5,756,931 final vertices. The optimized variant handled 547,514,244 animated vertex submissions including warmup. This count excludes static packets. Runs used the RTX 4070 at native 3840 × 2160 Ultra.

| Scene | Batches | FPS | 1% low | P99 ms | HDR and rays ms | Late intervals |
|---|---|---:|---:|---:|---:|---:|
| [Forest Path X3](../../results/fifth/mat0-32-3.log) | Off |33.23|26.34|37.585|20.242|420|
| [Forest Path X3](../../results/fifth/mat1-32-3.log) | On |34.52|26.43|36.575|19.062|419|
| [Forest Hybrid](../../results/fifth/mat0-32-2.log) | Off |73.04|48.29|19.945|5.404|83|
| [Forest Hybrid](../../results/fifth/mat1-32-2.log) | On |73.63|51.38|19.125|5.347|86|
| [Combat Path X3](../../results/fifth/materialCombat-0.log) | Off |58.76|48.55|20.435|12.880|965|
| [Combat Path X3](../../results/fifth/materialCombat-1.log) | On |59.38|48.77|20.135|12.746|879|

Each row is a single run. Hybrid and combat differences are small. No workload sustained 60 FPS. Both combat runs finished with 12 kills, zero Warden HP and 45 player HP. The [70 checks](../../results/fifth/material-tests.log) cover mixed material tags. [Image hashes](../../results/fifth/material-images.log) matched within each of the three endpoint pairs and six additional Path X3 pairs. Repeat the six per-view rejection captures above with GOOSE_MATERIAL_BATCHES=0 and 1, using GOOSE_SKIN_CLIP=0 for shot 48 and GOOSE_INDIRECT=0 for shot 51. The captures do not establish equivalence at every frame.

## Secondary shadow traversal

[The ray query generator](../../engine/paths.goose) reverses long binary occlusion tests after a Path X3 surface hit. Both directions test the same closed segment in exact arithmetic. Given origin O, direction D and bounds a and b, the reverse query uses O + (a + b) D and direction −D, keeping both bounds. The endpoint at a maps to b and vice versa. This optimization assumes opaque, two-sided geometry and a visibility-only result. Closest-hit rays keep their direction. The engine still evaluates the same number of bounces and shadow queries.

The goal is to start long occlusion tests near the shared local light, where nearby blockers may terminate traversal early. Timings measure total GPU work, not the number of acceleration nodes visited. The 24 m threshold applies to the upper ray parameter after endpoint bias. It is a heuristic. Camera-visible shadow tests, short segments and the probe kernel keep the original direction.

### Direction and precision checks

Reversing every local visibility test was rejected. With that prototype, the 1920 × 1080 direct visibility pass changed 1, 6 and 15 pixels on shots 3, 48 and 46 respectively. Reversing secondary queries only preserved all three direct visibility captures. Rounding can move a segment across a triangle edge. The [71 checks](../../results/fifth/longRay-tests.log) include 512 scalar endpoint cases comparing float32 reversal against a double-precision reference. The largest observed difference was 134 µm. This is a sampled arithmetic test, not a bound for all rays or a measurement of GPU intersection error.

For a paired run, set GOOSE_REVERSE_LIGHT=0 for forward traversal or 1 for the default. Use GOOSE_GPU_WINDOWS=1 and the full-resolution blizzard command above at 32 or 48 hares. For the [combat replay](STAGE5.md) use GOOSE_REPLAY=1, GOOSE_FRAMES=1657 and GOOSE_CAPTURE_LAST=1 with the same resolution, quality and Path X3, without forest overrides. Test order was on then off for 32 hares and off then on for 48 hares and combat.

| RTX 4070, native 4K Ultra Path X3 | Reverse | FPS | 1% low | 0.1% low | P99 ms | Worst ms | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 hares](../../results/fifth/longRay0-32-3.log) | Off |35.62|28.62|28.41|34.595|35.192|18.935|40.55|100|988.14|1550.29|
| [32 hares](../../results/fifth/longRay1-32-3.log) | On |39.62|29.58|29.13|33.365|34.317|16.271|45.46|99.82|1030.94|1550.29|
| [48 hares](../../results/fifth/longRay0-48-3.log) | Off |31.93|24.06|23.11|40.595|43.263|20.083|38.08|100|1166.86|1811.41|
| [48 hares](../../results/fifth/longRay1-48-3.log) | On |35.03|24.77|24.06|39.445|41.556|17.450|42.42|100|1167.41|1811.41|
| [Combat](../../results/fifth/longCombat-0.log) | Off |58.30|48.74|46.76|20.305|21.725|12.697|36.62|99.24|719.57|1158.47|
| [Combat](../../results/fifth/longCombat-1.log) | On |60.57|49.58|47.80|19.855|20.965|12.649|35.56|99.55|719.81|1158.47|

Each row is one run. The two forest pairs saved 2.664 and 2.633 ms in the HDR and ray stage. In combat that stage changed by only 0.048 ms, too little to attribute the full FPS difference to traversal order. Both combat runs finished with 12 kills, zero Warden HP and 45 player HP. The default still missed 802 frame deadlines in combat and 419 in each forest test.

[Capture hashes](../../results/fifth/longRay-images.log) matched for all three 4K endpoint pairs. For the other captures use GOOSE_WIDTH=1920, GOOSE_RT=3, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_SKY_MS=11900 and GOOSE_BATH_TICK=106. Repeat shots 3, 48, 46 and 51 with passes 12 and 10. All four visibility pairs matched. On pass 10 only shot 46 differed, by one channel value (125 vs 124 at byte 5,375,625). The last line of the hash log is cmp -l output in octal. The [rejected prototype comparison](../../results/fifth/longRay-prototype.log) uses shot and pass headers followed by the same byte comparison. Endpoint agreement does not imply identical results throughout motion.

## Root flares and bark

The stem surface now has five asymmetric lobes at the collar. Central differences along the stem and around each ring produce smooth outward normals at bake time. The bark material evaluates warped grain in both horizontal axes, with a second layer of cracks filtered by the projected pixel footprint. The pattern is world-space and can slide on bending branches.

[Before and after](../../screenshots/forest/bole.png) shows a 356 × 575 crop at (836, 378) from shot 48 at width 1920, fixed step, tick 292, sky 11900, season 30000, pass 10, RT 3 and quality 3. The [78 checks](../../results/fifth/bole-tests.log) include 432 ring samples across pine and broadleaf profiles.

The 32-hare blizzard used the 420-interval protocol above. Both runs had 30 centers in view and 31 landings.

| Native 4K Ultra Path X3 | FPS | 1% low | 0.1% low | P99 ms | Worst ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/boleBase-32-3.log) |36.59|26.59|26.04|37.075|38.392|26.144|43.48|99.81|992.61|1554.29|
| [After](../../results/fifth/boleNew-32-3.log) |36.72|26.50|26.18|37.305|38.196|25.949|43.53|100|1031.57|1554.29|

Both missed 419 deadlines. A single pair cannot establish a speedup or explain the RSS difference.

## Spiral shoots and understory

Close conifers now place twelve tapered clusters in a rotating frame around each shoot. Their widths and radial spread vary along the stem. [Shot 48 before and after](../../screenshots/forest/shoots.png) uses the bark settings above, cropped at (900, 184) to 436 × 424. Individual clusters are still triangular. Each meadow patch now adds 316 lower grass blades and 27 fallen leaves. Litter varies in length and position.

The [same 32-hare run](../../results/fifth/shoots-32-3.log) measured 37.69 FPS, 27.74 and 27.34 FPS lows, P99 35.465 ms, worst 36.574 ms, 25.504 ms GPU commands, CPU 43.45%, GPU 100%, RSS 992.58 MiB and VRAM 1554.29 MiB. It missed 419 deadlines. [78 checks passed](../../results/fifth/shoots-tests.log).

## Local visibility demand

The [surface shader](../../engine/light.goose) skips primary local lamp occlusion queries when the material replaces the entire lamp term. This includes leaf transmission, sky, hot surfaces, lava, UI and radiance panels. Other receivers use the same clamped cosine as their lamp shading. Diagnostic pass 12 still issues the unmasked query. The [path generator](../../engine/paths.goose) retains secondary occlusion queries, path length and traversal order. Solar shadows, geometry density and resolution are unchanged.

Use the 420-frame blizzard protocol above at native 3840 × 2160 Ultra Path X3 with GOOSE_GPU_WINDOWS=1 on the RTX 4070. The baseline was a6028dd. Run the baseline first at 32 hares and second at 48. The two pairs ended with 5,825,763 and 7,726,611 vertices respectively.

| Hares and build | FPS | 1% low | 0.1% low | P99 ms | Worst ms | HDR and rays ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 before](../../results/fifth/maskBefore-32-3.log) |36.10|26.52|25.42|36.745|39.332|17.682|26.386|41.89|100|1039.82|1554.29|
| [32 after](../../results/fifth/maskAfter-32-3.log) |39.18|29.44|28.80|33.315|34.711|16.619|24.319|47.04|99.80|1035.63|1554.29|
| [48 before](../../results/fifth/maskBefore-48-3.log) |33.63|23.54|21.75|40.595|45.974|18.609|28.440|40.89|100|1171.67|1815.41|
| [48 after](../../results/fifth/maskAfter-48-3.log) |35.74|23.33|22.01|41.635|45.427|17.615|26.827|43.21|100|1171.50|1815.41|

HDR and ray time fell by 1.063 and 0.994 ms. Preparation time also varied between runs, so the full change in FPS cannot be attributed to the shader. At 48 hares P99 increased by 1.040 ms. Both baselines missed 419 deadlines and both updated runs missed 420. These are single pairs.

[All 15 capture pairs](../../results/fifth/mask-images.log) matched byte for byte. They cover both 4K endpoints, the eight direct visibility and color views from the secondary traversal test above, and all five modes in the [outdoor water test](HYDROLOGY.md#outdoor-water-without-secondary-rays). This checks selected viewpoints. [78 regression checks](../../results/fifth/mask-tests.log) passed with an 8192 KiB stack.

## Scaling the dynamic BLAS build interval

The [scheduler](../../engine/acceleration.goose) uses the triangle count of the refittable prefix, excluding the separately rebuilt suffix. With GOOSE_REFIT unset it allows up to 23 updates between builds for at least 1,650,000 triangles, and up to three otherwise. The threshold is a heuristic intended to confine the change to large streams. Setting GOOSE_REFIT explicitly overrides both intervals. A layout change, volatile range overflow or abrupt root motion still forces a build. Every frame uses current vertex positions. The [79 checks](../../results/fifth/refitLarge-tests.log) exercise interval boundaries and invalidation.

The [profiler](../../engine/metrics.goose) groups the first GPU timestamp interval by the main dynamic BLAS operation. Preparation includes uploads, deformation, the hit cache and acceleration work. These timings do not isolate the Vulkan build call. Counts in the GPU timing groups exclude warmup. The general BLAS counters include it.

### Interval selection

Exploratory RTX 4070 measurements used the 48-hare blizzard, native 3840 × 2160 Ultra Path X3, 30 warmup and 420 measured intervals, with GOOSE_GPU_WINDOWS=1. Each row is a single run.

| GOOSE_REFIT | FPS | P99 ms | Worst ms | Preparation ms | HDR and rays ms |
|---|---:|---:|---:|---:|---:|
| [4](../../results/fifth/phaseBLAS0-48-3.log) |34.27|40.955|43.212|5.912|17.923|
| [6](../../results/fifth/cadence6-48-3.log) |35.30|39.635|42.174|5.130|17.967|
| [8](../../results/fifth/cadence8-48-3.log) |35.71|39.395|43.393|4.844|17.900|
| [12](../../results/fifth/cadence12-48-3.log) |36.16|39.175|42.499|4.488|17.959|
| [24](../../results/fifth/cadence24-48-3.log) |36.12|36.275|40.674|4.187|18.144|
| [48](../../results/fifth/cadence48-48-3.log) |35.75|35.245|41.842|4.132|18.451|

The 24-frame interval had the lowest worst interval in this sweep. Going to 48 saved only 0.055 ms of preparation and increased HDR and ray time by 0.307 ms. A [discarded prototype](../../results/fifth/phaseBLAS1-48-3.log) split triangles at the midpoint and offset the two four-frame build schedules by two frames. P99 dropped to 37.975 ms but HDR and ray cost rose to 20.632 ms and throughput fell to 31.33 FPS.

### Paired runs

GOOSE_REFIT=4 is the control. Unset the variable for automatic scheduling. For 48 hares run the control first. For 32 reverse the order. The 420-frame pairs each had 106 measured builds and 314 updates in the control and 18 builds and 402 updates with automatic scheduling.

| Hares and interval | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Mean build-frame prep ms | Mean update-frame prep ms | HDR and rays ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [48, 4](../../results/fifth/refitLarge0-48-3.log) |34.73|24.41|23.46|39.905|42.617|11.612|3.850|17.859|
| [48, automatic](../../results/fifth/refitLarge1-48-3.log) |36.84|27.15|26.59|36.095|37.594|11.037|3.748|18.021|
| [32, 4](../../results/fifth/refitLarge0-32-3.log) |39.32|30.87|30.28|31.865|33.022|8.014|2.769|16.627|
| [32, automatic](../../results/fifth/refitLarge1-32-3.log) |38.20|27.98|25.36|34.145|39.423|9.166|3.137|17.289|

At 32 hares the first pair regressed. Repeating in reverse order with explicit intervals gave [40.39 FPS and P99 31.615 ms at four](../../results/fifth/secondCadence4-32-3.log), [42.01 FPS and 30.545 ms at 24](../../results/fifth/secondCadence24-32-3.log) and [41.75 FPS and 31.375 ms at 12](../../results/fifth/secondCadence12-32-3.log). The variability limits conclusions from short runs.

### Longer runs

Set GOOSE_FRAMES=1260 with the same settings. The 32-hare pair recorded 105 heavy landings and the 48-hare pair recorded 157. Both workloads went from 318 full builds to 58 in the measured window.

| Hares and interval | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Preparation ms | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32, 4](../../results/fifth/longCadence0-32-3.log) |38.90|30.72|30.01|32.175|33.669|3.893|17.328|47.37|99.69|991.39|1554.29|
| [32, automatic](../../results/fifth/longCadence1-32-3.log) |40.00|31.50|31.14|31.445|32.116|2.893|17.589|48.01|99.61|992.65|1554.29|
| [48, 4](../../results/fifth/longCadence0-48-3.log) |34.42|22.93|22.43|42.475|44.910|5.418|18.673|43.22|100|1171.67|1815.41|
| [48, automatic](../../results/fifth/longCadence1-48-3.log) |34.86|25.49|24.46|38.045|40.979|4.157|19.343|43.54|99.91|1172.51|1815.41|

Mean preparation cost fell by 1.000 and 1.261 ms while HDR and ray time rose by 0.261 and 0.670 ms. Longer refit chains can increase traversal cost. Both automatic runs missed 1,259 of 1,260 deadlines. These results cover a fixed viewpoint and one GPU.

[Image hashes and byte comparisons](../../results/fifth/refitLarge-images.log) list byte offsets followed by octal values. At 420 frames the 32-hare endpoints matched and the 48-hare endpoints differed by one step in two color channels. At 1,260 frames the 32-hare endpoints differed by one step in one channel and the 48-hare endpoints matched. Endpoint checks do not establish equality throughout motion.

## Batched skeletal deformation

The [dispatch scheduler](../../engine/skinning.goose) can combine adjacent jobs with identical source vertices, consecutive destinations and constant spacing between joint palettes. The [compute generator](../../engine/hit_cache.goose) addresses each instance separately. Batches end at cached poses, source changes, gaps, nonuniform palette spacing and the compute dependency between deformed terrain and foliage. Draw order, triangle layout and per-instance joint data stay intact.

GOOSE_BATCH_SKIN=0 is the default single-mesh dispatch. Mode 1 maps one instance to each row. Mode 2 places instances on neighboring workgroups along X and maps Y to blocks of 64 bind vertices. Both modes keep the final partial workgroup bounds check. The second push constant row carries palette stride. The optional modes require no new storage buffer.

Use the 420-frame 4K Ultra Path X3 blizzard protocol above at 32 or 48 hares and the [216-marcher protocol](STAGE5.md#per-instance-scale-pigmentation). Counts include 30 warmup frames. The first implementation paired mode 1 with 0. The next paired mode 2 with 0. These are individual runs, with separate controls. For 32 hares the orders were 0 then 1 and 2 then 0. For 48 the orders were 1 then 0 and 0 then 2. The garden used 2 then 0.

| Scene and mode | Dispatches | FPS | 1% low | 0.1% low | P99 ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32, control A](../../results/fifth/skinStorm0.log) |130506|37.14|29.98|29.50|33.025|25.495|44.60|99.80|1017.49|1571.79|
| [32, mode 1](../../results/fifth/skinStorm1.log) |64806|37.30|30.59|29.58|31.985|25.488|45.27|100|1017.59|1571.79|
| [48, control A](../../results/fifth/skinStormLarge0.log) |137706|35.11|27.02|26.49|36.075|27.216|43.26|100|1168.55|1831.97|
| [48, mode 1](../../results/fifth/skinStormLarge1.log) |64806|34.26|24.65|23.99|38.875|27.838|42.09|100|1167.77|1831.97|
| [32, control B](../../results/fifth/tileStorm0.log) |130506|38.17|31.67|30.67|30.435|24.879|44.56|100|989.04|1571.79|
| [32, mode 2](../../results/fifth/tileStorm2.log) |64806|37.29|29.79|27.87|31.035|25.416|43.26|100|987.95|1571.79|
| [48, control B](../../results/fifth/tileLarge0.log) |137706|34.02|25.67|24.64|38.015|27.986|40.33|99.91|1167.15|1831.97|
| [48, mode 2](../../results/fifth/tileLarge2.log) |64806|34.06|26.17|25.15|37.295|28.004|39.98|99.91|1195.04|1831.97|
| [Garden, control](../../results/fifth/tileGarden0.log) |81785|40.75|36.33|35.77|27.235|23.003|55.77|99.63|721.39|1181.35|
| [Garden, mode 2](../../results/fifth/tileGarden2.log) |25821|40.87|36.73|35.55|27.155|23.061|55.19|100|720.22|1181.35|

[105 checks](../../results/fifth/skinBatch-tests.log) passed with an 8192 KiB stack. [Readback and hashes](../../results/fifth/skin-grid-images.log) match within each endpoint pair. For the stills use width 1920, fixed 120 frames, quality 3, RT 3, pass 10 and sky 11900 ms. Enable the ground audit for shots 47, 48 and 49 with season/tick pairs 14500/15, 30000/66 and 90000/6. Both schedules and controls reported maximum root errors of 0, 23 and 8 µm respectively. Shots 30 and 3 used season 30000 and ticks 106 and 66 without the audit.

The command reduction did not consistently improve GPU time. Both schedules remain opt-in. The [final default run](../../results/fifth/defaultForest0.log) with 32 hares issued 130,506 commands and matched the control image. Its 17.023 ms HDR and rays interval alone exceeded the 16.67 ms frame budget.

## GPU preparation profile

Set GOOSE_GPU_PREP=1 on a hardware ray mode to enable the [preparation timestamps](../../engine/metrics.goose). This includes the HDR window markers. Six additional timestamps in [acceleration setup](../../engine/acceleration.goose) split the original preparation interval into seven parts. The log averages builds and refits separately. These are elapsed intervals on one command stream, including barriers and possible overlap. Upload includes any initial vapor transfer. Skin includes palette transfer. The plume interval includes the first static build if measured. The suffix contains only the optional variable tail. Timestamp overhead is present even in empty intervals. Normal runs omit the extra markers.

[106 checks](../../results/fifth/prep-tests.log) at an 8192 KiB stack include scale, exact stage boundaries and separate build and update accounting. Use the 420-frame native 4K Ultra Path X3 blizzard command above with GPU windows enabled, the default skin dispatch and 32 or 48 hares. The [endpoint hashes](../../results/fifth/prep-images.log) match prior captures with no preparation markers.

| Hares | Operation | Frames | Upload µs | Skin µs | Hit records µs | Plumes and static µs | Dynamic BLAS µs | Suffix µs | TLAS µs |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| [32](../../results/fifth/prep32-0.log) | Build |18|128|1033|810|51|7333|33|33|
| 32 | Refit |402|127|1062|748|51|2104|36|33|
| [48](../../results/fifth/prep48-0.log) | Build |18|128|1401|952|50|9837|33|34|
| 48 | Refit |402|128|1328|911|70|2835|38|35|

At 48 hares [GOOSE_REFIT=120](../../results/fifth/longForest0.log) reduced the measured rebuild count to five. Mean HDR and ray time rose from 18.212 to 18.938 ms. [GOOSE_HIT_CACHE=0](../../results/fifth/rawForest0.log) reduced preparation from 5.651 to 4.743 ms and increased HDR and ray time to 18.532 ms. At 32 hares with only the HDR markers, [direct reads](../../results/fifth/cacheSweep0.log) averaged 37.85 FPS versus [37.62 cached](../../results/fifth/cacheSweep1.log). These individual trials do not justify a general change in rebuild frequency or disabling the cache.

## Position-only shadow maps and static caster groups

The [shadow vertex shader](../../engine/shaders.goose) reads only XYZ from the existing 48-byte vertex stream. Vulkan supplies homogeneous W = 1 for the three-component input. This also handles the packed fourth lane of feather ribbons. World-space shadow passes need neither camera transforms for screen overlays nor normal and material outputs. The camera depth pass retains those transforms. GOOSE_POSITION_SHADOWS=0 restores the previous shader.

When indirect packets are available, [static caster groups](../../engine/indirect.goose) combine up to eight consecutive 192-vertex packets. Every solar projection independently checks each padded box against its own clip planes. Retained ranges preserve their original order and end at the last caster. Missing packets or insufficient bound capacity select the original complete draw. The camera frustum never rejects a sun caster. Set GOOSE_SOLAR_CULL=0 to force the complete draw. Neither change alters the geometry used by ray queries.

[108 checks](../../results/fifth/caster-tests.log) at an 8192 KiB stack include a final packet touching a clip plane, adjacent groups and the capacity limit. Use the preceding 420-frame native 4K Ultra Path X3 snowstorm protocol with GPU windows, the standard skin path and shared hit table. Variant 0 disables both changes, 1 selects position-only fetch, 2 selects static culling and 3 enables both. The 32-hare order was 0, 3, 2, 1. The 48-hare order was 3, 0 in A and 0, 3 in B. Counts include the same 30 warmup frames. In each culling run the three maps skipped 471,708,900 static vertex submissions in total.

| Hares and variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Shadows ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 control](../../results/fifth/casterGrid0.log) |37.29|29.88|29.08|32.425|34.385|419|2.326|25.489|43.94|99.92|988.11|1503.79|
| [32 positions](../../results/fifth/casterGrid1.log) |38.69|30.73|29.41|31.415|33.998|419|1.861|24.573|45.95|99.82|988.74|1503.79|
| [32 culling](../../results/fifth/casterGrid2.log) |37.28|29.33|27.89|32.725|35.848|420|2.292|25.212|44.62|99.80|989.36|1503.79|
| [32 both](../../results/fifth/casterGrid3.log) |37.96|29.60|28.56|32.275|35.013|419|1.857|24.871|44.12|100|1013.07|1503.79|
| [48 A control](../../results/fifth/caster48-0.log) |35.06|27.54|26.80|35.535|37.301|419|2.225|27.252|42.42|99.91|1167.68|1744.16|
| [48 A both](../../results/fifth/caster48-3.log) |34.48|25.47|24.45|36.605|40.899|420|1.904|27.370|42.24|99.78|1167.24|1744.16|
| [48 B control](../../results/fifth/caster48B-0.log) |34.60|25.59|24.05|37.015|41.562|420|2.343|27.536|43.06|99.91|1168.59|1744.16|
| [48 B both](../../results/fifth/caster48B-3.log) |35.69|28.06|27.81|34.905|35.946|420|1.768|26.565|44.21|100|1167.98|1744.16|

Position-only input delivered most of the measured shadow savings at 32 hares. The contribution of culling alone was small. The 48-hare pairs both reduced shadow time, but the sign of the overall FPS change reversed. In A, preparation time rose from 5.520 to 5.752 ms while post time rose from 1.149 to 1.265 ms. The forest workload remains far above the 16.67 ms budget.

[Image hashes](../../results/fifth/caster-images.log) match within each forest configuration and all 22 still pairs. Capture names encode pass, mode, shot and both switches (0 or 1). Use width 1920, fixed 120 frames, quality 3, bath tick 106. Pass 0 at sky 11900 ms uses shots 26 and 48 across modes 0–4 and adds shots 3, 15 (film 1 at 2700 ms), 34, 47 and 51 in Path X3. Pass 11 at sky 45000 ms uses shots 3, 26, 34, 48 and 51 in Path X3. Pass 10 uses sky 100 ms, GOOSE_INDIRECT=0 and shots 26 and 47 in Path X3.

The [1,657-frame combat replay](../../results/fifth/shadowFight1.log) averaged 56.00 FPS, 45.33 FPS at 1% low and P99 21.485 ms. All 12 pelicans and the Warden were defeated. Its final image matched the preceding shared hit table build. There were 1,196 intervals above 16.67 ms.

## Culling deformed terrain and ground cover

The [visibility pass](../../engine/skin_visibility.goose) previously submitted every terrain and ground-cover job because its bones alone cannot bound the final height. [Terrain bounds](../../engine/terrain_follow.goose) now use the same amplitudes as the CPU and GPU landscape functions. The four waves are bounded by 5.557 m in absolute value. The entrance ramp and [basin interpolation](../../engine/phase_change.goose) are convex blends. The bowl adds at most 0.263 m in absolute value while its weight is nonzero. The combined envelope is ±5.82 m before footprints.

The lower bound of a tile subtracts the maximum depth of its 16 uploaded track records. Compaction uses a maximum of weighted depths with weights between zero and one. Cover follows barycentric interpolation of the displaced terrain. Its posed Y range is therefore expanded by the terrain envelope and the deepest uploaded imprint across the current grid. The existing 20 mm margin covers rounding. Missing grid data and unknown pose bounds retain the complete draw. Culling applies independently to the camera and each sun. Deformation and ray queries still use all vertices.

[109 checks](../../results/fifth/ground-bounds-tests.log) at an 8192 KiB stack include height replacement, last-slot track depth, cover offsets, fallback and grid reset. [Readback and hashes](../../results/fifth/ground-bounds-images.log) compare GOOSE_GROUND_CLIP=0 with 1 (default). The [audit](../../tests/terrain_follow.goose) fails if any sampled GPU vertex escapes its box. The ten Path X3 captures with bounds enabled checked 5,803,662 vertices, including 2,726,382 outside the camera test. The maximum measured root height error was 23 µm. Counts include repeated triangle corners and views.

Use GOOSE_GROUND_AUDIT=1, GOOSE_WIDTH=1920, GOOSE_QUALITY=3, GOOSE_PASS=10, GOOSE_FIXED=1 and GOOSE_FRAMES=120. Daylight captures use GOOSE_SKY_MS=11900 and shots 45–51 in Path X3, plus shots 48 and 49 in the four other modes. Set GOOSE_SEASON_MS=30000 and GOOSE_BATH_TICK=66 except shot 47 (14500 and 15) and shot 49 (90000 and 6). Repeat shots 48, 49 and 51 at sky 45000 ms in Path X3 with GOOSE_BATCH_SKIN=2. All 18 still pairs and both 4K endpoints matched byte for byte.

Use the 420-frame native 4K Ultra Path X3 blizzard protocol above. Run 32 hares with the control first and 48 with culling first. Both pairs avoided 282,387,600 additional camera vertex submissions and 87,091,200 solar submissions over 450 frames including warmup. These counts include repeated passes.

| Hares and variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 control](../../results/fifth/groundStorm0.log) |37.96|31.02|29.63|31.655|33.742|419|24.871|46.49|99.90|989.43|1503.79|
| [32 culled](../../results/fifth/groundStorm1.log) |38.15|30.35|28.83|31.575|34.679|419|24.645|47.16|99.48|989.62|1503.79|
| [48 control](../../results/fifth/groundStorm48-0.log) |34.71|27.56|26.78|35.605|37.330|419|27.340|42.74|100|1167.88|1744.16|
| [48 culled](../../results/fifth/groundStorm48-1.log) |34.84|26.84|26.08|36.265|38.338|419|27.120|43.83|99.93|1167.21|1744.16|

Mean GPU time fell by about 0.22 ms in each pair. The 1% lows declined and the worst frame took longer in both pairs. These single runs confirm reduced submission counts but do not establish improved frame stability.

## Bark in stem coordinates

Both stem mesh resolutions encode circumference and rest height in two existing smooth vertex channels. The [material](../../engine/organic.goose) wraps the noise lattice at the seam. Warped plates, cracks and fibres contribute to relief and colour. Projected sample spacing attenuates fine detail. Lichen changes dry roughness and pigment, with snow suppressing the tint. The [tests](../../results/fifth/bark-tests.log) check 432 coordinate samples, seam endpoints and triangle classification across mesh pages.

[Matched crops, previous projection on the left and cylindrical mapping on the right](../../screenshots/forest/bark-detail.png). Set GOOSE_BARK_UV to 0 for the control or 1 for the default. Crop 456 × 546 at (786, 146) from screenshots/baths.bmp after each run.

```sh
GOOSE_CONFIG=build/fifth/bench.cfg GOOSE_AUDIO=null GOOSE_WIDTH=1920 GOOSE_SHOT=52 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_PASS=10 GOOSE_SKY_MS=11900 GOOSE_SEASON_MS=30000 GOOSE_BATH_TICK=292 GOOSE_RT=3 GOOSE_BARK_UV=1 ./FriedGooseArena
```

The pattern moves with the stem vertices. Instances still share a pattern and branches retain their old projection. Relief changes shading only. The coarse mesh still has a different silhouette.

### Native 3840 × 2160 Ultra Path X3

RTX 4070, Xvfb, null audio, one run per setting. Use the same config with GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_GPU_WINDOWS=1 GOOSE_CAPTURE_LAST=1 and toggle GOOSE_BARK_UV. Omit the screenshot options. For the blizzard add GOOSE_FOREST=2 GOOSE_HERD=32 GOOSE_STORM=1 GOOSE_SEASON_MS=90000 GOOSE_SKY_MS=11900 GOOSE_FRAMES=420. For combat use GOOSE_REPLAY=1 GOOSE_FRAMES=1657 instead.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Blizzard control](../../results/fifth/barkHerd0.log) |37.71|28.96|27.76|32.715|36.020|420|24.846|46.83|99.71|1032.45|1503.79|
| [Blizzard cylindrical](../../results/fifth/barkHerd1.log) |38.63|30.75|29.72|31.375|33.643|420|24.344|47.13|99.56|1034.13|1503.79|
| [Combat control](../../results/fifth/barkFight0.log) |56.57|45.02|43.53|21.635|23.070|1192|16.940|39.11|99.14|719.80|1143.16|
| [Combat cylindrical](../../results/fifth/barkFight1.log) |55.39|43.99|43.16|22.325|23.174|1239|17.211|38.73|99.06|720.82|1143.16|

Both combat runs ended with 12 kills, zero Warden HP, 45 player HP and byte-identical final captures. The shared shader variant coincided with 0.271 ms higher average GPU command time in combat and 0.502 ms lower in the blizzard. Single runs cannot isolate shader cost from run variance. Both workloads missed the 60 FPS target.

## Opaque walls and point-light visibility

The [static packet scanner](../../engine/lamp_clearance.goose) recognizes complete pairs of triangles that form opaque axis-aligned vertical rectangles. It retains up to 512 candidates in fixed Goose storage. Split rectangles, panes, small faces and unsupported layouts can be missed safely. Each frame the engine chooses one candidate by the clearance of the lamp-to-camera line through its interior. This ranking does not decide visibility.

The [shader](../../engine/paths.goose) tests the actual biased point-light segment against that rectangle before a shadow query. An interior crossing guarantees zero transmittance even when other objects lie along the ray. The shader keeps a 1 cm border and a 1% endpoint margin. It falls back for normal displacement of 1 m or less, grazing incidence with absolute direction cosine at most 0.05, and lengths of 512 m or more. Without a selected wall or with active projectors it uses the usual query. Closest-hit rays, area lights and probe updates retain their original paths. Direct visibility pass 12 forces demand even for back-facing surfaces so the wall test can be checked separately.

The [regressions](../../results/fifth/wall-tests.log) cover both orientations, partial and malformed rectangles, glass, edges and capacity. The candidate list reached its limit in these scenes. The frame counter measures selection, not the number of skipped rays.

### RTX 4070, native 3840 × 2160 Ultra Path X3

Use the following paired protocol with GOOSE_LAMP_WALL=0 and 1 on a 4K Xvfb screen. For 48 hares change GOOSE_HERD. For the combat replay replace the forest, herd, storm, season and sky options with GOOSE_REPLAY=1 and set GOOSE_FRAMES=1657.

```sh
GOOSE_CONFIG=build/fifth/bench.cfg GOOSE_SAVE=build/fifth/bench.sav GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_GPU_WINDOWS=1 GOOSE_FOREST=2 GOOSE_HERD=32 GOOSE_STORM=1 GOOSE_SEASON_MS=90000 GOOSE_SKY_MS=11900 GOOSE_FRAMES=420 GOOSE_CAPTURE_LAST=1 GOOSE_LAMP_WALL=1 ./FriedGooseArena
```

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 control](../../results/fifth/wallHerd0.log) |37.83|30.79|29.94|32.085|33.399|420|24.729|47.95|99.69|989.44|1503.79|
| [32 wall](../../results/fifth/wallHerd1.log) |46.45|36.36|35.45|26.605|28.201|419|19.865|58.28|98.97|1021.48|1503.79|
| [48 control](../../results/fifth/wallCrowd0.log) |35.40|28.56|28.07|34.365|35.618|420|26.613|45.46|99.84|1167.15|1744.16|
| [48 wall](../../results/fifth/wallCrowd1.log) |41.96|29.26|27.85|30.435|35.901|420|22.145|53.99|99.63|1168.59|1744.16|
| [Combat control](../../results/fifth/wallCombat0.log) |57.20|46.41|44.91|21.205|22.675|1078|16.788|40.17|99.10|721.07|1143.16|
| [Combat wall](../../results/fifth/wallCombat1.log) |56.79|45.07|43.79|21.875|22.850|1154|16.839|40.59|99.12|721.53|1143.16|

Control ran first for 32 hares and last for 48 hares and combat. With the default enabled, a wall qualified in all 450 forest frames including warmup. Mean dynamic draw time fell from 15.787 to 11.278 ms at 32 hares and from 16.722 to 11.897 ms at 48. The 48-hare worst frame and 0.1% low regressed slightly. No wall qualified in combat, where GPU command time increased by 0.051 ms. The two combat runs ended with 12 kills, zero Warden HP and 45 player HP. These single pairs do not establish stable 60 FPS.

All three paired final BMPs matched byte for byte. At 1920 × 1080 direct lamp visibility (GOOSE_PASS=12, GOOSE_RT=3) matched on shots 3, 26, 46 and 48. Use GOOSE_SHOT with the chosen number, GOOSE_SKY_MS=11900 GOOSE_SEASON_MS=30000 GOOSE_BATH_TICK=292 GOOSE_FRAMES=120 and the same quality, fixed step and audio settings, omitting the replay and forest overrides.

Shot 46 also matched at GOOSE_PASS=10 for RT Shadows, Hybrid and RT Probes. These comparisons cover the named captures only.

### Indexed selection

[The wall index](../../engine/lamp_clearance.goose) stores 512 source indices in a fixed Goose array. At setup, it sorts the indices by normal axis and plane position. Each frame, two binary searches locate the start of the open intervals between the eye and lamp. The same scoring function runs only on candidate planes inside those intervals. Equal positive scores select the earliest source index. The generated shader branches on uniform light data to bypass rectangle intersection when no wall is selected or projectors occupy those rows.

Use the preceding replay and blizzard commands with GOOSE_LAMP_WALL=1 throughout. Compare GOOSE_WALL_INDEX=0 (full scan and unconditional test) with 1 (default). Counts include 30 warmup frames. The score counter measures calls to the ranking function, excluding index lookups and GPU ray queries.

| Scene | Scores | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat scan](../../results/fifth/indexCombat0.log) |863744|56.69|46.49|45.16|21.195|22.306|1152|16.894|38.75|99.03|720.60|1143.16|
| [Combat index](../../results/fifth/indexCombat1.log) |3270|56.86|45.85|44.61|21.415|22.454|1105|16.892|38.07|99.16|756.09|1143.16|
| [32 scan](../../results/fifth/indexStorm0.log) |230400|45.87|34.92|32.30|27.035|30.953|419|20.021|57.49|99.11|989.17|1503.79|
| [32 index](../../results/fifth/indexStorm1.log) |123750|47.52|37.59|35.92|26.045|27.838|420|19.498|57.96|99.39|988.02|1503.79|
| [48 scan](../../results/fifth/indexCrowd0.log) |230400|42.22|31.18|30.19|31.165|33.119|420|22.105|51.32|99.89|1167.77|1744.16|
| [48 index](../../results/fifth/indexCrowd1.log) |123750|42.37|31.85|31.53|31.025|31.712|419|22.074|51.44|99.78|1167.80|1744.16|

The indexed run came first except at 32 hares. Final captures were byte-identical in each pair. A wall qualified in every forest frame and no combat frame. Both combat runs finished with 45 HP and the Warden defeated. Combat GPU time changed by only 2 microseconds and the lows declined. The reduced CPU scoring work is reproducible. These single pairs do not establish an overall frame rate gain.

After the paired runs, an empty-index guard and setup reset were added for graphics reinitialization. The [114 checks](../../results/fifth/index-tests.log) cover an empty list after a populated index, 512 full-scan comparisons, tied scores and endpoints. The [final 32-hare repeat](../../results/fifth/indexFinal1.log) reached 46.39 FPS and matched the control BMP. With GOOSE_INDIRECT=0 and GOOSE_FRAMES=60, both the [scan](../../results/fifth/indexEmpty0.log) and [index](../../results/fifth/indexEmpty1.log) recorded zero candidates and produced the same final BMP.

## Camera planes and solar box separation

The [visibility tests](../../engine/skin_visibility.goose) now project a posed bounding box onto each combined camera plane W ± X and W ± Y. The previous sum of two projected radii could overestimate support on oblique views. The [camera](../../engine/mesh.goose) prepares the planes once. The [draw path](../../engine/vulkan.goose) computes the visibility mask after geometry production and before waiting on the preceding submission. The depth and color passes reuse this mask for that frame only.

For each [solar projection](../../engine/sky.goose), the three light-space slabs still reject obvious misses. A box whose center is inside the shadow volume cannot be separated. Remaining cases use three world axes and the nondegenerate cross products of world and light edges. The projection accounts for the Vulkan depth interval from zero to one. The additional axes use a 1 cm guard. Missing bounds remain visible. These tests affect draw submission only. The ray query structures still receive the complete geometry, including off-camera occluders and reflectors.

[138 checks](../../results/fifth/plane-tests.log) include oblique plane cancellation, translated solar corners, touching faces, unavailable bounds and a changed pose on the next mask evaluation. Set GOOSE_TIGHT_PLANES=0 for the previous tests and 1 for the new path.

### Matched views

[15 paired stills](../../results/fifth/plane-images.log) matched byte for byte. The maskCheck file names give GOOSE_RT, GOOSE_SHOT and GOOSE_TIGHT_PLANES. Use GOOSE_WIDTH=1920 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_DIRECT_VERTICES=0 GOOSE_BATH_TICK=106 GOOSE_SKY_MS=11900 and GOOSE_PASS=10. Shot 48 used all five modes. Path X3 also covered shots 3, 9, 15, 26, 34, 44, 47, 49, 51 and 53. Shot 15 used GOOSE_FILM=1 and GOOSE_CUE=14300. For shots 48 and 53 use GOOSE_BATCH_SKIN=3. For shot 48 enable GOOSE_GROUND_AUDIT=1 with season 30000 and tick 292. For shot 53 use GOOSE_ARMOR_AUDIT=1 and tick 35.

### Native 4K measurements

Use the [32-hare storm protocol](#opaque-walls-and-point-light-visibility) and the [combat replay](STAGE5.md#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_GPU_PREP=1 and GOOSE_GPU_EFFECTS=1. All runs used RTX 4070, native 3840 × 2160 Ultra Path X3 and Xvfb. Timing excludes 30 warmup frames. Vertex counts include warmup and repeated passes. The switch is GOOSE_TIGHT_PLANES.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Snow 0](../../results/fifth/maskSnow0.log) |49.19|39.81|39.42|24.945|25.364|419|18.798|54.96|99.12|1016224|1508.85|
| [Snow 1](../../results/fifth/maskSnow1.log) |49.24|39.58|38.89|24.645|25.711|419|18.832|55.08|99.00|1015208|1508.85|
| [Snow 1 repeat](../../results/fifth/maskSnow1b.log) |49.17|39.76|39.12|24.735|25.560|419|18.862|55.43|99.00|1014760|1508.85|
| [Snow 0 repeat](../../results/fifth/maskSnow0b.log) |48.82|38.93|37.92|25.115|26.365|420|18.874|55.14|99.24|1017204|1508.85|
| [Combat 1](../../results/fifth/maskFight1.log) |59.24|48.90|47.87|20.075|20.907|921|16.252|36.05|99.00|741204|1148.22|
| [Combat 0](../../results/fifth/maskFight0.log) |59.48|49.44|48.38|19.955|20.919|902|16.244|35.98|99.00|741084|1148.22|

Each snow pair avoided 109,437,990 additional vertex submissions in camera passes, 4,013,568 in dynamic solar passes and 691,200 in static solar passes. The four final frames matched byte for byte with 32 hares and 31 landings each. P99 decreased in both pairs, while the direction of the 1% low change varied. Combat avoided 7,349,964 additional camera vertex submissions but ran 0.24 FPS slower in this pair. Both combat endpoints matched with 12 kills, zero Warden HP and 45 player HP. These results establish a reduction in submitted geometry, without a consistent frame rate gain.

An initial version repeated the camera test in both passes and checked additional axes for boxes centered inside the shadow volume. It averaged 48.11 FPS against 49.33 FPS in a single snow pair and was replaced before the reported runs.
