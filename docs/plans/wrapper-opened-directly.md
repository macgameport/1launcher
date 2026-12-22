# A wrapper opened directly — make the double-click harmless

**Status: Triple-checked 2026-11-30 — build-ready-with-fixes (pass 1b), folded.** Drafted 2026-11-30; pass 1
said needs-rework and was folded the same day; the fitted re-check of that fold (pass 1b) found no blocker,
and its fixes are folded too. Of the probes only Q6 has run (2026-12-03, section 3a: a sign-in window came),
and of the build only option N's words are written (below); candidate A's build begins at its step O0, on James's word. Tracking: #27 (refs #27). Commits go to `main` (CLAUDE.md, "Branches: only when required").
> **🔧 As-built (2026-12-03): option N built, candidate A not started.** **Option N was released in `v0.5.0`
> (2026-12-17), and #27 was closed on 2026-12-03.** On James's word ("Now"), after Q6
> (3a). The words of 5.4 that N needs, written on `main` that day (in `v0.5.0`'s section of `CHANGELOG.md` since):
> - **The four messages.** Cities: Skylines II's sign-in die (`launch-cs2-dxmt11.sh:341`) now says to sign in in
>   Steam's own sign-in window, ticking "Remember me", then relaunch, or to relaunch and sign in when it opens;
>   Surviving Mars's (`launch-relaunched.sh:405`) to start the game again and sign in when that window opens. Both
>   keep the sentence on the question from macOS (parity rule 10). The two update dies (`:402`, `:474`) now say
>   "Start the game again and choose Update first.": a Steam that stopped mid-update leaves the manifest pending,
>   so the next start asks again (`update_pending`).
> - **The guides.** `cities-skylines-2/INSTALL.md`'s three lines (the update without the launcher, Verify, the
>   troubleshooting row) point to a new section, "Steam in the game's wrapper", before Troubleshooting; the same
>   section is in `surviving-mars-relaunched/INSTALL.md` after "The wrapper's name". Each gives OD5 (a)'s Terminal
>   line, whose settings copy that game's installer (`scripts/install.sh`, where a visible Steam signs in at
>   install), with the `.crash` cleared first and `& disown`. Tested in scratch homes under zsh and bash with a
>   compiled stub for `wine64` (DYLD_FALLBACK_LIBRARY_PATH arrives), and the deployed resolvers find both real
>   wrappers on the Studio. **Run once for real on 2026-12-03 (3a, "NL1"):** in the Studio's Surviving Mars wrapper
>   it drew Steam's window in about 11 s.
> - **Tests.** OT15 is in `common/test-wrappers.sh` with mutants 25 to 29, each seen red; its allow-list is keyed
>   by file and text, not line number. `common/test-launcher-parity.sh` MUTANT=20 re-aimed at the new words; 20
>   and 22 seen red.
>
> Deviations: the Surviving Mars guide gets the Terminal line too, though none of its lines sent anyone to the
> wrapper's Steam (OD5's fallback is owed to both games); the 45 s hint ("Still signing in. If macOS asks a
> question, answer it…") is unchanged; the Cities: Skylines II section says that on the 11.16 engine of its step 6
> Steam's visible windows are black, so the way is untried there. Not done, as they belong to A: 5.4's sentence in
> step 2, the redirect sections, the root `CLAUDE.md` row, OT16. Verify against: the four lines above,
> `cities-skylines-2/INSTALL.md` and `surviving-mars-relaunched/INSTALL.md` § "Steam in the game's wrapper",
> `common/test-wrappers.sh` (OT15), `common/test-launcher-parity.sh:133`.

Written by an agent from the issue, the code and this Mac's wrappers, read only: nothing was opened, and no
Wine, Steam or game was started for it. What each pass found and where each finding went is at the foot
("Review corrections").

The fault (#27, split out of decision WD6 of `docs/plans/wrapper-names.md`): a Wine wrapper is an app, so it
can be double-clicked. Opened that way it runs Wineskin's own program, outside the game's launcher and its
lock. On one kind of wrapper that starts Steam; on the other it shows Wineskin's settings window.

Words used below. **A direct open** is a wrapper opened as an app: a double-click in Finder, `open`, a pick in
Spotlight, "Open With" on a file. **Wineskin's program** is `Contents/MacOS/wineskinlauncher`, the file a
wrapper's `CFBundleExecutable` names. **A Porting Kit wrapper** was made by the Porting Kit app, or cloned
from one. **An installer-made wrapper** was made by `common/make-wrapper.sh`. **The game's app** is the small
app a player is meant to click (`Cities Skylines II.app`, `Surviving Mars Relaunched.app`); **the Steam app**
is `S734M.app`. **The redirect** is candidate A of section 4. `<workspace>` is Cities: Skylines II's
workspace (`bash common/paths.sh` prints it as `CS2_WORK`).

## 0. Decided already

| # | Decision | Source |
|---|---|---|
| 1 | This is its own piece of work, not part of the rename | `docs/plans/wrapper-names.md`, WD6 and "Answered 2026-11-20" |
| 2 | A plan first, checked before any code; a probe before the plan's design is taken as true | #27, "The idea in #26 (not checked)" |
| 3 | A wrapper is found by its marker, never by its name | `common/wrappers.sh:2-5` |

Everything else is open, and section 6 puts it to James.

## 1. What is known

### 1.1 Two kinds of wrapper, and they do different things when opened

| | A Porting Kit wrapper | An installer-made wrapper |
|---|---|---|
| `Program Name and Path` in `Info.plist` | `/Program Files (x86)/Steam/Steam.exe` (read 2026-11-30 on the Studio's three, `plutil -p`) | `/nothing.exe` (the `Info.plist` kept from probe P3, `<workspace>/wrapper-names-p3/Info.plist`, read 2026-11-30) |
| A direct open | "starts that wrapper's own Steam, outside the launcher and its lock" (#26, seen on the MacBook on 2026-11-17; the index there held one use of the Surviving Mars wrapper from that day: `wrapper-names.md`, "W3 on the MacBook", the `mdls` table). Not measured beyond that: no record of the processes or of what Steam did | Wineskin's settings window (Install Software, Winetricks, Advanced, Quit) and no Wine. On Quit Wineskin rewrote `Info.plist`: every key kept, mode 666 kept, one value changed, `use start.exe` from 1 to 0 (P3, 2026-11-18, `wrapper-names.md` 1.5) |
| `use start.exe` today | `false` on all three of the Studio | 1 as made (the same kept file) |
| `CFBundleName` | "Steambuild Metal" | the file name it was made under, without `.app` (P3) |
| `Contents`, the prefix | `drwxr-xr-x` (the Studio's, read today; the MacBook's, W3 step 0) | `drwxrwxrwx` (P3; #29) |

Common to both, read today on the Studio's three and in P3's record: `CFBundleExecutable` is
`wineskinlauncher`, a Mach-O x86_64 file of 199,536 bytes; `Contents/MacOS` on the Studio's three also holds
`._wineskinlauncher`, 187 bytes, so a listing of that folder has two names before any change; `NSBGOnly` is
"1"; `Info.plist` is mode 666 in every wrapper, Porting Kit's too; the signature is ad hoc with
`Info.plist=not bound` and `Sealed Resources=none` (`codesign -dv` on the game's wrapper today; P3 for an
installer-made one, where `codesign --verify` already fails). So `Info.plist` can be changed without breaking
a seal, as the marker's write already does (`common/wrappers.sh:189-212`). Each wrapper declares
`CFBundleDocumentTypes` with the extension `*` (read today), so Finder offers it under "Open With" for any
file. Each also holds `Contents/Wineskin.app`, Wineskin's configuration app, reachable through Show Package
Contents.

**What else a direct open may do, from the review's reading of Wineskin's older source, not measured on
3.0.6_2:** Wineskin's program stays alive for as long as any `wineserver` runs on the Mac (it asks by name);
when the wineserver it watches ends, it sets `Info.plist` to mode 666 (and, in the older source, `drive_c` to
777 with everything in it), runs `wineserver -k` for the prefix, and writes `Info.plist` whole from what it
read at its start. Q1 reads each of these.

### 1.2 What our code does with a wrapper's own program

- **It is run once, when a wrapper is made**, to make the prefix: `common/make-wrapper.sh:188`
  (`wineskinlauncher WSS-wineprefixcreate`). The same script tests that the file is there and executable at
  `:148` (in the template) and `:242` (after the move into place). `git grep` for `wineskinlauncher` in code
  files finds no other use: the three lines above and two test fixtures
  (`common/test-make-wrapper.sh:138-198`, `cities-skylines-2/scripts/test-make-steam-shortcut.sh:133`).
- **No launcher runs it.** Cities: Skylines II's launcher runs `$SS/wine/bin/wine64`
  (`cities-skylines-2/launchers/launch-cs2-dxmt11.sh:132`, Steam at `:329`, the game at `:455`). Surviving
  Mars's runs `$ENGINE/bin/wine64` (`surviving-mars-relaunched/launch-relaunched.sh:97`, the game at `:526`).
  The Steam app's program runs `wine64` too (`cities-skylines-2/scripts/make-steam-shortcut.sh:214`), and so
  does the installer (`common/install-core.sh:181`).
- **The lock a direct open goes around** is a symlink in the prefix, `.launcher.lock`
  (`launch-cs2-dxmt11.sh:237-254`, `launch-relaunched.sh:219-236`). Wineskin's program knows nothing of it.
- **What a launcher does when it finds a Steam it did not start:** it uses it. Cities: Skylines II says
  "Steam is already running…" and goes on if the log shows a logon (`:333-336`); Surviving Mars the same,
  and it skips its licence wait (`:398-399`). So a Steam left by a direct open is taken over without a word.
- **Four launcher messages and three lines of a guide send the player to the Steam inside the wrapper.**
  The launchers: `launch-cs2-dxmt11.sh:341` (the sign-in failed: "open Steam inside the wrapper") and `:402`
  (Steam left during an update: "Open Steam inside the wrapper"); `launch-relaunched.sh:405` ("open Steam in
  the <wrapper's name> wrapper") and `:474` (the same words as `:402`). The guide:
  `cities-skylines-2/INSTALL.md:406`, `:436` ("In the Steam inside the wrapper, right-click the game…") and
  `:560`. On a Porting Kit wrapper a direct open is how that is done by hand. **On an installer-made wrapper
  the advice cannot be followed today:** a direct open shows Wineskin's window and no Steam (1.1). That is a
  fault of the words, found while reading for this plan, and it stands whatever this plan does.
- **Four other places name the wrapper's Steam and stay as they are:** `INSTALL.md:168` (step 2 of the hand
  route), `launch-cs2-dxmt11.sh:220` and `cities-skylines-2/scripts/setup.sh:297`, `:299`. Each names a step
  of the guide for a wrapper before its first setup. Such a wrapper carries no marker, and the redirect is
  written only into a marked wrapper (5.2), so on it a direct open is still Wineskin's.
- **`common/test-launcher-parity.sh` pins the sentence of `launch-relaunched.sh:405`:** its rule 10 (header
  `:21-24`) asks for a `die` that names the question from macOS, and its MUTANT=20 (`:133`) is a `sed` on
  the words "Otherwise open Steam".
- **A wrapper is cloned whole in two places**, and a clone carries everything in `Contents`:
  `make-steam-shortcut.sh:126` (`cp -Rc`, then marked `steam` at `:128`) and
  `surviving-mars-relaunched/tools/split-wrapper.sh:128` (marked at `:132`).
- **Where each setup already acts on a wrapper:** the rename, through `wmover`
  (`cities-skylines-2/scripts/setup.sh:169-173`, for the game's wrapper and the Windows Steam's;
  `surviving-mars-relaunched/scripts/setup.sh:119-123`, for the game's only). A new wrapper is marked at
  `make-wrapper.sh:236-239`, in its build folder (`:104-106`), before it is moved into place (`:241`).
- **A wrapper is marked only when it is made or renamed.** One under an old name is unmarked
  (`common/move-wrappers.sh:13-14`); the rename is declined by `L1_KEEP_WRAPPER_NAMES=1` (`:97-98`) and
  skipped while Steam or the wrapper's Wine runs (`:159-161`). And a wrapper the player names in
  `CS2_WRAPPER` or `SM_WRAPPER` is taken as it is, wherever it lies and marked or not
  (`common/wrappers.sh:104-109`), while `l1w_fails` passes over anything that is not a direct child of
  `~/Applications` (`:69`). **Under the installer that variable is always set:** the installer exports it
  for the wrapper it chose (`common/install-core.sh:173`) and says in `L1_WRAPPER_GIVEN` whether the player
  had given it (`:328-329`); each setup drops the variable when the installer chose
  (`cities-skylines-2/scripts/setup.sh:126`, `surviving-mars-relaunched/scripts/setup.sh:111`). So only
  after that line does a set variable mean "the player named this wrapper".
- **Each setup deploys `common/wrappers.sh` beside its launcher** (`cities-skylines-2/scripts/setup.sh:441`;
  `surviving-mars-relaunched/scripts/setup.sh:235`), and `common/check-deploy.sh:21` compares the copy. That
  copy is the only `wrappers.sh` a player without a checkout has.
- **The apps a direct open could be sent to carry a marker of their own:** `L1Role` `game` with
  `L1SteamAppID` (`cities-skylines-2/scripts/make-shortcut.sh:247-248`,
  `surviving-mars-relaunched/make-app.sh:171-172`) and `L1Role` `steam` (`make-steam-shortcut.sh:262`).
  14unch3r finds them the same way, and counts an app only when it is a folder and not a symlink with a plain
  `Info.plist` of at most 1 MiB that parses (`common/launcher-window.swift:141-147`).
- **No test fixture of a wrapper has a `CFBundleExecutable` or a program in `Contents/MacOS`** (`grep`: 0 in
  both `test-setup.sh` files and `common/test-wrappers.sh`). The fixtures are at
  `cities-skylines-2/scripts/test-setup.sh:236`, `:667`, `:762`;
  `surviving-mars-relaunched/scripts/test-setup.sh:168`, `:282`, `:328`, `:337`; `mkw` in
  `common/test-wrappers.sh:81-98`; `mk_template` in `common/test-make-wrapper.sh:126`.

### 1.3 The wrappers that exist

| Where | Wrappers | Kind | Source |
|---|---|---|---|
| The Studio | `wrapper-949230.app`, `wrapper-0.app`, `wrapper-3215050.app` | all three Porting Kit wrappers ("Steambuild Metal", Steam named as the program) | `bash common/wrappers.sh list` and `plutil -p`, 2026-11-30 |
| The MacBook | the same three roles, renamed at W3 | Porting Kit clones | `wrapper-names.md`, "W3 on the MacBook" (2026-11-23); not read again |
| A player who followed `cities-skylines-2/INSTALL.md` by hand | the game's wrapper, and the Windows Steam's if they built the Steam app | Porting Kit wrappers | `INSTALL.md:156-170` |
| A player who pasted the installer's line (published since 2026-11-16) | the game's wrapper | installer-made | `common/install-core.sh:405-416` |
| A store wrapper cloned from an installer-made game wrapper | the Windows Steam's | installer-made, by inheritance | `make-steam-shortcut.sh:126` |

Porting Kit itself is installed on the Studio (`/Applications/Porting Kit.app`, seen 2026-11-30). Whether its
library lists the three wrappers was not looked at (`wrapper-names.md`, "W2 on the Studio", step 8).

### 1.4 The issue's urgency condition was not met

#27 says the work becomes urgent "if a renamed wrapper is still offered on the MacBook at W3 step 6 … and
neither the rename nor a `.noindex` folder clears it". The records:

- The MacBook, W3 step 6 (2026-11-23 and 24): "No wrapper for any of the twelve words" in the index, and typed
  into Spotlight's window "No wrapper in any row". What Spotlight had learned from the one use "did not follow
  the file to its new name". Branch B, the `.noindex` folder, was not needed.
- The Studio, W2 (2026-11-23): Spotlight offers none of the three (#28's first comment).
- WD6's other condition, a wrapper shown where apps are browsed: not met (P2: none of the scratch apps in the
  Apps view).

The routes left to a direct open:

| Route | Closed by the redirect (A)? | By Wineskin's own value (B)? |
|---|---|---|
| A double-click in Finder, in `~/Applications`, where the three sit beside the apps | yes | the Steam start only |
| `open <wrapper>` typed by hand | yes | the Steam start only |
| "Open With" on any file: every wrapper declares itself for the extension `*` (1.1) | yes; `l1-open` ignores the document | no: Wineskin's program is still what runs |
| A player doing what a launcher's message tells them to on a Porting Kit wrapper (1.2) | yes, so the words change (5.4) | yes for Steam, so the words change too |
| Porting Kit's Play, if its library lists the wrapper. The review read Porting Kit 7.0.2's code: it names `<wrapper>/Contents/MacOS/wineskinlauncher` by its path. Not re-read here | **most likely no**: a call by path does not pass through `CFBundleExecutable` | yes for Steam |
| Holding Option or Fn at a double-click, which in Wineskin's older source brings `Wineskin.app` (not checked in 3.0.6_2) | yes: the door closes, and 5.4 says where Wineskin's window still is | no |

### 1.5 Not known

- What Wineskin's program does at a direct open, step by step, on 3.0.6_2. Its source was not read; 1.1 is
  two observations and a reading of older source.
- Whether it reads `CFBundleExecutable`, and whether its rewrite of `Info.plist` puts that key back. P3 saw
  one rewrite keep every key; it did not change this one first.
- **Whether a `wineskinlauncher` started by its path still works when it is no longer the bundle's named
  program.** CoreFoundation may then take the program's info dictionary from the binary and not from the
  bundle, and the program may not load its app delegate (the review's reading of the open `CFBundle_Main.c`;
  not verified on Apple's build). That would break the `WSS-…` commands `Contents/Wineskin.app` and Porting
  Kit send it. That it takes such commands at all is known here only from `make-wrapper.sh:188`.
- **Which program a double-click runs after the key is changed.** LaunchServices keeps a record of each
  app's program, and keys it on the modification time of the `.app` folder itself. A rename over
  `Contents/Info.plist` does not change that time: `wrapper-0.app`'s folder is dated 2026-08-22 and its
  `Info.plist` 2026-11-23 (read 2026-11-30). If the record wins, the redirect is written and a double-click
  still starts Steam. Q2 measures it.
- Whether Wineskin or Porting Kit can update a wrapper in place, and what that replaces. Without Wineskin
  Winery there is most likely no master wrapper to update from.
- Whether macOS asks anything new at the next start through `wine64` once the bundle's program is another
  file. After a rename it asked about the microphone again and Steam waited (`wrapper-names.md`, "W2 fold";
  its finding at `:1450-1454` is that the question's subject is `wine64`'s path).
- **Whether a Steam started with `-silent` whose saved sign-in has expired shows a sign-in window.** If it
  does, the launcher's own start is the way to sign in again. If it does not, a direct open is today the only
  hand way on a Porting Kit wrapper, and there is none on an installer-made one. Q6 measures it. **Measured
  2026-12-03 (3a): with the token gone, a window came within 10 s, in the Windows Steam's wrapper.**
- Whether `plutil -replace` on `Info.plist` in place keeps mode 666 (the hand undo of section 11 uses it).
- How many players have installed, and of which kind.

## 2. Target

1. A direct open of a redirected wrapper starts no Wine and no Steam, shows nothing of Wineskin's, and
   changes no file in the wrapper.
2. It does the thing the player most likely meant (section 6, OD3).
3. A game started by its app, by 14unch3r or by `boot-verify.sh` starts as before: no new question from
   macOS, and the same time to the game's window within the spread P4 measured (26 to 28 s on the Studio for
   Surviving Mars, launcher start to its step 5 plus `frame-fix`'s first sighting; for Cities: Skylines II,
   `boot-verify.sh`'s "game up at" figure).
4. Wineskin's own tools still work on a wrapper for someone who goes looking for them, or the guides say
   plainly which do not and that `unredirect` is the step before using them.
5. One command puts a wrapper back as it was, **and it stays back**: no later setup or update redirects it
   again until the player asks.
6. No message and no guide of ours tells a player to do something that no longer works.
7. Setup and `--check` say of every wrapper they handle whether a double-click is redirected, and why not.

Not a target: Spotlight (#28), the modes inside an installer-made wrapper (#29), a guard against two Steams
on one account, a wrapper that is not marked, Porting Kit's Play (1.4).

## 3. Probes, before any code

Each runs only on James's word, on the Studio. **None touches the three real wrappers.** The scratch wrappers
live in `<workspace>/wrapper-opened-directly/`, which is not `~/Applications`, so no resolver of ours finds
one (`common/wrappers.sh:69`, `:84`), and each is marked with the app ID 999999, which no game has, as P3
did. Outputs go to the same folder. Afterwards the scratch wrappers go to the Trash.

**Scratch A, installer-made, no Steam in it:** made by `common/make-wrapper.sh --wrapper
<workspace>/wrapper-opened-directly/l1-q-a.app` with Surviving Mars's engine pin
(`surviving-mars-relaunched/scripts/install.sh:40-42`) and `L1_DOWNLOADS` naming Surviving Mars's workspace,
`probe-ml2/downloads`, which holds that pin's file and the template (sizes match the pins, read 2026-11-30;
the script checks the sha256). So nothing is downloaded. (Cities: Skylines II's pin is on this Mac too, in
`probe-f8/downloads`.) Beside A, a scratch app `l1-q-game.app` marked `game` 999999 whose program writes a
line to a file. **Scratch B, for Q5 and Q6 only:** an APFS clone (`cp -Rc`) of the Windows Steam's wrapper,
made with no Steam of it running, re-marked 999999 at once.

Preconditions of every probe: no Wine runs in any wrapper on the Mac (no `wineserver` of this user), since
Wineskin's program waits on any; and the listing of `Contents/MacOS` and a copy of `Info.plist` are taken
first.

| # | What is done | Read | Pass | What each outcome decides |
|---|---|---|---|---|
| Q1 | The "before". `drive_c/windows/notepad.exe` is checked to exist in A (else another program that does is named). `Program Name and Path` is set to it, `use start.exe` recorded. James double-clicks A and closes Notepad if it came. **Q1b:** the value is set back to `/nothing.exe` and A is opened once more. **Q1c**, the control for Q3: from Terminal, `wineskinlauncher` with no argument, then with `WSS-wineserverkill` (a command taken from the older source; if 3.0.6_2 does not know it, "not recognised" is the record, and Q3 (a) repeats whatever Q1c got) | the processes holding A's prefix (`lsof`, never the command line); how long `wineskinlauncher` lives after Notepad closes; `Info.plist` before and after, compared whole (`plutil -convert xml1 -o -`); the modes of `Info.plist` and `drive_c` before and after; Wineskin's lock folder in `/tmp`; whether a `wineserver -k` ran; **the line `ps -axo pid=,comm=` prints for the running `wineskinlauncher`, recorded as printed**: 5.2's test for one and OT23's stub are written from it | A reading, not a test | Notepad came: a direct open runs the named program, which is the Porting Kit case without Steam. Q1b shows Wineskin's window: candidate B's premise holds. **Neither Notepad nor the window came: stop, and the plan is redrawn** before any other probe. The modes changed or a `wineserver -k` ran: the harm of a direct open in 1.1 is measured, and it goes into OD1's weighing |
| Q2 | The redirect. `Contents/MacOS/l1-open` is added to A. For the probe it does what the real file will: it finds the one app beside it marked `game` 999999 and runs `open` on it; in a second round, with that app moved away, it shows the alert with `osascript`. **At every run it first appends a line to a file in the scratch folder: the time, its `$0` and its arguments.** `CFBundleExecutable` is set to `l1-open` by a write of the form of `l1w_mark`. **(a) the write alone:** James double-clicks A, then `open <A>` from Terminal, each twice in a row. **(b) after `touch <A>`**, and after `lsregister -f <A>` if (b) still runs the old program: the same four opens | each time: which program ran, read from `l1-open`'s own line and from there being no `wineskinlauncher` process, not from `ps` of a script that has already ended; the scratch app's line; LaunchServices's record of A's program (`lsregister -dump`, A's entry only); the processes holding A's prefix; whether the alert comes to the front; any dialog of macOS's, App Management's "modify apps" among them (James says); `log show` for that minute, searched for `deny`, `reject` and `quarantine`; `file l1-open` and the Mac's architecture; `Info.plist` afterwards, and its mode after a `plutil -replace` in place on a copy | In (a) or (b): `l1-open` ran every time, the scratch app's line is written, no process holds the prefix, no dialog, `Info.plist` identical | (a) passes: the write alone is enough; the touch stays in 5.2 as a belt. Only (b) passes: 5.2's touch is what makes the redirect real, and `lsregister -f` joins it if that was needed. Neither: A is out, and B is the candidate. macOS shows a dialog or refuses: A is out. The mode did not survive `plutil -replace`: section 11's hand line gains a `chmod 666` |
| Q3 | Wineskin against the redirect, with A as Q2 left it. **(a)** the two Terminal runs of Q1c again. **(b)** James opens `Contents/Wineskin.app` through Show Package Contents and presses one button that calls the launcher, Kill Wineskin Processes; then looks in Advanced and its Tools for an update of the wrapper; then quits. **(c)** if an update is offered and can run, he runs it; if it asks for a master wrapper that is not there, that is recorded and (c) is not run. **(d)** A is unredirected, opened directly so that Wineskin's window is up, the redirect is written while it is up, and then Quit is pressed. **And the reverse:** on a redirected A, Wineskin's window is brought up by running `wineskinlauncher` by its path; the undo is written while it is up (the keys of 5.2's `l1w_unredirect`, by hand); Quit is pressed | for each: what came up and what was printed, against Q1c; `CFBundleExecutable`, `L1WrapperExecutable` and `l1-open` afterwards; every other key that changed | (a) behaves as Q1c did. (b), (c): the key and the file are still there. (d), both ways: both keys, the keep key and the file after Quit | (a) or (b) differs from the control: Wineskin's tools do not work on a redirected wrapper. **That leads to OD4**, not straight to B: accept it, say so in the guides, and name `unredirect` as the step before using Wineskin's tools; or take B. (b) or (c) puts the key back: setup writes it again at its next run (5.2, row 2). An update replaces `Contents/MacOS` whole: a double-click then meets a macOS error until the next setup or the hand line (section 11); OD4 weighs that too. (d) undoes the redirect or the undo: 5.2's refusal of both writes while a `wineskinlauncher` of the wrapper runs is what prevents it, and stays; (d) keeps both: the refusal stays as a guard, and a later check may strike it |
| Q4 | Porting Kit, looked at and nothing pressed: James opens Porting Kit and reads its library | whether any of the three real wrappers is listed, and under what name | A reading | None listed: Porting Kit is no route on these Macs. Listed: its Play is a direct open by a door the redirect most likely does not cover (1.4). The guides say so; no live step presses Play on a real wrapper |
| Q5 | A start through `wine64` with the bundle's program replaced, where a Steam can sign in. James confirms Steam is closed everywhere else on the account. Steam is started in B through a scratch copy of the Steam app's `launch` file whose `WRAPPER` names B (so the start has the form of `make-steam-shortcut.sh:180-184`, `:214`). One start is made and discarded: B is at a new path, and that start may be asked about the microphone. Then one start before the redirect and three after it, each ended by a clean `-shutdown`. **B is redirected by exactly 5.2's write:** the file, then the plist, then `touch <B>`, and `lsregister -f <B>` if Q2 (b) needed it | seconds to "logon OK" in the prefix's `connection_log.txt`, each time; `log show` for `tccd` lines with `AUTHREQ_PROMPTING`; whether Steam's window drew; `codesign -dv` of B before and after | Each of the three signs in within 10 s of the one before the redirect, with no `AUTHREQ_PROMPTING` line the one before did not have | Pass: target 3 can be met, and the first live step may run on a real wrapper. A new question after the redirect: it costs every install one more question from macOS, as the rename did; James decides whether the gain is worth it (OD1), and if it is, the release's notes say so first |
| Q6 | The sign-in door. In B, the files that hold the saved sign-in are found by reading first and named in the record, then moved aside; Steam is started as a launcher starts it, `-silent -no-cef-sandbox`; nothing is typed into any window; Steam is shut down and the files are put back | whether a sign-in window came, and after how long; that a start with the files back signs in by itself again | A reading | A window came: the launcher's own start is the way to sign in again, the new words of 5.4 can say "start the game and sign in when Steam asks", and candidate A strands nobody. No window: under A or B a player with an expired sign-in on a Porting Kit wrapper has no hand way left but the Terminal line, so OD5's answer must ship in the same release, and OD1 is weighed with that |

Q5 and Q6 use the Windows Steam's wrapper because it holds no game and no saves: nothing of a game's Steam
Cloud can be touched. It does carry the saved sign-in, so the clone goes to the Trash the same day.

### 3a. What the probes found

**Q6, 2026-12-03, the Studio, on James's word ("#27 Q6"); a window came.** Outputs in
`<workspace>/wrapper-opened-directly/` (`q6-*.log`, and the scripts in `bin/`).

- **B:** an APFS clone of `wrapper-0.app` (Wine 11.0 from Porting Kit), made in 3 s with no Wine running on
  the Mac, marked `game` 999999 by `l1w_mark`; `wrappers.sh list` did not list it. It went to the Trash the
  same hour.
- **The saved sign-in, found by reading key names only:** the token is `ConnectCache` in
  `drive_c/users/Wineskin/AppData/Local/Steam/local.vdf`; the remembered account is in
  `Steam/config/loginusers.vdf` (`RememberPassword`, `AutoLogin`); and `AutoLoginUser` is in the prefix's
  `user.reg`, which was left alone.
- **Each start** had the Steam app's environment (`make-steam-shortcut.sh:180-184`) and the Surviving Mars
  launcher's arguments, `-silent -no-cef-sandbox`, backgrounded with `disown` (`launch-relaunched.sh:395`).
  B's processes were found by open files against its prefix, and their windows were listed by owner process
  (a small `CGWindowListCopyWindowInfo` program). Nothing was typed into any window.

| Start | Sign-in files | Window | Signed in |
|---|---|---|---|
| before | both in place | none (`-silent`); asked to open its main window, it drew one, 1745×1167, so the listing does see Wine's windows | after 29 s |
| token gone | `local.vdf` moved aside: the case of an expired sign-in, where the account is still remembered | **"Sign in to Steam", 700×440, by 10 s; it stayed for the whole 2 min** | no |
| both gone | `loginusers.vdf` moved aside too | the same window, by 10 s, for the whole minute | no |
| put back | both returned | none | after 10 s or less |

- macOS asked nothing: no `AUTHREQ_PROMPTING` line from `tccd` from the first start to the last.
- Every `steam.exe -shutdown` stopped B's Steam in 4 to 5 s. Each left a **0-byte `.crash`** in the Steam
  folder, made at the start and not removed at that clean stop; `wrapper-0.app` itself has one from
  2026-11-23. Every launcher removes it before a start, so it costs nothing, but a `.crash` there is not by
  itself a sign of a `kill -9`.

**NL1, 2026-12-03, the Studio, on James's word ("Try it now"): the Surviving Mars guide's line, run once.**
Outputs `<workspace>/wrapper-opened-directly/nl-run.log` and `bin/nl-*`. Nothing of Wine was running; the line
was taken from the guide and run under zsh as printed. A Steam window, "Sign in to Steam", 700×440, was listed by
11 s and stayed. **It did not sign in by itself:** 11 s after the start the server answered the saved sign-in
with `Access Denied` and Steam cleared its token, which is the case Q6 could not reach (a token the server
refuses, not one that is missing), here on a visible start, not `-silent`. The wrapper's token was the one of
2026-07-04 that the Studio's wrappers share, and its last sign-in had been on 2026-11-27. At 18:34:28, about
three minutes in, the sign-in files were rewritten with `RememberPassword` 1 and Steam signed in; nothing was
typed by the session; the maintainer, at the Studio, signed in through that window (confirmed afterwards). The main window, "Steam",
1280×800, followed. `steam.exe -shutdown` stopped it in 2 s with **no** `.crash` (so the marker of 3a is that
wrapper's, not every wrapper's); its wineserver left by itself 30 s later. macOS asked nothing. What it shows:
the guide's line works in this wrapper, and a refused token brings the same sign-in window. Not shown: the
`-silent` start with a refused token, the Cities: Skylines II wrapper, and its 11.16 engine.

**NL1b (2026-12-03, on James's word, the session alone).** The two other wrappers that held the 2026-07-04 token,
the game wrapper of Cities: Skylines II (11.16 engine) and the Windows Steam's (Wine 11.0), each had their Steam
started `-silent` as the launcher starts it, one after the other, with no other Steam up. Both were **refused**
by the server ("Access Denied", "Do not reconnect"), 11 s after the start in each. So the shared token of
2026-07-04 is refused everywhere, two months before the date it carries, and neither game app would sign in by
itself until someone signs in again in that wrapper. In each a window of 630×397 opened after the refusal (its
title was not read and no capture was taken, so that it is the sign-in window, and whether it draws on 11.16, is
not shown); each Steam was stopped with `-shutdown` after 23 s (2 s and 4 s to stop), before any sign-in. The
game's manifest kept `StateFlags` 4, so no update was started. The Windows Steam's wrapper again left a `.crash`
marker (3a), which S734M clears at its next start. Each saved token is still in its `local.vdf`, unchanged since
2026-07-04: a refusal does not remove it. Script: `<workspace>/wrapper-opened-directly/bin/ck-run.sh`.

**NL1c (2026-12-03, on James's word, James at the Studio).** The Cities: Skylines II guide's line ("Steam in the
game's wrapper") was run as printed in that game's wrapper. "Sign in to Steam", 700×440, was open within 6 s and
**drew**: a capture of that window alone, measured and not looked at, has mean colours from 40 to 103 across five
bands, not black. James signed in through it with "Remember me" (21:26:48, `'OK'`), and Steam's main window,
2200×1360, drew too (mean 79 to 120). `-shutdown` stopped it in 2 s with no `.crash`. ⚠ This wrapper runs the
Studio's own 11.16, which carries the cross-process child-window fix of cs2 #1; the 11.16 of the guide's step 6
does not, and the guide's note that Steam's windows are black there stands, untested by this. **Found besides:**
a new game build, 26983845, is out (the installed one is 26404411, 1.6.4f1). In the minute it was signed in, Steam
began the update by itself (`StateFlags` 1046, 1.2 GB in `steamapps/downloading/949230`); no file of the game
changed. The launcher's check for a waiting update (#17) will ask at the next start.

**NL1d (2026-12-04, on James's word).** `S734M.app` was opened on the Studio, which starts the Windows Steam in
its own wrapper (Wine 11.0). Its saved sign-in file was written anew at 01:55, and the connection log holds one
`'OK'` sign-in that day and no refusal. So all three wrappers on the Studio hold a new sign-in, and none holds the
refused one of 4 July.

**What it decides (row Q6):** the launcher's own start is a way to sign in again, so candidate A strands
nobody, and 5.4's words can say "start the game and sign in when Steam asks", with OD5 (a)'s Terminal line as
the fallback. **What it does not show:** a token that the server refuses, as against one that is missing (Steam
ships a second dialog, `RefreshLoginDialog.res`, which may be the one shown then; a window either way is the
likely reading, not a measured one); whether the window came to the front; and the game wrappers' own engines: the
"Store shortcut" row of `cities-skylines-2/CLAUDE.md` says the 11.16 engine black-screens Steam's UI, which is
why the Windows Steam runs on 11.0, so in Cities: Skylines II's wrapper the window may come and not draw.

The probes do not test the fault itself on a Porting Kit wrapper with Steam (a direct open of B before the
redirect). It would start a second way into the account for no new knowledge: #26 saw it, and Q1 measures
the mechanism without Steam.

## 4. Candidates

| | What | For | Against |
|---|---|---|---|
| N | Nothing. The words of 1.2 are corrected and nothing else changes | No change to Porting Kit's bundle. 1.4: the route that made #26 urgent is closed on both Macs. An installer-made wrapper, the kind new players get, already starts no Steam. **Keeps the only hand way to sign in again on a Porting Kit wrapper** | A Porting Kit wrapper still starts Steam outside the lock at a double-click, and the launcher then takes that Steam over silently (1.2). An installer-made one still offers Winetricks and Advanced on a double-click, and is changed by Quit |
| A | **The issue's idea, by the key.** A small file `Contents/MacOS/l1-open` is added and `CFBundleExecutable` names it. Wineskin's program stays where it is, untouched | One mechanism for both kinds and both roles. Meets targets 1 and 2. Closes "Open With" too. Wineskin's file is still at its path. Undone by one command | Changes a key Wineskin owns: Q2 and Q5 must pass, and Q3 is weighed at OD4. **Removes the only hand way to sign in again on a Porting Kit wrapper, which the launchers' own messages point to:** whether that strands a player is Q6, and OD5 must be answered with it. Does not cover Porting Kit's Play. May stop Wineskin's own tools until `unredirect` (Q3, OD4) |
| A′ | The issue's idea, by the file: Wineskin's program is renamed and our file takes its name | Works even if something resets the key or LaunchServices keeps its record; covers a call by path | `make-wrapper.sh:242` and everything of Wineskin's and Porting Kit's that calls the file by path would run our file. Harder to undo. Considered only if Q2 fails in both halves and A is otherwise wanted |
| B | **Wineskin's own setting.** On a Porting Kit wrapper, `Program Name and Path` is set to `/nothing.exe`, the value an installer-made wrapper has | No file added and no key of the bundle's identity changed: a value Wineskin itself offers in Advanced. Removes the Steam start, by Porting Kit's Play too. A middle course if A's cost is too high | Does not meet target 1: Wineskin's window still comes, and Quit still changes the file. Does not close "Open With". Removes the hand way to sign in as A does, unless the player sets the value back in Advanced. Rests on P3's one observation; Q1b confirms it |
| C | Not an app: the wrapper loses `.app`, or leaves `~/Applications` | Nothing to double-click | A second rename of every wrapper a week after the first, with the microphone question again ("W2 fold"); the resolver's tests (`wrappers.sh:68-69`) and 14unch3r's search for the wrapper beside the app (`launcher-window.swift:258-271`) change; WD3 was decided. Rejected |
| E | `wineskinlauncher` made not executable | One `chmod` | A direct open then shows a macOS error, which reads as a broken install; `make-wrapper.sh:242` fails. Rejected |

**Recommended, if Q2 and Q5 pass, Q3's outcome is accepted at OD4, and Q6 or OD5 leaves a way to sign in:
A.** If Q2 fails, or OD4 is answered with B: B for Porting Kit wrappers, and N's words. If James weighs 1.4 and prefers it: N, or B as the middle course. That choice is
OD1.

## 5. Design of candidate A (holds only after section 3)

### 5.1 The file

One file, `common/wrapper-open.sh` in the repo, copied into a wrapper as `Contents/MacOS/l1-open`, mode 755,
the same bytes in every wrapper. It bakes in nothing: at each run it reads `L1Role` and `L1SteamAppID` from
the `Info.plist` of the bundle it is in, so a clone needs nothing done to it, and a clone marked for another
role (`make-steam-shortcut.sh:128`) redirects by its new role.

- **It calls `plutil`, `open` and `osascript` by their bare names**, as the Steam app's program does
  (`make-steam-shortcut.sh:177`), so that the tests can put recording stubs first in `PATH`
  (`test-make-steam-shortcut.sh:60-64`). Started by Finder it gets the system's own `PATH`.
- **It finds its bundle from its own path** (`$0`, made absolute), never from the working folder: Finder
  starts it at `/`.
- **It ignores every argument.** A document handed over by "Open With" is not read, opened or passed on.
- It never runs Wine, Wineskin's program or Steam.

What it does:

1. Role `game-wrapper` with an app ID: among the `*.app` in the folder the wrapper is in, the ones whose
   `Info.plist` says `L1Role` `game` with that `L1SteamAppID`. Role `steam-wrapper`: the ones that say
   `L1Role` `steam`. **An app counts only if** it is a folder and not a symlink, owned by the player, and its
   `Contents/Info.plist` is a plain file that parses: the tests `launcher-window.swift:141-147` makes, and
   the owner besides. Names with spaces are handled as one argument throughout.
2. Exactly one: `open` it, and exit 0. It starts as if the player had clicked it, so the launcher's lock and
   every check apply. With the game already running, that is the launcher's own "already running" path.
3. None, two, or no marker: one alert, in plain words, and exit 0: "This is the folder Wine and the game live
   in. Start the game from 14unch3r, or run the installer again." The alert takes its text as an argument,
   never as AppleScript source, as the Steam app's does (`make-steam-shortcut.sh:177`).

It can never loop: no game's app and no launcher opens a wrapper as an app (1.2, OT16).

### 5.2 The write

Two functions in `common/wrappers.sh`, `l1w_redirect <app> <the file> [asked]` and `l1w_unredirect <app>`.

**What both functions judge, and what they do not.** `l1w_redirect` and `l1w_unredirect` judge the bundle alike, so neither ever writes a key into an unmarked wrapper. Each judges the bundle: it carries a wrapper's marker
(`L1Role` `game-wrapper` with an app ID, or `steam-wrapper`); it is a folder and not a symlink; it is the
caller's own; and the program its `CFBundleExecutable` names is a plain executable file, not a symlink,
directly in `Contents/MacOS` (for the undo: the program that would be written back). **Neither judges where the bundle is, and neither calls `l1w_fails`:** that
test wants a direct child of `~/Applications` (`wrappers.sh:69`), and `make-wrapper.sh` redirects a bundle
still in its build folder. Where a wrapper may be is each caller's business (5.3).

**A value is "valid as a program"** when it is not empty, holds no `/`, is not `l1-open`, and names a plain
executable file, not a symlink, in `Contents/MacOS`. A recorded value that is not valid is never written back
into `CFBundleExecutable`.

**`l1w_redirect` refuses, with one line and no change,** when the wrapper carries `L1WrapperOpen` `keep` and
the call was not `asked` (below). **Both functions refuse, with one line and no change,** when:

- a `wineskinlauncher` whose path is inside that wrapper is running. It is a native process, not a Wine
  one, so it is found by its program's path in `ps -axo pid=,comm=`, in the form Q1 recorded, with both
  paths compared after `pwd -P`. Left by an earlier direct open, it lives while any `wineserver` runs and
  writes `Info.plist` whole from memory at its end (1.1), which would undo a redirect, or an undo, written meanwhile. The
  line says to quit Wineskin's window or the Windows programs still open, and that the next setup does it.

Otherwise, by the state it finds. E is `CFBundleExecutable`, R is `L1WrapperExecutable`, "the file" is
`Contents/MacOS/l1-open`:

| # | E | R | The file | `l1w_redirect` does | `--check` says |
|---|---|---|---|---|---|
| 1 | absent | any | any | nothing; one line: the wrapper names no program | `wrapper: left as it is, it names no program: <path>` |
| 2 | another name, valid | any | any | the first redirect, and the key put back (by Wineskin, or by hand without the keep key): places the file if it is absent, replaces it if stale, then writes E `l1-open` and R the present E, whatever R said | with no file there: `wrapper: a double-click would be sent to the game's app: <path>` (for the Windows Steam's: "to the Steam app"). With the file there: `wrapper: a double-click would be sent to the game's app again: <path>` |
| 3 | (merged into row 2 at pass 1b) | | | | |
| 4 | another name, not valid | any | any | nothing; one line: the program it names is not in the wrapper | `wrapper: left as it is, its program is missing: <path>` |
| 5 | `l1-open` | valid | ours | nothing: no byte and no modification time changes | `wrapper: a double-click is sent to the game's app: <path>` |
| 6 | `l1-open` | valid | stale | replaces the file; the plist is not written, and nothing is touched | `wrapper: would renew the file a double-click runs: <path>` |
| 7 | `l1-open` | valid | absent | puts the file back; the plist is not written, and nothing is touched | `wrapper: would put back the file a double-click runs: <path>` |
| 8 | `l1-open` | absent or not valid | any | if `wineskinlauncher` is valid as a program: writes R `wineskinlauncher`, and places or replaces the file as rows 6 and 7. If not: nothing, one line | the line of row 5, 6 or 7, or `wrapper: left as it is, its program is missing: <path>` |

Row 2 never records `l1-open` as the old value, since E is another name there; row 8 is the only one that
writes R without E having held it. **A call that was `asked` on row 5, 6 or 7 with a keep key there** removes
the keep key, which is a write of the plist, and does the row's own work.

**The order, and what a failure leaves.** `l1w_redirect` writes the file first and the plist second: the
file is copied to a name made by `mktemp` in `Contents/MacOS`, made 755, and renamed to `l1-open`; then the
plist is written in the form of `l1w_mark` (a copy made by `mktemp` in `Contents`, the original's mode kept,
linted, renamed over). If the plist write fails after the file was newly placed, the file is removed again.
No temporary file is left on any path. `l1w_unredirect` does the reverse: the plist first, then the file is
removed. So at no moment does E name a file that is not there.

**Each ends with `touch <wrapper>`** (the `.app` folder itself) **when, and only when, it wrote
`Info.plist`**, so that LaunchServices reads the bundle again (1.5); and with `lsregister -f <wrapper>` as
well if Q2 (b) needed it. A run that changes nothing, or only the file, leaves every modification time of
the bundle as it was but the file's own and its folder's.

**`l1w_unredirect`:**

| E | R | Does |
|---|---|---|
| `l1-open` | valid | E becomes R; R is removed; `L1WrapperOpen` `keep` is written; then the file is removed |
| `l1-open` | absent or not valid | E becomes `wineskinlauncher` if that is valid as a program, with the rest as above; if not, nothing and one line |
| another name | any | `L1WrapperOpen` `keep` is written; R and the file are removed if there |
| absent | any | the same as the row above: the keep key is written, R and the file removed if there |

After it `Info.plist` differs from the copy taken before the first redirect in one thing only: it holds
`L1WrapperOpen` `keep`.

**The decline that lasts.** `L1WrapperOpen` `keep` in a wrapper's `Info.plist` means: this wrapper's
double-click is the player's business. Every setup honours it and says so; an update started from 14unch3r
honours it too, because it is in the wrapper and not in a variable (the update's path has no place for a
variable: `common/updates.sh`, `common/update-games.sh` and `common/launcher-window.swift` read none of the
`KEEP` variables). It is written by `l1w_unredirect`, by the hand undo of section 11, and by a setup run
with `L1_KEEP_WRAPPER_OPEN=1` into each marked wrapper that run handles and that is not redirected. It is
removed only by a redirect that was `asked`: the hand command below.

**The commands by hand:** `bash wrappers.sh redirect|unredirect game <app ID> | steam`, added to the
dispatch at `wrappers.sh:214-222`. `redirect` calls `l1w_redirect` with `asked` and takes the file from
beside `wrappers.sh` itself. Exit 0 done or nothing to do, 1 refused or failed with one line, 2 a wrong
word; a resolver's exit 2 (two wrappers marked alike) is passed on. A player without a checkout runs the
copy beside the launcher (5.3).

### 5.3 Who calls it, and what is not redirected

- **`common/make-wrapper.sh`**, in its step 9, after the marker (`:238`) and before the move into place
  (`:241`), only when `--mark` was given, on the bundle in the build folder. `--mark` refuses at the start
  when `wrapper-open.sh` is not beside the script, as `:61` does for `wrappers.sh`. Its test at `:242`
  stays true: Wineskin's program is still there. **With `L1_KEEP_WRAPPER_OPEN=1` it does not redirect and
  writes the keep key instead** (OD11). **A redirect that fails or is refused there is one line, and the
  wrapper is still made:** exit 0, and the next setup redirects it.
- **Each `scripts/setup.sh`**, after its rename step, for the wrappers the resolver finds **by their marker
  in `~/Applications`**. Whether the game's variable names a wrapper is asked only after the line that drops
  the installer's own setting of it (1.2; `setup.sh:126`, `:111`), so a wrapper the installer chose is
  redirected and one the player named is not. Handled: the game's wrapper in both setups, and the Windows Steam's in Cities: Skylines II's
  only, which is the only setup that handles it (`setup.sh:169-173`). A refusal or a failed write is a line
  in setup's summary and never a failure of setup: its exit code is what it would have been.
- **Not redirected, and setup and `--check` each say so in one line** (for the Windows Steam's wrapper the
  line begins "the Windows Steam's wrapper"):
  - a wrapper under an old name that was not renamed in this run (declined, or skipped while its Wine runs:
    1.2). It is unmarked. The next run that renames it redirects it. OD10 asks whether setup should mark
    such a wrapper without renaming it; the recommendation is no. `wrapper: a double-click still opens
    Wineskin's program: <path> keeps its old name this run`;
  - a wrapper named in `CS2_WRAPPER` or `SM_WRAPPER` by the player (OD9; the recommendation is to pass it
    over). `wrapper: left as it is, you named it in <variable>: <path>`;
  - a wrapper that carries `L1WrapperOpen` `keep`. `wrapper: left as it is, as you asked (to change that:
    bash wrappers.sh redirect …): <path>`;
  - a wrapper `l1w_redirect` refuses (5.2): the function's own line, behind `wrapper: `. For a running
    `wineskinlauncher`: `wrapper: not changed now, Wineskin is open in it; the next setup does it: <path>`.
  - The lines `l1w_redirect` itself prints for what it passes over: `not a wrapper of 1launcher's (no
    marker): <path>`; `not a wrapper (L1Role <value>): <path>`; `a symlink, left alone: <path>`.
- **The two clone makers call nothing:** the clone carries the file, both keys and, if it is there, the keep
  key.
- **Deployed:** each setup copies `common/wrapper-open.sh` beside its launcher, next to the deployed
  `wrappers.sh` (`cities-skylines-2/scripts/setup.sh:441`, `surviving-mars-relaunched/scripts/setup.sh:235`),
  and `common/check-deploy.sh` gains its line beside `:21`. Both setups name it among their own files, so a
  checkout without it stops in the own-files words before anything is changed.
- **The rename keeps all of it:** `l1w_mark` rewrites only its own keys (`wrappers.sh:197-203`), and
  `move-wrappers.sh` renames the folder; OT20 holds that.

### 5.4 The words

In the same commits:

- **The four launcher messages** (`launch-cs2-dxmt11.sh:341`, `:402`; `launch-relaunched.sh:405`, `:474`)
  and **the three guide lines** (`cities-skylines-2/INSTALL.md:406`, `:436`, `:560`) no longer send the
  player to "the Steam inside the wrapper" as something to open; they say what OD5 and Q6 decide. The new
  words must be true whether or not the wrapper is redirected, since some are not (5.3).
- **`common/test-launcher-parity.sh`** is rewritten in the same commit where it pins the old sentence: its
  MUTANT=20 (`:133`) is re-aimed at the new words, rule 10's requirement that the `die` names the question
  from macOS stays, and MUTANT=20 and 22 are seen red again.
- **The four places that stay** (1.2) stay, and `cities-skylines-2/INSTALL.md` step 2, where `:168` is, gains one sentence: on a wrapper that
  setup has already handled, use the line of the new section.
- **A new section in each guide:** in `surviving-mars-relaunched/INSTALL.md` after "The wrapper's name"
  (`:158`), in `cities-skylines-2/INSTALL.md` after "The Wine wrappers' names" (`:505`). It says what a
  double-click on the wrapper now does; which wrappers are not redirected; the command that undoes it and
  that the undo lasts; the command that asks for it again; that `unredirect` comes before using Wineskin's
  own tools, whose window is at `Contents/Wineskin.app` (holding Option at a double-click no longer brings
  it); that Porting Kit's Play, where Porting Kit lists the wrapper, still runs Wineskin's program; and the
  way to open the wrapper's own Steam by hand (OD5).
- **The changelog's entry** opens with the sentence a player needs: a double-click on a wrapper now opens
  the game.
- **The root `CLAUDE.md`:** the layout table's `common/` row names `wrapper-open.sh` and its test.

### 5.5 Security

The file runs as the player when the player opens the wrapper.

- **What another account on the Mac can change.** `Info.plist` is mode 666 in every wrapper, Porting Kit's
  too (1.1): so in any wrapper another account can change the marker, `L1WrapperExecutable` and
  `CFBundleExecutable` itself. `Contents/MacOS` is writable by others only in an installer-made wrapper
  (#29). The same is true today of what Wineskin's program and `wine64` read and are.
- **Hence the checks on what is read.** A recorded value is used only when valid as a program (5.2): no
  path, no symlink, nothing outside `Contents/MacOS`. The app ID is used only as a number. The sibling app
  counts only as 5.1 says, and only its path reaches `open`, as one argument. The alert's words are
  constants.
- **What stays open:** in an installer-made wrapper another account can replace `l1-open` itself, as it can
  replace `wineskinlauncher` today. The redirect adds no new kind of exposure and fixes none. #29 stays its
  own issue (built 2026-12-21 on `main`, `wrapper-modes.md`, not released yet).

## 6. Decisions for James

| # | Question | Recommendation |
|---|---|---|
| OD1 | Build it at all, given 1.4? And which: A, B as a middle course, or N? | A, after the probes, with no hurry, **and only if Q6 or OD5 leaves a player a way to sign in again**: the harm is real on every Porting Kit wrapper, which is both of his Macs and every hand install. B if Q2 fails, or if he wants the Steam start gone with one value and nothing added. N is a fair answer too, and costs only the words |
| OD2 | The probes of section 3, each on his word: Q1 to Q3 on scratch A (made from files already on the Mac), Q4 a look at Porting Kit, Q5 and Q6 in a clone of the Windows Steam's wrapper with Steam closed elsewhere | Yes to all six, in that order. Q5 only if Q2 passed in one of its halves; Q6 whatever Q2 gave, unless N is chosen: B needs its answer as much as A does |
| OD3 | What a double-click on a game's wrapper does: (a) opens the game's app at once; (b) an alert that says what the wrapper is, with "Start the game" and "Cancel" | (a). It is what #27 proposes and what the person most likely meant. (b) is safer against a surprise start and one more window |
| OD4 | If Q3 shows that Wineskin's own tools do not work on a redirected wrapper, or that they or an update put the key back or replace `Contents/MacOS`: accept it, or take B | Accept, with the guides naming `unredirect` as the step before Wineskin's tools. Known cost: after something replaces `Contents/MacOS`, a double-click shows a macOS error until the next setup or the hand line, which is the fault candidate E was rejected for, here only after a deliberate act inside the wrapper |
| OD5 | The way to sign in again inside a game's wrapper, once a double-click no longer opens its Steam. (a) Words only: the messages point to the guide's section, which gives one Terminal line that starts that wrapper's Steam. (b) A second door built here: `l1-open` given a word that starts the wrapper's Steam as the Steam app does. (c) An issue of its own for a proper door, in the launcher or 14unch3r | Depends on Q6. A window came: the words say "start the game and sign in when Steam asks", with (a)'s line as the fallback. No window: (a) in this release at the least, and (c) opened on his word. The advice is already wrong on installer-made wrappers (1.2), so the door is owed whatever happens here |
| OD6 | The Windows Steam's wrapper: redirect it to `S734M.app` as well? | Yes. It is the wrapper whose direct open does almost what the Steam app does, without its checks |
| OD7 | The release: the second number rises, since someone with an install will notice | Yes, or it rides in the next release whose second number rises anyway |
| OD8 | The scratch folder `<workspace>/wrapper-opened-directly/` holds wrappers for the probes. The workspace is a recorded place; a scratch wrapper in it is new for this game | Yes, and a line in the root `CLAUDE.md` before the first is made, as the third game's probe wrappers have |
| OD9 | A wrapper the player names in `CS2_WRAPPER` or `SM_WRAPPER`, which may lie anywhere: does setup redirect it, or pass it over with a line? | Pass it over. The variable is the player saying this wrapper is theirs to manage, and probes use it for scratch wrappers. `redirect` by hand is there for one who wants it |
| OD10 | A wrapper under an old name whose rename was declined or skipped is unmarked, so it is not redirected. Should setup mark it without renaming it, so that it can be? | No. A decline of the rename is a wish to have the wrapper left alone, and a skip is redirected by the next run. Setup says in one line that it is not redirected and why |
| OD11 | `L1_KEEP_WRAPPER_OPEN=1` at a setup run writes the keep key, so the decline lasts through later updates (5.2), where `L1_KEEP_WRAPPER_NAMES=1` is for one run | Yes: an update from 14unch3r cannot carry a variable, so a decline for one run would be undone the next day |

**Answered 2026-11-30 (James: "Accept the others"): OD2 to OD11 as recommended. OD1, after it was explained: "Now. We'll run the probe soon enough": N first, that is the corrected words, and A decided after the probes. The words wait for Q6: what they must say on an installer-made wrapper depends on whether a Steam started by the launcher shows its own sign-in window, and Q6 can be confounded by the question from macOS about the microphone, so it runs with James at the Studio.** **Q6 ran on 2026-12-03 (3a): a window came, and macOS asked nothing, so the words of option N can now be written.**

## 7. Build steps (candidate A; after the re-check and OD1 to OD11)

- **O0.** The root `CLAUDE.md` line of OD8. Then the probes of section 3, their results folded into sections
  1, 4 and 5, and a fitted re-check of the fold.
- **O1.** The fixture helper `mkrw` (section 8) and, in the same commit, the key and the stub program in
  every existing wrapper fixture named in 1.2, one kept without. Every test file still passes.
- **O2.** `common/wrapper-open.sh` and its tests (OT1 to OT4).
- **O3.** `l1w_redirect`, `l1w_unredirect` and the two commands in `common/wrappers.sh`; OT5 to OT9 (of
  OT7b the function's half, (a)), OT14, OT17 to OT23.
- **O4.** `common/make-wrapper.sh` step 9 and its refusal without the file; `common/test-make-wrapper.sh:57`
  copies the file; OT10.
- **O5.** Both `scripts/setup.sh`: the call, the lines of `--check`, the summary, the deploy, the own-files
  check; `common/check-deploy.sh`; OT11 to OT13, OT7b's setup half ((b), (c)), OT24, OT25. One line in `common/test-game-contract.sh`'s
  header: a new game's setup calls the redirect for its wrapper, and the third game is written with it.
- **O6.** The words (5.4): the four messages, the guides, the parity test's MUTANT=20, the changelog under
  "Unreleased", the root `CLAUDE.md` row; OT15, OT16.
- **O7.** Every test file run; every mutant of section 8 applied to a copy of the real source, seen red, and
  put back. The as-built header written into this file in the same commit, **listing every expected output
  of an existing test that moved** (setup's summary, `--check`'s lines, the deployed lists).

## 8. Test plan

Scratch homes and stub programs only; no Wine, no Steam, no real wrapper. A new file
`common/test-wrapper-open.sh` holds OT1 to OT9 (of OT7b, the function's half), OT14 and OT17 to OT23. Both
`scripts/test-setup.sh` files hold OT7b's setup half, OT11, OT12, OT13, OT24 and OT25, each for its own
setup. `common/test-make-wrapper.sh` holds OT10. OT15 and OT16 are censuses and go into
`common/test-wrappers.sh`, beside WT12.

**The stubs.** `open` and `osascript` are recording stubs first in `PATH`, one line per call with every
argument; `plutil` is the real one unless a row says otherwise. Because `l1-open` calls bare names (5.1),
the stubs are what it reaches, and no real app can be opened by a test.

**The fixture, `mkrw <app> <kind> <role> [<app ID>]`:** what `mkw` makes (`common/test-wrappers.sh:81-98`),
in a scratch `$H/Applications`, plus `CFBundleExecutable` `wineskinlauncher`, a `Contents/MacOS/wineskinlauncher`
that is a recording stub (it appends a line to a file, so a test can assert it was never run), `Info.plist`
at mode 666, and the two keys with a space in their names (`use start.exe`, `Program Name and Path`). The
fixtures of 1.2 gain the key and the stub in O1; one in each file is kept without, and its expected line is
row 1's.

**Modification times.** Before each assertion about one, the fixture's folders and files are dated in the
past with `touch -t`, so that "unchanged" and "newer" cannot both be true within one second.

**Comparing plists.** Whole, by `plutil -convert xml1 -o -` on both, never `-extract` key by key: `-extract`
cannot read a key with a dot in it, such as `use start.exe`.

| # | Subject | Case and what must be seen | Mutant that turns it red |
|---|---|---|---|
| OT1 | the file, a game's wrapper | A wrapper marked `game-wrapper` 999999 in a folder whose name holds a space, beside "Fixture Game.app" marked `game` 999999 and an app marked `game` 888888; run from another working folder with a document's path as an argument: `open` is called once, its only argument the first app's path; exit 0; `osascript` not called; the document is in no stub's line | (a) the app ID comparison removed: the alert comes instead (b) the bundle found from the working folder: nothing is found |
| OT2 | the file, the Windows Steam's | Marked `steam-wrapper`, beside an app marked `steam`: `open` called once with it | the `steam` branch made to look for `game` |
| OT3 | the file, nothing to open | No matching app; two matching apps; no marker; an `Info.plist` that does not parse; the one matching app a symlink; its `Info.plist` a symlink: each time `open` is not called, `osascript` is called once, exit 0, and the alert's text arrives as an argument (a fixture path holding `"` and `&` runs nothing) | (a) "exactly one" replaced by "take the first" (b) the symlink test on the app removed |
| OT4 | the file never runs Wine | With recording stubs of `wine64`, `wineserver` and the fixture's `wineskinlauncher` reachable, OT1 to OT3 record no call of any. And the file's text, comments stripped, matches none of `wine64\|wineserver\|wineskinlauncher\|steam\.exe`, case-sensitive | a `wine64` line added to a copy |
| OT5 | the first redirect (row 2) | After `l1w_redirect`: E is `l1-open`, R is `wineskinlauncher`, the plist lints, has mode 666 and differs from the copy taken before in those two keys only; `l1-open` is byte-identical to the repo's file and mode 755; `wineskinlauncher` is byte-identical to what it was and its recording file is empty; **the wrapper folder's modification time is newer than before** | (a) the mode not kept (b) R not recorded (c) the touch removed (d) the order swapped: a watcher, a stub `mv` that reads E when it renames the file into place, sees `l1-open` named before it exists |
| OT6 | redirect again (rows 5, 6, 7) | A second run changes no byte and no modification time, the wrapper folder's included; with a stale `l1-open` the file is replaced, the plist is not written and the wrapper folder's time is as it was; with `l1-open` removed while E names it, the file is put back, the plist is not written and the wrapper folder's time is as it was | (a) the "bytes differ" test removed (b) row 7's case treated as nothing to do (c) the touch made at every run |
| OT7 | what `l1w_redirect` passes over | Each victim is a full `mkrw` wrapper that differs from a redirectable one in one thing: (a) no marker; (b) `L1Role` `game`; (c) the bundle a symlink to a full wrapper; (d) E names a file that is not there (row 4); (e) E names a symlink; (f) E holds a `/`; (g) no E at all (row 1). Each is left byte for byte, with its one line: for (a) to (c) the three lines 5.3 gives, for (d) to (g) the line of its row in 5.2 | one per case: that case's test removed, and its victim is changed |
| OT7b | where the bundle is does not matter to the function | A full marked wrapper in a scratch folder that is not `$H/Applications`, and one in a hidden build folder as `make-wrapper.sh:104-106` makes: `l1w_redirect` redirects both. And under setup, a marked wrapper outside `~/Applications` named in the game's variable is passed over with its line (OD9). **(c)** Setup with `CS2_VIA_INSTALLER=1` (and Surviving Mars's with `SM_VIA_INSTALLER=1`), the variable set and `L1_WRAPPER_GIVEN=0`: the wrapper in `~/Applications` is redirected; the same with `L1_WRAPPER_GIVEN=1`: passed over | (a) `l1w_fails` called from `l1w_redirect`: both are passed over (b) setup's variable test removed: it is redirected (c) the variable tested before the line that unsets it: the installer's own wrapper is passed over |
| OT8 | undo, and it lasts | `l1w_redirect` then `l1w_unredirect`: the plist equals the first copy but for `L1WrapperOpen` `keep`; `l1-open` is gone; the folder's modification time is newer. Then `l1w_redirect` without `asked`: refused with one line, no byte changed. Then with `asked`: redirected, the keep key gone | (a) R left behind (b) the keep key not written (c) `asked` not needed (d) the undo's order swapped: a stub `rm` that reads E when `l1-open` is removed sees `l1-open` |
| OT9a | a failed write, the file | `Contents/MacOS` read-only: exit 1, one line, the plist and `Contents/MacOS` unchanged | the file's failure ignored: the plist names a file that is not there |
| OT9b | a failed write, the plist | `Contents` read-only with `Contents/MacOS` writable: exit 1, one line, the plist unchanged, **and `l1-open` removed again** | the removal after a failed plist write taken out |
| OT9c | a failed lint | A stub `plutil` that fails `-lint` on the copy only: exit 1, the plist unchanged, no temporary file left in `Contents` or `Contents/MacOS` | the cleanup of the temporary file removed |
| OT10 | a new wrapper (`common/test-make-wrapper.sh`) | Made with `--mark game 999999`: the wrapper under its name is redirected as OT5. A stub `mv` records E of its source at the move into place: it reads `l1-open`. Without `--mark`: not redirected. With `--mark` and no `wrapper-open.sh` beside the script: exit 2 before anything is fetched. With `L1_KEEP_WRAPPER_OPEN=1`: made, not redirected, the keep key there. With a redirect that fails (the template's `Contents/MacOS` read-only): one line, exit 0, the wrapper made and marked, not redirected | (a) the call removed (b) the call placed after the move: the stub `mv` records `wineskinlauncher` (c) the refusal removed (d) the variable not read there: the new wrapper is redirected (e) a failed redirect made to fail the script: no wrapper |
| OT11 | setup redirects | `cities-skylines-2/scripts/test-setup.sh`: a run redirects the game's wrapper and the Windows Steam's, and the summary names each. `surviving-mars-relaunched/scripts/test-setup.sh`: the game's. A second run says nothing was to do. A wrapper the function refuses is a line in the summary and setup's exit code is unchanged | one per setup: the call removed; one more in Cities: Skylines II's: the `steam` call removed; and one: a refusal made to fail setup |
| OT12 | setup `--check` | For a wrapper to redirect, one already redirected, one that carries the keep key, one under an old name, and the Windows Steam's: the line of 5.2's table or 5.3 for each, in the Windows Steam's own wording, and no byte changed under the scratch home | (a) `--check` calling the write (b) the Windows Steam's line using the game's words |
| OT13 | the decline | With `L1_KEEP_WRAPPER_OPEN=1`: no wrapper is redirected, and each marked one gains the keep key (a wrapper made in that same run is OT10's case: the installer runs `make-wrapper.sh` with the same environment), setup says how it was declined and how to ask for it again, exit as without it. A later run without the variable: still not redirected | (a) the variable not read (b) the key not written: the later run redirects |
| OT14 | a clone | A redirected game fixture is copied whole and marked `steam`, as `make-steam-shortcut.sh:126-128` does: with no further step its `l1-open` opens the app marked `steam`, not the game's. The same for a clone marked for another app ID | the role baked into the file at copy time |
| OT15 | the words, a census | Over a scratch copy of the tree, as WT12 does: the patterns `[Oo]pen Steam inside the wrapper`, `[Oo]pen Steam in the .* wrapper`, `In the Steam inside the wrapper`, `[Ll]aunch Steam inside the wrapper` and `via Steam (inside\|in) the wrapper` are found in no launcher, no setup and no `INSTALL.md` outside an allow-list kept in the test, one line per entry with its reason. The last two patterns are there so that the list is live: its entries are `INSTALL.md:168` ("Launch Steam inside the wrapper"), `launch-cs2-dxmt11.sh:220` ("via Steam in the wrapper") and `setup.sh:299` ("via Steam inside the wrapper"). `setup.sh:297` ("install Steam into the wrapper's prefix") matches no pattern and needs no entry. An entry that matches nothing fails the test. And the positive half: each of the four messages holds the new words | one per launcher: an old sentence put back; one in a guide; one: a new sentence removed; one: an allow-list entry whose line is gone |
| OT16 | nothing of ours opens a wrapper as an app | A census with a regular expression and an allow-list kept in the test: `wineskinlauncher` appears in code files only in `common/make-wrapper.sh`, `common/wrappers.sh`, `common/wrapper-open.sh`'s tests and the fixtures; and no line passes a resolved wrapper's path to `open` | an `open "$APP"` line added to a copy of a launcher |
| OT17 | the key put back (row 2) | A redirected wrapper whose E is set back to `wineskinlauncher`: with R still there, with R removed, and with R still there and `l1-open` removed: each time the next `l1w_redirect` writes E `l1-open` and R `wineskinlauncher` | (a) row 2 narrowed to "R is there" (b) row 2 narrowed to "the file is there" |
| OT18 | never self-recorded | After two, and after three, runs of `l1w_redirect`, R is `wineskinlauncher`. A wrapper whose R was set to `l1-open` by hand: row 8 repairs it, and `l1w_unredirect` never writes `l1-open` or a value with a `/` into E | the "valid as a program" test removed from the undo |
| OT19 | the record missing (row 8, and the undo) | E `l1-open`, R absent: redirect writes R `wineskinlauncher`; unredirect restores `wineskinlauncher`. The same with `wineskinlauncher` gone: both refuse with one line and change nothing | the fallback removed |
| OT20 | a rename after the redirect | A redirected fixture under an old name is renamed by `common/move-wrappers.sh`, and marked again by `l1w_mark`: E, R, the file and a keep key, where there was one, are unchanged | `l1w_mark` made to rewrite the plist from a template |
| OT21 | the hand commands | `bash wrappers.sh redirect game 999999`, `unredirect game 999999`, and both for `steam`: the effect of OT5 and OT8, exit 0; a refusal exits 1 with one line; a wrong word exits 2; two wrappers marked alike exit 2 and change neither; with no `wrapper-open.sh` beside it, `redirect` exits 1 and says so | (a) the dispatch entry removed (b) exit 2 turned into "take the first" |
| OT22 | an older version meets a redirected wrapper | `git show v0.3.1:common/wrappers.sh` run on a redirected fixture (when the tag is not in the clone the test prints `REFUSED` and exits 2, never 0): `find` and `list` answer as on the same fixture before the redirect | none: this row holds old code against new data, and fails only if the redirect changes something the old resolver reads. Its control is the same run on a fixture whose marker is removed, which must differ |
| OT23 | a `wineskinlauncher` of the wrapper is running | With a stub `ps` that shows a process whose program is the fixture's `Contents/MacOS/wineskinlauncher`: `l1w_redirect` refuses with its line, no byte changed. A process of another wrapper's `wineskinlauncher`: not refused. The fixture reached through a symlinked folder: still refused (`pwd -P`). **(c)** `l1w_unredirect` on a redirected fixture with that process: refused with its line, no byte changed. The stub's line has the form Q1 recorded | (a) the test removed (b) the test matching any `wineskinlauncher` (c) the test removed from the undo |
| OT24 | not redirected, and said | Under setup: a wrapper under an old name with `L1_KEEP_WRAPPER_NAMES=1`; one whose rename was skipped: neither is redirected or marked, and setup and `--check` each print the one line of 5.3 | setup marking an old-named wrapper before the call |
| OT25 | deployed | After each setup the copy of `wrapper-open.sh` beside the launcher is byte-identical to the repo's, `common/check-deploy.sh` names it, and `bash <deployed>/wrappers.sh unredirect …` then a setup run leaves the wrapper unredirected. Setup run from a tree without the file stops in the own-files words before any change | (a) the deploy line removed from one setup (b) setup ignoring the keep key |

Not testable without a Mac's screen, and so live steps: that macOS runs `l1-open` at a direct open and asks
nothing; that the game still starts.

## 9. Live steps (each on James's word)

Recorded before each, in `<workspace>/wrapper-opened-directly/`: every wrapper's `Info.plist` and its mode,
the listing of its `Contents/MacOS` (two names before the change, 1.1), `setup.sh --check`'s output, and
what Spotlight's index returns for the three wrappers.

- **OL1, the Studio.**
  1. With the games and every Steam closed: `--check` names two redirects for Cities: Skylines II (the
     game's wrapper and the Windows Steam's) and one for Surviving Mars, and nothing else. Both setups run
     from `main`. Read: each write's line in the summary, setup's exit code, and any notice from macOS
     about an app being modified.
  2. The starts, each quit before the next: `boot-verify.sh`, detached, `VERDICT: PASS` and its "game up
     at" figure; Surviving Mars from 14unch3r to its menu, launcher start to its step 5; the Steam app, to
     Steam's window. Pass: each within the spread of target 3, taken on that day before step 1 if the
     figures on record are older than a week; and no question from macOS.
  3. The double-clicks, with nothing of Wine running, one wrapper at a time, each start quit before the
     next: the two games' apps and the Steam app open. Read each time: no `wineskinlauncher` process; a
     launcher run stamped after the click; the launcher's lock taken by that run; nothing of Wineskin's on
     screen; afterwards `Info.plist` and the listing of `Contents/MacOS` identical to step 1's result.
  4. `open <wrapper>` from Terminal for one wrapper: as step 3.
  5. With Surviving Mars running: a double-click on its wrapper. Pass: the launcher's "already running"
     words, no second Steam, the game undisturbed.
  6. With only the Windows Steam's wrapper's Steam running (opened by the Steam app): a double-click on that
     wrapper. Pass: what the Steam app does when Steam is up, and no second Steam.
  7. Spotlight's index read again for the three wrappers: as before step 1.
  Porting Kit's Play is not pressed on a real wrapper (Q4).
- **OL1b, the write with Steam up.** With the Steam app's Steam signed in: `unredirect steam`, then
  `redirect steam`. Pass: both exit 0 and Steam stays signed in.
- **OL2, the MacBook.** OL1's steps 1 to 4, after an update from `main`.
- **OL3, an installer-made wrapper.** `common/make-wrapper.sh --mark game 999999` against a scratch path in
  the scratch folder: it is redirected as made. With a scratch app marked `game` 999999 beside it, James
  double-clicks the wrapper: that app opens. With the app moved away: the alert of 5.1, and no Wineskin
  window. Then `Contents/Wineskin.app` is opened once and quit, and both keys are read.
- **OL4, the undo.** On the Studio's Windows Steam's wrapper, with nothing of it running: the hand command
  `unredirect steam`; the plist compared whole and by mode with OL1's "before" (it differs in the keep key
  only), the listing of `Contents/MacOS` equal to the "before"; one double-click, with Steam closed
  elsewhere. **This is a real direct open, the fault itself, made once on purpose:** Steam's own start, as
  before this plan; Steam shut down; then the plist and the modes of the plist and of the prefix are read
  again, since Wineskin's program may change them at its end (1.1). Then setup again: the wrapper is still
  not redirected, and setup says so. Then `redirect steam`: it is redirected again.

## 10. Exit criteria

1. Section 3's probes are recorded in section 1, each with what it decided, and a re-check passed after them.
2. OD1 to OD11 are answered and written here.
3. Every test file passes on the commit, and every mutant of section 8 was applied to real source and seen
   red, then restored; `common/test-launcher-parity.sh` MUTANT=20 and 22 among them.
4. OL1, OL1b, OL2, OL3 and OL4 passed and are recorded at the foot.
5. No message or guide tells a player to open the Steam inside a wrapper outside OT15's allow-list, and
   OD5's answer is in the guides; if it was (c), its issue is open and named here.
6. Setup and `--check` say, for every wrapper they handle, whether it is redirected and why not (target 7;
   OT12, OT24).
7. An undo lasts through a setup run (OT25, OL4). An update started from 14unch3r runs the same setup and
   carries no variable (5.2), so no row runs `common/update-games.sh` for it.
8. The changelog's entry is under the release that carries it, and #27 has a comment with the result, posted
   on James's word. #27 is closed by him, not by a commit keyword.
9. The as-built header is in this file, with the list of expected outputs that moved.

## 11. Rollback

- **Before OL1:** the commits are reverted. No Mac has changed but for the scratch wrappers, which are in the
  Trash.
- **One wrapper, by the command:** `bash wrappers.sh unredirect game <app ID>` (or `steam`), from a checkout
  or from the copy beside the launcher. It writes the keep key, so no later setup or update redirects the
  wrapper again. `redirect` asks for it again.
- **One wrapper, without our scripts**, with Wineskin's window and that wrapper's Wine closed:
  `plutil -replace CFBundleExecutable -string wineskinlauncher <wrapper>/Contents/Info.plist`, then
  `plutil -replace L1WrapperOpen -string keep` on the same file, then `touch <wrapper>`, and `lsregister -f <wrapper>` if Q2 (b) needed it; and `chmod 666` on
  the file if Q2 found that `plutil` does not keep the mode. Without the second line the next setup redirects
  it again (5.2, row 2). The extra file and `L1WrapperExecutable` are harmless if left.
- **To keep a Mac as it is before it ever updates:** `L1_KEEP_WRAPPER_OPEN=1` in front of the pasted line; it
  writes the keep key (OD11).
- **An older version of ours on a redirected Mac:** nothing breaks. No version runs the bundle's program
  after the wrapper is made (1.2), and none reads the new keys (OT22). But an older version's messages still
  send the player to the wrapper, and a double-click there now opens the game's app: the way out is the hand
  line above.
- **If Wineskin or Porting Kit replaces `Contents/MacOS`** while E names `l1-open`: a double-click shows a
  macOS error until the next setup (5.2, row 7) or the hand line. The games start as before, since no
  launcher uses that folder.
- **After `release` has moved:** `release` only moves forward. A fault gets a successor version whose setup
  runs `l1w_unredirect` for every wrapper without a keep key; until then the commands above.

## 12. Not in this plan

- A proper way to sign in again inside a game's wrapper (OD5 (c)).
- Porting Kit's Play (1.4): a call of Wineskin's program by its path is not redirected.
- A lock between the Windows Steam and a game's Steam on one account (`wrapper-names.md`, section 10).
- Spotlight's ranking of the game's app (#28). Modes inside an installer-made wrapper (#29), and with them
  `l1w_mark`'s predictable temporary name, `.Info.plist.l1w.$$` (`wrappers.sh:195`), in a folder others may
  write: the new writes of 5.2 use `mktemp`, and the old one is #29's.
- The wrappers' shared bundle identifier, and Wineskin's `Info.plist` keys other than the one named.
- Unmarked wrappers.
- Anything inside `Contents/Wineskin.app`.

## Review corrections (triple-check 2026-11-30)

Pass 1: four lenses (correctness with a builder's reading, architecture with rollout and security, platform
facts, the test plan). Two said needs-rework and two build-ready-with-fixes; the coordinator checked every
blocker against the code. All are folded; one correction was taken in part (S9).

| # | Finding | Where it went |
|---|---|---|
| B1 | `l1w_redirect` leaned on `l1w_fails`, which rejects anything outside `~/Applications`, while `make-wrapper.sh` calls it on a bundle in its build folder and a wrapper named by variable may lie anywhere | 1.2 (a wrapper is marked only when made or renamed); 5.2 ("What `l1w_redirect` judges"); 5.3; OT7, OT7b; OD9 |
| B2 | The file called its tools by full path, which a stub in `PATH` never reaches: OT1 would have opened a real app | 5.1 (bare names, the precedent cited); section 8 ("The stubs"); OT1 to OT4 |
| B3 | No wrapper fixture has `CFBundleExecutable` or a program | 1.2 (the census); section 8 (`mkrw`); 5.2 row 1; 5.3 (a refusal is a line, never a failure); O1, O7; OT7 (g), OT11 |
| B4 | "Every installed Mac gets it" was false: an old-named wrapper is unmarked | 1.2; target 7; 5.3 ("Not redirected"); 5.4 (the words true either way); OD10; OT24; exit criterion 6 |
| B5 | LaunchServices keeps the program under the `.app` folder's modification time, which the plist write does not change | 1.5; Q2 (a) and (b); 5.2 ("Both end with `touch`"); OT5, OT8; section 11's hand line |
| S1 | The decline was for one run, the update has no place for a variable, and the hand undo was reversed by the next setup | target 5; 5.2 ("The decline that lasts", the commands); 5.3 (deployed); OD11; OT8, OT13, OT21, OT25; OL4; exit criterion 7; section 11 |
| S2 | No full table of states; a bad recorded value could be written back | 5.2 (the table, "valid as a program", `l1w_unredirect`'s table); OT17, OT18, OT19 |
| S3 | The order of the two writes and what a failure leaves | 5.2 ("The order"); OT5 (d), OT9a to OT9c; section 12 (`l1w_mark`'s temporary name) |
| S4 | Security: `Info.plist` is 666 everywhere; the sibling app and the bundle's own path | 1.1; 5.1; 5.5; OT1 (b), OT3 |
| S5 | The redirect removes the only hand way to sign in on a Porting Kit wrapper | 1.5; Q6; section 4 rows N, A, B; OD1, OD5; 5.4 |
| S6 | A `wineskinlauncher` left running rewrites `Info.plist` at its end | 1.1; 5.2 (the refusal); Q3 (d); OT23. The sentence that no test for running programs was needed is struck |
| S7 | A `wineskinlauncher` run by path may not work once it is not the bundle's program | 1.5; Q1c, Q3 (a), (b), (c); OD4; target 4; 5.4 |
| S8 | Porting Kit's Play names Wineskin's program by path | 1.4 (the routes); Q4; 5.4; OL1; section 12 |
| S9 | Scratch A "nothing downloaded" | Taken in part. Section 3 now uses Surviving Mars's pin with `probe-ml2/downloads`. But the first draft's claim was true of the file and wrong only of the folder: Cities: Skylines II's pin is on this Mac, in `probe-f8/downloads` (read 2026-11-30), and section 3 says so |
| S10 | Other routes: "Open With", Option or Fn | 1.1; 1.4; section 4; 5.1; 5.4 |
| S11 | Other harm of a direct open; `._wineskinlauncher` | 1.1; Q1; section 9's "Recorded before each" |
| S12 | Q1, Q2 and Q5 too thin | section 3: the preconditions, Q1 with Q1b and Q1c, Q2's real behaviour and both halves, Q5's discarded start and three after |
| S13 | Four launcher messages, not three; the parity test pins one | 1.2; 5.4; O6; OT15; exit criterion 3 |
| S14 | Tests: victims that differ in one thing, split failures, observable mutants, new rows, whole-plist compare | section 8 throughout |
| S15 | Live steps too thin | section 9: OL1's seven steps, OL1b, OL3, OL4 |
| S16 | Rollback: an older version's messages; `Contents/MacOS` replaced | section 11; OD4 |
| S17 | Small: the `CLAUDE.md` row, the game contract, the Review log's commit, the hand line's mode | 5.4, O5, the Review log, Q2 and section 11 |

### Second-pass re-check (2026-11-30)

Pass 1b: one agent, fitted to the fold of pass 1, against `f6daa2c`. No blocker; B1 to B5 are resolved in
the normative sections. Verdict build-ready-with-fixes; the coordinator spot-checked item 3. All folded.

| # | Finding | Where it went |
|---|---|---|
| 1 | 5.2's table had no row for "another valid name, a record there, no file" | 5.2: rows 2 and 3 merged into row 2, with two `--check` wordings; OT17's third case and its two mutants; sections 4 and 11 point at row 2 |
| 2 | The undo was not refused while a `wineskinlauncher` of the wrapper runs, and its order had no mutant | 5.2 ("Both functions refuse"); Q3 (d), the reverse; OT23 (c); OT8 (d) |
| 3 | Under the installer the variable is always set, so "named in the variable" must be asked after setup drops it | 1.2; 5.3; OT7b (c) |
| 4 | The touch at every run contradicted "no modification time changes" | 5.2 ("when, and only when, it wrote `Info.plist`"), rows 6 and 7; OT6 and its mutant (c) |
| 5 | Probes: `ps` cannot show a script that has ended; Q5's write; the form of the `ps` line | Q2 (the file's own line); Q5 (5.2's write, the touch included); Q1 (the line recorded as printed), 5.2 and OT23 (`pwd -P`) |
| 6 | Q6 is needed whatever Q2 gives | OD2 |
| 7 | `make-wrapper.sh` step 9 ignored the decline, and a failed redirect there had no stated outcome | 5.3; OT10 and its mutants (d), (e); OT13 |
| 8 | OT15's allow-list matched none of its patterns | OT15: two patterns added so that the entries are live, the entry that matched nothing dropped, and a dead entry now fails the test |
| 9 | Exit criterion 7 claimed a test of the update's path that no row makes | Exit criterion 7, reworded; no row added, since the update runs the same setup |
| 10 | Modification-time assertions within one second | Section 8 ("Modification times") |
| 11 | Minors: three cites; the one-line wordings; the undo's judgements, its row for no E, and `asked` on row 5; a test file for every row; OT14 and OT7b's halves in the build steps; the hand line's `lsregister`; Q1c's command; OT22 without the tag; OL4's direct open; step 2 and not step 3; section 4's recommendation; row 6's `--check` line | 1.2, 5.1, 5.2, 5.3, 5.4, sections 4, 7, 8, 9 and 11 |

## Review log

Key paths: `common/wrappers.sh`, `common/make-wrapper.sh`, `common/move-wrappers.sh`, `common/install-core.sh`,
`common/check-deploy.sh`, `common/updates.sh`, `common/test-launcher-parity.sh`,
`cities-skylines-2/scripts/setup.sh`, `cities-skylines-2/scripts/make-steam-shortcut.sh`,
`cities-skylines-2/scripts/make-shortcut.sh`, `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`,
`surviving-mars-relaunched/scripts/setup.sh`, `surviving-mars-relaunched/make-app.sh`,
`surviving-mars-relaunched/launch-relaunched.sh`, `surviving-mars-relaunched/tools/split-wrapper.sh`,
`common/launcher-window.swift`, both `INSTALL.md`. Line numbers were read at `a4d557e` and are unchanged at
`fdb42b5` (the correctness lens's `git diff`); pass 1b read them at `f6daa2c`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-30 | 1 | correctness with builder, architecture with rollout and security, platform facts, test plan | four agents; the coordinator spot-checked every blocker | Fable | `fdb42b5` | needs-rework; folded the same day |
| 2026-11-30 | 1b, a fitted re-check of the fold | the fold's edits against the code | one agent; the coordinator spot-checked item 3 | Fable | `f6daa2c` | build-ready-with-fixes; folded the same day |
