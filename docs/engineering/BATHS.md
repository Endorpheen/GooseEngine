# The east baths

Enter below the east catwalk through the two cyan openings near X = 30, Z = ±10. Walk east through the rose colonnade. The 20 × 24 m pool is flanked by steps at the centers of the short sides. Swim forward looking down to dive, release to float and hold Jump while moving against the edge to climb out. The eclipse hall has two entrances beyond the water. All these spaces share the combat map and a single navigation field.

[Colonnade](../../screenshots/baths/transit.png) · [Attendants](../../screenshots/baths/poolkin.png) · [Face](../../screenshots/baths/skull.png) · [Submerged](../../screenshots/baths/swimmer.png) · [Eclipse hall](../../screenshots/baths/eclipse.png)

| Moving reflection, Path X3 | Same camera, later pose | Control without actors |
|---|---|---|
| ![Raised arms](../../screenshots/baths/reflA.png) | ![Arms lowered](../../screenshots/baths/reflB.png) | ![Empty deck](../../screenshots/baths/absent.png) |

Use GOOSE_SHOT=24 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_FRAMES=120 GOOSE_PASS=10 GOOSE_WIDTH=1920 with GOOSE_BATH_TICK=100 or 424. Add GOOSE_EMPTY_BATH=1 for the control at 100. Shot 19 shows the face, 18 the underwater view and 25 the splash at tick 21. The capture destination is screenshots/baths.bmp. Compare the [opaque splash prototype](../../screenshots/baths/splash.png) with the [refracting surface](../../screenshots/baths/sheet.png).

[Water](../../engine/fluids.goose) uses an indexed height field, finite-difference normals and local wave impulses from swimmers, projectiles and a wading attendant. Hybrid and Path X3 trace both sides of the interface. The other modes use an analytic approximation. Snell refraction, Fresnel weighting, absorption and a scattering source approximate clear water. The caustic estimate uses the area change under five wave components for a vertical source. It does not solve general photon transport or include local impact ripples in the focusing estimate. Splash sheets and droplets are procedural, without a full fluid solver.

[Two-link IK](../../engine/rig.goose) drives joint rings and flex-dependent bulges. The [three attendants](../../arena/visitors.goose) turn, pace, gesture, blink and vocalize. Balance and muscle motion are procedural. Skin uses a two-lobe wrapped diffuse approximation, not volumetric tissue transport. Neither physical realism nor parity with a scanned human has been established.

The [worker pool](../../engine/geometry_worker.goose) uses three independent staging areas. Its 9 MiB backing allocation uses external libc calloc and free through Goose FFI. This memory is outside native array bounds and lifetime management. The worker join precedes release. Set GOOSE_THREADS=3 to execute poses serially. [Parallel pose](../../results/fifth/rig-match.log) and [water indexing](../../results/fifth/indexed-match.log) comparisons matched their respective 4K reference frames.

## RTX 4070 at 3840 × 2160 Ultra, build 8c4efe4

Follow the [Stage 5 setup](STAGE5.md). For the shore run replace GOOSE_REPLAY=1 with GOOSE_BATH=1 and set GOOSE_FRAMES=240. This holds a fixed viewpoint under live enemy attacks. The separate 1,657-frame campaign replay defeats all 12 pelicans and the boss, ending with 45 health. The combat replay does not visit the baths. Both runs use Xvfb, not physical display timing. Open each FPS link for CPU, GPU, memory, queue and tail measurements.

| Mode | Shore FPS | 1% / 0.1% low | P99 / max ms | Late | Campaign FPS | 1% / 0.1% low | P99 / max ms | Late |
|---|---:|---|---|---:|---:|---|---|---:|
| Raster | [95.57](../../results/fifth/shore-raster.log) |68.86 / 67.28|13.845 / 14.863|0|[134.39](../../results/fifth/east-raster.log)|82.38 / 73.96|11.385 / 13.635|0|
| RT Shadows | [91.09](../../results/fifth/shore-shadows.log) |67.50 / 63.82|14.205 / 15.668|0|[132.10](../../results/fifth/east-shadows.log)|83.36 / 73.21|11.475 / 14.131|0|
| Hybrid | [95.98](../../results/fifth/shore-hybrid.log) |76.07 / 75.36|12.965 / 13.268|0|[124.92](../../results/fifth/east-hybrid.log)|80.43 / 72.59|11.745 / 14.436|0|
| Path X3 | [82.56](../../results/fifth/shore-path.log) |59.89 / 58.76|16.495 / 17.018|1|[71.01](../../results/fifth/east-path.log)|57.41 / 55.64|17.115 / 18.057|57|
| RT Probes | [91.93](../../results/fifth/shore-probes.log) |65.12 / 56.44|14.125 / 17.717|1|[131.69](../../results/fifth/east-probes.log)|83.92 / 79.99|11.555 / 12.608|0|
