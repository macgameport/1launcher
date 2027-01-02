# Surviving the Aftermath on Apple Silicon

An installer, a launcher and one small tool that run the Windows build of *Surviving the Aftermath* (Steam app
684450) on an Apple Silicon Mac, inside a Wine wrapper of its own, with saves travelling by Steam Cloud. It is
the third game of this repository, after [Cities: Skylines II](../cities-skylines-2/README.md) and
[Surviving Mars: Relaunched](../surviving-mars-relaunched/README.md).

**This is one person's integration glue, not a product.** Nothing here comes from Paradox Interactive or
Iceflake Studios, and none of the game's files are in this repository: you need the game on Steam.

## What has been seen to work

Measured in December 2026 on two Macs, a Mac Studio and a MacBook Pro, both on macOS 27, on Wine 11.0 with
DXMT v0.80.

- The installer below ran from its first step to its last on both, on the first from nothing, and the game
  then started and played; on the first Mac from its tile in 14unch3r. A second run on a finished install
  found every step done.
- The game starts, and its menu comes about a minute after the start.
- A new colony was played, saved, the game quit, and the save loaded again. Settings and sound work.
- The intro and the menu's background video play, with one changed byte in Wine
  ([below](#what-the-installer-changes-in-wine)). Without it they stay black, and the game still plays. Seen on
  the first Mac.
- Steam Cloud uploaded the saves within 12 seconds of the game's end, and the save made on the first Mac
  loaded on the second.
- The game did not ask for a Paradox account.
- The five DLC on sale, on the first Mac, on 31 December 2026: after they were bought, the game's app said at
  its next start that a game update was waiting. Update first had Steam download them (about 360 MB), and the
  game was then played for several turns and ran well.

## What you need

- An Apple Silicon Mac. Rosetta 2 is needed too; the installer asks to install it.
- macOS 27 is the only version this has been run on. DXMT, the graphics layer, needs macOS 14 or later. macOS 28
  will not run these games ([Compatibility](../README.md#compatibility)).
- A Steam account that owns Surviving the Aftermath.
- About 10 GB of free disk space. The game takes about 3.5 GB, and Wine and Steam about 3 GB more. The game's
  download is about 2 GB.

## The install

Two ways in, and both run the same installer. The game is offered from v0.6.0 of this project on.

### With the download

1. Download **[14unch3r.dmg](https://github.com/macgameport/1launcher/releases/latest/download/14unch3r.dmg)**
   and open it. Drag **14unch3r** onto the **Applications** folder beside it, then eject the disk image. If you
   have 14unch3r already, update it instead: it says at the foot of its window when a new version is out.
2. Open 14unch3r from Applications. macOS asks once whether to open an app downloaded from the Internet:
   click **Open**.
3. Click **Surviving the Aftermath**, a grey tile until the game is installed, then **Install** at the
   question. Terminal opens and runs the same installer as the line below: from here, follow step 2.

### Or with one pasted line

1. Open **Terminal** (in Applications → Utilities), paste this line and press Return:

   ```bash
   /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh)" 1launcher-install 684450
   ```

   The number at its end is the game's Steam app ID: it tells the installer which game is meant.

   macOS 26.4 and later can stop a pasted command with "Possible malware, paste blocked"; it is reported
   to let you paste it anyway. What the line runs is the script at that address, which you can read in a
   browser first.
2. The window works through seven steps and says what each one is doing. It can ask for two things on the
   way: to install Rosetta 2 (type `y`), and, in a box from Apple, to install Apple's Command Line Tools
   (press Install, then Agree). Leave the window open; the Mac is kept awake while it runs. macOS 27 may show
   "App Update Required ... will not open in macOS 28", during the install or when the game starts. That is
   expected and nothing needs updating: macOS 28 will not run these games, so do not upgrade to it
   ([Compatibility](../README.md#compatibility)).
3. When Steam's sign-in window appears, sign in with the account that owns the game, with "Remember me"
   ticked. Steam may ask for a code from your email or the Steam app. Before the sign-in window, a small
   window that says "Updating Steam..." shows Steam downloading its own update: leave it, and do not press
   its Cancel.
4. In Steam, click **Library**, then **Surviving the Aftermath**, then **Install**. The download is about
   2 GB. When it finishes Steam shows a green Play button: do not press it. The installer's window sees the
   download finish and goes on by itself.
5. The installer closes Steam and builds the app. It ends with `Done.`, and from v0.7.1 it then opens
   14unch3r: Terminal's window can be closed.
6. Play: **Surviving the Aftermath** in Applications, or **14unch3r**, the window that lists every game set up
   on this Mac.

To look before it touches anything, give it `--check`. With the pasted form the words after the closing quote
are a name and then the arguments: `... install.sh)" 1launcher-install 684450 release --check`

What the Surviving Mars: Relaunched guide says under
["Good to know"](../surviving-mars-relaunched/INSTALL.md#the-quick-way) about a VPN, an install stopped part
way, updates and what the daily check for them sends holds here too: the installer's stages are the same.

What the installer does, in seven steps, each said in its window:

1. **This Mac:** Apple Silicon, the macOS version, Rosetta 2.
2. **Apple's Command Line Tools,** needed to build the apps. macOS asks in a box of its own if they are missing.
3. **Wine,** which runs Windows programs: a wrapper `wrapper-684450.app` in the Applications folder of your home
   folder, made from two public downloads (about 235 MB).
4. **This game's place in the wrapper:** a Documents folder of the wrapper's own, and the one changed byte.
5. **Steam for Windows,** inside the wrapper. You sign in once, with "Remember me" ticked.
6. **The game:** you press Install in that Steam, and the installer waits for the download.
7. **The game's app,** and 14unch3r, the window that lists every game set up on the Mac.

It can be opened again at any point and carries on from the step it stopped at. Running it again on a finished
install is also how to update.

## The start

Open **Surviving the Aftermath** in Applications, or click it in **14unch3r**. The app starts Steam inside the
game's wrapper, waits until Steam has signed in and synced the saves, then starts the game itself. When you
quit the game it waits for Steam's upload of the saves, then closes Steam, and says if the upload did not
happen.

- **One Steam at a time.** Two Steams on one account push each other out, and the one pushed out does not
  upload the saves. Quit Steam in any other wrapper before you start the game.
- **When Steam cannot sign in by itself,** it opens its own sign-in window while the app waits: sign in there,
  with "Remember me" ticked.
- **After you buy DLC,** the app says at the next start that Steam has a game update waiting, and names the
  build that is installed: that is the DLC's download. Choose Update first.
- The game's own launcher (the Paradox launcher) is not used. Its Play button also starts the game.

## Where the saves are

In the game's wrapper, not in your Mac's Documents folder:

`~/Applications/wrapper-684450.app/Contents/SharedSupport/prefix/drive_c/users/Wineskin/Documents/Paradox Interactive/Surviving the Aftermath/`

Steam Cloud carries the saves in its `SaveGames` folder to your other computers.

- **Removing the wrapper removes the saves on this Mac.** Before you remove it, let a game end and let the app
  finish: it closes Steam after the upload, and warns you if there was none.
- **Leave one setting of the wrapper alone.** The wrapper's own program (Wineskin) has an option that links the
  wrapper's user folders to your Mac's. The installer switches it off for this wrapper. Switched on again, it
  removes the wrapper's Documents folder with everything in it and puts a link to your Mac's in its place
  (measured 2026-12-22).

## What the installer changes in Wine

One byte, in one file of the wrapper's own copy of Wine:
`Contents/SharedSupport/wine/lib/wine/x86_64-windows/mfreadwrite.dll`.

Wine's video reader copies each frame of a video into textures it makes itself. In Wine 11.0 those textures are
made as shared ones only when the program asks the reader itself for that. This game asks one step earlier, where
each frame is converted, so the reader's own textures are not shared, and DXMT then cannot hand the frames to
the game: the intro and the menu's background stay black. The changed byte makes "shared, without a mutex" the
reader's starting value, so a program that says nothing to the reader gets such textures, and a program that sets
that value there itself, on or off, gets what it set. As a change to Wine's source it is one line, in
[`tools/mfreadwrite-shared.patch`](tools/mfreadwrite-shared.patch). Wine's tracker has the fault as
[bug 59432](https://bugs.winehq.org/show_bug.cgi?id=59432).

The installer changes the file only when it is exactly the one its Wine download holds, and says so when it is
not; the game then plays with black videos. To put Wine's own byte back, and to apply the change again, with
the game and its Steam closed:

```bash
bash ~/Library/Application\ Support/1launcher/surviving-the-aftermath/tools/fit-wrapper.sh ~/Applications/wrapper-684450.app --video-fix-off
```

```bash
bash ~/Library/Application\ Support/1launcher/surviving-the-aftermath/tools/fit-wrapper.sh ~/Applications/wrapper-684450.app --video-fix-on
```

Switched off, it stays off: a later install or update leaves it as you set it.

## A Steam Cloud conflict

The app starts the game itself, so Steam never shows its "keep local or cloud?" question, and a conflict would
block every upload without a word. The app looks for one instead: it does not start the game on a conflict, and
says so after an exit whose upload was refused. Both times it names the files.

To clear one, with the game and this wrapper's Steam closed. These are the steps measured on Surviving Mars:
Relaunched; they have not been needed, and so not been tried, on this game.

1. Copy these two folders somewhere safe. Both are inside the wrapper's
   `Contents/SharedSupport/prefix/drive_c/`:
   `users/Wineskin/Documents/Paradox Interactive/Surviving the Aftermath/`, your saves and settings, and
   `Program Files (x86)/Steam/userdata/<a number>/684450/`, Steam's record of them.
2. In the saves' folder, delete the files the app named. In Steam's folder, delete `remotecache.vdf`.
3. Start the game. Steam fetches the cloud's copy when it signs in.

## Other accounts of this Mac

The game's wrapper is closed to the other accounts of the Mac: only your account can open the folder, so no
other account can read or change the game, its Steam or your saves. The installer closes it, and every start of
the game looks again. Opening the wrapper directly does not let another account open it by its path; the next
start of the game through its app closes the inside again.

If an install or a start stops with **"Something in … does not belong to your account"**, a file or folder
inside the wrapper is owned by another account. If you put it there yourself, take it out and try again. If you
did not, another account of this Mac wrote into the folder while it was open to them, and may have changed
other files in it too: to be safe, remove the game ([Uninstall](#uninstall)) and install it again. Removing
what another account put there may need an administrator.

## Not tried, or not known

- **The frame rate** has not been measured, in a new colony or a grown one.
- **Mods** have not been tried.
- **The five DLC on sale** were tried on one Mac only, and what each of them adds was not checked one by one.
- **Steam's own Play button** has not been tried. The game is started by its app.
- **On the second Mac** the intro was not watched for, and no save was made there and uploaded.

## If you ask for help

Look before you paste a log anywhere. The game's own log, `Player.log` (in the wrapper, under
`drive_c/users/Wineskin/AppData/LocalLow/Iceflake Studios/Surviving the Aftermath/`), holds your Steam ID in
one of its lines, and a log of the app's in `~/Library/Application Support/1launcher/surviving-the-aftermath/runs/`
may hold it too.

## Uninstall

The wrapper holds the game and its saves. Your saves are also in Steam Cloud, if the last exit uploaded them.

```bash
rm -rf ~/Applications/wrapper-684450.app ~/Applications/"Surviving the Aftermath.app"
rm -rf ~/Library/Application\ Support/1launcher/surviving-the-aftermath/launch-aftermath.sh ~/Library/Application\ Support/1launcher/surviving-the-aftermath/tools
rm -f ~/Library/Logs/surviving-the-aftermath-launcher.log
```

- `~/Library/Application Support/1launcher/surviving-the-aftermath/runs/` holds logs. Look before you delete
  them.
- **14unch3r** and its preferences are shared with the other games of this project. Remove them only when no
  other game here uses them. Move **14unch3r** to the Trash in the Finder: it is in the Applications folder at
  the top of the disk (`/Applications`), and that removes it for every account of the Mac. Each other account's
  games, and its own record and preferences, stay. Then remove this account's preferences, and a copy that an
  older version built on this Mac, or that this account keeps in the Applications folder of its home folder:

  ```bash
  rm -rf ~/Applications/14unch3r.app; rm -f ~/Library/Preferences/local.1launcher.window.plist
  ```

## How it is made

- [`scripts/install.sh`](scripts/install.sh): the installer, on the installer all three games share
  ([`common/install-core.sh`](../common/install-core.sh)).
- [`tools/fit-wrapper.sh`](tools/fit-wrapper.sh): step 4, the wrapper's own Documents folder and the one byte.
- [`scripts/setup.sh`](scripts/setup.sh): copies the launcher into place and builds the app.
- [`launch-aftermath.sh`](launch-aftermath.sh): the launcher the app runs. It is Surviving Mars: Relaunched's
  launcher with that game's own parts taken out.
- [`make-app.sh`](make-app.sh): builds the app.
- The plan, with what was measured and how: [`docs/plans/surviving-the-aftermath-install.md`](../docs/plans/surviving-the-aftermath-install.md),
  and the investigation before it, [`docs/plans/surviving-the-aftermath.md`](../docs/plans/surviving-the-aftermath.md).
