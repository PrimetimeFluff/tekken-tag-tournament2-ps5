# Tekken Tag Tournament 2 for PS5
[<img src="https://prosperostore.net/press/badge-dark.png" alt="Get it on ProsperoStore" height="56">](https://prosperostore.net/app/PPSA99536/)

**RC 1.0.059 — Native PS5 Homebrew Port**

Tekken Tag Tournament 2 for PS5 runs the Xbox 360 game natively on a jailbroken PS5. The app installs the game from your own Xbox 360 disc image and Title Update 3, prepares shaders on the console, and supports the controller, saves, and profile renaming.

**[Official release 01.000.059](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/releases/tag/01.000.059)** · **[Firmware 14.x fixed build](../../releases)** · [Engineering notes](docs/ENGINEERING.md) · [Report an issue](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/issues)

Based on the upstream native PC port by shihabal3amri: [Upstream project](https://github.com/shihabal3amri/tekken-tag-tournament-2-pc).

## Firmware 14.x fix

The official `01.000.059` helper programs stop on firmware 14.00 and newer with:

```text
Installer heartbeat stopped. Output retained; relaunch to recheck.
```

This build fixes that ([upstream issue #5](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/issues/5)):

- `tekken-installer.elf` and `tekken-cache-writer.elf` are rebuilt for firmware 14.00 to 14.42.
- Every other file is the same as the official `01.000.059` release, byte for byte.
- No game data is included.
- Tested on a PS5 with firmware 14.42, folder method: extraction, shader preparation, and game startup all completed.

Download `PPSA99536-14.42.zip` from [Releases](../../releases), or run `tools/get-ps5-app.ps1` to build the same folder from the official `PPSA99536.zip`. Full details, checksums, and test status: [docs/FIRMWARE-14.X-FIX.md](docs/FIRMWARE-14.X-FIX.md).

## Quick start

1. Prepare your own Xbox 360 copy of **Tekken Tag Tournament 2 (USA, Europe)** and the matching **Title Update 3**. Do not extract either file.
2. Rename the disc image to `tekken.iso` and put both files in `/data/ttt2/` on the PS5. See [Step 1](#step-1--prepare-your-xbox-360-game-files).
3. Get the app folder for your firmware:
   - Firmware 14.00 to 14.42: `PPSA99536-14.42.zip` from [Releases](../../releases), or build it with `tools/get-ps5-app.ps1` (Windows PowerShell).
   - Firmware 13.60 and older: `PPSA99536.zip` from the [official release](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/releases/tag/01.000.059).
4. Close Tekken, copy the `PPSA99536` folder to `/data/homebrew/PPSA99536`, rescan in ShadowMount, and start **Tekken Tag Tournament 2**.
5. Keep the app open while it extracts the game data and prepares shaders. Later starts skip this work.

A fresh start can take several minutes.

## Requirements

- A jailbroken PS5 with a homebrew environment that can launch native applications through ShadowMount (ShadowMountPlus), and a payload loader on port 9021.
- On firmware 14.00 to 14.42, the fixed helper programs in this build (see [Firmware 14.x fix](#firmware-14x-fix)).
- **Tekken Tag Tournament 2 (USA, Europe)** — Xbox 360 disc image (ISO).
- **Title Update 3 (TU3)** matching the supported Xbox 360 game version.
- About 25 GB of free space on the PS5 for the ISO (8.74 GB), extracted game data, shader cache, and saves.

**Important:** The supported disc image is specifically the Xbox 360 release identified as **Tekken Tag Tournament 2 (USA, Europe)**.

Other regional revisions, modified disc images, and PS3 or Wii U versions have not been verified for compatibility.

Commercial game files are not included. Users must provide their own legally obtained Xbox 360 game dump and matching title update.

The official build was tested on one homebrew PS5 setup. The firmware 14.42 fixed build was tested on a second setup. Compatibility across other firmware versions and game revisions remains to be established.

## Installation

### Step 1 — Prepare your Xbox 360 game files

Obtain a disc image from your own copy of **Tekken Tag Tournament 2 (USA, Europe) — Xbox 360** and rename the ISO file to exactly `tekken.iso`. Do not extract the ISO or modify its contents.

Put the ISO and the matching **Title Update 3 (TU3)** file on the PS5 at these exact paths (use FTP on port 2121 with no password, or the ShadowMountPlus web page at `http://PS5-IP:10101`):

```text
/data/ttt2/tekken.iso
/data/ttt2/TU_174Q22P_0000008000000.00000000000O2
```

File names and paths are case-sensitive. Do not rename the TU3 file.

### Step 2 — Install the PS5 application

| PS5 firmware | App ZIP | Where to get it |
|---|---|---|
| 14.00 to 14.42 | `PPSA99536-14.42.zip` | [Releases](../../releases), or build it with `tools/get-ps5-app.ps1` |
| 13.60 and older | `PPSA99536.zip` | [Official release 01.000.059](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/releases/tag/01.000.059) |

To build the fixed folder on Windows from a clone of this repository (optional):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\get-ps5-app.ps1
```

The script downloads the official `PPSA99536.zip`, checks its hash, puts in the fixed helper programs, and checks every hash again. Add `-OutDir D:\TTT2-PS5` to write to another folder.

Then, for either ZIP:

1. Extract the ZIP archive.
2. Close any running Tekken Tag Tournament 2 application.
3. Copy the extracted `PPSA99536` folder to `/data/homebrew/PPSA99536` on the PS5.
4. Rescan and install the application through ShadowMount.
5. Launch **Tekken Tag Tournament 2**.

The folder `PPSA99536` must directly contain `eboot.bin` and `sce_sys/param.json`. Do not rename it or put it one level deeper.

### Step 3 — First launch and automatic preparation

On the first launch, the application automatically:

- Extracts the required game data from your supplied Xbox 360 ISO.
- Applies the matching Title Update 3.
- Prepares and compiles shaders directly on the PS5.
- Saves the shader cache for future launches.
- Starts the game after preparation completes.

This can take several minutes. A progress screen displays the current stage, percentage, shader counts, and installation status.

**Do not close the application while first-run preparation is in progress.**

Subsequent launches validate the installed game data and shader cache. If everything is current, the game launches without repeating the full preparation process.

Preparation runs again when required files or cached shaders are missing or outdated.

## Updating

**Upstream release:** `01.000.059`

**Firmware 14.x fixed build:** `01.000.059-14.42`

**PS5 Title ID:** `PPSA99536` · **Internal contentVersion:** `01.000.058`

The `01.000.059` release packages the tested v058 executable, which reports `contentVersion` `01.000.058` in `sce_sys/param.json`. The `01.000.059-14.42` build uses the same app and `param.json`, with the rebuilt helper programs. Future releases should increment the internal content version so consoles can recognize updates.

To update:

1. Download the newer release ZIP.
2. Close the running application.
3. Replace the existing `PPSA99536` application folder.
4. Rescan and reinstall through ShadowMount.
5. Launch the updated application.

Retain your installed game data, shader cache, saves, and settings.

Back up save files before experimenting with installation cleanup.

## Tested features

The following features have been tested:

- Matches against the CPU.
- Controller input.
- Application restarts.
- Persistent save data.
- Profile renaming using the on-screen keyboard.
- Automatic first-run game-data extraction.
- Automatic shader preparation and caching.
- Subsequent launches that skip preparation when the installation is current.
- Firmware 14.42 with the rebuilt helper programs in this build (see [docs/FIRMWARE-14.X-FIX.md](docs/FIRMWARE-14.X-FIX.md)).

This is a release candidate.

Online features, every game mode, and every fighter/stage combination have not received comprehensive testing.

Opening movies, menus, and character selection may exhibit stutter during a fresh installation.

## Performance and first launch

The final compiler benchmark completed in approximately **5 minutes 54 seconds**.

This measurement covers compilation into RAM and output verification. A fresh installation additionally extracts game files, saves the cache, and initializes the renderer.

The runtime uses the v056 compiler, 16 preparation workers, and eight cache writers. Rendering warmup uses one worker to reduce startup contention.

Compiler indexing changes produced the largest measured improvement.

[Measurements and engineering findings](docs/ENGINEERING.md)

## Files and troubleshooting

| Purpose | Console path |
|---|---|
| Xbox 360 ISO | `/data/ttt2/tekken.iso` |
| Title Update 3 | `/data/ttt2/TU_174Q22P_0000008000000.00000000000O2` |
| Extracted game | `/data/ttt2/installed-game-maxspeed` |
| Shader cache | `/data/ttt2/shadercache-maxspeed-v1` |
| Saves | `/data/ttt2/experimental-runtime-maxspeed/saves` |
| Settings | `/data/ttt2/experimental-runtime-maxspeed/settings.ini` |
| Runtime log | `/data/ttt2/runtime-maxspeed.log` |

### Installation problems

If the app stops at about 5% with `Installer heartbeat stopped` on firmware 14.00 or newer, use the fixed ZIP from [Firmware 14.x fix](#firmware-14x-fix).

If installation fails:

1. Verify that the ISO is the supported **Tekken Tag Tournament 2 (USA, Europe)** Xbox 360 disc image.
2. Confirm that the ISO is named `tekken.iso`.
3. Verify that the ISO and TU3 file are in their required locations.
4. Confirm that the title update matches the supported game revision.
5. Record any displayed error message.
6. Preserve the runtime log before retrying.

For crashes or performance issues, include the application version, whether this was a fresh installation, and what was happening when the issue occurred.

Remove personal information from logs before submitting a bug report.

[Report an issue](https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/issues)

## Package verification

### Official release `PPSA99536.zip`

**Release tag:** `01.000.059`

**SHA-256:**

```text
95962deb9a6833747d0fb5dd7b5faeab89de21405e1a663cf11f3943ed4cffd8
```

This checksum matches the published GitHub release asset.

The archive contains:

```text
PPSA99536/eboot.bin
PPSA99536/payloads/tekken-installer.elf
PPSA99536/payloads/tekken-cache-writer.elf
PPSA99536/sce_module/libc.prx
PPSA99536/sce_sys/icon0.png
PPSA99536/sce_sys/param.json
```

The included `param.json` reports:

```json
{
  "titleId": "PPSA99536",
  "contentVersion": "01.000.058",
  "masterVersion": "01.00"
}
```

### Firmware 14.x fixed build `PPSA99536-14.42.zip`

**Release tag:** `01.000.059-14.42`

**SHA-256:**

```text
ddb477c0785d4d4e58b0749f5ed0dede65d717d2b0ce4efebb0986473917ba5b
```

It contains the same six files. Only `payloads/tekken-installer.elf` and `payloads/tekken-cache-writer.elf` differ from the official release. Per-file hashes are in [docs/FIRMWARE-14.X-FIX.md](docs/FIRMWARE-14.X-FIX.md#checksums).

Do not install a package if its checksum differs unexpectedly from the published release.

## Build and review

[Build guide and verification status](docs/BUILDING.md) · [Source review guide](docs/REVIEWING.md)

The build guide distinguishes verified host source tests from PS5 dependency preparation and final packaging.

A browsable source snapshot has been prepared, but its bulk upload remains pending approval.

RC1 source materials remain available in the attached release archive.

## Credits and source

[Review the implementation](docs/REVIEWING.md) · [RC1 source and executable hashes](docs/RC1-PROVENANCE.json)

This project builds on the upstream native PC port by **shihabal3amri**.

The PS5 port was developed with **OpenAI Codex**, including implementation, debugging, build preparation, shader compiler optimization, installer development, and documentation.

**PrimetimeFluff** directed the project, supplied the hardware and game dumps, performed console testing, reported issues, and validated the release.

**jxzvyy** ([@jxzvyy](https://github.com/jxzvyy)) rebuilt the firmware 14.x helper programs, added the folder build script and fix notes, and published the patched release.

Credit belongs to the upstream PC port developers and the authors of the PS5 homebrew SDK, graphics stack, shader compiler, and other dependencies.

Game artwork, names, and trademarks belong to their respective owners.

The release package includes port source patches and compiler/SDK source archives. The repository's automatically generated source ZIP contains the repository documents.

### Licensing and distribution

The repository currently declares an MIT license, but a top-level license was absent in the inspected upstream checkout. Upstream distribution terms and the complete third-party dependency notice/source inventory remain unresolved.

The MIT declaration should not be interpreted as granting rights to upstream code or third-party components whose licensing has not been verified.

Applicable third-party notices and license obligations must be preserved and resolved before broader redistribution.

Commercial Tekken Tag Tournament 2 game data is not included. Users must supply their own legally obtained game files.
