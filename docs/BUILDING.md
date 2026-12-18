# Building OpenTS

> [!IMPORTANT]
> OpenTS supports Visual Studio 2022 `Win32` and `x64` builds, each in Debug
> and Release. All four were verified from a fresh CMake configuration. A
> successful build does not verify runtime behavior.

## Supported target

| Component | Requirement |
| --- | --- |
| Host | Windows |
| Target platforms | 32-bit (`Win32`) and 64-bit (`x64`) |
| Processor | SSE4.1, so an Intel Core 2 from the 45 nm (Penryn) generation or an AMD FX (Bulldozer) onward; the `x64` build needs a 64-bit processor and Windows |
| Generator and compiler | Visual Studio 2022 MSVC 19.30 or newer |
| Windows SDK | A Visual Studio-installed Windows SDK |
| CMake | 3.23 or newer |
| C++ language level | C++20 |
| Configurations | Debug and Release, on both platforms |

Other generators, compilers, architectures, and configurations are currently
unsupported.

The processor requirement comes from bgfx's `bx` library, which uses SSE4.1
instructions without checking for them at run time. The `/arch:SSE2` compiler
option does not lower the requirement. Upstream `bx` also uses POPCNT, which
the patch described under [Dependencies](#dependencies) removes.

Install Visual Studio 2022 with the **Desktop development with C++** workload,
a Windows SDK, and CMake 3.23 or newer. Git for Windows is needed to clone the
repository, initialize its submodules, and download the renderer dependencies
during CMake configuration.

### Save and network compatibility between the platforms

A save records pointer identities at a fixed width, but the members and raw
structures around them travel at the build's own widths, so a `Win32` build and
an `x64` build do not read each other's saves. Their network packets differ for
the same reason.

Nothing detects this. The packed version stamp that saves and network packets
carry records the version, not the pointer width, so a build of either platform
accepts the other's save and admits it to a network game, and the result is a
failed load or a desync rather than a refusal. Until the stamp distinguishes
them, keep a saved game with the platform that wrote it, and play a network
game with peers running the same platform.

## Dependencies

The renderer uses [bgfx](https://github.com/bkaradzic/bgfx) through a pinned
`thirdparty/bgfx.cmake` release. Initialize the project's submodules before
configuring:

```powershell
git submodule update --init --recursive
```

By default, the first configure in a build directory downloads the pinned bgfx,
bx, and bimg revisions from GitHub. To configure offline, provide their source
directories with
`-DBGFX_DIR=`, `-DBX_DIR=`, and `-DBIMG_DIR=`.

The configure step applies `thirdparty/patches/<dependency>-*.patch` to each
downloaded dependency. `bx-no-popcnt.patch` replaces `bx`'s POPCNT instruction
with portable code. `bgfx-warp-adapter.patch` lets Direct3D 11 fall back to
Microsoft's software renderer, WARP, when the graphics card cannot create a
feature level 11.0 device. Sources given with `-DBGFX_DIR=`, `-DBX_DIR=`, or
`-DBIMG_DIR=` are used as they are, so apply the patches to them yourself.

The engine builds [miniz](https://github.com/richgel999/miniz) from the copy
bundled in bimg under `3rdparty/tinyexr/deps/miniz`. The engine and its PNG and
replay tests use the same library.

The audio layer uses [miniaudio](https://github.com/mackron/miniaudio),
vendored through `thirdparty/miniaudio` at a tested tag and compiled as one
translation unit from `thirdparty/miniaudio-impl.c`.

The user interface toolkits are [RmlUi](https://github.com/mikke89/RmlUi),
with [FreeType](https://freetype.org) rasterizing its fonts, and
[Dear ImGui](https://github.com/ocornut/imgui) for developer overlays. They are
vendored through `thirdparty/RmlUi`, `thirdparty/freetype`, and
`thirdparty/imgui` at tested tags. FreeType builds with its bundled zlib copy
and without bzip2, PNG, HarfBuzz, or Brotli; Dear ImGui is compiled from its
core sources without any of its bundled backends.

[SDL](https://github.com/libsdl-org/SDL) 3 is vendored through `thirdparty/SDL`
at a tested tag and linked statically. Only its video subsystem, which covers
the window, its events, and keyboard and mouse input, is built. Its audio,
rendering, GPU, camera, joystick, haptic, HIDAPI, sensor, power, dialog, and
tray subsystems are left out, along with its OpenGL, OpenGL ES, and Vulkan
support.

Test harnesses can use [doctest](https://github.com/doctest/doctest), vendored
through `thirdparty/doctest` at a tested tag and linked only into the
harnesses, never into the game. A harness registered with `DOCTEST` in
`opents_add_test` appears in CTest as one test per case, named
`<harness>.<case>`, such as `audiohandle.the index is masked`. Its executable
runs a single case with `-tc="<case>"`, and `*` matches any text.

For a fresh clone, use `git clone --recurse-submodules`. Configuration stops
with instructions if a submodule is missing. Update a pinned tag in a
separate change.

Compression uses [LZO](https://www.oberhumer.com/opensource/lzo/) 2.10,
vendored under `thirdparty/lzo` and built by `thirdparty/CMakeLists.txt`.
Upstream publishes releases as a tarball rather than through a repository, so
this copy is checked in instead of pinned as a submodule. It holds only the
LZO1X-1 sources the engine calls; take a later release by extracting it over
the files already there, in a separate change.

The engine's trigonometry, `pow`, and `log` come from the math sources of
[musl](https://musl.libc.org) 1.2.5, built as the `muslmath` library. The
Win32 and x64 C runtimes return different results for some inputs, which takes
a match between the two builds out of sync, so engine code outside `code/audio`
and `code/ui` calls these through `code/detmath.h` instead of `<cmath>`. The
`detmath` test holds their results to fixed values.

The engine needs 28 of musl's files, so they are vendored under
`thirdparty/musl` instead of pinning the whole C library as a submodule.
`thirdparty/musl/src/math` holds unmodified copies of the double-precision
files, and `thirdparty/musl/shim` replaces musl's internal headers for MSVC.
Twelve of those files carry Sun's fdlibm notices, which
`thirdparty/licenses/musl-fdlibm.txt` reproduces for the release package. Take a
later release by copying the same files over these, in a separate change, and
update that notice file if their notices change.

## Configure and build

Run these commands from the repository root in PowerShell:

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A Win32
cmake --build build --config Debug
cmake --build build --config Release
```

`-A` selects the platform, and a build directory holds one of them. Configure
`x64` beside the 32-bit build rather than over it:

```powershell
cmake -S . -B build/x64 -G "Visual Studio 17 2022" -A x64
cmake --build build/x64 --config Debug
cmake --build build/x64 --config Release
```

CMake normally finds Visual Studio through the Visual Studio Installer. For an
unregistered installation, set `CMAKE_GENERATOR_INSTANCE` to its directory and
product version.

The solution contains only Debug and Release. Each writes its runtime files to
`<build directory>/bin/<configuration>/` and copies nothing anywhere else. The
test harnesses build into `<build directory>/test-bin/<configuration>/`, so
`bin/` holds only what the game runs. Compiler and linker intermediates stay in
the selected build directory.

The `sdlwindow` test is registered only when the build is configured with
`-DOPENTS_DESKTOP_TESTS=ON`, which continuous integration sets. The test raises
its own window, sets the keyboard state, and moves the pointer into the window,
so run it on a desktop nobody is using. It fails while another window, such as
a running game, keeps the keyboard focus. Checks that need the pointer over the
window are reported as not run when the pointer cannot be moved there.

| Configuration | Runtime files |
| --- | --- |
| Debug | `GameD.exe`, `GameD.pdb`, `GameD.map`, `Language.dll`, `ui/` |
| Release | `Game.exe`, `Game.pdb`, `Game.map`, `Language.dll`, `ui/` |

`ui/` is the repository's directory of UI documents, styles, and font. The
`OpenTSUIFiles` target places it beside the executable, so an edited document
reaches the output without a relink.

Run a build from its output directory, naming the game data with `-DATADIR=`:

```powershell
build\bin\Debug\GameD.exe -DATADIR=Run
```

`OPENTS_GAME_DIR` names that data directory for the generated Visual Studio
debugger settings and defaults to `Run/`. The data directory is only read from.
Saved games, logs, and crash reports go to the user directory, which defaults to
the executable's own directory, so a build writes beside itself unless
`-USERDIR=` says otherwise.

## Experimental clang-cl cross-build

An unsupported Linux cross-build is available for compiler-portability work. It
uses native `clang-cl`, LLD, and LLVM library and resource tools with the
MSVC headers and libraries. It does not expand the supported build matrix or
establish runtime behavior.

The reconstructed codebase may still contain undefined behavior that the
supported MSVC build happens not to expose. A successful clang-cl build may
therefore run incorrectly or fail at runtime; validate any result separately.

Provide a directory containing a Visual Studio layout and Windows SDK. The
cross-build uses the layout's default MSVC toolset and newest complete SDK.
Configure a single-configuration Ninja build:

```bash
cmake -S . -B build/clang-cl -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/clang-cl-msvc.cmake \
  -DOPENTS_MSVC_ROOT=/path/to/msvc
cmake --build build/clang-cl
```

`OPENTS_TARGET_ARCH` defaults to `x86`. For x64, add
`-DOPENTS_TARGET_ARCH=x64` and use a separate build directory.

The toolchain requires `clang-cl`, `lld-link`, `llvm-lib`, `llvm-mt`, and
`llvm-rc` on `PATH`. It exports `compile_commands.json`; one configuration in
`.vscode/c_cpp_properties.clang.example.json` reads that file for IntelliSense.

## Experimental Apple Silicon configure

An unsupported macOS configure is available for Apple Silicon
compiler-portability work. It uses Apple Clang and Ninja on arm64. It does
not expand the supported build matrix or establish runtime behavior.

On Windows, `code/startup.cpp` enters through `WinMain`. On macOS it enters
through `main`. Configure finishes. The Debug build links
`build/macos/bin/GameD`. Its strings come from the `STRINGTABLE` entries in
`code/language/language.rc`.

Install CMake and Ninja, then initialize the submodules if the `thirdparty/`
directories are empty:

```bash
brew install cmake ninja
git submodule update --init --recursive
```

Configure a single-configuration Ninja build from the repository root. Debug
and Release each need their own directory:

```bash
cmake -S . -B build/macos -G Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build/macos
```

```bash
cmake -S . -B build/macos-release -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build/macos-release
```

This build also registers the `contentinstall` harness, which checks the
freeware catalog against the worker manifest, and the `darwin-args`
harness, which checks a non-ASCII `-DATADIR` argument and the current
layout's key names. Build and run them with:

```bash
cmake --build build/macos --target ContentInstall DarwinArgs
ctest --test-dir build/macos -R 'contentinstall|darwin-args'
```

The remaining test harnesses reach the Windows engine, so they are not
registered here. The configure writes `compile_commands.json` into the build
directory. Point `-DATADIR=` at a Tiberian Sun data directory:

```bash
build/macos/bin/GameD -DATADIR=/path/to/tibsun
```

## Build from Visual Studio Code

With the recommended extensions installed, the repository provides:

- CMake Tools settings;
- a configure task, a configuration picker, and hidden per-configuration tasks
  used by the launch configurations;
- launch and attach configurations;
- Test Explorer integration.

Standard VS Code shortcuts such as `Ctrl+Shift+B`, `F5`, and `Ctrl+F5` work as
usual.

## Build identity

The top-level `CMakeLists.txt` declares the project version in
`project(OpenTS VERSION ...)`. Since `project()` accepts only numbers, any
SemVer prerelease label goes in `OPENTS_VERSION_PRERELEASE`. Both values must
match the development entry in the manual's release registry;
`python manual/tools/manage.py check` verifies this.

A release candidate's label comes from its tag instead. When
`OPENTS_VERSION_PRERELEASE` is empty, a build whose commit carries a tag such
as `v0.2.0-rc1` reports `0.2.0-rc1`, unless the same commit also carries the
plain `v0.2.0` tag. `-DOPENTS_VERSION_LABEL=rc1` sets the label explicitly; the
release workflow uses it. The setting stays in that build directory's cache for
later builds, so clear it with `-DOPENTS_VERSION_LABEL=` when it no longer
applies. The label is shown with the version but is not part of the packed
version.

`SILICONSUN_VERSION` in the top-level `CMakeLists.txt` is the product version
the player sees. It is separate from `project(OpenTS VERSION ...)`, which
remains the save and network stamp.

Each build writes three generated headers from those versions and the
repository state:

| Header | Contents |
| --- | --- |
| `opents_version.h` | The OpenTS version components, the version string, a prerelease flag, and the packed version number |
| `opents_build.h` | The commit, branch, commit date, whether tracked files were modified, and the OpenTS version as it is displayed |
| `siliconsun_version.h` | The siliconsun product version and whether this build is an official release |

The packed version stores the major, minor, and patch components in one byte
each. Saves and network peers reject a different number. Builds within one
release cycle, including prereleases, share it, but their saves, replays, and
network sessions may still be incompatible. The stamp does not record the
target platform; see
[Save and network compatibility between the platforms](#save-and-network-compatibility-between-the-platforms).

The title screen prints the siliconsun version at the bottom right, above the
copyright line. A normal build appends the commit and the architecture, such
as `siliconsun 1.3.1 (ab12cd3, x64)`. When tracked files differ from that
commit, the line includes `, modified`. An official build configured with
`-DOPENTS_OFFICIAL_BUILD=ON` prints the declared version alone, such as
`siliconsun 1.3.1`. A build without Git metadata does the same.

The version dialog and the crash report add `OpenTS` and `OPENTS_VERSION`.
The debug log banner adds the OpenTS version, the architecture, and the build
type. The dialog's internal version line prints `OPENTS_VERSION`. An
out-of-sync report prints the siliconsun line, then `OpenTS` and
`OPENTS_VERSION`, then that internal version. The commit identifies a build
for diagnostics; it is not a save or network compatibility stamp.

The version resources in `Game.exe` and `Language.dll` record
`SILICONSUN_VERSION`. The macOS release bundle records it as
`CFBundleShortVersionString` and `CFBundleVersion`.

`opents_version.h` changes only with the OpenTS version, and
`siliconsun_version.h` changes only with `SILICONSUN_VERSION` or the
official-build option. An ordinary commit does not rebuild code that reads
only those headers. `opents_build.h` is checked on every build, so a new
commit appears in the siliconsun line without reconfiguring. An unchanged
header is not rewritten.

A tag or pull-request build uses a detached checkout with no branch. Its stamp
uses a ref that points to the commit, preferring a tag, so a pull-request CI
build names the pull request instead of `HEAD`.

Git is optional at build time once the complete source tree is present. Without
Git or repository metadata, the build records the commit as `unknown` and the
siliconsun line omits it.

## Continuous integration

Publishing a GitHub release is the only workflow. It builds two official
Release clients of the OpenTS engine from the tagged commit and attaches a
siliconsun zip of each to the release:

| Zip | Client |
| --- | --- |
| `siliconsun-<tag>-x64.zip` | Windows x64. `SUN.EXE`, `Language.dll`, `Game.pdb`, `ui/`, and the license notices. The executable is built as `Game.exe` and renamed for Steam. |
| `siliconsun-<tag>-macos.zip` | Apple Silicon. `siliconsun.app` and the license notices. Developer ID signed and notarized when the Apple signing secrets in [Maintaining](../manual/MAINTAINING.md#macos-signing) are set; otherwise ad-hoc signed. Strings are compiled in, so the zip has no `Language.dll`. |

The Windows job uses Visual Studio 2022 on `windows-2022`, runs CTest, and
reads its files from `build/bin/Release/`. The macOS job uses Apple Clang and
Ninja on the Apple Silicon runner, reads its files from `build/macos/bin/`,
and packs them into `siliconsun.app` before zipping. With the Apple signing
secrets set, that job notarizes the app.

Either job failing fails the workflow. The workflow attaches the zips and
does not edit the release notes. See
[Maintaining](../manual/MAINTAINING.md) for the full release procedure.

Pull requests, ordinary pushes, and the daily schedule do not build.

## Verification boundary

The supported matrix was verified on September 11, 2026 with CMake 4.3.3,
Visual Studio 2022 Community 17.14.37614.0, MSVC 19.44.35228, and Windows SDK
10.0.26100. Fresh Win32 and x64 builds completed successfully in both
configurations, and CTest passed all 40 tests in each of the four. The builds
retain inherited MSVC warnings; warnings are not treated as errors, but
contributions should not add new warnings.

This verifies only that the supported toolchain compiles, links, passes the
tests, and produces the listed files. Runtime behavior requires separate play
testing, and the x64 build has none of that history: only the Win32 build has
been played.

The repository contains no maps, movies, audio, or other original game assets.
Keep legally obtained runtime data local and outside version control. The
repository safety rules are in [CONTRIBUTING.md](../CONTRIBUTING.md).
