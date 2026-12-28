# Rainwater and observer-independent runoff

The worker advances a closed 128 × 128 catchment at 4 Hz with 8 m cells. Rain and snowmelt enter the water budget. Evaporation removes liquid. Freezing and thawing exchange mass between layers. Leaving the forest discards only the local view. Regional state lasts for the current session.

An approaching observer requests a 49 × 49 window as soon as the forest is visible. Eight local redistribution steps refine the surface without modifying the regional budget. The ice ratio uses the snapped window centre, so a fractional change of observer position within the same cell cannot affect flow. The window uses one ice fraction throughout. This approximation limits local detail during thaw.

## Checks

Run `GOOSE_HYDRO_STEPS=2404 build/physics` after building. Both routes follow the same synthetic forcing. The second observer leaves after four ticks. The return sample is deliberately offset within its cell. All regional layers and all local depth samples matched to the reported nanometre precision. The [600 s test](../../results/fifth/weather-long.log) stored 772,456,547 L on both routes with 57.011 L of residual against 905,969,663 L of input. The [short route](../../results/fifth/weather-short.log) covers 29 s.

For the separate render check set GOOSE_REENTRY to 1 for the [primed window](../../results/fifth/reentry-1.log) or 2 for the [remote observer](../../results/fifth/reentry-2.log).

```sh
GOOSE_REENTRY=2 GOOSE_FIXED=1 GOOSE_FRAMES=140 GOOSE_QUALITY=3 GOOSE_RT=3 GOOSE_WIDTH=3840 GOOSE_SKY_MS=11900 GOOSE_CAPTURE_LAST=1 GOOSE_AUDIO=null ./FriedGooseArena
```

The weather sequence runs before timing and stays fixed for the walk. Compare build/last.bmp after each run. Both files matched byte for byte on RTX 4070, Xvfb 3840 × 2160, Path X3. The remote window took 3.196 ms on frame 6, before crossing on frame 85. Mean FPS was 30.66 vs 30.58, P99 was 36.775 vs 39.105 ms. These short runs include GPU and display costs. They do not establish stable 60 FPS.

## Optics

The dedicated premultiplied pass blends the bank across 12.8 mm above a variable sediment threshold. Full coverage still includes Fresnel transmission. The original 16 mm origin offset and 5 mm ray minimum missed shallow sediment. The first runoff transmission ray now uses 0.35 mm and 0.25 mm respectively. The bath retains its previous offsets. Rain rings and splash particles use the same event clock. Compare the [intermediate fault](../../screenshots/forest/bankafter.png), [corrected bank](../../screenshots/forest/snellafter.png) and [storm](../../screenshots/forest/snellflood.png).
