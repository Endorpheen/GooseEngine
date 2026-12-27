# Stage 2 · Modern Fried Goose Arena · 27 December 2026

**70.68 FPS at 3840×2160 High** in a fullscreen Xvfb window on an RTX 4070. This met the average frame-rate target on this presentation path. There was no physical desktop benchmark or comparison with other engines.

## Method

The [native executable](../../results/modern/SHA256SUMS) came from commit 343cdad. The machine ran Linux x86-64 on a Ryzen 9 5950X with 64 GB RAM and a 12 GB NVIDIA GeForce RTX 4070 using driver 580.196.07. Vulkan rendered on NVIDIA. The window matched the 24-bit Xvfb screen. The benchmark session had no DISPLAY and could not connect to a physical desktop.

With GOOSE_FRAMES set, GOOSE_FIXED=1 advances simulation by 1/60 s and mixes 800 stereo frames per rendered frame into ALSA null. Changing FPS text was hidden. The stationary camera viewed 197,265 vertices at the beginning and end of the run with animation active and no input. CLOCK_MONOTONIC measured CPU preparation, physics, audio, rendering, queue waits and presentation. The queue drained after 30 warmup frames and again after the last timed frame. The frame cap and VSync were off.

RSS is the game's getrusage peak, excluding Xvfb. VRAM is the NVML graphics-process reading on NVIDIA device 0 before cleanup. It is an instantaneous value. Logs truncate FPS to hundredths and frame time to microseconds. Both memory columns use MiB.

## Fullscreen Xvfb with two MIT-SHM slots, 300 frames

| Resolution | Preset | FPS | ms/frame | RSS | VRAM |
|---|---|---:|---:|---:|---:|
| [1920×1080](../../results/modern/1080-high.log) | High | 96.05 | 10.41 | 119.96 | 49.16 |
| [3840×2160](../../results/modern/2160-low.log) | Low | 73.27 | 13.65 | 191.09 | 166.34 |
| [3840×2160](../../results/modern/2160-medium.log) | Medium | 71.42 | 14.00 | 192.53 | 166.34 |
| [3840×2160](../../results/modern/2160-high.log) | High | 70.68 | 14.15 | 192.92 | 166.34 |
| [3840×2160](../../results/modern/2160-ultra.log) | Ultra | 70.83 | 14.12 | 193.22 | 166.34 |

One run per row cannot establish a meaningful advantage from the 0.15 FPS difference between High and Ultra. The original measurements used averages without minimum FPS or percentiles.

## Presentation comparison

At 4K High over 300 frames, [one MIT-SHM slot](../../results/modern/2160-single.log) yielded 49.96 FPS and 20.01 ms. [Two slots](../../results/modern/2160-high.log) yielded 70.68 FPS and 14.15 ms. Overlapping presentation with work on the next frame increased throughput by about 41.5% and RSS from 165.53 to 192.92 MiB.

The following 4K High tests used the same 60 frames after 30 warmup frames.

| Presentation | FPS | ms/frame | RSS | VRAM |
|---|---:|---:|---:|---:|
| [Vulkan swapchain, Immediate](../../results/modern/2160-wsi.log) | 3.35 | 297.75 | 207.32 | 263.10 |
| [XPutImage](../../results/modern/2160-60-xput.log) | 46.40 | 21.55 | 137.40 | 166.34 |
| [MIT-SHM, two slots](../../results/modern/2160-60-shm.log) | 74.18 | 13.48 | 167.31 | 166.34 |

The [longer XPutImage run](../../results/modern/2160-xput.log) reached only 23.15 FPS. The source of this variation was not established. Virtual X server swapchain timings cannot predict compositor performance. The application tries the swapchain by default on DRI3 or NV-GLX.

Headless runs still copy back to host memory and execute serially. Their elapsed time includes more than GPU work. [1080p High](../../results/modern/1080-batch.log) reached 88.49 FPS and [4K High](../../results/modern/2160-batch.log) reached 69.52 FPS.

## Reproduction

Follow the [build instructions](../../README.md) with the stage 2 revision. Start Xvfb on an unused display and run the second block from the repository root in another terminal. Use 1920x1080 and width 1920 for the smaller screen. Use a fresh configuration path to obtain defaults.

```sh
Xvfb :188 -screen 0 3840x2160x24 -nolisten tcp -noreset
```

```sh
export DISPLAY=:188 GOOSE_CONFIG=build/bench.cfg GOOSE_AUDIO=null
export GOOSE_FIXED=1 GOOSE_WIDTH=3840 GOOSE_FRAMES=300 GOOSE_QUALITY=2
./FriedGooseArena
GOOSE_OVERLAP=0 ./FriedGooseArena
GOOSE_BATCH=1 ./FriedGooseArena
GOOSE_FRAMES=60 GOOSE_WSI=1 ./FriedGooseArena
GOOSE_FRAMES=60 GOOSE_WSI=0 GOOSE_SHM=0 ./FriedGooseArena
GOOSE_FRAMES=60 GOOSE_WSI=0 GOOSE_SHM=1 ./FriedGooseArena
```

## Functional checks

- [Build tests](../../results/modern/tests.log) covered walls, steps, jumping and landing, projectile blocking, panning after turning, attenuation, independent levels and 32 voices with reverb.
- [Menu and input tests](../../results/modern/menu.log) used X11 events. After changes to graphics, volume and the forward key binding to F, [restarting](../../results/modern/restart.log) restored windowed mode, Continue and controls. Credits opened successfully.
- [Two Alt+Enter toggles](../../results/modern/toggle.log) changed the actual window geometry from 3840×2160 to 1280×720 and back. The game then registered four hits and paused. This timing includes graphics recreation and screenshot capture.
- [The full fight](../../results/modern/victory.log) registered 60 hits with reloading, opened [Victory](../../screenshots/victory.png) and returned to the main menu.
- The restart run handled 131,161 stereo frames without overflowing the queue. PCM peaks were −9.01 and −9.67 dBFS with RMS levels of −20.31 and −21.29 dBFS. This verified digital output and ALSA null. Physical speakers were unavailable. Goose synthesizes the music and effects. The Sound recording could not be saved locally and was never bundled.

Earlier logs named early-depth, before-early-depth, shared and overlap use intermediate builds with variable animation steps. They are excluded from the final tables.
