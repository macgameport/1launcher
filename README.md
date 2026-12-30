<p align="center"><img src="docs/images/14unch3r.svg" width="128" height="128" alt="14unch3r: a 1 and a mirrored 4 that form an upward arrow in a circle"></p>

# Mac game ports — Windows games on Apple Silicon, one folder per game

Field notes, patches and launchers for running Windows games on Apple Silicon Macs under Wine. Each
game has its own folder, with its own README, install guide and findings.

**You need your own copy of each game on Steam.** Nothing here contains game files. The scripts work
on the copy that Steam installs on your Mac, and each game still starts through your own signed-in
Steam, which checks that you own it.

This is an independent community project. It is not affiliated with, endorsed by or supported by
Paradox Interactive, Colossal Order, Valve, Apple or CodeWeavers, and their names and trademarks
belong to them. If something here breaks, ask in [Discussions](https://github.com/macgameport/1launcher/discussions)
or [open an issue](https://github.com/macgameport/1launcher/issues) in this repository rather than contacting a
publisher's support team: they cannot help with it. See also the [security policy](SECURITY.md) and the
[code of conduct](CODE_OF_CONDUCT.md).

| Game | Folder | Stack | Status |
|---|---|---|---|
| **Cities: Skylines II** | [`cities-skylines-2/`](cities-skylines-2/README.md) | Wine 11 + DXMT, free, no CrossOver | Playable; details in its README |
| **Surviving Mars: Relaunched** | [`surviving-mars-relaunched/`](surviving-mars-relaunched/README.md) | Wine 10 + Apple's D3DMetal 3.0, free, no CrossOver: its [installer](surviving-mars-relaunched/INSTALL.md) fetches each piece from its publisher | Plays on its maintainer's Macs; integration glue, not a product |
| **Surviving the Aftermath** | [`surviving-the-aftermath/`](surviving-the-aftermath/README.md) | Wine 11 + DXMT, free, no CrossOver | Plays on its maintainer's Macs, from v0.6.0; integration glue, not a product |

Everything that used to sit at the top level of this repository is now in `cities-skylines-2/`. What
changed in each release is in the [changelog](CHANGELOG.md).

## Quick start: download 14unch3r

On an Apple Silicon Mac, with your own copy of a game on Steam:

1. Download **[14unch3r.dmg](https://github.com/macgameport/1launcher/releases/latest/download/14unch3r.dmg)**
   (about 1.5 MB) and open it.
2. Drag **14unch3r** onto the **Applications** folder beside it, then eject the disk image.
3. Open 14unch3r from Applications. macOS asks once whether to open an app downloaded from the Internet: click
   **Open**.
4. Click the game you want. 14unch3r asks first, then opens Terminal, which installs the game: it waits while
   you sign in to Steam and the game downloads, and asks for anything it needs on the way (Rosetta 2, and
   Apple's Command Line Tools in a box from Apple). When it is done, the game's tile starts the game.

14unch3r is signed by this project and checked by Apple. The game installers it runs are fetched from this
repository, as with the pasted line below, and are not.
Each game's [install guide](cities-skylines-2/INSTALL.md) has the details, and the line to paste instead if you prefer
Terminal.

## Cities: Skylines II — with one pasted line

Or, without the download: paste one line into Terminal:

```bash
/bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 949230
```

The installer makes the Wine wrapper, puts Steam for Windows in it, waits while you sign in and the game
downloads (about 100 GB), applies the patches, and builds a double-clickable app with the game's own icon,
and **14unch3r**, one small window that lists every game set up on your Mac and starts the one you click.
Each game's own app stays in Applications, and setup offers a 14unch3r shortcut on the Desktop. From v0.3.1,
14unch3r says at the foot of its window when a new version of 1launcher is out, and one click runs the
installer again for every game set up on the Mac (the install guide says what the daily check sends and how to
switch it off). In Spotlight,
try typing `14` for 14unch3r (it came first on the one Mac tried). A game's name may bring files and web pages
before its app. **[The install guide](cities-skylines-2/INSTALL.md) walks through it step by step**, says
what is downloaded from whom, and has the same steps by hand. The stack, the numbers and the story are in
the game's [README](cities-skylines-2/README.md).

With git, and a wrapper you made yourself:

```bash
git clone https://github.com/macgameport/1launcher.git
cd 1launcher/cities-skylines-2
bash scripts/setup.sh
```

Cloned this before the folders moved? `git pull`, then run setup the way you always have:
`bash scripts/setup.sh` from the top of the clone still works.

## Compatibility

Apple Silicon Macs only. All three games run Intel (x86-64) Wine under Rosetta 2, so Rosetta must be installed.

| | Cities: Skylines II | Surviving Mars: Relaunched | Surviving the Aftermath |
|---|---|---|---|
| **Tested** | macOS 26 on an M3 Max and macOS 27.0.1 on an M5 Max: played and benchmarked. macOS 27.2 on an M3 Max: boots to the main menu. One user report from an M4 Pro on macOS 27.0 | macOS 27.2, on an M3 Max and an M5 Max. One user report from a Mac mini M4 on macOS 27.2.1: installed by the pasted line and played (on 26.7.3 the installer had stopped at its tools step) | macOS 27 on an M5 Max: installed from nothing, and played. macOS 27.2 on an M3 Max: installed, and a save from the other Mac loaded |
| **Untested** | macOS 14 and 15. DXMT's own minimum is macOS 14, but the DXMT library inside the Porting Kit engine that the install guide uses is built for macOS 26, and macOS does not load a library built for a newer release. Treat macOS 26 as the floor until someone reports otherwise | macOS 14 to 26. Apple's D3DMetal 3.0 is built for macOS 14.0, and the wrapper and Wine the installer fetches for 10.15 (read from the files, 2026-11-13), but nobody has run this there | macOS 14 to 26. Its Wine and DXMT are the ones Cities: Skylines II's installer uses, so the same holds: treat macOS 26 as the floor until someone reports otherwise |
| **Not supported** | Intel Macs; macOS 13 and earlier; macOS 28 and later | Intel Macs; macOS before 14; macOS 28 and later | Intel Macs; macOS 13 and earlier; macOS 28 and later |

Two things to know about macOS 27:

- **It is the last release this can run on as built.** Apple has said macOS 27 is the final release
  with general Rosetta support ([Apple's notice of 1 September 2026](https://developer.apple.com/news/?id=w5ngl9k2)).
  Do not move a Mac you play on to macOS 28. The plan for a route without Rosetta is
  [issue #16](https://github.com/macgameport/1launcher/issues/16).
- **A macOS update can remove Rosetta.** The upgrade to 27.0.1 and the update to 27.2 both did on the
  test Macs. If a launcher says Rosetta is missing, run
  `softwareupdate --install-rosetta --agree-to-license` in Terminal and start the game again.

Where the component minimums come from: [DXMT](https://github.com/3Shain/dxmt/wiki/Device-System-Runtime-Specifications)
and [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), read 2026-11-09; the build targets were read
from the installed libraries with `otool -l` the same day.

## Roadmap

What is planned, in the order it is likely to come. None of it is promised, and nothing here has a date unless it
says so.

- **Graphics settings for Cities: Skylines II on a MacBook.** The Mac Studio's are measured
  ([what was found](cities-skylines-2/docs/perf-pass-results.md)); the laptop's are next.
- **The launcher first.** One pasted line installs 14unch3r, and its window installs each game. Games that are not
  set up yet are shown as grey tiles with their initials, and a click asks before it installs. The lines for single games keep working. Plan:
  [`docs/plans/launcher-first-install.md`](docs/plans/launcher-first-install.md). Released in v0.4.0, and since v0.5.0 the
  download above does the same with no line to paste.
- **A shorter wait for Apple's Command Line Tools** during an install: asked for at the start, so that the wait
  can overlap the downloads.
- **Surviving the Aftermath**, the third game: released in v0.6.0. On Wine 11 with DXMT it plays, saves and
  loads, and its videos play with a one-byte change to Wine
  ([its guide](surviving-the-aftermath/README.md), [what was found](docs/plans/surviving-the-aftermath.md)).
- **Workers & Resources: Soviet Republic**, as a game after it.
- **An install that runs inside the 14unch3r window** in place of a Terminal window, after the launcher-first
  install has run on players' Macs.
- **14unch3r for every account of a Mac.** The downloaded 14unch3r, dragged into Applications, already opens in every
  account, and each account keeps its own games. Left: how an account other than the one that dragged it in updates
  it, and the guides' words for it. Plan:
  [`docs/plans/launcher-all-accounts.md`](docs/plans/launcher-all-accounts.md), checked; nothing built.

## Layout

| Path | What |
|---|---|
| [`cities-skylines-2/`](cities-skylines-2/) | everything for Cities: Skylines II |
| [`surviving-mars-relaunched/`](surviving-mars-relaunched/) | everything for Surviving Mars: Relaunched |
| [`surviving-the-aftermath/`](surviving-the-aftermath/) | everything for Surviving the Aftermath |
| `common/` | what every game shares: 14unch3r, the window that lists the games, its builder and its table of games; checks and tests |
| `docs/plans/` | plans for the repository as a whole |
| `scripts/` | compatibility only: old paths that existing clones and outside links still use |

## Licence

MIT, see [LICENSE](LICENSE). This licence covers the scripts, notes and documentation in this repository ONLY. One exception inside the tree: the seven `.patch` files against Wine in `cities-skylines-2/scripts/` are offered under LGPL-2.1-or-later, the licence of the Wine files they modify. Two of those are other people's work, kept with their authorship: `wineandaqua-dxmt.patch` (Paweł Kołodziejski) and `wine-6cfa941-win32u-visible-rect.patch` (a Wine commit). The four patches against DXMT follow DXMT's MIT licence. `cities-skylines-2/patches/_vendor/` holds two MIT-licensed Python libraries, dnfile and pefile, unmodified and with their own licence files. It does not, and cannot, grant any rights in Cities: Skylines II, Surviving Mars: Relaunched, their binaries, Coherent Gameface, the Paradox SDK, Wine, DXMT, D3DMetal, CrossOver or any other third-party software referenced here. Nothing from Apple or CodeWeavers is in this repository, and a Wine engine built with their D3DMetal may not be redistributed. Those remain the property of their respective owners under their own terms.
