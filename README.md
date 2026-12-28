# Goose Engine · Fried Goose Arena

Goose Engine is an experimental Vulkan 3D engine for Linux x86-64. Its demo, Fried Goose Arena, opens in a distorted apartment. Explore the baths, conservatory, forest and circus at your own pace. Cross the marked threshold in the central foundry to start the three waves and the final fight with the Cinder Warden. The engine, game, SPIR-V generator, audio mixer, UI, build tool and tests are written in Goose and compiled with Fried Goose SnowWing.

![The Cinder Warden in the Crucible](screenshots/fifth/volume-battle.png)

The development build adds [English narration](docs/game/VOICE.md), a rebuilt apartment, articulated plumage and frame-time profiling. See [Stage 5 measurements and scene comparisons](docs/engineering/STAGE5.md). The v0.4.0 download predates these changes.

[Explore the east baths, moving reflections and underwater rendering](docs/engineering/BATHS.md) · [Portal gallery](docs/engineering/PORTALS.md)

[Woodland and full-resolution blizzard stress tests](docs/engineering/FOREST.md)

[Regional runoff, shoreline optics and return tests](docs/engineering/HYDROLOGY.md)

[Red Canopy, 216 marchers and dynamic sky](docs/engineering/CANOPY.md) · [Circus lighting and 20 stress tests](docs/engineering/CIRCUS.md)

[Rendering](docs/engineering/RENDERING.md) · [Compiler issues](docs/engineering/COMPILER_ISSUES.md) · [Stage 1 prototype](docs/history/STAGE1.md) · [Stage 2 benchmarks](docs/history/BENCHMARKS.md) · [Stage 3 tests and benchmarks](docs/engineering/STAGE3.md)

[Download v0.4.0 for Linux x86-64](https://github.com/Endorpheen/GooseEngine/releases/tag/v0.4.0) · [Run and build](docs/release/RUN-AND-BUILD.txt) · [Field guide](docs/game/CRUCIBLE.md) · [Stage 4 results](docs/engineering/STAGE4.md)

## Play the release

Download `FriedGooseArena` and `SHA256SUMS` from the release. All game resources are procedural and ship inside the executable. Run in a writable directory on a compatible Linux system with glibc 2.34 or newer.

```sh
sha256sum --ignore-missing -c SHA256SUMS
chmod +x FriedGooseArena
./FriedGooseArena
```

## Build and run

Use X11 or XWayland, XRandR, Xext, ALSA, Vulkan 1.2 with a graphics queue, glibc and libm. Install the corresponding development libraries and GCC for linking. SnowWing emits native objects directly. GCC supplies the system startup objects and invokes the linker. The build generates no C source.

The development build uses the [Fried Goose v0.3.7-preview SnowWing release](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.7-preview-snowwing). The original v0.4.0 game release retains its matching 0.3.6 toolchain. Skip this first block if you already have the extracted compiler and matching standard library in `toolchain/`.

```sh
mkdir -p toolchain
gh release download v0.3.7-preview-snowwing -R Endorpheen/Fried-Goose -p "fried-goose-v0.3.7-preview-snowwing-linux-x86_64.tar.gz*" -D toolchain
(cd toolchain && sha256sum -c fried-goose-v0.3.7-preview-snowwing-linux-x86_64.tar.gz.sha256 && tar xf fried-goose-v0.3.7-preview-snowwing-linux-x86_64.tar.gz --strip-components=1)
```

Keep [the voice assets](audio/en/) in the source tree. The builder embeds them in the executable. From the repository root, verify the compiler, build the game and run the tests.

```sh
mkdir -p build screenshots
echo 'a952eb08adae9c4f4ed5898df73205b58a98a90be3e4a7b9b29234337e4ec3e0  toolchain/fried-goose' | sha256sum -c -
toolchain/fried-goose --version
ulimit -s 1048576
export GOOSE_HOME="$PWD/build" GOOSE_STDLIB="$PWD/toolchain/stdlib" TMPDIR="$PWD/build"
toolchain/fried-goose --threads 1 --emit-native-obj build/builder.o build.goose
gcc -no-pie build/builder.o -o build/builder
build/builder
./FriedGooseArena
```

SnowWing v0.3.7-preview reports Git revision `94ac037ff4c32d2e351adc4d35ef8c6e117dcf06`. See the [five-mode compiler comparison](docs/engineering/SNOWWING037.md). The [builder](build.goose) runs the [physics](tests/physics.goose), [encounter](tests/encounter.goose) and [mixer](tests/audio.goose) tests. The [compiler register](docs/engineering/COMPILER_ISSUES.md) includes minimal examples and workarounds.

## Play

On first launch the menu opens at the primary monitor's resolution. Use the mouse or arrow keys to select an item, Enter to confirm and Esc to go back or pause. In Settings, change values with the left and right arrows and choose **Apply / Back**. Alt+Enter switches between fullscreen and windowed mode without changing the desktop resolution. Losing focus releases the mouse.

| Action | Default control |
|---|---|
| Move and look | WASD and mouse |
| Jump | Space |
| Talk or touch a seal | F |
| Answer or offer a seal | 1–3 during dialogue |
| Leave a conversation | Esc, Enter or F |
| View quests and relics | Hold Tab |
| Fire | Left mouse button or left Ctrl |
| Reload | R |
| Pause | Esc |
| Select an unlocked weapon | 1–5 or mouse wheel |
| Skip a story sequence | Esc, Enter or Space |

In Controls, select an action and press its new key. Continue restores a checkpoint saved on pause or exit. The local files `arena.cfg` and `arena.sav` are ignored by Git.

Seven [optional encounters](docs/game/RELICS.md) offer combat bonuses before you cross the red line. Wrong answers and broken promises close that quest for the current run. Continue restores decisions and inventory. New Game clears them.

Start at the [pool deck](screenshots/journey/arrive.png). The red line and **FINAL ARENA** warning mark the start of combat. Defeat three waves of 3, 4 and 5 pelicans to summon the Warden. Ride cyan lift decks, collect purple armor and walk through weapon racks to unlock new ammunition types. The [field guide](docs/game/CRUCIBLE.md) lists all weapon locations.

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

[Stage 3 capture](screenshots/third/arena-4k.png) · [Eye beams](screenshots/third/beam.png) · [Upper gallery](screenshots/third/gallery.png) · [Turbine hall](screenshots/third/turbine.png) · [Path X3](screenshots/third/path.png)

## Architecture

- The [main loop](arena/main.goose), [foundry](arena/foundry.goose), [galleries](arena/annex.goose), [boss model](arena/goose.goose), [enemy behavior](arena/warden.goose), [combat](arena/combat.goose) and [menus](arena/menu.goose) live in the game directory.
- [Mesh generation](engine/mesh.goose) builds static and dynamic triangle lists. [World simulation](engine/world.goose) handles box collisions, steps, jumps and projectiles in substeps of at most 8 ms. [Navigation](engine/navigation.goose) handles routes and segment tests.
- The [Vulkan backend](engine/vulkan.goose) renders linear HDR and distance into RGBA16F with D32 depth, then writes BGRA8. The [SPIR-V encoder](engine/shaders.goose), [lighting](engine/light.goose) and [post-processing](engine/post.goose) are separate modules. Hardware ray queries require device support.
- The [window layer](engine/window.goose) uses X11 and XRandR. [WSI](engine/present.goose) uses a GPU blit, semaphores and vkQueuePresentKHR. Without DRI3 or NV-GLX, a matching virtual display can use Vulkan host memory imported from MIT-SHM, with XPutImage as a fallback. Swapchain VSync selects FIFO. The fallback uses a 60 FPS cap when VSync is requested.
- [UI](engine/ui.goose) draws lettering, meters and panels as triangles. [Audio](engine/audio.goose) mixes 32 voices at 48 kHz stereo with spatial panning, distance attenuation, two feedback delays and separate music, dialogue and effects levels. Set `GOOSE_AUDIO` to an ALSA PCM device and `GOOSE_RECORD` to a path for raw stereo signed 16-bit little-endian samples.

## Capture and measure

For a headless capture with no audio hardware, run

```sh
mkdir -p screenshots
GOOSE_AUDIO=null GOOSE_BATCH=1 GOOSE_WIDTH=1920 GOOSE_SHOT=1 ./FriedGooseArena
```

Choose the menu (1), combat (2), close-up (3), gallery (4), turbine hall (5), inspection glass (6), exhaust hall (7), coolant works (8), pelicans (9), inscriptions (10–14) or a story frame (15) with `GOOSE_SHOT`. BMPs go to `screenshots/`. For a timed run use `GOOSE_FRAMES=300`, `GOOSE_WIDTH=3840` and `GOOSE_QUALITY=3`. Presets 0–3 correspond to Low, Medium, High and Ultra. The benchmark warms up for 30 frames and disables VSync by default. `GOOSE_FIXED=1` advances the simulation at a fixed step while measuring real elapsed time. Match the display size to the render size and check both in the log.

`GOOSE_WSI=1` requests a swapchain. `GOOSE_WSI=0` selects the X11 fallback and `GOOSE_SHM=0` disables shared memory. The [stage 2 gallery](screenshots/game-4k.png) also includes the [settings](screenshots/settings.png), [pause screen](screenshots/pause-4k.png) and [boss](screenshots/warden.png).
