# Goose Engine · Modern Fried Goose Arena

Экспериментальный 3D-движок и интерактивная арена для Linux x86-64. Исходники движка, игры, сборщика, тестов, микшера, интерфейса и генератора SPIR-V написаны на Goose. Собирается нативным Fried Goose SnowWing.

![Главное меню](screenshots/menu.png)

[Бой в 4K](screenshots/game-4k.png) · [Настройки](screenshots/settings.png) · [Пауза](screenshots/pause-4k.png) · [Босс](screenshots/warden.png) · [Технологии](RENDERING.md) · [Замеры и тесты](BENCHMARKS.md)

## Сборка

Нужны X11 или XWayland, XRandR, Xext, ALSA, Vulkan с графической очередью, glibc и libm. Для линковки нужны соответствующие библиотеки разработки и GCC как драйвер линковщика. Генерации C нет. Компилятор не распространяется с проектом. Для скачивания требуется доступ к релизу [Fried Goose](https://github.com/Endorpheen/Fried-Goose/releases/tag/v0.3.6-preview-snowwing). Если дистрибутив уже распакован в toolchain, пропусти первую группу команд.

```sh
mkdir -p toolchain
gh release download v0.3.6-preview-snowwing -R Endorpheen/Fried-Goose -p "*.tar.gz*" -D toolchain
(cd toolchain && sha256sum -c *.tar.gz.sha256 && tar xf *.tar.gz --strip-components=1)
```

В корне проекта выполни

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

[Сборщик](build.goose) также запускает [проверки физики](tests/physics.goose) и [микшера](tests/audio.goose). Версия SnowWing v0.3.6-preview сообщает Git 75723b0eb4012947f2cd6eb7116201145625759b. [Реестр ограничений и минимальные примеры](COMPILER_ISSUES.md).

## Управление

Первый запуск открывает главное меню в разрешении основного монитора. Мышь или стрелки выбирают пункт, Enter подтверждает, Esc возвращает назад или ставит игру на паузу. В настройках ← и → меняют значения, Apply / Back применяет изменения рендера. Alt+Enter переключает окно и полный экран без изменения разрешения рабочего стола. При потере фокуса захват снимается.

WASD — движение, мышь — обзор, пробел — прыжок, ЛКМ или левый Ctrl — огонь, R — перезарядка. В Controls выбери действие и нажми новую клавишу. Continue использует контрольную точку при паузе или выходе. Настройки и прогресс хранятся в arena.cfg и arena.sav в рабочем каталоге и исключены из Git.

## Архитектура

- [Сцена и цикл](arena/main.goose), [арена](arena/foundry.goose), [босс](arena/goose.goose), [бой](arena/combat.goose) и [экраны](arena/menu.goose) находятся отдельно от движка.
- [Геометрия](engine/mesh.goose) формирует статические и динамические списки треугольников. [Мир](engine/world.goose) обрабатывает AABB, ступени, прыжки и снаряды с шагом до 8 мс.
- [Vulkan](engine/vulkan.goose) использует два прохода. Первый записывает линейный HDR и расстояние в RGBA16F с D32, второй выводит BGRA8. [Кодировщик](engine/shaders.goose) строит SPIR-V на Goose. [Освещение](engine/light.goose) и [постобработка](engine/post.goose) отделены от него.
- [Окно](engine/window.goose) использует X11 и XRandR. [WSI](engine/present.goose) выполняет GPU blit в swapchain, синхронизацию семафорами и vkQueuePresentKHR. На виртуальных экранах без DRI3 и NV-GLX при совпадающем размере движок пробует импортировать сегмент MIT-SHM в буфер Vulkan, затем использует XPutImage при отсутствии поддержки. Синхронизация swapchain использует FIFO, при выключении выбирается доступный быстрый режим. У резервного вывода нет физической вертикальной синхронизации, там используется ограничение 60 кадров/с.
- [Интерфейс](engine/ui.goose) выводит шрифт, шкалы и панели треугольниками через Vulkan. [Звук](engine/audio.goose) формирует стереосигнал 48 кГц, микширует 32 голоса с панорамированием и затуханием по расстоянию, двумя линиями задержки и раздельными уровнями музыки и эффектов. Вывод идёт через ALSA. GOOSE_AUDIO выбирает PCM-устройство, GOOSE_RECORD задаёт путь для записи микса в формате s16le stereo 48000.

## Проверки

[Первый этап и его измерения](STAGE1.md) относятся к коммиту b2c860b. Для запуска текущей версии без экрана и звуковой карты можно выполнить

```sh
GOOSE_AUDIO=null GOOSE_BATCH=1 GOOSE_WIDTH=1920 GOOSE_SHOT=1 ./FriedGooseArena
```

GOOSE_SHOT выбирает меню (1), игровой вид (2) или крупный план (3). Кадры сохраняются в screenshots. Для оконного измерения задай GOOSE_FRAMES=300, GOOSE_WIDTH=3840 и GOOSE_QUALITY=2. Значения качества от 0 до 3 соответствуют Low, Medium, High, Ultra. Во время замера действует прогрев 30 кадров, синхронизация по умолчанию отключена. GOOSE_WSI=1 запрашивает swapchain, GOOSE_WSI=0 выбирает резервный путь X11, добавление GOOSE_SHM=0 отключает MIT-SHM. Для сопоставления используй экран того же размера, что и кадр, и сверяй размеры по выводу программы.
