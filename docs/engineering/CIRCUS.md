# The Last Applause

Walk south through the center of the tiled baths, or follow the passage from the eclipse hall. Both paths lead to the same tent. [Performers and spectators](../../arena/circus.goose) use the same GPU skeleton pipeline as the birds. The audience's torsos remain fixed and their heads turn toward the viewer during shared time windows. Nine performers bend and collapse on the downbeat.

| Early beam interpolation | Stable projector IDs and softer extinction |
|---|---|
| ![Banding](../../screenshots/circus/beam256.png) | ![Updated](../../screenshots/circus/softbeam256.png) |

These are matched Raster captures of shot 34 at tick 155 with 256 lights. Interpolation of the projector number could truncate a nearly integral value to the wrong parameter record. The volume pass now marks the input flat and rounds it before lookup. Compare the [original stage](../../screenshots/circus/prering.png), [32-light Path X3 view](../../screenshots/circus/softbeam32.png), [128-light Hybrid close-up](../../screenshots/circus/softbeam128.png) and [seated audience](../../screenshots/circus/softseats.png).

## Mechanisms and limits

- [Projectors](../../engine/projectors.goose) use two full-size depth maps plus one 16 × 16 tiled depth atlas. On Ultra each local tile is 256 × 256 for every light count. The local lights query nearby skinned casters. The broad beams also draw static architecture and rain. A 3 × 3 neighborhood bounds per-surface local lookups for the configured fixture pitch, cone angles and throws. The surface pass evaluates irradiance, gloss, occlusion and projected patterns. A separate volume pass estimates view-ray overlap, samples three shadow depths, and applies an angular scattering term and exponential attenuation. It is a single-scattering approximation.
- [Liquid film](../../engine/film_flow.goose) uses ballistic droplets, secondary splashes, a 49 × 49 depth field, pairwise conservative flux and slow drainage. Wet material participates in specular transport in Hybrid and Path X3. The two broad lights also illuminate first-hit reflections. The layer does not solve full three-dimensional fluid dynamics.
- [The performance](../../arena/show.goose) generates an original distorted calliope part. A low-pass pair splits the signal into three bands and an energy follower per band drives the next frame. The mixer and gesture clock share the sample count. [Spatial sound](../../engine/audio.goose) adds a low drone, pitch instability and processed speech. The short whisper is an offline asset made with the [existing narrator](../game/VOICE.md).
- In Settings use **Stage Lights** to select a count and **Intense Flashes** to opt into additional peaks. The default is off. Moving beams, lasers and color changes remain. Volumetrics and shadows need to be enabled to see the complete show.

## Native 4K stress test

Use the [Stage 5 setup](STAGE5.md) with the 0.3.7 toolchain and unset GOOSE_REPLAY. Switch GOOSE_RT between 0 and 4 and GOOSE_LIGHTS among 32, 64, 128 and 256.

```sh
GOOSE_RING=1 GOOSE_FIXED=1 GOOSE_FRAMES=240 GOOSE_WIDTH=3840 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_LIGHTS=256 GOOSE_AUDIO=null ./FriedGooseArena
```

All twenty runs measured 240 frames after 30 warmup frames on the same RTX 4070, with 91 active GPU skeletons at peak, 1,648 droplet impacts and no dropped audio frames. The camera stays at the entrance. Each cell links to a full log with CPU, GPU, memory and pacing measurements.

| Lights | Raster FPS | RT Shadows | Hybrid | Path X3 | RT Probes |
|---:|---:|---:|---:|---:|---:|
|32|[168.99](../../results/fifth/rig32-raster.log)|[153.69](../../results/fifth/rig32-shadows.log)|[146.57](../../results/fifth/rig32-hybrid.log)|[45.32](../../results/fifth/rig32-path.log)|[151.88](../../results/fifth/rig32-probes.log)|
|64|[161.06](../../results/fifth/rig64-raster.log)|[149.56](../../results/fifth/rig64-shadows.log)|[136.89](../../results/fifth/rig64-hybrid.log)|[46.14](../../results/fifth/rig64-path.log)|[145.56](../../results/fifth/rig64-probes.log)|
|128|[144.20](../../results/fifth/rig128-raster.log)|[140.50](../../results/fifth/rig128-shadows.log)|[125.89](../../results/fifth/rig128-hybrid.log)|[44.54](../../results/fifth/rig128-path.log)|[134.84](../../results/fifth/rig128-probes.log)|
|256|[126.50](../../results/fifth/rig256-raster.log)|[119.35](../../results/fifth/rig256-shadows.log)|[113.98](../../results/fifth/rig256-hybrid.log)|[41.22](../../results/fifth/rig256-path.log)|[116.22](../../results/fifth/rig256-probes.log)|

| 256 lights | 1% low | 0.1% low | P99 ms | Worst ms | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Raster |94.55|85.42|9.735|11.706|108.98|86.57|385.31|658.22|
| RT Shadows |90.52|87.43|10.745|11.437|108.80|90.71|522.07|773.91|
| Hybrid |97.11|90.28|9.905|11.076|102.34|97.25|522.63|837.72|
| Path X3 |36.04|33.58|26.455|29.773|42.18|99.09|523.09|882.29|
| RT Probes |92.23|84.79|10.195|11.793|106.78|93.12|522.56|774.10|

Every non-Path interval was under 16.67 ms. Path X3 missed 239 of 240 deadlines at each count. At 256 lights its HDR and ray stage averaged 19.097 ms against 0.951 ms for the shadow stage. These are short fixed-view trials, not full-session guarantees.

## Depth-limited volumes

The [proxy builder](../../engine/volume.goose) emits entry faces only when the camera lies outside their axis interval. Near the camera it clips faces against the view plane and closes the section with a convex fan. This avoids integrating the same volume twice along a ray and keeps the effect present when the camera enters it. The [HDR render pass](../../engine/vulkan.goose) exposes its D32 depth as a read-only input attachment to the volume subpass. Flame and smoke integrate the visible section of their tilted ellipsoid. [Projector scattering](../../engine/projectors.goose) limits the estimated chord and all three shadow samples to the visible segment. Volumes still use approximate density fields and centre-based ordering.

[Stage comparison](../../screenshots/circus/volume-depth.png) shows 08b44c4 on the left and the corrected view on the right. Use shot 35, tick 155, 256 lights, pass 10, Path X3, 1920-wide Ultra and fixed simulation.

[Wall check](../../screenshots/fifth/volume-wall.png) shows the wall alone, a hidden plume, a partially visible plume and the camera inside a plume. Set GOOSE_SHOT=2, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_PASS=1 and GOOSE_VOLUME_CHECK=1 through 4. In both Raster and Path X3 the [full BMP hashes](../../results/fifth/volume-wall.log) for stages 1 and 2 matched. Stages 3 and 4 differed. The [72 checks](../../results/fifth/volume-tests.log) include rays crossing one entry face, a clipped side and the near section. The 0.0465 m section includes a small allowance beyond the 0.0462 m scene near plane.

With GOOSE_GPU_WINDOWS=1 the profiler reports the subintervals of the longest GPU command sample within the detailed sample window. Using the 256-light command above, [08b44c4](../../results/fifth/hullBase.log) reached 37.84 FPS and P99 66.455 ms. [Depth-limited volumes](../../results/fifth/depthProbe3.log) reached 38.40 FPS and P99 67.385 ms. The latter run still had 15 intervals above 50 ms. The peak GPU sample spent 46.730 ms in static shading and 2.993 ms in effects. The [full rebuild control](../../results/fifth/hullBuild.log) eliminated those long intervals. Short 65-frame compatibility checks also ran in [Raster](../../results/fifth/depthProbe0.log), [RT Shadows](../../results/fifth/depthProbe1.log), [Hybrid](../../results/fifth/depthProbe2.log) and [RT Probes](../../results/fifth/depthProbe4.log).

## Variable particle topology and ray traversal

[Rain emission](../../engine/film_flow.goose) alternates between falling drops and a varying number of splash triangles. A later portal skin job previously kept those particles in the refittable prefix. Matching triangle counts and skin offsets across two frames did not imply the same spatial ordering. When unrelated triangles reuse the same primitive indices, refitting an existing hierarchy can produce expensive overlap during traversal.

The [acceleration builder](../../engine/acceleration.goose) now lets a procedural producer mark the first vertex where identity can change. That range and all subsequent jobs are rebuilt in a separate BLAS. The prefix keeps its own layout checks and update cadence. If the suffix exceeds its capacity the engine rebuilds the full dynamic range and invalidates refit history. No geometry is dropped. The [73 checks](../../results/fifth/volatile-tests.log) cover later skin jobs and the fallback.

On the 240-frame 256-light run, [84585fe](../../results/fifth/depthProbe3.log) had 15 refits, 15 intervals above 50 ms, P99 67.385 ms and a 1% low of 14.76 FPS. Rebuilding the entire range with [GOOSE_REFIT=0](../../results/fifth/hullBuild.log) removed the long intervals. With the new split the main BLAS received 69 builds and 201 refits including warmup. The suffix was built 270 times. The worst GPU sample fell from 66.493 to 23.324 ms. These measurements support the traversal diagnosis but do not count individual node visits.

Use the 4K command above with GOOSE_GPU_WINDOWS=1, GOOSE_CAPTURE_LAST=1, GOOSE_RT=3 and the indicated light count. All runs used the RTX 4070, native resolution, Ultra, Xvfb and ALSA null. Each row represents one run.

| Lights and frames | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Over 50 ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [32 × 240](../../results/fifth/volatile32.log) |48.46|44.46|44.00|22.365|22.726|0|40.42|99.00|720.74|1158.47|
| [64 × 240](../../results/fifth/volatile64.log) |47.83|44.05|43.95|22.615|22.752|0|41.52|99.00|720.20|1158.47|
| [128 × 240](../../results/fifth/volatile128.log) |47.32|41.94|41.58|23.665|24.049|0|43.75|99.21|720.92|1158.47|
| [256 × 240](../../results/fifth/volatile256.log) |44.06|40.08|39.74|24.585|25.157|0|46.91|99.45|719.68|1158.47|
| [256 × 900](../../results/fifth/volLong.log) |43.14|38.62|37.47|25.615|26.683|0|44.82|99.25|720.70|1158.47|

The 900-frame run used 695 refits and 235 full builds for the main range. It still missed 899 deadlines at 16.67 ms. The longest GPU sample spent 12.637 ms on static shading and 4.408 ms on effects.

[Image hashes](../../results/fifth/volatile-images.log) matched for the original, forced rebuild and split versions at sample 240. A second pair stopped at sample 56, where the [old build](../../results/fifth/volPeakOld.log) reproduced a 66.981 ms GPU spike. The [new build](../../results/fifth/volPeakNew.log) peaked at 22.340 ms over those 56 samples. Both sample-56 images matched byte for byte with 716,955 vertices. This comparison checks the acceleration change only, after the volume clipping correction.

## Projector support and shadow map selection

The surface pass rejects samples outside the unit cone or behind the near plane before fetching pattern parameters. The volume pass branches on the flat fixture ID before taking the three chord samples. This selects the local atlas or one wide map while preserving the original per-map filter. The previous shader expressed all three lookups before selecting the result. Hardware instruction counts were not measured.

Use the 240-frame 4K Path X3 setup above. Each row is a single run. [Final frame hashes](../../results/fifth/cone-images.log) matched within each pair. The [73 checks](../../results/fifth/cone-tests.log) ran on an 8192 KiB stack.

| Lights and build | FPS | 1% low | P99 ms | HDR and rays ms |
|---|---:|---:|---:|---:|
| [32, 94ffc69](../../results/fifth/coneRef32.log) |48.86|44.56|22.265|15.568|
| [32, early rejection](../../results/fifth/coneTest32.log) |49.24|44.50|22.375|15.753|
| [256, 94ffc69](../../results/fifth/coneRef256.log) |42.97|38.71|25.515|18.361|
| [256, early rejection](../../results/fifth/coneTest256.log) |44.35|39.75|25.075|17.856|

The smaller light count showed no clear improvement. The 256-light run saved 0.505 ms in HDR and ray queries.

## Height-dependent projector lists

The [projector grid](../../engine/projectors.goose) uses the local shadow atlas layout. Its 16 × 16 fixture array has a one-cell border for queries near the edges. Each of three height layers stores a nine-bit candidate mask per cell. The CPU projects the two extreme cone slopes onto each layer and pads the bounds by 1 mm. Heights at or below zero retain every powered local neighbor. The other layers cover (0, 3] and (3, ∞) metres. Both broad projectors remain independent. Masks occupy 3,888 bytes in the existing lighting uniform, bringing its total size to 16,288 bytes.

The fragment shader walks set bits in ascending order to preserve the original accumulation order. This optimization assumes the existing 2.5 m pitch and bounded local throw. Changing the fixture layout or increasing the maximum beam spread may require a larger neighborhood. Shadow resolution, light count, volumetric samples and path depth remain unchanged.

The [74 checks](../../results/fifth/grid-tests.log) exercise 48,144 projected points across the four light counts, at the beam centre and just inside the rim. They also check candidate IDs and inactive fixtures. The 256-light test stored 3,511 local candidates across 972 cells at one show time. This is a grid population count, not the number of shader invocations.

Repeat the preceding 240-frame setup with GOOSE_LIGHT_GRID=0 for all nine local candidates and GOOSE_LIGHT_GRID=1 for the default mask. At 32 and 128 lights the control ran first. At 64 and 256 lights the default ran first. Both versions use the same bit iteration. Each result is one run.

| Lights | Mask | FPS | 1% low | P99 ms | Worst ms | HDR and rays ms | CPU % | GPU % |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| [32](../../results/fifth/grid32-0.log) | Off |49.64|45.01|22.115|22.292|15.422|41.52|99.00|
| [32](../../results/fifth/grid32-1.log) | On |50.08|46.58|21.435|21.491|15.214|41.55|99.00|
| [64](../../results/fifth/grid64-0.log) | Off |48.27|44.10|22.435|22.846|15.931|41.60|99.26|
| [64](../../results/fifth/grid64-1.log) | On |49.24|44.47|22.375|22.584|15.606|42.83|99.00|
| [128](../../results/fifth/grid128-0.log) | Off |46.28|42.71|23.215|23.575|16.693|44.00|99.21|
| [128](../../results/fifth/grid128-1.log) | On |46.57|42.34|23.425|23.915|16.604|43.54|99.42|
| [256](../../results/fifth/grid256-0.log) | Off |44.15|40.22|24.655|25.176|17.823|46.53|99.90|
| [256](../../results/fifth/grid256-1.log) | On |45.37|40.31|24.345|25.638|17.181|48.08|99.00|

Peak VRAM was 1158.47 MiB in every test. No interval exceeded 50 ms, but none of the runs maintained 60 FPS. The 128-light case had a slightly worse P99 and 1% low. [Hashes](../../results/fifth/grid-images.log) matched for all four pairs of 4K endpoints and six additional 1920 × 1080 pairs. Those use shots 34, 35 and 37 at ticks 17 and 155 with 256 lights, pass 10, fixed simulation, Ultra and Path X3.
