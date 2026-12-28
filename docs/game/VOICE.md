# English narration

The 15 spoken lines use the existing English text of the 42-second prologue and the two 13-second endings. The source recordings in [audio/en](../../audio/en/) are generated dialogue assets, not recordings from a commercial game. They were synthesized offline with the Piper CLI using [en_US-bryce-medium](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/bryce/medium/MODEL_CARD). Its model card lists the training dataset as public domain. The model SHA-256 is dc9caa6c313199ffb5ac698b6e542fa6cba388aeaf2731e25262e33b9810aef1. The model and synthesizer are not runtime or build dependencies.

[build.goose](../../build.goose) appends the 22,050 Hz mono PCM payloads and an offset directory to both native executables. Keep the final ELF intact. Stripping the file after the build may remove the bank. The [Goose mixer](../../engine/dialogue.goose) thread preloads all 15 clips into a fixed local Goose array before rendering. It interpolates the samples to 48 kHz, adds a scene-dependent delay and amplitude modulation, and ducks effects and music under speech. With the mixer thread disabled, the serial path reads one complete clip into a fixed 114,688-sample Goose array when the cue changes. There is no runtime synthesis service or network request.

[The cue sheet](../../arena/lines.goose) drives both the subtitles and voice. The protagonist starts hesitantly, raises his voice approaching the Warden and speaks more slowly in captivity. The delivery is synthetic. The final escape line uses a separately timed take to fit the phone shot without shifting pitch.

| Sequence | Lines | Starts in seconds |
|---|---|---|
| Prologue | 0–8 | 0, 4.2, 8.5, 12.5, 17, 21.4, 25.5, 30, 34.3 |
| Escape | 9–11 | 0, 4, 8.3 |
| Captivity | 12–14 | 0, 4.1, 8.4 |

**Settings → Dialogue** adjusts dialogue independently from Music and Effects. Master applies to all three. Existing settings files default to 8/10 for dialogue. Esc, Enter and Space skip the active sequence and clear the queue and voice delay. Continue bypasses the opening.

The [tests](../../tests/narration.goose) check all 15 cues, independent muting and silence after a skip. The [opening](../../results/fifth/voice1.log), [escape](../../results/fifth/voice2.log) and [captivity](../../results/fifth/voice3.log) were rendered to the ALSA null device and captured as stereo PCM. [Recording hashes](../../results/fifth/dialogue.sha256) cover the inputs. Physical speaker behavior was not tested.

## Sample timing and fixed captures

The [dialogue mixer](../../engine/dialogue.goose) uses an integer 48 kHz cursor. A block crossing a cue boundary is decoded in separate ranges, including the beginning of the next recording in the same block. Source interpolation and tremor use absolute sample positions. A discrepancy above 2,496 output frames (52 ms) seeks to the camera interval and clears delayed speech. A long stall can still skip elapsed speech. In normal playback the camera uses wall time. Audio scheduling carries fractional frames into the next call.

The [boundary test](../../tests/narration.goose) compares a 6,144-frame block starting 12 ms before a line change with separate blocks of 576 and 5,568 frames. Across 12 transitions, the [original decoder](../../results/fifth/voice-before.log) differed at 66,364 clean mono samples above a tolerance of 1e-8. The [updated suite](../../results/fifth/sync-tests.log) reported zero differences and matched all 12 worker blocks. Other checks cover the duration of all 15 recordings against the caption schedule, a seek across an entire line, interpolation against source PCM, queue clearing and skip silence.

### Reproduce the full sequences

Use a fresh configuration, an X server matching the requested dimensions and the [benchmark setup](../engineering/STAGE5.md). GOOSE_FIXED=1 with GOOSE_FILM and no still-shot override advances the camera and captions by 1/60 s and mixes 800 stereo frames per tick. The first 30 rendered frames are warmup. These counts include one frame after the transition, so the captures contain 2,016,800 stereo frames for the opening and 624,800 for each ending.

```sh
export GOOSE_WIDTH=3840 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_THREADS=7
export GOOSE_FIXED=1 GOOSE_AUDIO=null GOOSE_CAPTURE_LAST=1
for film in 1 2 3
do
    frames=751
    if test "$film" = 1; then frames=2491; fi
    GOOSE_FILM=$film GOOSE_FRAMES=$frames GOOSE_RECORD=build/sync-$film.pcm ./FriedGooseArena
done
```

For the serial control use a 1280 × 720 X server, GOOSE_WIDTH=1280, GOOSE_WSI=0, GOOSE_RT=0 and GOOSE_THREADS=1 with separate output paths. The [opening](../../results/fifth/syncSingle-1.log), [escape](../../results/fifth/syncSingle-2.log) and [captivity](../../results/fifth/syncSingle-3.log) produced [byte-identical PCM](../../results/fifth/sync-pcm.log) to their corresponding threaded captures. These are digital audio checks with ALSA null. They do not measure physical device latency or guarantee synchronization under every real-time stall.

### RTX 4070, native 4K Ultra Path X3

| Scene | Cues | FPS | 1% low | 0.1% low | P99 ms | Worst ms | Over 16.67 ms | CPU % | GPU % | Peak RSS MiB | VRAM MiB |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [Opening](../../results/fifth/sync-1.log) |9|80.73|62.94|61.64|15.675|16.256|0|51.01|98.28|723.94|1158.47|
| [Escape](../../results/fifth/sync-2.log) |3|90.97|63.87|62.98|15.515|15.877|0|65.78|98.75|719.61|1158.47|
| [Captivity](../../results/fifth/sync-3.log) |3|66.37|57.34|56.76|17.365|17.617|40|15.06|99.00|719.18|1158.47|

Each scene had one measured run. Captivity missed the frame budget despite averaging over 60 FPS. The simulation rate is fixed while FPS measures actual elapsed render time.
