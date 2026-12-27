# Stage 4 · Native 4K campaign report

**RT Probes averaged 91.76 FPS in the release build.** Four modes averaged more than 60 FPS. Path X3 reached 56.50 FPS and missed the 16.67 ms budget in 1,129 of 1,657 timed frames. No mode met that budget on every frame.

## Method

The release sources are based on cd5ea2d. The [ELF digest](../../results/fourth/SHA256SUMS) matches the executable rebuilt from the distribution archives on the same host. Linux x86-64, Ryzen 9 5950X, 64 GB RAM, GeForce RTX 4070 12 GB and NVIDIA 580.196.07. Vulkan rendered into 3840 × 2160 targets with Ultra selected. Presentation used a matching 24-bit Xvfb screen, MIT-SHM and two slots. These are virtual-display measurements. No physical monitor, physical speaker or competing engine was measured.

The [replay](../../tests/replay.goose) selects ordinary movement, aim and trigger inputs using current target positions and line of sight. It runs only in fixed benchmark mode. It starts at the first wave, without the cinematic, and ends on Victory. Each run used 30 warmup and 1,657 timed frames. Every mode produced 97 shots, 12 pelican kills, 60 hits on the Warden, seven boss attacks and 45 player health at the end. Audio ran through ALSA null with 800 stereo frames per simulation step. The replay uses the plasma weapon. Pickups, other weapons, armor, elevators and cutscenes are checked separately.

The fixed step is 1/60 s. CLOCK_MONOTONIC measures actual elapsed time with the cap and VSync disabled. The program does not downscale the frame, interpolate frames or lower the preset to meet a target. RT Probes approximates indirect light on a world-space grid. Hybrid and Path X3 also render refractive panels. These modes intentionally differ in their lighting algorithms. Their names are independent of the quality preset.

| Mode and log | FPS | Mean ms | p50 ms | p95 ms | p99 ms | Worst ms | Over 16.67 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/fourth/release-raster.log) | 96.35 | 10.378 | 11.095 | 12.515 | 13.475 | 17.615 | 1 |
| [RT Shadows](../../results/fourth/release-shadows.log) | 89.07 | 11.226 | 11.295 | 15.235 | 15.955 | 23.640 | 3 |
| [Hybrid](../../results/fourth/release-hybrid.log) | 86.59 | 11.547 | 11.935 | 13.695 | 15.115 | 21.370 | 2 |
| [Path X3](../../results/fourth/release-path.log) | 56.50 | 17.696 | 17.825 | 20.475 | 21.515 | 33.690 | 1,129 |
| [RT Probes](../../results/fourth/release-probes.log) | 91.76 | 10.897 | 11.235 | 13.425 | 14.645 | 18.630 | 1 |

| Mode | CPU % | GPU % | GPU commands ms | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|
| Raster | 119.04 | 64.52 | 6.594 | 203.04 | 222.09 |
| RT Shadows | 116.94 | 73.36 | 7.853 | 337.13 | 328.84 |
| Hybrid | 114.85 | 76.58 | 8.847 | 336.83 | 392.59 |
| Path X3 | 72.21 | 91.52 | 16.188 | 337.28 | 399.22 |
| RT Probes | 117.67 | 71.67 | 7.694 | 369.48 | 329.03 |

CPU measures process time with one logical CPU equal to 100%. GPU utilization is a sampled NVML device-wide reading. Vulkan timestamps cover command buffer execution. Host and GPU times overlap. RSS is the game process peak from getrusage. VRAM is the process reading from NVML before teardown, not its peak. Frame percentiles use 10 microsecond bins. One release run per mode cannot establish small differences as repeatable wins. The [earlier measurements](STAGE3.md) used a shorter stationary-camera test in a smaller level. They are not a controlled comparison to this campaign.

## Reproduction

From the repository root, follow the [build instructions](../../README.md). Use a free X display and start the following server in a separate terminal.

```sh
Xvfb :188 -screen 0 3840x2160x24 -nolisten tcp -noreset
```

Set VK_DRIVER_FILES to the NVIDIA ICD manifest if necessary. Use a fresh configuration path. Check the actual GPU name, display and render sizes, final health, enemy counts and frame count in each run.

```sh
export DISPLAY=:188 GOOSE_AUDIO=null GOOSE_CONFIG=build/fourth/bench.cfg
export GOOSE_WIDTH=3840 GOOSE_FRAMES=1657 GOOSE_QUALITY=3 GOOSE_FIXED=1 GOOSE_REPLAY=1
export GOOSE_WSI=0 GOOSE_SHM=1 GOOSE_OVERLAP=1
GOOSE_RT=0 ./FriedGooseArena
GOOSE_RT=1 ./FriedGooseArena
GOOSE_RT=2 ./FriedGooseArena
GOOSE_RT=3 ./FriedGooseArena
GOOSE_RT=4 ./FriedGooseArena
```

For the older stationary boss test, unset GOOSE_REPLAY and use GOOSE_BOSS=1 with GOOSE_FRAMES=300. The boss-only option is restricted to tests and captures. The interactive campaign requires all waves.

## Optimization experiments

- A depth-only camera pass rejects hidden surfaces before launching ray queries. On the stage 3 level, Hybrid went from [48.66](../../results/fourth/hybrid-old.log) to [79.62 FPS](../../results/fourth/hybrid-new.log), and Path X3 from [16.37](../../results/fourth/path-old.log) to [41.73 FPS](../../results/fourth/path-new.log). The 60-frame comparisons produced [identical final frame hashes](../../results/fourth/prepass.log). Set GOOSE_PREPASS=0 to disable the pass.
- Removing the final pass's redundant depth attachment reduced Path X3 memory from [445,087,744 bytes](../../results/fourth/memory-before.log) to [411,664,384 bytes](../../results/fourth/memory-after.log) before adding the optional hit cache.
- Skipping unused visibility queries on back-facing hits reduced average GPU time in the Path X3 test from [20.356](../../results/fourth/rays-before.log) to [18.907 ms](../../results/fourth/rays-after.log) with [matching pixels](../../results/fourth/rays-match.log).
- The third worker generates wing vertices into a disjoint reserved range. Tighter conservative GPU frustum tests reduced visible packets from [808](../../results/fourth/geometry-before.log) to [765](../../results/fourth/geometry-after.log) on the last frame. [Image hashes matched](../../results/fourth/geometry-match.log). GOOSE_THREADS=2 keeps only the audio worker. GOOSE_THREADS=1 runs both jobs inline.
- The [GPU hit cache](../../engine/hit_cache.goose) stores two float4 records per triangle. The 300-frame stationary Path X3 test went from [48.83](../../results/fourth/long-before.log) to [50.01 FPS](../../results/fourth/long-after.log), costing approximately 6.6 MiB. The shorter Hybrid test [regressed](../../results/fourth/hyt-after.log) compared with [direct loads](../../results/fourth/hyt-before.log). The cache defaults to Path X3 only. GOOSE_HIT_CACHE overrides it.
- Earlier campaign logs prefixed campaign- are intermediate runs before the hit cache. Release results use the release- prefix. Diagnostic snapshots and release benchmarks are separate runs.

## Functional checks and release verification

The [clean build](../../results/fourth/clean-build.log) includes 34 passing checks. It exercises the original physics and mixer, both new districts, enemy pursuit and cover, weapon inventory, splash occlusion, lift motion, armor depletion, story timing, skipping, checkpoint restoration and full combat. The [wave experiment](../../results/fourth/wave-tuning.log) tested four base intervals. The chosen 680 ms base subtracts 90 ms per wave number. The scripted player encountered a peak of three active birds at that setting. An idle player remains in the first wave until all three birds are defeated.

The [continuous playback test](../../results/fourth/story-playback.log) recorded a 42.008 s prologue followed by gameplay and a 13.008 s loss sequence. It preceded the final silhouette camera adjustment. Both endings were also checked using timeline captures. The [standalone release test](../../results/fourth/standalone.log) started with only the executable in a clean working directory. X11 input entered New Game, skipped the intro, picked up the shotgun, fired and exited. A separate [rebuilt executable](../../results/fourth/rebuilt.log) rendered the first wave without a window. The two ELF files matched byte for byte. [Release digests](../../results/fourth/assets.sha256) cover the standalone game, source bundle, compiler archive and instructions.
