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
