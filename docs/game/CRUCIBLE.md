# The Crucible · Field guide

**New Game** starts a 42-second first-person prologue. Press Esc, Enter or Space to skip any story sequence. **Continue** resumes the checkpoint without replaying the prologue. The prologue and the two 13-second endings use the same live Vulkan renderer, procedural geometry, spatial mixer and camera as the playable level.

The narrator has lost touch with reality after taking too much LSD. In the Crucible, the exit belongs to the Cinder Warden. The only route home is through its flock. The clock, window bars and telephone connect the apartment to the hallucination. The ending depends on who survives.
## Explore before fighting

Both the [last prologue shot](../../screenshots/journey/handoff.png) and the [first playable view](../../screenshots/journey/arrive.png) face the pool. Skipping the film puts you in the same place. There is no countdown. You can swim, collect gear, return to visited rooms and save before summoning the flock.

- Cross the north end of the pool deck for the [Red Canopy](../engineering/CANOPY.md).
- Follow the south opening to [The Last Applause](../engineering/CIRCUS.md). The eclipse hall also connects to the tent.
- Leave by either western opening marked EXIT TO FOUNDRY for the rose colonnade, side galleries, lifts and outer industrial halls.

The central foundry is the final arena. Its four side doors and southern entrance have red floor strips. The [approach warning](../../screenshots/journey/walk-350.png) appears before the trigger. [Crossing the line](../../screenshots/journey/walk-450.png) starts the encounter once. Leaving afterwards does not cancel it. The threshold does not reset weapons, health, armor or supplies. Wave zero in the existing save layout preserves exploration. Earlier saves with a positive wave resume their encounter.

The [journey tests](../../results/fifth/journey-tests.log) exercise both prologue exits, a peaceful checkpoint and actual movement through the gate. Use the [profile setup](../engineering/STAGE5.md) with GOOSE_JOURNEY=1, GOOSE_RT=2, GOOSE_CAPTURE_LAST=1 and GOOSE_REPLAY unset to check [350 frames before entry](../../results/fifth/walk-350.log) and [450 frames after entry](../../results/fifth/walk-450.log). The separate [full encounter benchmark](../../results/fifth/final-replay.log) uses GOOSE_REPLAY=1 to keep the historical combat origin for comparisons.


## Fight

Three finite waves contain three, four and five demon pelicans. The HUD shows the wave and total enemies left. A dive starts with a shriek and a 350 ms warning. Move aside or put solid cover between you and the attacker. The first two waves take two plasma hits per bird and the third takes three. After the twelfth kill a vortex opens for 2.4 seconds. The Warden arrives near the player. Its menu appearance and cinematic silhouette are previews, not active enemies.

The boss has 60 health. At 40 and 20 health it changes phase. Break line of sight or strafe after the eye beams lock. Retreat from a red slam ring. A purple breastplate adds 45 armor up to 100. Armor pays up to two thirds of each damage event, rounded down, until depleted. Health crosses restore up to 38 points. The purple pickup returns after 18 seconds and ordinary health and ammo return after 12 seconds.

## Weapons

Walk through a weapon rack to unlock and equip its weapon. A repeat pickup grants its ammunition. Racks replenish after 22 seconds. Number keys 1–5 select owned weapons, the mouse wheel cycles through them and R reloads. Dropped projectiles retain the damage type of the weapon that fired them.

| Key | Weapon | Ammo | Magazine | Fire interval | Effect |
|---|---|---|---:|---:|---|
| 1 | Plasma | Cells | 36 | 180 ms | Single cyan plasma sphere |
| 2 | Arc Shotgun | Shells | 8 | 790 ms | Seven separate pellets per shell |
| 3 | Ripper | Bolts | 72 | 74 ms | Rotating barrels and rapid green tracers |
| 4 | Hell Rocket | Rockets | 4 | 930 ms | Seven direct damage and a 3.45 m blast radius |
| 5 | Singularity | Cores | 2 | 1,530 ms | Sixteen direct damage and a 5.22 m blast radius |

The Singularity can carry only three spare cores. Use its limited supply deliberately. Gold ammo pickups refill the equipped weapon. The boss arrival grants extra plasma cells. Walls block splash damage. Each weapon has a distinct recoil or moving mechanism, muzzle effect, projectile and synthesized sound.

## Navigation

The foundry occupies 60 × 86 m, up from 60 × 46 m in stage 3. Coordinates below are in metres, with positive Z toward the furnace wheel from the initial position. The central crosses over the lava lead to the east and west turbine rooms. The original north and south galleries have openings at X = ±8 and ±21 on two levels.

- The **Exhaust Cathedral** is beyond Z = 23. Orange strips mark the upper bridge. The **Coolant Works** beyond Z = −23 uses cyan illumination and cooling towers.
- Platforms at (22.64, 2) and (−22.64, −2) connect the ground and 3.6 m galleries. The two central lifts at (0, ±31.01) reach 6 m. Stand on the cyan outline. The decks move automatically and dwell for 2.4 seconds at each stop.
- A pair of stairways in each new hall connects the upper gallery with the six-metre bridge. Another pair links the outer gallery to the ground. Underpasses remain open. Entering beneath a descending platform stops it before it intersects the player.

| Pickup | X | Z | Elevation |
|---|---|---|---|
| Arc Shotgun | −2.07 or −14.55 | −8.12 or 7.72 | Ground |
| Ripper | 5.29 or 14.41 | −8.84 or −7.89 | Ground |
| Hell Rocket | 0 or 21.3 | −20.21 or 28.7 | 3.6 m |
| Singularity | 0 or −8 | 34.18 or −34.04 | 6 m |

## Wall markings

The foundry uses a procedural stencil alphabet. Each line is mounted in 3D with worn emissive paint, raised borders and fasteners. The following views come from the engine.

[South gallery — C++ MUST DIE](../../screenshots/fourth/stencil10.png) · [Furnace — GOOSE ON FIRE](../../screenshots/fourth/stencil11.png) · [Entry — WELCOME TO THE CRUCIBLE](../../screenshots/fourth/stencil12.png) · [Coolant Works — POWERED BY GOOSE](../../screenshots/fourth/stencil13.png) · [Exhaust Cathedral — NO MERCY. ONLY GOOSE.](../../screenshots/fourth/stencil14.png)

## Technical references

[Story timeline](../../arena/film.goose) · [Pelican behavior](../../arena/flock.goose) · [Weapon simulation](../../arena/arsenal.goose) · [Kinematic lifts](../../engine/lifts.goose) · [Encounter tests](../../tests/flock.goose)

The checkpoint format extends earlier saves with encounter state, inventory, armor, consumable timers and lift positions. A checkpoint from the original boss-only game resumes in the boss encounter. The worker and benchmark settings do not alter campaign progression during ordinary play.
