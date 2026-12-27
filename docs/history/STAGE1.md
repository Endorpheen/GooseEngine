# Stage 1 · Fried Goose Arena

This document describes the original Linux x86-64 prototype at `b2c860b`. For the current game see the [main README](../../README.md).

## Run the prototype

From the repository root in an X11 or XWayland session, run `./FriedGooseArena`. The default window is 1280×720. Click inside it to capture the mouse. Move with WASD, turn with the mouse, jump with Space and shoot with the left mouse button or left Ctrl. A hit makes the goose flash and jump and increments HITS. Esc quits. Losing focus releases the mouse. Click to recapture.

![First-person view](../../screenshots/window.png)

The prototype accepts widths from 640 to 3840 at 16:9. It requires a Vulkan graphics queue, a 24- or 32-bit X11 display, glibc and libm. It prefers a discrete GPU and prints the device name, including when a software driver is used.

```sh
GOOSE_WIDTH=1920 ./FriedGooseArena
GOOSE_WIDTH=3840 ./FriedGooseArena
```

## Rebuild

The [SnowWing distribution](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.6-preview-snowwing) came from Endorpheen/Fried-Goose. The compiler source was left unchanged.

| Verified field | Value |
|---|---|
| Binary | `toolchain/fried-goose` |
| Version | Fried Goose v0.3.6-preview SnowWing, Stage 10 |
| Source commit reported by --version | `75723b0eb4012947f2cd6eb7116201145625759b` |
| Release tag and MANIFEST.json commit | `c1a25115b99697a099f52a06863b2c1a8d1383a4` |
| Compiler ELF SHA-256 | `5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d` |
| Archive SHA-256 | `cd11db13a3f4642bcbfeb9f80c970ab8a38ecea25446b5b867aa2b254623608b` |

For a clean checkout of this revision, extract the release first. The commands require access to the release and GitHub CLI.

```sh
mkdir -p toolchain
gh release download v0.3.6-preview-snowwing -R Endorpheen/Fried-Goose -p "*.tar.gz*" -D toolchain
(cd toolchain && sha256sum -c *.tar.gz.sha256 && tar xf *.tar.gz --strip-components=1)
```

The system linker needs libX11, libvulkan, libm and startup objects. GCC only drives the linker for native objects. The [builder](../../build.goose) combines sources into two translation units, calls SnowWing, links the game and runs physics tests. Run these commands in Bash from the root of the stage 1 checkout.

```sh
mkdir -p build screenshots
(cd toolchain && sha256sum -c *.tar.gz.sha256)
echo '5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d  toolchain/fried-goose' | sha256sum -c -
toolchain/fried-goose --version
ulimit -s 1048576
export GOOSE_HOME="$PWD/build" GOOSE_STDLIB="$PWD/toolchain/stdlib" TMPDIR="$PWD/build"
toolchain/fried-goose --threads 1 --emit-native-obj build/builder.o build.goose
gcc -no-pie build/builder.o -o build/builder
build/builder
sha256sum -c results/SHA256SUMS
```

Only the compiler needs the larger stack. The game ran with the normal stack. Rebuilding in this environment yielded identical ELF bytes. Linker or startup object differences on another distribution can change the hash.

## Frame architecture

- [Platform](../../engine/platform.goose) implements Linux x86-64 ABI access, timing and driver record storage. The system libm provides sin, cos, sqrt and floor. Vector math, projection, normals and collisions are implemented in Goose.
- [Vulkan](../../engine/vulkan.goose) creates the device, BGRA8 and D32 targets, pipeline and command buffer. The rasterized image is copied to host-visible memory, preferably cached and coherent. After waiting for the queue, XPutImage and XSync present the frame. Stage 1 had no swapchain or frame overlap.
- [Shaders](../../engine/shaders.goose) emit SPIR-V directly. Vertex positions use push-constant matrix rows. UV coordinates and grain strength control procedural fragment textures. There are no external shader files or texture assets.
- [Mesh generation](../../engine/mesh.goose) builds faces, boxes and faceted ellipsoids. Geometry generation computes flat lighting, stone shades and lava spill. Vertex transforms run on the GPU. There were no dynamic shadows or hand-written CPU SIMD kernels.
- [World simulation](../../engine/world.goose) covers movement, gravity, stepping, AABBs and a pool of 63 projectiles, one target and up to 512 obstacles. Physics steps are at most 8 ms. The prototype let the player walk through the target. Lava was decorative.
- [Window handling](../../engine/window.goose) manages X11, Linux evdev keycodes, mouse input, crosshair and stats. The render size was fixed at startup.
- [Foundry](../../arena/foundry.goose) builds static geometry once. [Goose](../../arena/goose.goose) appends animated geometry for the bird, wings, sparks, fire and projectiles. [Main](../../arena/main.goose) drives the loop and measurements. A new game can replace arena and its source list in the builder. The original hit test assumed a single target.

## Captures

[Center](../../screenshots/altar.png) · [Side passage](../../screenshots/gallery.png) · [Close-up](../../screenshots/fire.png) · [Shot](../../screenshots/hit.png)

The engine wrote BMPs from the Vulkan buffer before the HUD. Netpbm converted them to PNG. The two HUD captures came from xwd. Choose camera 1, 2 or 3 for a new BMP.

```sh
GOOSE_WIDTH=1920 GOOSE_BATCH=1 GOOSE_SHOT=1 ./FriedGooseArena
```

## Compiler findings

The [issue register](../engineering/COMPILER_ISSUES.md) includes the four initial cases. The [vertex stage](../../tests/vertex.goose) failed with code 2 because the release backend supported compute only. The [global array](../../tests/stack.goose) reserved 0x5b8d930 bytes in main, forcing 4,096-vertex batches. The [void main](../../tests/exit.goose) returned 3 after puts. The [exit declaration](../../tests/thread_exit.goose) lowered to syscall 60 and left driver threads alive. An alias for libc exit solved both exit cases.

Inspect stack and exit lowering without running the crashing case. Substitute the respective test name as needed.

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/exit.o tests/exit.goose
objdump -d build/exit.o | head -35
gcc -no-pie build/exit.o -o build/exit
build/exit
echo $?
```

## Original roadmap

1. Add WSI, a swapchain, multiple frames in flight and resize handling.
2. Separate scene, targets, triggers and projectile components. Add hazards and enemy behavior.
3. Move lighting into the fragment stage, add projectile lights and shadows and compare CPU and GPU timing with Vulkan timestamps.
4. Evaluate native SnowWing graphics stages on the same scenes when available.

## Measurements · 27 December 2026

Linux x86-64, Ryzen 9 5950X, 64 GB RAM, NVIDIA GeForce RTX 4070 12 GB, driver 580.196.07. Each window ran on a 3840×2160×24 Xvfb screen with GPU rendering, a stationary camera and active animation. Each run used 30 warmup and 300 timed frames. CLOCK_MONOTONIC covered the loop, Vulkan, readback, XPutImage, HUD and XSync. The virtual display had no physical scanout synchronization. Desktop timings can differ.

| Window | 300 frames | Mean FPS | Mean frame | Peak RSS | Process VRAM |
|---|---:|---:|---:|---:|---:|
| [1920×1080](../../results/1080.log) | 1.067840 s | 280.94 | 3.56 ms | 86.25 MiB | 21.78 MiB |
| [3840×2160](../../results/2160.log) | 2.866866 s | 104.64 | 9.56 ms | 109.98 MiB | 70.66 MiB |

Logs truncate FPS multiplied by 100. getrusage measures peak game RSS excluding the X server. NVML reports graphics memory for the game PID on NVIDIA 0 before teardown. Peak VRAM was not measured.

```sh
GOOSE_WIDTH=1920 GOOSE_FRAMES=300 ./FriedGooseArena
GOOSE_WIDTH=3840 GOOSE_FRAMES=300 ./FriedGooseArena
```

[Physics tests](../../results/physics.log) covered wall stopping, steps, jumping and landing, and projectiles blocked by a wall. The [window test](../../results/input.log) used xdotool on Xvfb. It registered five hits, W moved Z from −5.400 to −3.426 m, Space raised the player 1.304 m, and 104 pixels rotated the camera 0.260 rad. Esc returned status 0 before the frame limit. This run did not separately exercise A, S, D or left Ctrl.
