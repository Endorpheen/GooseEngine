# The east baths

Enter below the east catwalk through the two cyan openings near X = 30, Z = ±10. Walk east through the rose colonnade. The 20 × 24 m pool is flanked by steps at the centers of the short sides. Swim forward looking down to dive, release to float and hold Jump while moving against the edge to climb out. The eclipse hall has two entrances beyond the water. All these spaces share the combat map and a single navigation field.

[Colonnade](../../screenshots/baths/transit.png) · [Attendants](../../screenshots/baths/poolkin.png) · [Face](../../screenshots/baths/skull.png) · [Submerged](../../screenshots/baths/swimmer.png) · [Eclipse hall](../../screenshots/baths/eclipse.png)

| Moving reflection, Path X3 | Same camera, later pose | Control without actors |
|---|---|---|
| ![Raised arms](../../screenshots/baths/reflA.png) | ![Arms lowered](../../screenshots/baths/reflB.png) | ![Empty deck](../../screenshots/baths/absent.png) |

Use GOOSE_SHOT=24 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_PASS=10 GOOSE_WIDTH=1920 with GOOSE_BATH_TICK=100 or 424. Add GOOSE_EMPTY_BATH=1 for the control at 100. Shot 19 shows the face, 18 the underwater view and 25 the splash at tick 21. The capture destination is screenshots/baths.bmp. Compare the [opaque splash prototype](../../screenshots/baths/splash.png) with the [refracting surface](../../screenshots/baths/sheet.png).

[Water](../../engine/fluids.goose) uses an indexed height field, finite-difference normals and local wave impulses from swimmers, projectiles and a wading attendant. Hybrid and Path X3 trace both sides of the interface. The other modes use an analytic approximation. Snell refraction, Fresnel weighting, absorption and a scattering source approximate clear water. The caustic estimate uses the area change under five wave components for a vertical source. It does not solve general photon transport or include local impact ripples in the focusing estimate. Splash sheets and droplets are procedural, without a full fluid solver.

[Two-link IK](../../engine/rig.goose) drives joint rings and flex-dependent bulges. The [three attendants](../../arena/visitors.goose) turn, pace, gesture, blink and vocalize. Balance and muscle motion are procedural. Skin uses a two-lobe wrapped diffuse approximation, not volumetric tissue transport. Neither physical realism nor parity with a scanned human has been established.

The [worker pool](../../engine/geometry_worker.goose) uses a fixed local Goose array for each pose. After the main thread assigns the output ranges, each worker uploads its own slice to the Vulkan vertex buffer and signals completion. The synchronous path reuses the bounded mesh block. Set GOOSE_THREADS=3 to execute poses serially. [Parallel pose](../../results/fifth/rig-match.log) and [water indexing](../../results/fifth/indexed-match.log) comparisons matched their respective 4K reference frames.

## RTX 4070 at 3840 × 2160 Ultra, build 8c4efe4

Follow the [Stage 5 setup](STAGE5.md). For the shore run replace GOOSE_REPLAY=1 with GOOSE_BATH=1 and set GOOSE_FRAMES=240. This holds a fixed viewpoint under live enemy attacks. The separate 1,657-frame campaign replay defeats all 12 pelicans and the boss, ending with 45 health. The combat replay does not visit the baths. Both runs use Xvfb, not physical display timing. Open each FPS link for CPU, GPU, memory, queue and tail measurements.

| Mode | Shore FPS | 1% / 0.1% low | P99 / max ms | Late | Campaign FPS | 1% / 0.1% low | P99 / max ms | Late |
|---|---:|---|---|---:|---:|---|---|---:|
| Raster | [95.57](../../results/fifth/shore-raster.log) |68.86 / 67.28|13.845 / 14.863|0|[134.39](../../results/fifth/east-raster.log)|82.38 / 73.96|11.385 / 13.635|0|
| RT Shadows | [91.09](../../results/fifth/shore-shadows.log) |67.50 / 63.82|14.205 / 15.668|0|[132.10](../../results/fifth/east-shadows.log)|83.36 / 73.21|11.475 / 14.131|0|
| Hybrid | [95.98](../../results/fifth/shore-hybrid.log) |76.07 / 75.36|12.965 / 13.268|0|[124.92](../../results/fifth/east-hybrid.log)|80.43 / 72.59|11.745 / 14.436|0|
| Path X3 | [82.56](../../results/fifth/shore-path.log) |59.89 / 58.76|16.495 / 17.018|1|[71.01](../../results/fifth/east-path.log)|57.41 / 55.64|17.115 / 18.057|57|
| RT Probes | [91.93](../../results/fifth/shore-probes.log) |65.12 / 56.44|14.125 / 17.717|1|[131.69](../../results/fifth/east-probes.log)|83.92 / 79.99|11.555 / 12.608|0|

## Goose storage migration

The [animation workers](../../arena/visitors.goose) build up to 65,536 vertices apiece in fixed local arrays. The synchronous path streams through the regular 4,096-vertex block. [Geometry pages](../../engine/stream.goose) store dimensions and regenerate from the panel recipe directly into that same block. When all fine pages fit, the renderer uploads them before the first frame. [Voice data](../game/VOICE.md) stays in the mixer worker's own array. Neither the game nor the test binary imports calloc, free, malloc, realloc, mmap or munmap for internal data. System calls remain for file I/O, threads, ALSA, X11 and Vulkan. Transfers into mapped graphics buffers and ABI record marshaling still use external interfaces. The [compiler register](COMPILER_ISSUES.md) documents the constraints.

[43 checks](../../results/fifth/native-tests.log) ran with an 8 MiB stack limit, including comparison of 800 samples per cue. [Frame hashes](../../results/fifth/native-frames.log) match the previous executable at shots 2, 19 and 24 in Path X3 with GOOSE_THREADS=1, 4 and 6. Capture with GOOSE_WIDTH=1920, GOOSE_QUALITY=3, GOOSE_FIXED=1, GOOSE_FRAMES=120, GOOSE_PASS=10 and GOOSE_BATH_TICK=100. The previous binary was the exact 8c4efe4 build used above.

The two workloads above were repeated unchanged. Each link gives the new single run. RSS is peak process memory. VRAM is the process reading from NVML at the end of each run, unchanged in both scenes. Small differences in single runs do not establish a general speedup.

| Mode | Campaign FPS | Peak RSS MiB before → after | Shore FPS | Peak RSS MiB before → after | VRAM MiB |
|---|---:|---|---:|---|---:|
| Raster | [138.88](../../results/fifth/native-east-raster.log) |180.78 → 174.89|[98.63](../../results/fifth/native-shore-raster.log)|215.86 → 209.05|378.47|
| RT Shadows | [138.47](../../results/fifth/native-east-shadows.log) |315.71 → 309.38|[94.13](../../results/fifth/native-shore-shadows.log)|349.30 → 342.19|462.10|
| Hybrid | [130.37](../../results/fifth/native-east-hybrid.log) |316.46 → 309.61|[98.62](../../results/fifth/native-shore-hybrid.log)|357.31 → 351.16|525.91|
| Path X3 | [71.58](../../results/fifth/native-east-path.log) |315.52 → 308.42|[84.66](../../results/fifth/native-shore-path.log)|357.45 → 349.72|539.35|
| RT Probes | [137.68](../../results/fifth/native-east-probes.log) |315.91 → 309.38|[94.37](../../results/fifth/native-shore-probes.log)|352.22 → 345.51|462.29|

In Path X3 the campaign P99 changed from 17.115 to 17.025 ms and the count over budget changed from 57 to 59. The shore P99 changed from 16.495 to 15.815 ms with one late frame in each run. All five campaigns still ended with 12 kills, 60 boss hits and 45 player health.
