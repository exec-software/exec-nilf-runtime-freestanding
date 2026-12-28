# NIL-0203: Document the freestanding host buffer contract

- **Status:** Implemented
- **Scope:** `exec-nilf-runtime-freestanding` at `nilruntime-freestanding`

## Context

The split source archive shipped an older host-call guide. It omitted the
typed pointer argument and described string concatenation as the sole use of
the allocation region. That left a caller without the lifetime rule needed
to size the region for repeated `allocate<T>` calls.

## Decision

Restore the [freestanding guide](../advanced/freestanding-targets.md) from the
[framework snapshot](https://github.com/exec-software/exec-nilf/blob/76668871ca2a4da85434397f6640cb777ea52cdb/docs/advanced/freestanding-targets.md).
The [NIL-0040 decision](https://github.com/exec-software/exec-nilf/blob/master/docs/design/NIL-0040-host-calls-take-a-typed-pointer.md)
allows `ptr<T>` as an argument. Pointer results and array descriptors are
outside this host ABI. A freestanding context owns its allocation region,
and `deallocate` does not reclaim individual allocations.

## Tradeoffs

A caller can pass a buffer and its length without importing a hosted allocator.
The host must respect the buffer lifetime. The archive carries a local copy of
the guide, which needs review whenever the framework changes the ABI. This
restoration changes neither the ABI nor the release qualification.

## Verification

Run `"$DJINN" package --project .` from this unit. Check that the archive contains
the guide with the typed pointer example and the context lifetime rule.
From a Linux x86-64 framework checkout, set `NIL_SDK` to the LLVM-enabled SDK
and run the existing contract.

```sh
python3 tests/tools/freestanding_runtime_contract.py \
  --compiler "$NIL_SDK/nilcompiler" --assembler "$NIL_SDK/nilassembler" \
  --archive "$NIL_SDK/nillib/native/libnilruntime_freestanding.a" \
  --cxx "$(command -v c++)"
```

At framework revision `7666887` all 16 checks passed. These include the
typed byte buffer, host allocation region and freestanding link.
