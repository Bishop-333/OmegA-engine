## Build Instructions

### windows/msys2

Install the build dependencies:

`MSYS2 MSYS`

* pacman -Syu
* pacman -S make mingw-w64-x86_64-gcc mingw-w64-i686-gcc

Use `MSYS2 MINGW32` or `MSYS2 MINGW64` depending on your target system, then copy resulting binaries from created `build` directory or use command:

`make install DESTDIR=<path_to_game_files>`

---

### windows/mingw

All build dependencies (libraries, headers) are bundled-in

Build with either `make ARCH=x86` or `make ARCH=x86_64` commands depending on your target system, then copy resulting binaries from created `build` directory or use command:

`make install DESTDIR=<path_to_game_files>`

---

### generic/ubuntu linux/bsd

You may need to run the following commands to install packages (using a fresh ubuntu installation as example):

* sudo apt install build-essential cmake nasm
* sudo apt install libcurl4-openssl-dev libopenal-dev libsdl3-dev

Build with: `make`

Copy the resulting binaries from created `build` directory or use command:

`make install DESTDIR=<path_to_game_files>`

---

### raspberry pi os

Install the build dependencies:

* apt install cmake
* apt install libsdl3-dev libopenal-dev libcurl4-openssl-dev

Build with: `make`

Copy the resulting binaries from created `build` directory or use command:

`make install DESTDIR=<path_to_game_files>`

---

### macos

* SDL3, OpenAL, and MoltenVK are bundled by default (`USE_LOCAL_HEADERS=1`)

Build with:
* `make` - binaries and modular OpenGL/Vulkan renderers only
* `make app` - single-architecture `build/release-darwin-<arch>/OmegA.app`
* `./make-macosx-ub2.sh` - Universal 2 (`x86_64` + `arm64`) `build/release-darwin-universal2/OmegA.app`

Set `MACOSX_DEPLOYMENT_TARGET` (e.g. `10.15` for `x86_64`, `11.0` for `aarch64`) when building binaries intended for older macOS releases.

Copy the resulting binaries or `OmegA.app` bundle from the `build` directory to your OpenArena folder (e.g. launch mods with `open -n OmegA.app --args +set fs_game ratmod`). If macOS Gatekeeper blocks a downloaded un-notarized build, clear its quarantine attribute with `xattr -dr com.apple.quarantine OmegA.app` or allow it under **System Settings > Privacy & Security > Open Anyway**.

---

### ppc64le / ppc64 (PowerPC 64-bit)

Install the build dependencies (same as generic linux above), then build with:

`make`

The JIT compiler (`vm_powerpc.c`) supports optional ISA-level optimizations that are enabled automatically based on compiler target flags:

* **ISA 2.07 (POWER8)**: Uses direct-move instructions (`mtvsrwa`, `mfvsrwz`, `xscvdpsxws`) to eliminate memory round-trips in float/int conversions (`OP_CVIF`, `OP_CVFI`)
* **ISA 3.0 (POWER9)**: Uses hardware modulo instructions (`modsw`, `moduw`) to replace 3-instruction sequences for `OP_MODI` and `OP_MODU`

To enable these optimizations, pass the appropriate `-mcpu` flag:

`make CFLAGS='-mcpu=power8'` - enable ISA 2.07 optimizations

`make CFLAGS='-mcpu=power9'` - enable ISA 2.07 + ISA 3.0 optimizations

`make CFLAGS='-mcpu=native'` - auto-detect based on build machine (note: resulting binary may not be portable to older hardware)

Without explicit `-mcpu`, the optimizations depend on the compiler/distro defaults. The JIT gracefully falls back to baseline instruction sequences when the target ISA level is not available.

---

Several Makefile options are available for linux/mingw/macos builds:

`BUILD_CLIENT=1` - build unified client/server executable, enabled by default

`BUILD_SERVER=1` - build dedicated server executable, enabled by default

`USE_SDL=1` - use SDL3 backend for video, audio, input subsystems, enabled by default, enforced for macos

`USE_VULKAN=1` - build vulkan modular renderer, enabled by default

`USE_OPENGL=1` - build opengl modular renderer, enabled by default

`USE_RENDERER_DLOPEN=1` - do not link single renderer into client binary, compile all enabled renderers as dynamic libraries and allow to switch them on the fly via `\cl_renderer` cvar, enabled by default

`RENDERER_DEFAULT=vulkan` - set default value for `\cl_renderer` cvar or use selected renderer for static build for `USE_RENDERER_DLOPEN=0`, valid options are `opengl`, `vulkan`

`USE_SYSTEM_JPEG=0` - use current system JPEG library, disabled by default

`MOD_DEFAULT=omega` start a mod at launch, valid options are `omega`, `rat`, `aftershock` or `null` (no mod)

`QUAKE3=0` - change the basegame to Quake3 instead of OpenArena, disabled by default

Example:

`make BUILD_SERVER=0 USE_RENDERER_DLOPEN=0 RENDERER_DEFAULT=vulkan` - which means do not build dedicated binary, build client with single static vulkan renderer
