# Goose Engine · Fried Goose Arena

Goose Engine is an experimental Vulkan 3D engine for Linux x86-64. Its demo, Fried Goose Arena, pits the player against the Cinder Warden in a volcanic foundry. The engine, game, SPIR-V generator, audio mixer, UI, build tool and tests are written in Goose and compiled with Fried Goose SnowWing.

![Fried Goose Arena main menu](screenshots/third/menu.png)

[Rendering](docs/engineering/RENDERING.md) · [Compiler issues](docs/engineering/COMPILER_ISSUES.md) · [Stage 1 prototype](docs/history/STAGE1.md) · [Stage 2 benchmarks](docs/history/BENCHMARKS.md) · [Stage 3 tests and benchmarks](docs/engineering/STAGE3.md)

## Build and run

Use X11 or XWayland, XRandR, Xext, ALSA, Vulkan 1.2 with a graphics queue, glibc and libm. Install the corresponding development libraries and GCC for linking. SnowWing emits native objects directly. GCC supplies the system startup objects and invokes the linker. The build generates no C source.

The compiler is distributed separately. You need access to the [SnowWing release](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.6-preview-snowwing). Skip this first block if you already have the extracted compiler and matching standard library in `toolchain/`.

```sh
mkdir -p toolchain
gh release download v0.3.6-preview-snowwing -R Endorpheen/Fried-Goose -p "*.tar.gz*" -D toolchain
(cd toolchain && sha256sum -c *.tar.gz.sha256 && tar xf *.tar.gz --strip-components=1)
```

From the repository root, verify the compiler, build the game and run the tests.

```sh
mkdir -p build screenshots
echo '5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d  toolchain/fried-goose' | sha256sum -c -
toolchain/fried-goose --version
ulimit -s 1048576
export GOOSE_HOME="$PWD/build" GOOSE_STDLIB="$PWD/toolchain/stdlib" TMPDIR="$PWD/build"
toolchain/fried-goose --threads 1 --emit-native-obj build/builder.o build.goose
gcc -no-pie build/builder.o -o build/builder
build/builder
./FriedGooseArena
```

SnowWing v0.3.6-preview reports Git revision `75723b0eb4012947f2cd6eb7116201145625759b`. The [builder](build.goose) runs the [physics](tests/physics.goose), [encounter](tests/encounter.goose) and [mixer](tests/audio.goose) tests. The [compiler register](docs/engineering/COMPILER_ISSUES.md) includes minimal examples and workarounds.

## Play

On first launch the menu opens at the primary monitor's resolution. Use the mouse or arrow keys to select an item, Enter to confirm and Esc to go back or pause. In Settings, change values with the left and right arrows and choose **Apply / Back**. Alt+Enter switches between fullscreen and windowed mode without changing the desktop resolution. Losing focus releases the mouse.

| Action | Default control |
|---|---|
| Move and look | WASD and mouse |
| Jump | Space |
| Fire | Left mouse button or left Ctrl |
| Reload | R |
| Pause | Esc |

In Controls, select an action and press its new key. Continue restores a checkpoint saved on pause or exit. The local files `arena.cfg` and `arena.sav` are ignored by Git.

Move sideways when the Warden locks its aim. Solid cover stops eye beams. Leave the red circle before a slam. Cross the lava bridges to reach the side rooms and elevated escape routes. Green crosses restore health and gold cells replenish ammunition.

## Graphics modes

Choose **Settings → Ray Tracing** and then **Apply / Back**. Use **RT Probes** for dynamic indirect lighting at interactive frame rates on the tested RTX 4070. **Path X3** is the slower per-surface reference mode. The graphics preset and ray mode are independent. The Exposure EV control adjusts the HDR signal before tone mapping.

| GOOSE_RT | Mode | Lighting |
|---:|---|---|
| 0 | Raster | Filtered directional shadows and screen-space reflections |
| 1 | RT Shadows | Hardware visibility queries for the moving emitter |
| 2 | Hybrid | Secondary reflection and transmission rays on selected materials |
| 3 | Path X3 | Up to three secondary interactions and spatial denoising |
| 4 | RT Probes | Direct ray shadows plus a dynamic world-space irradiance lattice |

Set the environment variable only to override the menu. Modes 1–4 require Vulkan acceleration structures, buffer device addresses and ray queries. To play with probes on the primary display, run `GOOSE_RT=4 ./FriedGooseArena`. Select Ultra in Settings for the quality used in the report.

[Native 4K capture](screenshots/third/arena-4k.png) · [Eye beams](screenshots/third/beam.png) · [Upper gallery](screenshots/third/gallery.png) · [Turbine hall](screenshots/third/turbine.png) · [Path X3](screenshots/third/path.png)

## Architecture

- The [main loop](arena/main.goose), [foundry](arena/foundry.goose), [galleries](arena/annex.goose), [boss model](arena/goose.goose), [enemy behavior](arena/warden.goose), [combat](arena/combat.goose) and [menus](arena/menu.goose) live in the game directory.
- [Mesh generation](engine/mesh.goose) builds static and dynamic triangle lists. [World simulation](engine/world.goose) handles box collisions, steps, jumps and projectiles in substeps of at most 8 ms. [Navigation](engine/navigation.goose) handles routes and segment tests.
- The [Vulkan backend](engine/vulkan.goose) renders linear HDR and distance into RGBA16F with D32 depth, then writes BGRA8. The [SPIR-V encoder](engine/shaders.goose), [lighting](engine/light.goose) and [post-processing](engine/post.goose) are separate modules. Hardware ray queries require device support.
- The [window layer](engine/window.goose) uses X11 and XRandR. [WSI](engine/present.goose) uses a GPU blit, semaphores and vkQueuePresentKHR. Without DRI3 or NV-GLX, a matching virtual display can use Vulkan host memory imported from MIT-SHM, with XPutImage as a fallback. Swapchain VSync selects FIFO. The fallback uses a 60 FPS cap when VSync is requested.
- [UI](engine/ui.goose) draws lettering, meters and panels as triangles. [Audio](engine/audio.goose) mixes 32 voices at 48 kHz stereo with spatial panning, distance attenuation, two feedback delays and separate music and effects levels. Set `GOOSE_AUDIO` to an ALSA PCM device and `GOOSE_RECORD` to a path for raw stereo signed 16-bit little-endian samples.

## Capture and measure

For a headless capture with no audio hardware, run

```sh
GOOSE_AUDIO=null GOOSE_BATCH=1 GOOSE_WIDTH=1920 GOOSE_SHOT=1 ./FriedGooseArena
```

Choose the menu (1), combat (2), close-up (3), gallery (4), turbine hall (5) or inspection glass (6) with `GOOSE_SHOT`. BMPs go to `screenshots/`. For a timed run use `GOOSE_FRAMES=300`, `GOOSE_WIDTH=3840` and `GOOSE_QUALITY=3`. Presets 0–3 correspond to Low, Medium, High and Ultra. The benchmark warms up for 30 frames and disables VSync by default. `GOOSE_FIXED=1` advances the simulation at a fixed step while measuring real elapsed time. Match the display size to the render size and check both in the log.

`GOOSE_WSI=1` requests a swapchain. `GOOSE_WSI=0` selects the X11 fallback and `GOOSE_SHM=0` disables shared memory. The [stage 2 gallery](screenshots/game-4k.png) also includes the [settings](screenshots/settings.png), [pause screen](screenshots/pause-4k.png) and [boss](screenshots/warden.png).
