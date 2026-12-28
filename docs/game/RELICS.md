# Relics of the Crucible

Look for masked figures with luminous eyes. Face one within three metres and press **F**. Choose a numbered answer or leave with **Esc**. Correct answers reveal two nearby floating seals. Close the dialogue, walk up to the requested seal, face it and press **F**. Return to the speaker and choose whether to offer or destroy it. Hold **Tab** to review instructions and inventory. A wrong answer, a wrong seal or a destroyed offering permanently forfeits that reward for this run.

Each decision saves automatically. A conversation can be reopened at its current line. Crossing into the final arena ends exploration. No relic is required to fight.

| Speaker | Search area | Passive effect |
|---|---|---|
| Nurse Brine | West pool deck near arrival | Recover 2 HP after surviving a hit costing at least 3 HP |
| Delegate Molt | South entrance to the conservatory | Gain 30 armor at arena entry, capped at 100 |
| Mister Hush | Circus entrance from the baths | Reduce firing intervals by 20% |
| The White Tracker | Forest trail beyond the dome | Increase projectile speed by 30% |
| Abbot Cinder | Foundry near the passage to the baths at negative Z | Deal one extra damage per direct hit on the Warden |
| Deacon Ash | Lower exhaust hall, east of center | Advance reload timers 50% faster |
| Sister Rime | Lower coolant works, east of center | Extend post-hit protection from 0.48 to 0.72 seconds |

## Implementation

[Quest transitions](../../engine/rpg.goose) use up to 128 ordered edges across 32 quest graphs. A node accepts an event, optionally requires and consumes an item, awards a unique item and selects the next node. The first matching edge whose conditions pass wins. Inventory has 52 unique slots. Save version 250 appends the exact inventory mask and 32 node indices to version 249. Older checkpoints start with empty progress. The previous binary cannot read the new format.

[Game rules and subtitles](../../arena/oracles.goose) assign event IDs to answers and world interactions. [The masked figures](../../arena/medium.goose) share a procedural skeleton. Head motion, jaw opening, blinking and arm gestures use CPU joint transforms. The mouth follows the completed speech block's amplitude, without phoneme tracking.

The 35 [English recordings](../../audio/en/oracles/) use the same offline [Piper voice](VOICE.md) as the story with pitch shifts of +185, −210, +280, −340, −105, +85 and −270 cents in table order. The builder embeds them in the executable. The mixer uses the existing dialogue volume and reads one encounter cue at a time into fixed Goose storage.

## Checks

Run the [standard build](../../README.md#build-and-run) for [quest checks](../../tests/oracles.goose) and [both combat replays](../../tests/flock.goose). Interaction tests position the camera at collision-free samples around each target. They do not walk every connecting corridor. Capture a conversation by setting `GOOSE_SHOT=17 GOOSE_ORACLE=1 GOOSE_RT=3 GOOSE_QUALITY=3 GOOSE_WIDTH=1280 GOOSE_AUDIO=null ./FriedGooseArena`. Use IDs 1 through 7 in table order. The output is `screenshots/baths.bmp`.

[Conversation capture in the baths](../../screenshots/fifth/nurse-brine.png)

The [threaded run](../../results/fifth/relic-tests.log) and [serial run](../../results/fifth/relic-serial.log) cover wrong answers, wrong seals, broken offerings, checkpoint migration, jaw activity and combat. With fixed simulation steps of 1/60 second, the controller defeated 12 pelicans and the Warden in 1,687 frames with 45 HP remaining without relics. With all seven, it finished in 1,003 frames with 100 HP. These are scripted outcomes, not human difficulty estimates.

The [separate unassisted GPU replay](../../results/fifth/relic-free.log) on RTX 4070 under Xvfb reached 53.52 FPS, 43.15 FPS at 1% low and 22.725 ms P99. It covers combat only. Reproduce on a 3840 × 2160 display with ALSA null using:

```sh
GOOSE_CONFIG=build/fifth/bench.cfg GOOSE_AUDIO=null GOOSE_WIDTH=3840 GOOSE_FIXED=1 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_REPLAY=1 GOOSE_GPU_WINDOWS=1 GOOSE_CAPTURE_LAST=1 GOOSE_FRAMES=1657 ./FriedGooseArena
```
