# Fried Goose · накопительный реестр

Все записи FG-GE-001–004 проверены на Fried Goose v0.3.6-preview SnowWing, коммит исходников 75723b0eb4012947f2cd6eb7116201145625759b, ELF SHA-256 5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d. Исходники компилятора не менялись. Условия воспроизведения — Linux x86-64, нативные объекты, системная линковка. Для каждого примера ниже подставить его имя вместо stack.

```sh
export GOOSE_HOME="$PWD/build" GOOSE_STDLIB="$PWD/toolchain/stdlib" TMPDIR="$PWD/build"
toolchain/fried-goose --threads 1 --emit-native-obj build/stack.o tests/stack.goose
objdump -d build/stack.o | head -35
gcc -no-pie build/stack.o -o build/stack
```

## FG-GE-001 · инициализация глобальных массивов

[Минимальный пример](tests/stack.goose). Ожидалась статическая память для глобального массива без пропорционального роста стека. В main резервируется 0x5b8d930 байт при 12 млн f32. Со стеком 8 МиБ приложение падает до первого кадра. Обход — передавать геометрию пакетами по 4096 вершин. Проверять по инструкции sub в main, без запуска аварийного теста.

## FG-GE-002 · завершение только текущего потока

[Минимальный пример](tests/thread_exit.goose). Ожидался вызов объявленной функции libc exit с завершением процесса и сбросом потоков вывода. Вместо него компилятор испускает syscall 60. В приложении Vulkan основной поток завершался, а потоки драйвера оставались живы. В минимальном примере проверить код main и отсутствие внешней ссылки на exit. Обход — объявление extern "exit" fn finish(code:i32) и вызов finish.

## FG-GE-003 · графические стадии SPIR-V

[Минимальный пример](tests/vertex.goose). Команда `toolchain/fried-goose --emit-spirv-asm build/vertex.spvasm tests/vertex.goose`. Для графического движка нужны vertex и fragment. Фактически поддержан только compute, для vertex код 2 и «Unsupported device input or ABI.» Это ограничение охвата backend. Обход — непосредственное кодирование SPIR-V на Goose в engine/shaders.goose.

## FG-GE-004 · код возврата main без результата

[Минимальный пример](tests/exit.goose). Запустить build/exit и проверить код возврата. Ожидался 0 при успешном завершении. Фактически после печати OK возвращается 3, результат puts. Обход — явный вызов finish(0) как в FG-GE-002.

## FG-GE-005 · индекс строкового литерала

SnowWing v0.3.6-preview, 75723b0eb4012947f2cd6eb7116201145625759b. [Пример](tests/literal.goose). При сборке нативного объекта ожидается допустимая индексация от 0 до 9 после проверки диапазона. Получено «native IR string index is not proven within the literal bounds». Временное решение — передать литерал функции с параметром const u8[:] и индексировать срез, как в keyLetter.

## FG-GE-006 · копирование целого массива при индексном чтении поля

Fried Goose v0.3.6-preview SnowWing, 75723b0eb4012947f2cd6eb7116201145625759b. [Минимальный пример](tests/indexed.goose).

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/indexed.o tests/indexed.goose
objdump -d build/indexed.o | grep -A24 'sample>:'
```

Ожидалась проверка границы и загрузка одного поля по адресу элемента. Фактически sample резервирует 0x20c0 байт стека и перед проверкой индекса вызывает копирование 0x2000 байт, всех 512 структур Pair. Аналогично в overlaps движка копировались блоки по 0x6000 байт. При замене тела на `let s=p[..];return s[i].x;` размер стека примера падает до 0x110 байт, копирование массива исчезает. Компилятор не менялся.

## FG-GE-007 · запись в поле через срез массива структур

Fried Goose v0.3.6-preview SnowWing, 75723b0eb4012947f2cd6eb7116201145625759b. [Минимальный пример](tests/slice_write.goose).

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/slice_write.o tests/slice_write.goose
```

Ожидалась запись в поле изменяемого элемента среза либо диагностика недоступности операции до генерации машинного кода. Нативный backend возвращает «native IR nested assignment requires writable addressable storage», за которой следует ошибка проверки функции. Временное решение — читать через срез, а присваивать поле непосредственно через исходный массив.
