# NIL-0240: Check integer Booleans in the freestanding runtime

- **Status:** Implemented
- **Scope:** `exec-nilf-runtime-freestanding` at `nilruntime-freestanding`

## Context

Ny can lower `and`, `or` and an integer cast with `as bool` to a call to
`nyrt_bool_i64`. An Anomalous object using logical expressions failed to
link because the freestanding archive omitted this existing runtime symbol.

## Decision

Implement the [hosted integer conversion](https://github.com/exec-software/exec-nilf-compiler/blob/bf1b287db93cd0536571a82166b6e07eaa1e9e68/src/native_runtime.cpp#L1466-L1470)
in the freestanding archive. Return 0 and 1 unchanged and route all other
integers through `nyrt_fail` with the same diagnostic. Keep ABI version 1.
The compiler already emits this call and the entry protocol is unchanged.

A host may return from `__ny_host_fail`. Optimized Clang removed the empty
stop loop in that case. A volatile read keeps the documented stop behavior
observable after the reporter returns.

## Tradeoffs

The archive carries a constant pointer to the diagnostic. A volatile load
prevents the compiler from substituting a 32-bit immediate that would
truncate a high fixed address. This costs one pointer and a read on failure.
The helper uses no heap, libc, floating-point instructions or host services
beyond the existing failure hook. Floating-point conversion remains outside
this change.

## Verification

On Linux x86-64 set `NIL_SDK` to an LLVM-enabled SDK. From this component
run the following with GCC or Clang and GNU coreutils.

```sh
mkdir -p build
"${CXX:-c++}" -std=c++17 -O3 -ffreestanding -fno-exceptions -fno-rtti \
  -fno-pic -fno-pie -mgeneral-regs-only -c freestanding_runtime.cpp \
  -o build/freestanding_runtime.o
ar rcs build/libnilruntime_freestanding.a build/freestanding_runtime.o
bash tests/boolean.sh build/libnilruntime_freestanding.a
```

The test compiles Ny with dynamic inputs and links with `-nostdlib` at the
default address and at `0x600000000000`. It checks all eight combinations
of the logical inputs and the explicit cast, including right-hand call
counts. It verifies the diagnostic for −1, 2 and both signed 64-bit limits.
A final probe confirms that execution stops after a returning reporter.

Also run the framework's `nil.freestanding-runtime`, `nil.native-symbol-surface`,
default and override hook tests, and `tests/sdk_freestanding_imports_tests.py`
against the candidate archive before advancing the framework pin.
