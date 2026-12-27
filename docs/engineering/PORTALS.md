# Articulated thresholds

The [portal solver](../../engine/portals.goose) advances each drive in the movement substep. A latch must release before the motor accelerates. Translation uses the panel mass and the hinges use the moment of inertia of a rectangular leaf. Drive force, damping, travel stops and braking limit the stroke. When the sensor stays occupied the opening is held. During a closing stroke the player can interrupt and reverse motion. A leaf's oriented box is shared by body and projectile queries. Raised ornaments are visual details outside this simple collision envelope.

[Portal assemblies](../../arena/gates.goose) use local material coordinates, relief, hinges and independent moving parts. Each row shows the same Path X3 viewpoint at 0, 496 and 1,800 ms. The PNG previews were resized to 1080 pixels wide from 1920 × 1080 captures.

| Shot and mechanism | Closed | Opening | Open |
|---|---|---|---|
| 39 · Glazed temple, massive pivots | ![](../../screenshots/portals/leaf39-0.png) | ![](../../screenshots/portals/leaf39-496.png) | ![](../../screenshots/portals/leaf39-1800.png) |
| 40 · Gothic arch, iron-strapped oak | ![](../../screenshots/portals/leaf40-0.png) | ![](../../screenshots/portals/leaf40-496.png) | ![](../../screenshots/portals/leaf40-1800.png) |
| 41 · Granite lifting panels | ![](../../screenshots/portals/leaf41-0.png) | ![](../../screenshots/portals/leaf41-496.png) | ![](../../screenshots/portals/leaf41-1800.png) |
| 42 · Lock wheels, pistons and sliding plates | ![](../../screenshots/portals/leaf42-0.png) | ![](../../screenshots/portals/leaf42-496.png) | ![](../../screenshots/portals/leaf42-1800.png) |
| 43 · Contracting membrane with articulated ribs | ![](../../screenshots/portals/leaf43-0.png) | ![](../../screenshots/portals/leaf43-496.png) | ![](../../screenshots/portals/leaf43-1800.png) |
| 44 · Refractive rotating inlay | ![](../../screenshots/portals/leaf44-0.png) | ![](../../screenshots/portals/leaf44-496.png) | ![](../../screenshots/portals/leaf44-1800.png) |

Set GOOSE_SHOT to the row number, GOOSE_GATE_MS to a time above, GOOSE_PASS=10, GOOSE_RT=3 and GOOSE_WIDTH=1920. Use the fixed simulation capture setup from the [field guide](../game/CRUCIBLE.md).

The [52 checks](../../results/fifth/portal-tests.log) exercise six drives and a walk to the final encounter. The [full encounter](../../results/fifth/portal-campaign.log) still ends at 12 pelicans, 60 boss hits and 45 player health. The bath workload in native 4K Path X3 changed from [80.18 FPS](../../results/fifth/portal-before.log) to [74.46 FPS](../../results/fifth/portal-after.log). All 240 measured intervals stayed below 16.67 ms there. The final fight still misses deadlines. The connected-room mask avoids drawing distant portals behind closed boundaries. It does not unload the world.
