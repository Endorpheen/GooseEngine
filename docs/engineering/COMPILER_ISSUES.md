# Fried Goose compiler issue register

All entries below were reproduced on Linux x86-64 with Fried Goose v0.3.6-preview SnowWing, source revision `75723b0eb4012947f2cd6eb7116201145625759b`, compiler ELF SHA-256 `5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d`. The compiler was left unchanged.

Run commands from the repository root with the [build environment](../../README.md) set up. Substitute the example's basename for `stack`. Only link successful native builds.

```sh
mkdir -p build
export GOOSE_HOME="$PWD/build" GOOSE_STDLIB="$PWD/toolchain/stdlib" TMPDIR="$PWD/build"
toolchain/fried-goose --threads 1 --emit-native-obj build/stack.o tests/stack.goose
objdump -d build/stack.o | head -35
gcc -no-pie build/stack.o -o build/stack
```

## FG-GE-001 · Global arrays consume stack space

[Reproducer](../../tests/stack.goose). A static global should not require proportional stack space. For 12 million f32 elements, main reserves 0x5b8d930 bytes. The early game build failed before the first frame with an 8 MiB stack. Inspect the stack subtraction in main without executing the crashing case. The engine now uploads batches of 4,096 vertices.

The first parallel pose implementation reproduced this problem with a 2,359,296-element f32 array. The main stack reservation was 0x18f3b20 bytes. A heap allocation with independent 256-vertex staging blocks brought it down to 0x705b30 bytes. Verified the resulting executable with an 8 MiB stack.

## FG-GE-002 · Exit terminates only the calling thread

[Reproducer](../../tests/thread_exit.goose). The declared libc exit function should flush output and terminate the process. The compiler emits Linux syscall 60 instead. The Vulkan driver threads stayed alive after the main thread exited. Check main and the missing external reference to exit. Calling an explicit symbol alias, `extern "exit" fn finish(code:i32);`, restores libc behavior.

## FG-GE-003 · SPIR-V graphics stages

[Reproducer](../../tests/vertex.goose). Run `toolchain/fried-goose --emit-spirv-asm build/vertex.spvasm tests/vertex.goose`. Graphics applications need vertex and fragment stages. The release backend accepts compute only and rejects vertex with status 2 and “Unsupported device input or ABI.” The [Goose encoder](../../engine/shaders.goose) emits SPIR-V words directly.

## FG-GE-004 · Return code of a void main

[Reproducer](../../tests/exit.goose). Link and run build/exit, then inspect the exit status. Expected success is 0. Printing OK returns 3, the value from puts. The engine calls finish(0) explicitly as described in FG-GE-002.

## FG-GE-005 · Indexing a string literal

[Reproducer](../../tests/literal.goose). The range guard limits the index to 0–9. The native compiler still reports “native IR string index is not proven within the literal bounds”. Pass the literal to a function taking `const u8[:]` and index the slice, as in keyLetter.

## FG-GE-006 · Whole-array copy on an indexed field read

[Reproducer](../../tests/indexed.goose).

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/indexed.o tests/indexed.goose
objdump -d build/indexed.o | grep -A24 'sample>:'
```

A bounds check and one addressed field load should suffice. Instead, sample reserves 0x20c0 stack bytes and copies all 512 Pair records (0x2000 bytes) before checking the index. The engine's overlaps function had copies of 0x6000 bytes each. Changing the body to `let s=p[..];return s[i].x;` reduces the example's stack frame to 0x110 bytes and eliminates the array copy.

## FG-GE-007 · Field assignment through a slice of records

[Reproducer](../../tests/slice_write.goose).

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/slice_write.o tests/slice_write.goose
```

The operation should either update a mutable element or produce an earlier diagnostic if unsupported. The native backend reports “native IR nested assignment requires writable addressable storage”, followed by a function verification failure. Read through the slice and write through the original array.

## FG-GE-008 · Misleading field-order diagnostic

Fried Goose v0.3.6-preview SnowWing, revision `75723b0eb4012947f2cd6eb7116201145625759b`. [Minimal record initializer](../../tests/record_order.goose).

```sh
toolchain/fried-goose --threads 1 --check tests/record_order.goose
```

The example supplies both fields, in reverse order. The compiler reports “missing field 'left'” even though the initializer contains `left:1`. The current language requires declaration order. The issue is the diagnostic, which should identify the unexpected order. Reordering the named fields to `Pair{left:1,right:2}` works.

## FG-GE-009 · Indexed reads copy a large scalar array

Fried Goose v0.3.6-preview SnowWing, revision `75723b0eb4012947f2cd6eb7116201145625759b`. [Minimal scalar example](../../tests/scalar_index.goose).

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/scalar.o tests/scalar_index.goose
objdump -d build/scalar.o | grep -A20 'sample>:'
```

A checked scalar read should load one word. The generated sample function reserves 0x1000b0 stack bytes and copies 0x100000 bytes before indexing. This extends FG-GE-006 to an array of plain u32 values. In the engine the same behavior affected the entire driver record arena, including X11 events, the clock and Vulkan timestamps. Reading through `values[..][i]` avoids the copy. The stack reservation for the engine's get function fell from 0x1000c0 to 0x120 bytes. No change was made to the compiler.
