# Fried Goose compiler issue register

Entries FG-GE-001 through FG-GE-011 were reproduced on Linux x86-64 with Fried Goose v0.3.6-preview SnowWing, source revision `75723b0eb4012947f2cd6eb7116201145625759b`, compiler ELF SHA-256 `5af3ecbe1262e8124d1bfc60e5c8886c398aca7cbdbf23be75f32cbfa5cac29d`. The compiler was left unchanged.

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

The first parallel pose implementation reproduced this problem with a 2,359,296-element f32 array. The main stack reservation was 0x18f3b20 bytes. A temporary heap allocation with independent 256-vertex staging blocks brought it down to 0x705b30 bytes. See FG-GE-011 for its removal. Verified the resulting executable with an 8 MiB stack.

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

## FG-GE-010 · Resizable globals and callbacks

SnowWing v0.3.6-preview rejects a callback that reaches a non-flat global, even when the owner grows it once before starting workers. This is a compiler restriction. No change was made to the compiler or to the callback checker. This minimal input is expected to fail during checking.

```goose
type Entry=c_fnptr(c_ptr<void>)->c_ptr<void>;
var samples:f32[>..]=[];
export fn worker(arg:c_ptr<void>)->c_ptr<void>{samples[0]=1.0;return arg;}
fn main(){samples.resize(1,0.0);let callback=unsafe_c_callback<Entry>(worker);}
```

The diagnostic is `thread programs require fixed-size flat globals`. Rebinding a slice between an argument and global storage also produced a scope-depth diagnostic. The engine now keeps callback-owned arrays local and passes bounded slices down the same call chain. Only counts, fixed records and final vertex offsets are exchanged. Worker-local slices never escape.

## FG-GE-011 · Native object storage and dynamic loading

In a Linux x86-64 native object linked with the system startup files, resizing a global i16[>..] to 991,440 zero samples before loading libstdc++.so.6 reproduced a loader failure (out of memory, exit 127). The same failure occurred before Vulkan enumeration in a development build. A separate attempt with growth after device creation faulted in generated code. The loader backtrace included do_lookup_unique. The underlying ABI or runtime cause has not been isolated. Avoid replaying this experiment on an unrestricted machine because the failed process made progressively larger virtual memory requests. This observation does not establish a general failure of Goose data stacks.

A separate attempt to emit a whole voice cue as an escaped string hit `native IR string literal resource limit` on line0.wav. The final implementation retains the executable's original PCM footer, reads it into fixed Goose arrays and requires no compiler modifications. The earlier FG-GE-001 pose allocation was removed. The main prologue now reserves 0x69a3e0 bytes, the audio worker 0x2d06b0 and each pose worker 0x300300 on separate stacks. The executable and regression binary ran with the normal 8 MiB stack limit. Reading route cells through slices in the regression suite avoids FG-GE-009.

## FG-GE-012 · Native f64 value lost across a call on SnowWing 0.3.7

Reproduced on Linux x86-64 with the unmodified Fried Goose 0.3.7-preview SnowWing, revision 94ac037ff4c32d2e351adc4d35ef8c6e117dcf06, executable SHA-256 a952eb08adae9c4f4ed5898df73205b58a98a90be3e4a7b9b29234337e4ec3e0. The earlier entries describe 0.3.6.

Build the [reproducer](../../tests/live_float.goose) and the [control](../../tests/live_float_control.goose) separately with the environment above. These are compiler probes outside the passing engine suite.

```sh
for src in live_float live_float_control
do
    toolchain/fried-goose --threads 1 --emit-native-obj build/$src.o tests/$src.goose
    gcc -no-pie build/$src.o -o build/$src
    build/$src
done
objdump -d --disassemble=.ir.fn.1.launch build/live_float
```

Both time fields should read 1,206,600 µs and the velocity should truncate to 5,918 mm/s. In the reproducer the first field was correct but the second field read zero. The generated code stores xmm3 to the struct at -0x148(%rbp), calls height, then reads the divisor and remaining time from -0x28(%rbp) without a preceding store to that slot. The result is undefined and may vary. The control reads height before computing the duration. Both fields and velocity then match. See the [run log](../../results/fifth/live-float.log).

The original herd launch used a computed duration across a terrain call. The first launch of the 32-animal test had 1,226,413 µs remaining and zero total duration. Counting landings alone did not catch this failure.

## FG-GE-013 · Native assignment of an entire record through a mutable slice

The [reproducer](../../tests/slice_record.goose) on unmodified Fried Goose 0.3.7-preview SnowWing (same kit as FG-GE-012) passes a mutable slice of a fixed array to a function. It assigns an entire three-coordinate record. FG-GE-007 covers the related field assignment case.

```sh
toolchain/fried-goose --threads 1 --emit-native-obj build/slice_record.o tests/slice_record.goose
```

The [native backend diagnostic](../../results/fifth/slice-record.log) requires a writable scalar slice, then reports a missing target and undefined label. This is a separate compiler probe outside the passing engine suite. The volume clipper writes the intersection coordinates into a fixed local f64 array through a scalar slice and assembles the records in the owning scope.

### FG-GE-001 follow-up · Skull generation and stack headroom

At 92ba341 the native main prologue reserved 0x7e2470 bytes (8,266,864). This leaves at most 121,744 bytes of an 8 MiB stack before accounting for process startup data and nested calls. An earlier serial BLAS shot 34 launch received SIGSEGV after virtual geometry setup. The repeat succeeded before any storage changes. No usable stack trace established stack exhaustion as the cause.

[Skull generation](../../arena/visitors.goose) now streams three rows of positions and two rows of normals in local Goose arrays. Each invocation holds 325 Joint values instead of reserving 19,110 globally across three visitors. On the unchanged compiler the main prologue now reserves 0x702410 bytes (7,349,264), down 917,600 bytes. The worker entry prologue remains 0x300300 bytes. Inspect with `objdump -d build/game.o` at main and visitorWorker. These are entry reservations, not peak stack usage.

[122 checks](../../results/fifth/skull-tests.log) ran at an 8 MiB stack limit, including jaw displacement, ring order and unit normals at all three resolutions. [Image hashes](../../results/fifth/skull-images.log) compare the previous 16 MiB control (joinMore) with 8 MiB runs using GOOSE_THREADS=1 and 7 (ringSkull). Use shots 18, 21, 22 and 34, width 1920, quality 3, RT 3, pass 10, fixed 120 frames, sky 11900 and bath tick 106. Six further shot 34 runs (ringRepeat) alternated GOOSE_JOIN_BLAS=0 and 1. All matched the corresponding reference. These repeats cannot rule out an intermittent startup fault.

### FG-GE-013 follow-up · Suspended fabric

Fried Goose rejected assigning a complete Joint returned by hangingPoint to a mutable Joint slice in the first fabric implementation. It reported the writable scalar slice diagnostic, then missing-target and undefined-label errors as in FG-GE-013. [The panel generator](../../engine/fabric.goose) writes each position directly in the scope that owns the fixed array. The transformed row cache uses a scalar f32 slice. No compiler or allocator changes were needed.

### FG-GE-007 and FG-GE-013 follow-up · Closed shells

Fried Goose 0.3.7-preview SnowWing rejected both assigning a normal field and replacing an entire ShellPoint through a mutable slice. [Both diagnostics](../../results/fifth/bill-compiler.log) include the subsequent native fixup failures. The [surface generator](../../engine/surfaces.goose) reads a constant slice and returns a normal. The caller stores the record directly in its fixed Goose array. The compiler and allocator are unchanged.
