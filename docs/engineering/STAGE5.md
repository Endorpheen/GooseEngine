# Stage 5 measurements and visual comparisons

## What the tests cover

The deterministic combat replay runs through the three waves and boss defeat. It skips film playback, uses one weapon and does not visit every room. A separate motion test stresses input and the stairs. The [dialogue tests](../game/VOICE.md) cover the prologue and both endings independently.

For a matched run use a 3840 × 2160 X server on the RTX 4070, the [source build](../../README.md), an unused configuration path and the NVIDIA Vulkan driver. The measured runs used Xvfb with MIT-SHM, a dedicated transfer queue and ALSA null. They measure real render throughput without monitor refresh pacing. A desktop compositor and physical audio output can behave differently.

```sh
Xvfb :188 -screen 0 3840x2160x24 -nolisten tcp -noreset &
server=$!
sleep 1
export DISPLAY=:188 GOOSE_AUDIO=null GOOSE_CONFIG=build/profile.cfg GOOSE_SAVE=build/profile.sav
export GOOSE_WIDTH=3840 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=1657 GOOSE_REPLAY=1
for mode in 0 1 2 3 4
do
    GOOSE_RT=$mode ./FriedGooseArena > "build/campaign-$mode.log"
done
kill "$server"
```

The simulation advances at 60 Hz. After 30 warmup frames, the benchmark measures 1,657 frames using wall time. Average FPS includes the final queue drain. Frame percentiles use individual intervals. Each low is the reciprocal of the mean duration of the slowest fraction, rounded up to a whole number of frames. The 0.1% low here represents just two frames. GPU timings use Vulkan timestamp pairs. CPU usage is process time relative to one core, GPU utilization is device-wide, RSS is a high-water mark and graphics memory is sampled per process. CPU and GPU intervals overlap.

## Frame spikes

- [Input stress](../../results/fifth/motion-hashes.log). The original scalar index expression generated a 1 MiB copy on each platform memory read. This affected both X11 event handling and clock sampling. With 96 injected events per frame the instrumented build ran at [18.36 FPS](../../results/fifth/mouse-old-96.log) with 284 intervals over 50 ms. Slice indexing and fewer event reads reached [161.51 FPS](../../results/fifth/mouse-new-96.log) with zero such intervals. Captures matched. Repeat with replay unset, GOOSE_TRAVERSE=1, GOOSE_MOTION_EVENTS=0, 16 or 96, GOOSE_RT=0 and GOOSE_FRAMES=300. Profiling itself amplified the old copy cost. This stress test establishes a mechanism, not the event rate of a particular mouse. See [FG-GE-009](COMPILER_ISSUES.md).
- [Presentation](../../results/fifth/wsi-profile.log). Forced WSI on the virtual display blocked in presentation. Frame fences and per-image semaphores replace queue-wide waits. The [fallback run](../../results/fifth/failover.log) exercises the switch after persistent stalls. For physical desktop diagnosis run `GOOSE_PROFILE=1 GOOSE_TRACE=1 ./FriedGooseArena` in a fresh shell and exit normally.
- [Directional depth](../../results/fifth/depth-match.log). Restore the static D32 map before drawing moving casters. This consumes 64 MiB at 4096². The measured shadow pass went from [1.777](../../results/fifth/depth-before.log) to [0.703 ms](../../results/fifth/depth-after.log).
- [Transfer](../../results/fifth/async-match.log). A second full-size output target allows an independent copy queue to overlap presentation with rendering. The boss run changed from [57.50](../../results/fifth/async-before.log) to [59.03 FPS](../../results/fifth/async-after.log). Both paired optimizations retained identical final pixels.

## Upper deck

An occluded marker did not penetrate the opaque depth pass. A marker below the gallery but visible past its lip did enter the screen-space reflection. The depth tolerance accepted samples below the reflecting plane. The renderer now reconstructs sample height at the texel center and checks the side of the plane. Secondary reflection directions also respect the geometric hemisphere. No floor geometry was added.

In [isolated reflection tests](../../results/fifth/floor.log), toggling the lower marker added 969 and 5,778 marker-colored pixels in views 5 and 6 respectively. Both differences became zero. Warm reflections remained. Use GOOSE_BATCH=1, GOOSE_WIDTH=1280, GOOSE_SHOT=16, GOOSE_PASS=8, GOOSE_DECK=5 or 6 and GOOSE_MARKER=0 or 1. The [pixel counter](../../tests/deck_pixels.goose) reads DECK_IMAGE. These views isolate a specific reflection leak, not every possible clipping case.

[Reflection before](../../screenshots/fifth/ssr-before.png) · [Reflection after](../../screenshots/fifth/ssr-after.png)

## Matched views

These 1920 × 1080 Ultra raster stills isolate appearance from 4K throughput. The gameplay pairs compare v0.4.0 with 30d4d73. The film pairs show the apartment revision at 1719bbf, before subsequent material edits. Use GOOSE_SHOT=15 with the film number and cue in milliseconds for those pairs.

| Scene | v0.4.0 | Revised |
|---|---|---|
| Boss, shot 2 | [Before](../../screenshots/fifth/original-battle.png) | [After](../../screenshots/fifth/final-battle.png) |
| Face and wings, shot 3 | [Before](../../screenshots/fifth/original-warden.png) | [After](../../screenshots/fifth/final-warden.png) |
| First wave, shot 9 | [Before](../../screenshots/fifth/original-flock.png) | [After](../../screenshots/fifth/final-flock.png) |
| Gallery, shot 4 | [Before](../../screenshots/fifth/original-gallery3.png) | [After](../../screenshots/fifth/final-gallery3.png) |
| Apartment, 1 / 2700 | [Before](../../screenshots/fifth/original-1-2700.png) | [After](../../screenshots/fifth/updated-1-2700.png) |
| Distortion, 1 / 13900 | [Before](../../screenshots/fifth/original-1-13900.png) | [After](../../screenshots/fifth/updated-1-13900.png) |
| Escape, 2 / 9000 | [Before](../../screenshots/fifth/original-2-9000.png) | [After](../../screenshots/fifth/updated-2-9000.png) |
| Captivity, 3 / 9500 | [Before](../../screenshots/fifth/original-3-9500.png) | [After](../../screenshots/fifth/updated-3-9500.png) |

The new wing mesh has asymmetric edges, twisting vanes, filtered barbs and luminous tips. The flame volume integrates warped sheets, temperature and soot along the viewing ray. Material height derivatives perturb normals, and pitting affects both roughness and albedo. These are procedural approximations. The character remains stylized and the fire has no fluid simulation. There is no matched cross-engine benchmark.

## Material revision at 30d4d73

| Mode and log | FPS | 1% low | 0.1% low | P99 ms | Max ms | Over 16.67 ms |
|---|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/fifth/material-raster.log) |147.73|103.83|93.45|9.005|11.025|0|
| [RT Shadows](../../results/fifth/material-shadows.log) |143.26|98.32|91.27|9.775|11.024|0|
| [Hybrid](../../results/fifth/material-hybrid.log) |124.52|90.35|83.14|10.675|12.334|0|
| [Path X3](../../results/fifth/material-path.log) |62.43|48.36|46.31|20.325|21.801|664|
| [RT Probes](../../results/fifth/material-probes.log) |142.34|97.30|89.49|9.785|11.301|0|

Path X3 consumed 15.252 ms of GPU command time on average. HDR and ray queries accounted for 11.651 ms, post for 1.470 ms, acceleration and ray data for 1.054 ms, and directional shadows for 0.803 ms. Device utilization was 99.48%. Average throughput exceeded 60 FPS but the frame budget was missed on 40.1% of frames. The earlier [campaign](../../results/fifth/campaign-path.log) at 8b355c6 averaged 62.76 FPS. Small differences in single runs can be noise.

## Forged geometry, lighting and smoke at c072af9

[Combat](../../screenshots/fifth/volume-battle.png) · [Plumage](../../screenshots/fifth/volume-warden.png) · [Path X3](../../screenshots/fifth/volume-path.png) · [Regression output](../../results/fifth/tests.log)

Column inserts use chamfered sections. Suspended lamps hang from elliptical links with a circular cross section and continuous normals. Four staggered rows follow the neck centerline. The direct diffuse term now accounts for Fresnel and metalness independently of sky fill. High and Ultra shadow filtering estimates penumbra width from depth comparisons around each receiver. This is a finite approximation to an extended source, not a sampled area light.

Separate smoke and flame volumes integrate extinction along each view ray. The renderer orders them by camera-space center and applies their transmittance to the indirect buffer as well as direct lighting. Overlapping volumes can still exchange order. There is no temporal blending or reduced internal resolution in these tests.

### Same replay on the release binary and the development build

The reference executable matches the [v0.4.0 SHA-256 manifest](../../results/fourth/assets.sha256). Repeat the command above with each executable. The release includes the final drain in its last interval, which can increase its maximum. The release does not report percentile lows. Values below use the original logs without retrofitting a different profiler.

| Mode | v0.4.0 FPS | Current FPS | 1% low | 0.1% low | P99 ms before → after | Max ms before → after | Over 16.67 ms before → after |
|---|---:|---:|---:|---:|---:|---:|---:|
| Raster | [93.96](../../results/fifth/baseline-raster.log) | [146.01](../../results/fifth/volume-raster.log) |106.07|93.43|14.605 → 8.825|21.384 → 11.079|5 → 0|
| RT Shadows | [90.96](../../results/fifth/baseline-shadows.log) | [140.98](../../results/fifth/volume-shadows.log) |97.91|87.25|14.135 → 9.675|19.383 → 11.736|2 → 0|
| Hybrid | [87.01](../../results/fifth/baseline-hybrid.log) | [123.77](../../results/fifth/volume-hybrid.log) |89.54|84.57|14.765 → 10.755|22.822 → 11.965|4 → 0|
| Path X3 | [53.60](../../results/fifth/baseline-path.log) | [62.66](../../results/fifth/volume-path.log) |48.78|46.99|23.135 → 20.075|32.061 → 21.465|1328 → 730|
| RT Probes | [91.18](../../results/fifth/baseline-probes.log) | [138.59](../../results/fifth/volume-probes.log) |95.01|90.88|14.045 → 10.165|21.290 → 11.080|1 → 0|

| Mode | CPU % | GPU % | GPU commands ms | Peak RSS MiB | Graphics MiB |
|---|---:|---:|---:|---:|---:|
| Raster |128.20|85.02|3.933|234.84|318.04|
| RT Shadows |125.90|92.26|5.156|372.29|425.91|
| Hybrid |112.11|97.92|6.975|375.04|489.72|
| Path X3 |61.81|99.27|15.345|342.45|496.35|
| RT Probes |124.53|91.65|5.344|371.63|426.10|

All ten runs ended with 12 kills, 60 boss hits, zero boss HP and 45 player HP. The final Path X3 frame grew from 280,302 to 339,048 vertices with 36 of 36 drawn detail pages at full detail in both runs. The [deck regression](../../results/fifth/volume-deck.log) again showed zero additional marker pixels in both views.

The current Path X3 run missed the budget on 44.1% of frames, up from 40.1% in the preceding material pass. No interval exceeded 50 ms. Boss and other geometry stages averaged 3.825 and 2.910 ms respectively. GPU wait averaged 7.523 ms with no major page faults. The combined HDR and ray stage averaged 11.851 ms and peaked at 15.725 ms. Acceleration and ray data took 1.094 ms, shadow rendering 0.761 ms and post 1.357 ms on average. A sustained 60 FPS in Path X3 remains unverified. These single runs cannot establish desktop pacing or rare long-session stalls.

## Vertex residency and helper lanes at 1728168

The same combat replay now exits fragment helper invocations after the last material derivative. Device-local geometry feeds depth, directional shadows and HDR. When coherent CPU-visible local memory is available, both workers write to disjoint regions of the current slot directly. GOOSE_DIRECT_VERTICES=0 forces the staged fallback. Compare [helper lanes](../../results/fifth/helper-campaign.log) and [shared geometry](../../results/fifth/shared-geo-campaign.log). The 300-frame boss checks matched the previous image [after the shader change](../../results/fifth/helper-match.log), [after buffer reuse](../../results/fifth/shared-geo-match.log) and [after direct mapping](../../results/fifth/direct-geo-match.log).

| Mode | FPS | 1% low | 0.1% low | P99 ms | Max ms | Late |
|---|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/fifth/local-raster.log) |152.09|99.70|96.42|9.735|10.377|0|
| [RT Shadows](../../results/fifth/local-shadows.log) |142.74|90.03|72.27|10.445|15.466|0|
| [Hybrid](../../results/fifth/local-hybrid.log) |138.66|97.72|86.53|9.835|11.723|0|
| [Path X3](../../results/fifth/local-path.log) |71.12|55.99|52.54|17.625|19.269|92|
| [RT Probes](../../results/fifth/local-probes.log) |142.24|99.16|93.66|9.785|10.734|0|

The extended map was not present yet. Path X3 still missed 92 of 1,657 deadlines. Long sessions now stop writing exact samples after frame 16,384 and continue measuring the histogram.

## GPU timing windows

Set `GOOSE_GPU_WINDOWS=1` for four extra Vulkan timestamps inside the HDR render pass. The [profiler](../../engine/metrics.goose) reports groups of 60 completed GPU samples after timing finishes, including a partial final group. The first 7,680 samples have detailed coverage. Aggregate timing continues beyond this limit. The regular path keeps eight timestamps. Additional markers can change GPU scheduling.

The first two columns after each sample range are mean and maximum GPU command time in microseconds. The five following means partition HDR time into depth, dynamic geometry including the HUD, static geometry including detail pages, liquids and blended effects including pass completion. A boundary measures elapsed GPU time between markers and cannot isolate a single shader instruction. The late column counts GPU command intervals above 1/60 s. Host frame intervals also include submission and presentation effects.

Use the 1657-frame combat replay above with GOOSE_RT=3 and GOOSE_CAPTURE_LAST=1. The [instrumented run](../../results/fifth/gpuWindows-1.log) and [control](../../results/fifth/gpuWindows-0.log) produced [identical final BMPs](../../results/fifth/gpuWindows-images.log). In samples 61–120 the static pass averaged 10.006 ms and the dynamic pass 1.281 ms. In samples 1081–1140 the corresponding times were 4.547 ms and 8.414 ms. The latter interval missed 42 of 60 GPU deadlines. These measurements include the 4K scene at Ultra settings on the RTX 4070. The [64 checks](../../results/fifth/gpuWindows-tests.log) include timestamp scale, partition boundaries and overflow handling.

Three exploratory changes were removed after matched tests. Each row is a single pair of runs. Differences this small do not establish an improvement.

| Experiment | Control FPS | Trial FPS | Control / trial P99 ms |
|---|---:|---:|---:|
| [Opaque query loop](../../results/fifth/pathLoop.log) vs [single proceed](../../results/fifth/pathSingle.log) |59.70|59.38|19.975 / 20.055|
| [General shader](../../results/fifth/indoor-0.log) vs [local lighting variant](../../results/fifth/indoor-1.log) |60.60|60.10|19.595 / 19.875|
| [Fast build](../../results/fifth/traceHint-0.log) vs [fast trace](../../results/fifth/traceHint-1.log) for dynamic BLAS |60.90|58.93|19.665 / 19.935|

## Apartment panels and deformation

The [surface generator](../../engine/surfaces.goose) subdivides all six faces of a panel with matching edges. [Scene deformation](../../engine/mesh.goose) now transforms smooth normals by the inverse transpose of the local displacement Jacobian. The desk light follows the same displacement as its lamp. The new linear emission material carries low-level radiance for displays, diffusers and sky gradients into the camera shader and triangle-hit shading.

The [apartment](../../arena/apartment.goose) uses these primitives for the desk, drawer fronts, laptop, mattress and headboard. The clock digits lie on the display. The outer skyline adds a second layer of towers and aerials. The shade is pleated geometry with an approximate emissive gradient.

Compare 73ba222 on the left with the new geometry on the right in [the opening](../../screenshots/fifth/room-2700.png), [the distortion](../../screenshots/fifth/room-14300.png) and [the return](../../screenshots/fifth/room-8000.png). Use GOOSE_SHOT=15, GOOSE_WIDTH=1920, GOOSE_RT=3, GOOSE_QUALITY=3, GOOSE_FIXED=1 and GOOSE_FRAMES=120. Select film 1 at 2700 and 14300 ms or film 2 at 8000 ms using GOOSE_FILM and GOOSE_CUE. Previews are reduced to 800 pixels per view.

The [77 checks](../../results/fifth/city-tests.log) include panel corners, displaced emitter coordinates and normal tangency. With the [full narration protocol](../game/VOICE.md), [opening](../../results/fifth/city-1.log), [escape](../../results/fifth/city-2.log) and [captivity](../../results/fifth/city-3.log) PCM [matched the prior build](../../results/fifth/city-audio.log). In the opening the CPU geometry stage rose from 4.670 to 6.853 ms, P99 rose from 15.675 to 18.675 ms and 381 intervals exceeded 16.67 ms. Mean GPU time changed from 11.325 to 11.037 ms.

## GPU deformation of rigid scenery

The [compute path](../../engine/skinning.goose) reuses the bind geometry and current frame slot. A deformation job writes warped positions and inverse-transpose normals into the same output stream used for depth, rasterization, shadows and ray queries. Visibility falls back to drawing these batches because the rigid bounds omit the nonlinear warp.

The [apartment](../../arena/apartment.goose) registers four batches with 56,676 vertices in total. The floor and ceiling are separate to preserve the shadow caster boundary. The changing skyline, bedding folds, clock, phone and particles still use the CPU generator. The extra bind capacity costs 4 MiB per allocated copy. GOOSE_WARP_CACHE=0 selects CPU geometry generation, which is also the fallback when compute skinning is unavailable.

Compare 73ba222 on the left with the new GPU path on the right at [2.7 s](../../screenshots/fifth/gpu-room-2700.png), [14.3 s](../../screenshots/fifth/gpu-room-14300.png) and [8.0 s into the escape](../../screenshots/fifth/gpu-room-8000.png). The four original camera checks were also repeated on one build with the cache off and on. These paths differ numerically. The CPU evaluates the deformation in double precision while the GPU reads float32 positions and computes in float32. [Netpbm RGB PSNR](../../results/fifth/warp-psnr.log) on the 1920-wide images ranged from 42.90 dB in red during the distortion to an identical blue channel in the escape. This comparison checks rendered output, not a bound on geometric error.

Use the [fixed cinematic protocol](../game/VOICE.md) on the RTX 4070. Each run renders the entire sequence including the 30 warmup frames and one transition frame. Late counts exclude warmup. [Regression results](../../results/fifth/warp-tests.log) cover 77 checks.

| Sequence, 4K Ultra Path X3 | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Late intervals | CPU % | GPU % | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening, GPU](../../results/fifth/warpFilm-1.log) |81.84|62.26|61.00|15.825|16.473|0|50.67|98.41|1162.47|
| [Escape, GPU](../../results/fifth/warpFilm-2.log) |96.04|65.07|64.14|15.185|15.588|0|59.52|99.00|1162.47|
| [Captivity, no apartment](../../results/fifth/warpFilm-3.log) |69.09|58.99|58.06|16.705|17.220|10|15.20|99.00|1162.47|
| [Opening, CPU control](../../results/fifth/warpOff-1.log) |71.43|50.43|48.26|19.115|20.833|579|61.77|87.83|1162.47|

In the same executable the opening's CPU geometry stage fell from 6.997 to 4.502 ms while GPU command time rose from 11.078 to 11.322 ms. Both paths drew 468,723 vertices at the end of warmup. [PCM hashes](../../results/fifth/warp-audio.log) matched the previous interior build across all sequences. These are individual Xvfb runs. The opening met the frame budget on this run. Captivity and the interactive workload still require work.

## Feather geometry and directional response

The [vane generator](../../arena/goose.goose) uses a curved shaft with asymmetric edges. The last edge pair stops 0.36 of a segment short of the tip. Previously both edges collapsed onto the last shaft vertex and one triangle on each side had zero area. Longitudinal UV coordinates follow the inset so wing skin weights track that offset. Camber scales with width and length, and the two sides now agree on shaft color. The crest explicitly selects the feather material. The wing batch still occupies 21,888 vertices. Both boss captures reported 784,194 total skin bind vertices.

The [fragment shader](../../engine/light.goose) recovers a longitudinal direction from the deformed position and transverse UV derivatives. It tapers and filters the shaft, varies the spacing and sweep of the barbs, and uses the fiber response for a directional sheen. The old additive line down the shaft is gone. A tighter material test keeps the leaf tag out of feather emission. Barbs are still a surface pattern. Close views retain visible layers and angular outlines.

These comparisons show ad9dd13 on the left. Set GOOSE_WIDTH=1920, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_QUALITY=3 and GOOSE_RT=3.

- [Wings](../../screenshots/fifth/warden-wings.png) and [throat](../../screenshots/fifth/warden-feathers.png) use shot 3. The throat crop is 450 × 555 at (711, 220).
- [Pelicans](../../screenshots/fifth/pelican-feathers.png) use shot 9, cropped to 540 × 330 at (721, 350).
- [Captivity](../../screenshots/fifth/captivity-wings.png) uses shot 15, GOOSE_FILM=3 and GOOSE_CUE=1700 and 4050.

[80 checks](../../results/fifth/plumeLight-tests.log) include five profiles with area, shaft continuity, tip and count assertions. [Hashes](../../results/fifth/quills-hashes.log) matched between GOOSE_THREADS=1 and 7 for shots 3 and 9 with GOOSE_SKIN=0. The fixed-step defeat soundtrack matched across versions, with three narrated cues and zero dropped audio frames.

Native 3840 × 2160 Ultra Path X3 on RTX 4070, fixed step, GOOSE_CAPTURE_LAST=1. The 751-frame defeat sequence used GOOSE_FILM=3 and GOOSE_THREADS=7, baseline first. The 1,657-frame combat replay used GOOSE_REPLAY=1 and GOOSE_GPU_WINDOWS=1, revised build first.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | CPU % | GPU % | GPU command ms | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Defeat before](../../results/fifth/quills0-3.log) |68.54|58.56|57.98|16.895|17.246|15|14.74|99|13.816|771.48|1162.47|
| [Defeat after](../../results/fifth/quills1-3.log) |68.54|57.95|57.45|16.955|17.406|18|14.23|99|13.804|762.12|1162.47|
| [Combat before](../../results/fifth/quillsFight0.log) |59.95|48.79|47.43|20.125|21.135|859|36.45|99.45|16.010|724.41|1162.47|
| [Combat after](../../results/fifth/quillsFight1.log) |59.37|49.21|47.73|19.985|21.117|917|35.09|99.42|16.090|724.34|1162.47|

Both replays killed 12 pelicans and defeated the Warden. The revised combat run missed 58 more frame deadlines and averaged 0.58 FPS less. These are single runs. Neither demonstrates sustained 60 FPS.

## Material selection across triangle streams

The [mesh classifier](../../engine/skinning.goose) selects the existing secondary pipeline only for streams that can omit animal skin, scutes, fur and feathers. It checks every vertex at bind time. Static packets contain complete triangles. For animated meshes a 4,096-vertex page can end inside a triangle, so the next page checks its first tag against the previous page. A changed tag within a triangle falls back to the full pipeline. Foliage and lava explicitly replace the feather pigment. Ambiguous tag ranges and negative codes that could encode organic surfaces retain the full shader.

The [Goose shader generator](../../engine/light.goose) omits scale and vane evaluation for qualifying streams. There is no new graphics pipeline or per-frame CPU vertex scan. The existing coat-free vertex counter now counts the more restrictive subset. In the combat replay it went from 179,014,170 animated vertex submissions to 118,533,348. Both versions used the secondary pipeline for the static arena and ended with 658,959 vertices. [81 checks](../../results/fifth/class-tests.log) include partial triangles and mixed materials.

### Combat timing

Compare 7ee18e9 (0) with the revised selector (1). Both use the default material batching. Set GOOSE_REPLAY=1, GOOSE_FRAMES=1657, GOOSE_CAPTURE_LAST=1, GOOSE_GPU_WINDOWS=1, GOOSE_FIXED=1, GOOSE_WIDTH=3840 and GOOSE_QUALITY=3. Use GOOSE_RT=3 for Path X3 or 2 for Hybrid. These are native 4K runs on the RTX 4070 under Xvfb with ALSA null. The first pair ran the baseline first for Path X3 and last for Hybrid. The second pair reversed each order.

| Mode and build | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | CPU % | GPU % | GPU command ms | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Path X3 A0](../../results/fifth/leanCombat3-0.log) |58.95|48.65|46.79|20.245|21.785|962|36.67|99.24|16.174|772.13|1162.47|
| [Path X3 A1](../../results/fifth/leanCombat3-1.log) |60.57|49.60|48.78|19.855|20.560|769|37.40|99.36|15.780|761.44|1162.47|
| [Hybrid A0](../../results/fifth/leanCombat2-0.log) |143.16|110.93|105.89|8.715|9.503|0|80.06|98.64|6.415|768.14|1082.66|
| [Hybrid A1](../../results/fifth/leanCombat2-1.log) |143.04|107.55|103.96|9.095|9.633|0|79.26|98.84|6.388|751.61|1082.66|
| [Path X3 B0](../../results/fifth/leanReverse3-0.log) |60.40|50.07|49.01|19.695|20.419|791|37.89|99.46|15.896|724.28|1162.47|
| [Path X3 B1](../../results/fifth/leanReverse3-1.log) |61.24|50.80|48.66|19.335|20.691|725|37.87|99.56|15.676|724.26|1162.47|
| [Hybrid B0](../../results/fifth/leanReverse2-0.log) |141.47|106.99|104.50|9.065|9.598|0|78.98|98.91|6.430|724.36|1082.66|
| [Hybrid B1](../../results/fifth/leanReverse2-1.log) |143.57|110.74|105.48|8.805|9.705|0|78.13|98.77|6.408|723.05|1082.66|

Path X3 saved 0.299 and 0.207 ms in the HDR and ray stage. The second pair had a slightly worse maximum and 0.1% low. Both updated runs missed more than 700 deadlines. Hybrid FPS changes were inconsistent across pairs. All eight replays ended with 12 kills, zero Warden HP and 45 player HP.

[Capture hashes](../../results/fifth/class-images.log) cover shots 3, 9, 18, 26, 34, 41, 46, 48 and 51 at width 1920 with GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_QUALITY=3, GOOSE_SKY_MS=11900, GOOSE_BATH_TICK=106 and GOOSE_PASS=10. All 18 pairs matched. The Hybrid 4K replay endpoints also matched. Both Path X3 endpoint pairs differed at the same two bytes by one channel step each. The log gives offsets and octal values. This checks selected samples only.

## Volumetric flame transport

The [volume shader](../../engine/volume.goose) advects two independently sampled turbulence bands through each sheared volume. Goose generates a repeating 64³ R8 noise lattice once per graphics initialization and uploads it before the first render. The GPU interpolates it in three dimensions. Neither flame images nor animation frames are stored. Density and temperature are procedural. The shader integrates emission with successive differences in transmittance and retains the original sample count. This is a local model without a fluid pressure solve.

Each of the 29 [skeletal attachments](../../arena/bird_pose.goose) filters its velocity relative to air. Horizontal displacement affects both proxy bounds and the integration coordinates. Vertical motion alters plume height. Smoke inherits the source phase and bend. Clock discontinuities and teleports clear velocity. The CPU-only fallback still uses the original explicit wind inputs. [82 tests](../../results/fifth/pyro-tests.log) cover wind, resets and clipped hulls.

[Wing crop](../../screenshots/fifth/fire-wing.png) compares 324e3d8 with the new volume pass. Use GOOSE_SHOT=3, GOOSE_PASS=10, GOOSE_WIDTH=1920, GOOSE_RT=3, GOOSE_FIXED=1, GOOSE_FRAMES=120 and GOOSE_QUALITY=3. Crop 530 × 480 at (50, 0). [Sequence](../../screenshots/fifth/fire-motion.png) uses shot 15, film 3, default pass and GOOSE_CUE values 1700, 1750, 1800 and 1850 ms. [Occlusion hashes](../../results/fifth/pyro-wall.log) use the [wall check](CIRCUS.md) for Raster and Path X3.

Use the same 1,657-frame combat protocol as the preceding section in Path X3. The effects column is the GPU window for samples 661–720 during the boss entrance. It includes the full effects subpass. Measurements are in milliseconds unless marked otherwise.

| Variant | FPS | 1% low | 0.1% low | P99 | Worst | Misses | Effects | GPU command | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Initial control](../../results/fifth/pyroCost0.log) |59.61|49.30|47.90|19.925|20.890|918|1.737|15.970|35.93|99.21|771.56|1162.47|
| [Arithmetic noise prototype](../../results/fifth/pyroCost1.log) |57.26|43.61|41.73|22.345|24.159|1023|5.221|16.653|35.45|99.18|772.64|1162.47|
| [Dependent texture reads](../../results/fifth/pyroTry.log) |59.27|47.79|46.22|20.345|21.640|914|2.745|16.068|34.86|99.58|724.61|1162.72|
| [Independent reads](../../results/fifth/pyroOver1.log) |60.12|49.21|48.34|19.995|20.737|852|2.747|15.901|36.43|99.45|752.70|1162.72|
| [Repeated control](../../results/fifth/pyroOver0.log) |60.01|49.39|48.07|19.925|20.866|846|1.581|15.872|37.43|99.54|723.00|1162.47|

The final pair ran the revision first. Mean GPU command time increased by 0.029 ms, with a much larger 1.166 ms effects increase during the entrance window. The two texture variants had similar costs there. These runs do not establish a sustained 60 FPS.

## Flame-driven local light

The [light estimator](../../engine/volume.goose) weights active flame centers by radius, height and phase-dependent emission. Smoke contributes no emitted power. In gameplay the Warden uses this group to move and modulate the existing local emitter. The forward offset keeps the point clear of the chest. Lightning retains priority. The [secondary light calculation](../../engine/paths.goose) now includes the emitter's power, which also affects other local lights and probe updates. Secondary surfaces can receive this light. Rays still cannot intersect the actual flame volume. One emitter approximates the whole group.

[Final comparison](../../screenshots/fifth/fire-lit.png) uses the same wing crop as above. [Capture hashes](../../results/fifth/heat-images.log) include shot 3 in modes 0–4 before and after the lighting change, the wall controls and six cinematic cues. The wall-only and fully occluded images matched within each tested mode. [83 checks](../../results/fifth/heat-tests.log) include the centroid and smoke exclusion. During a separate Path X3 shot 51 launch the driver [reported device loss](../../results/fifth/heatWorld-3-51.log). The [isolated Xvfb repeat](../../results/fifth/heatBank-3-51.log) completed. The cause remains unknown.

The [final combat run](../../results/fifth/heatFight.log) used the same native 4K Ultra Path X3 protocol. It measured 60.36 FPS with 49.12 and 46.39 FPS lows, P99 19.825 ms, worst 21.642 ms and 853 missed deadlines. GPU commands averaged 15.840 ms. The effects interval in samples 661–720 averaged 2.553 ms. CPU was 36.59%, GPU 99.44%, peak RSS 724.25 MiB and graphics memory 1162.72 MiB. The replay ended with 12 kills, zero Warden HP and 45 player HP. This is a single run and the small mean FPS difference from the repeated control is inconclusive.

## Hot-air refraction

The [fire integrator](../../engine/volume.goose) accumulates a temperature-weighted gas column during the existing march up to opaque depth. The normalized path length is converted to world units. The [volume subpass](../../engine/vulkan.goose) composites a full-resolution R16F attachment with attenuation from overlapping volumes. It adds 16,588,800 bytes of image payload at 3840 × 2160 before alignment. The [post pass](../../engine/post.goose) uses its central gradient to displace visible color and indirect lighting together. It limits displacement to 0.15% of frame height and attenuates offsets at depth discontinuities. The existing lava distortion keeps its own surface tag. Set GOOSE_HEAT=0 to omit the gas attachment and displacement.

This is a screen-space approximation of refraction through hot air. It can displace the composited flame itself and cannot recover off-screen or hidden surfaces. It does not model a temperature field outside the fire and smoke volumes.

- [Warden and distortion pass](../../screenshots/fifth/heat-pass.png) uses GOOSE_SHOT=3, GOOSE_WIDTH=1920, GOOSE_RT=3 and GOOSE_PASS=0 or 5. Pass 5 shows the absolute change from displacement, including lava, multiplied by two.
- [Stripe comparison](../../screenshots/fifth/heat-strip.png) uses GOOSE_SHOT=2, GOOSE_VOLUME_CHECK=5, GOOSE_WIDTH=1280, GOOSE_RT=3, default pass and GOOSE_HEAT=0 then 1. The crop at (665, 210) is 119 × 120 enlarged fourfold with nearest sampling.
- For both tests set GOOSE_FRAMES=120, GOOSE_FIXED=1 and GOOSE_QUALITY=3. Repeat the stripe test with GOOSE_VOLUME_CHECK=6 for smoke and modes 0–4. In the [comparison log](../../results/fifth/heatFinal-check.log) the two numbers after each mode and stage are differing foreground RGB bytes and differing full BMP bytes. The entire 52 × 720 strip at (614, 0) matched in all ten pairs. Four HUD and weapon regions matched on shot 3. Raster and Path X3 also matched between stages 1 and 2 at both heat settings. Stage 2 now places the nearest possible volume point at 2.10 m behind the 2.06 m wall. Previously the nominally hidden volume extended to 2.00 m. [83 regression checks passed](../../results/fifth/heatFinal-tests.log).

Use the preceding native 4K Ultra Path X3 replay protocol with GOOSE_GPU_WINDOWS=1 on the RTX 4070. The enabled run came first. Both ended with 12 kills, zero Warden HP, 45 player HP and 658,959 vertices.

| Gas displacement | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Off](../../results/fifth/airCombat-3-0.log) |59.94|48.93|47.75|20.125|20.945|851|1.420|15.977|34.40|99.28|753.24|1162.72|
| [On](../../results/fifth/airCombat-3-1.log) |59.11|48.81|47.52|20.235|21.151|926|1.561|16.089|35.36|99.25|753.18|1178.66|

Post time increased by 0.141 ms and reported graphics memory by 15.94 MiB. The effects interval for samples 661–720 rose from 2.704 to 2.838 ms. This single pair falls short of sustained 60 FPS.

## Exact zero-throughput termination

The [path generator](../../engine/paths.goose) checks the maximum of the three nonnegative reflectance channels at a committed hit after material decoding. A zero multiplier skips the local emitter occlusion query and any continuation below that hit. The hit still returns its emission and participates in medium attenuation, scattering and stage lighting. A hot surface with nonzero reflectance still bounces light. The test uses no positive cutoff. It applies to Path X3 and the RT Probes update kernel. GOOSE_ZERO_PATHS=0 restores unconditional continuation.

The RTX 4070 runs use 3840 × 2160 Ultra, GOOSE_RT=3, GOOSE_FIXED=1, GOOSE_CAPTURE_LAST=1 and ALSA null under Xvfb. The combat replay uses GOOSE_GPU_WINDOWS=1, GOOSE_REPLAY=1 and 1657 measured frames. The films use seven threads, GOOSE_RECORD for PCM capture, GOOSE_FILM=1 with 2491 measured frames or GOOSE_FILM=2 with 751. The enabled run came first for combat and the intro, second for the return.

| Sequence | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat off](../../results/fifth/zeroFight-3-0.log) |59.43|48.45|46.44|20.225|21.634|899|12.814|36.91|99.33|723.86|1178.66|
| [Combat on](../../results/fifth/zeroFight-3-1.log) |59.67|49.43|46.82|19.845|21.431|897|12.760|36.83|99.50|723.22|1178.66|
| [Return off](../../results/fifth/zeroReturn0-2.log) |100.09|65.00|64.40|15.245|15.527|0|6.522|61.14|98.34|768.07|1178.66|
| [Return on](../../results/fifth/zeroReturn1-2.log) |100.95|65.93|64.59|14.735|15.480|0|6.436|62.01|98.75|767.94|1178.66|
| [Intro off](../../results/fifth/zeroIntro0-1.log) |84.68|65.13|63.06|15.115|15.965|0|8.293|50.18|98.89|728.34|1178.66|
| [Intro on](../../results/fifth/zeroIntro1-1.log) |84.80|64.85|63.13|15.145|15.919|0|8.245|50.70|98.67|728.14|1178.66|
| [Blizzard off](../../results/fifth/zeroSnow0-32-3.log) |40.44|30.25|27.19|31.505|36.774|419|16.186|48.46|99.58|992.11|1570.47|
| [Blizzard on](../../results/fifth/zeroSnow1-32-3.log) |41.37|31.99|31.48|30.875|31.761|419|16.147|46.76|99.18|993.31|1570.47|

The 32-hare [blizzard](FOREST.md) used the 420-frame protocol with GOOSE_GPU_WINDOWS=1 and the control first. The HDR and ray stage decreased by 0.039 to 0.086 ms across these single pairs. This is too little to claim a reliable speedup. Combat still missed 897 deadlines. Both combat runs finished with 12 kills, zero Warden HP and 45 player HP.

[83 checks passed](../../results/fifth/zero-tests.log). [Image and audio comparisons](../../results/fifth/zero-images.log) include the previous build (efefa54) and default variant at width 1920, fixed step, quality 3 and 120 frames. For shot 15 use modes 3 and 4, film 1 at 2700, 9500 and 14300 ms and film 2 at 8000 ms. For shots 3, 18, 34 and 51 use mode 3, pass 10, sky 11900 ms and bath tick 106. All 12 pairs matched. The paired 4K combat, return and forest endpoints and both film PCM files also matched. Four bytes in the last intro frame differed by one step each. The log lists their positions and octal values. The cause of these small differences was not isolated.

## Ray queries for reflected flames

The [Vulkan scene](../../engine/acceleration.goose) submits a separate procedural BLAS for up to 256 burning plumes. Each 64-byte entry contains a world-space bounding box and the camera volume's shape and phase. A sheared sphere has axis support equal to the norm of the corresponding transform row. The bounds include 0.2 mm of padding. The upload runs after the preceding frame fence. Mask 1 selects solids for the existing rays. Mask 2 selects the flame bounds.

The first [surface reflection](../../engine/paths.goose) on metallic or wet receivers and the first above-water [liquid reflection](../../engine/fluids.goose) reuse the nearest committed solid distance or the 88 m ray limit on a miss. The [volume integrator](../../engine/volume.goose) clips each candidate against the actual ellipsoid and evaluates the same moving three-dimensional field, sample count and temperature response as the camera. Optical depth attenuates the background and water continuation. Overlapping flames use an optical-depth weighted mixture because candidate traversal order is unspecified. This approximates their ordering. The extra query excludes separate smoke volumes, transmission through the surface and later bounces. Raster, RT Shadows and RT Probes retain their previous reflection paths.

### Reproduction

Set GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_PASS=10 and GOOSE_QUALITY=3. Compare GOOSE_FIRE_RAYS=0 on the left with 1 on the right. The default is enabled for Hybrid and Path X3.

- [Metal](../../screenshots/fifth/fire-metal.png) uses GOOSE_WIDTH=1280, GOOSE_SHOT=2 and GOOSE_RT=3. GOOSE_VOLUME_CHECK=7 puts a flame behind the eye. Stage 8 adds an opaque blocker behind the eye. Both blocked pairs matched byte for byte in modes 2 and 3.
- [Moving water](../../screenshots/fifth/fire-pool.png) uses GOOSE_WIDTH=1920, GOOSE_SHOT=23, GOOSE_RT=3 and GOOSE_VOLUME_CHECK=9. This places a diagnostic flame on the pool deck. The two rows use GOOSE_BATH_TICK=0 and 120. Additional captures use 48 and 186. The 1280-wide controls use tick 106 and modes 2 and 3.

[Image hashes and byte counts](../../results/fifth/gasTight-images.log) and [84 checks](../../results/fifth/gasTight-tests.log) cover these captures and a slanted plume packed into the final buffer slot.

### Reflection cost

Use GOOSE_REPLAY=1, GOOSE_FRAMES=1657, GOOSE_GPU_WINDOWS=1, GOOSE_CAPTURE_LAST=1, GOOSE_WIDTH=3840, GOOSE_FIXED=1 and GOOSE_QUALITY=3 on RTX 4070 with Xvfb and ALSA null. Set GOOSE_RT=2 or 3. Run the enabled variant first for Hybrid and last for Path X3. The enabled Path X3 measurement was repeated separately after an interrupted display session.

| Mode and flame rays | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Hybrid off](../../results/fifth/tightRT-2-0.log) |135.80|96.94|90.20|9.775|11.206|0|4.075|77.14|98.91|762.39|1098.85|
| [Hybrid on](../../results/fifth/tightRT-2-1.log) |119.42|75.66|72.16|12.775|13.887|0|5.037|69.39|99.00|759.81|1098.91|
| [Path X3 off](../../results/fifth/tightRT-3-0.log) |59.61|48.14|46.87|20.315|21.337|863|12.771|36.08|99.33|724.57|1178.66|
| [Path X3 on](../../results/fifth/tightRT-3-1.log) |55.55|44.33|43.25|22.125|23.136|1189|13.671|34.86|99.13|725.67|1178.72|

The HDR and ray stage rose by 0.962 ms in Hybrid and 0.900 ms in Path X3. During the boss entrance (samples 661–720) the static geometry window in Path X3 increased from 7.351 to 10.011 ms. These are single runs. The new effect misses the Path X3 frame target.

All four replays ended with 12 kills, zero boss HP and 45 player HP. Path X3 also matched all three 1280-wide reflection cases with GOOSE_HIT_CACHE=0. Raster, RT Shadows and RT Probes matched 4190280 on shot 3 at 1920 width, tick 106, sky 11900 ms and pass 10. These checks cover selected viewpoints only.

## Stable flame membership

The preceding reflection implementation intended to exclude smoke. It captured the fire count before adding smoke but packed that many records from the camera-sorted array afterwards. Smoke could displace an unrelated flame depending on the camera angle. The [producer](../../arena/goose.goose) now packs the reflection records before appending or sorting smoke. Camera compositing still uses all volumes. The [ray integrator](../../engine/volume.goose) specializes the flame-only path and takes the active count from the third component of push row seven. The fixed record array now holds exactly 256 entries.

[85 checks](../../results/fifth/stableGas-tests.log) include reversing the camera with two separated flames, interleaved smoke and an empty next frame. The [Warden comparison](../../screenshots/fifth/stable-flames.png) shows 42b727a on the left. Use the preceding 1920-wide compatibility protocol for shots 3, 18, 34, 48 and 51 in Path X3. Only shot 3 changed. [Hashes and byte differences](../../results/fifth/stableGas-images.log) also cover the preceding 1280-wide controls. The blocked metal images matched exactly. The other four controls differed from their respective original captures in 4–8 channel values by one step each.

Use the same 1657-frame native 4K Ultra replay as above with reflection queries enabled throughout. Both baseline runs preceded the final revision. All four ended with 658,959 vertices, 12 kills, zero boss HP and 45 player HP.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Path X3 before](../../results/fifth/isolatedFight-3-0.log) |56.02|42.71|41.53|23.035|24.089|1131|13.635|35.30|99.06|778.32|1178.72|
| [Path X3 after](../../results/fifth/stableFight-3-1.log) |57.33|46.50|45.21|21.035|22.298|1123|13.286|36.14|99.19|772.93|1178.72|
| [Hybrid before](../../results/fifth/isolatedFight-2-0.log) |117.87|75.91|73.75|12.825|13.574|0|5.057|66.05|98.92|760.16|1098.91|
| [Hybrid after](../../results/fifth/stableFight-2-1.log) |121.83|81.53|77.22|11.825|13.130|0|4.806|70.04|98.94|754.67|1098.91|

These are single comparisons with a corrected set of emitting volumes. The static window at samples 661–720 dropped from 9.959 to 8.763 ms in Path X3 and from 4.743 to 3.695 ms in Hybrid. Path X3 still missed 1,123 deadlines.

Discarded prototypes used the old membership rule. Isolating the procedural TLAS and staging records in device-local memory measured [56.75 FPS in Path X3](../../results/fifth/isolatedFight-3-1.log) and [118.23 in Hybrid](../../results/fifth/isolatedFight-2-1.log). A non-unrolled inner march measured [55.45](../../results/fifth/compactFight-3-1.log) and [119.52](../../results/fifth/compactFight-2-1.log) respectively. A [diagnostic Hybrid build](../../results/fifth/geometryCost.log) replaced the reflected integral with chord length in all four channels. HDR and ray time decreased from 5.059 to 4.490 ms. This diagnostic changed the output and shader workload and does not measure isolated intersection time.

## Moving sources and cooling embers

The [ember solver](../../engine/embers.goose) stores launch conditions in fixed Goose records. It evaluates gravity and linear drag toward a local updraft, with a rational approximation of exponential decay. Each ember samples air velocity once on release. The [Warden](../../arena/goose.goose) reuses 284 slots and passes skeletal source velocity to new sparks on the wing and crest. A tapered emissive tetrahedron follows the instantaneous velocity and cools over its lifetime. Released particles remain in world space. There is no collision solver for embers. The [entrance ring](../../arena/pelican.goose) derives its flame bend from angular and radial motion. The initial ring sparks sample the resulting air flow.

[Comparison](../../screenshots/fifth/ember-motion.png) shows 1b936ab on the left. Set GOOSE_BATCH=1, GOOSE_CAPTURE_LAST=1, GOOSE_REPLAY=1, GOOSE_FIXED=1, GOOSE_QUALITY=3, GOOSE_RT=3 and GOOSE_WIDTH=1920. Use GOOSE_FRAMES=665 and 1050. Both [revised frames](../../results/fifth/ember-images.log) matched before and after the submission order change. [86 checks](../../results/fifth/ember-tests.log) include initial velocity, cooling, gravity and split trajectory agreement on an 8192 KiB stack.

Use the 1657-frame native 4K Path X3 replay protocol with GOOSE_GPU_WINDOWS=1 above. The first implementation marked the particle range volatile before later skin jobs. Moving it to the end of the gameplay world stream restored the previous full-build count. All three runs killed 12 pelicans, defeated the boss and ended at 45 player HP.

| Version | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Full builds | GPU preparation ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/emberBase.log) |57.83|46.69|45.53|21.095|22.121|1070|519|1.047|39.46|99.13|777.34|1178.72|
| [Inline prototype](../../results/fifth/emberInitial.log) |56.38|43.11|42.00|22.705|23.845|1123|1243|1.359|36.75|99.10|778.65|1178.72|
| [Trailing particles](../../results/fifth/emberSorted.log) |56.66|44.50|43.41|21.945|23.039|1098|519|1.119|37.07|99.13|725.89|1178.72|

The effects window at samples 661–720 grew from 2.468 to 2.898 ms versus the original. These are single runs with different source geometry.

## Sheared volume proxies

The [camera pass](../../engine/volume.goose) now bounds a tilted flame or smoke volume with a sheared prism. An inverse shear puts the eye in the local frame for entry face selection. The original clipped box remains active when the eye is within the near-plane margin or the lateral offset is small. This changes where the rasterizer interpolates ray entry positions. The field, integration sample count, depth limit and procedural reflection bounds are unchanged.

[87 checks](../../results/fifth/emberHull-tests.log) include 432 oblique rays through the interior from 48 eye positions, each with a single entry. [RGB PSNR](../../results/fifth/emberHull-images.log) compares the preceding 1920-wide replay frames at 665 and 1050 measured intervals and the final 4K frame using Netpbm pnmpsnr -rgb. Each block ends with the differing BMP byte count. The minimum channel PSNR was 72.01 dB across these three views. These are sampled comparisons and the images differ at the pixel level.

The [4K Path X3 replay](../../results/fifth/emberHull.log) averaged 57.01 FPS with 45.38 and 43.70 FPS lows, P99 21.595 ms and worst 23.293 ms. CPU reached 36.67%, GPU 99.05%, peak RSS 726.14 MiB and VRAM 1178.72 MiB. The effects interval in samples 661–720 dropped from [2.898 ms](../../results/fifth/emberSorted.log) to 2.668 ms. Mean GPU command time fell from 16.830 to 16.770 ms. Worst host time increased from 23.039 to 23.293 ms. The run missed 1,077 deadlines and does not establish a sustained speedup.

## Reusing stationary poses in rotating frame slots

The [skinning scheduler](../../engine/skinning.goose) compares all float32 inputs of the first 28 jobs with at most eight bones each. The model ID, palette size and physical output offset must match. A palette change invalidates both stored offsets. Slots are published only by dispatch, so a failed acquire cannot authorize a reuse. Terrain, vegetation, deformed interiors and other externally driven jobs bypass this path. All geometry remains available to visibility, shadows and ray queries.

The [hit record pass](../../engine/hit_cache.goose) skips the largest contiguous unchanged interval of at least 12,000 vertices covered by the world range in both submissions. Rebuilding the acceleration structures still uses the original primitive order. GOOSE_REUSE_SKIN=0 disables both skips.

An earlier approach split repeated rigs into a separate BLAS. The [first prototype](../../results/fifth/poseTrial-3-1.log) rebuilt the group 595 times. A [refit prototype](../../results/fifth/poseStep-3-1.log) reduced full group builds to 50 but averaged 55.97 FPS against [56.71 with the group disabled](../../results/fifth/poseStep-3-0.log). Neither prototype is enabled or required for reproduction.

The [89 checks](../../results/fifth/poseFinal-tests.log) ran on an 8192 KiB stack with GOOSE_HYDRO_STEPS=2404. The headless hydrology test uses the idle fixed vertex staging array for its reference samples. This avoids a stack overflow observed with additional pose storage. The [profiler](../../engine/metrics.goose) now keeps the 164 largest full-precision intervals needed for 1% and 0.1% lows over at most 16,384 samples. Longer runs retain the existing histogram path.

### Native 4K Ultra Path X3

Use the preceding RTX 4070 replay protocol with GOOSE_REUSE_SKIN=0 then 1. For the gate route replace GOOSE_REPLAY=1 with GOOSE_JOURNEY=1 and set GOOSE_FRAMES=450. Reuse counts include warmup. Timing excludes it.

| Route | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU preparation ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Gate off](../../results/fifth/slotWalk-3-0.log) |69.64|51.74|51.19|19.185|19.534|46|1.402|115.57|99|727.97|1178.72|
| [Gate on](../../results/fifth/slotWalk-3-1.log) |69.64|46.93|46.30|20.975|21.594|48|1.326|116.68|99|728.37|1178.72|
| [Combat off](../../results/fifth/slotFight-3-0.log) |57.73|45.50|43.96|21.325|23.100|1063|1.141|37.46|99|725.17|1178.72|
| [Combat on](../../results/fifth/slotFight-3-1.log) |58.15|45.54|44.25|21.495|22.608|968|1.109|37.44|99.23|725.51|1178.72|

The combat replay reused 258,243,660 vertex results and 74,660,580 triangle records across submissions. The gate route reused 114,759,804 and 20,512,988 respectively. Preparation time decreased in both pairs, but P99 increased in both. The runs do not establish an overall speedup. [Endpoint hashes](../../results/fifth/slot-images.log) matched for both 4K pairs. The 1920-wide single-buffer snapshots at 665 and 1050 intervals also matched the preceding sheared-proxy build using the ember protocol.

## Material boundaries in secondary lighting

The [path shader](../../engine/paths.goose) exposes its receiver decision to the [material pass](../../engine/light.goose). Pixels without a reconstructable contribution use a sentinel of −16 in the existing guide channel. This includes glass whose transmission is already composed in the direct pass. The [filter](../../engine/reconstruct.goose) skips these centers and excludes invalid neighboring guides from both the weighted sum and normalization. Projected unit normals stay above −1.12. The threshold of −1.25 also accepts the existing positive pool and coverage tags. Valid receivers keep the 20 Path X3 or eight Hybrid taps. The filter still uses bilinear samples, so this test does not guarantee exact subpixel separation at every edge.

### Receiver regression

The [test scene](../../tests/floor.goose) places a black emission-only strip between two metallic receivers on one plane. Use GOOSE_SHOT=2, GOOSE_VOLUME_CHECK=10, GOOSE_PASS=19, GOOSE_WIDTH=1280, GOOSE_FRAMES=120, GOOSE_FIXED=1 and GOOSE_QUALITY=3. Set GOOSE_RT=2 or 3. GOOSE_RECEIVER_FILTER=0 restores the previous behavior. The default is 1.

| Mode | Nonblack pixels on the 160 × 720 panel before | After | Black pixels on the two 12 × 720 metal strips after |
|---|---:|---:|---:|
| Hybrid | [4720](../../results/fifth/stripGPU-2-0-10.log) | [0](../../results/fifth/stripGPU-2-1-10.log) | 0 |
| Path X3 | [5230](../../results/fifth/stripGPU-3-0-10.log) | [0](../../results/fifth/stripGPU-3-1-10.log) | 0 |

[Diagnostic crop](../../screenshots/fifth/receiver-edge.png) shows the Path X3 boundary before and after at (546, 250), size 32 × 48, enlarged eightfold with a common 16× brightness gain. [Region histograms](../../results/fifth/receiver-regions.log) use the original 8-bit captures. The built-in check fails on any nonzero center pixel with filtering enabled or a dark control pixel in either configuration.

Pass 19 displays filtered secondary RGB. Pass 20 displays its input directly without exposure or heat distortion. [Image hashes](../../results/fifth/receiver-images.log) matched on all eight pass 20 pairs (edgeInput) at width 1920, fixed step, 120 frames, quality 3, sky 11900 ms, bath tick 106, shots 3, 18, 34 and 51 in Hybrid and Path X3. Comparison is limited to the captured 8-bit output. The older pass 13 (rawGuide) differed at 1,025 bytes underwater in Path X3 because the liquid pass still reaches post reconstruction there. [89 CPU checks passed](../../results/fifth/receiver-tests.log).

### Combat cost

The 1,657-frame RTX 4070 native 4K Ultra replay used the preceding protocol with GOOSE_GPU_WINDOWS=1. The filter was tested first in Hybrid and second in Path X3. All four runs ended with 12 kills, zero boss HP and 45 player HP.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Hybrid off](../../results/fifth/edgeCost-2-0.log) |124.33|77.73|74.28|12.565|13.637|0|0.834|72.55|98.88|750.33|1098.91|
| [Hybrid on](../../results/fifth/edgeCost-2-1.log) |121.65|75.56|69.07|12.595|14.528|0|0.832|69.71|98.86|758.64|1098.91|
| [Path X3 off](../../results/fifth/edgeCost-3-0.log) |56.78|44.97|43.93|21.715|22.791|1085|1.542|36.74|99.09|750.51|1178.72|
| [Path X3 on](../../results/fifth/edgeCost-3-1.log) |56.64|44.78|42.96|21.725|23.282|1100|1.545|36.99|99.14|770.81|1178.72|

Post time changed by at most 0.003 ms in these pairs. The demonstrated benefit is edge isolation. Neither mode showed higher mean throughput.

## Turned first-person weapon parts

The [mesh generator](../../engine/mesh.goose) uses at least 32 sectors for first-person sleeves authored with 12 or more sectors. It stores unwrapped azimuth with roll and the longitudinal taper separately from texture coordinates. The [fragment shader](../../engine/light.goose) reconstructs the radial normal in camera space, applies the inverse transpose of the local Z shear and rotates it into world space. Texture coordinates measure axial distance and arc length at the mean radius. The cut runs along the underside. Flat ends retain hard edges. A ring of zero radius generates one triangle per sector. The octagonal plasma receiver retains its flats.

The [weapons](../../arena/guns.goose) use stepped collars, chamfered rail teeth, hex sockets and a recessed launcher eyepiece. Rack models retain their original mesh budget. The first-person mesh remains outside the world ray-query range. The optic is an illuminated insert without magnification.

[Five weapon comparisons](../../screenshots/fifth/weapon-machining.png) and [launcher color and shotgun normals](../../screenshots/fifth/weapon-normals.png) show 70e4bc1 on the left. Set GOOSE_SHOT=2, GOOSE_WIDTH=1920, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_QUALITY=3, GOOSE_RT=3 and GOOSE_WEAPON=1 through 5. Use GOOSE_PASS=0 for color and 9 for normals. The overview uses a 990 × 500 crop at (930, 580) resized to width 462. The second comparison uses 442 × 346 at (942, 606). [Hashes](../../results/fifth/gun-images.log) include the 194 × 182 launcher normal crop at (1020, 610) in modes 0–4. All five PPM crops matched. [90 checks](../../results/fifth/gunFinal-tests.log) include rolled normal orthogonality, sector continuity, UV span and cap area.

The native 4K Ultra Path X3 replay used the 1657-frame protocol with GOOSE_GPU_WINDOWS=1 on RTX 4070, baseline first.

| Build | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/gunCost-3-0.log) |56.49|45.38|43.67|21.675|22.969|1096|13.396|37.46|99.16|777.30|1178.72|
| [After](../../results/fifth/gunCost-3-1.log) |56.20|44.38|43.23|22.165|23.165|1173|13.440|37.40|99.27|756.72|1178.72|

Both runs ended with 12 kills, zero boss HP and 45 player HP. The revision missed 77 more deadlines in this single comparison. Neither build sustained 60 FPS.

## Secondary transport scheduling

The [surface shader generator](../../engine/light.goose) now emits secondary transport after material evaluation and before the direct BRDF and local visibility query. The [shadow map handles](../../engine/shadows.goose) are loaded before the first consumer, including projector hits in reflections. This reduces the set of direct-light values live across nested queries in the generated program. Actual register occupancy was not measured. The sample counts, secondary directions, traversal limits and resolution are unchanged.

Use GOOSE_EARLY_PATH=0 for the previous ordering and 1 for the default in Hybrid and Path X3. The same binary was used throughout. The RTX 4070 runs used native 3840 × 2160, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_GPU_WINDOWS=1, GOOSE_CAPTURE_LAST=1, ALSA null and Xvfb. Combat used GOOSE_REPLAY=1 with GOOSE_FRAMES=1657. For the circus remove the replay override and use GOOSE_RING=1, GOOSE_LIGHTS=256, GOOSE_FRAMES=240 and GOOSE_RT=3. Hybrid and the circus ran the control first. Path X3 combat ran the revision first in A and the control first in B.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Hybrid off](../../results/fifth/earlyTrace-2-0.log) |120.22|75.83|72.33|12.895|14.135|0|4.880|71.63|98.92|761.00|1098.91|
| [Hybrid on](../../results/fifth/earlyTrace-2-1.log) |127.53|82.80|79.16|11.785|12.698|0|4.655|72.89|98.60|760.20|1098.91|
| [Circus off](../../results/fifth/earlyRing0.log) |43.29|39.53|39.32|25.175|25.428|239|18.167|44.80|99.14|725.03|1178.72|
| [Circus on](../../results/fifth/earlyRing1.log) |43.82|39.42|38.84|25.155|25.746|239|18.018|45.49|99.33|724.72|1178.72|
| [Path X3 A off](../../results/fifth/earlyTrace-3-0.log) |57.06|44.38|42.90|21.785|23.366|1066|13.330|36.96|99.13|725.27|1178.72|
| [Path X3 A on](../../results/fifth/earlyTrace-3-1.log) |57.92|45.83|44.26|21.385|22.619|1004|13.017|36.34|99.13|770.23|1178.72|
| [Path X3 B off](../../results/fifth/traceRepeat-3-0.log) |56.71|45.44|44.34|21.515|22.615|1123|13.331|36.37|99.13|725.58|1178.72|
| [Path X3 B on](../../results/fifth/traceRepeat-3-1.log) |59.19|46.84|45.34|20.835|22.089|931|12.887|37.48|99.24|724.36|1178.72|

HDR and ray time decreased by 0.313 and 0.444 ms in the two Path X3 combat pairs. At the boss entrance (samples 661–720) mean GPU command time fell from 19.971 to 19.445 ms and from 19.723 to 19.068 ms. At samples 961–1020 it fell from 18.916 to 18.128 ms and from 18.837 to 18.242 ms. Both revised entrance windows still missed all 60 GPU deadlines. The circus run had slightly worse lows and a longer worst frame. The observed FPS differences include changes outside the measured HDR interval.

All six combat runs ended with 12 kills, zero Warden HP, 45 player HP and 661,539 vertices. [Image hashes](../../results/fifth/early-images.log) matched within all four 4K endpoint pairs and nine Path X3 comparisons against fb5137e. For the latter use width 1920, fixed step, 120 frames, quality 3, sky 11900 ms, bath tick 106, pass 10 and shots 3, 9, 18, 26, 34, 41, 46, 48 and 51. These checks cover selected viewpoints. [90 regression checks passed](../../results/fifth/early-tests.log).

## Thin glass in local shadows

The [lamp visibility query](../../engine/paths.goose) now carries three transmission channels. Triangle candidates tagged as glass multiply the running transmission by their tint and the Schlick transmission for an air-to-glass index ratio of 1 to 1.48. The first accepted opaque triangle terminates traversal. The [triangle geometry flags](../../engine/acceleration.goose) suppress duplicate candidate processing. Closest-hit rays retain their previous opacity flags. The material-aware query uses solid instance mask 1, which excludes procedural flames.

This is a straight finite segment with one interface per tagged triangle crossing. It does not bend the shadow segment, model solid glass thickness or track internal reflection. It affects the local lamp in hardware ray modes, including secondary light evaluation in Path X3 and probe updates. Directional shadow maps and raster-only lighting are unchanged. Set GOOSE_GLASS_SHADOWS=0 for the previous binary visibility.

[Diagnostic comparison](../../screenshots/fifth/glass-shadow.png) shows the former and current response from left to right. The upper row is direct visibility and the lower row is the lit receiver. The frame and panes are behind the camera. Use GOOSE_SHOT=2, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_VOLUME_CHECK=16 and GOOSE_RT=3 with passes 12 and 10. The [prism gate](../../screenshots/fifth/prism-light.png) uses shot 44, width 1920, sky 11900 ms, bath tick 106 and pass 10.

For the [GPU checks](../../results/fifth/thin-light.log) use pass 12 with the diagnostic settings above and GOOSE_RT=1 through 4. The built-in check allows one 8-bit channel step at the center. All 20 cases passed. Path X3 stages 11–16 also matched byte for byte with GOOSE_HIT_CACHE=0. [90 regression checks passed](../../results/fifth/thinLight-tests.log).

| GOOSE_VOLUME_CHECK | Segment | Center RGB |
|---|---|---|
| 11 | Clear | 255, 255, 255 |
| 12 | One pane | 118, 189, 228 |
| 13 | Two panes | 54, 140, 204 |
| 14 | Pane and blocker | 0, 0, 0 |
| 15 | One pane plus another beyond the lamp | 118, 189, 228 |

The 1657-frame native 4K Ultra Path X3 combat replay used the RTX 4070 protocol above. The enabled run came first. The discarded retry prototype queried opaque visibility first and restarted the segment on a glass hit. All three runs finished at 45 player health, 12 kills and zero boss HP.

| Version | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Binary](../../results/fifth/paneTrialCost-3-0.log) |58.07|46.73|45.06|21.025|22.567|977|12.997|37.55|99.13|772.18|1178.72|
| [Single traversal](../../results/fifth/paneTrialCost-3-1.log) |56.35|45.06|42.92|21.625|23.656|1176|13.613|36.47|99.13|760.09|1177.04|
| [Retry prototype](../../results/fifth/paneRetryCost-3-1.log) |55.95|45.47|43.54|21.615|23.425|1194|13.652|36.54|99.17|774.75|1177.04|

The single traversal added 0.616 ms in HDR and rays versus binary visibility. These single runs do not establish an advantage between the two transmission implementations. All missed the sustained frame target.

## Hardware occlusion for opaque dynamic ranges

The [skinning pass](../../engine/skinning.goose) checks bind meshes for possible glass at bake time, including the packed scale and coat tags. Each submitted glass-capable job extends a conservative interval in the current vertex slot. The [mesh writer](../../engine/mesh.goose) also marks direct glass vertices. The [acceleration builder](../../engine/acceleration.goose) sets the Vulkan force-opaque instance flag only for dynamic triangle ranges disjoint from this interval. Intervening opaque geometry can still take the slower path. The static scene retains material checks. Procedural fire records clear the instance flags when reusing the suffix slot.

The [visibility shader](../../engine/paths.goose) respects instance opacity, multiplies transmission for glass candidates and checks for a committed blocker after traversal. This covers opaque hits accepted by hardware without a candidate callback. New geometry producers that bypass both the mesh writer and skin queue must mark any potentially transmitting ranges. Set GOOSE_OPAQUE_RANGES=0 for the previous traversal. Keep GOOSE_GLASS_SHADOWS enabled.

The discarded 1024-triangle static partition classified 121,856 triangles as opaque and 3,962 as mixed. Combat HDR and rays took [13.637 ms with partitioning](../../results/fifth/opaqueFight-3-1.log) and [13.591 ms without](../../results/fifth/opaqueFight-3-0.log). [Seven of 13 color comparisons](../../results/fifth/page-errors.log) differed. The final implementation keeps the original static primitive layout.

Use native 4K Ultra Path X3 on RTX 4070, GOOSE_GPU_WINDOWS=1 and the preceding 1657-frame replay or the [420-frame 32-hare blizzard](FOREST.md). Run the control first for the forest and last for combat. These are single pairs under Xvfb with ALSA null.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Blizzard off](../../results/fifth/solidStorm0-32-3.log) |37.86|29.07|27.55|32.465|36.291|420|18.089|46.23|100|992.97|1568.85|
| [Blizzard on](../../results/fifth/solidStorm1-32-3.log) |38.86|30.91|28.65|31.065|34.891|419|17.855|46.35|100|1029.63|1569.35|
| [Combat off](../../results/fifth/solidCombat-3-0.log) |56.30|45.75|44.35|21.445|22.615|1152|13.575|37.51|99.18|724.65|1177.04|
| [Combat on](../../results/fifth/solidCombat-3-1.log) |56.69|45.69|43.49|21.285|23.068|1106|13.561|38.01|99.17|724.39|1177.35|

The forest submitted 815,198,145 triangle instances through the opaque route, compared with 1,181,440 in combat, including warmup. These are cumulative submissions, not ray counts. Combat lows and worst time regressed slightly. The small timing differences do not establish stable 60 FPS or a general speedup.

[91 checks passed](../../results/fifth/solidRange-tests.log) at the standard 8192 KiB stack limit. [Capture hashes](../../results/fifth/solidRange-images.log) matched within 48 pairs. These include the two 4K endpoints, 20 pane tests from the previous section, 13 color frames and 13 visibility maps. For the latter views set width 1920, quality 3, 120 fixed frames, sky 11900 ms and bath tick 106. Use shots 3 and 44 in modes 1–4, plus 18, 26, 34, 48 and 51 in mode 3. Pass 10 compares 1a43bdc with the revised build. Pass 12 compares the unpartitioned control from the static experiment with the revised build. These checks cover selected samples only.

## Parallel glass sheets

The [camera optics generator](../../engine/glass.goose) treats each visible pane as a parallel slab with refractive index 1.48. The existing glass scalar supplies thickness in metres. The exit ray is parallel to the incident ray with the lateral offset determined by Snell refraction inside the glass. The RGB tint represents bulk transmission at normal incidence. The shader raises it to the internal path length divided by thickness and sums incoherent internal reflections using the unpolarized Fresnel coefficients. Hybrid and Path X3 trace the front reflection and transmitted scene with the same per-ray interaction budget as ordinary materials.

The stack walk accepts up to eight sheets. Later panes attenuate and displace the transmitted branch. They do not spawn separate reflected images or model inter-pane reflections. The camera approximation does not support solid curved lenses, dispersion or nested media. The local lamp shadow model remains separate. Set GOOSE_PANE_OPTICS=0 for the former camera model.

The [indirect draw scheduler](../../engine/indirect.goose) coalesces consecutive packets by material requirements, preserving their order. The current complex has six runs across 1,966 packets. A run containing glass uses the full shader. More than 128 runs fall back to the full pipeline. A loop shares the transport shader body between rays. The [assembler](../../engine/shaders.goose) now reserves 73,728 words inside the checked Goose driver arena. A Path X3 variant without hit caching reached 64,161 words before packing, above the old 64,000-word limit.

[Portal and conservatory comparisons](../../screenshots/fifth/slab-scenes.png) use f97274a on the left. Set GOOSE_WIDTH=1920, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_QUALITY=3, GOOSE_RT=3, GOOSE_PASS=10, GOOSE_SKY_MS=11900 and GOOSE_BATH_TICK=106. The rows use shots 44, 32 and 26. The [capture log](../../results/fifth/slab-images.log) also covers shot 3 and the Hybrid controls. An intermediate Path X3 run hit the generator limit and left stale files. All reported final views were recaptured with successful exit, completed logs and file modification time checks.

### Optical controls

Use GOOSE_SHOT=2, GOOSE_PASS=13, GOOSE_WIDTH=1280, GOOSE_FIXED=1, GOOSE_FRAMES=120 and GOOSE_QUALITY=3. Repeat with GOOSE_RT=2 and 3 and GOOSE_HIT_CACHE=0 and 1. The [GPU test](../../tests/floor.goose) places red behind the eye and green behind the glass. The center must match the normal-incidence reference within one channel step. All four combinations produced these results.

| GOOSE_VOLUME_CHECK | Construction | Center RGB |
|---|---|---|
| 17 | One clear slab | 17, 142, 0 |
| 18 | Two clear slabs | 17, 132, 0 |
| 19 | Eight clear slabs | 17, 84, 0 |
| 20 | One absorbing slab | 15, 79, 0 |
| 21 | Blue target behind 26 mm glass | 17, 0, 201 |

The reference solves for the screen slope at the edge of a 1.76 m target at 2.1 m. The strip measured 448 pixels in every updated run, within the two-pixel tolerance, versus 518 in the older model. [92 regression checks](../../results/fifth/pane-optics-tests.log) ran on an 8192 KiB stack.

### Native 4K Ultra Path X3 cost

Use GOOSE_GPU_WINDOWS=1, GOOSE_WIDTH=3840, GOOSE_FIXED=1, GOOSE_CAPTURE_LAST=1 and GOOSE_QUALITY=3 under Xvfb with ALSA null on RTX 4070. Combat used GOOSE_REPLAY=1 with 1657 measured frames, revised build first. The conservatory used GOOSE_GARDEN=1 with 180 frames, GOOSE_SKY_MS=11900 and 216 marchers, control first. The [initial shared-loop prototype](../../results/fifth/slabFirst-3-1.log) averaged 54.72 FPS in combat.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Garden off](../../results/fifth/paneGarden-3-0.log) |38.48|33.48|33.37|29.775|29.960|179|19.614|42.78|99.82|759.66|1177.35|
| [Garden on](../../results/fifth/paneGarden-3-1.log) |33.65|30.35|30.31|32.915|32.982|179|23.148|37.71|99.78|754.71|1177.35|
| [Combat off](../../results/fifth/paneFinalCost-3-0.log) |55.65|44.98|43.27|21.795|23.268|1201|13.795|35.89|99.14|724.64|1177.35|
| [Combat on](../../results/fifth/paneFinalCost-3-1.log) |56.11|46.26|44.65|21.295|22.487|1213|13.787|36.19|99.16|723.81|1177.35|

The garden HDR and ray stage grew by 3.534 ms. Combat changed by only 0.008 ms in this stage. Both replays ended with 12 kills, zero Warden HP and 45 player HP. These single pairs do not establish an overall speedup or sustained 60 FPS.

## Direct lighting demand at glass surfaces

With camera slab optics enabled, the [surface shader](../../engine/light.goose) replaces direct surface lighting with reflected and transmitted radiance at a pane. The generator now excludes that discarded local visibility query and directional shadow filtering. Emission-only surfaces, sky and lava also skip directional work that cannot affect their output. Leaves retain directional visibility. Atmospheric attenuation, actual transport, shading at ray hits and shadow casting remain active. The visibility diagnostics still evaluate the full local and directional shadow paths. Set GOOSE_PANE_PRUNE=0 to restore the previous work.

Use the preceding combat and conservatory protocol with GOOSE_PANE_OPTICS=1. The RTX 4070 runs used native 4K Ultra Path X3 under Xvfb with ALSA null. Run the conservatory control first and combat control last.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Garden off](../../results/fifth/pruneGarden-3-0.log) |34.23|30.87|30.73|32.235|32.534|179|22.773|39.83|100|768.51|1177.35|
| [Garden on](../../results/fifth/pruneGarden-3-1.log) |34.79|31.13|30.81|31.795|32.451|179|22.363|39.47|100|770.80|1177.35|
| [Combat off](../../results/fifth/pruneFight-3-0.log) |54.99|44.28|43.76|22.305|22.917|1264|13.868|37.75|99.30|724.87|1177.35|
| [Combat on](../../results/fifth/pruneFight-3-1.log) |56.22|46.76|45.74|21.105|21.925|1234|13.733|36.26|99.27|724.34|1177.35|

HDR and ray time decreased by 0.410 ms in the conservatory and 0.135 ms in combat. These are single pairs. Both combat runs finished with 12 kills, zero Warden HP and 45 player HP. Neither scene sustained 60 FPS.

A preliminary experiment tested a separate shader for opaque articulated models. Garden HDR and ray times were [22.791 ms baseline](../../results/fifth/sheetTrial-3-00.log), [22.785 ms with the additional shader](../../results/fifth/sheetTrial-3-01.log), [22.270 ms skipping the discarded local and solar terms](../../results/fifth/sheetTrial-3-10.log) and [22.095 ms combining them](../../results/fifth/sheetTrial-3-11.log). The extra shader changed 109 bytes of the final 4K image and averaged [55.26 FPS in combat](../../results/fifth/sheetFight-3-1.log) against [56.11 without it](../../results/fifth/sheetFight-3-0.log). It was removed.

[All 30 final capture pairs](../../results/fifth/prune-images.log) matched byte for byte. Besides the two 4K endpoints, use width 1920, fixed step, quality 3, 120 frames, sky 11900 ms and bath tick 106. Capture shots 3, 26, 32 and 44 in pass 10 for modes 0–4. Repeat shots 32 and 44 with passes 11 and 12 in modes 2 and 3. This compares specific samples only. [92 regression checks](../../results/fifth/prune-tests.log) passed with an 8192 KiB stack.

## Finite lamp segments and facet normalization

The [local visibility query](../../engine/paths.goose) formerly moved the origin by 22 mm along the shading normal, began traversal 5 mm later and stopped 130 mm short of the lamp. The direction was still based on the unshifted point. The revised path offsets along the geometric normal by 30 µm plus eight float32 epsilons times the sum of absolute projected position components. It aims at the original lamp from that point, starts 80 µm along the new segment and leaves 250 µm at the far end. Shorter segments return full visibility. The offset is a numerical heuristic, not a bound for arbitrary coordinates. This change concerns lamp shadows only. Other reflection and transmission biases are independent.

A second issue was exposed by the small pane test. The squared length of its edge cross product was 5.184e-9, below the additive 1e-8 previously used in normalization. Short normals changed the Fresnel response. The [facet helper](../../engine/light.goose) clamps the denominator at degeneracy and is shared by fragment shading, [cached hit normals](../../engine/hit_cache.goose), raw triangle hits and [camera glass](../../engine/glass.goose). The 12 × 6 mm pane now gives the same center RGB (118, 189, 228) as the large pane. Before correcting normalization the small pane gave (116, 187, 225) with the new segment. Set GOOSE_CONTACT_SEGMENTS=0 for the previous segment and normalization.

[Contact controls](../../screenshots/fifth/contact-geometry.png) show the original Path X3 segments above the corrected ones. Set GOOSE_SHOT=2, GOOSE_WIDTH=1280, GOOSE_PASS=12, GOOSE_QUALITY=3, GOOSE_FIXED=1 and GOOSE_FRAMES=120. Run GOOSE_RT=1 through 4 with the following GOOSE_VOLUME_CHECK values. The [GPU check](../../tests/floor.goose) reads all 921,600 pixels. The width tolerance is two pixels.

| Stage | Geometry | Expected center row span in pixels | Observed |
|---|---|---:|---:|
| 22 | Clear wall at grazing incidence |0|0|
| 23 | Opaque strip 4 mm from the receiver |28.54|29|
| 24 | Opaque blocker 20 mm before the lamp |639.36|640|
| 25 | Blocker 20 mm beyond the lamp |0|0|
| 26 | Tinted pane 20 mm before the lamp |639.36|640|

[GPU checks and hashes](../../results/fifth/contact-check.log) include the five stages and stage 12 for all four ray modes. Path X3 with GOOSE_HIT_CACHE=0 matched all five default captures and also passed stages 11–15. With GOOSE_GLASS_SHADOWS=0 and the cache disabled, stage 26 cast a solid shadow. [93 regression checks](../../results/fifth/near-tests.log) ran on an 8192 KiB stack. [Lamp visibility comparison](../../screenshots/fifth/contact-visibility.png) uses shots 3, 9 and 44 at width 1920, sky 11900 ms, bath tick 106, pass 12 and Path X3. The old calculation is on the left. Visibility alone does not include material response or other lights.

The 1657-frame native 4K Ultra Path X3 replay used the RTX 4070 protocol above, updated build first. Both ended with 12 kills, zero boss HP and 45 player HP.

| Version | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Before](../../results/fifth/nearFight-3-0.log) |55.14|44.19|42.07|21.945|23.903|1245|13.828|37.68|99.10|724.95|1177.35|
| [After](../../results/fifth/nearFight-3-1.log) |54.58|44.13|42.10|22.195|23.840|1328|14.143|37.04|99.16|760.39|1177.35|

HDR and ray time rose by 0.315 ms in this pair. Both runs missed the sustained 60 FPS target.

## Lamp clearance

[Pane bounds](../../engine/lamp_clearance.goose) enclose consecutive static triangles, CPU geometry and the complete poses of transmitting rigs. A 5 mm margin is subtracted from the minimum lamp-to-box distance. Incomplete runs, unavailable pose bounds and capacity overflow disable the shortcut. The absolute value of push row seven's third component encodes one plus the radius. Its sign still selects the presence of flames. Shorter lamp segments may force opaque traversal without changing their endpoints. GOOSE_LAMP_CLEARANCE=0 disables this optimization.

Use the 1657-frame native 4K Ultra replay protocol above. Path X3 ran enabled first, Hybrid disabled first. Both modes reported a positive radius on 1630 frames including warmup, with a mean radius of 5.471 m. These single pairs do not establish an overall speedup.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Path X3 off](../../results/fifth/lampBattle-3-0.log) |53.83|43.60|42.05|22.495|23.849|1327|17.695|35.37|99.21|724.19|1177.35|
| [Path X3 on](../../results/fifth/lampBattle-3-1.log) |54.91|43.94|42.72|22.285|23.523|1267|17.425|36.23|99.16|724.58|1177.35|
| [Hybrid off](../../results/fifth/lampBattle-2-0.log) |120.12|73.87|69.24|12.815|14.446|0|7.636|72.81|98.85|753.98|1097.54|
| [Hybrid on](../../results/fifth/lampBattle-2-1.log) |118.55|73.74|68.35|12.945|14.876|0|7.791|72.85|99.14|760.85|1097.54|

[94 checks](../../results/fifth/clearance-tests.log) and [40 lamp cases](../../results/fifth/lamp-checks.log) passed. Both replay endpoint pairs matched, as did shot 44 in passes 10 and 12 at gate times 0, 496 and 1800 ms at width 1920, fixed 120 frames, quality 3, RT 3, sky 11900 and bath tick 106. In a 190-frame pilot, [flag selection](../../results/fifth/clearPilot-3-1.log) averaged 59.56 FPS versus [58.45 control](../../results/fifth/clearPilot-3-0.log) and [56.43 for a discarded two-branch implementation](../../results/fifth/clearPilot-3-2.log).

## Short reflection segments

The [path generator](../../engine/paths.goose) previously started opaque reflections 14 mm from the receiver and ignored the next 5 mm of travel. A later bounce advanced 12 mm along the new direction before applying the same minimum. Either gap could skip a nearby object. The new origins use the geometric normal and the position-dependent lamp bias. Secondary hits select the side containing the outgoing ray, including rays entering a material. The new minimum is 80 µm. Probe paths and the first liquid segment retain their previous minima. This numerical bias can still miss submillimetre features.

[Mirror tests](../../tests/floor.goose) use a 45-degree plane, a green emitter at X = 300 mm and an optional red emitter. At column 640, row 360 the previous shader missed the emitter at X = 6 mm. [The center crop](../../screenshots/fifth/mirror-contact.png) shows a 52 × 36 pixel region enlarged eightfold, previous on the left. The red strip extends across the center after the fix. Both implementations saw green with no strip and red at 64 mm. [Twelve readings](../../results/fifth/mirror-contacts.log) cover both settings in Hybrid and Path X3.

Run with GOOSE_AUDIO=null, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_SHOT=2 and GOOSE_PASS=13. Vary GOOSE_RT between 2 and 3, GOOSE_CONTACT_REFLECTIONS between 0 and 1 (default), and GOOSE_VOLUME_CHECK from 27 to 29. Stages 17 through 21 exercise the existing glass stack checks.

Native 3840 × 2160 Ultra Path X3 replay, 30 warmup and 1,657 measured frames on RTX 4070. Use the combat protocol above with GPU windows enabled. The revised path ran first. The first baseline attempt lost its Xvfb connection and was repeated. Both completed runs killed all 12 pelicans and the Warden with 45 HP remaining.

| Variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Previous](../../results/fifth/mirrorFight0.log) |54.65|43.91|42.10|22.235|23.775|1351|14.158|36.79|99.23|725.29|1177.35|
| [Contact](../../results/fifth/mirrorFight1.log) |54.40|42.14|40.32|23.055|24.838|1283|14.337|36.33|99.12|759.95|1177.35|

The contact correction recovered the missing reflection. In this single pair P99 increased by 0.820 ms and mean HDR and ray time increased by 0.179 ms. Sustained 60 FPS remains unmet.

An earlier experiment normalized only the selected diffuse or glossy direction. It produced matching final BMPs and no measurable speed benefit in one pair. [Original](../../results/fifth/lobeA0.log) 54.50 FPS, [experiment](../../results/fifth/lobeA1.log) 54.43 FPS. The experiment was removed.

[98 checks](../../results/fifth/mirror-tests.log) passed with an 8192 KiB stack, along with ten glass checks in the [GPU readings](../../results/fifth/mirror-contacts.log). [Matched scene previews](../../screenshots/fifth/mirror-scenes.png) show the previous path at left and the revised path at right. Use shots 3, 26 and 48 at width 1920, pass 10, RT 3, sky 11900 ms, bath tick 106 and the fixed settings above. The reduced views show the overall appearance. The controlled near-field test isolates the corrected detail.

## Depth coverage of streamed geometry

[Page selection](../../engine/stream.goose) now runs once before the HDR render pass. The opaque depth pass and material pass reuse the exact same slots, levels of detail and indirect draw arguments. This lets panel rims, bolts and grilles reject hidden fragments before ray queries. [Opaque color pipelines](../../engine/vulkan.goose) test equal depth and leave the attachment unchanged when the complete prepass is active. Liquid and volume pipelines retain their own depth policies. With GOOSE_PREPASS=0 the previous depth test and writes remain active.

Use GOOSE_PAGE_DEPTH=0 for the original prepass, 1 to add page coverage with the original color depth state, or 2 for full coverage and read-only depth (default). The native 3840 × 2160 Ultra Path X3 combat protocol above used GPU windows, ALSA null and Xvfb on the RTX 4070. Pilot order was 0, 2, 1. The full fight ran 2 then 0. Both full runs defeated 12 pelicans and the Warden with 45 HP remaining, uploaded 108 pages and finished with 36 fine pages visible.

| Frames and mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [240 original](../../results/fifth/pagePilot0.log) |57.78|51.65|51.15|19.185|19.549|176|16.394|35.32|99.31|724.83|1177.35|
| [240 coverage](../../results/fifth/pagePilot1.log) |59.82|52.56|52.48|18.995|19.051|116|15.879|34.26|99.00|725.49|1177.35|
| [240 read-only](../../results/fifth/pagePilot2.log) |60.43|53.99|53.94|18.505|18.537|97|15.701|36.29|99.26|772.25|1177.35|
| [1657 original](../../results/fifth/depthFightA0.log) |53.17|42.85|41.77|22.815|24.120|1363|17.974|33.94|99.40|724.59|1177.35|
| [1657 read-only](../../results/fifth/depthFightA2.log) |54.90|44.60|42.57|21.985|24.081|1236|17.465|35.91|99.20|724.69|1177.35|

In samples 1–60 of the full runs, depth grew from 0.371 to 0.535 ms while static shading fell from 9.372 to 8.632 ms. In samples 1081–1140, dynamic shading still took 9.467 ms. The full run missed 1,236 deadlines. The short pilot average cannot establish sustained 60 FPS.

[98 tests](../../results/fifth/page-depth-tests.log) passed with an 8192 KiB stack. [BMP hashes](../../results/fifth/page-depth-images.log) match across all three pilot endpoints, both campaign endpoints and 19 paired stills. The still names encode RT mode, shot and page depth. Use width 1920, fixed 120 frames, quality 3, pass 10, sky 11900 ms and bath tick 106. RT 3 used shots 1, 3, 4, 7, 8, 12, 15 (film 1 at 2700 ms), 26, 34, 48 and 51. Modes 0, 1, 2 and 4 used shots 4 and 8 with GOOSE_INDIRECT=0.

## Device-local page residency

The [detail cache](../../engine/stream.goose) uses 128 slots of 1,024 vertices × 48 bytes. Both depth and color consume the same buffer. The [mapping helper](../../engine/vulkan.goose) tries a coherent, host-visible device-local memory type compatible with the buffer. A failed allocation or mapping leaves the buffer unbound for the ordinary host-visible path. The smaller page allocation is independent of the main scene allocation. The latter still requests device addresses when ray queries are active. GOOSE_LOCAL_PAGES=0 selects the previous placement. A successful mapping reports “Device-local detail pages”.

The same 1,657-frame combat protocol uses GOOSE_PAGE_DEPTH=2 throughout. Path X3 ran local first, Hybrid ran the control first. In Path X3 the mean depth time in GPU windows 1–60, 661–720 and 1081–1140 fell from 532, 466 and 576 µs to 363, 298 and 402 µs respectively. VRAM rose by 6 MiB. The timing difference for the entire frame also includes variation in the other passes.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Path X3 control](../../results/fifth/localFight0.log) |53.64|43.14|42.33|22.825|23.762|1302|17.787|36.33|99.22|724.72|1177.35|
| [Path X3 local](../../results/fifth/localFight1.log) |55.50|45.51|43.53|21.665|23.415|1206|17.262|37.12|99.13|719.64|1183.35|
| [Hybrid control](../../results/fifth/localHybrid0.log) |117.21|69.16|64.09|13.945|15.956|0|7.823|72.32|98.85|760.73|1097.54|
| [Hybrid local](../../results/fifth/localHybrid1.log) |124.04|79.06|76.33|12.295|13.108|0|7.473|74.64|98.82|717.74|1103.54|

[98 checks](../../results/fifth/local-page-tests.log) passed with an 8192 KiB stack. [Capture hashes](../../results/fifth/local-page-images.log) matched within both replay pairs and six additional pairs using the still settings above, shots 4 and 8, modes 0, 2 and 3, GOOSE_DIRECT_VERTICES=0 and GOOSE_INDIRECT=0. The final filename digit denotes GOOSE_LOCAL_PAGES. The Path X3 endpoint also matched the earlier depth control. These single pairs do not measure run-to-run variance. Path X3 still missed 1,206 deadlines.

## Opaque rigs with feather vanes

The [bind-mesh classifier](../../engine/skinning.goose) accepts a restricted set of materials for a separate [shading pipeline](../../engine/light.goose). Every triangle must have a constant tag of −1, 0 or 1 and nonnegative material scalars. The last tag is carried across flushes, including a triangle split at vertex 4096. Encoded skin, bark, glass, environmental deformation and mixed triangles retain the existing pipelines. [Draw submission](../../engine/skin_visibility.goose) restores the full pipeline for gaps between posed ranges. The decision uses no actor IDs.

The specialized shader keeps the smooth or geometric normal selection, shaft and barb derivatives, anisotropic sheen and heated tips. It can remove incompatible primary material tests and the camera glass loop. Secondary intersections still read the actual material. Resolution, bounce count and geometry are unchanged.

Use GOOSE_VANE_BATCHES=0 and 1 (default) with material batches and GPU skinning enabled. Both completed combat runs per mode used the native 3840 × 2160 Ultra replay with GPU windows, local pages, 30 warmup and 1,657 measured frames. The specialized path ran first. A preliminary Hybrid pair overlapped the CPU regression suite and was superseded by a separate pair. The optimized draws accounted for 60,480,822 submitted vertices including warmup.

| Mode | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Path X3 control](../../results/fifth/vaneFight0.log) |54.71|44.42|43.06|22.165|23.286|1237|17.492|36.35|99.07|718.88|1183.35|
| [Path X3 specialized](../../results/fifth/vaneFight1.log) |55.99|45.34|43.89|21.725|22.871|1139|17.146|37.13|99.19|756.14|1183.35|
| [Hybrid control](../../results/fifth/vaneHybridB0.log) |119.16|71.81|66.19|13.365|15.388|0|7.656|72.55|98.70|718.20|1103.54|
| [Hybrid specialized](../../results/fifth/vaneHybridB1.log) |119.84|72.19|68.56|13.475|15.085|0|7.623|72.80|98.72|718.06|1103.54|

Dynamic GPU time in Path X3 samples 1081–1140 fell from 9.520 to 9.423 ms. Other passes also varied. A single pair cannot establish the expected speedup. Path X3 still missed 1,139 deadlines.

[99 regression checks](../../results/fifth/vane-batch-tests.log) passed with an 8192 KiB stack. [Image hashes and byte differences](../../results/fifth/vane-batch-images.log) use filenames encoding pass, RT mode, shot and variant. Differences list one-based byte offsets with octal values from cmp -l. At width 1920, fixed 120 frames, quality 3, sky 11900 ms and bath tick 106, shots 2 and 9 matched in both modes in pass 10. Shot 3 matched in Hybrid. In Path X3 three channel values in shot 3 changed by one level. The normal, directional visibility, local visibility and raw transport captures (passes 9, 11, 12 and 13) matched in that view. Pass 14 showed 15 single-level differences. These 8-bit captures cannot identify where higher-precision signals first diverged. The Hybrid combat endpoints matched. Path X3 endpoints differed in 28 channel values by at most two levels.

## Continuous ribbon normals

The original vane used one geometric normal per triangle. [Ribbon frames](../../engine/rig.goose) now follow the centerline and two edges using central differences internally and one-sided differences at the ends. Both halves share the same shaft normal. [Vane generation](../../arena/goose.goose) carries the frame forward across sections so duplicate vertices agree. The outer normals blend the local side slope with the center orientation. This changes shading, leaving the silhouette and triangle count unchanged.

The vertex remains 48 bytes. The three discrete U values select disjoint negative intervals in the fourth position lane. Within each interval the fractional length stores V. The three former shading lanes carry the XYZ normal. The [skin pass](../../engine/skinning.goose) restores homogeneous position for bone transforms, blends the normal using the same joint weights and preserves the encoded coordinates for rasterization. The [vertex generator](../../engine/shaders.goose) restores W before projection, decodes UV before interpolation and supplies a separate normal varying to compatible surface pipelines. Hardware visibility and ray origin bias retain the geometric normal. The [CPU paths](../../engine/geometry_worker.goose) rotate the same frames.

Compare the [breast](../../screenshots/fifth/ribbon-chest.png), [wing](../../screenshots/fifth/ribbon-wing.png) and [normal diagnostic](../../screenshots/fifth/ribbon-normals.png). Flat shading is on the left. Use GOOSE_SMOOTH_VANES=0 and 1 (default), shot 3, RT 3, width 1920, quality 3, fixed 120 frames, sky 11900 ms and bath tick 106. Use pass 10 for color and 9 for normals. The material still shows repeated chevrons on long flight feathers. The shared normal does not add geometry to the outer edges.

[100 checks](../../results/fifth/ribbon-tests.log) passed with an 8192 KiB stack, including 504 vertices across five spans. The test compares XYZ, RGB, material, tag, decoded UV, unit length and shared shaft normals. [Capture hashes](../../results/fifth/ribbon-images.log) include the five rendering modes for shot 3, the flock in shot 9 and CPU fallback captures. With GOOSE_SKIN=0, GOOSE_THREADS=1 and 6 produced identical shot 3 images. The flat Path X3 endpoint matched the prior vane-batch build.

Native 3840 × 2160 Ultra Path X3, RTX 4070, 30 warmup and 1,657 measured frames, GPU windows on, flat first. Both runs defeated 12 pelicans and the Warden. Neither sustained 60 FPS. This pair does not resolve a performance difference beyond run-to-run variation.

| Normals | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Flat](../../results/fifth/ribbonFight0.log) |55.25|44.09|42.78|22.315|23.690|1237|17.312|36.33|99.16|718.89|1183.35|
| [Continuous](../../results/fifth/ribbonFight1.log) |55.08|44.07|42.99|22.305|23.486|1215|17.362|37.06|99.13|759.59|1183.35|

## Feather fiber bundles

The [fiber shader](../../engine/fur.goose) samples three one-dimensional value fields along curved paths in vane UV space. A fixed material scalar and the shaft side vary the bend and spacing. The hash uses integer cell indices. Interpolation within each cell keeps the pattern continuous as the mesh moves. Each scale fades separately as its screen-space gradient grows from 0.24 to one cell per pixel. The shader takes derivatives before branching on feather coverage. [Surface shading](../../engine/light.goose) uses the combined fields for pigment, roughness, axial sheen and tip emission. The edge response darkens gaps within the vane. It does not cut holes in its silhouette.

Compare the [native 4K wing crops](../../screenshots/fifth/barb-wing.png) with the old material on the left. Set GOOSE_SHOT=3, GOOSE_PASS=10, GOOSE_RT=3, GOOSE_QUALITY=3, GOOSE_WIDTH=3840, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_SKY_MS=11900 and GOOSE_BATH_TICK=106. Vary GOOSE_FIBER_BUNDLES from 0 to 1 (default). The [pose sequence](../../screenshots/fifth/barb-motion.png) uses width 1920, default sky and bath timing, and GOOSE_POSE_FRAME values 0, 1, 2, 3, 12 and 24 in reading order. Frame zero follows the first fixed simulation step. For shot 3 use a frame index from 0 to 120 and enough benchmark frames to reach it.

[100 regression checks](../../results/fifth/barb-tests.log) passed with an 8192 KiB stack. [Captured frames](../../results/fifth/barb-images.log) cover all five modes, shot 9 with the flock and seven Warden poses. Independent repeats of poses 0, 2, 24 and 48 matched byte for byte. This verifies repeatability at selected times. It does not rule out temporal aliasing between samples. Broad bands remain visible on some bright tips.

The RTX 4070 runs used the native 3840 × 2160 Ultra Path X3 replay protocol with GPU windows, 30 warmup and 1,657 measured frames. Pair A ran the new material first. Pair B reversed the order.

| Variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A original](../../results/fifth/barbFight0.log) |54.79|44.18|43.02|22.285|23.383|1221|14.021|35.57|99.18|719.16|1183.35|
| [A bundles](../../results/fifth/barbFight1.log) |54.49|42.89|41.04|22.765|24.652|1271|14.045|35.61|99.16|758.98|1183.35|
| [B original](../../results/fifth/barbReverse0.log) |55.10|43.96|42.73|22.155|23.514|1196|13.940|36.46|99.22|719.44|1183.35|
| [B bundles](../../results/fifth/barbReverse1.log) |55.45|45.34|44.55|21.715|22.502|1235|13.960|37.14|99.21|718.18|1183.35|

All four runs submitted 60,480,822 vane vertices, killed 12 pelicans, defeated the Warden and ended at 45 HP. The new material added 0.024 and 0.020 ms to mean HDR and ray time in these pairs. The direction of the FPS change reversed between pairs. Both new runs had more intervals over 16.67 ms than their controls. Stable 60 FPS remains unmet.

## Depth rejection for fire and smoke

The [camera volume pass](../../engine/volume.goose) transforms the eye into the unit sphere of each sheared ellipsoid. For local eye distance d, the tangent cone cuts the front support plane in a disk of radius sqrt((d−1)/(d+1)). A circumscribed twelve-sided polygon with a small margin bounds this disk. Its plane is no farther from the eye than any visible chord along the same ray. This lets depth reject hidden gas before integration. The [fragment shader](../../engine/shaders.goose) requests early tests with depth writes disabled for the effects pass. Near the eye or when the polygon reaches the near plane, the original hull path remains active.

The camera uses the same nine midpoint samples at Ultra, the same density fields and the same scene-depth limit. Procedural ray-query bounds for reflected fire are unchanged. Extra proxy triangles and CPU work trade against fewer fragments outside the projected volume. Different interpolated ray entries can change the last bits of the image.

[101 checks](../../results/fifth/plumeDepth-tests.log) at an 8192 KiB stack include 3,456 rays from 48 viewpoints with one entry per ray and a fallback check. [GPU comparisons](../../results/fifth/plumeDepth-images.log) used GOOSE_SHOT=2, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_RT=0 and 3. Switch both GOOSE_PLUME_CAPS and GOOSE_EARLY_VOLUMES from 0 to 1 (default). Run GOOSE_VOLUME_CHECK=1 through 6 in pass 0. For cases 5 and 6 also compare the 52 × 720 strip at (614,0) in passes 1, 4 and 5.

The completely hidden flame matched the wall alone in both modes. Raw color and heat displacement on the foreground strip matched. For fire, 94 strip channel values differed in bloom and 51 in the final output per mode. Smoke matched on that strip in all four passes. PSNR was measured on RGB using Netpbm pnmpsnr.

Use the native 3840 × 2160 Ultra Path X3 replay protocol with GPU windows, ALSA null and Xvfb on RTX 4070. For the [arrival crops](../../screenshots/fifth/plume-depth.png), use 690 measured frames after 30 warmup frames and capture the last frame. Left is the original, right is both changes. The minimum channel PSNR was 73.75 dB. Toggling early tests alone preserved each arrival BMP exactly. The effects interval includes the end of the render pass.

| 690-frame variant in run order | Effects 601–660 ms | Effects 661–690 ms | Mean GPU command ms | FPS |
|---|---:|---:|---:|---:|
| [Caps only](../../results/fifth/capOnly1.log) |2.009|2.755|15.596|61.06|
| [Early tests only](../../results/fifth/capEarly0.log) |2.183|3.337|15.867|59.94|
| [Both](../../results/fifth/capEarly1.log) |2.147|2.505|15.903|59.98|
| [Original](../../results/fifth/capOnly0.log) |2.277|2.923|15.923|59.76|

The complete 1,657-frame comparison ran the control first. The revised path emitted 131,488 caps including warmup. Both runs defeated the 12 pelicans and the Warden with 45 HP remaining. The minimum channel PSNR for the endpoint was 76.76 dB.

| Variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Original](../../results/fifth/plumeDepth0.log) |55.12|43.16|41.04|22.705|24.454|1177|17.363|35.51|99.10|718.00|1183.35|
| [Both](../../results/fifth/plumeDepth1.log) |55.95|46.03|45.18|21.425|22.219|1182|17.137|36.98|99.14|748.14|1183.35|

In this full pair the effects interval rose from 2.228 to 2.407 ms over samples 601–660 and fell from 2.881 to 2.181 ms over 661–720. The runs do not establish an independent speedup from early tests. Five more host intervals exceeded 16.67 ms with both changes enabled. The 60 FPS target remains open.

## Directional shadow demand

The [surface shader](../../engine/light.goose) skips the directional shadow filter when both diffuse and specular terms have a zero key cosine. Ordinary skin and tile replace those terms. The outdoor first-person material uses its own shadow constant. The indoor window path still needs visibility on front-facing hand geometry. Two-sided leaves, wrapped scale lighting, fur and feather sheen retain the original demand. Local lamp queries, projector maps and sky illumination are independent. Pass 11 continues to show unpruned visibility. GOOSE_KEY_DEMAND=0 restores the previous behavior. The optimization requires the existing GOOSE_PANE_PRUNE setting.

[Pass 21](../../screenshots/fifth/key-demand.png) shows newly excluded pixels in red, retained receivers in green and other pixels in black. The image shows the battle above and circus below. Blended effects are omitted in the diagnostic. [RGB histograms](../../results/fifth/key-counts.log) from Netpbm ppmhist count final pixel classifications. In shot 2 the red set contains 734,273 of 1,932,984 former receivers (38.0%). In shot 34 it contains 1,170,138 of 1,888,486 (62.0%). At Ultra the filter contains seven blocker samples and eight filtered comparisons. These counts describe the shader branch, not hardware texture transactions or a proportional speedup.

[101 checks](../../results/fifth/keyDemand-tests.log) passed with an 8192 KiB stack. [Final color BMPs](../../results/fifth/key-images.log) matched byte for byte within 16 still pairs and the combat endpoint pair. Use width 1920, quality 3, 120 fixed frames, sky 11900 ms and bath tick 106. Files encode pass, RT mode, shot and GOOSE_KEY_DEMAND. Both shots 2 and 26 ran in modes 0–4. Mode 3 also covered 3, 15 (film 1 at 2700 ms), 18, 34, 48 and 51. Compare pass 0 for final color and pass 21 for the classification in mode 3.

The native 4K Ultra Path X3 replay used GPU windows, ALSA null and Xvfb on RTX 4070, with 30 warmup and 1,657 measured frames. The control ran first. Both runs defeated all 12 pelicans and the Warden with 45 HP remaining.

| Variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Original](../../results/fifth/keyFight0.log) |55.32|44.34|42.76|22.095|23.572|1158|13.880|37.61|99.22|718.73|1183.35|
| [Pruned](../../results/fifth/keyFight1.log) |55.57|45.25|44.48|21.865|22.644|1166|13.881|37.96|99.10|758.54|1183.35|

The HDR and ray interval was essentially unchanged. Eight more intervals missed 16.67 ms. This pair does not establish a sustained speedup. An earlier experiment starting all secondary shadow rays at the lamp with swapped exclusions was removed. It changed 67 endpoint bytes and averaged [54.83 FPS](../../results/fifth/originFight1.log) versus [55.57 FPS](../../results/fifth/originFight0.log) with the original 24 m threshold.

## Depth-aware reconstruction footprints

The previous [indirect light filter](../../engine/reconstruct.goose) compared the center distance to an already interpolated distance. A bilinear tap could mix two surfaces before that test. Even a large distance error retained a positive weight. The new path gathers the four distances behind each tap and excludes it from both the sum and normalization when any distance differs from the center by more than four times the filter scale (0.026 + 0.013 × center distance, in metres). It reconstructs the signed bilinear distance from the same gather. Hybrid still uses eight taps and Path X3 uses twenty. No temporal history is added.

Set GOOSE_DEPTH_FOOTPRINT=0 to reproduce the original. With it enabled, GOOSE_REUSE_DEPTH_QUAD=0 keeps a separate hardware bilinear distance lookup. Mean GPU post time in a 240-frame pilot was [1.834 ms with the extra lookup](../../results/fifth/quadPilot0.log) and [1.479 ms with reuse](../../results/fifth/quadPilot1.log). Hardware interpolation and shader arithmetic can round differently.

[Pass 22](../../tests/floor.goose) supplies known red and green radiance with matching normal guides and uses the actual rasterized distances. Set GOOSE_SHOT=2, GOOSE_PASS=22, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_AUDIO=null and GOOSE_RT=2 or 3. Compare both footprint settings. Each check reads 64 × 720 pixels and verifies that the two channels retain intensity. [Counts and hashes](../../results/fifth/depth-strips.log) use mode, footprint setting and stage in that order.

| GOOSE_VOLUME_CHECK | Red strip | Depth gap | Hybrid mixed pixels before / after | Path X3 before / after |
|---|---:|---:|---:|---:|
| 30 | 1 px | 0.6 m | 5683 / 0 | 6480 / 0 |
| 31 | 4 px | 0.6 m | 7843 / 0 | 8640 / 0 |
| 32 | 32 px | 0.6 m | 9231 / 0 | 11520 / 0 |
| 33 | 1 px | 0 m | 6480 / 6480 | 7200 / 7200 |

[Path X3 crops](../../screenshots/fifth/depth-footprint.png) show stages 30 and 33 at 22× magnification, original on the left. The coplanar control intentionally mixes colors. Its Path X3 images match exactly. In Hybrid, 62 bytes differ. Shallow separations below the threshold can still mix. Rejecting an entire footprint can leave fewer neighbors and more noise at silhouettes. This test isolates the reconstruction pass, including neither stochastic lighting error nor heat distortion of the center.

[101 checks](../../results/fifth/edge-tests.log) passed with an 8192 KiB stack. [Images and panel checks](../../results/fifth/depth-images.log) also cover the previous pass 19 stage 10 control. [Matched in-game crops](../../screenshots/fifth/depth-edges.png) show shots 3 and 51 at 1920 × 1080 with pass 0, RT 3, sky 11900 ms and bath tick 106. The original filter is on the left.

The native 4K Ultra Path X3 combat replay ran the new path first on RTX 4070 under Xvfb with GPU windows, ALSA null, 30 warmup and 1,657 measured frames. Both runs defeated all 12 pelicans and the Warden with 45 HP remaining.

| Variant | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Original](../../results/fifth/edgeFight0.log) |54.93|44.84|43.48|22.015|23.080|1232|1.524|37.33|99.09|718.72|1183.35|
| [Gather](../../results/fifth/edgeFight1.log) |55.87|45.56|43.71|21.515|22.924|1213|1.435|38.63|99.16|719.37|1183.35|

One pair does not establish a sustained speedup. The revised run still exceeded 16.67 ms in 1,213 intervals.

## Draped surfaces in the apartment

The old cover fell away 0.954 m from the bed center while the mattress extended to 1.03 m. Its upper corner protruded as a pale diagonal stripe. The [fabric primitives](../../engine/fabric.goose) map a flat pattern over a rectangular support using a quarter-circle bend followed by a hanging section. The corner uses the radial excess on both axes. Two cushion patches share a pinched perimeter. Three rows of positions and two rows of normals are sufficient to stream a patch in native fixed arrays. The [apartment](../../arena/apartment.goose) uses these surfaces for the quilt and both pillows. The quilt is procedurally animated. This does not simulate free cloth collisions.

[Opening comparison](../../screenshots/fifth/drape-night.png) at 2700 ms and [escape comparison](../../screenshots/fifth/drape-return.png) at 8000 and 11000 ms show 2b6b2f1 at left. Use GOOSE_SHOT=15, GOOSE_WIDTH=3840, GOOSE_RT=3, GOOSE_FIXED=1, GOOSE_QUALITY=3, GOOSE_FRAMES=120, GOOSE_FILM=1 or 2 and GOOSE_CUE in milliseconds. Each crop begins at (2540,1030) and covers 1250 × 694 pixels before resizing.

[102 checks](../../results/fifth/fabric-tests.log) passed with an 8192 KiB stack. The [geometry test](../../tests/story.goose) finds a common separating plane for each quad and the mattress in support coordinates. Across 37 poses and 130,980 cells, the smallest tested separation was 8.062 mm. This bound precedes the shared nonlinear warp. The test also checks normal lengths and seam closure. [Capture checks](../../results/fifth/fabric-checks.log) include the CPU fallback with GOOSE_WARP_CACHE=0. At peak distortion in the sampled set (14.3 s), the lowest CPU versus GPU image PSNR was 41.84 dB. The escape still at 8 s matched exactly.

Run the [fixed cinematic protocol](../game/VOICE.md) on RTX 4070 under Xvfb at native 3840 × 2160 Ultra Path X3 with seven threads. Set GOOSE_FRAMES=1050 for film 1 to isolate the first 18 seconds including 30 warmup frames, or 751 for film 2 to cover the ending and transition. PCM matched byte for byte within both pairs. The opening excerpt has five spoken cues and the escape has three. Neither pair dropped audio frames on ALSA null.

| Capture | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening before](../../results/fifth/fabricOld-1.log) |87.47|66.13|64.06|14.815|15.873|0|10.483|85.48|99.19|760.13|1183.35|
| [Opening after](../../results/fifth/fabricNew-1.log) |86.40|63.94|61.99|15.255|16.521|0|10.718|83.41|98.91|718.55|1183.35|
| [Escape before](../../results/fifth/fabricOld-2.log) |94.69|65.16|64.60|15.165|15.478|0|9.728|63.11|99.00|719.48|1183.35|
| [Escape after](../../results/fifth/fabricNew-2.log) |94.56|65.12|63.63|15.235|15.715|0|9.892|52.91|98.90|719.45|1183.35|

Opening geometry at warmup increased from 468,723 to 488,703 vertices. Both revised captures met the frame budget on these runs. This measurement excludes the second half of the prologue and interactive combat.

## Independent desk and window lighting

[Room comparison](../../screenshots/fifth/window-light.png) shows 4ff806d at left and the revised apartment at right in the top two rows. The last row isolates window irradiance at night and dawn. Use the preceding 4K preview protocol with film 1 at 2700 ms and film 2 at 11000 ms. Select pass 23 for the isolated source.

The desk lamp previously moved to a point by the window during the escape. It now remains at the desk. A separate [oriented area light](../../engine/light.goose) follows three warped points spanning the opening. The engine supports one such emitter per frame. A two-by-two Gauss rule integrates four contributions with receiver and emitter cosines. Each contribution uses a bounded approximation to projected solid angle, with patch area A and squared distance R² giving A / (A + πR²). This provides direct diffuse lighting. The four visibility samples can produce stepped penumbrae. Secondary bounces still use the point emitter and triangle emission. This is not a full area-light path integrator.

The last six rows of the existing [light block](../../engine/projectors.goose) hold four locations with weights, the emission normal with conservative clearance and RGB radiance. The block now occupies 16 KiB. A separate pipeline keeps the additional shader loop out of ordinary draws. Camera setup clears the active emitter each frame. GOOSE_AREA_LIGHT=0 disables the area pipeline. Shadow quality zero also disables it. Raster evaluates the unoccluded source. Hardware ray modes test the finite segments, including colored glass. Clearance is computed across all four positions separately from the point lamp.

[Room geometry](../../arena/apartment.goose) now includes inner and outer wall surfaces, window reveals and a subdivided ceiling. The ceiling participates in directional shadow casting. The emissive sky backdrop remains visible to camera and reflection rays but no longer blocks the directional source. Outdoor buildings still cast shadows. [Shadow projection](../../engine/shadows.goose) and shading share an indoor light direction proportional to (−1.12, 1, 2.45).

[103 checks](../../results/fifth/area-tests.log) passed with an 8192 KiB stack. [25 GPU checks and recording hashes](../../results/fifth/window-checks.log) cover GOOSE_SHOT=2, GOOSE_PASS=23, GOOSE_WIDTH=1280, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_AUDIO=null and RT modes 0–4. The [fixture](../../tests/floor.goose) uses a 2 × 2 m emitter facing a wall three metres away. Its blockers lie behind the camera. Each test checks the center RGB within two levels.

| GOOSE_VOLUME_CHECK | Condition | Raster | Ray modes |
|---|---|---|---|
| 34 | Open | 121, 61, 30 | 121, 61, 30 |
| 35 | Half blocked | 121, 61, 30 | 61, 30, 15 |
| 36 | Fully blocked | 121, 61, 30 | 0, 0, 0 |
| 37 | Reversed emitter | 0, 0, 0 | 0, 0, 0 |
| 38 | Tinted glass | 121, 61, 30 | 56, 45, 27 |

The RTX 4070 runs used the same native 3840 × 2160 Ultra Path X3 cinematic settings and durations as the drape tests. PCM for both pairs matched byte for byte. The comparisons include geometry, lighting and shadow changes together.

| Capture | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening before](../../results/fifth/fabricNew-1.log) |86.40|63.94|61.99|15.255|16.521|0|10.718|83.41|98.91|718.55|1183.35|
| [Opening after](../../results/fifth/windowFinal-1.log) |65.92|49.99|49.17|19.645|20.375|349|14.337|66.52|99.32|763.37|1183.35|
| [Escape before](../../results/fifth/fabricNew-2.log) |94.56|65.12|63.63|15.235|15.715|0|9.892|52.91|98.90|719.45|1183.35|
| [Escape after](../../results/fifth/windowFinal-2.log) |78.88|63.03|61.00|15.615|16.392|0|12.009|46.16|99.00|719.37|1183.35|

The revised apartment regressed from zero to 349 missed intervals in the 18-second excerpt. The [full 42-second opening](../../results/fifth/windowStory-1.log) at GOOSE_FRAMES=2491 averaged 71.12 FPS with 50.93 FPS at 1% low, P99 19.165 ms and 353 intervals above 16.67 ms. It completed all nine cues, dropped zero audio frames on ALSA null and entered exploration at the baths. The [combat replay](../../results/fifth/windowCombat1.log) averaged 55.85 FPS with 43.65 FPS at 1% low. Its endpoint matched the prior [depth reconstruction replay](../../results/fifth/edgeFight1.log) exactly. Sustained 60 FPS remains unresolved.

## Screen-space overlays

The [overlay shader](../../engine/shaders.goose) writes unlit RGB, zero distance and the original indirect-light exclusion marker for the final contiguous UI range. [Draw submission](../../engine/post.goose) preserves its order relative to world geometry, the prepass and liquid surfaces. When screen-space floor tracing is inactive, zero-distance samples also return after applying the cinematic fade. No world pixel changes resolution or path count.

An initial unconditional post shortcut caused differences on menu and HUD boundaries in modes 0, 1 and 4. The floor tracer estimates planarity from derivatives across neighboring lanes. The final shader keeps those lanes active when floor tracing is enabled. Diagnostic passes other than 10 retain their usual material path. GOOSE_FAST_OVERLAY=0 enables the previous behavior.

[103 checks](../../results/fifth/hud-tests.log) passed with an 8192 KiB stack. Use the fixed native 4K Ultra Path X3 apartment excerpt protocol above with GPU windows enabled, seven threads and 1,050 measured frames. The control ran first. For comparison, a [full dynamic rebuild every frame](../../results/fifth/warpBuild-1.log) on a5149b5 with GOOSE_REFIT=1 averaged 66.32 FPS with 20.355 ms P99. The default refit schedule remains in use.

| Excerpt | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | Post ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Original](../../results/fifth/hudBefore-1.log) |66.52|50.69|49.18|19.385|20.495|332|11.509|1.316|64.42|99.31|719.30|1183.35|
| [Overlay](../../results/fifth/hudAfter-1.log) |68.85|50.66|49.52|19.335|20.445|233|11.130|1.092|68.02|99.28|747.68|1183.35|

[Capture hashes](../../results/fifth/overlay-images.log) match within each pair of 4K Path X3 previews at 700, 2700, 14300, 17500, 34500 and 41000 ms in film 1, plus 8000 and 12400 ms in film 2. Use shot 15, pass 0, fixed 120 frames and quality 3. The last digit denotes GOOSE_FAST_OVERLAY. For the ten menu and HUD pairs use shots 1 and 2, width 1920, sky 11900 ms and bath tick 106 across RT modes 0–4. The overlayFixed filenames encode pass, mode, shot and overlay setting.

[Full opening](../../results/fifth/overlayStory-1.log) at 2,491 measured frames averaged 73.17 FPS with 51.50 FPS at 1% low and P99 18.905 ms. It missed 282 deadlines versus 353 in the [preceding build](../../results/fifth/windowStory-1.log). Both full-opening PCM and the arrival image matched. The improvement in the excerpt is concentrated in average time and deadline count. Its slowest 1% still averaged about 50.7 FPS.

The [native 4K Ultra Path X3 combat replay](../../results/fifth/overlayCombat1.log) defeated the 12 pelicans and the Warden at 56.24 FPS, 45.53 FPS at 1% low and P99 21.645 ms. Its endpoint matched a5149b5. With 1,168 missed deadlines the sustained performance target is still open.

## Dynamic ray traversal at native 4K

[Acceleration structure setup](../../engine/acceleration.goose) selects the Vulkan fast-trace hint for dynamic triangle geometry when Path X3 renders at least 8,294,400 pixels and refitting is enabled. Both dynamic structures use the same preference. Only the stable prefix carries the update bit. Sizing, initial construction, rebuilds and refits use the same flags throughout the allocation lifetime. Static triangles, the top-level structure and procedural flame bounds keep their previous flags. The default resolution threshold reflects the tested workload. Performance on other GPUs is unknown.

Set GOOSE_BUILD_TRACE=0 for fast build, 1 for fast trace or leave it unset for automatic selection. The startup log reports flags 9 and 5 respectively with refits enabled. No geometry, light samples, resolution or bounce counts were reduced. [104 checks](../../results/fifth/trace-policy-tests.log) at an 8192 KiB stack include resolution, mode, overrides and update eligibility.

The earlier negative fast-trace experiment in the GPU timing section used different dynamic geometry. Two new shader experiments were also removed. In the 1,050-frame apartment excerpt the [original loop](../../results/fifth/quadLoop-1.log) averaged 68.52 FPS, [unrolling](../../results/fifth/quadTrial-1.log) 67.63 and [grouped pane exclusion](../../results/fifth/areaGroup-1.log) 68.40. With the original loop and [fast trace](../../results/fifth/warpTrace-1.log) the excerpt reached 78.51 FPS, 61.78 FPS at 1% low and a worst interval of 16.638 ms. That single run had zero misses.

### Matched runs

Use the preceding RTX 4070, native 3840 × 2160 Ultra Path X3 protocol, 30 warmup frames, Xvfb with MIT-SHM, ALSA null and fixed simulation time. For the [cinematics](../game/VOICE.md) use seven threads and 2,491 measured frames for the full opening, 751 for each ending. GPU windows were enabled for the excerpt, 1,657-frame combat replay and [420-frame forest blizzard with 32 hares](FOREST.md). The full opening and combat ran fast trace first. The forest ran fast build first. Combat and forest forced both hints before the automatic policy was added. The final executable repeated combat automatically and ran the complete cinematic tests.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening, build](../../results/fifth/traceControl-1.log) |74.57|52.15|50.86|18.835|19.815|267|12.677|47.09|99.07|724.23|1183.35|
| [Opening, auto](../../results/fifth/traceFull-1.log) |78.43|60.92|59.28|16.025|17.186|4|11.968|48.98|99.03|724.08|1181.35|
| [Escape, auto](../../results/fifth/traceFull-2.log) |84.89|64.61|62.87|15.225|15.905|0|11.021|47.92|99.00|719.16|1181.35|
| [Captivity, auto](../../results/fifth/traceFull-3.log) |69.84|57.08|54.85|16.945|18.230|13|13.628|20.72|99.00|720.39|1181.35|
| [Combat, build](../../results/fifth/buildTrace0.log) |55.55|45.06|44.06|21.865|22.696|1170|17.207|37.48|99.12|719.93|1183.35|
| [Combat, trace](../../results/fifth/buildTrace1.log) |56.56|45.33|43.69|21.555|22.931|1189|16.928|39.07|99.03|719.95|1181.35|
| [Combat, auto](../../results/fifth/autoFight1.log) |56.63|46.14|44.70|21.255|22.398|1185|16.923|39.40|99.03|720.41|1181.35|
| [Blizzard, build](../../results/fifth/traceHerd0.log) |36.28|28.01|26.66|34.035|37.505|419|26.035|44.18|99.90|988.93|1575.35|
| [Blizzard, trace](../../results/fifth/traceHerd1.log) |37.17|30.46|30.34|32.635|32.952|420|25.476|44.82|99.90|988.59|1571.79|

In the full opening GPU preparation rose from 0.950 to 1.046 ms while HDR and rays fell from 10.051 to 9.208 ms. In the forest, preparation rose from 3.298 to 4.499 ms while HDR and rays fell from 18.936 to 17.190 ms. Combat and forest still missed more deadlines with the new hint. Sustained 60 FPS remains unmet.

[Image and audio checks](../../results/fifth/trace-policy-images.log) list SHA-256 hashes and cmp -l offsets with octal byte pairs. The opening PCM matched exactly. All 15 cues played across the three films without dropped audio on ALSA null. Changing the hierarchy can alter traversal at coincident or nearly coincident hits. The full opening and combat endpoints differed in nine and four channel values respectively, each by one level. The forest pair matched exactly, as did forced and automatic fast-trace combat endpoints. Of six 4K apartment previews using the previous window-light protocol, only 6800 and 8000 ms differed, in one and three bytes respectively.

## Per-instance scale pigmentation

The [skinning kernel](../../engine/skinning.goose) wrote vertex color before applying the individual scale pigment. The corrected store follows the tint calculation. The environment palette uses the same component for moisture, growth or wind and is excluded from pigmentation. Both near and distant marchers receive their existing deterministic color variation.

[Matched previews](../../screenshots/fifth/scale-pigment.png) show 2add037 on the left and the corrected shader on the right. Use shots 27, 30 and 31, width 1920, quality 3, RT 3, fixed 120 frames, pass 10, sky 11900 ms, bath tick 106 and 216 marchers. [Hashes](../../results/fifth/pigment-images.log) also cover 26 and 29. Shots 3 and 48 matched byte for byte. [104 regression checks](../../results/fifth/pigment-tests.log) passed with an 8192 KiB stack.

Use the native 4K Ultra Path X3 protocol with GOOSE_GARDEN=1, GOOSE_CROWD=216, GOOSE_SKY_MS=11900, GOOSE_GPU_WINDOWS=1 and GOOSE_FRAMES=240. The [original](../../results/fifth/pigment0.log) averaged 41.27 FPS with 36.09 FPS at 1% low and P99 27.375 ms. The [corrected shader](../../results/fifth/pigment1.log) averaged 41.16 FPS with 36.29 FPS at 1% low and P99 26.885 ms. Both missed 239 deadlines.

## Shared triangle hit records

The [hit table](../../engine/hit_cache.goose) stores 32 bytes per triangle. The vertex buffer still rotates between two physical frame slots so CPU production can overlap GPU rendering. The table now keeps a static prefix and one logical dynamic range. The existing fence or queue wait in [draw submission](../../engine/vulkan.goose) completes the preceding reader before GPU writes for the next submission. Concurrent GPU frames would require separate table ownership or a new dependency.

The compute writer reads the physical vertex offset and receives an independent logical output index. [Both dynamic TLAS entries](../../engine/acceleration.goose) use the same mapping for ray queries. When caching is disabled, instance indices still address physical triangles. [Pose reuse](../../engine/skinning.goose) additionally checks the immediately preceding submitted layout. An absent, moved or changed pose cannot authorize skipping a write into a shared range. The original slot-local layout remains available with GOOSE_COMPACT_HITS=0. The default is 1 on double-buffered scenes with the hit cache enabled.

Follow the 1,657-frame combat replay and [420-frame blizzard](FOREST.md) protocols at native 3840 × 2160 Ultra Path X3 on RTX 4070, with GOOSE_GPU_WINDOWS=1 and preparation markers disabled. At 48 hares run the slot-local layout first. For 32 hares and combat run the shared layout first. All three final image pairs matched. The benefit in these runs was memory use. None established a throughput improvement.

| Scene | Hit bytes | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat, separate](../../results/fifth/compactBattle0.log) |83626688|56.55|44.05|42.67|22.115|23.455|1197|37.01|99.07|721.03|1181.35|
| [Combat, shared](../../results/fifth/compactBattle1.log) |43599552|55.92|44.97|43.92|21.795|22.790|1205|38.05|99.14|720.06|1143.16|
| [32, separate](../../results/fifth/compact32-0.log) |146091200|37.70|30.06|29.30|32.645|34.120|420|43.67|99.80|989.49|1571.79|
| [32, shared](../../results/fifth/compact32-1.log) |74831808|37.65|30.32|29.22|32.135|34.215|419|44.16|100|988.84|1503.79|
| [48, separate](../../results/fifth/compact48-0.log) |187734208|34.17|26.38|25.12|36.425|39.793|419|41.00|100|1191.45|1831.97|
| [48, shared](../../results/fifth/compact48-1.log) |95653312|33.94|25.51|23.92|37.895|41.790|420|41.78|100|1166.53|1744.16|

[107 regression checks](../../results/fifth/compact-tests.log) at an 8192 KiB stack include both frame slots, a suffix offset, layout changes, a skipped submission and an empty stream. [Endpoint hashes](../../results/fifth/compact-images.log) also cover the [full opening](../../results/fifth/compactIntro-1.log), which matched the prior traversal build in both final image and PCM. This run recorded nine cues, 77.68 FPS, 60.51 FPS at 1% low, P99 16.235 ms and three intervals above 16.67 ms. Endpoint agreement does not prove equivalence at every frame.

## Static material specialization

The [indirect draw builder](../../engine/indirect.goose) subdivides plain material runs using conservative vertex bounds. Nonnegative grain excludes skin, bark and wet film. Uniform triangle tags in (-2.49, 0.5) outside the padded soil band exclude glass, sky, inlays, terrain, foliage and lava. Mixed or unsupported packets retain their previous shaders. Run table overflow falls back to the full pipeline. Secondary ray hits still support all scene materials.

Of 1,966 static packets, 1,927 qualified before visibility culling. This changed six indirect draw runs to twelve. The [regression suite](../../results/fifth/opaque-tests.log) covers exclusions, adjacent classes and overflow. At 1920 × 1080 the two settings produced identical BMP files for shots 2, 26 and 52 in each of Hybrid, Path X3 and RT Probes. For these checks use GOOSE_PASS=10 GOOSE_SKY_MS=11900 GOOSE_SEASON_MS=30000 GOOSE_BATH_TICK=292 GOOSE_FRAMES=120 with GOOSE_SHOT and GOOSE_RT set accordingly, omitting replay and last-frame capture.

Combat replay on RTX 4070 under Xvfb at native 3840 × 2160 Ultra. Set GOOSE_RIGID_STATIC to 0 for control and 1 for specialization. The static column is the frame-weighted mean of the GPU window values, which are truncated to whole microseconds. Misses count host frames over 16.67 ms.

```sh
GOOSE_CONFIG=build/fifth/bench.cfg GOOSE_SAVE=build/fifth/bench.sav GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_GPU_WINDOWS=1 GOOSE_REPLAY=1 GOOSE_FRAMES=1657 GOOSE_CAPTURE_LAST=1 GOOSE_RIGID_STATIC=1 ./FriedGooseArena
```

| Run in order | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Static ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A control](../../results/fifth/opaqueFight0.log) |56.91|45.70|44.25|21.485|22.874|1093|7.952|16.842|39.66|99.00|762.11|1143.16|
| [A specialized](../../results/fifth/opaqueFight1.log) |57.06|46.60|45.31|21.135|22.259|1110|7.919|16.768|39.94|99.00|757.51|1143.16|
| [B specialized](../../results/fifth/opaqueBack1.log) |57.03|46.94|45.75|20.995|22.007|1144|7.887|16.804|39.63|99.07|720.96|1143.16|
| [B control](../../results/fifth/opaqueBack0.log) |56.85|45.63|44.03|21.435|22.834|1105|8.002|16.893|38.53|99.08|720.50|1143.16|

Static time and P99 improved in both pairs, but deadline misses increased by 17 and 39. The default enables specialization for the measured reduction in GPU work and long frames. These runs do not establish stable 60 FPS. All four final captures matched byte for byte with 12 pelicans defeated, zero Warden HP and 45 player HP. The comparison covers the last frame and selected stills, not every replay frame.

## GPU timing inside the effects subpass

Set GOOSE_GPU_EFFECTS=1 to enable the [window profiler](../../engine/metrics.goose) with four extra bottom-of-pipe timestamps. The [renderer](../../engine/post.goose) divides the existing draw at two triangle boundaries, preserving order. The default retains the single draw. The five intervals cover the subpass transition and bindings, flame and smoke volumes, projector beams, precipitation and render pass completion. Empty intervals still include timestamp overhead. Pipeline overlap, attachment traffic and waits can shift work across boundaries. These timings do not isolate shader ALU costs. Reflections, surface lighting and atmospheric shading in the preceding draws remain outside these intervals.

[112 checks](../../results/fifth/effect-pacing.log) include synthetic timestamp partitions for both 16 and 22 queries. Use the combat command above with GOOSE_RIGID_STATIC=1 and repeat with GOOSE_GPU_EFFECTS=1 and 0. For the other two scenes remove GOOSE_REPLAY, set GOOSE_FRAMES=120 and GOOSE_GPU_PREP=1, and add either GOOSE_RING=1 GOOSE_LIGHTS=256 or GOOSE_FOREST=2 GOOSE_HERD=32 GOOSE_STORM=1 GOOSE_SEASON_MS=90000 GOOSE_SKY_MS=11900.

Native 3840 × 2160 Ultra Path X3 on RTX 4070. Times below are GPU milliseconds averaged over 60 samples or taken from the single slowest GPU frame. Each column truncates independently to microseconds.

| Scene and GPU samples | GPU total | All effects | Transition | Gas | Beams | Precipitation | End |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Combat 661–720](../../results/fifth/effectParts1.log) |19.780|2.328|0.505|1.515|0|0|0.305|
| Combat 707 |22.110|2.639|1.032|1.356|0|0.001|0.249|
| [256 projectors 1–60](../../results/fifth/effectRing1.log) |24.308|3.054|0.587|0.001|1.950|0|0.514|
| [32 hares in snow 1–60](../../results/fifth/effectSnow1.log) |24.348|0.612|0.595|0.001|0|0.006|0.008|

The slowest combat frame spent 8.664 ms in static draws and 5.259 ms in dynamic draws. In the first snow window, dynamic draws alone took 15.566 ms. The combined effects interval would substantially overstate the cost of the snow sprites. In the circus the beams exclude illumination of opaque surfaces.

Each final BMP matched its control byte for byte. Average FPS with instrumentation off and on was 57.16 and 57.04 in [combat](../../results/fifth/effectParts0.log), 38.06 and 38.37 in the [circus](../../results/fifth/effectRing0.log), and 37.64 and 38.37 in the [blizzard](../../results/fifth/effectSnow0.log). These single pairs measure profiler behaviour and do not establish an improvement in throughput.

## Forged armor pickup

[Matched detail crops](../../screenshots/fifth/armor-loft.png) show the old blocks on the left and the new pickup on the right. [The armor](../../arena/utilities.goose) uses a hollow collar, split waist plates, overlapping shoulder shells, inset pivot washers and hex drives. The [loft generator](../../engine/surfaces.goose) differentiates each elliptical section and its sweep for smooth normals within a band. Separate bands preserve machined creases. Edge wear varies the metal color and relief strength. With smooth vanes enabled the signed position lane packs two local coordinates for the existing scratch and pit shader. The vertex shader restores them before interpolation. The small flat fittings still use their original material projection.

One 6,744-vertex bind mesh supplies up to eight rotating GPU instances. An additional 8,192 reserved vertices cost 512 KiB per skin buffer. This reservation is shared by both variants in the same binary. A CPU fallback draws the same geometry. Each pickup modulates its emissive vertices independently from 80% to 120% before ray hit records are generated. Indirect lighting depends on ray hits. These strips do not add direct point lights. Pickup locations, respawn delay and damage absorption are unchanged.

Use GOOSE_SHOT=53 GOOSE_BATH_TICK=35 GOOSE_WIDTH=1920 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_PASS=10 GOOSE_RT=3 and toggle GOOSE_FORGED_ARMOR between 0 and 1 (default). Crop 696 × 620 at (612, 257). For indirect radiance alone use pass 13 with forged armor and GOOSE_ARMOR_POWER=80 then 120. With identical geometry, 3,141 BMP bytes differed, including 321 RGB bytes in the bottom 182 rows below the armor. This tests the response to all pickup emitters together. Raster captures with GOOSE_SKIN=0 and 1 also showed the same silhouette. [116 checks](../../results/fifth/armor-tests.log) cover geometry, normals, packed coordinates, emission thresholds, pickup and combat.

### First paired combat run

Use the [static material replay](#static-material-specialization) at 3840 × 2160 Ultra Path X3 on RTX 4070, changing only GOOSE_FORGED_ARMOR. The boxes ran first. Both ended with 12 kills, zero Warden HP and 45 player HP.

| Version | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Boxes](../../results/fifth/armorFight0.log) |56.40|46.45|44.66|21.235|23.022|1198|16.967|39.39|99.11|749.16|1143.66|
| [Cuirass](../../results/fifth/armorFight1.log) |56.65|44.65|43.52|21.855|23.066|1094|16.941|38.86|99.07|721.41|1143.66|

Mean GPU time was close, while both lows declined. Reused pose vertices fell from 258,243,660 to 211,578,480 and GPU preparation rose from 1.205 to 1.280 ms. These single runs cannot establish a frame rate gain.

### Pose cache capacity with eight pickups

The combat replay peaked at 34 GPU rigs. The [pose cache](../../engine/skinning.goose) and [hit table tracking](../../engine/hit_cache.goose) now cover the first 40 jobs in fixed Goose arrays. Both output slots are invalidated on a change to any palette lane, including emission. The [117 checks](../../results/fifth/armor-cache-tests.log) exercise the last entry and both outputs. Repeat the same native 4K run with forged armor enabled and GOOSE_REUSE_LIMIT=40 (default, tested first) or 28.

| Limit | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [28](../../results/fifth/armorCache28.log) |56.70|45.66|44.50|21.265|22.503|1090|16.954|38.08|99.00|720.88|1143.66|
| [40](../../results/fifth/armorCache40.log) |56.59|46.37|44.07|21.305|22.877|1174|16.977|39.51|99.00|721.85|1143.66|

The larger cache restored reuse to 258,243,660 pose vertices and 73,622,340 hit records. Skin dispatches fell from 31,063 to 26,029. Both final BMPs matched byte for byte. Preparation averaged 1.253 versus 1.265 ms. The reduced dispatch count did not improve overall mean FPS or deadline misses in this pair.

### Strided GPU skinning for repeated equipment

GOOSE_BATCH_SKIN=3 extends the [row scheduler](../../engine/skinning.goose) to repeated meshes separated by fixed gaps. It sends output stride in triangles alongside the palette stride in the second push constant row. The count used by the final workgroup bounds check still excludes gaps. A changed stride, different mesh, overlapping output, partial triangle, cached pose or terrain barrier ends the group. Armor instances retain 6,744 vertices each and skip the 72 vertices of the next pedestal. The BLAS and raster draw order remain unchanged.

Repeat the combat replay above with GOOSE_FORGED_ARMOR=1 GOOSE_REUSE_LIMIT=40 GOOSE_GPU_PREP=1 and GOOSE_BATCH_SKIN set to 0 or 3. For snow use the [32-hare run](FOREST.md#opaque-walls-and-point-light-visibility) with the same preparation and scheduling switches. Capture-only readback was off during timing. RTX 4070, native 3840 × 2160 Ultra Path X3. Rows are in launch order.

| Scene and mode | Dispatches | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat A, 3](../../results/fifth/strideCombat3.log) |6119|56.15|44.44|42.10|21.785|23.999|1249|16.988|39.02|99.00|748.57|1143.66|
| [Combat A, 0](../../results/fifth/strideCombat0.log) |26029|56.62|45.68|44.54|21.475|22.464|1135|16.944|39.41|99.03|722.07|1143.66|
| [Combat B, 0](../../results/fifth/strideBack0.log) |26029|56.72|44.64|42.73|21.585|23.562|1152|16.892|38.64|99.10|721.16|1143.66|
| [Combat B, 3](../../results/fifth/strideBack3.log) |6119|56.73|45.53|44.37|21.545|22.600|1097|16.954|38.64|99.02|721.18|1143.66|
| [Snow, 3](../../results/fifth/strideStorm3.log) |65256|45.51|32.77|30.99|27.485|32.261|419|20.353|55.70|99.48|990.52|1504.29|
| [Snow, 0](../../results/fifth/strideStorm0.log) |134106|47.54|37.99|37.15|25.795|26.915|419|19.486|58.08|99.42|990.21|1504.29|

All paired final captures matched byte for byte. The combat runs each grouped 13,496 rows with gaps in mode 3, including warmup. Total dispatch counts include contiguous groups as well. Fewer dispatches did not consistently improve frame times. Snow was slower, so the single-mesh mode remains the default.

[118 regression checks](../../results/fifth/stride-tests.log) cover grouping, overlap, alignment, cached rows and barriers. The [GPU audit](../../tests/terrain_follow.goose) reads back vertices only in dedicated captures. Use the armor shot above with GOOSE_DIRECT_VERTICES=0 and compare modes 0 and 3. With GOOSE_ARMOR_AUDIT=1 and tick 35 the [single](../../results/fifth/strideEight10-3-53-0.log) and [grouped](../../results/fifth/strideEight10-3-53-3.log) runs checked positions and RGB for 53,952 vertices and positions for 576 pedestal vertices. With GOOSE_ARMOR_AUDIT=2 and tick 96, the normal pickup handler removed the fourth suit before capture. The [single](../../results/fifth/strideSeven10-3-53-0.log) and [grouped](../../results/fifth/strideSeven10-3-53-3.log) checks covered 47,208 remaining vertices and 504 pedestal positions. Maximum position error was 1.975 micrometres. Both image pairs matched byte for byte.

Shot 48 with GOOSE_GROUND_AUDIT=1, GOOSE_SEASON_MS=30000 and tick 292 also matched. Both [single](../../results/fifth/strideSoil10-3-48-0.log) and [grouped](../../results/fifth/strideSoil10-3-48-3.log) runs checked 693,174 ground and cover vertices with a maximum root placement error of 23 micrometres.

## GPU weapon racks

[Four pickup models](../../arena/guns.goose) share 46,248 bind vertices across eight stations. The GPU transforms each receiver about the original display pivot. Six translated barrel joints preserve the Ripper feed blocks' upright orientation. A separate joint scales the Singularity core about its center. The other two weapons use rigid transforms. Pickup state still controls which instances enter the frame. The first-person view keeps its existing recoil and hand-space projection.

The [machined surfaces](../../engine/mesh.goose) use 32-sector sleeves, recessed bores, collar shoulders, scope optics, local scratch coordinates, mounting rails, sockets and a profiled grip. The four additional rig slots reserve 49,152 more vertices, increasing each fixed skin buffer by 3 MiB. All comparison runs used the same reservation.

[Matched crops, previous models at left and revised models at right](../../screenshots/fifth/rack-comparison.png). Use GOOSE_SHOT=54 through 57, GOOSE_WIDTH=1920 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=32 GOOSE_PASS=10 GOOSE_RT=3. Toggle GOOSE_RACK_DETAIL and GOOSE_RACK_GPU together from 0 to 1. Each crop is 1316 × 750 at (302, 260) scaled to 550 pixels wide.

With detail enabled and tick 103, CPU and GPU poses gave full-frame luma PSNR of 53.40, 50.53, 55.14 and 54.10 dB in shot order. They are visually close but not byte-identical. Additional shots 55 and 57 at tick 55 rendered in modes 0, 1, 2 and 4. The [119 checks](../../results/fifth/rack-tests.log) include the transforms of 256 poses, weapon pickup, switching, ammunition and save restoration.

### Native 4K Ultra Path X3 replay

Repeat the [combat replay](#static-material-specialization) on RTX 4070 under Xvfb with GOOSE_BATCH_SKIN=0. A toggles both rack switches. B keeps GOOSE_RACK_DETAIL=1 and toggles only GOOSE_RACK_GPU. Both switches default to 1. Other mesh is the full CPU interval outside the boss mesh step. Each run ended with 12 pelicans killed, zero Warden HP and 45 player HP. The final victory screen hides racks, so use the active shots above for visual comparison.

| Run in order | Other mesh ms | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A original CPU](../../results/fifth/rackFight0.log) |4.377|55.42|43.74|43.31|22.545|23.112|1249|17.178|37.24|99.03|751.92|1146.66|
| [A detailed GPU](../../results/fifth/rackFight1.log) |3.146|54.75|43.12|42.22|22.855|23.768|1304|17.381|30.35|99.09|724.70|1146.66|
| [B detailed GPU](../../results/fifth/rackMatched1.log) |3.253|56.14|44.62|43.23|21.955|23.169|1199|17.038|31.61|99.00|723.38|1146.66|
| [B detailed CPU](../../results/fifth/rackMatched0.log) |15.677|54.82|43.65|42.26|22.215|23.775|1307|16.979|97.91|98.19|723.63|1146.66|

Pair B submitted 748,014 warmup vertices in both runs. The GPU path avoided rebuilding the detailed geometry every frame. Pair A increased warmup geometry by 79,536 vertices and reduced average FPS. The two GPU runs also show run variance. No stable 60 FPS claim follows from these results.

## Recessed pickup lighting

The previous pickup base applied the weapon's incandescent material to an entire box. For the shotgun the red channel reached 2.72 on the top face, or about 18.5 after the direct incandescent response. The new [docks](../../arena/utilities.goose) use the existing linear panel material for twelve inset diffusers. The [clipped rectangular profile](../../engine/surfaces.goose) keeps strip width constant through the corners. The chassis, grille, bevels and recessed hex fasteners remain in static geometry when an item is collected. Only the colored strips follow availability. They occupy the same 72 dynamic vertices as the two previous boxes. Pickup bounds, cooldowns and collision geometry are unchanged.

[Previous and revised stands](../../screenshots/fifth/dock-panels.png) use shots 53 and 55. Set GOOSE_DOCK_PANELS=0 for the previous geometry and 1 for the default. Use GOOSE_WIDTH=1920 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_PASS=10 GOOSE_RT=3 GOOSE_BATH_TICK=32. Crop 1326 × 740 at (297, 340) and scale each crop to 624 pixels wide. In the original 680 × 330 region at (620, 748) of shot 53, 116,130 of 224,400 pixels reached 255 in the blue channel. The revised region peaked at 248. This is an 8-bit output histogram for one view.

[120 checks](../../results/fifth/dock-tests.log) cover all seven signal colors, diffuser winding, nondegenerate triangles, bounds and material reset. The [GPU check](../../tests/terrain_follow.goose) now validates the inset distances, height, radiance tag and blue component of each armor light vertex. Repeat the preceding shot 53 armor audits with the dock option on. The [eight](../../results/fifth/dockEight10-3-53-3.log) and [seven](../../results/fifth/dockSeven10-3-53-3.log) pickup captures matched their respective single-dispatch controls byte for byte.

### Native 4K Ultra Path X3

Repeat the [combat replay](#static-material-specialization) with GOOSE_DOCK_PANELS toggled, RTX 4070 under Xvfb. The revision adds 35,280 static vertices and increases the static draw packet count from 1,966 to 2,150. Rows follow launch order.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A original](../../results/fifth/dockFight0.log) |55.36|44.69|43.00|21.805|23.356|1280|17.201|31.13|99.00|723.44|1146.66|
| [A recessed](../../results/fifth/dockFight1.log) |57.53|46.96|45.90|21.015|21.969|1036|16.686|30.78|99.00|723.90|1147.66|
| [B recessed](../../results/fifth/dockReverse1.log) |56.91|43.67|42.95|22.525|23.411|1115|16.800|30.77|99.00|724.00|1147.66|
| [B original](../../results/fifth/dockReverse0.log) |56.26|45.06|43.21|21.715|23.161|1135|17.045|30.58|99.00|725.09|1146.66|

Both pairs showed higher average FPS and fewer missed deadlines with the revised stands. P99 and both lows improved in A and regressed in B. Neither pair achieved stable 60 FPS. All runs ended with 12 pelicans killed, the Warden defeated and 45 player HP.

## Depth guard for hot-air displacement

The [camera post pass](../../engine/post.goose) attenuated a proposed displacement using one interpolated distance. A small fraction of a foreground surface in that lookup can change the distance too little to stop the warp. Attenuation also moves the final sample away from the location that was tested.

GOOSE_HEAT_FOOTPRINT=1 checks the four signed depth values at the final sampling location. If any differs from the original distance by more than 0.002 + 0.028 times distance in metres, direct and indirect lighting keep their original coordinates. This is conservative near silhouettes and can suppress distortion on steep slopes. Similar depths can still mix. The independent lava warp retains its existing signed-depth policy. GOOSE_COLD_REUSE=1 reuses the original HDR sample when both final coordinates are unchanged. Both switches default to 1. Reconstruction still uses 20 taps in Path X3 and eight in Hybrid.

### Controlled edge test

[Pass 24](../../tests/floor.goose) supplies known red and green surfaces with real raster depth and a fixed horizontal offset of 1/32 pixel. This isolates the displacement limiter from gas generation, tone mapping and denoising. Use GOOSE_SHOT=2 GOOSE_PASS=24 GOOSE_WIDTH=1280 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3. Set GOOSE_RT to 0 through 4, GOOSE_VOLUME_CHECK to 30 through 33, and GOOSE_HEAT_FOOTPRINT to 0 then 1.

The [40 captures](../../results/fifth/heatEdge-results.log) are labeled by mode, stage and guard setting. In all five modes the 1-, 4- and 32-pixel strips at a 0.6 m depth step went from 1,440 mixed pixels each to zero in the 64 × 720 test area. The coplanar control retained 1,440 mixed pixels with a peak opposite channel of 8. Its paired BMPs matched exactly. [120 other checks](../../results/fifth/heat-guard-tests.log) also passed.

[Warden at the fire boundary](../../screenshots/fifth/heat-footprint.png). Left is the original depth test and right is the new guard, with reuse enabled for both. The top row is the game and the bottom row shows displacement differences from the undistorted sample. Use shot 3 with width 1920, RT 3, sky 11900 ms, bath tick 106, passes 0 and 5, and the same fixed-step and quality options. Crop 126 × 78 at (862, 213) and enlarge 4×.

### Native 4K Ultra Path X3

Use the [combat replay](#static-material-specialization) on RTX 4070 under Xvfb. A 720-frame pilot with the depth guard enabled isolated [repeat fetch](../../results/fifth/coldCheck0.log) and [reuse](../../results/fifth/coldCheck1.log). Final captures were identical. Mean GPU post time was 1.483 and 1.432 ms respectively, while P99 rose from 22.185 to 23.115 ms.

The full 1,657-frame pairs toggle both switches together. Rows follow launch order.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A guarded](../../results/fifth/heatSafe1.log) |57.45|46.69|44.17|20.895|22.937|1074|1.374|16.656|32.33|99.00|724.73|1147.66|
| [A original](../../results/fifth/heatSafe0.log) |57.23|46.47|45.22|21.125|22.120|1077|1.353|16.767|32.20|99.00|725.19|1147.66|
| [B original](../../results/fifth/heatReturn0.log) |57.41|46.96|45.42|20.895|22.064|1097|1.404|16.669|32.48|99.00|724.56|1147.66|
| [B guarded](../../results/fifth/heatReturn1.log) |57.34|46.87|45.81|21.035|21.930|1076|1.343|16.708|32.25|99.00|724.75|1147.66|

Each replay ended with 12 pelicans killed, zero Warden HP and 45 player HP. The direction of the post time and mean FPS differences changed between pairs. These runs show the edge correction at similar cost without demonstrating a sustained throughput gain or stable 60 FPS.

## Directional anti-aliasing for direct lighting

The [post shader](../../engine/post.goose) compares four axial neighbors to the direct HDR sample. It uses the smaller of the two second differences to keep straight features sharp. A fifth lookup toward the stronger contrast on each axis distinguishes a continuing surface from a one-pixel diagonal. Each RGB difference has a shared gain, with its largest absolute component bounded at one. This limits the influence of a bright emitter. Zero-depth HUD neighbors contribute no correction. The filter uses the current frame at native resolution. GOOSE_AXIAL_AA=0 restores the previous diagonal filter and 1 selects the new default. The off setting bypasses both.

[Warden](../../screenshots/fifth/aa-warden.png) and [Ripper](../../screenshots/fifth/aa-ripper.png) show the previous filter on the left. Use GOOSE_WIDTH=1920 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106 GOOSE_PASS=0 GOOSE_RT=3. Crop shot 3 at (827,245) to 260 × 182 and enlarge 2×. Crop shot 55 at (1010,397) to 206 × 148 and enlarge 3×. Shot 3 with quality 0 matched byte for byte between both settings.

### Coverage checks

[Pass 25](../../tests/floor.goose) isolates direct-light filtering before tone mapping, indirect light and bloom. Use shot 2 at 1280 × 720, quality 3, 120 fixed frames, null audio, GOOSE_PASS=25 and GOOSE_VOLUME_CHECK set to each stage below. Repeat with GOOSE_RT from 0 to 4 and GOOSE_AXIAL_AA off and on. The [70 measurements](../../results/fifth/aa-corners.log) agree across modes. The [CPU regression suite](../../results/fifth/aa-tests.log) also passed.

| Stage | Feature | Mixed pixels before / after | Peak minority channel before / after |
|---|---|---:|---:|
| 30, 33 | Vertical 1 px, depth step or coplanar |384 / 0|33 / 0|
| 31, 32 | Vertical 4 or 32 px |512 / 0|14 / 0|
| 40 | Horizontal 1 px |384 / 0|33 / 0|
| 39 | Edge with slope 1:4 |320 / 64|21 / 76|
| 41 | Diagonal 1 px |634 / 382|31 / 31|

On the [sloped control](../../screenshots/fifth/aa-slope.png) stronger mixing at individual corners is intentional. The integral of horizontal red coverage in each pixel equals coverage at the row center for this particular slope and alignment. The sum of absolute 8-bit red errors over the central 128 × 128 region fell from 7,328 to 3,264. This result is specific to the test geometry. Some stair steps remain on curved silhouettes and these stills do not quantify temporal aliasing.

### Combat timing

Run the [combat replay](#static-material-specialization) at native 3840 × 2160 Ultra Path X3 on RTX 4070 under Xvfb. Toggle only GOOSE_AXIAL_AA. Both runs ended with 12 kills, zero Warden HP and 45 player HP. An interrupted pilot on an earlier shader was excluded.

| Run in order | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Directional](../../results/fifth/aaFinal1.log) |55.69|44.54|43.19|22.075|23.224|1168|1.501|17.063|31.92|99.00|752.50|1147.66|
| [Previous](../../results/fifth/aaFinal0.log) |55.81|44.19|42.94|22.185|23.521|1217|1.494|17.035|32.19|99.00|725.01|1147.66|

Post time increased by 0.007 ms in this pair. Neither run met the sustained 60 FPS target.

## Subpixel camera motion and edge coverage

[The directional filter](../../engine/post.goose) can now follow a one-sided contrast step by two pixels along its tangent. It checks both ends and the opposite material one row away before applying up to 1/8 of the matching difference. This last check protects short steps. The extra three reads are conditional. Rendering uses no previous-frame color. Set GOOSE_AXIAL_AA=1 and toggle GOOSE_AA_REACH between 0 and 1 (default).

[The motion test](../../tests/floor.goose) uses pass 25 and stages 42–45. The camera moves sideways by 1/8 of a pixel per frame at the foreground plane. For each of 17 frames the test integrates the exact area on the red side of the projected line for every pixel of a central 128 × 128 crop. Spatial error is the absolute red-channel error summed across a row and averaged over rows and frames. Temporal error is the RMS of changes in signed residual over all pixels and 16 intervals. This subtracts the intended motion. Values are in 8-bit channel units. Only the diagnostic stores previous errors, in a fixed Goose array.

Use GOOSE_SHOT=2 GOOSE_PASS=25 GOOSE_WIDTH=1280 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3, GOOSE_RT=0 through 4 and GOOSE_VOLUME_CHECK set to each stage. The diagnostic stops after frame 16. The [40 runs](../../results/fifth/aa-motion.log) gave the same results across modes. File labels list mode, stage and reach setting.

| Stage | Horizontal shift per row | Spatial before | Spatial after | Temporal before | Temporal after |
|---|---:|---:|---:|---:|---:|
| 42 | 1/4 |30.281|20.119|3.592|3.061|
| 43 | −1/4 |30.281|20.119|3.592|3.061|
| 44 | 1/8 |44.625|36.625|3.627|2.755|
| 45 | 1/2 |33.832|33.832|4.131|4.131|

Peak temporal error stayed at 70.125 in every case. The results describe controlled slopes, not every moving silhouette. In the static [stage 39 crop](../../screenshots/fifth/aa-tangent.png), red coverage error fell from 3,264 to 1,232. Stages 30–33 and 40 retained zero mixed pixels. The single-pixel diagonal in stage 41 retained a peak minority channel of 31. See the [Warden comparison](../../screenshots/fifth/aa-tangent-warden.png) using the preceding shot 3 crop, with reach disabled on the left. [120 other regression checks](../../results/fifth/aa-motion-tests.log) passed.

Run the [combat replay](#static-material-specialization) at native 3840 × 2160 Ultra Path X3 on RTX 4070 under Xvfb with GOOSE_AA_REACH=0 then 1. Both runs ended with 12 kills, zero Warden HP and 45 player HP.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | Post ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Short](../../results/fifth/tangentFight0.log) |57.29|46.55|45.56|21.105|22.031|1147|1.404|16.739|32.68|99.00|724.82|1147.66|
| [Extended](../../results/fifth/tangentFight1.log) |57.51|45.11|43.01|21.575|23.327|1001|1.344|16.712|30.94|99.03|753.77|1147.66|

There were fewer deadline misses but both lows and P99 regressed. One pair does not establish a performance gain or stable 60 FPS.

## Short glass gaps and terminal hit reuse

The [glass traversal](../../engine/glass.goose) previously walked sheets with a 5 mm minimum distance while the following [shading query](../../engine/paths.goose) used 80 micrometres. A second sheet inside that gap could be skipped during absorption and then shaded as the terminal object. The stack now uses the same lower bound as its outgoing ray. Both use the same normalized direction, exit point, solid mask and 88 m upper bound.

When the stack reaches a solid, it retains the triangle record index and distance in shader-local values. The transmission iteration consumes them without repeating the closest-hit query. Reflection still traces independently. At the eight-sheet limit there is no saved solid, so traversal resumes normally. A miss still uses the background. Later bounces, liquid and probe rays keep their existing budgets. No history is shared between pixels or frames.

GOOSE_PANE_CONTACT=0 restores the 5 mm stack minimum. GOOSE_PANE_REUSE=0 forces the second query. Both default to 1. Reuse is disabled automatically for incompatible minima. The [GPU controls](../../tests/floor.goose) use the preceding parallel glass protocol with stages 17–21 and 46–48. Set GOOSE_PASS=13, GOOSE_SHOT=2, GOOSE_WIDTH=1280, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_QUALITY=3, GOOSE_AUDIO=null. Use GOOSE_RT=2 and 3, GOOSE_HIT_CACHE=0 and 1, and toggle reuse with contact enabled.

| Stage | Gap after the front slab | Center RGB, both ray modes |
|---|---:|---|
| 46 | 0.7 mm |17, 132, 0|
| 47 | 6 mm |17, 132, 0|
| 48 | 40 micrometres |17, 142, 0|

The [readings](../../results/fifth/slab-optical.log) include the deliberately failing legacy stage 46 (exit 239). Hybrid returned 29, 16, 24 and Path X3 returned 29, 158, 24. With contact enabled the first two gaps match the two-sheet reference. Stage 48 is a negative control below the numerical offset and still returns the one-sheet value. This remains a limitation for very small separations.

All [42 paired BMPs](../../results/fifth/slab-equality.log) matched byte for byte with reuse off and on. Raw and Check denote the two triangle storage paths. World covers shots 3, 23, 26, 32 and 44 in both modes at width 1920, pass 10, sky 11900 and bath tick 106. [120 other checks](../../results/fifth/slab-contact-tests.log) passed.

### Native 4K Ultra Path X3

Repeat the [combat replay](#static-material-specialization) and the [216-marcher run](#per-instance-scale-pigmentation) on RTX 4070 under Xvfb. Keep contact enabled and toggle only reuse. The garden used 240 measured frames and combat used 1,657. Rows follow launch order.

| Scene | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Garden repeat](../../results/fifth/slabGarden0.log) |40.40|35.30|35.29|28.315|28.331|239|17.873|22.992|53.14|99.00|768.85|1147.66|
| [Garden reuse](../../results/fifth/slabGarden1.log) |41.16|35.93|35.67|27.575|28.027|239|17.904|22.681|53.43|99.00|768.46|1147.66|
| [Combat reuse](../../results/fifth/slabCombat1.log) |57.28|46.36|44.44|21.175|22.606|1120|13.231|16.689|32.63|99.00|723.97|1147.66|
| [Combat repeat](../../results/fifth/slabCombat0.log) |57.39|46.84|45.76|21.025|21.965|1046|13.275|16.711|32.37|99.00|724.47|1147.66|

Both 4K endpoint pairs matched byte for byte. Combat ended with 12 kills, zero Warden HP and 45 player HP. Mean HDR and ray time rose slightly in the garden and declined slightly in combat. These individual pairs do not demonstrate a general speedup or stable 60 FPS.

## Visibility at the glass exit plane

The [parallel slab calculation](../../engine/glass.goose) advances the transmission origin through the thickness of the material. The next sheet or receiver can start immediately beyond this position. GOOSE_FLUSH_PANES=1 (default) starts the query there with zero additional exclusion distance. This applies to stack traversal, the fresh query at the eight-sheet limit and the reference path with hit reuse disabled. Both contact options must be active. Camera reflection and later bounces retain their original numerical bias. [Hit selection](../../engine/paths.goose) now reserves a negative distance for an absent result so that a reported zero-distance intersection remains valid.

### Optical controls

Use the [short glass gap protocol](#short-glass-gaps-and-terminal-hit-reuse) with GOOSE_PANE_CONTACT=1 GOOSE_CONTACT_REFLECTIONS=1 and stages 48 through 52. With GOOSE_FLUSH_PANES=0 the previous 80 micrometre exclusion applies. [Recorded center RGB](../../results/fifth/exit-optics.log) agreed between Hybrid and Path X3.

| Stage | Geometry | Previous | Exit plane |
|---|---|---|---|
| 48 | Second pane 40 µm beyond exit |17, 142, 0|17, 132, 0|
| 49 | Second pane 4 µm beyond exit |17, 142, 0|17, 132, 0|
| 50 | Blue surface 40 µm beyond one pane |17, 142, 0|17, 0, 201|
| 51 | Blue surface 40 µm beyond eight panes |17, 84, 0|17, 0, 119|
| 52 | Blue surface 40 µm inside first pane |17, 142, 0|17, 142, 0|

Cache and Raw in the log toggle both GOOSE_HIT_CACHE and GOOSE_PANE_REUSE together. Their 20 full-image pairs matched byte for byte. Near toggles only GOOSE_PANE_REUSE with the new exit interval and hit cache enabled. All 12 Path X3 pairs matched across stages 17–21 and 46–52. [120 other checks](../../results/fifth/exit-tests.log) passed. The smallest verified positive gap is 4 µm near the center of this test setup. Float precision, grazing angles, coincident geometry and the assumed slab thickness still limit accuracy. This test does not guarantee resolution of arbitrary gaps throughout a large world.

### Native 4K Ultra Path X3

Repeat the preceding garden and combat benchmarks with reuse enabled and toggle only GOOSE_FLUSH_PANES. RTX 4070 under Xvfb with 216 marchers for the 240-frame garden run and 1,657 measured frames for combat.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | HDR and rays ms | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Garden exit](../../results/fifth/exitGarden1.log) |40.07|35.33|35.13|28.205|28.464|239|18.185|23.297|51.26|99.31|760.77|1147.66|
| [Garden previous](../../results/fifth/exitGarden0.log) |40.04|34.91|33.80|28.045|29.580|239|18.272|23.350|50.53|99.18|769.18|1147.66|
| [Combat previous](../../results/fifth/exitCombat0.log) |57.20|46.16|44.54|21.175|22.625|1087|13.245|16.731|32.55|99.00|725.53|1147.66|
| [Combat exit](../../results/fifth/exitCombat1.log) |57.16|44.85|43.30|21.705|23.257|1043|13.359|16.805|32.30|99.00|724.15|1147.66|

The garden endpoints differed in 12 bytes across five pixels. The combat endpoints were identical, with 12 kills, zero Warden HP and 45 player HP. Mean rates were close, but the combat lows and P99 regressed despite fewer missed deadlines. These runs do not establish stable 60 FPS.

## Joint bottom-level acceleration builds

The [Vulkan submission](../../engine/acceleration.goose) groups the changing triangle prefix, optional volatile suffix and procedural flame bounds in one build command. Their scratch regions are disjoint, aligned to 4096 bytes and sized using the device's build requirements, including updates on the prefix. The static scene and top-level build still run separately with barriers. No vertex or sample is discarded. GOOSE_JOIN_BLAS=0 restores serial submission. The default is 1.

[121 checks](../../results/fifth/join-tests.log) include scratch offsets and alignment. Matched BMPs at width 1920, quality 3, RT 3, pass 10, fixed 120 frames, sky 11900 and bath tick 106 included shots 3, 9, 18, 21, 22, 23, 34 and 48. A serial control launch of shot 34 failed with SIGSEGV during startup at an 8 MiB stack limit. A repeat at 8 MiB and the additional 16 MiB captures completed. No usable stack trace established the cause.

### Combat timing

Use the [combat replay](#static-material-specialization) at native 4K Ultra Path X3 under Xvfb on RTX 4070 with GOOSE_GPU_PREP=1. The first pair used the parent revision with GOOSE_REFIT=4 then 8. The second pair used automatic scheduling and toggled only GOOSE_JOIN_BLAS. The larger interval cut measured builds from 507 to 327 but increased HDR and ray time from 13.313 to 13.457 ms. The interval policy remains unchanged.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Interval 4](../../results/fifth/periodTest4.log) |56.59|45.68|43.97|21.485|23.041|1092|16.875|33.21|99.00|724.61|1147.66|
| [Interval 8](../../results/fifth/periodTest8.log) |56.35|45.27|43.93|21.695|22.976|1152|16.966|32.56|99.00|725.33|1147.66|
| [Joint](../../results/fifth/joinCombat1.log) |56.55|45.37|43.87|21.595|22.795|1144|16.891|30.78|99.00|725.83|1148.22|
| [Serial](../../results/fifth/joinCombat0.log) |55.87|44.48|42.94|21.765|23.525|1168|17.074|31.63|99.00|725.08|1147.66|

Joint submission removed 2,727 command calls including warmup and increased scratch space by 576,512 bytes. Mean GPU preparation time fell from 1.816 to 1.632 ms on 507 builds and from 1.101 to 0.910 ms on 1,150 refits. The slowest GPU frame was a rebuild in the serial run and the first refit in the joint run. Effects consumed 3.534 and 3.835 ms respectively. The [profiler](../../engine/metrics.goose) reports combined bottom-level time for grouped submissions because individual overlapping costs cannot be inferred. Both paired final images matched exactly. All runs ended with 12 kills, zero Warden HP and 45 player HP. These are single pairs and none sustained 60 FPS.

## Suspended fabric in the apartment

The [hanging sheet generator](../../engine/fabric.goose) builds each panel from 60 × 24 cells. Seven fixed pins support each gathered top edge. A traveling lateral displacement increases toward the hem. A projection step limits lateral motion and solves the vertical drop to keep each vertical segment at its rest length before the room warp. The [window hardware](../../arena/apartment.goose) follows the room deformation through the existing GPU cache. The [fabric shader](../../engine/light.goose) uses local material coordinates and attenuates fine threads with projected footprint. An estimate of visible sky across each fold modulates ambient fill. Direct lights keep their own visibility tests. The motion is procedural with vertical length constraints. There is no full cloth collision or horizontal stretch solver.

[Matched crops](../../screenshots/fifth/suspended-panels.png) show the former strips on the left. The top pair uses film 2 at 8,000 ms and the bottom film 1 at 14,300 ms. Set GOOSE_FILM and GOOSE_CUE with GOOSE_SHOT=15 GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_SKY_MS=11900 and GOOSE_PINNED_DRAPES=0 or 1 (default). Crop 1230 × 1130 at (2260,235) and scale to 530 pixels wide. Also checked film 1 at 2,700 ms and film 2 at 11,000 ms. The distorted room rendered in all five modes. At width 1920, toggling the entire GOOSE_WARP_CACHE path at 14,300 ms produced 46.83 dB luma PSNR between CPU and GPU deformation.

[123 regression checks](../../results/fifth/fold-tests.log) include 108,336 vertical segments over 37 timestamps, fixed pins, clearance from the window sill and floor, normals and two horizon controls. See [FG-GE-013](COMPILER_ISSUES.md#fg-ge-013-follow-up--suspended-fabric) for the slice assignment limitation.

### Native 4K Ultra Path X3

RTX 4070 under Xvfb, null audio, seven threads. Use GOOSE_CONFIG=build/fifth/bench.cfg GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_THREADS=7 GOOSE_GPU_WINDOWS=1 GOOSE_CAPTURE_LAST=1 GOOSE_RECORD=build/movie.pcm. Set GOOSE_FILM=1 GOOSE_FRAMES=1050 for the apartment excerpt or GOOSE_FILM=2 GOOSE_FRAMES=751 for the victory ending. The first 30 frames are warmup. [PCM hashes](../../results/fifth/fold-audio.log) match across variants, with five and three narrated cues respectively.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Initial strips](../../results/fifth/foldIntro0.log) |77.33|61.75|61.25|15.995|16.328|0|12.103|76.00|98.92|770.10|1148.22|
| [Uncached prototype](../../results/fifth/foldIntro1.log) |56.52|43.25|41.68|22.695|24.328|773|11.838|101.47|75.64|723.55|1148.22|
| [Opening, panels](../../results/fifth/foldCached1.log) |74.91|59.55|58.49|16.605|17.177|8|12.432|80.28|99.01|722.99|1148.22|
| [Opening, strips](../../results/fifth/foldCached0.log) |77.75|61.50|60.11|16.045|16.685|1|12.001|54.35|99.00|722.69|1148.22|
| [Victory, strips](../../results/fifth/foldEscape0.log) |85.75|66.25|64.23|14.795|15.568|0|10.862|42.07|99.00|723.86|1148.22|
| [Victory, panels](../../results/fifth/foldEscape1.log) |83.58|61.80|60.18|15.555|16.615|0|11.132|62.74|99.00|722.84|1148.22|

The initial prototype repeated transforms for every incident triangle. Two rolling rows now retain transformed positions and normals for the blanket and hanging panels. The CPU geometry interval labeled Boss mesh during the opening fell from 16.980 to 9.654 ms at the same 572,019 warmup vertices. The final control also uses the blanket cache. The revised panels still cost time versus the simple strips. The opening excerpt missed eight deadlines and does not cover the full prologue.

## Parallel cinematic fabric

[Apartment geometry](../../arena/apartment.goose) reuses the three existing [pose workers](../../arena/visitors.goose) while the camera is inside the apartment. One builds the 21,240 blanket vertices. The other two build 8,640 curtain vertices each. The main thread reserves output ranges in the original order. Each worker waits for its destination before uploading and signals completion before the room transform changes. The same workers are available for the bath visitors at the end of the opening. No additional threads or driver buffers are allocated.

[Fabric emission](../../engine/fabric.goose) writes to a bounded, worker-local Goose slice with explicit colors. A missing worker uses the serial 4,096-vertex page. The default is GOOSE_PARALLEL_FABRIC=1. Use 0 for serial fabric with the other workers unchanged. [124 checks](../../results/fifth/fabric-workers-tests.log) include output sentinels, triangle order, RGB, job sizes, hanging lengths, skips and narration.

[Capture hashes](../../results/fifth/fabric-workers-hashes.log) cover the opening at 14,300 ms and victory at 8,000 ms using the preceding suspended fabric protocol. Both 4K views at GOOSE_THREADS=1, 4, 5 and 7 matched cc97b6a byte for byte. These configurations used zero through three pose workers. The full opening recordings and the first gameplay frames also matched the parent revision.

### Complete opening and victory

Under Xvfb on RTX 4070, use GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_THREADS=7 GOOSE_GPU_PREP=1 GOOSE_GPU_EFFECTS=1 GOOSE_CAPTURE_LAST=1 GOOSE_RECORD=build/movie.pcm. Use GOOSE_FILM=1 GOOSE_FRAMES=2491 for the opening through entry to exploration and GOOSE_FILM=2 GOOSE_FRAMES=751 for victory. The first 30 frames are warmup. The main-thread column is the interval labeled Boss mesh in the log, averaged over the full run including scenes without fabric. CPU utilization covers all threads.

| Run | Main thread ms | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening parent](../../results/fifth/openingBefore1.log) |4.852|79.10|60.59|58.81|16.215|17.080|6|11.872|53.33|99.02|726.34|1148.22|
| [Opening parallel](../../results/fifth/fabricFull1.log) |2.280|78.96|59.79|55.39|16.225|20.176|11|11.892|60.53|99.00|726.19|1148.22|
| [Opening serial](../../results/fifth/fabricFull0.log) |4.909|78.30|59.68|57.35|16.495|17.712|10|11.996|52.97|99.00|727.33|1148.22|
| [Victory serial](../../results/fifth/fabricVictory0.log) |6.293|84.13|65.31|62.80|15.095|15.921|0|11.122|62.69|99.00|723.36|1148.22|
| [Victory parallel](../../results/fifth/fabricVictory1.log) |2.516|83.46|63.61|62.47|15.535|16.006|0|11.152|75.43|99.00|724.23|1148.22|

The opening executed 3,240 fabric jobs and victory executed 1,620. The parallel runs freed main-thread time but increased total CPU use. No consistent overall FPS gain was measured. The longest interval in the parallel opening was sample 2,491, the transition to gameplay. Both victory runs met the frame budget. All nine opening and three victory cues played with zero audio drops. The victory recordings and paired endpoint images also matched byte for byte.

## Opening handoff to exploration

The [last 1.55 seconds](../../arena/film.goose) previously used a different emitter and omitted the first quest speaker, equipment and other world geometry. At 40.45 seconds the camera is fully faded. The game now [initializes the new run](../../arena/menu.goose) once at that cut, then draws the same scene as gameplay while keeping the cinematic controls, timeline and subtitles. Input capture, the initial save and gameplay activation still wait until the film ends. An early skip initializes and activates immediately. A late skip activates the prepared state. GOOSE_STAGE_ARRIVAL=0 restores the previous timing and simplified view.

[Before and after](../../screenshots/fifth/bath-handoff.png) at 41.98 seconds. Use GOOSE_SHOT=15 GOOSE_FILM=1 GOOSE_CUE=41980 GOOSE_WIDTH=1920 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_SKY_MS=11900. [125 checks](../../results/fifth/arrival-tests.log) cover progress reset, the pre-control state, ordinary completion, both skip paths and exploration checkpoints.

Repeat the preceding parallel fabric protocol with GOOSE_PARALLEL_FABRIC=1 and GOOSE_STAGE_ARRIVAL=0 or 1. Pair A uses 2,491 measured frames through the first gameplay frame. B uses 2,551 frames including one more second. The transition columns report individual host intervals for sample 2,398 and sample 2,491. Benchmark mode suppresses checkpoint disk writes. Runs used Xvfb on RTX 4070, native 3840 × 2160 Ultra Path X3.

| Run in order | Cut ms | Control handoff ms | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A previous](../../results/fifth/arrivalRun0.log) | — |19.471|79.91|61.16|56.60|15.985|19.471|2|11.840|59.19|99.03|725.42|1148.22|
| [A staged](../../results/fifth/arrivalRun1.log) |14.327|14.689|80.41|62.03|60.10|15.815|16.711|1|11.765|61.21|98.84|726.89|1148.22|
| [B staged](../../results/fifth/arrivalBack1.log) |17.001|17.106|79.97|61.28|57.80|15.885|17.762|5|11.730|67.33|98.67|725.33|1148.22|
| [B previous](../../results/fifth/arrivalBack0.log) | — |19.864|80.25|62.06|56.49|15.585|19.864|1|11.802|65.64|99.00|727.17|1148.22|

Both handoff intervals improved. Pair B still exceeded 16.67 ms during staging and handoff, and had more misses overall. All four runs reached peaceful exploration with 100 HP, nine cues and no dropped audio frames. [PCM recordings](../../results/fifth/arrival-hashes.log) matched within each pair. The first gameplay captures differed in 99 bytes (96.95 dB luma PSNR). One second later the captures were byte-identical.

## Single-write CPU rigid vertices

The [smooth vertex emitter](../../engine/mesh.goose) applies the selected joint's rotation and translation before writing a CPU-posed vertex. It avoids overwriting intermediate coordinates, material attributes and normals. It retains the previous normal normalization including zero-length inputs. Binding, hand-space geometry, silhouettes and pane tracking keep their existing paths. GOOSE_RIGID_STREAM=0 disables this shortcut. The default is 1.

[126 checks](../../results/fifth/rigid-stream-tests.log) include all twelve vertex fields for 128 transforms. [Paired image and audio hashes](../../results/fifth/rigid-stream-hashes.log) matched exactly. For dialogue captures use shot 17 with GOOSE_ORACLE=1 through 7, pass 0. For the six portal views use shots 39–44 with GOOSE_SKIN=0, pass 10. Use width 1920, fixed 120 frames, quality 3, RT 3, sky 11900, bath tick 106 and null audio.

Repeat pair B of the [opening handoff](#opening-handoff-to-exploration) with staging enabled. For the baths use GOOSE_BATH=1 GOOSE_FRAMES=420 GOOSE_GPU_WINDOWS=1 in place of film, recording and detailed GPU timing options. Native 3840 × 2160 Ultra Path X3 on RTX 4070 under Xvfb.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening single write](../../results/fifth/arrivalMesh1.log) |79.97|60.37|58.07|16.125|17.334|8|11.779|64.28|99.00|725.77|1148.22|
| [Opening control](../../results/fifth/arrivalMesh0.log) |80.29|60.03|54.79|16.005|19.070|8|11.783|64.19|99.00|726.09|1148.22|
| [Baths control](../../results/fifth/bathRig0.log) |73.38|58.89|58.30|16.825|17.152|5|12.036|194.31|97.81|726.91|1148.22|
| [Baths single write](../../results/fifth/bathRig1.log) |74.77|59.39|58.45|16.685|17.107|5|12.091|194.72|95.42|726.75|1148.22|

The baths CPU interval labeled Other mesh fell from 12.007 to 11.372 ms. The handoff took 15.551 versus 16.599 ms and the earlier cut took 14.727 versus 12.270 ms. Both recordings contained nine narrated cues with zero dropped audio frames. Deadline misses remained unchanged in both pairs. These single runs do not establish stable 60 FPS.

## Reusing transformed character vertices

The [rig emitter](../../engine/rig.goose) can copy the 12 final scalar attributes of a shared corner within the same pose. Consecutive limb bands use the preceding ring. [Head triangles](../../arena/visitors.goose) reference the two rolling rings and [ovals](../../engine/mesh.goose) reuse corners within each latitude band. The serial path can read a recent vertex across the 4,096-vertex page boundary before its slot is overwritten. No vertex is reused across frames, poses or materials. Primitive order, normals, animation, geometry counts and ray inputs stay intact.

GOOSE_POSE_CORNERS=1 enables this path. GOOSE_POSE_SPACING=1 places the three worker counters 128 bytes apart to reduce cache line contention. Both default to 1. In the logs the final digit is 0 for neither change, 1 for corners only, 2 for spacing only and 3 for both. [127 checks](../../results/fifth/pose-corner-tests.log) include all attributes of 1,716 consecutive head, oval and limb vertices plus a backward reference across a serial page wrap.

### Bath measurements

Use GOOSE_BATH=1 GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=420 GOOSE_GPU_WINDOWS=1 GOOSE_CAPTURE_LAST=1 under Xvfb on RTX 4070 with the default three pose workers. The CPU interval labeled Other mesh includes waiting for the visitors. CPU utilization covers multiple threads. Only the order of the four variants changed between series.

| Run | Other mesh ms | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | CPU % | GPU % | GPU command ms | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [A0](../../results/fifth/poseTrialA0.log) |11.563|73.40|59.75|57.53|16.315|17.382|2|193.42|97.22|12.215|727.78|1148.22|
| [A1](../../results/fifth/poseTrialA1.log) |9.130|74.90|62.77|61.77|15.715|16.187|0|148.54|99.00|12.539|727.17|1148.22|
| [A2](../../results/fifth/poseTrialA2.log) |10.581|75.12|65.28|64.35|15.145|15.538|0|174.59|98.61|12.420|726.71|1148.22|
| [A3](../../results/fifth/poseTrialA3.log) |8.223|75.45|65.18|64.92|15.285|15.401|0|126.73|99.00|12.562|727.26|1148.22|
| [B3](../../results/fifth/poseTrialB3.log) |8.284|73.40|62.73|62.56|15.875|15.982|0|123.50|99.00|12.709|727.30|1148.22|
| [B2](../../results/fifth/poseTrialB2.log) |10.508|75.22|62.12|61.31|15.865|16.308|0|174.26|98.80|12.372|726.68|1148.22|
| [B1](../../results/fifth/poseTrialB1.log) |8.972|75.70|65.10|62.27|14.955|16.058|0|145.86|99.00|12.475|726.82|1148.22|
| [B0](../../results/fifth/poseTrialB0.log) |12.673|69.69|58.44|57.21|16.915|17.477|11|204.34|92.69|12.051|726.96|1148.22|

All eight final frames contained 876,900 vertices and matched byte for byte. Both changes reduced CPU work together, though the combined variant did not always have the highest FPS. Shots 18, 19, 21, 22 and 23 also matched at width 1920, quality 3, RT 3, pass 10, fixed 120 frames, sky 11900 and bath tick 106 with GOOSE_THREADS=1 and 7 and both switches off and on.

[Hashes](../../results/fifth/pose-corner-hashes.log) cover the stills, bath endpoints and full opening plus one second of gameplay. Repeat the [opening pair B](#opening-handoff-to-exploration) with staging and rigid streaming enabled and toggle both pose switches together. [Enabled](../../results/fifth/poseFilm1.log) ran first, followed by [disabled](../../results/fifth/poseFilm0.log). The geometry portion of the handoff fell from 11.688 to 8.079 ms and the host interval from 16.448 to 15.762 ms. Average FPS was 78.29 versus 78.31 and deadline misses were seven versus nine. Both runs retained all nine narration cues with byte-identical PCM and final images. The zero-miss result applies to the two short bath runs, not to the full prologue.

## Continuous eyes and eyelids

The previous bath characters used separate ellipsoids for the eye, iris, pupil and highlight. At full closure the lid mesh still exposed parts of the eye. The [eye patch](../../engine/rig.goose) partitions one convex surface into a lower lid, exposed cornea and upper lid. Shared boundaries meet at the same positions throughout the blink. At full closure the exposed rows are omitted. Analytic normals account for the lateral slope and depth shear. The [attendants](../../arena/visitors.goose) track the camera in each head's local frame with bounded horizontal and vertical offsets.

The [iris shader](../../engine/organic.goose) uses two periodic angular fields and reduces fine fiber contrast with projected footprint. The two interpolated coordinates occupy a subset of the existing smooth wet-film range. [Lighting](../../engine/light.goose) uses a dielectric reflectance of 0.026 at normal incidence. Reflections follow scene lighting in the available reflection paths. Secondary hits use a coarser vertex pigment. This is a surface approximation without a refractive lens or internal eye volume.

[Open, half closed and fully closed](../../screenshots/fifth/eye-closure.png), previous at left and revised at right. Use GOOSE_SHOT=19 GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_PASS=10 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_QUALITY=3 GOOSE_AUDIO=null GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106. Set GOOSE_BLINK_PERCENT to 0, 50 or 100 for these captures only, and GOOSE_EYE_PATCH to 0 or 1 (default). Crop 574 × 326 at (1610,697). The open pose was also captured at width 1920 in the other four modes and in Path X3 without hit caching.

[128 checks](../../results/fifth/iris-tests.log) cover row ordering and normal orthogonality at 101 blink phases. Twelve sampled meshes include 99% and full closure, material bounds, shared edges and exact output with and without corner reuse.

### Native 4K Ultra Path X3

Repeat the [bath measurements](#bath-measurements) and [combat replay](#static-material-specialization) with GOOSE_EYE_PATCH as the only switch in each pair. The blink override is absent. The baths use 420 measured frames and combat uses 1,657. The revised bath mesh eliminates overlapping parts and emitted 870,036 warmup vertices versus 876,756 previously. No change was made to resolution or path depth.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Baths previous](../../results/fifth/irisBath0.log) |72.92|62.05|60.63|15.835|16.491|0|12.873|125.52|99.00|773.56|1148.22|
| [Baths patch](../../results/fifth/irisBath1.log) |74.33|63.55|62.62|15.625|15.968|0|12.736|125.40|99.00|770.88|1148.22|
| [Combat patch](../../results/fifth/irisCombat1.log) |57.11|47.51|45.51|20.635|22.050|1136|16.714|32.49|99.00|724.39|1148.22|
| [Combat previous](../../results/fifth/irisCombat0.log) |57.29|46.04|43.80|21.335|23.182|1084|16.652|32.75|99.00|723.21|1148.22|

The 50% blink frame matched byte for byte with GOOSE_THREADS=1 and 7. Both combat replays ended with 12 kills, zero Warden HP, 45 player HP and the same final BMP. Combat had more deadline misses despite improved lows. The bath result applies only to the measured view and duration.

## Exact SPIR-V constant storage

The [assembler](../../engine/shaders.goose) formerly reserved 4,096 words before every function for up to 1,024 float literals. The new packer checks the size including the actual number of unique literals, shifts the function body backward from its end to avoid overwriting unread instructions and writes the constants into the gap. It retains the same literal IDs and instruction order. Graphics, indirect drawing, probe updates, skeletal animation and the ray hit cache share this path. The buffer remains 73,728 words. The 1,024-literal limit and the separate ID limit still apply.

The [largest tested uncached module](../../results/fifth/pack-uncached.log) used 72,260 words, leaving 1,468 words of working capacity instead of 192 under the previous reservation. This changes temporary space during generation, not the size of the SPIR-V passed to Vulkan. [129 checks](../../results/fifth/pack-tests.log) include exact capacity, duplicate constants, overlapping copies, a guard word and overflow rejection.

[Six paired BMP hashes](../../results/fifth/pack-images.log) matched 45b2e1b. Use the continuous eye shot 19 protocol with blink 0 at width 1920 and GOOSE_HIT_CACHE=0 in modes 0–4, then blink 50 at width 3840 in mode 3 with caching enabled. These samples do not cover every combination of diagnostic switches.

## Frame-level eye material selection

After pose workers join, [the rig](../../engine/rig.goose) combines their exposed-eye flags across all groups submitted this frame. [The renderer](../../engine/post.goose) builds an extra HDR pipeline at startup when continuous eyes are enabled. Frames without exposed eyes can omit iris code (68,932 to 67,783 fragment words). Area lighting keeps the full shader. Set GOOSE_EYE_PIPE=0 to disable this selection or 1 for the default. [130 checks](../../results/fifth/eye-pipeline-tests.log) include flag collection, reset and fallback.

[Image hashes](../../results/fifth/eye-pipeline-images.log) matched for all 13 completed still pairs and both replay endpoints. Use GOOSE_PASS=10 GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_WIDTH=1920. Compare both switch values for GOOSE_SHOT 3 and 19 in GOOSE_RT modes 0 through 4 and shots 34, 44 and 48 in mode 3. The first mode 4 shot 19 control failed with [Vulkan device loss](../../results/fifth/eye-pipeline-device-loss.log). Both [control](../../results/fifth/eyeProbes10-4-19-0.log) and [selection](../../results/fifth/eyeProbes10-4-19-1.log) succeeded when repeated separately. The cause remains unknown.

RTX 4070 under Xvfb, native 3840 × 2160 Ultra Path X3. Use GOOSE_GPU_WINDOWS=1 GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_CAPTURE_LAST=1 with GOOSE_REPLAY=1 GOOSE_FRAMES=1657 for combat or GOOSE_BATH=1 GOOSE_FRAMES=420 for the baths. Rows follow launch order. Timings exclude 30 warmup frames.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Misses | GPU command ms | CPU % | GPU % | RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat off](../../results/fifth/eyePipelineFight0.log) |57.48|45.88|43.58|21.285|22.973|1099|16.664|30.94|99.00|723.79|1148.22|
| [Combat on](../../results/fifth/eyePipelineFight1.log) |57.85|46.38|44.52|21.085|22.747|1030|16.604|30.72|99.00|724.00|1148.22|
| [Baths on](../../results/fifth/eyePipelineBath1.log) |73.37|62.51|60.37|15.695|16.562|0|12.732|120.69|99.00|727.85|1148.22|
| [Baths off](../../results/fifth/eyePipelineBath0.log) |76.39|63.87|62.58|15.435|15.977|0|12.420|123.04|99.00|727.20|1148.22|

All 1,687 combat frames including warmup selected the smaller pipeline when enabled. Both runs ended with 12 kills, zero Warden HP and 45 player HP. HDR plus rays took 13.300 ms off and 13.307 ms on. All 450 bath frames used the full shader in both runs (9.070 ms on and 8.946 ms off). The bath run with selection enabled recorded lower FPS but stayed inside the frame budget. These single pairs do not establish a consistent speedup.

## GPU time by deadline and BLAS operation

The [profiler](../../engine/metrics.goose) partitions completed timestamp sets by full dynamic BLAS build versus update and by GPU command duration above or within 1/60 s. Without ray queries, rebuild is zero. Enable GOOSE_GPU_WINDOWS=1 to collect all groups without additional timestamps. The fixed 72-double table retains totals beyond the 128 detailed windows. Empty groups are omitted. Excess is the sum of positive overruns, in microseconds. The effects breakdown is part of the effects interval, not an additional cost. These GPU groups exclude host scheduling, display and asynchronous DMA. A host deadline miss and an over-budget GPU sample are different events.

[131 checks](../../results/fifth/deadline-tests.log) include the exact boundary, a one-nanosecond overrun, both build states, interval sums, samples outside the window table and reset. Repeat the [native 4K combat replay](#static-material-specialization) with GOOSE_GPU_PREP=1 GOOSE_GPU_EFFECTS=1 and GOOSE_REFIT values 4, 8, 8 and 4 in order. All runs use Ultra Path X3 on RTX 4070 under Xvfb. The interval limits consecutive reuse of the acceleration structure topology. Vertex positions still update every frame and layout or large pose changes can force earlier builds.

| Interval | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [4](../../results/fifth/deadlineFight4.log) |57.23|45.03|43.53|21.815|23.369|1031|16.690|31.99|99.00|741160|1148.22|
| [8](../../results/fifth/deadlineFight8.log) |57.98|45.98|43.83|21.025|22.836|991|16.563|30.66|99.00|740884|1148.22|
| [8 repeat](../../results/fifth/deadlineFight8b.log) |56.53|45.15|43.86|21.675|22.912|1154|16.859|32.29|99.00|741736|1148.22|
| [4 repeat](../../results/fifth/deadlineFight4b.log) |56.81|44.49|43.20|21.905|23.318|1163|16.815|32.30|99.00|740940|1148.22|

Each run ended with 12 kills, zero Warden HP and 45 player HP. All four final BMPs matched byte for byte (SHA-256 `898db135b2b9c30792f66ec609019ae57a3a15ae01364e8435dd176924520105`). This checks only the endpoint. Of 6,628 GPU samples, 3,346 exceeded budget. Updates accounted for 2,360 of the overruns. Within the update group, dynamic draws averaged 2.969–3.070 ms on time and 5.602–5.906 ms over budget across the four runs. Static draws cost less in the late group. In the first run the gas interval increased from 0.067 to 0.530 ms and preparation from 0.878 to 0.945 ms. These are associations with scene workload. Timestamp intervals include pipeline overlap and do not isolate individual objects.

The longer interval reduced full builds from 507 to 327. Its FPS advantage reversed on repeat, so the default schedule is unchanged. Two preliminary shader experiments were discarded. Omitting inactive solar and projector branches in eligible interior draws measured 56.09 versus 57.35 FPS. A separate gas pipeline measured 56.28 versus 56.63 FPS and differed in 44 endpoint bytes. Neither change is in the measured build above.

## Glass bounds for articulated meshes

Previously any glass in a GPU pose caused [point-light clearance](#lamp-clearance) to include the entire model, including solid hardware and the space between moving parts. The [bind scan](../../engine/skin_visibility.goose) now shares the [transmission classifier](../../engine/skinning.goose) with instance opacity. It collects local bounds for up to eight rigid glass joints per model in fixed Goose arrays. Each [pose](../../engine/lamp_clearance.goose) projects these bounds with the same float32 palette used by skinning. Signed axis contributions handle rotation, negative scale and shear. Each face expands by 20 mm before the existing 5 mm clearance margin.

Mixed tags, mixed joints on one triangle, blended glass, growth pivots, environmental deformation and insufficient capacity fall back to the original conservative path. This preserves triangle order, BLAS layout, ray count and shader code. GOOSE_PANE_RIG=0 selects the whole-pose reference. The default is 1 when lamp clearance and pose bounds are available.

Use the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit and GOOSE_PANE_RIG set as below. Rows follow launch order. The first pair preceded the extraction of the shared transmission predicate. The repeat uses the final build. Native 3840 × 2160 Ultra Path X3 on RTX 4070, 1,657 measured frames after 30 warmup frames.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | HDR and rays ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [On](../../results/fifth/paneRigFight1.log) |57.02|45.92|44.90|21.415|22.283|1091|13.307|32.98|98.96|741596|1148.22|
| [Off](../../results/fifth/paneRigFight0.log) |57.10|44.23|42.03|21.995|23.928|1103|13.354|32.51|99.00|741180|1148.22|
| [Off repeat](../../results/fifth/paneRigFight0b.log) |56.81|45.07|43.25|21.725|23.296|1095|13.312|30.82|99.00|740488|1148.22|
| [On repeat](../../results/fifth/paneRigFight1b.log) |56.41|44.74|43.39|21.975|23.165|1151|13.434|30.36|99.00|741840|1148.22|

Both pairs raised mean conservative lamp clearance from 5.471 to 6.905 m. Positive clearance increased from 1,630 to 1,687 frames including warmup. This gives the driver a larger range for opaque visibility queries. It does not measure how many rays took that path. Mean FPS was slightly lower in both runs with the tighter bounds. The first pair's 1% low improvement did not repeat. These runs show no consistent frame-time improvement. All four ended with 12 kills, zero Warden HP, 45 player HP and byte-identical final BMPs.

[133 checks](../../results/fifth/pane-rig-tests.log) cover the open gap, mirrored transforms, 360 rotations, invalid palettes, mixed bones and overflow fallback. For the [image pairs](../../results/fifth/pane-rig-images.log), omit replay and set GOOSE_SHOT=44 GOOSE_WIDTH=1920 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106. Use passes 10 and 12 with GOOSE_GATE_MS set to 0, 496 and 1800 in mode 3 and 496 in modes 1, 2 and 4. File names encode mode, pass, door time and switch value.

All 12 final pairs matched byte for byte, including the direct visibility pass. An earlier capture series inherited GOOSE_REPLAY=1 from combat and differed from the still controls. It was excluded and both sides were recaptured independently of the combat settings.

Two discarded trials also used this combat route. An additional per-fragment lamp box test measured 57.16 versus 57.59 FPS. Splitting the dynamic BLAS at the first possible pane increased refit-frame preparation from 0.877 to 1.363 ms and measured 54.67 versus 56.73 FPS. Neither trial is enabled or included in the source.

## Articulated Warden bill

[Matched 4K crops](../../screenshots/fifth/warden-bill.png) show the original model on the left. The [replacement](../../arena/goose.goose) uses two closed shells with separate outer and oral surfaces. Recessed nostrils, a tapered nail and dark inner edges are part of the upper shell. Each jaw has 16 rings of 20 samples and two poles. The [surface generator](../../engine/surfaces.goose) uses periodic central differences across each ring and longitudinal differences between adjacent sections, then emits indexed positions as a triangle stream. Each end closes with a triangle fan. No extra dark volume protrudes through the lip.

The [hinge](../../engine/skinning.goose) rotates the mandible in the plane defined by the forward and opening directions. [Head motion](../../arena/bird_pose.goose) composes with the jaw rotation. Breathing, hits and wing spread drive opening up to 0.53 rad. The default GPU path bakes the shape once. Total bind vertices changed from 875,946 to 876,276 within the existing 876,544 reservation. Only 268 slots remain in this configuration.

[134 regression checks](../../results/fifth/bill-tests.log) include area and winding of all 1,280 triangles, unit normals, material classification, pivot stability, tip travel and a stationary upper shell in head space. See the [compiler report](COMPILER_ISSUES.md#fg-ge-007-and-fg-ge-013-follow-up--closed-shells) for two native slice assignment failures.

For [captures](../../results/fifth/bill-images.log), use GOOSE_SHOT=3 GOOSE_WIDTH=3840 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_QUALITY=3 GOOSE_AUDIO=null GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106 GOOSE_PASS=10 GOOSE_RT=3. Compare GOOSE_SHAPED_BILL=0 and 1 (default). Crop 748 × 430 at (1390, 475). The curve files encode mode, switch and GOOSE_POSE_FRAME. The curveDiag files encode mode and pass. Additional frames 23 and 65 show the jaw in motion. Modes 0, 1, 2 and 4 also rendered the revised model. Passes 9, 11, 12 and 13 isolate normals, shadow maps, local visibility and indirect lighting in mode 3.

A thin dark mark on the lower jaw remained after changing its curvature. [Pass 12](../../screenshots/fifth/bill-shadow.png) isolates the effect at frame zero. The left crop disables spark geometry with GOOSE_SHOT_EMBERS=0, the right uses the default 1. Both use the same flame emitter. Crop 165 × 114 at (1690, 669) and enlarge 2×. The marks disappeared without sparks. The shot-only control leaves gameplay unchanged. Point-source shadows from small embers can still be unnaturally sharp.

The CPU fallback rendered frames 0 and 23 with GOOSE_SKIN=0. It uses the same hinge but retains the CPU head animation, so the two paths are not pixel-identical.

### Combat timing with articulated jaws

Use the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_GPU_PREP=1 and GOOSE_GPU_EFFECTS=1. Each completed run used a separate Xvfb display on RTX 4070, native 3840 × 2160 Ultra Path X3, 30 warmup and 1,657 measured frames. An earlier control lost its X connection and a launcher retry failed before rendering. Neither contributed samples.

| GOOSE_SHAPED_BILL | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [0](../../results/fifth/billMatch0.log) |57.48|47.27|46.16|20.865|21.830|1091|16.595|32.65|99.00|741936|1148.22|
| [1](../../results/fifth/billMatch1.log) |57.61|46.27|44.40|21.185|22.712|1064|16.638|32.34|99.02|741520|1148.22|

Both runs ended with 12 kills, zero Warden HP and 45 player HP. Mean throughput was close, both lows fell and P99 increased by 0.320 ms. One pair cannot establish a speed change. The 60 FPS target remains open.

## Ember exposure and instantaneous occlusion

The original tetrahedron included 12 ms of travel in its solid geometry. On the [Warden's lower jaw](../../screenshots/fifth/ember-jaw.png), this produced long opaque shadows from the path of a moving spark. The left crop shows the old geometry and the right shows the revised model. The same 284 particles follow the original drag, gravity and cooling simulation.

[The particle renderer](../../engine/embers.goose) now centers a regular tetrahedron on the current position. Its four corners lie on the instantaneous particle radius. The core stays in raster depth, shadow maps and hardware ray queries with its current emission on every face. The [exposure strip](../../screenshots/fifth/ember-shutter.png) joins the projected positions at shutter opening and closing, retaining their world depths. The shutter cannot start before birth. Each fragment integrates a linearly weighted shutter over two disk chords for the bright center and dimmer outer region. The [effects shader](../../engine/shaders.goose) adds only radiance, with zero alpha. The exposure geometry never enters the BLAS. The final effects timing bucket now includes these strips alongside precipitation.

This approximates a short exposure with linear motion between two trajectory samples, a fixed camera during that interval and the current depth buffer. The solid core remains visible at its current position. Reflections see the instantaneous geometry. Point-source shadows of the cores still have hard edges.

[135 regression checks](../../results/fifth/streak-tests.log) include core size, centroid, depth-varying motion, partial exposure, expiry and travel along the sightline. Compare GOOSE_SHUTTER_TRAILS=0 and 1 (default) with GOOSE_SHOT=3 GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_SKY_MS=11900 GOOSE_BATH_TICK=106 GOOSE_RT=3. In pass 10 crop 356 × 257 at (1576, 543) on frame 0 for the jaw and 214 × 196 at (2520, 1690) on GOOSE_POSE_FRAME=23 for the sparks. The spark crops are enlarged 2×.

The [local visibility comparison](../../screenshots/fifth/ember-visibility.png) uses pass 12, frame 0, 90 × 62 at (1730, 680), enlarged 4×. The number of black pixels in this two-shadow crop fell from 78 to 11, with the remaining 5,569 pixels white. This is a measurement of one view, not a scene-wide shadow metric.

[Capture hashes](../../results/fifth/shutter-images.log) use mode, switch, pass and pose frame in that order. The revised frame 23 also rendered in modes 0, 1, 2 and 4. For shutterOther, set GOOSE_WIDTH=1920 GOOSE_SHOT_EMBERS=0 GOOSE_STORM=1 GOOSE_SEASON_MS=90000 GOOSE_LIGHTS=256 and use pass 10, pose frame 0, mode 3. Shots 3, 34 and 48 matched byte for byte with the switch off and on.

### Native 4K Ultra Path X3 replay with sparks

Repeat the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit on RTX 4070 under Xvfb. Leave the sparks enabled and set GOOSE_SHUTTER_TRAILS as listed in launch order. Each run includes 1,657 measured frames after 30 warmup frames. The particle timestamps share the effects subpass and do not measure an isolated shader cost.

| Run | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Off](../../results/fifth/shutterFight0.log) |56.87|43.42|41.57|22.265|24.139|1083|16.805|30.93|99.00|741780|1148.22|
| [On](../../results/fifth/shutterFight1.log) |57.66|45.91|43.92|21.405|23.354|1005|16.663|33.06|99.00|741840|1148.22|
| [On repeat](../../results/fifth/shutterFight1b.log) |57.67|45.97|44.52|21.335|22.556|1051|16.608|33.14|98.96|741256|1148.22|
| [Off repeat](../../results/fifth/shutterFight0b.log) |57.48|45.06|44.06|21.775|22.779|1002|16.665|32.37|99.00|740948|1148.22|

All four runs ended with 12 kills, zero Warden HP and 45 player HP. Both pairs recorded higher 1% lows and lower P99 with the shutter enabled. CPU utilization increased and the host miss count reversed direction in the second pair. Neither pair establishes stable 60 FPS.

## Feather relief in moving surface coordinates

The old vane used local pigment and roughness but sampled the general scratch height field in world space. The [fiber model](../../engine/fur.goose) now gives the shaft a 2.4 mm peak relief and uses a cosine ridge with a matching analytic slope for the barbs. Local curl varies the angle toward the edge. The first harmonic fades between 0.18 and 0.50 cycles per pixel. A discarded version differentiated the high-frequency pigment directly and produced a visible dotted pattern in close-ups.

The [lighting pass](../../engine/light.goose) reconstructs the barb tangent from the fiber phase and the deformed world-space position derivatives. Sheen follows the barb axis away from the shaft and blends to the shaft axis at its center. Feather surfaces use a dielectric response. The updated shading normal affects direct light and the initial path direction. Geometric bias, intersection normals on secondary hits, mesh silhouettes, vertex counts, resolution and path depth are unchanged.

[Color](../../screenshots/fifth/plumage.png) and [normals](../../screenshots/fifth/plumage-normals.png) show the reference on the left. Set GOOSE_SHOT=3 GOOSE_WIDTH=3840 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_BATH_TICK=106 GOOSE_SKY_MS=11900 and GOOSE_FIBER_BUNDLES=1. Toggle GOOSE_VANE_RELIEF from 0 to 1 (default). Use passes 10 and 9 and crop 528 × 382 at (2650, 865). [Three consecutive frames](../../screenshots/fifth/plumage-motion.png) use pass 10 and GOOSE_POSE_FRAME values 0, 1 and 2, cropped to 364 × 309 at (2660, 860). Some bands and sharp polygon edges remain visible.

### Surface translation check

The [GPU fixture](../../tests/floor.goose) places identical UV patches two world units apart. Use GOOSE_SHOT=2 GOOSE_VOLUME_CHECK=53 GOOSE_WIDTH=1280 GOOSE_PASS=9 with the same quality and fixed clock. At 1280 × 720, compare the two 576 × 576 interior regions, excluding edges. The test also measures horizontally adjacent values to reject a uniform output. Values are mean absolute differences in 8-bit RGB channel units, truncated to six decimals. This tests translation at a fixed footprint. It does not prove temporal stability for arbitrary camera and wing motion.

| GOOSE_RT | Original translated | Revised translated | Revised adjacent |
|---|---:|---:|---:|
| 0 | [2.314772](../../results/fifth/vaneTranslation-0-0.log) | [0.000001](../../results/fifth/vaneTranslation-0-1.log) | 0.179538 |
| 1 | [2.314772](../../results/fifth/vaneTranslation-1-0.log) | [0.000001](../../results/fifth/vaneTranslation-1-1.log) | 0.179538 |
| 2 | [2.314772](../../results/fifth/vaneTranslation-2-0.log) | [0.000001](../../results/fifth/vaneTranslation-2-1.log) | 0.179538 |
| 3 | [2.314772](../../results/fifth/vaneTranslation-3-0.log) | [0.000001](../../results/fifth/vaneTranslation-3-1.log) | 0.179538 |
| 4 | [2.314772](../../results/fifth/vaneTranslation-4-0.log) | [0.000001](../../results/fifth/vaneTranslation-4-1.log) | 0.179538 |

[135 regression checks](../../results/fifth/plumage-tests.log) passed. The [capture hashes](../../results/fifth/plumage-images.log) list mode, relief switch, pass and pose frame for the Warden. The new material also rendered at pose 23 and in modes 0, 1, 2 and 4 at pose 0. For plumageOther the fields are shot and switch. Shot 9 with pelicans changed as expected. Shots 19, 34 and 48 matched byte for byte between switch settings. The revised 4K Path X3 reference at pose 0 matched the [uncached run](../../results/fifth/plumageUncached.log) with GOOSE_HIT_CACHE=0. The largest uncached module retained 990 words of headroom.

### Combat timing with feather relief

Repeat the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_GPU_PREP=1 and GOOSE_GPU_EFFECTS=1. The table follows launch order on RTX 4070 under Xvfb at native 3840 × 2160 Ultra Path X3. Each run has 1,657 measured frames after 30 warmup frames.

| GOOSE_VANE_RELIEF | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [0](../../results/fifth/plumageFight0.log) |56.39|44.39|42.44|21.965|23.946|1125|16.924|34.31|99.00|788972|1148.22|
| [1](../../results/fifth/plumageFight1.log) |57.24|45.96|44.82|21.475|22.602|1147|16.684|35.31|99.00|789172|1148.22|
| [1 repeat](../../results/fifth/plumageFight1b.log) |57.32|46.75|45.35|21.055|22.214|1109|16.642|34.43|99.00|741692|1148.22|
| [0 repeat](../../results/fifth/plumageFight0b.log) |57.44|46.15|45.01|21.325|22.257|1079|16.666|34.25|99.00|741160|1148.22|

All four runs ended with 12 kills, zero Warden HP and 45 player HP. Both pairs recorded better lows and lower P99 with the revised material, but more host frame misses. The mean FPS difference changed sign on repeat. These data do not establish a sustained speedup or stable 60 FPS.

## Rounded feather tips at fixed triangle count

The [ribbon sampler](../../engine/rig.goose) uses a monotone cubic to redistribute sections toward both ends. The distance between the last edge pair and the shaft tip depends on the local width and the derivative of the centerline. The cap remains inside the final interval. A bounded second-order correction compensates for the width lost when straight chords approximate a curved edge. The frame uses bisectors of unit tangents so a long segment cannot dominate a short neighboring one.

[The feather generator](../../arena/goose.goose) also filters edge notches at the local sampling interval. A half-wave sine tends to its mean of 1/π as the spacing reaches half a period. The mesh still uses six or twelve sections, 24 or 48 triangles per feather. The GPU bind stream retained 876,276 vertices. Ray queries, rasterization and shadow maps use the same revised vertices. No additional tessellation or screen-space smoothing is applied.

### Geometric comparison

The [test](../../tests/physics.goose) samples both edges of each of 48 reference profiles at 1,023 interior parameter values. It measures the shortest 3D distance to the corresponding edge polyline, including the final segment to the tip. Tip statistics use the final eighth of the parameter range. The reference is the densely sampled original profile in bind space. These values do not measure screen-space error or accuracy against real feathers.

| Set | Geometry | Edge RMS mm | Tip RMS mm | Peak tip error mm |
|---|---|---:|---:|---:|
| [Regression](../../results/fifth/tip-tests.log) | Original |5.594|3.884|13.322|
| Regression | Revised |5.162|2.501|8.029|
| [Additional profiles](../../results/fifth/tip-holdout.log) | Original |5.662|3.853|12.304|
| Additional profiles | Revised |5.239|2.449|6.966|

An earlier end-biased cubic lowered tip RMS to 2.739 mm but increased overall RMS to 6.453 mm. The final sampler was selected using the first set. The second set was run separately with the same Goose test functions after selection. To reproduce it, use phase 1.047 × i + 0.381 and replace the four span vectors in testRibbonTips in order with (2.88, −0.28, 0.23), (−2.15, 1.3, −0.27), (0.78, −0.13, 0.071) and (0.06, −0.28, −0.059). Retain the widths, curl, number of sections and sample count.

All 136 regression checks passed. For the [color comparison](../../screenshots/fifth/wing-tips.png) and [normal comparison](../../screenshots/fifth/wing-tip-normals.png), use GOOSE_SHOT=3 GOOSE_WIDTH=3840 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_BATH_TICK=106 GOOSE_SKY_MS=11900 and GOOSE_POSE_FRAME=0. The left crop uses GOOSE_ROUND_TIPS=0 and the right uses 1 (default). Crop 537 × 515 at (2788, 495) in pass 10. For pass 9 crop 282 × 326 at (2886, 590) and enlarge 2×.

[Capture hashes](../../results/fifth/tip-images.log) list mode, switch, pass and pose frame for the Warden. The control image at frame 0, pass 10 matched the parent revision. Additional comparisons used frame 23 and shots 9, 19 and 34. The pelican shot changed. The bath and circus controls were byte-identical. All five modes rendered the revised Warden in 4K. The CPU fallback also rendered with GOOSE_SKIN=0 in mode 3. Individual edges still consist of straight segments and overlapping feathers can retain sharp boundaries.

### Combat timing with revised ribbon geometry

Use the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_GPU_PREP=1 and GOOSE_GPU_EFFECTS=1. The table follows launch order on RTX 4070 under Xvfb at native 3840 × 2160 Ultra Path X3. Each run has 1,657 measured frames after 30 warmup frames.

| GOOSE_ROUND_TIPS | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [0](../../results/fifth/tipFight0.log) |57.45|45.93|43.82|21.395|23.159|1078|16.633|33.98|99.00|741820|1148.22|
| [1](../../results/fifth/tipFight1.log) |57.26|46.65|45.20|21.075|22.225|1063|16.722|34.46|99.00|741880|1148.22|
| [1 repeat](../../results/fifth/tipFight1b.log) |57.24|46.06|44.14|21.365|22.841|1070|16.732|33.89|99.00|742488|1148.22|
| [0 repeat](../../results/fifth/tipFight0b.log) |57.57|45.79|44.07|21.175|22.701|1027|16.655|34.55|99.00|741368|1148.22|

All four runs ended with 12 kills, zero Warden HP and 45 player HP. Mean GPU command time increased by 0.089 and 0.077 ms in the two pairs. Both pairs recorded slightly higher lows but lower average FPS with the revised geometry. P99 and host miss counts changed direction between pairs. The stable 60 FPS target remains open.

## Grouped Vulkan scene transfers

The [scene uploader](../../engine/acceleration.goose) submits up to ten nonempty vertex intervals per vkCmdCopyBuffer call. A 24-byte region carries both offsets and the exact byte count. Ten records use 240 bytes of the existing 256-byte Goose transfer record. The final partial group is recorded before the pose palette reuses that storage. Regions retain their original order and skip every vertex range written or retained by GPU animation. Static geometry is copied on first build only. Directly mapped scenes bypass this path as before.

Set GOOSE_COPY_REGIONS=0 for one command per region or 1 for grouping (default). No transfer bytes, animation inputs, barriers, acceleration structures or rendering settings change. [137 checks](../../results/fifth/ranges-tests.log) include the last valid vertex, empty spans, disjoint offsets, full capacity and two guard words.

### Image and vertex checks

[Twelve image pairs](../../results/fifth/ranges-images.log) matched byte for byte. Set GOOSE_WIDTH=1920 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_QUALITY=3 GOOSE_DIRECT_VERTICES=0 GOOSE_BATH_TICK=106 GOOSE_SKY_MS=11900 GOOSE_PASS=10 and toggle grouping. The file names encode mode, shot and switch. Shot 3 used GOOSE_RT modes 0–4. Mode 3 also covered shots 9, 15, 26, 34, 44, 48 and 53. Shot 15 used GOOSE_FILM=1 GOOSE_CUE=14300.

For both readbacks use GOOSE_BATCH_SKIN=3 to include strided outputs. Shot 53 used GOOSE_ARMOR_AUDIT=1 and tick 35. The [control](../../results/fifth/ranges-3-53-0.log) and [grouped upload](../../results/fifth/ranges-3-53-1.log) checked 53,952 armor vertices, including 3,360 emissive vertices, and 576 pedestal positions between the posed ranges. Maximum position error was 1.969 µm. Shot 48 used GOOSE_GROUND_AUDIT=1, GOOSE_SEASON_MS=30000 and tick 292. The [control](../../results/fifth/ranges-3-48-0.log) and [grouped upload](../../results/fifth/ranges-3-48-1.log) checked 693,174 ground and cover vertices with a maximum root placement error of 23 µm.

### Native 4K transfer measurements

Repeat the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_BATCH_SKIN=0, GOOSE_GPU_PREP=1, GOOSE_GPU_EFFECTS=1 and GOOSE_COPY_REGIONS as listed. The 32-hare blizzard replaces the combat replay with [the forest protocol](FOREST.md#opaque-walls-and-point-light-visibility) and 420 measured frames. Both use native 3840 × 2160 Ultra Path X3 on RTX 4070 under Xvfb. Region and command counts include 30 warmup frames. All timing columns exclude warmup. Upload is the mean interval from the first GPU timestamp through the scene transfer barrier on full-build and refit frames respectively. It is not a measurement of CPU command recording.

| Run | Regions | Commands | Upload µs build / refit | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU command ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Combat 0](../../results/fifth/rangesFight0.log) |30359|30359|113 / 114|59.36|47.03|45.65|20.825|22.025|888|16.238|36.28|99.00|741256|1148.22|
| [Combat 1](../../results/fifth/rangesFight1.log) |30359|3373|110 / 109|58.85|48.36|46.43|20.335|21.812|921|16.332|34.69|99.00|740184|1148.22|
| [Snow 1](../../results/fifth/rangesSnow1.log) |8101|900|92 / 92|48.99|39.71|39.17|24.945|25.526|419|19.023|52.33|99.59|1016452|1508.85|
| [Snow 0](../../results/fifth/rangesSnow0.log) |8101|8101|97 / 95|49.02|39.87|39.55|24.975|25.281|419|19.016|51.98|99.43|1016568|1508.85|
| [Snow 0 repeat](../../results/fifth/rangesSnow0b.log) |8101|8101|93 / 93|49.10|39.85|39.36|24.665|25.401|419|18.941|52.99|99.34|1016944|1508.85|
| [Snow 1 repeat](../../results/fifth/rangesSnow1b.log) |8101|900|91 / 93|49.02|39.15|38.18|25.225|26.188|419|18.956|52.68|99.50|1015800|1508.85|
| [Combat 1 repeat](../../results/fifth/rangesFight1b.log) |30359|3373|110 / 110|58.96|46.01|44.72|21.105|22.398|943|16.375|34.16|99.00|741344|1148.22|
| [Combat 0 repeat](../../results/fifth/rangesFight0b.log) |30359|30359|113 / 113|58.58|47.77|46.80|20.605|21.377|937|16.440|34.74|99.00|741056|1148.22|

Grouping removed 26,986 scene copy calls per combat run and 7,201 per blizzard run. Combat uploads fell by 3–5 µs on average within the build and refit groups. The FPS and low-percentile differences changed direction between combat pairs. Both snow pairs had slightly lower average FPS with grouping. The change reduces command count without demonstrating a sustained throughput gain. All combat runs ended with 12 kills, zero Warden HP and 45 player HP. All blizzard runs drew 32 hares and recorded 31 landings.

A separate preliminary skinning specialization reduced the compute module from 5,751 to 2,162 SPIR-V words for independent poses. Combat refit-frame skin time went from 254 to 256 µs, and 32-hare refit-frame skin time went from 752 to 749 µs. With strided dispatches the latter changed from 742 to 782 µs and from 782 to 753 µs on repeat. That extra pipeline was discarded. A 32-hare trial with GOOSE_REFIT=96 reduced measured builds from 18 to 5 but raised HDR and ray time from 12.314 to 12.733 ms. Automatic rebuild scheduling remains unchanged.

## Normal-aware reconstruction footprints

The [indirect light filter](../../engine/reconstruct.goose) used the interpolated guide to estimate agreement between a receiver and each neighboring radiance sample. A bilinear tap can mix four surfaces. A guide that looks compatible after interpolation can still conceal a sharp boundary at one corner.

GOOSE_GUIDE_FOOTPRINT=1 (default) gathers the four signed guides for each tap. The largest absolute difference from the center guide leaves the tap unchanged up to 0.375, reduces its weight linearly to zero at 0.5 and rejects it beyond that point. Set the switch to 0 for the prior filter. The existing depth guard, center sample, 8 Hybrid taps and 20 Path X3 taps remain. There is no temporal history or resolution change. The additional gather costs GPU time. The scalar projection cannot distinguish every pair of normals, and rejecting neighbors can expose more sampling noise on fine silhouettes.

### Coplanar boundary test

[Pass 22](../../tests/floor.goose) supplies known red and green radiance with explicit signed guide values. It isolates reconstruction from stochastic lighting. Use GOOSE_SHOT=2 GOOSE_WIDTH=1280 GOOSE_PASS=22 GOOSE_FRAMES=120 GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_QUALITY=3. Compare both switch values in modes 2 and 3. GOOSE_VOLUME_CHECK stages 54–56 place red strips of width 1, 4 and 32 pixels at the same depth as the green background. The guides are −0.37 and +0.37. The readback examines 64 × 720 pixels and checks the sum of red and green to rule out black output.

| Mode | Width px | Mixed pixels before | Peak unwanted channel before | Mixed pixels after |
|---|---:|---:|---:|---:|
| Hybrid |1|6480|37|0|
| Hybrid |4|8640|11|0|
| Hybrid |32|11520|7|0|
| Path X3 |1|7200|61|0|
| Path X3 |4|9360|13|0|
| Path X3 |32|12960|7|0|

[All 44 GPU checks](../../results/fifth/normal-band-checks.log) include unchanged depth controls 30–33. Stages 57 and 58 have matching guides and a difference of 0.25 respectively. Both pairs matched byte for byte in each mode. Stage 59 tests partial weighting at 0.4375. Peak contamination fell from 68 to 45 in Hybrid and from 97 to 74 in Path X3. Stage 60 rejects a difference of 0.51. The [22× crops](../../screenshots/fifth/normal-band.png) show stages 54 and 57 in Path X3 at (632, 348), 17 × 5 pixels per crop, control on the left. The [138 regression checks](../../results/fifth/normal-band-tests.log) also passed. No threshold here is an angle in degrees.

### Combat timing with the guide check

Use the [deadline protocol](#gpu-time-by-deadline-and-blas-operation) with automatic refit, GOOSE_GPU_PREP=1 and GOOSE_GPU_EFFECTS=1. The table follows launch order on RTX 4070 under Xvfb at native 3840 × 2160 Ultra Path X3. Each run has 1,657 measured frames after 30 warmup frames.

| GOOSE_GUIDE_FOOTPRINT | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Host misses | GPU post ms | CPU % | GPU % | RSS KiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [1](../../results/fifth/normalBandFight1.log) |59.80|50.04|49.22|19.795|20.400|886|1.408|35.84|99.00|772516|1148.22|
| [0](../../results/fifth/normalBandFight0.log) |60.30|48.96|47.94|20.105|20.947|842|1.151|36.63|99.00|741268|1148.22|
| [0 repeat](../../results/fifth/normalBandFight0b.log) |59.04|47.61|46.25|20.545|21.673|992|1.267|35.99|99.00|741632|1148.22|
| [1 repeat](../../results/fifth/normalBandFight1b.log) |54.47|42.27|41.29|23.165|24.226|1452|1.897|34.23|99.00|741776|1148.22|

All four battles ended with 12 kills, zero Warden HP and 45 player HP. GPU post time increased by 0.257 and 0.630 ms. The second pair also showed a large change in other GPU stages, so the entire FPS loss cannot be attributed to this filter. Stable 60 FPS remains unverified.
