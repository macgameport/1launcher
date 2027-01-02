# Surviving the Aftermath: the plan to build its installer, launcher and app

**Released in `v0.6.0` on 2026-12-30** (the tag names `40389e9`; `release` moved there the same day on James's word, "Yes, move release"; 4.3, "The release prepared", has the sitting's record). **#36 closed 2026-12-30** on James's word ("Post and close"), with a comment that names the build's, the live steps' and the release's commits (issuecomment-8231407332); all three games had been started on the Studio after the update first (`signed-app.md`, SL5). Left: `launcher-first-install.md`'s LFL6, HD7 and HD8. **Cleared 2026-12-30** on his word ("Trash them"), the release being out and recorded: every folder 4.3 names as kept (`hl1-20261223`, `hl2-20261228`, `hl3-20261228`, `release-v060-prep`, `release-v060` with the log of the published line's first run, and the trial image in `signed/v0.0.12`) is in the Trash; what 4.3 quotes from them is all that is left of them. The signed `v0.6.0` image stays in `signed/v0.6.0/`.

**Status: check-it'd 2026-12-22 — build-ready-with-fixes (pass 1), the fixes folded the same day and the fold
re-checked ("Review corrections" below). No code yet. HP4 passed on 2026-12-22 (4.1), so part A of 3.3 stands.
The decisions HD1 to HD11 are taken, each as recommended (James, 2026-12-22: "Take them. They look
reasonable"). All four probes have passed (HP3, HP4, HP1 and HP2, 2026-12-22; 4.1): the build can start
with HB1. The build began on 2026-12-22 on James's word ("Open it and start"); what is built is in the header below.
HB7, the row, was made on 2026-12-23 on his word ("Do HB7"): from that commit every move of `release` is refused
until the guide's first line is taken out (3.7, HD11). The build ended the same day (HB8). **HL1 passed on the Studio** (run on his word, "Now", on 2026-12-23, 2026-12-26 and 2026-12-27; the last line, the intro, on his word of 2026-12-27: "Intro played"; 4.3, "HL1's record"). HL2 passed there on 2026-12-28 (his word: "I quit, run HL2"). HL3 ran on the MacBook on 2026-12-29 and three of its lines were never read (4.3); James, 2026-12-30: "the release does not wait for them", so exit criterion 5 is met and the release that carries the game is next, on his word.** It follows the investigation, `docs/plans/surviving-the-aftermath.md`, whose
probes passed on Wine 11 with DXMT on 2026-12-22 (its section 4d). Tracking issue: #36 (HD9). Commits go to
`main` (CLAUDE.md, "Branches: only when required"). Written on Fable 5.2.

> **🔧 As-built (2026-12-23):** built, not released; tracking issue #36. HB1 (`adf66dc`), HB2 (`ee29220`), HB3 (`3c1fcfe`),
> HB4 (`3d58ffd`), HB5 (`ad16494`), HB6 (`29278a9`), HB7 (`2416447`), and HB8, this header's last change. **Of the live steps HL1 and HL2 have passed,
> on the Studio (HL1 2026-12-23 to 2026-12-27, HL2 2026-12-28; their records are in 4.3). HL3 ran on 2026-12-29; three of its lines were never read, and the release does not wait for them (James, 2026-12-30; 4.3).** Every test file ended 0 on HB1's commit (54 files), on HB4's (56), on HB6's (58), and on HB7's tree as staged, before its commit (58; this sentence was added after that run). **HB2's check of the source diff by hand** (3.3): `dlls/mfreadwrite/reader.c` fetched
> from `https://gitlab.winehq.org/wine/wine/-/raw/wine-11.0/dlls/mfreadwrite/reader.c` (3,240 lines, sha256
> `a3a058096b5d87e3c9f220fb8793b3fdee0f910582434c36fefd4840e9dc8a5c`); in a folder holding it at that path,
> `patch -p1 --dry-run < tools/mfreadwrite-shared.patch` printed `patching file 'dlls/mfreadwrite/reader.c'`
> and ended 0, and the file after a real `patch -p1` was equal (`cmp`) to the fetched one with line 1957's
> second value made 1. `tools/test-fit-wrapper.sh`: 66 cases, and a 67th with `L1_STA_STOCK_DLL` given the
> engine's own file (the real constants give the fixed sha256); its 20 mutants each seen red.
> Deviations: `--video-fix-on` on a wrapper whose Wine is not the pinned one removes the note and still ends 5;
> the test swaps the two sha256 values with `perl`, as its mutants are applied, not with `sed`; mutant 17 writes
> the key after the link is removed (the plan says after the folder: the same order seen one line earlier).
> **HB3:** `launch-aftermath.sh` is 480 lines (the plan's scratch copy had 515: this one's head is shorter); it
> was cut from Surviving Mars's by line number, each cut line asserted first. `common/test-launcher-parity.sh`
> holds 136 checks (the plan's scratch build had 140) and 48 mutants, the seven new ones 42 to 48, each seen
> red; `common/test-wrappers.sh` 144 checks, with mutants 63 to 66 for the third launcher seen red beside
> Surviving Mars's four; the feedback, Steam, lock and update-notice tests 183, 44, 32 and 62 checks.
> The launcher has not been run against a real wrapper: that is HL1. (It was, on 2026-12-23: 4.3.)
> **HB4:** `make-app.sh` is Surviving Mars's with the names of 3.1; its shim holds `PREFIX=` (the value of
> `L1Prefix`) where that one holds `GAME_EXE=`, and reads no command line. `tools/test-make-app.sh`: 61 checks
> and 20 mutants, each seen red (18 to 20 are this game's: the identifier, the prefix test dropped, the guard
> asked with no prefix); "a foreign bundle replaced" is mutant 12, as in Surviving Mars's test.
> **HB5:** `scripts/setup.sh` is Surviving Mars's with 3.5's differences, 324 lines. `scripts/test-setup.sh`: 144
> checks and 46 mutants, each seen red (39 to 46 are fit's and the running game's); once it runs the real
> `tools/fit-wrapper.sh` on a fixture wrapper, after which a look finds nothing in the wrapper to close.
> Deviations and choices: the copy of `fit-wrapper.sh` goes to the state folder's `tools/`; for a macOS from 14
> to 26 the caution names DXMT's minimum; the stop on fit's 3 says to quit what fit's line names; the line that
> unsets `STA_WRAPPER` under the installer is kept as Surviving Mars has it, though with no rename nothing in
> this game depends on it. The first run of the mutants left one green (42, the running game asked for with no
> wrapper: under `set -u` the unset prefix made the test fail quietly instead of matching); the case now gives
> the caller's own `WINEPREFIX`, and the mutant is red.
> **HB6:** `scripts/install.sh` on the shared core, 3.2's settings and seven steps. `scripts/test-install.sh` is
> written for this game (Surviving Mars's is half about D3DMetal): 69 checks and 15 mutants, each seen red; the
> whole transcript of an install from nothing is compared; HT3's third leg is there; and once the installer runs
> the real setup, fit and app builder in a second scratch copy. Choices the plan does not spell: one line is
> said when an unmarked wrapper that holds the game is passed over; fit's 2 at step 4 has words of its own; step
> 4 tests that `fit-wrapper.sh` is there (exit 4) before it runs it. Under the installer fit's `>>` line is said
> three times: at step 4, where setup runs fit again, and last by setup. What the core does for every game
> (Steam's start, the download, the install's lock) is left to the other two games' tests. **The contract, tried
> ahead of HB7** in a scratch copy of the tree with the row and the ID added: `common/test-game-contract.sh`
> failed only on the guide, which HB7 writes.
> **HB7** (2026-12-23, on James's word: "Do HB7"): the ID in `l1w_games`, the row in `common/games.tsv`, the guide
> `surviving-the-aftermath/README.md` with its first line, the seventh question, 3.6's rows, `CHANGELOG.md`, the
> roadmap's line and CLAUDE.md's rows, in one commit. **The seventh question as built** (`guides` in
> `common/check-release-move.sh`): it reads the table and each guide from the commit, never from the checkout;
> a commit with no table is not asked; and, beyond the plan's words, a row whose address is not under this
> repository's `blob/main/`, or names no file of the commit, fails too (a guide that cannot be read cannot be
> seen to be released). `common/test-check-release-move.sh`: 44 checks, and five new mutants, 21 to 25 (the
> question not asked; a guide with the line passed; a row with no file passed; the checkout's guide read; only
> the first row asked), all 25 seen red. `common/test-launcher-builders.sh` runs the third builder and gained
> mutants 3 and 4 for it; `common/test-bootstrap.sh` has the named case for 684450 with the ref `main`;
> `common/test-game-contract.sh` holds the game unchanged. The guide's "what works" is what the probes
> measured on 2026-12-22, said as such; it gives no line to paste. **Not done by HB7, as 3.7 says:** the root
> README's tables of games, which wait for the release.
> **2026-12-31, the Studio, after the release: the first download through this game's "Update first".** James added
> the game's DLC to his account ("i added the dlc for sta") and started the game from its app. Steam's record for
> the game showed the same build number as installed and as target (20299819) with about 360 MB to download
> (`StateFlags` 1044), so the launcher asked, in the words "Steam has a game update waiting (installed build
> 20299819)"; he chose Update first. The log: "Updating the game through Steam (installed build 20299819)…",
> "Game updated to build 20299819.", "[5/5] Starting Surviving the Aftermath…". Afterwards the record read
> `StateFlags` 4 with nothing to download, five more depots installed (1766280, 1803780, 1803781, 1803782,
> 2146190) and five more folders in the game's `DLC` folder. So the update block that was taken from Surviving
> Mars and "not measured on this game" has now run once here, for added DLC, where the build number does not
> change and the launcher's words call it a game update. **James, the same night: "played several turms,sta rums
> well".** The guide says so since then: a line under "What has been seen to work", a line under "The start" for
> the question a player sees after buying DLC, and the "Not tried" line now says one Mac, and that what each
> DLC adds was not checked one by one.
> **Verify against:** `surviving-the-aftermath/launch-aftermath.sh`, `surviving-the-aftermath/make-app.sh`, `surviving-the-aftermath/scripts/setup.sh`, `surviving-the-aftermath/scripts/install.sh`, `surviving-the-aftermath/README.md`, `common/check-release-move.sh` (`guides`), `common/games.tsv`, `surviving-the-aftermath/tools/fit-wrapper.sh`, `tools/mfreadwrite-shared.patch`,
> `tools/test-fit-wrapper.sh`, `common/paths.sh`, `common/wrappers.sh` (`l1w_row`).

## 0. What is asked, in one paragraph

Make Surviving the Aftermath (Steam app 684450) the third game of this repo: a folder
`surviving-the-aftermath/` with an installer on the shared core, a launcher, the game's app and a guide, so that
a player with the game on Steam gets it from 14unch3r or the pasted line as the two games here are got. The game
needs no change to its own files. It needs two things of its wrapper: a Documents folder of its own (3.3, part
A) and one changed byte in one file of Wine, which makes its videos play (3.3, part B). Much of the work is not
in the game's folder: fourteen test files and two scripts outside it are written for exactly two games (1.5,
3.6).

**Not in this plan:** a release (the row reaches players only when `release` moves to a `v` tag, on James's
word); the frame rate in a grown colony (AP7 of the investigation: there is no grown colony yet); a report of the
video fault to Wine (offered in 6, HD8); Workers & Resources.

## 1. What is true now (read or measured, and which)

Verified against `1925dcc`.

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
  Aftermath/SaveGames`. Valve's documentation names the root: `WinMyDocuments`, the Windows Documents folder. It
  uploaded both saves 12 s after the game's end (4d). Steam's `cloud_log.txt` writes this game's lines as
  `[AppID 684450] ...` (counted in both probe wrappers' logs: "Upload complete, result OK", "Starting sync",
  "Eval complete", "Need to upload file"), the forms the Surviving Mars launcher's `cloud_outcome` and
  `signin_outcome` read by `$SteamAppId` (`surviving-mars-relaunched/launch-relaunched.sh:365-387`). Steam also
  writes a file `steam_autocloud.vdf` into the saves' folder; it is Steam's own and is no save.
- **What Steam does with a save it has a record of and does not find on the Mac is not documented** (Valve's
  page says only that files "created, modified, deleted" are sent after the game exits). This plan takes the
  careful reading: a missing recorded file may be counted as deleted, and the deletion sent to the cloud.
- **The Paradox launcher:** its Play starts the game (4d). Nothing of ours needs it. It gives the game two
  options, `--pdx-launcher-session-token` and `--paradox-account-userid`, each with a value that must never be
  copied into a record (3.8).
- **The game's files:** build 20299819, version 1.25.0.2775, 3.3 GB on disk, 1.87 GB to download (4a); the
  folder is `Surviving the Aftermath` and its root holds `Aftermath64.exe` and a `steam_appid.txt` that reads
  684450 (measured in the probe wrapper for this plan, 2026-12-22). The game's log is `Player.log` under
  `drive_c/users/Wineskin/AppData/LocalLow/Iceflake Studios/Surviving the Aftermath/` (the same); it holds the
  player's Steam ID in one line of its own.
- **The game's command line when started directly** is the file's own path on the Mac, in the prefix, ending
  at `Aftermath64.exe` with nothing after it (HP2, four starts). Started by the Paradox launcher it begins with
  the bare name `Aftermath64.exe`.

### 1.2 The videos, and the one byte (measured 2026-12-22; Wine's source read at tag `wine-11.0`)

- **The fault** (investigation, 4d): Wine's source reader copies each video frame into textures of its own
  allocator. That allocator's textures are not shared ones, DXMT then gives the game no handle to them, and the
  intro and the menu's background stay black. In a ten-minute session `Player.log` held 3,039 such lines among
  6,296, in 178 KB: black videos, and no harm beyond them.
- **The cure, in Wine's source** (`dlls/mfreadwrite/reader.c:1954-1972`,
  `source_reader_create_sample_allocator_attributes`): line 1957 is `UINT32 shared = 0, shared_without_mutex =
  0;`; lines 1963-1964 read both values from the reader's own attributes, each read changing its value only when
  the attribute is there; lines 1966-1969 set `MF_SA_D3D11_SHARED_WITHOUT_MUTEX` on the allocator when
  `shared_without_mutex` is set, else `MF_SA_D3D11_SHARED` when `shared` is. The cure starts
  `shared_without_mutex` at 1. A reader that sets that attribute itself, to either value, is unchanged. A reader
  that sets only `MF_SA_D3D11_SHARED` used to get that flag and now gets the other. A reader that sets neither,
  as this game's does by what was seen, now gets shared textures.
- **In the compiled file it is one byte:** file offset `0x2c48` (11336, counted from 0), `00` to `01`, the first
  byte of the value in `mov dword ptr [rsp+0x58], 0` at `0x180002c44`. The instruction before it sets `shared`
  the same way at `[rsp+0x50]`; the two calls that follow read the two attributes named above (their GUIDs are
  at `0x18000f060` and `0x18000f070`). Read from the file by two reviewers, independently.
- **The file is one known file.** HP3, run on 2026-12-22: the pinned archive
  (`WS12Wine11.0_DXMT-v0.80.tar.7z`, 180,784,324 bytes, sha256 `afdaab97...4dced0`) was fetched as the installer
  fetches it, and its `wswine.bundle/lib/wine/x86_64-windows/mfreadwrite.dll` is 139,264 bytes with sha256
  `7a12ec06d72cb923e0c22dc24baa4d187a030302f61515988b2682beb54f20e4`: the probe wrapper's file before the
  change. With the byte changed its sha256 is
  `bd82419404e9c9334b642ad5ccf3d2f42c8fda568ad3d0544119cb24c598298f`.
- **Wine loads this file from its own `lib` folder** (`dlls/ntdll/unix/loader.c:1375-1416`: a builtin found in
  `system32` sends the loader to the copy in the `lib` folder). The copy in the prefix's `windows/system32` is
  still the unchanged one in the probe wrapper, and the videos play. A prefix update writes into `system32` only
  and reads the `lib` file.
- **Nothing checks the file:** its PE checksum is 0, the loader hashes nothing, and macOS checks no PE file. The
  wrappers are signed ad hoc with no sealed resources (`docs/plans/wrapper-opened-directly.md`, 1.1).
- **A second file with Wine's builtin mark must not lie in that `lib` folder.** At a prefix update Wine takes
  every such file there (`dlls/setupapi/fakedll.c:1012-1045`), copies it to `system32` and registers it; a kept
  copy of the original, named after it, would register the reader's class to the unchanged code. So no copy of
  the original is kept there (3.3, part B).
- **Seen with the change:** the intro and the menu's background, in the right colours (James; one capture), and
  no "null handle" line in the log. One evening, one Mac.

### 1.3 Documents (measured 2026-12-22; Wine's rule read at tag `wine-11.0`; the wrapper's program read from
its compiled file)

- **In every wrapper on the Studio, `drive_c/users/Wineskin/Documents` is a link to the Mac's own Documents
  folder:** the two probe wrappers (the investigation) and the three real ones (listed for this plan). `Desktop`,
  `Downloads`, `Music`, `Pictures` and `Videos` are links too.
- **So this game's saves and settings would lie in `~/Documents/Paradox Interactive/Surviving the Aftermath`,**
  where the probes' files are now. On a Mac that keeps Documents in iCloud Drive two services then carry the
  saves, and iCloud is known here to leave an older copy with " 2" in its name after a quick rewrite. The two
  games here keep their saves elsewhere in the prefix.
- **Wine makes that link only when nothing is at the path.** `SHGetFolderPathAndSubDirW` goes no further when
  the path exists (`dlls/shell32/shellpath.c:3019`, `if (PathFileExistsW(szBuildPath)) goto end;`), and only
  below that line calls `_SHCreateSymbolicLink` (`:3032-3033`). A prefix update asks through the same guarded
  path (`:3148`, `:3161`), and Wine 11.0 has no pass that links without asking. So a real folder stays, empty or
  not; an absent one is linked again at the next asking that may create. The path asked is the registry's
  `Personal` value, by default `%USERPROFILE%\Documents`, which is what the wrappers show. Measured by HP1 on
  2026-12-22 (4.1): the folder held through four starts of Steam and of the game.
- **The wrapper template's own program does not ask first.** Its `createWrapperHomeFolder:withSymlinkTo:`,
  read from the compiled `wineskinlauncher` of the pinned template (version `3.0.6_2`), sends `removeItemAtPath:`
  to the path and then makes the link, whenever a link target is given; with none it only makes a missing folder.
  Its names are `Documents`, `Desktop`, `Downloads`, `Videos`, `Music`, `Pictures`. A target is given when the
  wrapper's `Info.plist` has `Symlinks In User Folder` at 1, which it has in a wrapper `common/make-wrapper.sh`
  made (read in the probe wrapper). The public source of a later version has the same shape
  (`WineskinLauncherAppDelegate.m`, `setUserFolders:`). **So with that key at 1, a start of the wrapper's own
  program would remove a real Documents folder with everything in it.** Our launchers never start that program:
  they start Wine itself. A player who opens the wrapper directly, and from Wineskin's window runs a program,
  does (`docs/plans/wrapper-opened-directly.md`). **Measured by HP4 on 2026-12-22 (4.1):** with the key at 1 one
  start deleted a real Documents folder and the file in it; with the key at 0 both stayed.
- **The installer already removes the same six links in one case,** in the form this plan reuses:
  `[ -L "$p" ] && rm -f -- "$p"` (`common/make-wrapper.sh:210-214`, held by three mutants and a fixture of a
  real Documents in `common/test-make-wrapper.sh`). It does so only when it had to end the template's program
  itself (`:208`); its comment says the program removes them itself after its wait otherwise. Wine makes them
  again at its next asking.
- **Not known:** whether macOS asks the player for access to Documents when the game first writes there from
  its app (Apple documents a question at an app's first access to a file there; which app a Wine process started
  by our shim counts as is not documented). With a folder of the wrapper's own the question cannot come.

### 1.4 What the shared installer asks of a game (read)

- **The settings** `common/install-core.sh:23-24` lists (`GAME_TITLE GAME_APPID GAME_DIR GAME_EXE WRAPPER_VAR
  STEPS NEED_GB ENGINE_URL ENGINE_BYTES ENGINE_SHA WORDS_NEED WORDS_SPACE WORDS_WINE WORDS_DOWNLOAD WORDS_DONE
  TOOLS_PART STEAM_ARGS SETUP`), and the functions at `:27` (`game_wrapper`, `game_env`, `game_running`,
  `tools_ok`, `words_play`). `TOOLS_PART` is words only, used in two messages.
- **The stages,** in order (`:3-4`): `core_begin`, `core_mac`, `core_tools`, `core_space`, `core_wine`,
  `core_lock`, `core_steam`, `core_game`, then the game's setup and `core_after_setup`. A game puts stages of its
  own between them (`:5-7`): Surviving Mars's step 4 stands between `core_lock` and `core_steam`
  (`surviving-mars-relaunched/scripts/install.sh:172-209`), and waits until nothing of Wine holds the wrapper
  before it changes a file of its Wine (`:177-189`).
- **Exit 5 has one meaning everywhere:** "finished, but a Mac fix is not out yet for this build of the game"
  (`common/install-core.sh:10-11`, `common/update-games.sh:143`, `common/updates.sh:588`). This game does not
  use it (3.5).
- **`common/test-game-contract.sh`** holds, for every row of `common/games.tsv`: four fields (the ID
  `^[1-9][0-9]{0,9}$`, the folder `^[a-z0-9][a-z0-9-]*$`, the guide an address under
  `https://github.com/macgameport/1launcher/blob/main/` that names a file of the tree); the folder with
  `scripts/install.sh` and `scripts/setup.sh`, which parse; every setting set, each at the start of a line of its
  own; `GAME_APPID` and `GAME_TITLE` equal to the row; exactly one line that reads `common/install-core.sh`;
  `WORDS_NEED` and `NEED_GB` as plain literals; the exit codes in the installer's header in the form
  `exit 0 = … 1 = … 2 = … 3 = … 4 = `; `l1w_row game <ID>` and the ID in `l1w_games`; in setup, outside
  comments, one `l1w_close_say "$WRAPPER" --check)` and one `l1w_close_say "$WRAPPER")`; **one** script in the
  folder that is no test and holds the find-wrapper block, with both close-wrapper markers once; every terminal
  read with `-t 0` in reach, and a line `# Terminal questions: <n>` in the installer and in setup even when n is
  0. And the reverse: every ID of `l1w_games` has a row.

### 1.5 Where the repo is written for two games (surveyed 2026-12-22; the red and green below were then
measured in two scratch copies with a third row and a third launcher)

**Red as soon as the row and the ID land** (measured):

| File | Line | What it holds |
|---|---|---|
| `common/test-launcher-builders.sh` | 86 (and 64, 70, 79) | `"2 of 2"`: each line of `games.tsv` has its game in the window's list |
| `common/test-make-installer-app.sh` | 207 | `"1:2:0"`: the count of folders in the table |
| `common/test-make-launcher-app.sh` | 282 | the tiles' letters; with the row it prints `icon=initials:CS icon=initials:SM icon=initials:ST ` |

**Red when the file they hold is edited:**

| File | Line | What it holds |
|---|---|---|
| `common/test-paths.sh` | 28, 63, 73-74 | "seven KEY=value lines", and the seven spelled out |
| `common/test-paths.sh` | 99-118 | the exact list of eighteen tracked files that spell a folder of the project outside a comment; it reads the list with `git grep`, so a new file counts from the commit that tracks it |
| `common/test-mac-inventory.sh` | 179 | a whole line of `common/mac-inventory.sh:155`, to its end |

**Green, and not covering a third launcher** (each names the two launchers by path):

| File | Lines | Form |
|---|---|---|
| `common/test-launcher-parity.sh` | 91, 97-100, 212, 259-292, 336, 353-354 | two variables, `CS2` and `SM`; rules 1, 2, 9, 11 and 13 compare the pair, the others loop over a list of two; line 336 is a check of one launcher (the cloud warning through `_alert`) |
| `common/test-launch-lock.sh` | 19-20 | a list of three files: the two launchers and the core |
| `common/test-launch-feedback.sh` | 42-43, 104 | `GAMES=(path\|PREFIX\|title ...)`, and the `_QUIET`/`_PANEL` names |
| `common/test-launcher-steam.sh` | 48-49 | `GAMES=(path\|wine variable\|inline or stop_steam ...)`; the `stop_steam` form is found by its two marker lines |
| `common/test-update-notice.sh` | 30, 192 | `GAMES=(...)`, and a loop `for g in 1 2 1` |
| `common/test-wrappers.sh` | 82-84, 154, 182, 444-496, 523-527, 544-549 | the two launchers deployed and run by name (KT9, WT4b, WT15, OT15); 523-524 is a list of three files a game: its launcher, its setup, its guide |

**Generic, nothing to add** (each read): the root `install.sh`, `common/update-games.sh`,
`common/move-wrappers.sh` (it loops over `l1w_games`), `common/make-installer-app.sh`,
`common/make-launcher-app.sh`, `common/install-launcher.sh`, `common/launcher-window.swift` (it names no game),
`common/updates.sh`, `common/test-bootstrap.sh` (its named cases are per ID, and a third is optional),
`common/test-game-contract.sh` itself, and four tests that name both games only as fixtures of their own:
`common/test-launcher-window.sh`, `common/test-update-games.sh`, `common/test-move-wrappers.sh`,
`common/test-updates.sh`.

**Two smaller facts the build must respect:**
- `common/test-make-installer-app.sh:225-229` wants every pasted `install.sh)"` line of three documents (the
  root `README.md` and Cities: Skylines II's `README.md` and `INSTALL.md`) to name 949230. So this game's pasted
  line is never written into the root README.
- The shared blocks' opening lines say "the same in both launchers"
  (`surviving-mars-relaunched/launch-relaunched.sh:78`, `:118`, `:190`, `:253`). They are part of the compared
  bytes, so the third copy carries the same words, and no shipped launcher changes for it.

**There is no runner:** the suite is every `test-*.sh`, 54 files today (26 in `common/`, 14 and 14 in the games).

### 1.6 Sizes (measured in the probe wrapper for this plan, 2026-12-22)

Wine 802 MB; the prefix's `windows` 322 MB; Steam with its updates about 2 GB; the game 3.3 GB; the download
1.87 GB, which Steam holds beside the game while it unpacks. About 8.5 GB at the most, 6.5 GB when done.

### 1.7 Not known

- Whether 15 s is enough after a sign-in that asks for a code or a password: HP2's four sign-ins were by the
  saved one, in 4 to 10 s.
- Whether the run's log of a direct start holds the Steam ID (HL1 counts it).
- The window: fullscreen, a second display, Cmd-Tab, the Dock. Seen working once on the Studio, not examined.
- A long session, a grown colony, a mod, and Steam's own Play button.
- Whether Windows itself copies the frames where Wine does, and so what the right fix in Wine is; and whether
  the game makes its reader through the class the registry names or through the library's own functions.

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
6. No byte changes in either shipped game's launcher, installer, setup or app builder. Of the shared files a
   player of those games has, two gain an entry and nothing else: `common/wrappers.sh` (deployed beside each
   launcher) and `common/paths.sh`.

**Not wanted**
- No change to the game's own files. No patch scripts.
- No Wine built by this project, and no Wine file kept in the repo: the installer changes the player's own copy,
  from a known file to a known file.
- No shared launcher core. Three copies of the shared blocks, held equal by tests, as two are today (HD6).
- No second game in this wrapper (HD1), and no change to a wrapper that is not marked as this game's.
- Nothing reads or writes below the Mac's own Documents folder (3.3, part A).

## 3. The design

### 3.1 Names (each a label but the ID; HD5)

| What | Name |
|---|---|
| The folder | `surviving-the-aftermath/` |
| The variables' prefix | `STA_` (`STA_WRAPPER`, `STA_STATE`, `STA_WORK`, `STA_APP`, `STA_SCRIPT`, `STA_QUIET`, `STA_PANEL`, `STA_LICENCE_WAIT`, `STA_UPDATE*`, `STA_VIA_INSTALLER`) |
| The wrapper | `~/Applications/wrapper-684450.app`, by `l1w_name` (`common/wrappers.sh:147-154`) |
| The game's app | `~/Applications/Surviving the Aftermath.app`; bundle identifier `local.1launcher.game.684450`, which never changes once built |
| The launcher | `surviving-the-aftermath/launch-aftermath.sh` |
| The state folder | `~/Library/Application Support/1launcher/surviving-the-aftermath/` (the deployed launcher, `wrappers.sh`, `tools/fit-wrapper.sh`, `update-dir`, `runs/`) |
| The workspace | `~/Library/Developer/1launcher/surviving-the-aftermath/` (probes' and live steps' outputs; nothing a player has) |
| The app's log | `~/Library/Logs/surviving-the-aftermath-launcher.log`, beside the two games' own |
| The guide | `surviving-the-aftermath/README.md` |

The state folder and the workspace are of the two kinds CLAUDE.md already names for every game. The app's log is
in a folder CLAUDE.md does not name yet, for any game. All three are HD5's, and the build writes their lines
into CLAUDE.md and `common/paths.sh` (HB1).

### 3.2 The installer, `surviving-the-aftermath/scripts/install.sh`

Written as `surviving-mars-relaunched/scripts/install.sh` is, on the shared core. Seven steps.

**Settings,** one at the start of each line, as the contract asks:
```
GAME_TITLE="Surviving the Aftermath"
GAME_APPID=684450
GAME_DIR="Surviving the Aftermath"
GAME_EXE="Aftermath64.exe"
WRAPPER_VAR=STA_WRAPPER
STEPS=7
NEED_GB=10
ENGINE_URL=   (the value of cities-skylines-2/scripts/install.sh:36)
ENGINE_BYTES=180784324
ENGINE_SHA=afdaab97e84ec7064b8fddf47192c95b18b8bbb9cc3aa4d81060a57d7b4dced0
WORDS_NEED="about 10 GB free, and time for a download of about 2 GB"
WORDS_SPACE="The game takes about 3.5 GB, and Wine and Steam about 3 GB more."
WORDS_WINE="about 235 MB"
WORDS_DOWNLOAD="The download is about 2 GB."
WORDS_DONE="Surviving the Aftermath, or 14unch3r"
TOOLS_PART=swiftc
STEAM_ARGS="-no-cef-sandbox"
SETUP="$HERE/setup.sh"
```
`TAKES_DESKTOP` and `WORDS_NOFIX` are not set. The engine's pin is this game's own, though equal to Cities:
Skylines II's today: a new pin for one game must not move the other. This game's video fix is tied to its pin,
and a test holds the tie (HT3).

**Functions.**
- `game_running`: Cities: Skylines II's form (`cities-skylines-2/scripts/install.sh:51`), which holds for every
  command line the game was seen with: `pgrep -f 'Aftermath64\.exe'`, and of those the ones whose open files
  name the prefix, matched as a fixed string with its closing slash (`lsof -p … | grep -qF "$WINEPREFIX/"`; that game's own line has `grep -q "$WINEPREFIX"`). The same function, byte for byte, is in the launcher
  and in setup, and the app's shim makes the same test (3.5). Nothing prints a command line.
- `game_env`: the probe's exports, which are what was measured: `WINEPREFIX`, `PATH`,
  `DYLD_FALLBACK_LIBRARY_PATH`, `WINEDEBUG=fixme-all`,
  `WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"`, the three
  `Steam*Id=684450`, and `WINE="$SS/wine/bin/wine64"`. No `WINEESYNC`, `WINEMSYNC` or `D3DMETAL`: those are the
  other engine's.
- `tools_ok() { xcrun -f swiftc > /dev/null 2>&1; }`: what this game uses of Apple's tools is the compiler, for
  the app's progress window and for 14unch3r, and `python3` for the app's icon. The core calls it only when the
  tools' folder is set (`common/install-core.sh:384-385`).
- `words_play`: Surviving Mars's sentence.
- `game_wrapper`: the resolver's choice **when it is marked as this game's** (`l1w_marked "$w" game 684450`)
  or was given by `STA_WRAPPER`; else the path of a wrapper to be made, `l1w_name game 684450`. The resolver's
  last step finds an app in `~/Applications` that holds the game's program and carries no marker
  (`common/wrappers.sh:133-142`): a wrapper someone made with other tools. This installer does not take it; it
  makes its own beside it, and from then on the marked one is what the resolver finds (its step 2 comes first).
  `l1w_incomplete` returns 1 for a game with no old name (`:156-163`); the call is kept so that the installers
  read alike.
- The installer's copies of the launcher's functions are held equal to the launcher's by its test, as both
  games' are.

**The steps.**

| Step | Stage | Notes |
|---|---|---|
| 1 | `core_mac 1` | setup's `--mac-only` (3.5) |
| 2 | `core_tools 2`, then `core_space` | |
| 3 | `core_wine 3` | makes `wrapper-684450.app`, marked and closed |
| | `core_lock` | |
| 4 | "This game's place in the wrapper" | `tools/fit-wrapper.sh "$W"` (3.3). Its exit 0: go on. 5: go on (its line is printed, and setup says it again at the end). 3: its line, and the installer stops with 3. Anything else: stop with 1 |
| 5 | `core_steam 5` | |
| 6 | `core_game 6` | the player signs in and presses Install |
| 7 | "The game's app" | setup, then `core_after_setup`, as Surviving Mars's lines 214-241 |

- **Step 4 stands before Steam's first start on purpose:** Steam writes the cloud's saves into Documents, so the
  folder is the wrapper's own before anything can be written through the link.
- **A wrapper given by `STA_WRAPPER` that is not marked as this game's is not changed:** fit refuses it with 2
  (3.3), and step 4 then stops with 1, before Steam. Surviving Mars's later stop for a given wrapper that is not
  the resolver's (its lines 218-226) is kept as it is.
- **Under `--check`:** with no wrapper yet, steps 4 to 7 are said as "would", as Surviving Mars's lines 163-169
  say theirs; with a wrapper, fit runs with `--check`, its lines are said, and the installer goes on to the end
  of its report and exits 0 whatever fit's code was (the header's rule: `--check` exits 0 after its report).
- **The list of the installer's own files** that must be there (Surviving Mars's lines 228-231) holds
  `tools/fit-wrapper.sh`.

**Exit codes:** the core's 0 to 4. **Terminal questions: 0** of its own (the core has one); the line is there.

### 3.3 `surviving-the-aftermath/tools/fit-wrapper.sh`

```
bash tools/fit-wrapper.sh <wrapper.app>                  each part, skipped when it is in place
bash tools/fit-wrapper.sh <wrapper.app> --check          says what a run would do; changes nothing
bash tools/fit-wrapper.sh <wrapper.app> --video-fix-off  puts Wine's own byte back, and leaves a note so that later runs leave it
bash tools/fit-wrapper.sh <wrapper.app> --video-fix-on   takes the note away and applies the fix
exit 0 = everything in place; 1 = failed, said why, each part whole or untouched; 2 = a wrong option, or not this game's
wrapper: nothing changed; 3 = a change is needed and something of Wine holds the wrapper: nothing changed;
5 = everything else in place, and the video fix does not fit this wrapper's Wine (one line that starts ">> ")
```
With `--check` the exit code is the one a run would end with, 1 apart (a check cannot fail a write).

It needs `plutil`, `shasum`, `dd`, `od`, `cp`, `mv`, `rm`, `mkdir`, `mktemp`, `stat`, `pgrep`, `lsof`, `tr`:
each is part of macOS itself (`shasum` is a Perl script, and `/usr/bin/perl` is too; read from the files on
macOS 27, not seen on a Mac without Apple's tools; `common/fetch.sh` already leans on `shasum` and `stat` before
the tools are there). No Python. It starts nothing of Wine. It is run by the installer's step 4 and by setup
(3.5), never by the launcher. It has no `set -x`, and no line of it prints a path under Steam's `userdata`.
It sets `umask 077` first, so that the note and every copy it makes are closed. **It reads no other file of
the repo:** it is deployed alone into the state folder's `tools/`, so the few lines that read and write the
`Info.plist` are its own, in the forms the functions named below have.

**By hand** (the two video-fix options, on an installed wrapper): part A is by then in place or left for good,
so only the file is changed, and that is a rename a running Wine does not notice (it keeps the file it opened).
Fit does not look at the launcher's lock; the installer and setup do, before they call it.

**What it will touch at all.** The path given, with any slash at its end taken off, must be a real folder that
is not a link, with a `Contents/Info.plist` whose `L1Role` is `game-wrapper` and whose `L1SteamAppID` is 684450
(read as `l1w_key` reads them, `common/wrappers.sh:60`), and with `Contents/SharedSupport/prefix` a folder. Else
exit 2, with one line: this wrapper was not made by this installer and is left as it is; run the installer. So another game's wrapper, a probe wrapper and an unmarked one are never changed.

**Order.** It looks at the three things below and decides what each needs. If nothing needs a change, it says
so and ends. If something does: first the test that nothing of Wine holds the wrapper, then the key, then the
folder, then the file. A failure ends the run there; what comes after is not tried.

**Nothing of Wine holds the wrapper:** Surviving Mars's test
(`surviving-mars-relaunched/scripts/install.sh:177-189`): of the processes `pgrep -f -i 'wine|steam|\.exe'`
finds, none has an open file under `<wrapper>/Contents/SharedSupport/` (`lsof -p … | grep -qF`); looked at once
a second for up to 10 s, since a wineserver outlives its last program by a few seconds. Still held: one line
("Something of Wine or Steam is open in this wrapper. Quit the game and Steam, then …"), exit 3.

**Part A: a Documents folder of the wrapper's own.** `P` is
`<wrapper>/Contents/SharedSupport/prefix/drive_c/users/Wineskin` and `D` is `$P/Documents`, each spelled with no
slash at its end. `P` must be a real folder, not a link, and the player's own (`stat -f %u`); else exit 1.

*Whether this wrapper has had the game:* yes when any of these is there: a file
`drive_c/Program Files (x86)/Steam/userdata/<any>/684450/remotecache.vdf` in the prefix (Steam's record of the
game's cloud files); `steamapps/appmanifest_684450.acf`; `steamapps/common/Surviving the Aftermath/Aftermath64.exe`.
A `userdata` folder that cannot be read counts as yes. The first is looked for with a `for` loop over the
pattern and a test of each name (`[ -e "$f" ] || [ -L "$f" ]`), never `[ -e <pattern> ]`: with two accounts that
form prints a path with an account's number, and bash 3.2 leaves an unmatched pattern as it is.

| `D` is | And | Then |
|---|---|---|
| a real folder | | the key is made 0 if it is not; the folder is never emptied, moved or removed |
| absent | | the key, then `mkdir -m 700 "$D"`. One line says so |
| a link (dangling or not) | the wrapper has not had the game | the key, then the link is removed and the folder made: `[ -L "$D" ] && rm -f -- "$D"`, then `mkdir -m 700 "$D"`. One line says so |
| a link | the wrapper has had the game | nothing is changed. One line says the saves of this wrapper stay in the Mac's Documents folder, where it has kept them. Exit code as if done |
| anything else (a file) | | exit 1 |

- **The key:** `Symlinks In User Folder` in the wrapper's `Info.plist`, made the integer 0, written as
  `l1w_mark` writes that file (`common/wrappers.sh:200-223`): a copy beside it, `plutil -replace`, `plutil
  -lint`, the mode of the original, renamed over it. It comes before the folder, so that no moment has a real
  folder and the key at 1 (1.3). It is asked again at every run, and put back to 0 when the folder is a real one.
- **The removal is of the link and never of what it points at.** There is exactly one `rm` in the script that
  names `$D`, and it is the line above: the test of the link on the same line, no slash, no `-r`. No `mv` and no
  `cp` has `$D` as an operand, and `mkdir` has no `-p` (measured for this plan in a scratch folder: `mkdir -p` on
  a link that came back says 0 and leaves the link; `mv` onto the link moves into the folder it points at;
  `rm -f` on a real folder removes nothing). After `mkdir`, `$D` is tested again: a folder, not a link; else
  exit 1. Should Wine make its link again between the two commands, `mkdir` fails, and that is exit 1 with the
  link in place.
- **Nothing here reads, lists or writes below the link.** The folder in the Mac's Documents that the probes left
  on the Studio is not looked at (HD7).
- **What part A leaves is closed:** the folder has mode 700 and the `Info.plist` its old mode, so
  `l1w_close --check` finds nothing to close after it.

**Part B: the video fix.** `F` is `<wrapper>/Contents/SharedSupport/wine/lib/wine/x86_64-windows/mfreadwrite.dll`.
One block of constants at the head of the script, each assigned once, as a literal, with no `$` in it: the
engine archive's sha256 (the value of `ENGINE_SHA`), the file's size 139264, the stock sha256
`7a12ec06...54f20e4`, the offset 11336, the two bytes `00` and `01`, and the fixed sha256 `bd824194...598298f`.
The script reads no variable of the environment for any of them.

| State | Then |
|---|---|
| the note `Contents/SharedSupport/l1-video-fix-off` is there | the file is left; "left off, as asked" |
| `F` is not a plain file of the player's own (a link, missing, another owner) | exit 5, nothing changed |
| `F` is the fixed file | in place |
| `F` is the stock file | fixed, as below |
| `F` is anything else | exit 5, nothing changed: ">> This wrapper's Wine is not the one the video fix was made for. The intro and the menu's background stay black; the game plays." |

**Fixing,** each step tested, with a trap that removes the working copy:
1. `F`'s size is 139264.
2. A working copy: `mktemp "<wrapper>/Contents/SharedSupport/l1-fit.XXXXXX"`, then `cp -p "$F"` onto it (the
   copy has `F`'s mode). It is on `F`'s volume (`stat -f %d` of both; else exit 1), so the last step is a rename.
3. The byte at the offset, read with `od -An -tx1 -j 11336 -N 1`, from its standard output alone, is `00`.
4. `printf '\001' | dd of=<copy> bs=1 seek=11336 count=1 conv=notrunc`.
5. The copy's sha256 is the fixed one; else it is removed and exit 1.
6. `mv -f <copy> "$F"`.

So `F` is at every moment either the stock file or the fixed one, and a stop at any point leaves a wrapper that
starts. A Wine that has the file open keeps the one it opened. A working copy a killed run left (a plain file
named `l1-fit.*` in that one folder) is removed at the next run's start.

**No copy of the original is kept** (1.2: a second such file in Wine's folder would be registered). The way
back is the same six steps the other way round, `01` to `00`, ending at the stock sha256: `--video-fix-off` does
that and leaves the note, so that the next update does not apply the fix again; `--video-fix-on` removes the
note and fixes. Off with `F` neither file: exit 5, nothing changed.

**Why by sha256 and not by a pattern.** The engine is one archive with a pinned sha256, so the file is one known
file. A pattern would be for Wines this was not measured on, and on those the right answer is to change nothing.

**The source of the change** is kept in the repo as `tools/mfreadwrite-shared.patch`, a diff of
`dlls/mfreadwrite/reader.c` at `wine-11.0` that changes line 1957's second value, with the offset and both
sha256 values in its head: a reader sees what the byte means, and whoever builds a Wine can apply it. Whether it
applies is checked once by hand at HB2, against the file fetched from Wine's own repository at that tag, and the
check's command and output are written into this plan's as-built header.

### 3.4 The launcher, `surviving-the-aftermath/launch-aftermath.sh`

**A copy of Surviving Mars's launcher with what is that game's own taken out, and nothing new but names.**
The same five steps, `STEPS=5`:

1. Steam started in this prefix (`-silent -no-cef-sandbox`) and its sign-in waited for (`signin_wait`).
2. The licence wait after a fresh sign-in, `licence_wait 2 "${STA_LICENCE_WAIT:-}" 15` (HP2 measures 15 s).
3. The cloud's sign-in sync waited for, and a conflict refused (`signin_outcome`).
4. A waiting game update offered (the update-check block).
5. `"$WINE" "$GAME/Aftermath64.exe"` from the game's folder. Then the upload waited for (`cloud_outcome`),
   `stop_steam`, and the closing note.

**Taken out** (line numbers of `surviving-mars-relaunched/launch-relaunched.sh`; built in a scratch copy for
this plan: 633 lines become 515, `bash -n` passes, and nothing is left that names a removed thing): the D3DMetal
version test (203-209); the mod notes and the first-start copy of saves (268-351, and their calls at 445, 594
and 629-632); the click helper (90, 584-591, 595-599); the write of `steam_appid.txt` (576: the game ships its
own, 1.1).

**Rewritten, not removed:**
- Line 92 becomes `ENGINE="$SS/wine"`: the name stays, because `stop_steam` uses it (`:396`). Lines 102-106
  become `STEAM_WINE="$ENGINE/bin/wine64"` with no comment about a second engine: the update-check block and
  `start_steam` use that name.
- Line 98 becomes `export WINEDEBUG=fixme-all`, and the comment about sync modes above it (96-97) goes.
- Its own words: the header; the `die` at 201 (it names Surviving Mars's `tools/split-wrapper.sh`; here it names
  the installer); the test of the game's file at 210; the comment above `game_running` (211-213); the lock's
  comment (224-232), which is no part of what `common/test-launch-lock.sh` compares; the two mentions of "the
  header" at 375 and 423; the texts of `step 5` and the closing note; the run's log,
  `$STA_STATE/runs/launch-<stamp>.log`.

**Kept byte for byte,** each held by the test named in 1.5: the find-wrapper block (above it
`WRAPPER_APPID=684450; WRAPPER_VAR=STA_WRAPPER; WRAPPER_GAMEDIR=.`), launch-feedback, close-wrapper,
update-notice, and the lock functions. **Kept equal after the names are made equal:** the update-check block
(with `STA_UPDATE*`, the ID and the title), against Surviving Mars's copy, with one line allowed to differ: its
opening marker, which there names that game's `tools/test-update-check.sh` and here says that the block is that
game's block and that test its test. **Kept byte for byte equal to Surviving Mars's, by a new rule (3.6):** the
bodies of `_owns`, `steam_exe_up`, `steam_family`, `cloud_outcome`, `signin_outcome`, `signed_in`, `start_steam`
and `stop_steam`, the last with its two marker lines (`# >>> stop-steam`, `# <<< stop-steam`), by which
`common/test-launcher-steam.sh` finds it.

**Its own:** the launch-feedback-config block (`STEPS=5`, the title, `STA_PANEL`) with `QUIET="${STA_QUIET:-0}"`
on the line above it, as there; `GAME` and `MANIFEST`; `game_running` (3.2's form).

**The cloud's words.** A conflict's message names this game's guide and its own section (3.7). The steps to
clear one are Surviving Mars's with this game's two places: the saves' folder (in the wrapper's own Documents;
on a wrapper that kept its link, in the Mac's) and Steam's `userdata/<id>/684450/`.

**What the launcher does not do:** it never runs `fit-wrapper.sh`, never changes a file of Wine and never
touches `Documents`. A wrapper whose Documents is still a link is played as it is.

### 3.5 Setup and the app

**`surviving-the-aftermath/scripts/setup.sh`** is Surviving Mars's with these differences:
- **This Mac:** Apple Silicon and Rosetta as there, the Intel line (its 66) without its words about D3DMetal.
  macOS: `TESTED=27`, the version read as there (69-72); a macOS below 14 gets a caution in Cities: Skylines
  II's words for DXMT (`cities-skylines-2/scripts/setup.sh:269`) and the question, where Surviving Mars's stops
  with 3 for D3DMetal (its 73-82 are replaced).
- **`game_running`** is 3.2's function, not Surviving Mars's command-line form (its lines 128-135). That form
  cannot match with no wrapper; this one would match the game in any wrapper when `WINEPREFIX` is empty. So
  setup sets `WINEPREFIX` from the wrapper it found and asks only then: `[ -n "$WRAPPER" ] && game_running`
  (the core's own guard is `prefix_known && game_running`, `common/install-core.sh:351`).
- **A wrapper found that is not marked as this game's** (the resolver's last step, 3.2): fit refuses it with 2,
  its line is said, and setup stops with 1 before it copies anything. Under the installer this cannot come: the
  installer has made a marked wrapper, and the resolver finds that one first.
- **No rename of a wrapper:** the game has no old name, so `common/move-wrappers.sh` is not called, and the
  closing words about a rename are not there. `L1_KEEP_WRAPPER_NAMES` means nothing here.
- **`tools/fit-wrapper.sh`,** when a wrapper was found (with none, setup goes on as Surviving Mars's does, and
  fit is not run):
  - Under `--check`: `fit-wrapper.sh "$WRAPPER" --check` inside the `--check` block, before its exit; its lines
    are said; setup's exit stays 0.
  - Otherwise: directly after the real closing (`l1w_close_say "$WRAPPER"` and its stop, Surviving Mars's line
    200), and before the record's folders and every copy. So fit never works in a wrapper that is open to other
    accounts or holds an entry of another's.
  - Its 0: go on. Its 5: go on, and its `>>` line is said once more as the last of setup's closing words; setup
    exits 0, and the record of the version is written. Its 3: its line, and setup stops with 3 before it copies
    anything. Anything else: setup stops with 1 before it copies anything.
- **The copies:** `launch-aftermath.sh`, `common/wrappers.sh`, `tools/fit-wrapper.sh` (so that the deployed
  folder holds the way to switch the video fix off and on; nothing runs it from there by itself), and
  `common/updates.sh` into the record's folder; and the line `update-dir`. No click helper.
- **The closing of the wrapper** (`l1w_close_say`, twice, in the two forms the contract counts), the record of
  the version (`l1u_stamp 684450`), 14unch3r and its stamp, and `unrecorded_games`: as there.
- **The closing words:** the game, how to update, and one line that the saves are in the game's wrapper, travel
  by Steam Cloud, and go with the wrapper if it is removed. No line about mods.
- **Exit codes:** 0, 1, 2, 3 as there. **Terminal questions: 1** (the question about a Mac outside what was
  tested, as there).

**Why a video fix that does not fit is not exit 5.** Exit 5 means one thing in the core, in the update's driver
and in what 14unch3r says after an update: a Mac fix is not out yet for this build of the game (1.4). This
game's case is another (the wrapper's Wine is not the pinned one), comes only to a wrapper this installer did
not make, and cannot come silently from a new pin (HT3). So it is said in words, last, and the install is done.

**`surviving-the-aftermath/make-app.sh`** is Surviving Mars's with the names of 3.1: the shim's marker
`# Generated by surviving-the-aftermath/make-app.sh`, the identifier (the builder replaces only a bundle with
both, as `own_bundle` does there), `L1Role` `game`, `L1SteamAppID` 684450, `L1Prefix` as there, the icon from
`Aftermath64.exe` by `cities-skylines-2/scripts/pe-icon.py`, and `CFBundleAlternateNames` "Surviving the
Aftermath", "Aftermath" and "STA". **Its shim's test for a running game is 3.2's:** the processes
`pgrep -f 'Aftermath64\.exe'` finds whose open files name this wrapper's prefix. The prefix is the one the
builder was given and wrote into the bundle (`L1Prefix`); built with none (setup found no wrapper), the shim
skips the test and leaves it to the launcher. So the game running in another wrapper (a probe wrapper has it)
does not make the app say "Already running", and a shell or an editor that names the file is not taken for the
game. The shim prints no command line.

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
counts arms (built for this plan: `common/test-paths.sh`, `common/test-wrappers.sh` and
`common/test-game-contract.sh` stay green with it).

**The shared tests.** The rule for each: where a list of two is looped, the third joins the list; where a pair is
compared, the third is compared with Surviving Mars's, and the comparison is written so that a fourth joins by
one line. The lines named are the least; the builder reads each test whole. Built for this plan in a scratch
copy, the first five rows ran green with a third launcher (140, 32, 183, 44 and 62 checks);
`common/test-wrappers.sh`'s runs of the third launcher (KT9, WT4b, WT15) were not built there.

| File | The change | Step |
|---|---|---|
| `common/test-launcher-parity.sh` | a third variable and `take`; rules 3 to 7, 10 and 12 loop over three; rules 1, 9, 11 and 13 `cmp` the third copy against Surviving Mars's; rule 2 compares the third against Surviving Mars's with the sed at 212 given `STA_`, 684450 and the title, and a kept list of one pair, the opening marker (3.4); its own `WAIT_STA` line and note list; the third value at 353-354; the check at 336 for the third too. **A new rule 14:** the eight functions of 3.4 are byte for byte Surviving Mars's. No probe of the licence wait exists for this game, so rule 8 keeps two. Seven new mutants (HT7) | HB3 |
| `common/test-launch-lock.sh` | the third path at 19-20 | HB3 |
| `common/test-launch-feedback.sh` | the entry `...\|STA\|Surviving the Aftermath`, and the two names at 104 | HB3 |
| `common/test-launcher-steam.sh` | the entry `...\|STEAM_WINE\|stop_steam` | HB3 |
| `common/test-update-notice.sh` | the path at 30; the loop at 192 over three, with a third stamp | HB3 |
| `common/test-wrappers.sh` | `STA_WRAPPER` at 182; the third launcher deployed (82-84, and its state folder in the copies at 154, 470, 479, 483 and 493) and run in KT9 (the close-wrapper block before the first Wine process), WT4b and WT15 (for the third, WT15 reads the launcher's own line for a wrapper with no game in it); the per-launcher mutants at 110, 113, 150 and 151 each gain one for the third; in the list at 523-524 and the words at 544-549, the launcher now | HB3 |
| the same | its `scripts/setup.sh` in the list at 523-524 | HB5 |
| the same | its guide in that list | HB7 |
| `common/test-paths.sh` | 28 (the names), 63 (nine), 73-74 (the nine spelled); 56-58 where it reads better | HB1 |
| the same | the list at 99-118 gains the launcher (nineteen) | HB3 |
| the same | and setup (twenty) | HB5 |
| `common/test-launcher-builders.sh` | the third builder copied and run with a fixture; the counts at 64, 70, 79 and 86 | HB7 |
| `common/test-make-installer-app.sh` | 207: `1:3:0` | HB7 |
| `common/test-make-launcher-app.sh` | 282: `icon=initials:CS icon=initials:SM icon=initials:ST ` (measured) | HB7 |
| `common/mac-inventory.sh`, `common/test-mac-inventory.sh` | the app's name at 129; a third clause at 155, and 179's whole line with it | HB7 |
| `common/test-bootstrap.sh` | a named case for 684450 beside the two at 194-197 | HB7 |
| `cities-skylines-2/scripts/test-install.sh` | 880: `Aftermath`, 684450 and `STA_` join the words the core must not name | HB7 |
| `common/check-release-move.sh`, `common/test-check-release-move.sh` | a seventh question (3.7) | HB7 |

**"Green" is measured on the tree as git has it:** `common/test-paths.sh` lists files with `git grep`, so a new
file is staged before the suite runs.

**No third copy of the update-check's own test.** Each game has a `test-update-check.sh` of some 700 lines that
runs the block. This game's block is held equal to Surviving Mars's, names and one marker line apart (rule 2),
so Surviving Mars's test is this block's test. The same holds for `cloud_outcome` and `signin_outcome`, whose
tests are `surviving-mars-relaunched/tools/test-cloud-outcome.sh` and `test-signin-sync.sh`, through rule 14. If
a later change makes this game's copy differ, the rule goes red, and that is the moment a test of its own is
owed.

### 3.7 The guide, the words, and the gate before a release

- **`surviving-the-aftermath/README.md`:** what it is; what the player needs (an Apple Silicon Mac, macOS as
  tested, the game on Steam, about 10 GB); the install; the start; where the saves are; "A Steam Cloud
  conflict"; what is known not to work or not tried (a grown colony's frame rate, mods); how to remove it.
  - **Where the saves are:** in the game's wrapper, carried by Steam Cloud. Two warnings: removing the wrapper
    removes them, so let a game end and its upload finish first; and in Wineskin's own settings the option that
    links the user's folders must stay off for this wrapper (1.3).
  - **What the installer changes in the wrapper's Wine,** in one paragraph: the file's name, the one byte and
    what it means, and the two commands that switch it off and on. No sha256 is written into the guide: the two
    places that hold them are the script and the source diff.
  - **If you ask for help:** the game's `Player.log` holds your Steam ID, and a run's log may; look before
    pasting.
- **Until the release that carries the game, the guide's first line is `> **Not released.**`** with one
  sentence, and it shows no pasted line. The live steps install with the root `install.sh` and the ref `main`,
  from lines this plan gives (4.3), not from the guide. The release's commit takes the first line out and puts
  in the install section: 14unch3r's download first, then the pasted line with 684450; a case in
  `common/test-make-installer-app.sh` then holds that line's address and ID, as lines 214-221 hold Surviving
  Mars's.
- **The gate.** From HB7 the row is on `main`, and CLAUDE.md says no row reaches `release` before the game's
  installer works there. So `common/check-release-move.sh` gains a seventh question: for every row of the
  commit's `common/games.tsv`, the file its guide's address names does not start with a line `> **Not
  released.**`. A release that would carry the row before HL1 and HL2 have passed, and before the line is taken
  out on purpose, fails it. This holds every other release back for as long as the row is on `main` with the
  line: HD11.
- **The root `README.md`:** the game joins its table of games, its compatibility table and its layout table at
  the release, not before. HB7 changes one thing there: the roadmap's line, to "built, in testing".
- **`CHANGELOG.md`:** one entry under "Unreleased", opening with what a player will notice: a third game, and
  how it is got.
- **`CLAUDE.md`:** the layout table's row for the folder; the two folders outside the repo and the app's log;
  the tests named where `common/` lists them; the seventh question under "Published addresses"; the plans
  table's row.

### 3.8 Security and privacy

- **The link's removal** is the one command that could reach a player's own folder. Its form is fixed in 3.3,
  and HT2 holds it with a scratch home whose Documents has a file in it, with a mutant that empties that folder,
  and with a gate on the script's text.
- **Only this game's wrapper is changed** (the marker, 3.3), and only when nothing of Wine holds it.
- **The changed file of Wine** comes from an archive pinned by sha256, is changed only when it is that one file,
  and ends as one known file. No input from the network, from the game, from the player or from the environment
  decides the bytes.
- **The wrapper stays closed** to the Mac's other accounts: made closed by `common/make-wrapper.sh`, looked at
  and closed by setup before fit works in it, left closed by fit, and closed again by the launcher's block at
  every start. Other accounts are shut out of the saves there as they are out of Documents. A program of the
  player's own reads them with no question from macOS, which Documents would ask: of small weight for a game's
  saves.
- **What must never be copied into a record or a reply:** the Paradox launcher's two options and their values
  (a session token and an account's ID); the Steam ID in `Player.log`; a path under Steam's `userdata`, whose
  folder name is an account's number. A command line written into a record is cut at the program's name. The
  identifier check (`common/check-identifiers.sh`) knows Steam's forms and not Paradox's, so this is held by
  care, not by a gate.
- **No download is new:** every one is the core's or `common/make-wrapper.sh`'s. No binary file enters the
  repo; `tools/mfreadwrite-shared.patch` is text, as the ten patches already tracked are.
- **Nothing here posts anything.** HD8 and HD9 are drafted for James first.

### 3.9 What this leaves alone

Both shipped games' launchers, installers, setups and app builders, byte for byte; `common/install-core.sh`;
`common/make-wrapper.sh`; `common/update-games.sh`; `common/updates.sh`; `common/launcher-window.swift`. The two
probe wrappers and what is in them, HP1's change apart. The folder `Paradox Interactive/Surviving the Aftermath`
in the Studio's own Documents (HD7).

## 4. Steps

### 4.1 Probes, before any code (each on James's word; one Steam on the account)

Outputs go to `sta-ap/` of Workers & Resources's workspace, where the investigation's are, until the build makes
this game's own workspace. A record never holds a command line past the program's name.

- **HP4. The wrapper's own program, with its key at 1 and at 0** (first, because it can change part A). A
  scratch wrapper `probe-sta-hp4.app` is made beside the probe wrappers by `common/make-wrapper.sh` from the
  pin, as `core_wine` calls it. No Steam goes into it. In its `Info.plist` the six link targets are pointed at
  folders in a scratch folder, so that nothing in this probe can point at the Mac's own folders. In each case
  `Documents` is first made a real folder holding one marker file.
  - **Case 1, the key at 1:** the program is started the way that starts Wine with no program of the player's
    (the `WSS-` word for it is read from the file's strings; `common/make-wrapper.sh:188` uses
    `WSS-wineprefixcreate`), and let end. Expected, by 1.3: the folder and the marker are gone, and a link is in
    its place.
  - **Case 2, the key at 0:** the same start; then the app opened directly (`open`) and ended with TERM after
    its window is up. After each: is `Documents` a real folder with the marker in it?
  - **Pass:** in case 2 the marker is there after both. **Fail:** part A cannot stand as written; the saves stay
    in the Mac's Documents (HD2's other answer), 3.3 part A is rewritten to do nothing but say so, and that
    rewrite is checked before any code.
  - **After:** the scratch wrapper to the Trash; the record names what was seen in case 1, since it says what a
    player's direct open does to both shipped games' wrappers.
  - **Passed 2026-12-22,** on James's word ("Run HP4"). The scratch wrapper was made by
    `common/make-wrapper.sh` from the pin, unmarked, its seven link targets pointed at empty scratch folders. As
    made it had no `Documents` at all in `users/Wineskin` (the program had removed its links at its end).

    | Start | Key | `Documents` (a real folder with one file) afterwards |
    |---|---|---|
    | `wineskinlauncher WSS-wineboot` (26 s) | 1 | **gone, with its file**; nothing in its place, nothing moved to the link's target |
    | the same (23 s) | 0 | still the folder, with its file. The program made real folders for `Desktop`, `Downloads`, `Music`, `Pictures` and `Videos` and left them |
    | the app opened directly, no program set (as made: `/nothing.exe`) | 0, then 1 | unchanged both times: the open only shows Wineskin's own settings window and starts no Wine |
    | the app opened directly, a program set (`hostname.exe`) | 0 | still the folder, with its file |
    | the same | 1 | **gone, with its file**, and the real `Desktop` folder with it |

    So the key decides it, on both ways in: at 0 the folder is safe, at 1 one start of the wrapper's program
    deletes it. Not looked at: whether Wineskin's settings window writes the key back when a player saves
    there (the guide's warning stands for that). Outputs: `sta-ap/hp4-20261222/` in Workers & Resources's
    workspace (text only; the scratch wrapper and the scratch targets went to the Trash).
- **HP1. A real Documents folder holds through Wine and Steam.** In `probe-wr-dxmt.app`, the game and that
  wrapper's Steam closed. In `drive_c/users/Wineskin`:
  1. `[ -L Documents ] && readlink Documents`, written into the record (the way back is one `ln -s`).
  2. `cp -Rp "Documents/Paradox Interactive" <a scratch folder>`: the copy is read through the link, with the
     files' times kept, so that Steam finds every file it has a record of unchanged.
  3. The key made 0 (`plutil -replace`), then `[ -L Documents ] && rm -f -- Documents` (no slash: with one, `mv`
     or `rm` would act on the Mac's own folder), then `mkdir -m 700 Documents`, then the copy moved in.
  4. Steam started and its sign-in sync read; the game started, left a minute at the menu, closed with
     `WM_CLOSE`; Steam shut down.
  - **Pass:** `Documents` is still a real folder after both starts. In `cloud_log.txt`, from the probe's start
    on, the lines for 684450 include "Starting sync" and an end of the kind "Eval complete" or "already synced",
    and none of: "Need to upload file", "Upload batch initiated", "HTTP upload for file", "Sync conflict for
    file", "Need to download file", or any line with "delete". The game's `settings.ini` in the new folder is
    the one it reads (its time moves at the game's end).
  - **Fail:** the folder is a link again, or Steam counts a change. Then part A is redesigned before any code.
  - **After:** the probe wrapper stays with its own folder, which is the state a real install will have.
  - **Passed 2026-12-22,** on James's word (to "Run probes HP1 and HP2 now in the probe wrapper?": "Yes").
    One change from the steps above: only `Paradox Interactive/Surviving the Aftermath` was copied (19 files,
    names, sizes and times equal to the source), not all of `Paradox Interactive`, which holds two other games'
    folders of James's own. The link pointed at the Mac's Documents folder, and the key was 1 before.
    - `Documents` was a real folder before and after each of four starts (this one and HP2's three).
    - Steam's lines for 684450: at sign-in "Starting sync (eval,)", both saves "File is in sync", "Eval
      complete"; at the game's end "Starting sync (up,AC Exit,)", both saves "Skipping un-modified file",
      "already synced to global change number '3'". None of the lines that must not come.
    - The game wrote `settings.ini` in the new folder (its time moved in every start); the other 18 files there
      are as copied, and the 19 in the Mac's own Documents are unchanged in size and time.
    - No "null handle" line in `Player.log`: the videos' byte is still in that wrapper.
    Outputs: `sta-ap/hp1-20261222/` (the record, the three file lists, the wrapper's `Info.plist` as it was,
    and `round.sh`, the script that ran each start).
- **HP2. The launcher's order, by hand, three times.** Steam closed. Then: Steam started with
  `-silent -no-cef-sandbox`, its sign-in seen in `connection_log.txt`, 15 s waited, the game started directly,
  45 s at the menu, `WM_CLOSE`, the upload's line waited for, `steam.exe -shutdown`.
  - **Pass, all three:** `Player.log` holds `Starting the game on platform Steam` and `[ExternalContentManager]
    Unlocked content: Steam EarlyAccess` (the two lines every good start of 2026-12-22 wrote; what "EarlyAccess"
    names is not known), and neither `SteamAPI_Init() failed` nor `Unhandled platform None!`.
  - **Recorded:** how the game's command line begins, cut at the program's name, and the seconds from sign-in to
    the menu. A failure at 15 s is tried at 30 and 45, and the launcher's default follows what was measured.
  - **Passed 2026-12-22,** three of three, and HP1's start made a fourth. Each time: Steam signed in by its
    saved sign-in in 4 to 10 s; the game was started 15 s after that; both lines were in `Player.log` 16 or 17 s
    after the game's start; neither failure line; the game was still running after 45 s (60 s in HP1's) and
    ended 1 s after `WM_CLOSE`; Steam's exit sync ran and uploaded nothing, as nothing had changed; Steam shut
    down in 6 s with no `.crash` marker. So the launcher's default stays 15 s. The command line: 1.1. Not seen:
    the picture (nothing was captured, and whether the Studio's screen was locked was not read); the two lines
    come well before the menu does. Outputs: `sta-ap/hp2-20261222/`.
- **HP3. The pinned archive's file. Passed 2026-12-22,** while this plan was written (1.2). The download went to
  the Trash.

### 4.2 Build (each step ends with every test file green on the staged tree, and with its mutants seen red)

- **HB1. The two early lists.** `common/paths.sh` and `common/test-paths.sh` (nine lines); the `l1w_row` arm and
  `L1W_PROGRAM_STA` in `common/wrappers.sh` with a case in `common/test-wrappers.sh` that the arm answers.
  CLAUDE.md's lines for the two folders and the log.
- **HB2. `tools/fit-wrapper.sh`, `tools/mfreadwrite-shared.patch`, `tools/test-fit-wrapper.sh`** (HT1, HT2, and
  HT3's two legs that need no installer); the patch tried by hand against Wine's file (3.3).
- **HB3. The launcher,** and the shared tests whose step is HB3 in 3.6's table.
- **HB4. `make-app.sh` and `tools/test-make-app.sh`** (HT6).
- **HB5. `scripts/setup.sh` and `scripts/test-setup.sh`** (HT5), and 3.6's rows for HB5.
- **HB6. `scripts/install.sh` and `scripts/test-install.sh`** (HT4), and HT3's third leg (the pin).
- **HB7. The join, one commit:** the ID in `l1w_games`, the row in `common/games.tsv`, the guide with its first
  line, 3.6's rows for HB7 with the seventh question, `CHANGELOG.md`, the roadmap's line, CLAUDE.md's rows.
  `common/test-game-contract.sh` now holds the game, with no change to that file. **HB7 is not made until James
  has answered HD11.**
- **HB8. The as-built header** on this plan and the investigation's status line, in the commit that ends the
  build.

### 4.3 Live steps (each on James's word; the Studio unless said)

- **HL1. An install from nothing, as a player would.** `bash install.sh 684450 main` from the checkout. It makes
  `wrapper-684450.app`; James signs in to Steam in the new wrapper (a new sign-in: Steam will ask for its code)
  and presses Install; setup builds the app.
  **Pass, every line:**
  - step 4 says the folder was made and the video fix applied, and the installer ends "Done.";
  - in the wrapper: `Symlinks In User Folder` is 0; `Documents` is a real folder; the sha256 of
    `mfreadwrite.dll` is the fixed one; `l1w_close --check` finds nothing to close;
  - 14unch3r shows the game's tile with its own icon, and from the tile the game starts;
  - the intro plays;
  - the colony "ballyhoo" is in the load list, and its file is in the wrapper's own
    `Documents/Paradox Interactive/Surviving the Aftermath/SaveGames`: come from Steam Cloud, and proof that the
    game reads the new folder (the Studio's own Documents still holds the probes' copy, so the load list alone
    proves nothing);
  - James loads it, saves, quits; the launcher's log says the saves were uploaded and Steam closed;
  - the first `runs/launch-*.log` is counted for Steam IDs (`7656119` and ten digits) and for the Paradox
    options: the counts go into the record, the values never.
  **Looked at once:** fullscreen, Cmd-Tab away and back, the Dock's icon.
  **HL1's record (the Studio; James, 2026-12-23: "Now").** The installer ran from the checkout at `42853e5` on
  2026-12-23, 09:51:50 to 09:58:29, and ended "Done." with exit 0; James signed in to Steam in the new wrapper
  and pressed Install (2.0 GB, build 20299819). The game was started from its tile twice: on 2026-12-23 at
  13:05, and on 2026-12-26 at 00:04; a third start, on 2026-12-27 at 22:23, is the one the intro was seen in.
  **Verdict: passed, 2026-12-27.** Line by line:
  - **step 4 and "Done.": holds.** "Documents: made the wrapper's own folder", "Video fix: applied (one byte of
    Wine's mfreadwrite.dll)"; step 7 said "Documents: the wrapper's own folder" and "Video fix: in place".
  - **the wrapper: holds.** `Symlinks In User Folder` 0; `Documents` a real folder of mode 700; the sha256 of
    `mfreadwrite.dll` equal to the script's fixed one; `bash common/wrappers.sh close <the wrapper> --check`
    printed nothing and exited 0.
  - **the tile: holds.** Seen in the signed 14unch3r of `v0.5.0`, which is older than the game's row and shows
    the installed app by its marker, with the icon setup took from `Aftermath64.exe`. The game started from it
    (macOS's last-used date of the app, and 14unch3r's `lastAppID`).
  - **the intro: holds.** James, 2026-12-27: "Intro played", asked to start the game with the mouse left
    alone; the launcher's log has that start at 22:23. On 2026-12-23 he had written "video did not show, but I
    think it only does once or i hit the mouse button": so a click skips it, and it plays at every start. Read
    beside his word: the game's `Player.log` of all three runs (193, 323 and, with the game still open, 256
    lines) holds the fault's line of 1.2, "Got null handle from IDXGIResource::GetSharedHandle.", 0 times, and
    once "D3D11 device created for Microsoft Media Foundation video decoding.". This is the fix seen on a
    second wrapper (HD8).
  - **"ballyhoo": holds.** Steam Cloud put `ballyhoo.save` and `Autosave-ballyhoo.save` into the wrapper's own
    `Documents/Paradox Interactive/Surviving the Aftermath/SaveGames` during the install (Steam's
    `cloud_log.txt`, 09:57), and the game's log says "Loading save file ballyhoo" in both runs.
  - **saves, quits, uploaded, closed: holds, at the second run.** In the first run no save was written (both
    files unchanged; Steam's log "Skipping un-modified file"), and the launcher said "Steam Cloud: nothing
    uploaded this session.", which was true. In the second `ballyhoo.save` was written at 00:11:26; Steam's log
    has "Upload OK" and "Upload complete, result OK" at 00:11:39, and the launcher's "Steam Cloud: saves
    uploaded." and "Surviving the Aftermath closed." Nothing of Wine ran afterwards.
  - **the counts: 0 and 0.** All three `runs/launch-*.log` hold no Steam ID in either form and neither Paradox
    option; the app's log in `~/Library/Logs` holds none either. The game's own `Player.log` holds the Steam ID
    on 3 lines, as the guide says.
  - **Looked at once** (fullscreen, Cmd-Tab, the Dock's icon), and whether Steam asked for a code at the
    sign-in: not reported yet.

  Seen beside the lines: Steam's Auto-Cloud names the folder `C:\users\<the Mac's user>\Documents`, and Wine
  makes that user's folder a link to `users/Wineskin`, so the files land in the folder step 4 made. The
  installer made `~/Applications/wrapper-684450.app` (1.3 GB before Steam and the game) in under three minutes.
  **Kept:** the installer's output and trace and the app's log after each run, in
  `<workspace>/hl1-20261223/` (16 KB; no ID in them), until the release that carries the game. Nothing else
  was left: the scratch folder in `/tmp` went to the Trash.
- **HL2. The installer again:** `bash install.sh 684450 main` a second time says every step is done, runs setup
  again and leaves the same files (the fixed sha256, the key at 0, the folder with the saves);
  `bash surviving-the-aftermath/scripts/setup.sh --check` changes nothing. Then `--video-fix-off`: the sha256 is
  the stock one, the note is there, and a third run of the installer leaves it off; `--video-fix-on` puts it
  back.
  **HL2's record (the Studio, 2026-12-28, 00:50 to 00:52; James: "I quit, run HL2"). Verdict: passed.** The
  game and Steam were closed (the launcher's log of the run before ends "saves uploaded", "closed"; nothing of
  Wine ran). What was compared before and after each step: the key, the kind and mode of `Documents`, the
  sha256 of `mfreadwrite.dll`, the note, the sha256 of every file under the wrapper's `Documents`, of the state
  folder's four files and of the app's four files, the stamp, and the wrapper's two doors.
  - **The installer a second time:** steps 1 to 6 each said OK or "in place" (step 4: "Documents: the
    wrapper's own folder", "Video fix: in place"), step 7 ran setup, "Done.", exit 0, five seconds, no Steam
    started. **Nothing compared differed,** the rebuilt app's four files included.
  - **`setup.sh --check`:** exit 0, "would copy" and "would build", and nothing compared differed; the
    modification times of the launcher, the app's plist and the stamp stayed those of the run before.
  - **`--video-fix-off`** (the deployed tool, as the guide gives it): "Video fix: switched off; Wine's own file
    is back", exit 0; the sha256 is the stock one, the note `Contents/SharedSupport/l1-video-fix-off` is there,
    and nothing else differed.
  - **The installer a third time:** steps 4 and 7 said "Video fix: left off, as asked (--video-fix-on puts it
    back)", "Done.", exit 0; nothing differed from the state after the switch-off.
  - **`--video-fix-on`:** "Video fix: applied (one byte of Wine's mfreadwrite.dll)", exit 0; the sha256 is the
    fixed one, the note is gone, and the whole comparison equals the one before HL2 but for the file's inode
    (the file is replaced by a rename, both times). No `l1-fit.*` file was left, and
    `bash common/wrappers.sh close <the wrapper> --check` still prints nothing.
  **Kept:** the three logs, the six comparisons and the script that made them, in `<workspace>/hl2-20261228/`
  (44 KB; no ID in them), until the release that carries the game.
- **HL3. A second Mac** (the MacBook): the pasted line with `684450 main`, typed from here:
  `/bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macgameport/1launcher/main/install.sh)" 1launcher-install 684450 main`.
  **Pass:** as HL1's lines, and the save made on the Studio loads there. Whether macOS asks anything at the first
  start is written down.
  **HL3's record (the MacBook, macOS 27.2.1, 2026-12-29; James: "Do HL3 first"). Not closed.** He pasted the line
  there and played, and pasted back the output of a read-only block twice: while Steam was closing, and at 16:44,
  after it had closed. Nothing was read on the MacBook by a session. Line by line:
  - **the install: holds as far as it was read.** The stamp says `main`, `v0.5.0`, `b1b566d`, and setup writes it
    at its end; the installer's own output was not sent.
  - **the wrapper: holds, one part read late.** `fit-wrapper.sh --check`: the wrapper's own Documents folder, the
    video fix in place, exit 0. The close check was read only after a run and printed `open 13`, then `open 11`,
    exit 2, with no `open-folder` line: the wrapper's door is closed, and Steam made that many entries inside which
    group or others could write to. That is what `wrapper-modes.md` expects behind a closed door (3.1; the next
    start closes them), and the Studio's three other wrappers read 13, 11 and 11 the same day. HL1's and HL2's
    "prints nothing" were read after a setup had just closed the wrapper. (The session first told James that these
    were files a Steam helper held open; that was wrong.)
  - **the Studio's save loads there: holds.** `ballyhoo.save` (1,902,480 bytes) and the autosave (1,916,392) have
    the sizes and, to a second, the times of the Studio's, and the game's log says "Loading save file ballyhoo",
    of 2026-12-27 23:06:39, day 8.
  - **the counts: 0 and 0** in its one run log; the videos' fault line stands 0 times in `Player.log`.
  - **closed: holds.** "Steam Cloud: nothing uploaded this session.", which is true, and "closed".
  - **Never read:** the intro seen on the MacBook; a save made there and uploaded; what macOS asked at the first
    start, and whether the start was from the tile with the game's own icon. **James, 2026-12-30, asked for them
    or for his word that the release does not wait: "the release does not wait for them".** HL3 is closed on
    that word, not passed; the three lines stay unread, and the game's guide claims none of them.
  **Kept:** both readings, in `<workspace>/hl3-20261228/` on the Studio, until the release that carries the game.
- **HL4. An hour's play,** whenever James plays one: anything odd is noted here. Not a gate.
  - 2026-12-27, about 22:58, half an hour into a colony: James: "game brieifly got suddenlly laggy". Not the
    game's, by what was read at that minute: other work on the Studio had booted two iOS simulators at 22:58:07,
    and the Mac's load average stood above 200 for a minute; the game's own log and the run's log hold nothing
    at that time (the game was autosaving every five minutes as before, and went on).
- **HL5. Clean-up, on James's word for each:** the folder the probes left in the Studio's Documents (HD7); the
  game inside the two probe wrappers stays while Workers & Resources needs them.

**At the release that carries the game** (not this plan's): the guide's first line out and its install section
in, with the test's case for its pasted line; the root README's three tables; `release` moves to the `v` tag as
CLAUDE.md's "Releases" says, the seventh question among the others.

**The release prepared, 2026-12-30 (James: "Prepare it"); nothing tagged, nothing on `main`.** It would be
`v0.6.0`. Its words are one commit on the branch `prep-v0.6.0` (`ebb297d`, on `origin`; a worktree at
`/tmp/1l-v060`), and not on `main`, for a reason the session saw only after it had told James the preparation
"reaches no player": the guides and the root README are read from `main` (`common/games.tsv` names them there),
and a guide that shows a pasted line with 684450 fails for anyone who pastes it while `release` holds no such
row. The seventh question wants the line out of the tagged commit, so that window cannot be closed, only kept
short: the branch joins `main` in the release's sitting, not before. (CLAUDE.md, "Branches: only when required":
this is such a case.)
- **On the branch:** the guide without its first line, with "The install" (the download first, then the pasted
  line), what was seen on two Macs, and what was not looked at on the second (HL3's three lines); three checks
  in `common/test-make-installer-app.sh` that hold the guide's pasted line, its address and the missing mark,
  each seen red (another game's ID in the line; another branch in the address; the mark put back); the root
  README's three tables, its roadmap line and "All three games"; `CHANGELOG.md`'s section `v0.6.0`, dated the
  day it was written, **to be set to the tag's day**; `wrapper-modes.md`'s words for the guides (KB8); root
  `CLAUDE.md`'s layout row.
- **Every test file on that commit:** all 58 ended 0 on `ebb297d` (the Studio, 2026-12-30, 02:25 to 02:52; one
  after another, each file's output kept in the workspace's `release-v060-prep/`). It is a rehearsal: the
  commit that is tagged will be another one, with the changelog's date and whatever `main` gained, and is run
  again.
- **Departs from KB8** in one thing: it asks for a row in each guide's Troubleshooting, and only Cities:
  Skylines II's guide has that table. The other two guides have a short section, "Other accounts of this Mac",
  with the same words.
- **Joined to `main` 2026-12-30** (James: "Yes, join it"), by a merge, after KL1b was read on the MacBook
  (clean) and on the family iMac (no wrapper in the account read; `wrapper-modes.md`, 4.3). The changelog's
  date is that day's and stays if the tag is made the same day.
- **The trial image, 2026-12-30** (James: "Yes, run the trial signing"): `bash common/sign-launcher.sh --probe
  40389e9 v0.0.12`, 10:32 to 10:34 on the Studio, exit 0. Apple accepted the app and the image, each with no
  issue in its log; the tool's own checks of both passed. `14unch3r-probe.dmg`, 1,516,209 bytes, sha256
  `d4cba6415377d051fb716f4932c8c3d690785d43bd3e55d7c4e707b0055deaff`, in the workspace's `signed/v0.0.12/`;
  never uploaded. The next trial's number is `v0.0.13`. It ran beside the test run of the same commit, which
  works in scratch homes and temporary folders of its own (`common/test-sign-launcher.sh:29-32`, `:149`).
- **Every test file on `40389e9`, the commit to be tagged:** all 58 ended 0 (the Studio, 2026-12-30, 10:17 to
  10:47; outputs in the workspace's `release-v060/`). **Before the tag,** on that commit: `gh` is the
  project's account; the changelog's section `v0.6.0` has 13 lines with text and its first version heading
  reads `v0.6.0`; no tag `v0.6.0` exists here or on `origin`; and `common/check-release-move.sh` answers ok to
  questions 1 to 4 and 7, and fails only 5 and 6, which ask for the tag and the image. The worktree in `/tmp`
  is removed and the branch deleted, here and on `origin`.
- **Tagged, 2026-12-30** (James: "Yes, tag it"): the annotated tag `v0.6.0` names `40389e9` here and on
  `origin`, and its page exists (https://github.com/macgameport/1launcher/releases/tag/v0.6.0), created with
  `--latest=false`: `v0.5.0` is still the latest release, the page has no image yet, and `release` has not
  moved. Every line with text on the page equals the changelog's section.
- **The image, 2026-12-30** (James: "Yes, sign and upload"): `bash common/sign-launcher.sh v0.6.0`, 11:24 to
  11:26 on the Studio, exit 0; Apple accepted the app and the image, each with no issue in its log.
  `14unch3r.dmg`, 1,508,726 bytes, sha256
  `9783c7e7e7855a5e772a8b2607de91f97ed6ca6785994087911162f6b8c9229b`, uploaded to the page of `v0.6.0` (no
  `--clobber`; the page had no asset before) and fetched back from its public address with the same size and
  sha256. **`common/check-release-move.sh 40389e9` then answered ok to all seven questions**, the sixth on the
  fetched image, the seventh on the three guides. `release` has not moved, and `v0.5.0` is still marked latest.
- **`release` moved, 2026-12-30** (James: "Yes, move release"): the release check answered ok to all seven
  once more, then `git push origin 40389e9:release`. The first push failed, with a message that was not kept
  (the command showed only its last line), and the command went on to `gh release edit v0.6.0 --latest`; a
  second push a minute later moved the branch (`c870990..40389e9`). So the page was latest for about a minute
  before `release` held the version: the reverse of the order CLAUDE.md gives. In that minute the guides'
  download link served the new image, whose window would have offered a game the pasted line did not yet know.
  Afterwards `origin/release` is `40389e9` and `v0.6.0` is the latest release.
  **What a player gets, read five minutes after the move:** the archive the root `install.sh` fetches
  (`archive/refs/heads/release.tar.gz`) holds the table with three rows, the changelog headed `v0.6.0` and the
  game's guide without its first line; the address an installed Mac reads for its daily check
  (`refs/heads/release/CHANGELOG.md`) is headed `v0.6.0`; `releases/latest/download/14unch3r.dmg` serves the
  new image. No install of the game was run from `release` in this sitting: the first one is LFL6's, or the
  Studio's and the MacBook's own, whose stamps for this game still say `checkout` and `main`.
- **The published line, run for the first time, 2026-12-30** (the Studio; James: "Yes, run it"):
  `/bin/bash -c "$(curl … /release/install.sh)" 1launcher-install 684450`, 12:13:33 to 12:13:39, exit 0, on the
  finished install of HL1. Steps 1 to 6 each said OK or "in place" (step 4: "Documents: the wrapper's own
  folder", "Video fix: in place"), step 7 ran setup, which said of the window "the signed copy at
  /Applications/14unch3r.app is used", then "Done.". No Steam was started and nothing of Wine ran before or
  after. The game's stamp went from `checkout v0.5.0` to `release v0.6.0 40389e9`, and with it this Mac's
  update state from `manual` to `ready` (the other two games are on `release` `v0.5.0`). The wrapper's door is
  still `drwx------` and `wrappers.sh close --check` prints nothing. The log has no Steam ID
  (`<workspace of Cities: Skylines II>/release-v060/install-684450-from-release.log`). **Not shown by this run:**
  an install from nothing by the published line, which is LFL6's.
- **The sitting, in order, each step on James's word:** KL1b read on the MacBook and on the family iMac
  (`wrapper-modes.md`, 4.3: one read-only line per wrapper); the branch joined to `main`, the changelog's date
  set, every test file on that commit; then CLAUDE.md's "Releases" from its probe of the image to the mark
  `--latest`, with all seven questions before `release` moves. **After it:** KL2 on the MacBook by the update
  it is offered; on the iMac AP1 (`launcher-all-accounts.md`; its second account before the first updates) and
  KL3; `launcher-first-install.md`'s LFL6; then the records, #29's and #36's closing, and the guides' paragraph
  that waits for AP1.

## 5. Tests

Every new test file sets `export L1_APPLICATIONS=/var/empty/...` as `common/test-paths.sh:121-135` asks, runs in
a scratch folder with a scratch `HOME`, and starts no Wine, no Steam and no network; `pgrep`, `ps`, `lsof` and
`sleep` are stubs on `PATH` where a script asks them. Each mutant is applied to the real source in a scratch
copy and seen to turn its test red; a mutant that cannot be seen red is struck and said so.

| ID | File | What it holds | Mutants (each must exit 1) |
|---|---|---|---|
| HT1 | `tools/test-fit-wrapper.sh` | **Part B.** The test runs a scratch copy of the script in which it has put a fixture's two sha256 values for the real ones with `sed`, as mutants are applied, and proves each swap hit once; the shipped script reads no variable for them. On fixture files of the real size: stock becomes fixed, and `F` is then another file (its inode changed) with the same mode; fixed is left; any other file is left and the exit is 5; a link in `F`'s place is left, exit 5; a file shorter than the offset is left, exit 5; a copy whose sha256 after the write is not the fixed one (the fixture's "fixed" value made wrong) stops with 1 and `F` is unchanged; a file with the stock sha256 whose byte at the offset is not `00` (the fixture's "stock" value made that file's) stops with 1; a folder made read-only leaves `F` the stock file, exit 1; off gives the stock file back and leaves the note; a run with the note leaves the file; on removes the note and fixes; off on an unknown file is 5; `--check` changes nothing in every state; a leftover `l1-fit.*` file is removed, and a link of that name is not followed; with a stub `od` on `PATH` that prints the byte on standard output and other text on standard error, stock still becomes fixed. The fixture's "fixed" file is its "stock" file with `01` at the offset, which is what lets the byte-test mutant be seen. **One more case uses the real constants** on the real stock file when a path to it is given to the test in `L1_STA_STOCK_DLL`, and says SKIP otherwise (run by hand for this plan: it gives the fixed sha256) | the byte written to `F` itself (red by the inode and by the read-only case); the sha256 test after the write removed; the test of the byte before the write removed; `conv=notrunc` dropped; an unknown file fixed anyway; `--check` writing; the note not looked at; the byte read from both of `od`'s outputs |
| HT2 | the same | **Part A,** in a scratch home whose `Documents` holds one file. A link becomes a folder of mode 700 and **that file is still there**; the key is 0 after it, and was written before the link went (a stub `rm` on `PATH` records the key's value when it is called); a folder with a file in it is left with the file, and its key made 0; absent is made; a link in a wrapper with a `remotecache.vdf` for 684450 is left a link, with its line; the same with only the manifest, and with only the game's file; two accounts' records, with both outputs free of both numbers; a dangling link named `remotecache.vdf` counts; an unreadable `userdata` counts; a plain file in the place stops with 1; a parent that is a link stops with 1; a wrapper path that is itself a link to a marked wrapper, given with and without a slash at its end, exits 2 with nothing changed; a link that comes back before `mkdir` (a stub `mkdir` that makes it first) stops with 1 with the home's file untouched; a wrapper marked for 949230, and an unmarked one, exit 2 with nothing changed; something of Wine holding the wrapper (the stubs) exits 3 with nothing changed, and exits 0 when nothing needs a change; `--check` changes nothing; a path with a space. **A gate on the script's text:** exactly one `rm` line names `$D`, and it is `[ -L "$D" ] && rm -f -- "$D"`; no `mv` or `cp` has `$D` as an operand; no `mkdir -p`; no `set -x`. **The fixtures' account numbers and IDs are put together when the test runs,** so that no tracked file holds a form `common/check-identifiers.sh:105` refuses | the link's test dropped and `rm -rf -- "$D"` (red by the gate on the text; the folder-with-a-file case never reaches that line); `rm -rf "$D/"` in the link's row (the home's file must be seen gone); `mkdir -p`; the marker test removed; the manifest test removed; `[ -e <pattern> ]` in place of the loop (red by an account's number on standard error); the slash not taken off; the held test removed; the key written after the folder; a real folder replaced |
| HT3 | the same, and `scripts/test-install.sh` | **The constants.** In the script each is assigned once, as a literal, with no `$`; the offset, bytes and both sha256 values equal those in `tools/mfreadwrite-shared.patch`'s head (HB2); the engine sha256 in the script equals `ENGINE_SHA` in `scripts/install.sh` (HB6) | a constant changed in the script; in the patch's head; `ENGINE_SHA` changed in the installer |
| HT4 | `scripts/test-install.sh` | The installer on the core with stubs, as Surviving Mars's; `tools/fit-wrapper.sh` is a recording stub in the scratch tree whose exit code each case sets. A whole transcript of an install from nothing, compared; step 4 after `core_lock` and before `core_steam`; fit's 5 goes on, and the install ends 0; fit's 3 stops with 3 before Steam; fit's 2 and 1 stop with 1 before Steam; `--check` runs fit with `--check` and writes nothing, and with no wrapper says "would"; `game_env` exports what 3.2 lists and neither sync variable; `game_running` needs the prefix among the open files; the installer's copies of the launcher's functions equal the launcher's; `STA_VIA_INSTALLER=1` reaches setup; a wrapper given by `STA_WRAPPER` that is not the resolver's stops before step 7; an unmarked app in the scratch `~/Applications` that holds the game's program is not taken: `wrapper-684450.app` is made beside it and the install goes on; under `--check` with a wrapper the exit is 0 for each of fit's codes; the own-files list names fit | step 4 after Steam; fit's 5 made a stop; fit's 1 made a go-on; fit's 3 made a go-on; `--check` running fit without it; `WINEMSYNC` added to the exports; the prefix test dropped from `game_running`; `STA_VIA_INSTALLER` not passed; the marker test dropped from `game_wrapper` |
| HT5 | `scripts/test-setup.sh` | Setup in a scratch tree, as Surviving Mars's, fit a recording stub. The four copies written beside and renamed, and the `update-dir` line; the app pointed at the state folder's launcher; fit run after the real closing and before any copy; under `--check`, fit run with `--check` and setup ends 0; no wrapper: fit not run, setup goes on, and the game running in another wrapper (the stubs) does not stop it; a wrapper found that is not marked: fit's 2, setup stops with 1 before any copy; fit's 5: everything else done, the stamp written, the `>>` line last, exit 0; fit's 3 stops with 3 and fit's 1 with 1, each before any copy; the lock, the running game (3.2's form, equal to the launcher's), the state folder's owner; the stamp for 684450 after the app; 14unch3r's three outcomes; `--mac-only`; no call of the wrapper mover; the closing of the wrapper in both forms. **With the real fit once,** on a fixture wrapper: after setup, `l1w_close --check` finds nothing to close | the app pointed at the checkout; a copy written in place; fit run before the closing; fit run under `--check` without `--check`; fit's 5 made an exit before the app is built; fit's 1 passed; the stamp before the app; the lock test removed; the closing removed; `game_running` asked with no wrapper |
| HT6 | `tools/test-make-app.sh` | The builder, with `pgrep`, `ps` and `lsof` stubs as `scripts/test-setup.sh` of Surviving Mars has: replaces only its own bundle (a Wine wrapper at the target is refused, nothing removed); the plist's `L1Role`, `L1SteamAppID` 684450, identifier and `L1Prefix`; the shim's guard says "Already running" for the game in this prefix, whatever its command line (the forms of 1.1 and the exact bare name), and not for the game in another prefix, nor for a shell that names the file, nor for anything when the bundle was built with no prefix; the stub's command lines carry made-up values for the two Paradox options, and nothing the shim prints or logs holds them; one alert for one failure; the progress window skipped with its reason | the identifier changed; the prefix test dropped from the guard; a foreign bundle replaced |
| HT7 | `common/test-launcher-parity.sh` | Rules 1 to 13 for three launchers, and rule 14 (built for this plan: 140 checks) | seven, each seen red in the scratch build: a byte changed in the third copy of each of the four `cmp`'d blocks; a differing line in its update-check block that is not the marker; a byte changed in one of rule 14's functions; a step numbered past `STEPS` in the third |
| HT8 | the other shared tests of 3.6 | each as its table row says, with the count or the entry | `common/test-wrappers.sh`'s four per-launcher mutants each for the third; `common/test-check-release-move.sh`: the seventh question removed, and a guide with the line passed. The per-number mutants of `common/test-launch-feedback.sh:58` and `common/test-launcher-steam.sh:76` are about Cities: Skylines II's own form and gain nothing |
| HT9 | `common/test-game-contract.sh`, unchanged | the game's row meets the contract | its nine mutants run on the first row, as today |

**What no test here can hold,** and the probes and live steps do: that Wine and the wrapper's program leave the
folder alone (HP1, HP4, HL1); that the real constants meet the real file (HP3, HT1's last case by hand, HL1);
that the changed byte makes the videos play (seen once; HL1 on a new wrapper); that 15 s is enough (HP2); the
form of a directly started game's command line (HP2); the sign-in and the download (HL1).

## 6. Decisions for James

**All eleven are decided, each as recommended** (James, 2026-12-22: "Take them. They look reasonable"). So:
the game gets a wrapper of its own (HD1); its saves lie in that wrapper's own Documents folder (HD2); the
installer changes the one byte of Wine, with the switch back (HD3); the game is started directly (HD4); the
names and the three places outside the repo are 3.1's (HD5); the launcher's shared blocks get a third copy
(HD6); the folder the probes left in the Studio's Documents stays until HL1 and then goes to the Trash on his
word (HD7); a report to Wine is drafted for him after HL1 (HD8); a tracking issue is opened when the build
starts, its text shown to him first (HD9); HP1 and HP2 each wait for his word (HD10); and HB7, the commit that
puts the row on `main`, is made last, after any release he wants out first (HD11). The text below is each
decision as it was put to him.

- **HD1. A wrapper of its own, or Cities: Skylines II's?** This answers "one wrapper per engine, not per game"
  (James, 2026-11-30) for this game. **Recommended: its own.** The changed file of Wine and the Documents folder
  would be Cities: Skylines II's too; a Steam left up for one game has already updated the other in the same
  prefix and written over its patched files (`cities-skylines-2/GOTCHAS.md`, 2026-11-02); the launchers' lock,
  the cloud wait and the update check are each built for one game in one prefix; and on the Studio the two do
  not share an engine at all (Cities: Skylines II runs the Wine 11.16 built here). The cost of its own: about
  3 GB of Wine and Steam, and one more Steam sign-in.
- **HD2. The saves in the game's own wrapper, or in the Mac's Documents folder?** **Recommended: the wrapper**
  (3.3, part A); HP4, on which this hung, passed on 2026-12-22. Steam Cloud carries them either way.
  - *In the wrapper:* nothing of the game is written into a folder of the player's own, no second service
    (iCloud) carries the saves, and macOS has nothing to ask. Against it: the wrapper's own program would
    remove the folder if its option that links the user's folders were switched on again (1.3; the installer
    switches it off, the guide warns, and HP4 measured that off holds and that on deletes); removing the wrapper removes the saves
    that are not yet in the cloud; they are outside a Documents backup.
  - *In Documents:* the installer does nothing, and no such hazard exists. Against it: on a Mac with Documents
    in iCloud two services carry the saves; whether macOS asks for access, and what a refusal does to saving, is
    not known and would need a probe of its own.
- **HD3. May the installer change one byte of Wine in the player's wrapper?** No installer here has changed a
  byte inside a file of Wine. Surviving Mars's replaces whole files of its Wine with a pinned download
  (`surviving-mars-relaunched/scripts/install.sh:172-209`), and issue #30's changed `ntdll.dll` is on the Studio
  by hand. **Recommended: yes,** as 3.3 part B does it: only the one known file of this game's own wrapper, the
  meaning of the byte kept in the repo as a source diff, the guide saying so, and a switch to put Wine's own
  byte back that later updates respect. The other choice is black videos for every player.
- **HD4. Start the game directly, or through the Paradox launcher?** **Recommended: directly,** as both games
  here start. The Paradox launcher works (4d) and is one more window, one more program that can change, and the
  source of the two values that must stay out of every log; it is what Steam's own Play button opens, for anyone
  who wants it.
- **HD5. The names and places of 3.1:** the folder `surviving-the-aftermath`, the app "Surviving the Aftermath",
  the identifier `local.1launcher.game.684450`; and, outside the repo, the state folder, the workspace and the
  app's log file in `~/Library/Logs`. **Recommended: as listed.** The identifier is the one that can never
  change.
- **HD6. A third copy of the launcher's shared blocks, or one shared launcher core first?** **Recommended: the
  copy.** A shared core would change both shipped launchers, which run players' games today, and is a plan of
  its own; the copies are held equal by tests. Worth asking again before the fourth game.
- **HD7. The folder the probes left in the Studio's Documents** (`Paradox Interactive/Surviving the Aftermath`:
  two saves, the settings, the Paradox launcher's database; the saves are in Steam Cloud too).
  **Recommended:** left until HL1 has shown the saves in the new wrapper, then to the Trash on your word.
- **HD8. A report to Wine** about the source reader (1.2). It would be a public post under the project's
  identity, so it is drafted for you first, says that the research was AI-assisted, offers the finding and not a
  patch unless Wine's rules for contributions allow one, and is no part of this build. **Recommended:** after
  HL1, when the fix has been seen on a second wrapper.
  **Drafted 2027-01-01 on James's word ("Draft HD8"), not posted:**
  `surviving-the-aftermath/docs/wine-bug-59432-comment.md`. It is a comment and not a new report: Wine's
  tracker already holds the fault as bug 59432 (opened 2026-02-20, unconfirmed), where the maintainer's
  question of which flags are not set, and when, stands unanswered, and our trace answers it. It offers no
  code: Wine's Developer FAQ refuses code made by a language model. Posting it is on his word.
  **Posted 2027-01-01 on his word ("Post it"):** comment 8 of bug 59432 (https://bugs.winehq.org/show_bug.cgi?id=59432#c8),
  by the account that filed bug 60262; read back, it equals the draft. A reply there is read when James says
  one has come.
- **HD9. A tracking issue** for this build, as #29 and #35 were for theirs. It is public the moment it is filed.
  **Recommended: yes,** opened when the build starts, its text shown to you first.
- **HD10. The probes HP1 and HP2,** each on your word (HP4 is done: "Run HP4", 2026-12-22). Both need the
  probe wrapper's Steam, so the game there must be closed. (Both ran and passed the same night, on his "Yes".)
- **HD11. When the row lands** (3.7). From HB7 until HL1 and HL2 have passed and the guide's first line is taken
  out, the release check refuses every release: the ones waiting now are wrapper-modes' (KL1b, #29) and the
  all-accounts check (AP1). **Recommended:** HB7 is committed only when you are ready to do HL1 and HL2 soon
  after it, and any release you want first goes out before HB7. The other answer is to let a release carry the
  row with its tile and a guide that says "not released", which CLAUDE.md's rule forbids today.
  **James, 2026-12-23: "Do HB7".** The row is on `main` from that day; no release went out first, so
  wrapper-modes' release (KL1b, #29) and the all-accounts check (AP1) now wait for HL1 and HL2.

## 7. Exit criteria

1. HP1, HP2, HP3 and HP4 passed (all four have, 2026-12-22).
2. HB1 to HB8 built; every test file green on the last commit; every mutant of section 5 seen red, or struck
   with its reason.
3. No byte changed in either shipped game's launcher, installer, setup or app builder, nor in
   `common/install-core.sh`, `common/update-games.sh` or `common/updates.sh` (`git diff --stat` of the build
   names none of them), and both games still start on the Studio.
4. HL1 and HL2 passed on the Studio.
5. HL3 passed on the MacBook, or James has said the release does not wait for it. **Met 2026-12-30, by his word** (4.3, HL3's record).
6. The guide exists, starts with its "Not released" line, and says what the installer changes in Wine.
   CLAUDE.md, `CHANGELOG.md` and this plan's as-built header are true.

## 8. Rollback

- **Before the release:** nothing of this reaches a player. On a Mac of ours: a game ended and its upload seen
  first (the saves are in the wrapper); then the game's app and `wrapper-684450.app` to the Trash, the state
  folder to the Trash, `_update/installed/684450` removed.
- **The row** can be taken out of `common/games.tsv` on `main` while no release carries it, with the ID out of
  `l1w_games` in the same commit. Once a release carries it, it is never removed (CLAUDE.md): a game that must
  go is then said to be withdrawn in its guide, and its installer made to say so.
- **The video fix alone:** `bash tools/fit-wrapper.sh <wrapper> --video-fix-off` puts Wine's own byte back, and
  later updates leave it; the game plays with black videos.
- **The Documents folder alone** (back to the Mac's Documents), with the game and its Steam closed and the
  upload seen: the folder `Paradox Interactive/Surviving the Aftermath` is copied with `cp -Rp` from the
  wrapper's `Documents` to the same place in the Mac's own, so that Steam finds every file it has a record of;
  then the wrapper's folder is moved aside, and Wine makes its link again at the next start. Later runs of fit
  leave the link (the wrapper has had the game). This is HP1 the other way round, and is as measured as HP1 is.
- **The shared tests:** each change is an added entry; reverting the commit gives the two-game form back.

## Review corrections (triple-check 2026-12-22)

Pass 1: five lenses on Fable 5.2 (architecture, security, correctness, a builder that built HB1 to HB3 and HB7
in a scratch copy, and the facts of Wine, Steam and macOS), each verdict build-ready-with-fixes. Every blocker
was read again here before it was folded. What changed in the plan:

**Blockers**
1. **Fit would change any wrapper `STA_WRAPPER` named** (security, architecture), among them Cities: Skylines
   II's, before the later stop refused it. Now fit changes only a wrapper marked for 684450 (3.3; 3.2 step 4;
   HT2, HT4).
2. **Nothing stopped fit while Steam or Wine held the wrapper** (security, architecture): the link could go from
   under a signed-in Steam. Surviving Mars's own test is carried in (3.3; exit 3; HT2).
3. **HP2's pass named a line the game never writes** ("the Founder's Pack"; correctness). It now names the two
   lines the logs of 2026-12-22 hold (4.1).
4. **Four mutants could not be seen red** (builder): `rm -r` on a link removes only the link, and three of
   HT1's had no case that could show them. HT1 and HT2 are rewritten with cases that do, and a gate on the
   script's text (5).
5. **The wrapper's own program removes a real Documents folder** when its key is 1 (the facts lens, from a later
   version's source; confirmed here in the pinned version's compiled file). Part A now makes the key 0 first;
   HP4 measures it and can send part A back (1.3, 3.3, 4.1, HD2).

**Should-fix, folded**
- A kept copy of the original file in Wine's `lib` folder would be registered at a prefix update. No copy is
  kept; the way back writes the byte back (1.2, 3.3).
- A switch back that the next update undid. Now `--video-fix-off` leaves a note that later runs respect (3.3,
  HL2).
- "The wrapper has had the game" was one file (`remotecache.vdf`), looked for in a form that can print an
  account's number. Now three signs, a loop, and unknown counts as yes (3.3, HT2).
- Sha256 values given to the script by variables of the environment. Now the script reads none; the test swaps
  them in a scratch copy (HT1).
- Exit 5 has one meaning in three shared places, and this game's case is another. The game no longer uses it
  (1.4, 3.5); `common/update-games.sh` stays generic.
- Where fit stands in setup: after the real closing, in a second call under `--check`, and not at all with no
  wrapper (3.5).
- HB2 and HB3 could not end green: HT3 leaned on the guide (HB7), and one list of
  `common/test-wrappers.sh` holds three files that land in three steps. Split (3.6, 4.2, HT3).
- Nothing tied the engine's pin to the video fix's constants. HT3's third leg does.
- A release could have carried the row before the installer was seen to work. A seventh question of the release
  check, and HD11 (3.7).
- The public guide would have shown a pasted line for `main` before any live step. It shows none until the
  release (3.7, 4.3).
- Section 8's way back for the Documents folder contradicted 3.3. Rewritten as HP1 the other way round.
- HP1's commands: the copy keeps the files' times, the link is removed by the guarded form and never moved with
  a slash, and the lines Steam must not write are named (4.1).
- HL1 passed on the Studio with part A doing nothing. It now looks into the wrapper (4.3).
- The shim's bare-name form could not tell wrappers apart. The shim makes the launcher's test (3.5, HT6).
- The launcher's list: `ENGINE` and line 98 rewritten, not removed; `signed_in` and the stop-steam markers
  joined to rule 14; one kept difference in rule 2 (3.4, 3.6).
- 3.2's settings one to a line, with `SETUP`; the contract's demands the plan had not stated (1.4).
- What a log can hold: the second Paradox option, the Steam ID in `Player.log`; a command line in a record is
  cut at the program's name (1.1, 3.8, 4.1). One probe log in the workspace still held an account's ID; it was
  redacted on 2026-12-22.
- HD3's "no installer here has changed a file of Wine" was false as worded. Reworded.

**Minor, folded:** `common/make-wrapper.sh:210-214` (was 197-202); `shellpath.c:3019` (was 3018); Surviving
Mars's installer lines 163-169, 172-209 and 214-241; `common/test-paths.sh:121-135` and its list at 99-118;
section 0's count; the 3,039 lines; seven parity mutants; four copies in HT5; HL2's words; what 1.2 says of a
reader with only the other flag; the files 1.5 had not named (`common/test-launcher-parity.sh:336`,
`common/test-update-notice.sh:192`, five lines of `common/test-wrappers.sh`); the four fixture-driven tests
joined to "generic"; the log's folder joined to HD5.

### The fold re-checked (one fitted pass, the same day)

One agent on Fable 5.2 read the fold against itself and against the code, and found no blocker: a wrapper the
installer makes cannot reach step 4 unmarked (`common/make-wrapper.sh:236-241` marks and closes before it moves
into place), nothing is written by Surviving Mars's setup before its line 200, and what fit writes passes
`_l1w_close`. Its findings, each read again here and folded:

- **An unmarked wrapper with the game in it was a dead end:** the resolver's last step would hand it to the
  installer, fit would refuse it, and every run would stop. `game_wrapper` now takes only a marked one (3.2),
  setup says its line (3.5), and HT4 and HT5 have the case.
- **`game_running` in its new form matched every wrapper when setup had found none,** and the shim's source of
  "this wrapper's prefix" was not said. Both are said now (3.5; HT5, HT6).
- **Two mutants still had no case that could show them** (the slash, `od`'s two outputs). Each has one now, and
  two more say what makes them red (HT1, HT2).
- Smaller: `umask 077` and "reads no other file" in fit; fit by hand and the launcher's lock; the Intel line in
  setup; when `common/make-wrapper.sh` removes the links; the "absent" row's line; the parity test's line 336
  (was 340); `--check` with a wrapper; what exit 1 promises; `l1w_mark` is `:200-223`; the fixtures and the
  identifier check; what of 3.6 was not built in the scratch copy.

Not reached by that pass, and so as the first pass left them: `common/test-launcher-parity.sh:259-292` and
`common/test-wrappers.sh:444-496` beyond the lines sampled, `own_bundle` in Surviving Mars's `make-app.sh`, and
the fixtures of `common/test-check-release-move.sh` in detail.

**Not taken,** with the reason:
- *`common/mac-inventory.sh:127`* (builder): the list is at 129, read here and by the correctness lens.
- *A probe of what Steam does with a missing recorded file* (facts lens): the design no longer leans on the
  answer. A link is left wherever the wrapper has had the game, and section 8 copies before it moves.
- *A neutral sentence for exit 5 in the shared scripts* (architecture, builder): it would change words the two
  games' players read, in three shared files, for a case this game can do without.
- *The patch's applying held by a test* (correctness, builder): Wine's source is not in the repo and tests use
  no network; it is done once by hand and recorded (3.3).

**Findings beside this plan,** for James: a direct open of either shipped game's wrapper runs the same program
with the key at 1. HP4 showed what that does: a real folder at one of the six names is deleted with what is
in it. In those wrappers the six are links or absent, and nothing of those games lies in Documents, so nothing
of theirs is at risk; it is a reason never to keep anything in a wrapper's `Desktop` or `Documents` by hand. And the identifier check has no class for Paradox's two values.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-22 | 1 | architecture; security and privacy; correctness; builder simulation with the test-plan audit; facts of Wine 11.0, Steam and macOS | five agents, one of which built HB1 to HB3 and HB7 in a scratch copy and ran 17 test files; inline rechecks of every blocker; the wrapper program's compiled file read here | Fable 5.2 | `1925dcc` | build-ready-with-fixes |
| 2026-12-22 | 1, the fold re-checked | the fold against itself and against the code | one fitted agent; its findings read again inline and folded | Fable 5.2 | `1925dcc` | build-ready-with-fixes, folded |

Key paths: `common/install-core.sh`, `common/wrappers.sh`, `common/paths.sh`, `common/games.tsv`,
`common/make-wrapper.sh`, `common/check-release-move.sh`, `common/test-game-contract.sh`,
`common/test-launcher-parity.sh`, `common/test-launch-lock.sh`, `common/test-launch-feedback.sh`,
`common/test-launcher-steam.sh`, `common/test-update-notice.sh`, `common/test-wrappers.sh`,
`common/test-paths.sh`, `common/test-launcher-builders.sh`, `common/test-make-installer-app.sh`,
`common/test-make-launcher-app.sh`, `common/mac-inventory.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`surviving-mars-relaunched/make-app.sh`, `surviving-mars-relaunched/scripts/install.sh`,
`surviving-mars-relaunched/scripts/setup.sh`, `cities-skylines-2/scripts/install.sh`.
