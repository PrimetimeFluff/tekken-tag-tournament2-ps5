# Firmware 14.x fix for the helper programs

This fork fixes upstream issue #5. On firmware 14.00 and newer, the official
`01.000.059` app stops at about 5% during `EXTRACTING GAME DATA` with:

```text
Installer heartbeat stopped. Output retained; relaunch to recheck.
```

Everything here uses the app folder method. It does not use a PKG file and it
does not include game data.

## Cause

The app sends two helper programs to the payload loader on port 9021:

- `payloads/tekken-installer.elf`: checks the ISO and TU3, extracts the game
  data, and writes the status and heartbeat.
- `payloads/tekken-cache-writer.elf`: saves the shader cache.

The official helpers were built with an older PS5 payload SDK. At startup,
each helper reads the firmware version and looks up kernel memory addresses
for it. The old SDK only knows firmware up to 13.60 (`0x13600000`). On
firmware 14.00 and newer, the lookup has no case, so the helper exits before
its first heartbeat. The app sees a dead helper and stops with the heartbeat
message. Upstream issue #5 found the same cause in the official 14.23 log.

## Fix

The two helper programs are rebuilt from the same RC1 source with the newer
payload SDK startup code. All other files are the official release files,
byte for byte.

- Payload SDK: release v0.50, plus `crt/` from `ps5-payload-dev/sdk` commit
  `dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0` ("Added 14.42 Support",
  17 December 2026). Firmware 14.00 to 14.42 use the same kernel layout.
- Source: `RC1-reviewable-source.zip` from the upstream RC1 release. The
  snapshot is upstream commit `007c523fae876079d74bd9265fb04009e17c6514`
  plus the RC1 port changes.
- `tekken-cache-writer.elf`: built from
  `source/port/src/setup/ps5_shader_worker.cpp`.
- `tekken-installer.elf`: built from `ps5_install_worker.cpp` plus the
  importer sources (`xdvdfs.cpp`, `stfs.cpp`, `game_data.cpp`,
  `mobile_install.cpp`, `ps5_import_compat.cpp`), `XenonRecomp` commit
  `ddd128bcca99fe8bfbb99bea583c972351fa6ace` (`xex_patcher.cpp`), `lzxd.c`
  and `aes.c`.
- Compiler: `prospero-clang++ -std=c++20 -O2`, SDK v0.50, stock payload CRT
  and libc++. The new helpers link the same system libraries as the official
  ones: `libkernel_web`, `libSceLibcInternal`, `libSceNet`.

The rebuilt files contain the firmware values `0x14000000` (14.00),
`0x14230000` (14.23), `0x14300000` (14.30), `0x14400000` (14.40) and
`0x14420000` (14.42). The official helpers stop at `0x13600000` (13.60).

## Checksums

Fixed helper programs:

| File | Bytes | SHA-256 |
|---|---:|---|
| `PPSA99536/payloads/tekken-installer.elf` | 975144 | `386cc093a3f519acdad0cf10c5f78e748455b2c26d7cce6ec7fa45e75764a40d` |
| `PPSA99536/payloads/tekken-cache-writer.elf` | 532360 | `c99c070190f1e8754e4bcc58105b50720efb50ed427b151d5e6b3bbd434d7302` |

Official helper programs, replaced by this fix:

| File | Bytes | SHA-256 |
|---|---:|---|
| `PPSA99536/payloads/tekken-installer.elf` | 957496 | `754959bddff4cb487d3b7b6f76b34a69282be6028e85ca518acf397eb24d505e` |
| `PPSA99536/payloads/tekken-cache-writer.elf` | 515304 | `5fdb67b727d9c392018ab14b01a9ba0182544f38594eee0682a6156cf7618dd7` |

Files that are the same as the official `01.000.059` release:

| File | Bytes | SHA-256 |
|---|---:|---|
| `PPSA99536/eboot.bin` | 236697188 | `495d7ddf12395828cb4751daff5e2baf8bff8582f68bdd265d118a5b9e5a7c69` |
| `PPSA99536/sce_module/libc.prx` | 1284674 | `e6ff45d16adf687855cc3b33b0c8a4132b6504360b221e0a34c7e99fb3ba0036` |
| `PPSA99536/sce_sys/param.json` | 859 | `bbf5d254de1aad1376aca753e6887dd7a2a4146a702c8179714bba5a2157ae99` |
| `PPSA99536/sce_sys/icon0.png` | 304883 | `68b1f2698af4c2e82e91400b1d41a16465d464cf4305c8506b7f8ee41a33cd29` |

Official release ZIP `PPSA99536.zip` (tag `01.000.059`):

```text
95962deb9a6833747d0fb5dd7b5faeab89de21405e1a663cf11f3943ed4cffd8
```

Ready patched ZIP `PPSA99536-14.42.zip` (fork release `01.000.059-14.42`):

```text
ddb477c0785d4d4e58b0749f5ed0dede65d717d2b0ce4efebb0986473917ba5b
```

`param.json` still reports `titleId` `PPSA99536` and `contentVersion`
`01.000.058`. The GitHub tag is `01.000.059`, the same as the official
release.

## Download and install

Use the folder method only. Do not use a PKG file.

Option A: download `PPSA99536-14.42.zip` from the fork release
`01.000.059-14.42`, check its SHA-256, and extract it.

Option B: run the helper script from this fork:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\get-ps5-app.ps1
```

The script downloads the official `PPSA99536.zip`, checks its SHA-256,
replaces the two helper programs with the fixed ones from `payloads/`, and
checks every hash again.

Then:

1. Close any running Tekken Tag Tournament 2 application.
2. Copy the `PPSA99536` folder to `/data/homebrew/PPSA99536` on the PS5
   (FTP port 2121, no password, or the ShadowMountPlus page on port 10101).
3. Keep your own game files at `/data/ttt2/tekken.iso` and
   `/data/ttt2/TU_174Q22P_0000008000000.00000000000O2`.
4. Wait for ShadowMountPlus to rescan, or press Rescan in its web page.
5. Start Tekken Tag Tournament 2. Keep the app open during extraction and
   shader preparation.

## Test status

- Tested on a PS5 with firmware 14.42 (25-26 December 2026), folder method:
  the helper hashes on the console match the values above, the app log
  (`runtime-maxspeed.log`) shows `bytes=975144` and `100/100 Extraction
  complete; validating game data`, shader preparation finished (`6371/6371`,
  0 failed), and the game started. The app log also shows multiple game runs
  with this folder.
- Not tested on firmware 14.00 to 14.23 or 14.40. These versions use the same
  kernel layout and the same rebuilt startup code.
- Not tested on firmware 13.60 and older. This fix is for firmware 14.00 to
  14.42 only.
- The native app and game code are not changed.

## Open upstream issues not fixed here

- #1 `cannot open runtime-maxspeed.log`: setup issue. Check that `/data/ttt2`
  exists, is writable, and has free space. Not rechecked with the fixed
  folder.
- #2 no controller rumble: needs input code changes and a PS5 test.
- #3 English only: the ISO contains other languages, but the port has no
  language option. Needs code changes.
- #4 videos are slow: known issue in the RC1 graphics code. The newer
  upstream PC port v0.2.0 has related performance fixes that are not in this
  build.
- Long play drops to low frame rate in some fights: port performance bug
  seen in the runtime log. Not a helper problem.

## Source and license

This fork and its firmware 14.x fix are maintained by **jxzvyy**
([@jxzvyy](https://github.com/jxzvyy)).

The port and its documentation come from PrimetimeFluff and the upstream PC
port authors. The helper programs link the PS5 payload SDK CRT, which is
GPL-3.0-or-later; its source is the public SDK repository at the commit
above. Game data is not included.
