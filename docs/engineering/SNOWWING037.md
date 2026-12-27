# SnowWing 0.3.6 vs 0.3.7

The [frozen source tree](https://github.com/Endorpheen/GooseEngine/tree/328ce4fd4df138ce41b9bc5ad28eab01c132f122) includes the first circus geometry. The lighting show was developed after this comparison. The compiler and standard library came from the official [0.3.6](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.6-preview-snowwing) and [0.3.7](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.7-preview-snowwing) Linux x86-64 archives. Neither compiler was modified.

Check out 328ce4f and verify the [input manifest](../../results/fifth/snowwing-inputs.sha256) from that directory. Use a fresh toolchain directory per version. Follow the [build commands](../../README.md) with the matching release archive and executable hash. The [0.3.6 build](../../results/fifth/snowwing036-build.log) and [0.3.7 build](../../results/fifth/snowwing037-build.log) have identical assembled inputs and different ELF hashes. The 46 regression checks produced identical output on an 8 MiB stack ([old](../../results/fifth/snowwing036-tests.log), [new](../../results/fifth/snowwing037-tests.log)).

Run the [combat replay](STAGE5.md) on an RTX 4070 under Xvfb at 3840 × 2160 Ultra. Set GOOSE_CAPTURE_LAST=1 and hash build/last.bmp immediately after each run. Each pair used 30 warmup frames and 1,657 measured frames. Test order was Path X3, Hybrid, Raster, RT Probes and RT Shadows, alternating the starting version between pairs. All ten runs ended with 12 pelicans killed, 60 boss hits and 45 player health. All five [final-frame pairs](../../results/fifth/snowwing-frames.log) matched exactly. This is one run per version per mode, not a significance test.

| Mode | FPS 036 → 037 | 1% low | 0.1% low | P99 ms | Max ms |
|---|---|---|---|---|---|
| Raster | [188.70](../../results/fifth/campaign036-raster.log) → [203.30](../../results/fifth/campaign037-raster.log) |100.84 → 124.55|77.10 → 109.19|8.925 → 7.445|14.171 → 9.744|
| RT Shadows | [184.16](../../results/fifth/campaign036-shadows.log) → [186.80](../../results/fifth/campaign037-shadows.log) |117.27 → 116.31|110.28 → 93.83|7.775 → 7.645|9.135 → 11.093|
| Hybrid | [147.29](../../results/fifth/campaign036-hybrid.log) → [148.18](../../results/fifth/campaign037-hybrid.log) |104.46 → 111.30|88.64 → 103.45|8.985 → 8.545|11.340 → 9.701|
| Path X3 | [65.88](../../results/fifth/campaign036-path.log) → [65.67](../../results/fifth/campaign037-path.log) |54.42 → 53.96|52.93 → 52.43|18.145 → 18.225|19.000 → 19.278|
| RT Probes | [177.25](../../results/fifth/campaign036-probes.log) → [180.14](../../results/fifth/campaign037-probes.log) |112.57 → 120.34|101.76 → 105.63|8.325 → 7.775|10.007 → 9.476|

| Mode | CPU % 036 → 037 | GPU % | GPU commands ms | Peak RSS MiB | VRAM MiB both |
|---|---|---|---|---|---:|
| Raster |109.18 → 97.14|92.26 → 95.84|3.139 → 3.181|420.43 → 418.94|658.22|
| RT Shadows |103.83 → 90.32|96.97 → 97.42|4.213 → 4.356|558.61 → 559.30|773.29|
| Hybrid |86.86 → 75.14|97.90 → 98.43|6.061 → 6.106|566.71 → 566.36|837.10|
| Path X3 |43.41 → 37.23|99.04 → 99.08|14.468 → 14.531|559.40 → 559.05|881.66|
| RT Probes |101.10 → 86.97|96.27 → 97.11|4.535 → 4.622|559.33 → 560.08|773.47|

CPU time uses one core as 100%. NVML samples device utilization and reports per-process graphics memory at exit. Vulkan timestamps exclude the concurrent presentation copy. Raster gained 7.7% average throughput. The higher average in RT Shadows came with lower tail rates. The GPU-limited Path X3 result was essentially flat, with 294 → 311 missed frame deadlines. These measurements do not establish stable 60 FPS.

Future game releases should include the exact tested upstream compiler archive with its matching standard library and checksums. The published v0.4.0 package remains reproducible with its original compiler.
