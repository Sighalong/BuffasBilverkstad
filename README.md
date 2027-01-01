# Buffas Bilverkstad

[![Latest release](https://img.shields.io/github/v/release/Sighalong/BuffasBilverkstad)](https://github.com/Sighalong/BuffasBilverkstad/releases/latest)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

Play the 1997 Swedish CD-ROM game **Mulle Meck bygger bilar** (English: *Gary Gadget: Building Cars*) on
modern computers, including Apple Silicon Macs, with no CD in the drive.

Buffas Bilverkstad is a set of patches for the Director engine in [ScummVM](https://www.scummvm.org) 2026.4.0.
Stock ScummVM recognises the game but gets stuck at the name screen. With these patches, the whole game loop
plays: the name screen, garage, junkyard, yard, driving and destinations.

> **Just want to play?** Follow the step-by-step **[install guide](INSTALL.md)** for Mac, Windows or Linux.
> No programming needed.

> [!IMPORTANT]
> **No game data is included.** You need your own legally obtained copy of the game, on CD or as an ISO.
> This repository contains only source patches, scripts and documentation: no files from the original disc and
> no disc image. *Mulle Meck* belongs to its respective rights holders. This project is not affiliated with them
> or with the ScummVM team.

## Contents

- [Quick start](#quick-start)
- [Requirements](#requirements)
- [Preparing the game files](#preparing-the-game-files)
- [Building from source](#building-from-source)
- [Running](#running)
- [Status and known issues](#status-and-known-issues)
- [How it works](#how-it-works)
- [Repository layout](#repository-layout)
- [Reporting problems](#reporting-problems)
- [Acknowledgements](#acknowledgements)
- [License](#license)

## Quick start

1. Download the package for your computer from
   [Releases](https://github.com/Sighalong/BuffasBilverkstad/releases/latest) and unpack it.
2. Copy the game from your disc or `.iso` (see [Preparing the game files](#preparing-the-game-files)). On a Mac, put
   the `.iso` next to the app and double-click `Copy game from ISO.command`.
3. Start *Buffas Bilverkstad*, click *Add Game…*, choose the game folder, then click *Start*.

The programs aren't signed by Apple or Microsoft, so the first start needs an extra click. The
[install guide](INSTALL.md) shows how.

## Requirements

| | Download | Tested |
|---|---|---|
| **macOS 11 or newer**, Apple Silicon | `…-macOS-arm64.zip` | earlier versions played by hand, this one automatically |
| **macOS 11 or newer**, Intel | `…-macOS-x86_64.zip` | start-tested only |
| **Windows 10 or newer**, 64-bit | `…-Windows-x86_64.zip` | start-tested only |
| **Linux**, 64-bit, 2022 or newer, with SDL2 | `…-Linux-x86_64.tar.gz` | start-tested only |

"Start-tested" means that the program starts on a clean machine. The game itself has only been run on
Apple Silicon. Tell us how it goes on yours!

## Preparing the game files

You need three folders from the disc, copied into one folder (called `game/` here):

```
game/
├── DATA/      MULLE32.EXE, *.DXR, *.CXT, FILEIO.X32, ...
├── MOVIES/
└── XTRAS/     plus a copy of DATA/FILEIO.X32
```

**From an `.iso` (any system with bsdtar, including every Mac):** no mounting needed.

```bash
tools/copy-game-from-iso.sh disc.iso game
```

It copies `DATA`, `MOVIES` and `XTRAS` and puts the extra copy of `FILEIO.X32` in place. In the macOS release zip
the same script is the double-clickable `Copy game from ISO.command`. Modern macOS can't mount this ISO: the disc
is a Mac/PC hybrid, and macOS no longer reads its classic HFS side.

**By hand (CD, or a mounted ISO on Windows or Linux):**

1. Mount the ISO or insert the CD:
   - **Windows:** right-click the `.iso` and choose *Mount*.
   - **Linux:** open it with your file manager, or run `sudo mount -o loop,ro disc.iso /mnt`.
2. Copy `DATA`, `MOVIES` and `XTRAS` into `game/`.
3. Copy `DATA/FILEIO.X32` into `XTRAS/`. The game looks for its FileIO Xtra there.
4. Unmount the disc. It is no longer needed.

Folder names may show in lower case on Linux. That's fine, because ScummVM matches them case-insensitively.

## Building from source

`build.sh` downloads the pinned ScummVM 2026.4.0 source (and on macOS and Windows, SDL2 2.30.12) and checks their
SHA-256 sums. It then applies `patches/*.patch` in order and builds a Director-only ScummVM into `build/`.
Nothing is installed system-wide.

**macOS.** Homebrew isn't needed. SDL2 is built statically with a small cursor fix. The result runs on macOS 11 and
newer; `MACOSX_DEPLOYMENT_TARGET=12.0 ./build.sh` changes that.
```bash
xcode-select --install   # once, if you don't have the command line tools
./build.sh
```

**Linux (Debian/Ubuntu shown):**
```bash
sudo apt install build-essential libsdl2-dev curl
./build.sh
```
Fedora: `gcc-c++ make patch SDL2-devel curl`. Arch: `base-devel sdl2 curl`.

**Windows (MSYS2 MINGW64 shell):**
```bash
pacman -S --needed base-devel mingw-w64-x86_64-toolchain mingw-w64-x86_64-zlib curl
./build.sh
```

Set `JOBS=4 ./build.sh` to limit parallel jobs. Reruns are incremental.

**Using your own ScummVM tree.** Apply the patches in numeric order to a ScummVM 2026.4.0 source tree, then
build with the Director engine enabled:
```bash
for p in patches/*.patch; do patch -p1 < "$p"; done
```

**Packaging.** `tools/package-macos.sh v1.0.0` (macOS) or `tools/package-generic.sh v1.0.0` (Linux, Windows) turns a
build into the download and its `.sha256`. They refuse to pack local paths, user names or game files. GitHub Actions
(`.github/workflows/build.yml`) does this for every platform when a version tag is pushed.

## Running

```bash
./run.sh /path/to/game            # play
./run.sh /path/to/game --log      # play and write the main events to build/run.log
./run.sh /path/to/game --trace    # play and write a full Lingo trace to build/run.log
```

- `run.sh` uses `build/scummvm-2026.4.0/scummvm` if you built it. Otherwise it uses `Buffas Bilverkstad.app`
  when the app is in the same folder.
- `run.sh` keeps everything next to itself: the config in `scummvm.ini` and saved games in `saves/`.
- The patched binary also works like any other ScummVM: start it, choose *Add Game…* and select the game folder.
- On Windows, start a build you made yourself from the MINGW64 shell (it needs the MSYS2 DLLs on `PATH`).

## Status and known issues

The game can be played from start to end: name screen, intro, garage, junkyard, yard, driving, all the places you can
visit, the car show, the photo album, and the credits. 96 patches against ScummVM 2026.4.0 make that possible, plus
one SDL2 fix on macOS.

Every place has been run automatically, though not with every outcome, and none gave an error. Not all of them have been
played by hand.

Known issues:
- Names may be missing on the race track's high-score board.
- A few conversations may be cut short.
- Closing the window while a scene is playing asks a "quit anyway?" question.
- Printing the diploma does nothing.
- The window can stay white for a few seconds at start.

See [CHANGELOG.md](CHANGELOG.md) for what changed in each release.

**What about the official ScummVM?** Its developers are also working on this game. In January 2027 their development
version couldn't drive the car yet, because it doesn't read the arrow keys the way the game asks for them. Once an
official release plays the whole game, use that instead.

## How it works

The game is a Macromedia Director 6 project (ScummVM target `garygadget1-win-sv`). The patches fix the
Director 6 behaviour it relies on, including:
- sound channels
- sprite spans and behaviors
- editable text fields
- the saved-data cast
- cursors
- palette fades
- several Lingo built-ins

Every patch is a plain diff against ScummVM 2026.4.0 with a descriptive header:

- [docs/PATCHES.md](docs/PATCHES.md) has one line per patch: what it fixes and which files it touches.
- [docs/INVESTIGATION.md](docs/INVESTIGATION.md) explains what went wrong in the game and why.
- [docs/DIAG-FLAGS.md](docs/DIAG-FLAGS.md) covers the opt-in diagnostics for developers: `MDIAG` log lines and
  the `MULLE_*` test variables. They are off unless you turn them on.

## Repository layout

| Path | Purpose |
|---|---|
| `INSTALL.md` | Step-by-step install guide for players |
| `build.sh` | Downloads, verifies, patches and builds |
| `run.sh` | Starts the game with a project-local config and saves |
| `patches/NNN-*.patch` | Engine patches, applied in numeric order (`diag-`/`mdiag-` patches add opt-in diagnostics) |
| `patches/sdl/` | macOS-only SDL2 fix (hidden Cocoa cursor) |
| `tools/copy-game-from-iso.sh` | Copies the game out of the `.iso` without mounting it (`Copy game from ISO.command` in the macOS zip) |
| `tools/package-macos.sh`, `tools/package-generic.sh` | Build the downloads for macOS, Linux and Windows |
| `tools/privacy-check.sh`, `.githooks/` | Stop personal details from being committed |
| `tools/cap-log.pl`, `tools/log-summary.sh` | Log capping and summaries for debugging (`log-summary.sh` needs zsh) |
| `docs/` | Patch list, investigation log, diagnostics |
| `CHANGELOG.md` | Release history |

## Reporting problems

Open an [issue](https://github.com/Sighalong/BuffasBilverkstad/issues) and include:
- your OS and version
- the release or commit you used
- what you did just before the problem

A log helps a lot: `./run.sh /path/to/game --log` writes one to `build/run.log`. On Windows, run
`set MULLE_DIAG=1` in a Command Prompt and start the program from there. Logs never contain game data. They may contain the folder paths on your computer, so check them before posting.

## Acknowledgements

- The [ScummVM](https://www.scummvm.org) team, for the Director engine this builds on. Patch 096 uses a fix from their
  development version.
- dankar89's [mellemuck](https://github.com/dankar89/mellemuck) notes, which pointed to three of the bugs fixed
  here (patches 085, 086 and 091). The fixes are our own code.
- The [TypeScript rebuild](https://github.com/Bambi-pa-hal-is/mulle-meck-bilar-typescript) of the game, whose notes on
  each place were used to check the outcomes. No code was taken from it.

## License

ScummVM is licensed under the GNU General Public License, version 3 or later. These patches modify ScummVM and
are released under the same license (see [LICENSE](LICENSE)). The SDL patch modifies SDL2, which uses the zlib
license.
