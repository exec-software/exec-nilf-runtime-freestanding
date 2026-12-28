// Linux x86-64 host for the freestanding Ny fixture. No startup files or libc.
extern "C" long __ny_entry();

static long bits;
static int right_reads;

[[noreturn]] static void finish(long code) {
  asm volatile("syscall" : : "a"(60L), "D"(code) : "rcx", "r11", "memory");
  __builtin_unreachable();
}

extern "C" long input_value(long which) {
  if (which == 0) return bits & 1;
  if (which == 1) {
    ++right_reads;
    return (bits >> 1) & 1;
  }
#ifdef INVALID
  return INVALID;
#else
  return bits >> 2;
#endif
}

extern "C" void __ny_host_fail(const char *message) noexcept {
#ifdef INVALID
  const char *expected = "NIL native runtime error: boolean requires 0 or 1\n";
  if (!message || right_reads != 1) finish(1);
  while (*expected)
    if (*message++ != *expected++) finish(2);
  if (*message) finish(3);
#ifdef RETURN_FROM_REPORTER
  // Tell the caller we reached the reporter before testing the stop loop.
  long written;
  asm volatile("syscall" : "=a"(written) : "0"(1L), "D"(1L), "S"("ok"), "d"(2L)
               : "rcx", "r11", "memory");
  return;
#else
  finish(0);
#endif
#else
  finish(4);
#endif
}

extern "C" [[noreturn]] __attribute__((force_align_arg_pointer)) void _start() {
  for (bits = 0; bits < 8; ++bits) {
    right_reads = 0;
    long actual = __ny_entry();
#ifdef INVALID
    finish(5);
#else
    long left = bits & 1;
    long right = (bits >> 1) & 1;
    long expected = (left & right) + 2 * (left | right) + (bits & 4);
    // Exactly one of AND and OR must evaluate the right-hand side.
    if (actual != expected || right_reads != 1) finish(6);
#endif
  }
  finish(0);
}
