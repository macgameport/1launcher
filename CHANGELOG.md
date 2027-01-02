# Changelog

One section per release, newest first. A release is a tag, `v<a>.<b>.<c>`, and a page on GitHub whose text is
its section here. What `main` holds and no release names yet is under "Unreleased". The installer's pasted line
installs from the `release` branch, which is moved to a version separately, so a version can exist here before
the pasted line installs it.

## Unreleased

## v0.7.1 (2027-01-01)

**After an update or an install that worked, 14unch3r opens again by itself.** Until now nothing opened at the
end, unless that run had just brought the signed 14unch3r: Terminal's finished window stood in front, and you
had to find 14unch3r again. Terminal's window can be closed or left where it is, behind 14unch3r. An update
that left a game as it was, or that did not finish, opens nothing, as before: its lines in Terminal ask
something of you. After an install from 14unch3r, Terminal's last line is now "Installed. You can close this
window." And an update of Cities: Skylines II no longer prints "Desktop: no shortcut made" on a Mac whose
Desktop it did not look at. 14unch3r comes to the front with the game you last started selected, and Return
starts the selected game, as it always has in that window (docs/plans/update-ends-in-window.md).

## v0.7.0 (2026-12-31)

**14unch3r is now installed in the Mac's Applications folder, as the copy Apple checked. After this update it
opens and asks about the older copy in your home folder: choose Move to Trash, so that one 14unch3r is left.**
Until now an install built 14unch3r on the Mac and put it in the Applications folder of your home folder, which
is not the one the Finder's sidebar opens. An install or an update now fetches the 14unch3r of this release's
page, checks its signature, and puts it in the Mac's Applications folder. If you choose Keep It, the older
window stays at its version and no longer updates, and you are asked again after the next update. If the older
14unch3r was in your Dock, put the new one there. With a Desktop that is kept in iCloud, the 14unch3r shortcut
is shared with your other Macs: on a second Mac it may open nothing, or the older copy, until that Mac is
updated too. On an account that is not an administrator's the new copy goes to the Applications folder of
your home folder. If the copy cannot be fetched, 14unch3r is built on the Mac as before. If you dragged
14unch3r into Applications yourself, nothing changes (docs/plans/launcher-in-applications.md).

**The line that installs 14unch3r alone no longer needs Apple's Command Line Tools.** It fetches the same
copy. A game's install still needs them, for the game's own app.

## v0.6.0 (2026-12-30)

**A third game: Surviving the Aftermath. After the update, 14unch3r shows it as a grey tile, and a click on the
tile installs it; you need the game on Steam.** It gets a Wine wrapper of its own, with Wine 11.0 and DXMT. Its saves
are kept inside that wrapper, not in your Documents folder, and Steam Cloud carries them. The installer changes one
byte in that wrapper's Wine so that the game's videos play, and the game's guide says how to switch that off:
https://github.com/macgameport/1launcher/blob/v0.6.0/surviving-the-aftermath/README.md
(docs/plans/surviving-the-aftermath-install.md, issue #36).

**Other accounts of the same Mac can no longer read or change your games' files. Nothing to do: the next update or
the next start closes them, and says so once.** The folder a game's Wine lives in (its wrapper, in Applications in
your home folder) used to be readable by every account of the Mac, and much of it writable. If something in it was
written by another account, the game does not start and the message says what to do
(docs/plans/wrapper-modes.md, issue #29).

**The install guides now lead with the download: 14unch3r.dmg, dragged into Applications, then a click on the
game.** The pasted line still works and does the same install.

## v0.5.0 (2026-12-17)

**14unch3r can now be downloaded ready-built, as a disk image signed by this project and checked by Apple: open it and
drag 14unch3r into Applications.** The image is `14unch3r.dmg` on this release's page
(https://github.com/macgameport/1launcher/releases/tag/v0.5.0). A copy installed that way updates itself: when 14unch3r
says a newer version is out, Update puts the new copy in its place and runs the installer again for each game set up. If
a 14unch3r built on this Mac is in your own Applications folder, the downloaded one asks once whether to move that to the
Trash, and points your Desktop shortcut at itself. The install guides still lead with the pasted line until the download
has been tried on more Macs, and a Mac that keeps the 14unch3r it built goes on as before (docs/plans/signed-app.md).

**When Steam cannot sign in by itself, sign in in Steam's own window.** If its saved sign-in has expired, Steam
opens its sign-in window while the game's app waits; sign in there with "Remember me" ticked. The app's messages
no longer tell you to open Steam inside the game's wrapper, which on a wrapper made by the installer shows
Wineskin's settings window instead. If Steam stops while it updates the game, start the game again and choose
Update first. Each install guide has a section, "Steam in the game's wrapper", with a Terminal line that opens
that Steam by hand (docs/plans/wrapper-opened-directly.md, option N;
issue #27).

**While a game update runs, the app now waits for as long as the update is moving, up to a day, and shows how much has been written.** It used to stop after 60 minutes, which a large update can pass, and its size stood at one number throughout. Keep a laptop plugged in with its lid open while it runs. If the app sees no progress for an hour it stops and says what to do: look at Steam's window for what holds the update up, wait until the game shows a Play button in Steam's library, quit Steam (Steam > Exit), and start the game again from its app. And when Steam has marked an update as needed before writing the new build's number, the question before the update names the installed build alone, where it used to say "-> 0". Seen on 2 real updates of Surviving Mars of under two minutes each, and on one paused in Steam until the app stopped waiting; not yet on an update of over an hour, nor on Cities: Skylines II (docs/plans/long-game-updates.md; issue #17).

## v0.4.0 (2026-12-01)

**One pasted line installs 14unch3r by itself, and its window then installs the games**
(docs/plans/launcher-first-install.md). The line ends in the word `launcher` where a game's line has the game's
number. It asks Apple for its Command Line Tools if this Mac has none, builds 14unch3r and opens it. The lines
for a single game work as before.

**14unch3r lists every game this project supports.** A game that is not set up on this Mac is a grey tile with
the game's initials. Click it and 14unch3r asks first; on a yes, Terminal opens and runs that game's installer,
fetched then from GitHub. It may ask you a question there, and it waits while you sign in to Steam and the game
downloads. An install that was stopped shows as "Install not finished", and a click carries on.

**One install runs at a time.** A second install, or an update, started while one runs stops and says so. A
game started while an install runs is asked about first: its Steam would take the installer's offline.

**The update rebuilds 14unch3r too**, and a Mac with 14unch3r and no game is offered updates like any other.
If 14unch3r cannot be built after an update (Apple's tools left behind by a macOS upgrade), it stays at its
version and goes on offering the update until it can be built.

**14unch3r needs macOS 14 or later**, as every game it lists does. It has been built on macOS 27 only.

**What a click on Install fetches.** The installer of the newest released version, with no list of changes shown
first; it may bring a newer 14unch3r with it. Where the daily check is switched off (the file `off`), a click
still fetches: `off` switches off the daily check, not what you click. A Mac where 14unch3r or a game was set up
from a checkout or from a named version installs nothing from the window, and says why.

**Cities: Skylines II: if the city is fuzzy since game version 1.6.4, set Upscaler to Disabled** (Options >
Graphics). The game can have AMD FSR 3 on without your choosing it.
The install guide's Play section says so too.

## v0.3.1 (2026-11-25)

**14unch3r says when a new version is out, and one click updates** (docs/plans/built-in-update.md). At the foot
of its window 14unch3r shows a line when a newer version of 1launcher is out. A click shows what changed, and
Update opens Terminal and runs the installer again for every game set up on this Mac. A game's app says so too,
in a notification, at the next two starts. Nothing is installed until you click Update. **On a Mac set up
before this version, paste each game's installer line once more:** nothing can reach it before that. With two
games, paste both lines: a game whose line was not pasted is named, and left as it is, at every update.

**What the check sends.** By itself at most once a day, when you open 14unch3r or start a game, this Mac asks
GitHub for one public file, the list of changes. GitHub sees this Mac's network address and the time, as for
any page. Nothing about you or your games is sent. To switch the check off:
`touch ~/Library/Application\ Support/1launcher/_update/off`; delete that file to switch it on again. A Mac
where a game was set up from a checkout or from a named version never asks, and is never offered an update.

**If you pasted the line with a variable in front** (`CS2_PATCH_DIR=...` or `L1_KEEP_WRAPPER_NAMES=1`): do not
use Update in 14unch3r. It runs the installer without them, which moves the folder or renames the wrappers.
Paste your line again instead.

**By hand,** on a Mac with no 14unch3r: paste the installer line with the word `update` where the game's ID
stands.

**A start no longer ends because a question from macOS was left open** (docs/plans/signin-restart.md). After a
wrapper is renamed macOS asks once more whether wine64 may use the microphone, and Steam gives up waiting for the
answer after about three minutes. The launcher now starts Steam again, at most twice, and says so, so an answer
within about nine minutes brings the game up from the same start. Left unanswered, the start ends after about
ten minutes with the message it had. Before, Surviving Mars's message came about six and a half minutes after
the start, three of them spent in a shutdown call that had itself become a Steam; that call is no longer sent when
no Steam is running.

**Two installer messages are fixed.** A version that does not exist was reported as "GitHub could not be
reached"; the installer now says that GitHub has no such version. And a finished install is no longer warned
that the disk is short of the space a new install needs.

**S734M's icon is Steam's again.** The Windows Steam program holds three icons, and setup took the largest image of
any of them, which was Steam with a microphone on it. It now takes the first, as Windows does. Run the installer
again to have the app rebuilt.

## v0.3.0 (2026-11-24)

**Setup renames the Wine wrappers in `~/Applications`** (docs/plans/wrapper-names.md). Spotlight offered them
beside the game's app, and a wrapper opened directly starts Steam outside the launcher and its lock. The new
names are ones nobody types:

- Cities: Skylines II: `CS2dxmt11.app` (on an older Mac `CS2.app`) becomes `wrapper-949230.app`;
- the Windows Steam, where the engine build made one: `CS2dxmt11-pk110.app` becomes `wrapper-0.app`;
- Surviving Mars: Relaunched: `SurvivingMars.app` becomes `wrapper-3215050.app`.

Every script now finds a wrapper by a mark setup writes into its `Info.plist`, never by its name, so a name is a
label and can be anything. It is a rename with nothing copied, and setup says what it renamed. It stops, before it
changes anything, while the game, a launch or an install is using the game's wrapper; it skips a rename it cannot
make safely, among them while Steam is open in the Windows Steam's wrapper, says why, and tries again at its next
run. `--check` says what a run would do. A new install makes its wrapper under the new name, marked. **At the first start
after the rename macOS may ask once more whether wine64 may use the microphone** (it keeps that answer by the
program's path, which changes with the wrapper's name). Answer it, either way. Answered within about a minute, Steam signed in with its saved login and the game started
(seen on both Macs). If the start ends with "Steam did not sign in by itself" (Cities: Skylines II: "Steam did not
auto-login"), start the game again once the question is answered: with the question left open, Steam itself gives up
after about three minutes (measured on both Macs), and the start ends with that message some minutes later; the
next start, after the answer, ran. The launcher says after 45 seconds what may be holding the sign-in up, and
waits up to ten minutes for a Steam that is still running, where it used to give up after two.

**What the rename does not do:** it takes the wrappers out of what Spotlight offers for a game's name; it does not
put the game's app first, and files and web pages may still come before it. Typing `14` offered 14unch3r first on
the one Mac where it was tried, a Mac that had opened 14unch3r often.

**What stops working until you point it at the new name:** anything of yours that names an old path: a Dock item
made from a wrapper, an alias, a saved command, a Porting Kit entry. The game's app, 14unch3r and S734M.app find a
wrapper whatever its name, after a rename by hand too.

**To keep the old names**, put `L1_KEEP_WRAPPER_NAMES=1` in front of setup, the installer or the pasted line, for
that run. A wrapper named in `CS2_WRAPPER` or `SM_WRAPPER` keeps its name too.

**Going back to an earlier version on a renamed Mac:** Cities: Skylines II still starts, but that version's setup
finds no wrapper; Surviving Mars does not start until its wrapper is renamed back. To rename one back, quit the
game and Steam, `mv` it to its old name, and run setup once: from then on setup leaves it under that name. Both
`INSTALL.md` files say how, in "The Wine wrappers' names" and "The wrapper's name".

## v0.2.0 (2026-11-17)

**Setup moves a Cities: Skylines II install out of the home folder.** Until now everything was in one
folder, `~/cs2-patch`. From this version:

- what the game runs (the launcher, `repatch.sh`, the patch scripts) is in the runtime folder,
  `~/Library/Application Support/1launcher/cities-skylines-2`;
- everything else that was in the old folder (your own notes, test output, source trees), if there is
  anything else, is in the workspace, `~/Library/Developer/1launcher/cities-skylines-2`.

On a Mac that has an install in `~/cs2-patch`, the next run of setup moves it: a rename, with nothing
copied or deleted. It says what it moved, and rebuilds the game's app to start the launcher in its new place.
Setup stops, and moves nothing, while the game or another install is running; if the move cannot be made
safely for another reason, it skips the move, says why, and goes on in `~/cs2-patch` until its next run.
`bash scripts/setup.sh --check` says what a run would do. A new install goes straight to the runtime folder.

**What stops working until you point it at the runtime folder:** anything of yours that names `~/cs2-patch`:
a `.command` launcher copied out of the repository earlier, a shell alias or saved command, a second app made
with `make-shortcut.sh --name`.

**To decline the move**, name the old folder on every run of setup. In a clone:

```bash
CS2_PATCH_DIR=~/cs2-patch bash scripts/setup.sh
```

With the installer's pasted line, the same words and a space in front of it:

```bash
CS2_PATCH_DIR=~/cs2-patch /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 949230
```

**The way back** for a folder that has already moved is in the install guide, under
[If your install was made before the folders moved](https://github.com/macgameport/1launcher/blob/v0.2.0/cities-skylines-2/INSTALL.md):
the moves given there, then the line that declines, on every run. That keeps later fixes coming. `v0.1.0`
after the same moves is for someone who wants the old code as well, and it costs every later fix. The setup
of `v0.1.0`, run on a Mac whose folder has moved, builds a new `~/cs2-patch` beside the new folders.

The pasted line installs from the `release` branch, which is moved to this version separately: until it is,
the pasted line still installs into `~/cs2-patch`.

## v0.1.0 (2026-11-16)

The first tagged release. The repository holds macOS ports of two Windows games, each in its own folder, for
Apple Silicon Macs with Rosetta 2:

- **Cities: Skylines II**, on Wine 11 with DXMT. Setup applies ten patches to the game's files (game build
  26404411, 1.6.4f1). [Install guide](https://github.com/macgameport/1launcher/blob/v0.1.0/cities-skylines-2/INSTALL.md)
- **Surviving Mars: Relaunched**, on Wine 10 with Apple's D3DMetal 3.0. [Install guide](https://github.com/macgameport/1launcher/blob/v0.1.0/surviving-mars-relaunched/INSTALL.md)

Both are installed by one line pasted into Terminal, and both are listed in **14unch3r**, a small window that
starts the game you click. [README](https://github.com/macgameport/1launcher/blob/v0.1.0/README.md)

This is the last version whose setup keeps a Cities: Skylines II install in `~/cs2-patch`. A later version
moves that folder into `~/Library`: the files the game runs to `~/Library/Application Support/1launcher/`.
`v0.2.0` will be the release that names that change, says what it moves and how to decline it.

To stay on this version:

- in a clone of this repository: `git checkout v0.1.0`
- with the installer: the pasted line with `v0.1.0` after the game's Steam app ID, for Cities: Skylines II

```bash
/bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 949230 v0.1.0
```
