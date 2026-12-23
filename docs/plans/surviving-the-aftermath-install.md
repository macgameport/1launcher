# Surviving the Aftermath: the plan to build its installer, launcher and app

**Status: drafted 2026-12-22 on James's word ("Write the plan"). Not yet checked: run `check it` before any
code.** It follows the investigation, `docs/plans/surviving-the-aftermath.md`, whose probes passed on Wine 11
with DXMT the same day (its section 4d). No tracking issue yet (HD9). Commits go to `main` (CLAUDE.md, "Branches:
only when required"). Written on Fable 5.2.

## 0. What is asked, in one paragraph

Make Surviving the Aftermath (Steam app 684450) the third game of this repo: a folder
`surviving-the-aftermath/` with an installer on the shared core, a launcher, the game's app and a guide, so that
a player with the game on Steam gets it from the pasted line or from 14unch3r as the two games here are got.
The game needs no change to its own files. It needs two things of its wrapper: a Documents folder of its own
(3.3, part A) and one changed byte in one file of Wine, which makes its videos play (3.3, part B). Most of the
work is not in the game's folder: fifteen shared test files are written for exactly two games (1.5).

**Not in this plan:** a release (the row reaches players only when `release` moves to a `v` tag, on James's
word); the frame rate in a grown colony (AP7 of the investigation: there is no grown colony yet); a report of the
video fault to Wine (offered in 6, HD8); Workers & Resources.

## 1. What is true now (read or measured, and which)

Verified against `b5471a8`.

### 1.1 The game on this stack (measured 2026-11-29 and 2026-12-22, the investigation's 4a to 4d)

- **Engine:** Wine 11.0 with DXMT v0.80, the engine Cities: Skylines II's installer pins
  (`cities-skylines-2/scripts/install.sh:36-38`). The probe wrapper was made from that pin by
  `common/make-wrapper.sh` (`docs/plans/workers-and-resources.md`, 4a). On Wine 10 with D3DMetal 3.0 the menu's
  videos fail and Unity fills the log at 5 to 7 MB a minute (4a): not this game's engine.
- **Start:** `Aftermath64.exe` started directly, the wrapper's Steam running and signed in, `SteamAppId=684450`.
  The menu comes about a minute after the start. With no Steam the game finds no DLC ("Unhandled platform
  None!", 4a), so Steam comes first, as in both launchers here.
- **Play, save, load, settings, sound:** work (4d; James played a new colony, quit, loaded it).
- **A Paradox account:** not asked for (4d).
- **Steam Cloud:** Auto-Cloud carries `*.save` from `Documents/Paradox Interactive/Surviving the
  Aftermath/SaveGames` (the root is Steam's "WinMyDocuments"), and uploaded both saves within 12 s of the
  game's end (4d). Steam's `cloud_log.txt` writes this game's lines as `[AppID 684450] ...`, the form the
  Surviving Mars launcher's `cloud_outcome` and `signin_outcome` read by `$SteamAppId`
  (`surviving-mars-relaunched/launch-relaunched.sh:365-387`).
- **The Paradox launcher:** its Play starts the game (4d). Nothing of ours needs it.
- **The game's files:** build 20299819, version 1.25.0.2775, 3.3 GB on disk, 1.87 GB to download; the folder
  is `Surviving the Aftermath`, and its root holds `Aftermath64.exe` and a `steam_appid.txt` that reads 684450
  (measured 2026-12-22). The game's log is `Player.log` under
  `drive_c/users/Wineskin/AppData/LocalLow/Iceflake Studios/Surviving the Aftermath/`.
- **The game's command line, started by the Paradox launcher,** begins with the bare name: `Aftermath64.exe
  --pdx-launcher-session-token ...` (measured 2026-12-22, `ps`). Started directly, its form is not recorded
  (HP2).

### 1.2 The videos, and the one byte (measured 2026-12-22)

- **The fault** (investigation, 4d): Wine's source reader copies each video frame into textures of its own
  allocator, which does not carry the "shared" flag the game asked for; DXMT then gives the game no handle, and
  the intro and the menu's background stay black. `Player.log` gains about 3,000 lines in a ten-minute session
  (178 KB): black videos, and no harm beyond them.
- **The cure:** in `mfreadwrite.dll` the value `shared_without_mutex` of
  `source_reader_create_sample_allocator_attributes` starts at 1 where Wine's source starts it at 0. In the
  compiled file that is one byte: file offset `0x2c48` (11336), `00` to `01`, in the instruction
  `mov DWORD PTR [rsp+0x58], 0` at `0x180002c44`. A reader whose own attributes set the flag, to either value,
  is unchanged: the read that follows writes over the start value only when the attribute is there.
- **The file is one known file.** In the pinned engine's archive (`WS12Wine11.0_DXMT-v0.80.tar.7z`, sha256
  `afdaab97...4dced0`), `wswine.bundle/lib/wine/x86_64-windows/mfreadwrite.dll` is 139,264 bytes with sha256
  `7a12ec06d72cb923e0c22dc24baa4d187a030302f61515988b2682beb54f20e4`: read from the archive itself on
  2026-12-22 (HP3), and equal to the probe wrapper's file before the change. With the byte changed its sha256 is
  `bd82419404e9c9334b642ad5ccf3d2f42c8fda568ad3d0544119cb24c598298f`.
- **Wine loads the file from its own `lib` folder.** The copy in the prefix's `windows/system32` is still the
  unchanged one in the probe wrapper, and the videos play.
- **Seen with the change:** the intro and the menu's background, in the right colours (James; one capture), and
  no "null handle" line in the log. One evening, one Mac.

### 1.3 Documents (measured 2026-12-22; Wine's rule read from its source, tag `wine-11.0`)

- **In every wrapper on the Studio, `drive_c/users/Wineskin/Documents` is a link to the Mac's own Documents
  folder:** the two probe wrappers and the three real ones. `Desktop`, `Downloads`, `Music`, `Pictures` and
  `Videos` are links too.
- **So this game's saves and settings would lie in `~/Documents/Paradox Interactive/Surviving the Aftermath`,**
  where the probes' files are now. On a Mac that keeps Documents in iCloud Drive two services then carry the
  saves, and iCloud is known here to leave an older copy with " 2" in its name after a quick rewrite
  (`~/.claude/CLAUDE.md`, 2026-09-09). The two games here keep their saves elsewhere in the prefix.
- **Wine makes that link only when the folder is not there.** `SHGetFolderPath` goes no further when the path
  exists (`dlls/shell32/shellpath.c:3018`, `if (PathFileExistsW(szBuildPath)) goto end;`), and only below that
  line calls `_SHCreateSymbolicLink` (`:3032-3033`). So a real folder in the link's place stays. That is read,
  not measured: HP1 measures it. (It is also why the links are there at all: the wrapper template removes them
  after making the prefix, `common/make-wrapper.sh:197-202`, and Wine makes them again at the next asking.)
- **Not known:** whether macOS asks the player for access to Documents when the game first writes there from
  its app. With a folder of the wrapper's own the question cannot come.

### 1.4 What the shared installer asks of a game (read)

- **The settings** `common/install-core.sh:23-24` lists, and the functions at `:27` (`game_wrapper`, `game_env`,
  `game_running`, `tools_ok`, `words_play`).
- **The stages,** in order (`:3-4`): `core_begin`, `core_mac`, `core_tools`, `core_space`, `core_wine`,
  `core_lock`, `core_steam`, `core_game`, then the game's setup and `core_after_setup`. A game puts stages of its
  own between them: Surviving Mars's step 4 stands between `core_lock` and `core_steam`
  (`surviving-mars-relaunched/scripts/install.sh:166-207`).
- **`WORDS_NOFIX`** (`:10-11`, `:98`): when it is set and setup exits 5, the installer's closing line is that
  sentence. Cities: Skylines II uses it for a patch that does not fit a game build.
- **`common/test-game-contract.sh`** holds, for every row of `common/games.tsv`: four fields; the folder with
  `scripts/install.sh` and `scripts/setup.sh`, which parse; every setting set; `GAME_APPID` and `GAME_TITLE`
  equal to the row; one read of `common/install-core.sh`; `WORDS_NEED` and `NEED_GB` as plain literals; the exit
  codes 0 to 4 in the installer's header; `l1w_row game <ID>` and the ID in `l1w_games`; in setup one
  `l1w_close_say "$WRAPPER" --check)` and one `l1w_close_say "$WRAPPER")`; **one** script in the folder that is
  no test and holds the find-wrapper block, with one close-wrapper block; the guide's address naming a file of
  the tree; every terminal read with `-t 0` in reach and counted in `# Terminal questions: <n>`. And the reverse:
  every ID of `l1w_games` has a row.

### 1.5 Where the repo is written for two games (surveyed 2026-12-22 by an agent of this session; every line
below read again here)

**These go red as soon as a third row or a third entry lands:**

| File | Line | What it holds |
|---|---|---|
| `common/test-launcher-builders.sh` | 86 | `"2 of 2"`: each line of `games.tsv` has its game in the window's list |
| `common/test-make-installer-app.sh` | 207 | `"1:2:0"`: the count of folders in the table |
| `common/test-make-launcher-app.sh` | 282 | the tiles' letters, exactly `"icon=initials:CS icon=initials:SM "` |
| `common/test-paths.sh` | 63, 73-74 | "seven KEY=value lines", and the seven spelled out |
| `common/test-paths.sh` | 98-118 | the exact list of files that spell a folder of the project outside a comment |
| `common/test-mac-inventory.sh` | 179 | a whole line of `common/mac-inventory.sh:155`, to its end |

**These stay green and would not cover a third launcher** (each names the two launchers by path):

| File | Lines | Form |
|---|---|---|
| `common/test-launcher-parity.sh` | 91, 97-100, 212, 259-292, 353-354 | two variables, `CS2` and `SM`; five rules compare the pair (1, 2, 9, 11, 13), the others loop over a list of two |
| `common/test-launch-lock.sh` | 19-20 | a list of three files: the two launchers and the core |
| `common/test-launch-feedback.sh` | 42-43, 104 | `GAMES=(path\|PREFIX\|title ...)`, and the `_QUIET`/`_PANEL` names |
| `common/test-launcher-steam.sh` | 48-49 | `GAMES=(path\|wine variable\|inline or stop_steam ...)` |
| `common/test-update-notice.sh` | 30 | `GAMES=(...)` |
| `common/test-wrappers.sh` | 82-84, 182, 444-496, 523-527, 544-549 | the two launchers deployed and run by name (KT9, WT4b, WT15, OT15) |

**Generic, nothing to add:** the root `install.sh`, `common/update-games.sh`, `common/move-wrappers.sh`,
`common/make-installer-app.sh`, `common/make-launcher-app.sh`, `common/install-launcher.sh`,
`common/launcher-window.swift` (it names no game), `common/check-release-move.sh`, `common/test-bootstrap.sh`
(its named cases are per ID, and a third is optional), and `common/test-game-contract.sh` itself.

**Two smaller facts the build must respect:**
- `common/test-make-installer-app.sh:225-229` wants every pasted `install.sh)"` line of the root `README.md` to
  name 949230. So this game's pasted line lives in its own guide, never in the root README.
- The shared blocks' opening lines say "the same in both launchers"
  (`surviving-mars-relaunched/launch-relaunched.sh:78`, `:118`, `:190`, `:253`). They are part of the compared
  bytes, so the third copy carries the same words, and no shipped launcher changes for it.

**There is no runner:** the suite is every `test-*.sh`, 54 files today (26 in `common/`, 14 and 14 in the games).

### 1.6 Sizes (measured in the probe wrapper)

Wine 802 MB; the prefix's `windows` 322 MB; Steam with its updates about 2 GB; the game 3.3 GB; the download
1.87 GB, which Steam holds beside the game while it unpacks. About 8.5 GB at the most, 6.5 GB when done.

### 1.7 Not known

- Whether a real Documents folder holds through Wine's and Steam's starts (HP1).
- Whether 15 s after a fresh sign-in is enough for this game to find its licence and DLC (HP2). Both games here
  wait 15 s; this game was only ever started with Steam up for minutes.
- The game's command line when started directly (HP2).
- The window: fullscreen, a second display, Cmd-Tab, the Dock. Seen working once on the Studio, not examined
  (HL1).
- A long session, a grown colony, a mod, and Steam's own Play button.
- Whether Windows itself copies the frames where Wine does, and so what the right fix in Wine is.

## 2. What is wanted, and what is not

**Wanted**
1. `install.sh 684450` installs the game from nothing: wrapper, Steam, the game, the game's app, 14unch3r's
   tile. Opened again it carries on, and it is the way to update, as for both games.
2. The game's app starts it: Steam signed in, saves pulled, a waiting game update offered, the game, then the
   upload waited for and Steam closed.
3. The videos play on a wrapper this installer made. On any other Wine nothing is changed, and the player is
   told the videos stay black.
4. The game's saves and settings lie in the game's own wrapper, and nothing of it is written to the Mac's
   Documents folder.
5. The shared tests hold three launchers to the same rules, and a fourth game finds lists to join, not pairs to
   rewrite.
6. Nothing a player of the two games here has changes: no byte of either shipped launcher, installer or setup.

**Not wanted**
- No change to the game's own files. No patch scripts.
- No Wine built by this project, and no Wine file kept in the repo: the installer changes the player's own copy,
  from a known file to a known file.
- No shared launcher core. Three copies of the shared blocks, held equal by tests, as two are today (HD6).
- No second game in this wrapper (HD1).
- Nothing reads or writes below the Mac's own Documents folder (3.3, part A).

## 3. The design

### 3.1 Names (each a label but the ID; HD5)

| What | Name |
|---|---|
| The folder | `surviving-the-aftermath/` |
| The variables' prefix | `STA_` (`STA_WRAPPER`, `STA_STATE`, `STA_WORK`, `STA_APP`, `STA_SCRIPT`, `STA_GAME_EXE`, `STA_QUIET`, `STA_PANEL`, `STA_LICENCE_WAIT`, `STA_UPDATE*`, `STA_VIA_INSTALLER`) |
| The wrapper | `~/Applications/wrapper-684450.app`, by `l1w_name` (`common/wrappers.sh:147-154`) |
| The game's app | `~/Applications/Surviving the Aftermath.app`; bundle identifier `local.1launcher.game.684450`, which never changes once built |
| The launcher | `surviving-the-aftermath/launch-aftermath.sh` |
| The state folder | `~/Library/Application Support/1launcher/surviving-the-aftermath/` (the deployed launcher, `wrappers.sh`, `tools/fit-wrapper.sh`, `update-dir`, `runs/`) |
| The workspace | `~/Library/Developer/1launcher/surviving-the-aftermath/` (probes' and live steps' outputs; nothing a player has) |
| The app's log | `~/Library/Logs/surviving-the-aftermath-launcher.log`, beside the two games' own |
| The guide | `surviving-the-aftermath/README.md` |

The state folder and the workspace are of the two kinds CLAUDE.md already names for every game; the build adds
their lines there and to `common/paths.sh` (HB1).

### 3.2 The installer, `surviving-the-aftermath/scripts/install.sh`

Written as `surviving-mars-relaunched/scripts/install.sh` is, on the shared core. Seven steps.

**Settings.**
```
GAME_TITLE="Surviving the Aftermath"     GAME_APPID=684450
GAME_DIR="Surviving the Aftermath"       GAME_EXE="Aftermath64.exe"
WRAPPER_VAR=STA_WRAPPER                  STEPS=7            NEED_GB=10
ENGINE_URL, ENGINE_BYTES, ENGINE_SHA     the three values of cities-skylines-2/scripts/install.sh:36-38
WORDS_NEED="about 10 GB free, and time for a download of about 2 GB"
WORDS_SPACE="The game takes about 3.5 GB, and Wine and Steam about 3 GB more."
WORDS_WINE="about 235 MB"                WORDS_DOWNLOAD="The download is about 2 GB."
WORDS_DONE="Surviving the Aftermath, or 14unch3r"
WORDS_NOFIX="The install is finished, but the game's videos (its intro and the menu's background) will stay black on this wrapper's Wine: the line marked >> above says more. Everything else works. Start the game from Applications: $WORDS_DONE."
TOOLS_PART=swiftc                        STEAM_ARGS="-no-cef-sandbox"
```
The engine's pin is this game's own, though equal to Cities: Skylines II's today: a new pin for one game must
not move the other, and this game's video fix is tied to its pin (3.3, part B).

**Functions.**
- `game_running`: Cities: Skylines II's form, which holds for every command line the game was seen with:
  `pgrep -f 'Aftermath64\.exe'`, and of those the ones whose open files name `$WINEPREFIX`
  (`cities-skylines-2/scripts/install.sh`, `game_running`).
- `game_env`: the probe's exports, which are what was measured (`bin/sta-boot.sh`, quoted in HP2's record):
  `WINEPREFIX`, `PATH`, `DYLD_FALLBACK_LIBRARY_PATH`, `WINEDEBUG=fixme-all`,
  `WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"`, the three
  `Steam*Id=684450`, and `WINE="$SS/wine/bin/wine64"`. No `WINEESYNC`, `WINEMSYNC` or `D3DMETAL`: those are the
  other engine's.
- `tools_ok() { xcrun -f swiftc > /dev/null 2>&1; }`: what this game uses of Apple's tools is the compiler, for
  the app's progress window and for 14unch3r, and `python3` for the app's icon. Without the tools the app's
  builder would itself bring up Apple's window (`core_tools`' own note, `common/install-core.sh:384`), so the
  stage is kept as both games have it.
- `words_play`: Surviving Mars's sentence.
- `game_wrapper`: the resolver's choice, else the path of a wrapper to be made, `l1w_name game 684450`. No old
  name exists, so there is no "incomplete" case of its own: `l1w_incomplete` returns 1 for an empty list of old
  names (`common/wrappers.sh:160`), and the call is kept so that the installers read alike.

**The steps.**

| Step | Stage | Notes |
|---|---|---|
| 1 | `core_mac 1` | setup's `--mac-only` (3.5) |
| 2 | `core_tools 2`, then `core_space` | |
| 3 | `core_wine 3` | makes `wrapper-684450.app`, marked and closed |
| | `core_lock` | |
| 4 | "This game's place in the wrapper" | `tools/fit-wrapper.sh "$W"` (3.3). With `--check`: `--check`. Its exit 0: go on. 5: its line is printed with `>>`, go on. Anything else: stop with 1 |
| 5 | `core_steam 5` | |
| 6 | `core_game 6` | the player signs in and presses Install |
| 7 | "The game's app" | setup, then `core_after_setup`, as Surviving Mars's lines 209-241 |

Step 4 stands before Steam's first start on purpose: Steam writes the cloud's saves into Documents, so the
folder is the wrapper's own before anything can be written through the link. Under `--check` with no wrapper
yet, steps 4 to 7 are said as "would", as Surviving Mars's lines 158-164 say theirs.

**Exit codes:** the core's 0 to 4, and 5 through `WORDS_NOFIX`. **Terminal questions: 0** of its own (the core
has one).

### 3.3 `surviving-the-aftermath/tools/fit-wrapper.sh`

```
bash tools/fit-wrapper.sh <wrapper.app>            both parts, each skipped when it is done
bash tools/fit-wrapper.sh <wrapper.app> --check    says what it would do; changes nothing
bash tools/fit-wrapper.sh <wrapper.app> --revert   puts Wine's own file back (part B only)
exit 0 = both in place; 1 = failed, said why, nothing half done; 2 = a wrong option, or not a wrapper;
5 = part A in place, and part B does not fit this wrapper's Wine (said in one line that starts ">> ")
```
It needs `shasum`, `dd`, `od`, `cp`, `mv`, `rm`, `mkdir`, `stat`: nothing of Apple's tools, no Python. It starts
nothing of Wine. It is run by the installer's step 4 and by setup (3.5), never by the launcher.

**Part A: a Documents folder of the wrapper's own.** `D` is
`<wrapper>/Contents/SharedSupport/prefix/drive_c/users/Wineskin/Documents`; its parent must be a real folder
that is not a link, else exit 1.

| `D` is | Then |
|---|---|
| a real folder | nothing: said as OK. It is never emptied, moved or removed |
| absent | `mkdir "$D"` |
| a link, and this wrapper's Steam has no record of the game's cloud files | the link is removed and the folder made, in two commands: `rm -f -- "$D"`, `mkdir "$D"` |
| a link, and such a record exists | nothing is changed, and one line says the saves of this wrapper stay in the Mac's Documents folder, where it has kept them. Exit code as if done |
| anything else (a file) | exit 1 |

- **"A record"** is any `drive_c/Program Files (x86)/Steam/userdata/*/684450/remotecache.vdf` in the prefix. It
  is there only when this wrapper's Steam has synced the game. Then the saves lie behind the link, and a new empty
  folder would look to Steam like saves deleted on this Mac. On a wrapper the installer made, step 4 runs before
  Steam is installed, so the record cannot be there.
- **The removal is of the link and never of what it points at.** `[ -L "$D" ]` is tested on the line before;
  the path is spelled with no slash at its end; `rm` has no `-r`. `common/make-wrapper.sh:197-202` removes the
  same six links in this form, with the reason beside it.
- **Nothing here reads, lists or writes below the link.** The folder in the Mac's Documents that the probes left
  on the Studio is not looked at (HD7).
- The new folder's modes are the closing's business: setup's `l1w_close_say` follows (3.5).

**Part B: the video fix.** `F` is `<wrapper>/Contents/SharedSupport/wine/lib/wine/x86_64-windows/mfreadwrite.dll`.
One row of constants at the head of the script, with the engine it belongs to named beside it:

| Stock sha256 | Offset | Byte | To | Fixed sha256 |
|---|---|---|---|---|
| `7a12ec06...54f20e4` | 11336 | `00` | `01` | `bd824194...598298f` |

| `F` is | Then |
|---|---|
| not a plain file of the player's own (a link, missing, another owner) | exit 5, nothing changed |
| the fixed file | OK |
| the stock file | fixed, as below |
| anything else | exit 5, nothing changed: ">> This wrapper's Wine is not the one the video fix was made for. The intro and the menu's background stay black; the game plays." |

**Fixing,** in this order, each step tested: a copy of `F` beside it as `mfreadwrite.dll.l1-stock`, made with
`cp -p` when it is not there, and when it is there it must have the stock sha256, else exit 1; a second copy
`mfreadwrite.dll.l1-new.$$`; the byte at the offset read with `od` and required to be `00`; the one byte written
with `dd conv=notrunc`; the copy's sha256 required to be the fixed one, else it is removed and exit 1; `mv -f`
over `F`. So `F` is at every moment either the stock file or the fixed one, and a stop at any point leaves a
wrapper that starts. `--revert` copies `.l1-stock` back the same way (beside, tested, renamed) and leaves the
copy. A Wine that has the file open keeps the one it opened: the change shows at the game's next start.

**Why by sha256 and not by a pattern.** The engine is one archive with a pinned sha256, so the file is one known
file. A pattern would be for Wines this was not measured on, and on those the right answer is to change nothing.

**The source of the change** is kept in the repo as `tools/mfreadwrite-shared.patch`, a diff of
`dlls/mfreadwrite/reader.c` at `wine-11.0` that changes the one start value, with the offset and both sha256
values in its head: a reader sees what the byte means, and whoever builds a Wine can apply it. HB2 checks that it
applies to that file.

### 3.4 The launcher, `surviving-the-aftermath/launch-aftermath.sh`

**A copy of Surviving Mars's launcher with what is that game's own taken out, and nothing new but names.**
The same five steps, `STEPS=5`:

1. Steam started in this prefix (`-silent -no-cef-sandbox`) and its sign-in waited for (`signin_wait`).
2. The licence wait after a fresh sign-in, `licence_wait 2 "${STA_LICENCE_WAIT:-}" 15` (HP2 measures 15 s).
3. The cloud's sign-in sync waited for, and a conflict refused (`signin_outcome`).
4. A waiting game update offered (the update-check block).
5. `"$WINE" "$GAME/Aftermath64.exe"` from the game's folder. Then the upload waited for (`cloud_outcome`),
   `stop_steam`, and the closing note.

**Taken out** (line numbers of `surviving-mars-relaunched/launch-relaunched.sh`): the D3DMetal version test
(203-209); `SM_ENGINE` and `SM_STEAM_ENGINE` (92, 102-106: the engine is the wrapper's own Wine, and `STEAM_WINE`
is `$ENGINE/bin/wine64`); the mod notes and the first-start copy of saves (268-351, and their calls at 445, 594
and 629-632); the click helper (90, 584-591, 595-599); the write of `steam_appid.txt` (576: the game ships its
own, 1.1); the D3DMetal exports (98).

**Kept byte for byte,** each held by the test named in 1.5: the find-wrapper block (above it
`WRAPPER_APPID=684450; WRAPPER_VAR=STA_WRAPPER; WRAPPER_GAMEDIR=.`), launch-feedback, close-wrapper,
update-notice, and the lock functions. **Kept equal after the names are made equal:** the update-check block
(with `STA_UPDATE*`, the ID and the title), against Surviving Mars's copy, with no line allowed to differ.
**Kept equal to Surviving Mars's, by a new rule (3.6):** `cloud_outcome`, `signin_outcome`, `stop_steam`,
`start_steam`, `steam_exe_up`, `steam_family` and `_owns`.

**Its own:** the header; the launch-feedback-config block (`QUIET="${STA_QUIET:-0}"`, `STEPS=5`, the title,
`STA_PANEL`); `GAME` and `MANIFEST`; `game_running` (3.2's form); the texts of `die`, `step 5` and the closing
note; the run's log, `$STA_STATE/runs/launch-<stamp>.log`.

**The cloud's words.** A conflict's message names this game's guide and its own section (3.7). The steps to
clear one are Surviving Mars's with this game's two places: the saves' folder under the wrapper's own Documents,
and Steam's `userdata/<id>/684450/`.

**What the launcher does not do:** it never runs `fit-wrapper.sh` and never changes a file of Wine. A wrapper
whose Documents is still a link (the fourth row of part A) is played as it is.

### 3.5 Setup and the app

**`surviving-the-aftermath/scripts/setup.sh`** is Surviving Mars's with these differences:
- **This Mac:** Apple Silicon and Rosetta as there. macOS: 27 is "tested"; below 14 a caution in Cities:
  Skylines II's words for DXMT (`cities-skylines-2/scripts/setup.sh:269`), since that is this engine. `TESTED=27`.
- **No rename of a wrapper:** the game has no old name, so `common/move-wrappers.sh` is not called, and the
  closing words about a rename are not there. `L1_KEEP_WRAPPER_NAMES` means nothing here.
- **`tools/fit-wrapper.sh "$WRAPPER"`** is run after the closing's look and `--check`'s stop, and before the
  copies. Its 0: go on. Its 5: its line is printed, setup goes on to the end and then exits 5. Anything else:
  setup stops with 1 before it copies anything. Under `--check` it is run with `--check` and its lines are said.
- **The copies:** `launch-aftermath.sh`, `common/wrappers.sh`, `tools/fit-wrapper.sh` (so that the deployed
  folder holds what made the wrapper fit, for a later look by hand; nothing runs it from there),
  `common/updates.sh`, and the line `update-dir`. No click helper.
- **The closing of the wrapper** (`l1w_close_say`, twice, in the two forms the contract counts), the record of
  the version (`l1u_stamp 684450`), 14unch3r and its stamp, and `unrecorded_games`: as there.
- **The closing words:** the game, how to update, and one line that the saves are in the game's wrapper and
  travel by Steam Cloud. No line about mods.
- **Exit codes:** 0, 1, 2, 3 as there, and 5. **Terminal questions: 1** (the question about a Mac outside what
  was tested, as there).

**`surviving-the-aftermath/make-app.sh`** is Surviving Mars's with the names of 3.1: the shim's marker
`# Generated by surviving-the-aftermath/make-app.sh`, the identifier, `L1Role` `game`, `L1SteamAppID` 684450,
`L1Prefix` as there, the icon from `Aftermath64.exe` by `cities-skylines-2/scripts/pe-icon.py`, and
`CFBundleAlternateNames` "Surviving the Aftermath", "Aftermath" and "STA". Its shim's test for a running game
matches the start of a command line, in three forms: the game's own path, `C:\...\Surviving the
Aftermath\Aftermath64.exe`, and the bare `Aftermath64.exe ` that the Paradox launcher gives (1.1). The bare form
is the new one; it is anchored at the start, so a shell or an editor that names the file is not matched.

### 3.6 The lists, and the shared tests made to count three

**The three lists.**
- `common/paths.sh`: `STA_STATE` and `STA_WORK`, as lines 30-31 give Surviving Mars's, both names in the loop at
  36, and the comments at 5, 7 and 9-10. Run, it prints nine lines.
- `common/wrappers.sh`: `L1W_PROGRAM_STA="drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the
  Aftermath/Aftermath64.exe"`; a `game:684450)` arm in `l1w_row` with `L1W_VAR=STA_WRAPPER`, an empty `L1W_OLD`
  and that program; and the ID in `l1w_games`.
- `common/games.tsv`: `684450`, `surviving-the-aftermath`, `Surviving the Aftermath`, and
  `https://github.com/macgameport/1launcher/blob/main/surviving-the-aftermath/README.md`.

**The order matters** (1.4, the reverse check): the ID in `l1w_games` and the row land in one commit, the last
of the build (HB7), with every count that moves on them. The `l1w_row` arm alone can land early (HB1): nothing
counts arms.

**The shared tests.** The rule for each: where a list of two is looped, the third joins the list; where a pair is
compared, the third is compared with one of the two, and the comparison is written so that a fourth joins by one
line.

| File | The change |
|---|---|
| `common/test-launcher-parity.sh` | a third variable and `take`; rules 3 to 7, 10 and 12 loop over three; rules 1, 9, 11 and 13 `cmp` the third copy against Surviving Mars's; rule 2 compares the third against Surviving Mars's with the sed at 212 given `STA_`, 684450 and the title, and an **empty** list of kept differences; its own `WAIT_STA` line and note list; the third value at 353-354. **A new rule 14:** the seven functions of 3.4 are byte for byte Surviving Mars's. No probe of the licence wait exists for this game, so rule 8 keeps two. The mutants gain one per new comparison (5) |
| `common/test-launch-lock.sh` | the third path at 19-20 |
| `common/test-launch-feedback.sh` | the entry `...|STA|Surviving the Aftermath`, and the two names at 104 |
| `common/test-launcher-steam.sh` | the entry `...|STEAM_WINE|stop_steam` |
| `common/test-update-notice.sh` | the path at 30 |
| `common/test-wrappers.sh` | `STA_WRAPPER` at 182; the third launcher deployed and run in KT9 (the close-wrapper block before the first Wine process), WT4b and WT15; its three files at 523-524; its sign-in words at 545-547 |
| `common/test-paths.sh` | 28 and 56-58 (the names), 63 (nine), 73-74 (the nine spelled), 98-118 (the list gains this game's launcher and setup: twenty) |
| `common/test-launcher-builders.sh` | the third builder copied and run with a fixture; the counts at 64, 70, 79 and 86 |
| `common/test-make-installer-app.sh` | 207: `1:3:0` |
| `common/test-make-launcher-app.sh` | 282: the third tile, `ST` by the window's rule (`common/launcher-window.swift:1684-1693`); its place in the line is read from a run, not guessed |
| `common/mac-inventory.sh`, `common/test-mac-inventory.sh` | the app's name at 129; a third clause at 155, and 179's whole line with it |
| `common/test-bootstrap.sh` | a named case for 684450 beside the two at 194-197 |
| `cities-skylines-2/scripts/test-install.sh` | 880: `Aftermath`, 684450 and `STA_` join the words the core must not name |

**No third copy of the update-check's own test.** Each game has a `test-update-check.sh` of some 700 lines that
runs the block. This game's block is held equal to Surviving Mars's, names apart, with no line allowed to differ
(rule 2 above), so Surviving Mars's test is this block's test. The same holds for `cloud_outcome` and
`signin_outcome`, whose tests are `surviving-mars-relaunched/tools/test-cloud-outcome.sh` and
`test-signin-sync.sh`, through rule 14. If a later change makes this game's copy differ, the rule goes red, and
that is the moment a test of its own is owed.

### 3.7 The guide and the words

- **`surviving-the-aftermath/README.md`:** what it is; what the player needs (an Apple Silicon Mac, macOS as
  tested, the game on Steam, about 10 GB); the install, leading with 14unch3r's download as the guides do since
  2026-12-19, then the pasted line with 684450; the start; where the saves are, and that they travel by Steam
  Cloud; "A Steam Cloud conflict"; what is known not to work or not tried (a grown colony's frame rate, mods);
  how to remove it. One paragraph says what the installer changes in the wrapper's Wine and why, with the
  file's name, and how to put it back (`--revert`).
- **Until the release that carries the game,** the guide's first line says it is not released, and the pasted
  line it shows names `main` (`... 1launcher-install 684450 main`), which is how a live step installs. The line
  comes out, and the ref with it, in the release's commit.
- **The root `README.md`:** on `main` it is what everyone reads, so the game joins its table of games, its
  compatibility table and its layout table at the release, not before. HB7 changes one thing there: the
  roadmap's line, to "built, in testing".
- **`CHANGELOG.md`:** one entry under "Unreleased", opening with what a player will notice: a third game, and
  how it is got.
- **`CLAUDE.md`:** the layout table's row for the folder; the two folders outside the repo and the app's log;
  the tests named where `common/` lists them; the plans table's row.

### 3.8 Security

- **The link's removal** is the one command that could reach a player's own folder. Its form is fixed in 3.3,
  and HT2 holds it with a scratch home whose Documents has a file in it, and with two mutants that would empty
  that folder on a real Mac.
- **The changed file of Wine** comes from an archive pinned by sha256, is changed only when it is that one file,
  and ends as one known file. No input from the network, from the game or from the player decides the bytes.
- **The wrapper stays closed** to the Mac's other accounts: made closed by `common/make-wrapper.sh`, looked at
  and closed by setup, and by the launcher's block at every start.
- **Logs** (`cloud_log.txt`, `Player.log`) carry the Mac's account name in Windows paths, and the Paradox
  launcher's command line carries a session token. Neither is copied anywhere by this plan; the guide's "if you
  ask for help" line says to look before pasting.
- **`curl`** is not used by anything new: every download is the core's or `common/make-wrapper.sh`'s.

### 3.9 What this leaves alone

Both shipped games' launchers, installers and setups, byte for byte; `common/install-core.sh`;
`common/make-wrapper.sh`; `common/launcher-window.swift`. The two probe wrappers and what is in them. The folder
`Paradox Interactive/Surviving the Aftermath` in the Studio's own Documents (HD7).

## 4. Steps

### 4.1 Probes, before any code (each on James's word; in `probe-wr-dxmt.app`; one Steam on the account)

Outputs go to `sta-ap/` of Workers & Resources's workspace, where the investigation's are, until the build makes
this game's own workspace.

- **HP1. A real Documents folder holds.** With the game and that wrapper's Steam closed: the link is renamed
  aside (`mv Documents Documents.link-kept`: the link itself moves), a real `Documents` is made, and the one
  folder `Paradox Interactive/Surviving the Aftermath` is copied into it from the Mac's Documents, so that Steam
  finds every file it has a record of. Then Steam is started and its sign-in sync read; the game is started,
  left a minute at the menu, and closed with `WM_CLOSE`; Steam is shut down.
  **Pass:** `Documents` is still a real folder after both starts; `cloud_log.txt` names the two saves under the
  same Windows path as before and holds no conflict, no upload and no delete; the game's `settings.ini` in the
  new folder is the one it reads (its time moves, or `Player.log` names nothing missing).
  **Fail:** the folder is a link again, or Steam counts a change. Then part A is redesigned before any code.
  **After:** the probe wrapper stays with its own folder, which is the state a real install will have; the
  link kept aside goes to the Trash at the end of the build.
- **HP2. The launcher's order, by hand, three times.** Steam closed. Then: Steam started with
  `-silent -no-cef-sandbox`, its sign-in seen in `connection_log.txt`, 15 s waited, the game started directly,
  45 s at the menu, `WM_CLOSE`, the upload's line waited for, `steam.exe -shutdown`.
  **Pass, all three:** `Player.log` says "Starting the game on platform Steam" and names the Founder's Pack as
  unlocked, with no "SteamAPI_Init() failed". **Recorded:** the game's command line as `ps` gives it, and the
  seconds from sign-in to the menu. A failure at 15 s is tried at 30 and 45, and the launcher's default follows
  what was measured.
- **HP3. The pinned archive's file.** The engine's archive is fetched as the installer fetches it, its sha256
  compared with the pin, and the one file's sha256 with 1.2's stock value. No Wine is started.
  **Passed 2026-12-22,** while this plan was written: the archive is 180,784,324 bytes with the pinned sha256,
  and its `mfreadwrite.dll` is 139,264 bytes with the stock sha256 of 1.2. The download went to the Trash.

### 4.2 Build (each step ends with every test file green, and with its mutants seen red)

- **HB1. The two early lists.** `common/paths.sh` and `common/test-paths.sh` (nine lines); the `l1w_row` arm and
  `L1W_PROGRAM_STA` in `common/wrappers.sh` with a case in `common/test-wrappers.sh` that the arm answers.
  CLAUDE.md's lines for the two folders and the log.
- **HB2. `tools/fit-wrapper.sh`, `tools/mfreadwrite-shared.patch`, `tools/test-fit-wrapper.sh`** (HT1 to HT3).
- **HB3. The launcher,** and the six shared tests of 3.6 that name launchers (parity with rule 14, lock,
  feedback, Steam, update-notice, wrappers); `common/test-paths.sh`'s list gains the launcher.
- **HB4. `make-app.sh` and `tools/test-make-app.sh`** (HT6).
- **HB5. `scripts/setup.sh` and `scripts/test-setup.sh`** (HT5); `common/test-paths.sh`'s list gains setup.
- **HB6. `scripts/install.sh` and `scripts/test-install.sh`** (HT4).
- **HB7. The join, one commit:** the ID in `l1w_games`, the row in `common/games.tsv`, the guide, and every
  count of 3.6 that moves on them (builders, installer app, launcher app, inventory, bootstrap, the core's words);
  `CHANGELOG.md`; the roadmap's line; CLAUDE.md's rows. `common/test-game-contract.sh` now holds the game, with
  no change to that file.
- **HB8. The as-built header** on this plan and the investigation's status line, in the commit that ends the
  build.

### 4.3 Live steps (each on James's word; the Studio unless said)

- **HL1. An install from nothing, as a player would.** `bash install.sh 684450` from the checkout on `main`.
  It makes `wrapper-684450.app`; James signs in to Steam in the new wrapper (a new sign-in: Steam will ask for
  its code) and presses Install; setup builds the app.
  **Pass:** step 4 says the Documents folder was made and the video fix applied; the installer ends "Done.";
  14unch3r shows the game's tile with its own icon; from the tile the game starts; the intro plays; the colony
  "ballyhoo" is in the load list, come from Steam Cloud into the wrapper's own Documents; James loads it, saves,
  quits; the launcher's log says the saves were uploaded and Steam closed; nothing new is in the Mac's own
  Documents folder. **Looked at once:** fullscreen, Cmd-Tab away and back, the Dock's icon.
- **HL2. The installer again, and an update's run:** `bash install.sh 684450` a second time says every step is
  done and changes nothing; `bash surviving-the-aftermath/scripts/setup.sh --check` changes nothing.
- **HL3. A second Mac** (the MacBook): the pasted line with `main`. **Pass:** as HL1, and the save made on the
  Studio loads there.
- **HL4. An hour's play,** whenever James plays one: anything odd is noted here. Not a gate.
- **HL5. Clean-up, on James's word for each:** the folder the probes left in the Studio's Documents (HD7); the
  link kept aside by HP1; the game inside the two probe wrappers stays while Workers & Resources needs them.

**At the release that carries the game** (not this plan's): the guide's first line and its `main` come out; the
root README's three tables; `release` moves to the `v` tag as CLAUDE.md's "Releases" says.

## 5. Tests

Every new test file sets `L1_APPLICATIONS=/var/empty/...` as `common/test-paths.sh:123-135` asks, runs in a
scratch folder with a scratch `HOME`, and starts no Wine, no Steam and no network. Each mutant is applied to the
real source in a scratch copy and seen to turn its test red.

| ID | File | What it holds | Mutants (each must exit 1) |
|---|---|---|---|
| HT1 | `tools/test-fit-wrapper.sh` | Part B on fixture files of the real size whose sha256 values are given to the script by two test-only variables: stock becomes fixed, and `.l1-stock` is the stock file; fixed is left; any other file is left and the exit is 5; a link in the file's place is left, exit 5; `.l1-stock` with other bytes stops with 1 and `F` unchanged; a failed write (a folder made read-only) leaves `F` the stock file; `--revert` gives the stock file back; `--check` changes nothing in every state; the file's mode is kept | the byte written in place, not in a copy; the sha256 test after the write removed; the test of the byte before the write removed; an unknown file fixed anyway; `--check` writing; `.l1-stock` written over when it differs |
| HT2 | the same | Part A in a scratch home whose `Documents` holds one file: a link becomes a folder and **that file is still there**; a folder with a file in it is left with the file; absent is made; a link with a `remotecache.vdf` for 684450 in the prefix is left a link, with its line; a plain file in the place stops with 1; `--check` changes nothing; a parent that is a link stops with 1 | `rm -rf "$D/"` in place of the link's removal (the home's file must be seen gone); `rm -r` with no slash; the record's test removed; a real folder replaced; the test of the parent removed |
| HT3 | the same | The constants: the script's stock and fixed sha256, offset and bytes are the ones in `tools/mfreadwrite-shared.patch`'s head and in the guide's paragraph; the real constants, used on a fixture made by flipping the same byte, reject it (a fixture's sha256 is not the engine's) | a constant changed in one of the three places |
| HT4 | `scripts/test-install.sh` | The installer on the core with stubs, as Surviving Mars's: a whole transcript of an install from nothing, compared; step 4 before `core_steam` and after `core_lock`; fit's 5 goes on and setup's 5 gives `WORDS_NOFIX` as the closing line; fit's 1 stops with 1 before Steam; `--check` runs fit with `--check` and writes nothing; `game_env` exports what 3.2 lists and neither sync variable; `game_running` needs the prefix among the open files; `STA_VIA_INSTALLER=1` reaches setup; a wrapper given by `STA_WRAPPER` that is not the resolver's stops before step 7 | step 4 after Steam; fit's 5 made a stop; fit's 1 made a go-on; `--check` running fit without it; `WINEMSYNC` added to the exports; the prefix test dropped from `game_running`; `STA_VIA_INSTALLER` not passed |
| HT5 | `scripts/test-setup.sh` | Setup in a scratch tree, as Surviving Mars's: the three copies written beside and renamed; the app pointed at the state folder's launcher; fit run after `--check`'s stop and before the copies; fit's 5 carried to setup's exit after everything else is done; fit's 1 stops before any copy; the lock, the running game, the state folder's owner; the stamp for 684450 after the app; 14unch3r's three outcomes; `--mac-only`; no call of the wrapper mover; the closing of the wrapper in both forms | the app pointed at the checkout; a copy written in place; fit run under `--check` without `--check`; fit's 5 exiting before the app is built; fit's 1 passed; the stamp before the app; the lock test removed; the closing removed |
| HT6 | `tools/test-make-app.sh` | The builder: replaces only its own bundle (a Wine wrapper at the target is refused, nothing removed); the plist's `L1Role`, `L1SteamAppID` 684450, identifier and `L1Prefix`; the shim's guard matches each of the three command-line forms and does not match a shell or an editor that names the file; one alert for one failure; the progress window skipped with its reason | the identifier changed; the guard matching anywhere in the line; the bare form dropped; a foreign bundle replaced |
| HT7 | `common/test-launcher-parity.sh` | Rules 1 to 13 for three launchers, and rule 14 | one per new comparison: a byte changed in the third copy of each of the four `cmp`'d blocks; a differing line in its update-check block; a byte changed in one of rule 14's functions; a step numbered past `STEPS` in the third |
| HT8 | the other shared tests of 3.6 | each as its table row says, with the count or the entry | where the file has mutants for a launcher by number, one for the third (`common/test-launch-feedback.sh:58`, `common/test-launcher-steam.sh:76`) |
| HT9 | `common/test-game-contract.sh`, unchanged | the game's row meets the contract | its nine mutants run on the first row, as today |

**What no test here can hold,** and the live steps do: that Wine leaves the folder alone (HP1, HL1); that the
changed byte makes the videos play (seen once; HL1 again on a new wrapper); that 15 s is enough (HP2); the
sign-in and the download (HL1).

## 6. Decisions for James

Each has a recommendation, marked. None is taken yet.

- **HD1. A wrapper of its own, or Cities: Skylines II's?** This answers "one wrapper per engine, not per game"
  (James, 2026-11-30) for this game. **Recommended: its own.** The changed file of Wine would be Cities:
  Skylines II's too; a Steam left up for one game has already updated the other in the same prefix and written
  over its patched files (`cities-skylines-2/GOTCHAS.md`, 2026-11-02); the launchers' lock, the cloud wait and
  the update check are each built for one game in one prefix; and on the Studio the two do not share an engine
  at all (Cities: Skylines II runs the Wine 11.16 built here). The cost of its own: about 3 GB of Wine and
  Steam, and one more Steam sign-in.
- **HD2. The saves in the game's own wrapper, or in the Mac's Documents folder?** **Recommended: the wrapper**
  (3.3, part A). Steam Cloud carries them either way. In Documents they are easy to find and are in a Time
  Machine or iCloud copy; they are also carried by two services at once, and the installer would be writing
  into a folder of the player's own.
- **HD3. May the installer change one byte of Wine in the player's wrapper?** It is new: issue #30's changed
  `ntdll.dll` is on the Studio by hand, and no installer here has changed a file of Wine. **Recommended: yes,**
  as 3.3 part B does it: only the one known file, its original kept beside it, the meaning of the byte kept in
  the repo as a source diff, the guide saying so, and `--revert` to undo it. The other choice is black videos
  for every player.
- **HD4. Start the game directly, or through the Paradox launcher?** **Recommended: directly,** as both games
  here start. The Paradox launcher works (4d) and is one more window and one more program that can change; it is
  what Steam's own Play button opens, for anyone who wants it.
- **HD5. The names of 3.1:** the folder `surviving-the-aftermath`, the app "Surviving the Aftermath", the
  identifier `local.1launcher.game.684450`. **Recommended: as listed.** The identifier is the one that can never
  change.
- **HD6. A third copy of the launcher's shared blocks, or one shared launcher core first?** **Recommended: the
  copy.** A shared core would change both shipped launchers, which run players' games today, and is a plan of
  its own; the copies are held equal by tests. Worth asking again before the fourth game.
- **HD7. The folder the probes left in the Studio's Documents** (`Paradox Interactive/Surviving the Aftermath`:
  two saves, the settings, the Paradox launcher's database; the saves are in Steam Cloud too).
  **Recommended:** left until HL1 has shown the saves in the new wrapper, then to the Trash on your word.
- **HD8. A report to Wine** about the source reader (1.2). It would be a public post under the project's
  identity, so it is drafted for you first and is no part of this build. **Recommended:** after HL1, when the
  fix has been seen on a second wrapper.
- **HD9. A tracking issue** for this build, as #29 and #35 were for theirs. It is public the moment it is filed.
  **Recommended: yes,** opened when the build starts, its text shown to you first.
- **HD10. The probes HP1 and HP2,** each on your word: both need the probe wrapper's Steam, so the game there
  must be closed first.

## 7. Exit criteria

1. HP1 and HP2 passed (HP3 has), or the plan changed for what they found and that change checked.
2. HB1 to HB8 built; every test file green on the last commit; every mutant of section 5 seen red.
3. No byte changed in either shipped game's launcher, installer, setup or app builder (`git diff --stat` of the
   build names none of them), and both games still start on the Studio.
4. HL1 and HL2 passed on the Studio.
5. HL3 passed on the MacBook, or James has said the release does not wait for it.
6. The guide exists and says what the installer changes in Wine. CLAUDE.md, `CHANGELOG.md` and this plan's
   as-built header are true.

## 8. Rollback

- **Before the release:** nothing of this reaches a player. On a Mac of ours: the game's app and
  `wrapper-684450.app` to the Trash, the state folder to the Trash, `_update/installed/684450` removed. The
  saves are in Steam Cloud.
- **The row** can be taken out of `common/games.tsv` on `main` while no release carries it, with the ID out of
  `l1w_games` in the same commit. Once a release carries it, it is never removed (CLAUDE.md): a game that must
  go is then said to be withdrawn in its guide, and its installer made to say so.
- **The video fix alone:** `bash tools/fit-wrapper.sh <wrapper> --revert` puts Wine's own file back; the game
  plays with black videos.
- **The Documents folder alone:** with the game and its Steam closed and the saves uploaded, the folder is moved
  aside; Wine makes its link again at the next start (1.3), and Steam pulls the saves through it.
- **The shared tests:** each change is an added entry; reverting the commit gives the two-game form back.

## Review log

Not yet checked.

Key paths: `common/install-core.sh`, `common/wrappers.sh`, `common/paths.sh`, `common/games.tsv`,
`common/make-wrapper.sh`, `common/test-game-contract.sh`, `common/test-launcher-parity.sh`,
`common/test-launch-lock.sh`, `common/test-launch-feedback.sh`, `common/test-launcher-steam.sh`,
`common/test-update-notice.sh`, `common/test-wrappers.sh`, `common/test-paths.sh`,
`common/test-launcher-builders.sh`, `common/test-make-installer-app.sh`, `common/test-make-launcher-app.sh`,
`common/mac-inventory.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`surviving-mars-relaunched/make-app.sh`, `surviving-mars-relaunched/scripts/install.sh`,
`surviving-mars-relaunched/scripts/setup.sh`, `cities-skylines-2/scripts/install.sh`.
