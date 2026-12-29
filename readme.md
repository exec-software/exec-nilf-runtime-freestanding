# NIL Freestanding Runtime

Link NIL programs for targets that run without a host operating system.

This archive targets fixed-address consumers. The framework’s ELF link checks cover the runtime’s freestanding contract.

## Component references

- [Engineering notes](notebook/README.md)
- [Freestanding native targets](docs/advanced/freestanding-targets.md)
- [NIL-0203: Document the host buffer contract](docs/design/NIL-0203-freestanding-host-buffers.md)

## Checked integer Booleans

On Linux x86-64, set `NIL_SDK` to an LLVM-enabled SDK and run the test against
a freestanding archive built from this unit. The [decision record](docs/design/NIL-0240-freestanding-integer-booleans.md)
includes a standalone build command.

```sh
bash tests/boolean.sh /path/to/libnilruntime_freestanding.a
```

## Source package

[NIL Framework](https://github.com/exec-software/exec-nilf) mounts this
unit at `nilruntime-freestanding`. The [Execute project](djinn.nilf-runtime-freestanding.nildata) and
[version](version) identify the source archive independently of SDK releases.

With the [Execute starter kit](https://github.com/exec-software/exec) CMake
driver installed, set `DJINN` to its `.execute/djinn.an` launcher. Run these
commands from this repository to inspect the unit and package its sources.

```sh
"$DJINN" inspect --project .
"$DJINN" package --project .
```

Find the archive in `.execute/djinn-void/packages/`. For integration testing,
use a framework checkout that pins this revision. The CMake target is `nilruntime_freestanding`.
Run the following from the framework root with its build prerequisites installed.

```sh
python3 scripts/nilf_units.py verify
cmake -S . -B build -DBUILD_TESTING=ON
cmake --build build --target nilruntime_freestanding
cmake --build build
ctest --test-dir build --output-on-failure --no-tests=error
```

See the [source packaging decision](docs/design/NIL-0181-version-framework-source-units.md)
for provenance and compatibility checks. Submit source changes here and
update the framework pin in a separate review.

[Contributors](contributors.md) · [MIT license](LICENSE) · [Security](SECURITY.md) · [Support Execute Software on Ko-fi](https://ko-fi.com/execsoftware)
