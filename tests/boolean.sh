#!/usr/bin/env bash
# Exercise an actual freestanding Ny object and a caller-supplied archive.
set -euo pipefail
: "${NIL_SDK:?set NIL_SDK to an LLVM-enabled NIL SDK}"
archive=$(realpath "${1:?pass the freestanding archive to test}")
sdk=$(realpath "$NIL_SDK")
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
"$sdk/nilcompiler" --quiet --no-stdlib --no-bundle --unmanaged -o boolean.nil "$here/boolean.ny"
"$sdk/nilassembler" --unmanaged --freestanding --no-red-zone --code-model large -o boolean.o boolean.nil

link() {
  "${CXX:-c++}" -std=c++17 -O2 -ffreestanding -fno-rtti -fno-exceptions \
    -fno-stack-protector -fno-pie -fno-pic -mcmodel=large -static -nostdlib \
    "$@" "$here/boolean.cpp" boolean.o "$archive" -o probe
}

link
timeout 5 ./probe
high=-Wl,-Ttext-segment=0x600000000000
link "$high"
timeout 5 ./probe
for value in -1 2 '(-9223372036854775807L-1)' 9223372036854775807L; do
  link "$high" "-DINVALID=$value"
  timeout 5 ./probe
done

link "$high" -DINVALID=2 -DRETURN_FROM_REPORTER
status=0
marker=$(timeout 0.25 ./probe) || status=$?
if [[ $marker != ok || $status != 124 ]]; then
  echo "Expected the runtime to stop after the host reporter returned" >&2
  exit 1
fi
echo "Freestanding integer Booleans passed"
