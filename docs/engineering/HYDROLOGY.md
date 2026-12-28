# Rainwater and observer-independent runoff

The worker advances a closed 128 × 128 catchment at 4 Hz with 8 m cells. Rain and snowmelt enter the water budget. Evaporation removes liquid. Freezing and thawing exchange mass between layers. Leaving the forest discards only the local view. Regional state lasts for the current session.

An approaching observer requests a 49 × 49 window as soon as the forest is visible. Eight local redistribution steps refine the surface without modifying the regional budget. The ice ratio uses the snapped window centre, so a fractional change of observer position within the same cell cannot affect flow. The window uses one ice fraction throughout. This approximation limits local detail during thaw.

## Checks

Run `GOOSE_HYDRO_STEPS=2404 build/physics` after building. Both routes follow the same synthetic forcing. The second observer leaves after four ticks. The return sample is deliberately offset within its cell. All regional layers and all local depth samples matched to the reported nanometre precision. The [600 s test](../../results/fifth/weather-long.log) stored 772,456,547 L on both routes with 57.011 L of residual against 905,969,663 L of input. The [short route](../../results/fifth/weather-short.log) covers 29 s.

For the separate render check set GOOSE_REENTRY to 1 for the [primed window](../../results/fifth/reentry-1.log) or 2 for the [remote observer](../../results/fifth/reentry-2.log).

```sh
GOOSE_REENTRY=2 GOOSE_FIXED=1 GOOSE_FRAMES=140 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_WIDTH=3840 GOOSE_SKY_MS=11900 GOOSE_CAPTURE_LAST=1 GOOSE_AUDIO=null ./FriedGooseArena
```

The weather sequence runs before timing and stays fixed for the walk. Compare build/last.bmp after each run. Both files matched byte for byte on RTX 4070, Xvfb 3840 × 2160, Path X3. The remote window took 3.196 ms on frame 6, before crossing on frame 85. Mean FPS was 30.66 vs 30.58, P99 was 36.775 vs 39.105 ms. These short runs include GPU and display costs. They do not establish stable 60 FPS.

## Optics

The dedicated premultiplied pass blends the bank across 12.8 mm above a variable sediment threshold. Full coverage still includes Fresnel transmission. The original 16 mm origin offset and 5 mm ray minimum missed shallow sediment. The first runoff transmission ray now uses 0.35 mm and 0.25 mm respectively. The bath retains its previous offsets. Rain rings and splash particles use the same event clock. Compare the [intermediate fault](../../screenshots/forest/bankafter.png), [corrected bank](../../screenshots/forest/snellafter.png) and [storm](../../screenshots/forest/snellflood.png).

## Depth ownership and early rejection

A bank reaches 11 mm at the maximum of both procedural fields. The coverage ramp spans another 1/78 m. If all four corners hold at least 25 mm of water, both triangles have unit coverage over their entire area. In that case the liquid shader provides the complete pixel including refraction. Its surface can own depth and the normal guide. Mixed cells still blend against the original shaded terrain. Bath geometry and spray have independent draw ranges.

The old blended draw could overwrite a nearer fully covered layer with a more distant one. Compare the same 1000 × 424 region at (1940, 851) from the 140-frame Path X3 captures [before](../../screenshots/forest/grove-2-bank.png) and [after](../../screenshots/forest/prefill-1-bank.png). This changes the reference image. Partially covered layers can still overlap. The original measurements below predate flood buoyancy.

The early depth draw uses the full-coverage range only. It leaves the entire acceleration structure available to rays. Set GOOSE_WATER_PREPASS=0 to omit that draw while keeping the corrected water depth writes and guides. Leave GOOSE_PREPASS enabled. Use the remote route above with GOOSE_REENTRY=2. The first pair used 140 frames with the early draw off first. The second used 420 frames with the early draw on first, spending more time stationary beyond the threshold. Compare within each pair.

| Frames | Early water | FPS | 1% low | 0.1% low | P99 ms | Worst ms | GPU HDR and rays ms |
|---|---|---:|---:|---:|---:|---:|---:|
| [140](../../results/fifth/prefill-0.log) | Off |27.30|22.43|22.40|44.505|44.629|28.435|
| [140](../../results/fifth/prefill-1.log) | On |32.86|27.59|27.51|36.145|36.339|21.676|
| [420](../../results/fifth/water420-0.log) | Off |26.50|23.75|23.47|41.705|42.593|29.717|
| [420](../../results/fifth/water420-1.log) | On |34.66|30.18|29.70|32.415|33.658|21.185|

All four runs ended with 2,115,765 vertices and 1,969 wet samples. The GPU remained at 100% and the 420-frame runs both missed all 419 measured 16.67 ms intervals. The 0.1% low describes one frame.

The [capture hashes](../../results/fifth/water-coverage.log) match within each pair. The ten surface pairs use [forest shot 51](FOREST.md#forest-floor-and-water), ticks 95 and 292 in each mode 0 through 4 at 1920 × 1080. The other two compare the last native 4K frames of each route length. The final filename digit is GOOSE_WATER_PREPASS. These are endpoint comparisons. The [59 checks](../../results/fifth/prefill-tests.log) include the coverage rule at each corner.

## Flood immersion

[Water column sampling](../../engine/runoff.goose) uses the same triangle diagonal, footprint and 1.5 mm lift as the surface mesh. Interpolating bed elevation and depth separately provides a surface level for swimming and splash placement, and a depth for traction. The [movement controller](../../engine/world.goose) uses the existing bath buoyancy and drag with the local level. Ledge assistance stays specific to the pool deck. A frozen fraction above 0.96 excludes swimming. This does not model the load capacity of ice.

Camera immersion now controls the refraction ratio, underwater attenuation and low-pass audio in the flooded catchment. The mixer samples the listener state once per block. The [61 checks](../../results/fifth/buoyant-tests.log) exercise both triangles, negative window offsets, wrapped indices, surface crossings, freezing and flotation.

Use the 140-frame command above with GOOSE_RECORD=build/hydro/buoyant-2.pcm and repeat with mode 1 and a separate output path. The [primed](../../results/fifth/buoyant-1.log) and [returning](../../results/fifth/buoyant-2.log) runs produced [identical final BMPs and identical stereo PCM](../../results/fifth/buoyant-hashes.log). At the entrance the water was 3.104 m deep. The camera ended 0.472 m above it. The [old fixed-height view](../../screenshots/forest/prefill-1-view.png) and the [floating view](../../screenshots/forest/buoyant-2-view.png) are downsampled previews. The changed viewpoint prevents a direct speed comparison with the earlier prepass runs.

The regional solver still has a closed boundary. Room flooding through doorways is outside its domain.

## Light paths viewed from below

The [path generator](../../engine/paths.goose) selects the medium for the first segment leaving the interface. A reflected ray stays in the camera medium. A transmitted ray crosses into the other medium. The immersed segment receives distance-dependent absorption and scattering. Indirect energy gets the same attenuation without adding the scattering source twice. For outdoor water a miss on the air side evaluates the sky. A miss on the water side uses the long-distance limit of the medium. This approximation does not track arbitrary nested volumes through later bounces.

| Path X3 comparison | Before | After |
|---|---|---|
| Forest, 1.293 m below the surface | [Reflection](../../screenshots/forest/dive-2-view.png) | [Attenuated reflection](../../screenshots/forest/deepOptics-2-view.png) |
| Pool, looking toward the steps | [Reflection](../../screenshots/baths/firstRaybath.png) | [Attenuated reflection](../../screenshots/baths/secondRaybath.png) |

For the [before](../../results/fifth/dive-2.log) and [after](../../results/fifth/deepOptics-2.log) forest frames use the remote reentry command with GOOSE_FRAMES=64. For the pool use [bath capture settings](BATHS.md) with shot 18 at tick 100. The two above-water controls used bath shot 24 at tick 100 and forest shot 51 at tick 95 with forced rain and sky time 9000 ms. Both controls matched byte for byte across the optical change. See [capture hashes](../../results/fifth/optics-hashes.log) and [regression results](../../results/fifth/optics-tests.log).

The final 140-frame [primed](../../results/fifth/optics-1.log) and [returning](../../results/fifth/optics-2.log) runs matched each other in both final image and PCM. Compared with the buoyancy-only build, 417 bytes changed in the final 4K entrance BMP. Unlike the two fixed-camera controls, this view is sensitive to the new water-side miss response. On shot 51 at tick 95, toggling GOOSE_WATER_PREPASS still gave identical frames in Hybrid and Path X3.

## Celestial illumination at water hits

Hybrid and Path X3 now evaluate the [orbital light sources](../../engine/sky.goose) at the first outdoor reflection and transmission hits. The diffuse response shares the three filtered shadow maps, five night directions, leaf backlighting, eclipse and sky clock with the visible scene. Sediment variation applies on both sides. Rays travelling through air use the altitude and weather extinction law of the camera pass. Rays in water also account for the incoming light path to the bed. The shader estimates its length from vertical depth and Snell's law, then applies the Fresnel transmission and RGB absorption before the caustic term. This assumes a locally horizontal interface. It does not trace a separate refracted shadow ray to each celestial body. Later bounces retain the compact lighting approximation.

Pass 15 now uses the shallow-water coverage as its blend weight. Previously it supplied camera distance as alpha, producing invalid colors in the diagnostic view.

Compare the previous build on the left with the new build on the right. Use shot 51, width 1920, quality 3, RT 3, fixed step, GOOSE_RAIN=1 and GOOSE_PASS=10. The previews were reduced to 800 pixels per view.

| Capture | GOOSE_SKY_MS | GOOSE_BATH_TICK |
|---|---:|---:|
| [Day](../../screenshots/forest/water-day.png) |11900|292|
| [Night](../../screenshots/forest/water-night.png) |45000|292|
| [Lightning](../../screenshots/forest/water-storm.png) |9000|95|

The 140-frame RTX 4070 reentry test used native 3840 × 2160 Ultra Path X3. Both remote runs ended with 2,115,765 vertices. The [primed route](../../results/fifth/solarFinal-1.log) and the new remote route produced identical final images. The [61 checks](../../results/fifth/solarFinal-tests.log) ran on an 8192 KiB stack.

| Remote route | FPS | 1% low | P99 ms | HDR and rays ms | GPU % | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/solarRef-2.log) |37.09|30.09|32.945|19.067|99.71|1139.41|
| [After](../../results/fifth/solarFinal-2.log) |37.02|29.15|33.565|19.405|99.71|1139.41|

These are single short runs. The measured GPU pass cost grew by 0.338 ms. Neither run achieved 60 FPS.

[Image hashes](../../results/fifth/solar-hashes.log) cover the two final 4K frames and the 1920-wide lightning capture with the early water draw off and on for modes 0–4. Each pair matched. In Path X3 the lightning capture also matched with GOOSE_HIT_CACHE=0. The pool control (shot 18, tick 100, no weather or sky override) matched the previous build.

## Outdoor water without secondary rays

Raster, RT Shadows and RT Probes previously reused the indoor tile grid and ceiling strips for floodwater. The [water shader](../../engine/fluids.goose) now intersects the Snell direction with a local horizontal sediment plane. It uses the ground material at the refracted point, filtered solar shadows, caustics, wavelength-dependent absorption and in-scattering. The other direction samples the moving sky. Rain and lightning affect both contributions. A submerged camera swaps the roles of the reflected and transmitted directions. This approximation cannot resolve submerged geometry or reflections of nearby trees. Use Hybrid or Path X3 for those intersections.

[Raster comparison](../../screenshots/forest/sediment.png) shows the previous image on the left. Set GOOSE_SHOT=51, GOOSE_WIDTH=1920, GOOSE_SKY_MS=11900, GOOSE_SEASON_MS=30000, GOOSE_BATH_TICK=292, GOOSE_PASS=10, GOOSE_QUALITY=3, GOOSE_FIXED=1 and GOOSE_FRAMES=120. [Hashes](../../results/fifth/bank-hashes.log) cover all five GOOSE_RT values. Hybrid and Path X3 matched byte for byte at this viewpoint. [78 checks passed](../../results/fifth/bank-tests.log) at an 8192 KiB stack limit.

The RTX 4070 reentry runs follow the 140-frame command above with GOOSE_RT set to 0, 1 or 4. Each pair ran the old binary first at native 3840 × 2160 Ultra. These short runs include the return transition.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | CPU % | GPU % | GPU command ms | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Raster before](../../results/fifth/siltOld-0.log) |122.47|71.78|66.74|12.875|14.982|0|108.06|72.50|4.986|586.01|858.72|
| [Raster after](../../results/fifth/siltNew-0.log) |125.74|79.43|70.99|11.095|14.085|0|106.46|77.00|5.379|611.73|858.72|
| [RT Shadows before](../../results/fifth/siltOld-1.log) |116.78|67.51|57.16|12.135|17.494|1|102.74|86.00|6.742|720.71|1018.85|
| [RT Shadows after](../../results/fifth/siltNew-1.log) |106.29|71.70|66.47|12.855|15.042|0|98.06|95.00|7.444|752.75|1018.85|
| [RT Probes before](../../results/fifth/siltOld-4.log) |112.49|67.20|64.52|14.265|15.496|0|103.74|85.00|6.600|722.25|1019.04|
| [RT Probes after](../../results/fifth/siltNew-4.log) |110.37|74.97|68.39|12.055|14.621|0|101.22|89.75|7.344|753.21|1019.04|

GPU command time rose by 0.393–0.744 ms. Peak RSS rose by 26–32 MiB while reported graphics allocations stayed constant. CPU usage is aggregated across threads. One pair per mode is insufficient to establish sustained frame pacing.
