# A wrapper opened directly — make the double-click harmless

**Status: drafted 2026-11-30. Not yet checked: run `check it` before any build.** No probe has run and no
code is written. Tracking: #27 (refs #27). Commits go to `main` (CLAUDE.md, "Branches: only when required").
Written by an agent from the issue, the code and this Mac's wrappers, read only: nothing was opened, and no
Wine, Steam or game was started for it.

The fault (#27, split out of decision WD6 of `docs/plans/wrapper-names.md`): a Wine wrapper is an app, so it
can be double-clicked. Opened that way it runs Wineskin's own program, outside the game's launcher and its
lock. On one kind of wrapper that starts Steam; on the other it shows Wineskin's settings window.

Words used below. **A direct open** is a wrapper opened as an app: a double-click in Finder, `open`, a pick in
Spotlight. **Wineskin's program** is `Contents/MacOS/wineskinlauncher`, the file a wrapper's
`CFBundleExecutable` names. **A Porting Kit wrapper** was made by the Porting Kit app, or cloned from one.
**An installer-made wrapper** was made by `common/make-wrapper.sh`. **The game's app** is the small app a
player is meant to click (`Cities Skylines II.app`, `Surviving Mars Relaunched.app`); **the Steam app** is
`S734M.app`. `<workspace>` is Cities: Skylines II's workspace (`bash common/paths.sh` prints it as `CS2_WORK`).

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
`wineskinlauncher`, a Mach-O x86_64 file of 199,536 bytes; `NSBGOnly` is "1"; `Info.plist` is mode 666; the
signature is ad hoc with `Info.plist=not bound` and `Sealed Resources=none` (`codesign -dv` on the game's
wrapper today; P3 for an installer-made one, where `codesign --verify` already fails). So `Info.plist` can be
changed without breaking a seal, as the marker's write already does (`common/wrappers.sh:189-212`). Each
wrapper also holds `Contents/Wineskin.app`, Wineskin's configuration app, reachable only through Show Package
Contents.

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
- **Three messages and three lines of a guide send the player to the wrapper.** "Open Steam inside the
  wrapper" is the launchers' advice when the sign-in fails (`launch-cs2-dxmt11.sh:341`, `:402`;
  `launch-relaunched.sh:405`, which names the wrapper's file name), and
  `cities-skylines-2/INSTALL.md:168`, `:406` and `:560` say the same. On a Porting Kit wrapper a direct open
  is how that is done. **On an installer-made wrapper the advice cannot be followed today:** a direct open
  shows Wineskin's window and no Steam (1.1). That is a fault of the words, found while reading for this
  plan, and it stands whatever this plan does.
- **A wrapper is cloned whole in two places**, and a clone carries everything in `Contents`:
  `make-steam-shortcut.sh:126` (`cp -Rc`, then marked `steam` at `:128`) and
  `surviving-mars-relaunched/tools/split-wrapper.sh:128` (marked at `:132`).
- **Where each setup already acts on a wrapper:** the rename, through `wmover`
  (`cities-skylines-2/scripts/setup.sh:169-173`, for the game's wrapper and the Windows Steam's;
  `surviving-mars-relaunched/scripts/setup.sh:119-123`, for the game's). A new wrapper is marked at
  `make-wrapper.sh:236-239`, before it is moved into place.
- **The apps a direct open could be sent to carry a marker of their own:** `L1Role` `game` with
  `L1SteamAppID` (`cities-skylines-2/scripts/make-shortcut.sh:247-248`,
  `surviving-mars-relaunched/make-app.sh:171-172`) and `L1Role` `steam` (`make-steam-shortcut.sh:262`).
  14unch3r finds them the same way (`common/launcher-window.swift:138-148`).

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

So the routes left to a direct open are Finder, in `~/Applications`, where the three sit beside the apps under
names that say what they are not; `open` typed by hand; Porting Kit's library, if it lists them; and, on a
Porting Kit wrapper, a player doing what the launcher's message tells them to (1.2).

### 1.5 Not known

- What Wineskin's program does at a direct open, step by step. Its source was not read; 1.1 is two
  observations.
- Whether it reads `CFBundleExecutable`, and whether Wineskin's rewrite of `Info.plist` puts that key back.
  P3 saw one rewrite keep every key; it did not change this one first.
- What `Contents/Wineskin.app` and Porting Kit call in a wrapper, and by what: the file's path or the key.
  That Wineskin's program takes commands of the form `WSS-…` is known only from `make-wrapper.sh:188`.
- Whether Wineskin or Porting Kit can update a wrapper in place, and what that replaces.
- Whether macOS asks anything new at the next start through `wine64` once the bundle's program is another
  file. After a rename it asked about the microphone again and Steam waited (`wrapper-names.md`, "W2 fold").
- Whether a Steam started with `-silent` whose saved sign-in has expired shows a sign-in window. If it does,
  the launcher's own start is a way to sign in again; if not, there is none on an installer-made wrapper.
- How many players have installed, and of which kind.

## 2. Target

1. A direct open of a marked wrapper starts no Wine and no Steam, shows nothing of Wineskin's, and changes no
   file in the wrapper.
2. It does the thing the player most likely meant (section 6, OD3).
3. A game started by its app, by 14unch3r or by `boot-verify.sh` starts as before: same time to the window
   within the spread P4 measured, and no new question from macOS.
4. Wineskin's own tools still work on a wrapper for someone who goes looking for them, or the plan says
   plainly which do not.
5. One command puts a wrapper back exactly as it was.
6. No message and no guide of ours tells a player to do something that no longer works.

Not a target: Spotlight (#28), the modes inside an installer-made wrapper (#29), a guard against two Steams
on one account, a wrapper that is not marked.

## 3. Probes, before any code

Each runs only on James's word, on the Studio. **None touches the three real wrappers.** The scratch wrappers
live in `<workspace>/wrapper-opened-directly/`, which is not `~/Applications`, so no script of ours finds one
(`common/wrappers.sh:69`, `:84`), and each is marked with the app ID 999999, which no game has, as P3 did.
Outputs go to the same folder. Afterwards the scratch wrappers go to the Trash.

**Scratch A, installer-made, no Steam in it:** made by `common/make-wrapper.sh --wrapper
<workspace>/wrapper-opened-directly/l1-q-a.app` with Cities: Skylines II's engine pin
(`cities-skylines-2/scripts/install.sh:36-38`) and `L1_DOWNLOADS` naming the two files already on this Mac
(Surviving Mars's workspace, `probe-ml2/downloads`: sizes match the pins; the script checks the sha256).
Nothing is downloaded. **Scratch B, for Q5 only:** an APFS clone (`cp -Rc`) of the Windows Steam's wrapper,
made with no Steam of it running, re-marked 999999 at once.

| # | What is done | Read | Pass | What each outcome decides |
|---|---|---|---|---|
| Q1 | The "before". In A, `Program Name and Path` is set to `/windows/notepad.exe`. James double-clicks A, closes Notepad if it came | the processes holding A's prefix (`lsof`, never the command line); `Info.plist` before and after, key by key | A reading, not a test | Notepad came: a direct open runs the named program, which is the Porting Kit case without Steam, and Q2's "after" has something to be compared with. Wineskin's window came instead: the named program is not what decides it, and 1.1's left column needs Q5's clone to be explained before the design is trusted |
| Q2 | The redirect. A file `Contents/MacOS/l1-open` is added to A (for the probe: a script that appends a line to a file in the scratch folder and exits), and `CFBundleExecutable` is set to `l1-open` by a write of the form of `l1w_mark` (`wrappers.sh:195-206`). James double-clicks A | the line; the processes holding A's prefix; any window or dialog (James says); `log show` for `syspolicy` in that minute; `Info.plist` afterwards | The line is written; no process holds the prefix; no dialog; `Info.plist` byte-identical | Pass: candidate A of section 4 is possible. macOS refuses the app or shows a dialog: A is out, and B (section 4) is the candidate. The plist changed: the redirect is not stable by itself, and Q3 says how far |
| Q3 | Wineskin against the redirect. With A as Q2 left it: (a) `Contents/MacOS/wineskinlauncher` is run from Terminal with no argument; (b) James opens `Contents/Wineskin.app` through Show Package Contents, looks at Advanced and its Tools for an update of the wrapper, and quits; (c) if an update is offered there, he runs it | for each: what came up; `CFBundleExecutable` and `l1-open` afterwards; every other key that changed | (a) behaves as Q1 did. (b) and (c): the key and the file are still there | (a) differs from Q1: Wineskin's program reads the key, and a redirect by the key breaks its tools; then only B is left. (b) or (c) puts the key back: the redirect is kept by setup writing it again at every run (5.3), and the plan says so in the guides; James decides whether that is good enough (OD4). An update replaces `Contents/MacOS` whole: the same, and 5.3's test of "is the file there" is what catches it |
| Q4 | Porting Kit, looked at and nothing pressed: James opens Porting Kit and reads its library | whether any of the three real wrappers is listed, and under what name | A reading | None listed: Porting Kit is no route to a direct open on these Macs, and section 5 owes it nothing. Listed: its Play button is a direct open by another door; after the build it would open the game's app, which is the target; the live step OL1 presses it once then, not before |
| Q5 | A start through `wine64` with the bundle's program replaced, where a Steam can sign in. James confirms Steam is closed everywhere else on the account. In B, Steam is started by the two lines the Steam app uses (`make-steam-shortcut.sh:180-184`, `:214`), once before the redirect and, after a clean `-shutdown`, once after it | seconds to "logon OK" in the prefix's `connection_log.txt`, both times; whether macOS put a question, and which; whether Steam's window drew | The second start signs in, within 10 s of the first, with no question the first did not have | Pass: target 3 can be met, and the first live step may run on a real wrapper. A new question at the second start: the redirect costs every install one more question from macOS, as the rename did; James decides whether the gain is worth it (OD1), and if it is, the release's notes say so before anyone meets it. The first start is on a new path and may itself be asked about the microphone: that is the rename's known cost, answered once, and not this probe's finding |

Q5 uses the Windows Steam's wrapper because it holds no game and no saves: nothing of a game's Steam Cloud
can be touched. It does carry the saved sign-in, so the clone goes to the Trash the same day.

The probes do not test the fault itself on a Porting Kit wrapper with Steam (a direct open of scratch B before
the redirect). It would start a second way into the account for no new knowledge: #26 saw it, and Q1 measures
the mechanism without Steam. If Q1 does not show the named program starting, this is added as Q1b on James's
word.

## 4. Candidates

| | What | For | Against |
|---|---|---|---|
| N | Nothing. The words of 1.2 are corrected and nothing else changes | No change to Porting Kit's bundle. 1.4: the route that made #26 urgent is closed on both Macs. An installer-made wrapper, the kind new players get, already starts no Steam | A Porting Kit wrapper still starts Steam outside the lock at a double-click, and the launcher then takes that Steam over silently (1.2). An installer-made one still offers Winetricks and Advanced on a double-click, and is changed by Quit |
| A | **The issue's idea, by the key.** A small file `Contents/MacOS/l1-open` is added and `CFBundleExecutable` names it. Wineskin's program stays where it is, untouched | One mechanism for both kinds and both roles. Meets targets 1 and 2. Wineskin's file is still at its path for anything that calls it by path. Undone by one value | Changes a key Wineskin owns: Q2, Q3 and Q5 must pass. Takes away the one way a Porting Kit wrapper's Steam is opened by hand (1.2), so the words must change in the same release (OD5) |
| A′ | The issue's idea, by the file: Wineskin's program is renamed and our file takes its name | Works even if something resets the key | `make-wrapper.sh:242` and anything of Wineskin's that calls the file by path would run our file. Harder to undo. Considered only if Q3 (a) says the key is read and A is otherwise wanted |
| B | **Wineskin's own setting.** On a Porting Kit wrapper, `Program Name and Path` is set to `/nothing.exe`, the value an installer-made wrapper has | No file added and no key of the bundle's identity changed: a value Wineskin itself offers in Advanced. Removes the Steam start, which is the harm #27 names | Does not meet target 1: Wineskin's window still comes, and Quit still changes the file. Rests on P3's one observation that this value brings the window; Q1 can confirm it on scratch A by setting the value back |
| C | Not an app: the wrapper loses `.app`, or leaves `~/Applications` | Nothing to double-click | A second rename of every wrapper a week after the first, with the microphone question again ("W2 fold"); the resolver's tests (`wrappers.sh:68-69`) and 14unch3r's search for the wrapper beside the app (`launcher-window.swift:258-271`) change; WD3 was decided. Rejected |
| E | `wineskinlauncher` made not executable | One `chmod` | A direct open then shows a macOS error, which reads as a broken install; `make-wrapper.sh:242` fails. Rejected |

**Recommended, if Q2, Q3 (a) and Q5 pass: A.** If Q2 or Q3 (a) fails: B for Porting Kit wrappers, and N's
words. If James weighs 1.4 and prefers it: N. That choice is OD1.

## 5. Design of candidate A (holds only after section 3)

### 5.1 The file

One file, `common/wrapper-open.sh` in the repo, copied into a wrapper as `Contents/MacOS/l1-open`, mode 755,
the same bytes in every wrapper. It bakes in nothing: at each run it reads `L1Role` and `L1SteamAppID` from
the `Info.plist` of the bundle it is in, so a clone needs nothing done to it, and a clone marked for another
role (`make-steam-shortcut.sh:128`) redirects by its new role. It uses `/usr/bin/plutil`, `/usr/bin/open` and
`/usr/bin/osascript` by full path, and never Wine.

What it does:

1. Role `game-wrapper` with an app ID: among the `*.app` in the folder the wrapper is in, the ones whose
   `Info.plist` says `L1Role` `game` with that `L1SteamAppID`. Role `steam-wrapper`: the ones that say
   `L1Role` `steam`.
2. Exactly one: `open` it, and exit 0. It starts as if the player had clicked it, so the launcher's lock and
   every check apply.
3. None, two, or no marker: one alert, in plain words, and exit 0: "This is the folder Wine and the game live
   in. Start the game from 14unch3r, or run the installer again." The alert takes its text as an argument,
   never as AppleScript source, as the Steam app's does (`make-steam-shortcut.sh:177`).

It can never loop: no game's app and no launcher opens a wrapper as an app (1.2).

### 5.2 The write

A function `l1w_redirect <app> <the file>` in `common/wrappers.sh`, and `l1w_unredirect <app>`:

- `l1w_redirect` passes over an app that carries no wrapper's marker or fails `l1w_fails`; copies the file to
  a temporary name in `Contents/MacOS` and renames it to `l1-open`; then, in one write of the form of
  `l1w_mark` (a copy of `Info.plist` beside it, the original's mode kept, linted, renamed over), sets
  `CFBundleExecutable` to `l1-open` and records the old value in a new key, `L1WrapperExecutable`. It refuses
  when the old value's file is not in `Contents/MacOS`.
- Run again it changes nothing when the key already says `l1-open` and the file's bytes are the repo's; it
  replaces the file when the bytes differ (an update of ours); it writes the key again when something put it
  back and `L1WrapperExecutable` is there.
- `l1w_unredirect` sets `CFBundleExecutable` to the recorded value, removes `L1WrapperExecutable` and removes
  `l1-open`. After it, `Info.plist` holds the same keys and values as before the redirect.
- No test for a running game or Steam: nothing running reads this key (1.2), and both writes are renames.
  The check is asked to challenge this.
- `bash common/wrappers.sh redirect|unredirect game <app ID> | steam` are the commands by hand.
  `L1_KEEP_WRAPPER_OPEN=1` declines for a run, as `L1_KEEP_WRAPPER_NAMES=1` does for the rename.

### 5.3 Who calls it

- `common/make-wrapper.sh`, in its step 9, after the marker (`:238`) and before the move into place (`:241`),
  only when `--mark` was given. Its test at `:242` stays true: Wineskin's program is still there.
- Each `scripts/setup.sh`, after its rename step, for the wrappers it already handles (1.2): so every
  installed Mac gets it at the next update, and gets it again if Wineskin put the key back. `--check` says
  `wrapper: a double-click would be sent to the game's app: <path>` and writes nothing.
- The two clone makers call nothing: the clone carries the file and the key.

### 5.4 The words

In the same commits: the three messages and three guide lines of 1.2 no longer say "open Steam inside the
wrapper"; they say what OD5 decides. Both `INSTALL.md` files gain a short section beside "The wrapper's name":
what a double-click on the wrapper now does, how to decline, how to undo, and that Wineskin's own window is
still at `Contents/Wineskin.app` for anyone who wants it. `cities-skylines-2/INSTALL.md` steps 2 and 3 are
followed before setup has ever run, on a wrapper not yet marked, so they are untouched by the redirect; the
section says so. The changelog's entry opens with the sentence a player needs: a double-click on a wrapper
now opens the game.

### 5.5 Security

The file runs as the player when the player double-clicks the wrapper. Inside an installer-made wrapper
`Contents` is writable by every account on the Mac (#29), so another account could replace it; the same is
true today of `wineskinlauncher` and of `wine64` itself. The redirect adds no new kind of exposure and fixes
none; #29 stays its own issue. The file takes no input but its own bundle's `Info.plist`, read by `plutil`,
and passes a path to `open` as one argument.

## 6. Decisions for James

| # | Question | Recommendation |
|---|---|---|
| OD1 | Build it at all, given 1.4? | Yes, candidate A, after the probes, with no hurry: the harm is real on every Porting Kit wrapper, which is both of his Macs and every hand install, and the change is one small file and one value. N is a fair answer too, and costs only the words |
| OD2 | The probes of section 3, each on his word: Q1 to Q3 on scratch A (made from files already on the Mac), Q4 a look at Porting Kit, Q5 a clone of the Windows Steam's wrapper and two starts of Steam in it with Steam closed elsewhere | Yes to all five, in that order. Q5 last, and only if Q2 and Q3 (a) passed |
| OD3 | What a double-click on a game's wrapper does: (a) opens the game's app at once; (b) an alert that says what the wrapper is, with "Start the game" and "Cancel" | (a). It is what #27 proposes and what the person most likely meant. (b) is safer against a surprise start and one more window |
| OD4 | If Q3 shows Wineskin's own tools put the key back: accept that setup writes it again at the next run, or go to A′ or B | Accept. Someone who opens Wineskin's tools inside a wrapper has left the path this plan guards |
| OD5 | The way to sign in again inside a game's wrapper, once a double-click no longer opens its Steam. (a) Words only: the messages point to a section of the guide with one Terminal line that starts that wrapper's Steam. (b) A second door built here: `l1-open` given a word (`open <wrapper> --args steam`) that starts the wrapper's Steam as the Steam app does. (c) An issue of its own for a proper door, in the launcher or 14unch3r | (a) now and (c) opened on his word. The advice is already wrong on installer-made wrappers (1.2), so the door is owed whatever happens here, and it deserves its own plan |
| OD6 | The Windows Steam's wrapper: redirect it to `S734M.app` as well? | Yes. It is the wrapper whose direct open does almost what the Steam app does, without its checks |
| OD7 | The release: the second number rises, since someone with an install will notice | Yes, or it rides in the next release whose second number rises anyway |
| OD8 | The scratch folder `<workspace>/wrapper-opened-directly/` holds wrappers for the probes. The workspace is a recorded place; a scratch wrapper in it is new for this game | Yes, and a line in the root `CLAUDE.md` before the first is made, as the third game's probe wrappers have |

## 7. Build steps (candidate A; after the check and OD1 to OD8)

- **O0.** The probes of section 3, their results folded into sections 1 and 4, and a fitted re-check of the
  fold. The root `CLAUDE.md` line of OD8 comes first.
- **O1.** `common/wrapper-open.sh` and its tests (OT1 to OT4).
- **O2.** `l1w_redirect`, `l1w_unredirect` and the two commands in `common/wrappers.sh`; tests OT5 to OT9.
- **O3.** `common/make-wrapper.sh` step 9; test OT10.
- **O4.** Both `scripts/setup.sh`, with `--check`'s line and the decline; tests OT11 to OT13. The clones: OT14.
- **O5.** The words (5.4): the three messages, the guides, the changelog under "Unreleased"; tests OT15, OT16.
  `common/test-launcher-parity.sh` is run: the messages are outside the shared blocks, and the test says so
  if that is wrong.
- **O6.** Every test file run; every mutant of section 8 applied to a copy of the real source, seen red, and
  put back. The as-built header written into this file in the same commit.

## 8. Test plan

Scratch homes and stub programs only: a stub `open` and a stub `osascript` that record their arguments; no
Wine, no Steam, no real wrapper. A new file `common/test-wrapper-open.sh` holds OT1 to OT9 and OT14; the
others go into the files named.

| # | Subject | Case and what must be seen | Mutant that turns it red |
|---|---|---|---|
| OT1 | the file, a game's wrapper | A fixture wrapper marked `game-wrapper` 999999 beside an app marked `game` 999999 and an app marked `game` 888888: `open` is called once, with the first app's path as one argument; exit 0; `osascript` not called | the app ID comparison removed: two candidates, the alert comes instead |
| OT2 | the file, the Windows Steam's | Marked `steam-wrapper`, beside an app marked `steam`: `open` called once with it | the `steam` branch made to look for `game` |
| OT3 | the file, nothing to open | No matching app; two matching apps; no marker; an `Info.plist` that does not parse: each time `open` is not called, `osascript` is called once, exit 0, and the alert's text arrives as an argument (a fixture path holding `"` and `&` runs nothing) | "exactly one" replaced by "take the first": the two-app case opens one |
| OT4 | the file never runs Wine | The file's text names no `wine`, no `wineskinlauncher` and no `steam.exe`; with a `PATH` of stubs that fail on any other program, OT1 still passes | a `wine64` line added to a copy |
| OT5 | the write | After `l1w_redirect`: `CFBundleExecutable` is `l1-open`, `L1WrapperExecutable` is `wineskinlauncher`, `Info.plist` lints and has its old mode (666 in the fixture), every other key is unchanged (a key-by-key compare), `l1-open` is byte-identical to the repo's file and mode 755, and `wineskinlauncher` is byte-identical to what it was | (a) the mode not kept (b) the old value not recorded |
| OT6 | the write, again | A second run changes no byte and no modification time; with a stale `l1-open` the file is replaced and the plist is not; with the key put back to `wineskinlauncher` and `L1WrapperExecutable` still there, the key is written again | the "bytes differ" test removed: the stale file stays |
| OT7 | what is passed over | An unmarked wrapper; an app marked `game`; a symlink; a wrapper whose `CFBundleExecutable` names a file that is not there: each is left byte for byte, with one line saying why | the marker test removed: the app marked `game` is changed |
| OT8 | undo | `l1w_redirect` then `l1w_unredirect`: `Info.plist` is equal key by key to the copy taken first, and `l1-open` is gone. `l1w_unredirect` on a wrapper never redirected changes nothing | `L1WrapperExecutable` left behind |
| OT9 | a failed write | `Contents` made read-only: exit 1, one line on standard error, `Info.plist` and `Contents/MacOS` unchanged, no temporary file left | the cleanup of the temporary file removed |
| OT10 | a new wrapper (`common/test-make-wrapper.sh`) | Made with `--mark game 999999`: redirected as OT5 before it appears under its name. Made without `--mark`: not redirected | the call moved after the move into place: a watcher sees the wrapper under its name with the old key |
| OT11 | setup (`cities-skylines-2/scripts/test-setup.sh`, `surviving-mars-relaunched/scripts/test-setup.sh`) | A run redirects the game's wrapper, and Cities: Skylines II's also the Windows Steam's; the summary names each; a second run says nothing was to do | the call removed from one setup |
| OT12 | setup `--check` | Prints the `wrapper:` line of 5.3 and changes no byte under the scratch home | `--check` calling the write |
| OT13 | the decline | With `L1_KEEP_WRAPPER_OPEN=1` no wrapper is changed and setup says how it was declined; exit as without it | the variable not read |
| OT14 | a clone | A redirected game fixture is copied whole and marked `steam`, as `make-steam-shortcut.sh:126-128` does: with no further step its `l1-open` opens the app marked `steam`, not the game's. The same for a clone marked for another app ID | the role baked into the file at copy time |
| OT15 | the words | No launcher and no `INSTALL.md` holds "inside the wrapper" in a sentence that tells the player to open Steam; the three messages name what OD5 decided | one old sentence put back into a copy of a launcher |
| OT16 | nothing of ours opens a wrapper as an app | A census, as WT12 is: in code files, `wineskinlauncher` appears only in `common/make-wrapper.sh` and the two fixtures of 1.2, and no line passes a resolved wrapper's path to `open` | an `open "$APP"` line added to a copy of a launcher |

Not testable without a Mac's screen, and so live steps: that macOS runs `l1-open` at a double-click and asks
nothing; that the game still starts.

## 9. Live steps (each on James's word)

Recorded before each: every wrapper's `Info.plist`, the listing of its `Contents/MacOS`, and
`setup.sh --check`'s output, in `<workspace>/wrapper-opened-directly/`.

- **OL1, the Studio.** With the games and every Steam closed: `--check` for each game names three redirects
  and nothing else; both setups run from `main`. Then, in this order: `boot-verify.sh`, detached, `VERDICT:
  PASS`; Surviving Mars started from 14unch3r, to its menu, and quit; the Steam app opened and Steam's window
  seen. Pass so far: each start within the spread of the last three before the change, and no question from
  macOS that the starts before did not have. Then James double-clicks each of the three wrappers in Finder:
  the two games' apps and the Steam app open, nothing of Wineskin's shows, and each `Info.plist` is
  byte-identical afterwards. If Q4 found the wrappers in Porting Kit's library, its Play is pressed once on
  one of them and the same is read.
- **OL2, the MacBook.** The same, after an update from `main`.
- **OL3, an installer-made wrapper.** The installer's own wrapper stage is run against a scratch path
  (`SM_WRAPPER` naming a wrapper in the scratch folder, as P5 did); it is redirected as made; James
  double-clicks it: the alert of 5.1 comes (no app carries its marker beside it) and no Wineskin window.
- **OL4, the undo.** On the Studio's Windows Steam's wrapper: `bash common/wrappers.sh unredirect steam`, the
  plist compared with OL1's "before", then setup again.

## 10. Exit criteria

1. Section 3's probes are recorded in section 1, each with what it decided, and a re-check passed after them.
2. OD1 to OD8 are answered and written here.
3. Every test file passes on the commit, and every mutant of section 8 was applied to real source and seen
   red, then restored.
4. OL1 to OL4 passed and are recorded at the foot.
5. No message or guide tells a player to open a wrapper (OT15), and OD5's answer is in the guides; if it was
   (c), its issue is open and named here.
6. The changelog's entry is under the release that carries it, and #27 has a comment with the result, posted
   on James's word. #27 is closed by him, not by a commit keyword.
7. The as-built header is in this file.

## 11. Rollback

- **Before OL1:** the commits are reverted. No Mac has changed but for the scratch wrappers, which are in the
  Trash.
- **One wrapper, by hand:** `bash common/wrappers.sh unredirect game <app ID>` (or `steam`), with nothing
  else to stop first. Without our scripts: `plutil -replace CFBundleExecutable -string wineskinlauncher
  <wrapper>/Contents/Info.plist`; the extra file and key are harmless if left.
- **To keep a Mac as it is through an update:** `L1_KEEP_WRAPPER_OPEN=1` in front of the line.
- **An older version of ours on a redirected Mac:** nothing to do. No version runs the bundle's program
  after the wrapper is made (1.2), and none reads the new key.
- **After `release` has moved:** `release` only moves forward. A fault gets a successor version whose setup
  runs `l1w_unredirect`; until then the hand command above.

## 12. Not in this plan

- A proper way to sign in again inside a game's wrapper (OD5 (c)).
- A lock between the Windows Steam and a game's Steam on one account (`wrapper-names.md`, section 10).
- Spotlight's ranking of the game's app (#28). Modes inside an installer-made wrapper (#29).
- The wrappers' shared bundle identifier, and Wineskin's `Info.plist` keys other than the one named.
- Unmarked wrappers, and wrappers outside `~/Applications`.
- Anything inside `Contents/Wineskin.app`.

## Review log

Key paths: `common/wrappers.sh`, `common/make-wrapper.sh`, `common/move-wrappers.sh`, `common/install-core.sh`,
`cities-skylines-2/scripts/setup.sh`, `cities-skylines-2/scripts/make-steam-shortcut.sh`,
`cities-skylines-2/scripts/make-shortcut.sh`, `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`,
`surviving-mars-relaunched/scripts/setup.sh`, `surviving-mars-relaunched/make-app.sh`,
`surviving-mars-relaunched/launch-relaunched.sh`, `surviving-mars-relaunched/tools/split-wrapper.sh`,
`common/launcher-window.swift`, both `INSTALL.md`. Line numbers were read at `a4d557e`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
