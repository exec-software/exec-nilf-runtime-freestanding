# Host-owned memory for freestanding objects · 9 November 2026

A plain object imports five hooks, `nyrt_abi_version`, `nyrt_context_begin`,
`nyrt_context_end`, `nyrt_fail` and `nyrt_profile_site`. The archive has
only a weak `__ny_host_fail` dependency so a host can observe a fatal error.
The execution test supplies its own `_start`, links with `-nostdlib` and
checks both the return status and reporter override.

## Memory and text

A host supplies a region with `nyrt_heap_init(base, size)`. `nyrt_alloc`
returns zeroed, 16-byte-aligned allocations. `nyrt_heap_used()` and
`nyrt_heap_size()` expose accounting. Nothing is freed individually.
`nyrt_context_end` resets the whole region. A long-running context can
exhaust that space.

Concatenation adds `nyrt_str_length`, `nyrt_mem_copy` and `nyrt_alloc`.
Comparison uses `nyrt_str_compare` independently. One fixture found
`leftright` in its own 4 KiB array and required zero usage after return.
With no region installed the same fixture had to reach `nyrt_fail`.
Those checks distinguish real host-backed allocation from symbol availability.

The profile excludes hosted I/O, threads, TLS, unwinding and system calls.
See the [host contract](../docs/advanced/freestanding-targets.md).

---

Source record · NIL Framework `22516aa` · `notebook/2026-11-09-anomalous-abi.md`
