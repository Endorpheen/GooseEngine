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
