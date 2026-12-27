# Stage 3 · The Cinder Warden

The active fight runs in a 60 × 46 m level with cross-channel bridges, service corridors, cover, two turbine rooms and galleries 3.6 m above the lower floor. The stage 2 footprint was 24 × 26 m. The Warden tracks the last known player location, follows a half-metre navigation grid and tests visibility against solid obstacles. The player can dodge after the target locks. The two beams use separate eye origins and stop at the nearest solid. A floor ring warns of an imminent melee strike. Health thresholds of 40 and 20 change pursuit speed, attack cadence and damage.

![The Cinder Warden in the foundry](../../screenshots/third/arena-4k.png)

[Gallery and supplies](../../screenshots/third/gallery.png) · [Upper deck](../../screenshots/third/turbine.png) · [Beam attack](../../screenshots/third/beam.png) · [Graphics settings](../../screenshots/third/settings.png)

## Artifact investigation

| Before | After | Finding |
|---|---|---|
| [Highlight pass](../../screenshots/third/glow-before.png) | [Filtered radiance](../../screenshots/third/glow-after.png) | Sparse offset sampling reproduced bright edges, including the eye. A filtered HDR mip pyramid replaces the displaced copies. |
| [Head](../../screenshots/third/head-before.png) | [Head](../../screenshots/third/head-after.png) | The opaque image and depth showed a single silhouette. Heat distortion used to affect bright eyes. It now follows the lava mask. Interpolated normals replace flat shading on lofts. |
| [Weapon](../../screenshots/third/gun-before.png) | [Weapon](../../screenshots/third/gun-after.png) | Barrel rings intersected an independent inner shell. Successive sections now share rims. A separate clip-depth range protects the gun from nearby walls. |
| [Raw indirect light](../../screenshots/third/raw-gi.png) | [Probe irradiance](../../screenshots/third/probe-gi.png) | These show different transport estimators. Probe interpolation trades spatial detail for lower variance. |
| [Single-sample noise](../../screenshots/third/noisy.png) | [Guided filter](../../screenshots/third/filtered.png) | A separate RGBA16F attachment permits spatial filtering of indirect radiance without a history buffer. |
| [Open turbine](../../screenshots/third/open.png) | [Inspection glass](../../screenshots/third/glass.png) | The transmissive fixture is present in Hybrid and Path X3. This pair illustrates the fixture, not a controlled performance comparison. |

The old and new head and weapon crops use the same camera. Intermediate captures isolate the specific fixes before later scene changes. The D32 attachment clears each frame, depth testing remains enabled, and the final pass reads the current HDR target. [Byte comparisons](../../results/third/equivalence.log) matched the final frame in single-slot, two-slot and headless tests and matched the audio stream across the array-access optimization. The final two hash entries compare synchronous and deferred X11 presentation in a later 300-frame run. The same temporary filename was reused in those separate runs. These checks cover fixed samples, not every possible driver or display configuration.

Use GOOSE_SHOT=2 and set GOOSE_PASS for a diagnostic capture. Values 1 and 2 show the pre-tone-mapped scene with and without flames, 3 visualizes stored distance, 4 glow, 5 thermal displacement difference, 6 screen-space occlusion, 7 edge-filter difference, 8 screen-space reflection, 9 normals, 10 the scene without the gun, 11 [directional visibility](../../screenshots/third/shadows.png), 12 [local ray visibility](../../screenshots/third/ray-visibility.png), 13 indirect radiance and 14 reconstructed indirect light. Enable the corresponding lighting feature when checking a pass. These are visualizations, not raw dumps of a D32 attachment.

## Native 4K performance

Linux x86-64, Ryzen 9 5950X, 64 GB RAM, NVIDIA GeForce RTX 4070 12 GB, driver 580.196.07. The NVIDIA Vulkan device rendered 3840 × 2160 at Ultra. The 24-bit Xvfb screen used the same extent and two MIT-SHM slots. No dynamic resolution, upscaling or frame interpolation was used. The results describe this virtual display, not a physical desktop or a direct swapchain. The user had separately confirmed that stage 2 launched on the desktop.

Each run used 30 warmup and 300 timed frames. GOOSE_FIXED advances gameplay by 1/60 second, mixes 800 stereo frames into ALSA null and hides changing FPS text. Real elapsed time is measured independently. The player stays at spawn while the boss moves and attacks. Each run ended with two attacks, two damage events and 46 health. The run covers the opening of phase 1, not a complete playthrough or every possible camera position. The turbine inspection panes add a small amount of geometry to Hybrid and Path X3. No competing engine was benchmarked.

| Renderer | FPS | Mean ms | p50 ms | p95 ms | p99 ms | Worst ms | Frames over 16.67 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Raster](../../results/third/ultra-raster.log) | 96.96 | 10.31 | 9.94 | 11.41 | 12.47 | 21.60 | 1 |
| [RT Shadows](../../results/third/ultra-visibility.log) | 75.66 | 13.22 | 12.87 | 14.29 | 14.67 | 30.47 | 1 |
| [RT Probes](../../results/third/ultra-final.log) | 74.08 | 13.50 | 13.35 | 14.72 | 15.81 | 30.28 | 1 |
| [Hybrid](../../results/third/ultra-hybrid.log) | 50.14 | 19.94 | 19.64 | 21.14 | 21.95 | 39.58 | 299 |
| [Path X3](../../results/third/ultra-path.log) | 16.09 | 62.14 | 61.81 | 65.31 | 66.52 | 122.35 | 299 |

| Renderer | Process CPU % | Device GPU % | Vulkan GPU ms | Peak RSS MiB | Process VRAM MiB |
|---|---:|---:|---:|---:|---:|
| Raster | 108.72 | 80.63 | 7.68 | 226.68 | 253.97 |
| RT Shadows | 92.78 | 92.00 | 11.57 | 362.87 | 359.41 |
| RT Probes | 83.47 | 91.80 | 12.02 | 335.78 | 359.53 |
| Hybrid | 59.12 | 95.04 | 18.28 | 364.62 | 423.22 |
| Path X3 | 21.62 | 97.27 | 59.19 | 376.59 | 423.22 |

The first four non-probe modes were tested at efe576c. Probe runs at 85c6ccd and later revisions yielded [74.41](../../results/third/ultra-probes.log), [74.80](../../results/third/probes-repeat-1.log), [74.56](../../results/third/probes-repeat-2.log) and [74.08 FPS](../../results/third/ultra-final.log). The last run followed the scene initialization split at cfd7f72. The fixed 4K capture was byte-identical across the split. The first four modes have one long run each. Neither the 60 FPS average target nor the 16.67 ms frame budget was met by Hybrid or per-surface Path X3.

[Timing code](../../engine/metrics.goose) uses process CPU time divided by wall time, so 100% corresponds to one logical core. NVML reports sampled utilization of the entire NVIDIA adapter, including other clients. There is no separate RT-core counter. Vulkan timestamps bracket command-buffer work including acceleration updates, drawing and output copies. Host and GPU intervals overlap. Their durations cannot be added to recover wall time. The frame histogram uses 10 µs bins with a final overflow bin. The separately logged worst frame uses the actual interval. RSS excludes Xvfb. NVML reads the game's allocated VRAM before teardown, not the peak.

## Reproduce

Build from the [main README](../../README.md). Run Xvfb on a free display in one terminal. Run the tests from the project root in another. Use a fresh configuration path and a Linux host with the required Vulkan extensions. Set VK_DRIVER_FILES to your NVIDIA ICD manifest if necessary.

```sh
Xvfb :188 -screen 0 3840x2160x24 -nolisten tcp -noreset
```

```sh
export DISPLAY=:188 GOOSE_AUDIO=null GOOSE_CONFIG=build/bench.cfg
export GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_FRAMES=300 GOOSE_QUALITY=3
export GOOSE_WSI=0 GOOSE_SHM=1 GOOSE_OVERLAP=1
GOOSE_RT=0 ./FriedGooseArena
GOOSE_RT=1 ./FriedGooseArena
GOOSE_RT=2 ./FriedGooseArena
GOOSE_RT=3 ./FriedGooseArena
GOOSE_RT=4 ./FriedGooseArena
```

Mode 4 logs the underlying hardware visibility mode 1 followed by the dynamic probe grid dimensions. Check the actual device, width, height, output method and quality in every log. The [build hash](../../results/third/SHA256SUMS) applies to the tested local toolchain. Different system startup objects or linkers can change it.

## Other checks

- [21 tests](../../results/third/tests.log) include both gallery approaches, collision under the upper deck, enemy navigation, beam occlusion, melee, phases, pickups, save restoration and the mixer. A stationary player loses. A deterministic test player strafes, retreats from slams and wins with 60 hits after reloading. The test drives the normal combat and movement functions, not a rendered human playthrough.
- [Window input](../../results/third/controls.log) exercised fire, lateral movement, jump, mouse rotation, pause and fullscreen switching. [Ray menu test](../../results/third/rt-menu.log) selected Path X3 and exposure compensation before entering play.
- The [synchronous baseline](../../results/third/sync.log) averaged 63.78 FPS. [Deferring X11 synchronization](../../results/third/deferred.log) produced 66.06 FPS. [Event-driven mouse input](../../results/third/async.log) reached 93.94 FPS in the same early raster test. These are intermediate revisions.
- The [serial](../../results/third/serial.log) and [parallel](../../results/third/parallel.log) mixer runs produced matching final frame and PCM bytes. The mixer timing field measures submission time when asynchronous. Individual runs do not establish a general advantage over other engines.
