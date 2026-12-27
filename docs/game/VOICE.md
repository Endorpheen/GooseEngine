# English narration

The 15 spoken lines use the existing English text of the 42-second prologue and the two 13-second endings. The source recordings in [audio/en](../../audio/en/) are generated dialogue assets, not recordings from a commercial game. They were synthesized offline with the Piper CLI using [en_US-bryce-medium](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/bryce/medium/MODEL_CARD). Its model card lists the training dataset as public domain. The model SHA-256 is dc9caa6c313199ffb5ac698b6e542fa6cba388aeaf2731e25262e33b9810aef1. The model and synthesizer are not runtime or build dependencies.

[build.goose](../../build.goose) appends the 22,050 Hz mono PCM payloads and an offset directory to both native executables. Keep the final ELF intact. Stripping the file after the build may remove the bank. The [Goose mixer](../../engine/dialogue.goose) thread preloads all 15 clips into a fixed local Goose array before rendering. It interpolates the samples to 48 kHz, adds a scene-dependent delay and amplitude modulation, and ducks effects and music under speech. With the mixer thread disabled, the serial path reads one complete clip into a fixed 98,304-sample Goose array when the cue changes. There is no runtime synthesis service or network request.

[The cue sheet](../../arena/lines.goose) drives both the subtitles and voice. The protagonist starts hesitantly, raises his voice approaching the Warden and speaks more slowly in captivity. The delivery is synthetic. The final escape line uses a separately timed take to fit the phone shot without shifting pitch.

| Sequence | Lines | Starts in seconds |
|---|---|---|
| Prologue | 0–8 | 0, 4.2, 8.5, 12.5, 17, 21.4, 25.5, 30, 34.3 |
| Escape | 9–11 | 0, 4, 8.3 |
| Captivity | 12–14 | 0, 4.1, 8.4 |

**Settings → Dialogue** adjusts dialogue independently from Music and Effects. Master applies to all three. Existing settings files default to 8/10 for dialogue. Esc, Enter and Space skip the active sequence and clear the queue and voice delay. Continue bypasses the opening.

The [tests](../../tests/narration.goose) check all 15 cues, independent muting and silence after a skip. The [opening](../../results/fifth/voice1.log), [escape](../../results/fifth/voice2.log) and [captivity](../../results/fifth/voice3.log) were rendered to the ALSA null device and captured as stereo PCM. [Recording hashes](../../results/fifth/dialogue.sha256) cover the inputs. Physical speaker behavior was not tested.
