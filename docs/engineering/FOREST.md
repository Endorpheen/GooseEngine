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
