# Install guide: Surviving Mars: Relaunched

Getting **Surviving Mars: Relaunched** running on an Apple Silicon Mac, free: no CrossOver, and no other
game of this project needed first.

> **Status (2026-11-25).** The installer is new. On 2026-11-13 it made a wrapper from nothing on one Mac,
> from its own downloads, and the game ran in it; in that run the game's files were copied in from another
> wrapper on the same Mac instead of downloaded, and the last step, the game's app, was run on its own.
> Since then it has been run whole on two Macs that already had the game (2026-11-16 and 2026-11-17), and
> the game was started from the app or from 14unch3r and played. It has not yet been run from the first
> step to the last on a Mac that holds nothing of this project by the project itself.
> **One player has (reported 2026-11-26, a Mac mini M4):** the pasted line installed the game and it ran, on macOS
> 27.2.1. On macOS 26.7.3 the same Mac had stopped at step 2 with "Apple's Command Line Tools are installed, but
> their nm does not run", and reinstalling the tools did not get past it; after the upgrade to 27.2.1 it went
> through. Whether the cause was 26.7.3 or the state of the tools on that Mac is not known. If you meet that line:
> update the Command Line Tools in Software Update, or update macOS, then paste the line again.

## The quick way

One line in Terminal does the whole install. It makes the Wine wrapper, puts Apple's D3DMetal 3.0 into
its Wine, puts Steam for Windows in it, waits while you sign in and the game downloads, then builds the
game's app.

**You need:** an Apple Silicon Mac on macOS 14 or later (it has been run on macOS 27 only), a Steam
account that owns Surviving Mars: Relaunched, and about 20 GB of free disk space (the game is about
11 GB).

### With the download

1. Download **[14unch3r.dmg](https://github.com/macgameport/1launcher/releases/latest/download/14unch3r.dmg)**
   and open it. Drag **14unch3r** onto the **Applications** folder beside it, then eject the disk image.
2. Open 14unch3r from Applications. macOS asks once whether to open an app downloaded from the Internet:
   click **Open**.
3. Click **Surviving Mars: Relaunched**, then **Install** at the question. Terminal opens and runs the same installer as the line
   below: from here, follow step 2.

### Or with one pasted line

1. Open **Terminal** (in Applications → Utilities), paste this line and press Return:

   ```bash
   /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 3215050
   ```

   The number at its end is the game's Steam app ID: it tells the installer which game is meant.

   macOS 26.4 and later can stop a pasted command with "Possible malware, paste blocked"; it is reported
   to let you paste it anyway. What the line runs is the script at that address, which you can read in a
   browser first.
2. The window works through seven steps and says what each one is doing. It can ask for three things on
   the way: to install Rosetta 2 (type `y`); in a box from Apple, to install Apple's Command Line Tools
   (press Install, then Agree); and, once, whether to fetch Apple's D3DMetal (type `y`; see
   [Apple's licence](#apples-licence-for-d3dmetal) below). Leave the window open; the Mac is kept awake
   while it runs. macOS 27 may show "App Update Required ... will not open in macOS 28", during the
   install or when the game starts. That is expected and nothing needs updating: macOS 28 will not run
   these games, so do not upgrade to it ([Compatibility](../README.md#compatibility)).
3. When Steam's sign-in window appears, sign in with the account that owns the game, with "Remember me"
   ticked. Steam may ask for a code from your email or the Steam app. Before the sign-in window, a
   small window that says "Updating Steam..." shows Steam downloading its own update (about 330 MB):
   leave it, and do not press its Cancel. A small box headed "Steam - Fatal Error" can also appear once
   or twice and close again: nothing in it needs a click. If the installer stops there and says Steam
   could not download its own update, do what it says and paste the line again.

   ![Steam's sign-in window](../cities-skylines-2/docs/images/steam-signin.png)
4. In Steam, click **Library**, then **Surviving Mars: Relaunched**, then **Install**. The download is
   about 10 GB. When it finishes Steam shows a green Play button: do not press it. The installer's
   window sees the download finish and goes on by itself.

   ![Steam's Install button](../cities-skylines-2/docs/images/steam-install-button.png)

   (The pictures are from the Cities: Skylines II install; the windows are the same.)
5. The installer closes Steam and builds the app. It ends with `Done.`, and from v0.7.1 it then opens
   14unch3r: Terminal's window can be closed.
6. Play: **Surviving Mars Relaunched** in Applications, or **14unch3r**, the window that lists every game
   set up on this Mac.

Good to know:

- **One Steam at a time.** If Steam for Windows is open in another wrapper on this Mac (another game of
  this project, or its Steam app), the installer stops before it starts its own and says which one: quit
  it, then open the installer again. Two Steams on one account push each other out, and the one pushed out
  skips its cloud upload. The installer can check this Mac only: it cannot see a Steam on another Mac, or
  the Steam of macOS. Close those yourself. The same holds every time you play. If the game is still
  running on your other Mac, Steam here is signed out a few seconds after the game starts: its sign-in
  window comes up, and the game shows your Paradox account as not linked and cannot link it (mods already
  downloaded still load). The next start may then report [a Steam Cloud conflict](#a-steam-cloud-conflict).
- **On a VPN?** Steam's own first update (about 330 MB) is sometimes cut on a VPN's route. The installer
  says so if it happens: pause the VPN or change its server, open the installer again, and switch the
  VPN back on once Steam's sign-in window is up.
- **Stopped part way?** Paste the line again. It carries on from the step it stopped at. Closing the
  window or pressing Control-C stops the installer only: Steam stays open. Pasting the line again on a
  finished install is also how to update.
- **Updates (from v0.3.1).** When a new version of 1launcher is out, 14unch3r says so at the foot of its
  window, and the game's app says so in a notification. Click the line, read what changed, and click Update:
  Terminal opens and runs the installer again for every game set up on this Mac. From v0.7.1, 14unch3r opens
  again by itself when the update has worked, and Terminal's window can be closed. Nothing is installed until
  you click Update. Pasting the installer line again does the same. On a Mac with no 14unch3r, paste the line
  with the word `update` where the game's ID stands. A 14unch3r downloaded from the release page updates itself
  the same way, in the account that put it in Applications: Update fetches the new 14unch3r from this project's
  release page on GitHub, checks its signature, and puts it in place of the old one before it runs the
  installers. Another account of the Mac is sent to the release page instead (the next point).
- **A 14unch3r that was built on this Mac (from v0.7.0).** Until v0.7.0 an install that found no 14unch3r
  from the release page built one on the Mac and put it in the Applications folder of your home folder.
  From v0.7.0 an install or an update fetches
  the 14unch3r of the release page instead, the copy this project signed and Apple checked, puts it in the
  Mac's Applications folder and opens it. It asks whether the older copy may go to the Trash: choose Move to
  Trash, so that one 14unch3r is left. An older copy that is kept stays at its version and no longer
  updates. If the older one was in your Dock, put the new one there. On an account that is not an
  administrator's the new copy goes to the Applications folder of your home folder, since that account may
  not change the Mac's own. If the copy cannot be fetched, the installer builds one on the Mac as before.
- **More than one account on this Mac.** A 14unch3r in Applications is one copy for every account of the
  Mac. Each account opens the same app and installs its own games, with its own Steam sign-in and saves. To
  keep 14unch3r to one account, drag it into the Applications folder in your home folder instead, and do
  that before the first install: from v0.7.0 an install that finds no 14unch3r from the release page puts
  one in the Mac's Applications folder, for every account. Only the
  account that put the copy in Applications updates it from the window. Any other account is sent to the
  release page: download the new 14unch3r.dmg, quit 14unch3r in every account, and drag the new one over the
  old one in Applications. Finder asks for a password before it replaces it. The copy then belongs to the
  account that dragged it, so from then on that account is the one that updates it from the window. This was
  tried between two administrator accounts; a standard account has not been tried.
- **What the check sends.** By itself at most once a day, when you open 14unch3r or start a game, this Mac
  asks GitHub for one public file, the list of changes. GitHub sees this Mac's network address and the time,
  as for any page. Nothing about you or your games is sent. An update also downloads the new 14unch3r from
  GitHub, if yours was downloaded.
- **To switch the check off:** `touch ~/Library/Application\ Support/1launcher/_update/off`. Delete that
  file to switch it on again. With it off, update by pasting the installer line.
- **If you pasted the line with a variable in front** (`CS2_PATCH_DIR=...` or `L1_KEEP_WRAPPER_NAMES=1`): do
  not use Update in 14unch3r. It runs the installer without them, which moves the folder or renames the
  wrappers. Paste your line again instead.
- **If you use mods from Paradox Mods.** A new install starts with them switched off, and through Steam
  Cloud they are then switched off on your other install too. At its first start the game asks again for
  its two agreements and for your Paradox account, and warns that the mods could not be loaded. Log in,
  then open Mod Manager from the main menu before you load or continue a save, here and then on your
  other Mac. A save loaded before that runs without its mods and is saved without them. The launcher
  keeps one copy of your saves as they were on this Mac before that first start, in
  `backup/first-start-<date>` under the folder named in [Where things are](#where-things-are). Nothing
  puts it back by itself: putting a save back is done by hand, with the game and this wrapper's Steam
  closed.
- **To look before it touches anything**, give it `--check`. With the pasted form the words after the
  closing quote are a name and then the arguments:
  `... install.sh)" 1launcher-install 3215050 release --check`
- **Asking for help?** Terminal's output can show your Mac's user name inside file paths. Look for it
  before pasting the output anywhere public.
- **Have a clone?** `bash surviving-mars-relaunched/scripts/install.sh` is the same installer, from your
  checkout. After `git pull`, run `bash surviving-mars-relaunched/scripts/setup.sh` again: the game's
  app runs a copy of the launcher, and setup renews it.

## What it downloads, and from whom

Nothing is re-hosted by this project: each file comes from its publisher to your Mac, and is held to a
fixed size and SHA-256 before anything is taken from it.

| What | Published by | File | Size |
|---|---|---|---|
| The wrapper, an empty app that Wine and the game live in | [Porting Kit](https://www.portingkit.com/), on GitHub | `Wineskin.app.tar.7z` | 53 MB |
| Wine 10, with Apple's D3DMetal 2.1 inside it | Porting Kit, on GitHub | `WS12WineSikarugir10.0_2_D3DMetal-v2.1.tar.7z` | 184 MB |
| Apple's D3DMetal 3.0, inside a build of Apple's Game Porting Toolkit | [Gcenx](https://github.com/Gcenx/game-porting-toolkit/releases/tag/Game-Porting-Toolkit-3.0-3), on GitHub | `game-porting-toolkit-3.0-3.tar.xz` | 239 MB |
| Steam for Windows | Valve | `SteamSetup.exe` | 2 MB |
| Rosetta 2 and the Command Line Tools, if missing | Apple | | |
| The game | Steam, to your own account | | about 10 GB |

From Gcenx's archive only six pieces are taken out, and nothing in it is run: the D3DMetal framework, one
library, and four DLLs. The framework and the library must carry Apple's own signature; the four DLLs,
which are not signed, must have the SHA-256 they had when this was tested. The game needs version 3.0:
on 2.1 a landscaping project turns the whole map black. Wine and Valve's installer run as they come:
macOS does not check programs fetched this way.

## Apple's licence for D3DMetal

D3DMetal is Apple's, a part of its Game Porting Toolkit. The installer asks before it fetches anything
that holds it, and stops if the answer is not `y`. Apple's licence for the toolkit (a text of 2023) is
linked from [Gcenx's release page](https://github.com/Gcenx/game-porting-toolkit/releases/tag/Game-Porting-Toolkit-3.0-3);
that address is Gcenx's, not Apple's. In plain words, and no more than the text says:

- It allows using the toolkit for developing, testing or evaluating games on a Mac. It does not name
  playing.
- It may be passed on only non-commercially.
- It ends on any breach, and you answer to Apple for your own use of it. By using the toolkit you agree
  to the licence; if you do not agree, do not fetch it.

This project passes on nothing of Apple's: no file of Apple's is in this repository or on its pages.

## Where things are

| What | Where |
|---|---|
| The wrapper: Wine, Steam, the game, your saves and mods | `~/Applications/wrapper-3215050.app` (`SurvivingMars.app` until v0.3.0; below) |
| The app you start the game with | `~/Applications/Surviving Mars Relaunched.app` |
| The window that lists every game | `/Applications/14unch3r.app`, or the Applications folder in your home folder on an account that is not an administrator's. A copy that a version before v0.7.0 built on this Mac is `~/Applications/14unch3r.app` |
| The launcher the app runs, and its click helper | `~/Library/Application Support/1launcher/surviving-mars-relaunched/` (`launch-relaunched.sh`, `tools/`) |
| Logs of each start, and copies of saves the tools made | the same folder, `runs/` and `backup/` |
| The app's log | `~/Library/Logs/sm-relaunched-launcher.log` |

Saves travel by Steam Cloud: the launcher waits for Steam to pull them before the game starts and to
upload them after it exits.

## The wrapper's name

Until v0.3.0 the game's wrapper was `~/Applications/SurvivingMars.app`. Spotlight offered it beside the game's
app, and a wrapper opened directly starts Steam outside the launcher. Setup now names it
`~/Applications/wrapper-3215050.app`, a name nobody types, and finds it by a mark it writes into the wrapper's
`Info.plist`, whatever its name.

A quick way to a game from Spotlight may be to type `14`: on the one Mac where it was tried, which had opened
14unch3r often, that offered 14unch3r first. Typing the game's name no longer offers the wrapper, but Spotlight
may still list files and web pages before the game's app; that order is Spotlight's own.

**What setup does.** At its next run (the installer opened again, or setup in a checkout) it writes the mark and
renames the wrapper: nothing is copied. It says what it renamed. It stops, and changes nothing, while the game or
another launch or install is using the wrapper; when the rename cannot be made safely for another reason, it skips
it, says why, and tries again at its next run. At the first start after the rename macOS may ask once more whether wine64 may use the microphone. Answer it, either
way. From v0.3.1 an answer within about nine minutes still brings the game up: Steam itself gives up after about
three, and the launcher starts it again and says so. If the start ends with "Steam did not sign in by itself" all
the same, answer the question and start the game again.

**What stops working until you point it at the new name:** anything of yours that names the old path: a Dock
item made from the wrapper, an alias, a saved command. The game's app and 14unch3r find the wrapper whatever its
name.

**To keep the old name** on a Mac not renamed yet, put `L1_KEEP_WRAPPER_NAMES=1` and a space in front of the line
you run, for that run:

```bash
L1_KEEP_WRAPPER_NAMES=1 /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 3215050
```

**To put the old name back**, quit the game and Steam, rename the wrapper, then run setup once (open the installer
again): it rebuilds the app, and from then on leaves the wrapper under the name you gave it.

```bash
mv ~/Applications/wrapper-3215050.app ~/Applications/SurvivingMars.app
```

Going back to v0.1.0 or v0.2.0 on a Mac that was renamed needs this too: the launcher of those versions knows
only `SurvivingMars.app`.

## Steam in the game's wrapper

The game's app starts the Steam inside the game's wrapper for you, out of sight, and it signs in by itself.
When it cannot, for one because its saved sign-in has expired, Steam opens its own sign-in window while the app
waits (up to ten minutes): sign in there with "Remember me" ticked, and the start goes on. If the start ends with
"Steam did not sign in by itself", start the game again and sign in when that window opens.

If no sign-in window comes, you can open that Steam yourself: quit the game, quit Steam wherever else it is
open on this Mac (only one Steam at a time can use a Steam account), and paste this line into Terminal. When you
are done, quit it from Steam's menu (Steam, Exit) before you start the game.

```bash
W="$(bash "$HOME/Library/Application Support/1launcher/surviving-mars-relaunched/wrappers.sh" find game 3215050)" && S="$W/Contents/SharedSupport" && rm -f "$S/prefix/drive_c/Program Files (x86)/Steam/.crash" && WINEPREFIX="$S/prefix" PATH="$S/wine/bin:$PATH" DYLD_FALLBACK_LIBRARY_PATH="$W/Contents/Frameworks:$S/wine/lib:/usr/lib:/usr/local/lib" WINEESYNC=1 WINEMSYNC=1 D3DMETAL=1 D3DMETAL_FORCE=1 WINEDEBUG=fixme-all WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d" SteamAppId=3215050 SteamGameId=3215050 SteamOverlayGameId=3215050 "$S/wine/bin/wine64" "$S/prefix/drive_c/Program Files (x86)/Steam/steam.exe" -no-cef-sandbox >/dev/null 2>&1 & disown
```

Opening the wrapper itself from Finder does not do the same: a wrapper made by Porting Kit, or cloned from one,
then starts Steam outside the game's app, and one made by the installer shows Wineskin's settings window instead ([#27](https://github.com/macgameport/1launcher/issues/27)).
Opening a wrapper directly does not let another account open it by its path; the next start of the game through
its app closes the inside again.

## Other accounts of this Mac

From v0.6.0 the game's wrapper is closed to the other accounts of the Mac: only your account can open the
folder, so no other account can read or change the game, its Steam or your saves. An update or the next start
closes an older install's, and says so once.

If an install or a start stops with **"Something in … does not belong to your account"**, a file or folder
inside the wrapper is owned by another account. If you put it there yourself, take it out and try again. If you
did not, another account of this Mac wrote into the folder while it was open to them, and may have changed
other files in it too: to be safe, remove the game ([Uninstall](#uninstall)) and install it again. Removing
what another account put there may need an administrator.

## A Steam Cloud conflict

The launcher starts the game itself, so Steam never shows its "keep local or cloud?" question, and a
conflict would block every upload without a word. The launcher looks for one instead: it refuses to
start the game on a conflict, and says so after an exit whose upload was refused. Both times it names
the files.

To clear one, with the game and this wrapper's Steam closed:

1. Copy these two folders somewhere safe. Both are inside the wrapper's
   `Contents/SharedSupport/prefix/drive_c/`:
   `users/Wineskin/Saved Games/Surviving Mars Relaunched/<a long number>/`, your saves, and
   `Program Files (x86)/Steam/userdata/<a number>/3215050/`, Steam's record of them.
2. In the saves folder, delete the files the launcher named. In Steam's folder, delete
   `remotecache.vdf`.
3. Start the game. Steam pulls the cloud's copy of those files at sign-in. Saves that exist only on
   this Mac stay, and are uploaded at the next exit.

Measured on 2026-11-07 with one save deleted and the rest equal to the cloud's: Steam fetched all ten
cloud files in 22 seconds, with no conflict, and the deleted save came back byte for byte. What Steam
does with a file that differs from the cloud's when its record is gone was not measured then, which is
why step 2 deletes those files as well. Measured on 2026-11-24, with a conflict on two files cleared this
way: Steam fetched the cloud's copy of both with no conflict, added two saves that only the cloud had, and
**replaced one save that differed from the cloud's with the cloud's newer copy.** So a save changed on
this Mac and never uploaded can be lost at step 3: the copy made in step 1 is what keeps it.

## Uninstall

The wrapper holds the game and its saves. Your saves are also in Steam Cloud, if the last exit uploaded
them.

```bash
rm -rf ~/Applications/wrapper-3215050.app ~/Applications/SurvivingMars.app ~/Applications/"Surviving Mars Relaunched.app"
rm -rf ~/Library/Application\ Support/1launcher/surviving-mars-relaunched/launch-relaunched.sh ~/Library/Application\ Support/1launcher/surviving-mars-relaunched/tools
rm -f ~/Library/Logs/sm-relaunched-launcher.log
```

- `~/Library/Application Support/1launcher/surviving-mars-relaunched/backup/` holds copies of saves, and
  `runs/` holds logs. Look before you delete them.
- **14unch3r** and its preferences are shared with the other games of this project. Remove them only
  when no other game here uses them. Move **14unch3r** to the Trash in the Finder: it is in the Applications
  folder at the top of the disk (`/Applications`), and that removes it for every account of the Mac. Each
  other account's games, and its own record and preferences, stay. Then remove this account's preferences,
  and a copy that an older version built on this Mac, or that this account keeps in the Applications folder
  of its home folder:

  ```bash
  rm -rf ~/Applications/14unch3r.app; rm -f ~/Library/Preferences/local.1launcher.window.plist
  ```
- If you gave the installer a folder of downloads (`L1_DOWNLOADS`), that folder is yours to remove.
- Rosetta 2 and Apple's Command Line Tools, if the installer added them, stay: they are Apple's, and
  other programs may use them.
