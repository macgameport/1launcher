# A wrapper only its owner can use — closing it to the Mac's other accounts (#29)

**Status: check-it'd 2026-12-21 — build-ready-with-fixes (pass 1), corrections folded; the fold was
re-checked the same day and that pass's corrections folded too.** Probes KP1 to KP4 ran on 2026-12-21 and passed, and so did KP5a and KP5b, which James typed (4.1, "What the probes read"). **check-it'd 2026-12-21 — build-ready-with-fixes (the pass after the probes), corrections folded;** that fold changed 3.2's step 5, and its re-check the same day found nothing that stops the build (its corrections are folded too). **Built 2026-12-21 (KB1 to KB7), and KL0 passed the same day; KL1 passed on the Studio 2026-12-22; not released.** Tracking: #29 (refs #29). Commits go to `main` (CLAUDE.md, "Branches: only when required").
Written on Fable 5.2.

> **Released in `v0.6.0` on 2026-12-30** (`40389e9`), with KB8, the guides' lines: a row in Cities: Skylines II's
> Troubleshooting, and in the other two guides, which have no such table, a section "Other accounts of this Mac" with
> the same words. KL1b passed first (4.3). Left: KL2, KL3, #29's closing.
>
> **🔧 As-built (2026-12-21): KB1 to KB7 built on `main`, not released.** `d7bf206` (KB1), `a9bbc52` (KB2), `93be55a`
> (KB3 and KB4, one commit since they share the installer's transcript), `0de0224` (KB5), `3a557cd` and `c25cf23` (KB6),
> `5b6ef11` (KB7). All 54 test files green on `c25cf23`; every mutant of section 5 applied and seen red, with some
> more. KL0 passed (4.3). `CHANGELOG.md` has its line under "Unreleased". KL1 passed on
> 2026-12-22 (4.3). **Open:** KL1b, the guides' lines (KB8) at the release, KL2, KL3, and #29's closing.
> **Differs from the plan:**
> - **The source of a clone is closed and looked at first** (`c25cf23` and the commit of this line, found by the
>   security review of the commits): a copy is the player's in every entry, so it would hide what another account wrote
>   into its source. Both clone makers stop when a source holds something that is not the player's (S2) or is not
>   a whole wrapper. The builder of `S734M.app` runs no Wine
>   from such a wrapper; it still builds the app, which itself says S2 and starts nothing.
> - Every closing that finds something makes six walks (1.5 says five, and six at a first closing), and `still-open`
>   counts the door, as `.`, when the door itself stays open.
> - In S1 to S4 a C1 control character of a path is not replaced, and the cut at 200 is in bytes. `--check` also says
>   S3 for `unread`. The home folder prints as `~` in its resolved form too, as the installer passes it.
> - KT9's cases run the real launchers to their next stop, in place of the block cut out and run alone.
> - **One test was intermittent, before this build too (fixed 2026-12-21):** `cities-skylines-2/scripts/test-install.sh`, the cases of a
>   Steam start that ends with no network ("no network (7), a tunnel", "the transfer cut (18)" and the like) now and
>   then count 2 starts where 1 is wanted. Several copies at once: 2 of 3 runs with the build, 2 of 4 at `2227f1b`,
>   before it. The cause was the test, not the installer: its stand-in for a poll lasts 0.15 s, and on a busy Mac three
>   passed before the stand-in for Steam had run (`cities-skylines-2/GOTCHAS.md`, 2026-12-21). A poll now waits for it.
>
> **Verify against:** `common/wrappers.sh` (`_l1w_close`, `l1w_close`, `l1w_close_say`), the block `close-wrapper` of both
> launchers, `core_wine` in `common/install-core.sh`, both `scripts/setup.sh`.

Facts are marked **[measured]** (read on the Studio on 2026-12-21, at `0cf000c`, unless a date is given),
**[measured, pass 1]** (read the same day by a lens of the review), **[record]** (a file of this repository,
with its line) or **[inferred, not measured]**.

## 0. What is open, in one paragraph

A Wine wrapper lives in `~/Applications`, which every account of a Mac can enter. Inside it, other accounts can
**change** files: in a wrapper the installer made, `Contents` itself, the folder of libraries Wine loads and
the prefix are writable by all, and in every wrapper, Porting Kit's too, `Info.plist` and thousands of program
files are. That is #29. The measurements for this plan found a second thing #29 does not name: other accounts
can **read** everything in a wrapper, among it Steam's own configuration files, where its sign-in is kept. This
plan closes both: the wrapper's folder becomes one only its owner can enter, and nothing inside stays writable
by group or others. It is done when a wrapper is made, by the installer, at every setup, and at every start. It
also says what happens when something in a wrapper belongs to someone else. KB1 to KB7 are built (2026-12-21); the probes are run and
section 6's decisions are made (2026-12-21).

## 1. What is true now

### 1.1 What other accounts can change, wrapper by wrapper

**[measured]** Entries are counted with `find -P <wrapper>`; "writable" adds `! -type l -perm +022` (not a
symbolic link, writable by group or others); "not the player's" is `! -user <uid>`. Both lenses that counted
again, with `/usr/bin/find`, got the same numbers.

| Wrapper | Made by | Entries | Writable by group or others | Folders among them | Not the player's |
|---|---|---|---|---|---|
| the Windows Steam's (`wrapper-0.app`) | Porting Kit | 28,205 | 10,373 | 4 | 0 |
| Surviving Mars's (`wrapper-3215050.app`) | Porting Kit, cloned | 40,132 | 9,827 | 4 | 0 |
| Cities: Skylines II's (`wrapper-949230.app`) | Porting Kit | 84,802 | 8,326 | 19 | 0 |
| `probe-wr-d3dm30.app` (the third game's workspace) | `common/make-wrapper.sh` | 73,930 | 1,996 | 189 | 0 |
| `probe-wr-dxmt.app` (the same) | `common/make-wrapper.sh` | 70,980 | 3,787 | 191 | 0 |
| KP1's scratch wrapper, as made on 2026-12-21, no Steam in it | `common/make-wrapper.sh` | 8,306 | 2,038 | 187 | 0 |

- **An installer-made wrapper** (`probe-wr-d3dm30.app`, and #29's own reading of 2026-11-18: 2,043 entries): the
  bundle folder is 755; `Contents` is 777; `Contents/Info.plist` is 666; `Contents/Frameworks` is writable;
  `Contents/SharedSupport/Logs` is 777; the prefix, `drive_c` and `dosdevices` are 777. `Contents/MacOS`, the
  `wine` folder and `wine64` are 755. Outside the prefix, five entries are open: `Contents`, `Frameworks`,
  `Info.plist`, `Logs` and the file in it.
- **A Porting Kit wrapper** (the Studio's three): every folder of the spine is 755 and `wine64` is closed, but
  `Info.plist` is 666 and 8,200 to 10,400 files are mode 777. About two thirds of the open entries are Steam's
  own (`Program Files (x86)/Steam/...`: 6,975 of 10,373 in the Windows Steam's wrapper); the rest are Wine's
  own `windows/system32` and `syswow64` (about 1,800 together there), the prefix's `users` folder and the
  Paradox launcher. Among all of them are about 1,450 `.dll` and 230 `.exe` files in each wrapper
  **[measured, pass 1]**.
- No entry of the three real wrappers carries an access-control list (`find -acl`: 0), and none of their doors
  does. In each: 0 regular files with more than one hard link, 0 setuid or setgid entries, 0 locked files
  (`uchg`) **[measured, pass 1]**.
- Each wrapper holds 230 to 250 symbolic links. Some leave it: `dosdevices/z:` points at `/`, and others at
  mounted volumes and devices. **Anything that walks a wrapper must not follow a link.**
- A name in a wrapper can hold a control character: each real wrapper holds `Icon` followed by a carriage
  return at its top **[measured, pass 1]**.

### 1.2 What sets the modes

- **The template's program sets the mass of them in a wrapper the installer made.** `Contents/MacOS/wineskinlauncher` (199,536 bytes, the same
  file in all three real wrappers) holds 18 `chmod` commands as text **[measured, `strings`]**, among them
  `chmod -R 777 "%@"`, `chmod -R 777 "%@/drive_c"`, `chmod 666 "%@/Info.plist"`, `chmod 666 "%@/%@.reg"`,
  `chmod -R 777 "%@/Logs"` and `chmod -h 777 "%@/dosdevices"`. **All 18 were read on 2026-12-21** (the same
  file, by its sha256, in the scratch wrapper and the Windows Steam's): seventeen set 777 or 666, and one sets
  700 on a folder under `/tmp`. None sets a mode that group or others can read and not write, which is what
  3.1's second part rests on: whatever this program reopens, a `+022` test finds. Which of them a given run executes:
  **[measured on the scratch wrapper, in one run each: KP1 and KP4b]** a run that starts a program sets 777 on everything under `drive_c`, on `dosdevices`
  and on `Logs`, and 666 on `Info.plist` and the three registry files; it does not touch the wrapper's own
  folder, `Contents`, `Contents/Frameworks` or the `prefix` folder itself. A run that only shows the settings
  window changes no mode (KP4; the tools inside that window were not tried). The three real wrappers do not
  carry KP4b's footprint: in the Windows Steam's, `drive_c`, `dosdevices` and `Logs` are 755 and the registry
  files 644 **[measured, the pass after the probes]**, while thousands of its files are writable (1.1). Which
  run of which program gave a Porting Kit wrapper its writable files stays **[inferred, not measured]**
  (4.1, "What the probes read"). Of the entries of the three real wrappers born in
  July 2026, the month they were made with Porting Kit, 14,235 of 14,965 are writable by group or others.
- **`common/make-wrapper.sh:215-216`** **[record]** sets 666 on the three registry files and `Info.plist` and 777
  on `Logs`, in the branch where it ended the template's program itself. It copies what that program does after
  its wait (`:20-22`).
- **Since our launchers took over, in August 2026, few entries are made open, but some are.** **[measured]** Of
  the 54,658 entries that are not links and were born since 2026-08-01 in the three real wrappers, 109 are
  writable by group or others. Four of them by others: the three `Info.plist` files, written again by the
  rename of 2026-11-23 with the mode they had (1.4), and one `.bak` copy of a patched game file with its
  original's mode. The other 105 are writable by group only (70 of mode 664, 35 of 775): the cache, storage
  and logs of Steam's web helper, the Package Cache of a Visual C++ installer, and temporary files. Some were
  born on the day of the measurement. Why they get group write is not measured. (A birth time can be set to
  any date by a program that asks for it; `utimes`, the common call, only moves it earlier
  **[measured, pass 1]**. The count assumes no program set one later than the truth.)
- **So write bits alone do not stay closed.** Windows programs make a few group-writable entries in every
  session, and the group of every open entry is `staff` (1.3).
- **When the template's program runs.** At `make-wrapper.sh:188` **[record]**, once per wrapper; and when a
  person opens the wrapper itself (`docs/plans/wrapper-opened-directly.md`, 1.1: an installer-made wrapper shows
  Wineskin's settings window, a Porting Kit one starts its Steam). Our launchers never run it
  (`docs/plans/wrapper-names.md`, 1.5).

### 1.3 Who can reach a wrapper, and what they can read

**[measured]** The home folder and `~/Applications` are both `drwxr-xr-x`, owned by the player, group `staff`;
each wrapper's own folder is `drwxr-xr-x` too. The Studio's one account has `staff` as its primary group, and
the group of every open entry in the three wrappers is `staff` **[measured, pass 1]**; that a second ordinary
account is in `staff` too is **[inferred, not measured]**. The Studio has one account; the family iMac has two
(`docs/plans/launcher-all-accounts.md`). So on a Mac with a second account:

- **It can write** wherever 1.1 says "writable". What it could do with that is what #29 already says: change
  files the player's launcher then runs as the player.
- **It can read everything.** In each of the three real wrappers, `Steam/config` is `drwxr-xr-x` and all six
  files in it are readable by others, `config.vdf` and `loginusers.vdf` among them; the prefix's registry
  files are 644. Their contents were not opened for this plan. Steam keeps its saved sign-in inside the prefix
  **[inferred, not measured: where exactly was not read]**.
- **It can make a hard link** to any file it can read, in a folder of its own, and the link goes on reading
  that file after the path to it is closed **[measured, pass 1: a link made to a file of another owner; a
  link made before a folder was closed still read the file]**.
- **By contrast** `~/Library` and `~/Library/Application Support` are `drwx------`: what a Mac program keeps
  there, no other account can enter. The project's own folders are under them. The wrappers are the one part
  of an install that sits where others can go. Two of the fifteen entries of the Studio's `~/Applications` are
  already `drwx------`.

### 1.4 What of ours reads or relies on these modes

- `l1w_fails` (`common/wrappers.sh:64-77`) judges the bundle folder only, on purpose: a test of `Contents` would
  pass over every installer-made wrapper (`common/test-wrappers.sh:175-176`, WT5, and its mutant 10). **This
  stays.** A wrapper that is not closed yet must still be found, or nothing could ever close it. A bundle
  folder of mode 700 passes its test as one of 755 does (`:72`).
- `l1w_find` takes a wrapper the player named in `$CS2_WRAPPER` or `$SM_WRAPPER` "as it is", with no test
  (`common/wrappers.sh:105-109`), and its step 3 takes an old name with a prefix folder (`:116-121`). So a
  path that comes out of `l1w_find` is not known to be a wrapper.
- `l1w_mark` (`common/wrappers.sh:189-212`) writes `Info.plist` again with the mode it had (`:205`);
  `common/test-wrappers.sh:229` and `common/test-move-wrappers.sh:104` hold that mode at 666 for a 666 file. It
  stays: it keeps whatever mode a closing left.
- `common/test-make-wrapper.sh:427` asserts 666 and 777 on six paths of a made wrapper, and its mutants 18 and 19
  (`:85-86`) remove the two lines of 1.2. These change (KB2).
- Nothing of ours needs group or others to read or write: every launcher, installer and setup runs as the
  player, and `make-wrapper.sh:64` refuses to run as root. What reads a wrapper was read for pass 1 and runs as
  the owner: 14unch3r (`common/launcher-window.swift:179-184`, `:275-294`), `common/move-wrappers.sh` (a `mv`
  within `~/Applications`), `common/mac-inventory.sh`, the two clone makers (`cp -Rc`), `repatch.sh` and the
  patch scripts, `scripts/boot-verify.sh`.
- **Precedent for the rule.** "A folder of your own that only you can write to" is already asked of the
  project's other folders: `own_folder` (`cities-skylines-2/scripts/move-install.sh:47-52`), `_l1u_own1`
  (`common/updates.sh:111`), and `close_modes`, which runs `chmod -R go-w` over the runtime folder
  (`move-install.sh:70`, test LT26). The wrappers were the exception. No sibling repository has a rule of this
  kind (a search of `~/github/*/docs` for `chmod go-w` on 2026-12-21 found only this repo's plans and
  unrelated notes).

### 1.5 What a closing costs

**[measured]** One walk of the largest wrapper (84,802 entries) takes 0.13 to 0.25 s; Surviving Mars's takes
0.16 s. All were read with the disk's cache warm; a cold walk is not measured. A start that finds nothing to
close walks once. One that finds something walks five times (3.2), six at a first closing (the count of `closed <n>` is then a
walk of its own), so about a second, and by 1.2 most starts
will find a few entries.

## 2. What is wanted, and what is not

**Wanted.** No other account of the Mac can open a wrapper of ours by its path, and nothing inside one is
writable by group or others. A new wrapper is made that way; an installed one becomes so at its next update,
setup or start, whichever comes first; and it is put back that way if something opens it again. An entry in a
wrapper that belongs to another account is noticed and said.

**Not a target.**
- **Finding out whether a file was read or changed before the closing.** Modes say who can now, not who did. A
  player who wants certainty installs again (each guide's "Uninstall") and signs Steam out of its other
  devices in Steam's own settings.
- **A file another account already holds open.** A hard link it made beforehand and a process of its that is
  already inside the wrapper are closed by 3.1's third part, but for the window of the next line.
- **The time between a direct open and the next closing.** A direct open that starts a program sets 666 and
  777 on files and folders that already exist (KP4b), behind the closed door. Until the next closing (a start
  through the game's app or `S734M.app`, a setup, an install or an update), a link another account made before
  the first closing reads and writes its file again, and a process of its whose working folder is in a
  reopened folder reads, writes and makes links below it. Nobody else can make a link in that time: the door
  is closed. The next closing takes every bit for group and others from what it finds writable (3.1's second
  part) and so cuts that process off again; a file that is not writable then (one a Windows program wrote at
  644 in that time) keeps its read bits, and a link that process made to it goes on reading it
  **[inferred, not measured: when in a run the template's program sets its modes was not read; the closing's
  side was executed on a fixture by the fold's re-check]**. `wrapper-opened-directly.md`'s candidate A is what
  ends the window.
- **An administrator of the Mac.** One can become any user. This is about ordinary accounts.
- **Wrappers shared between accounts.** Each account installs its own games
  (`docs/plans/launcher-all-accounts.md`, section 2); Wine does not run in a prefix another user owns
  **[inferred, not measured]**.
- **Access-control lists and file flags.** None was found (1.1), and only the owner or root can set a list.
  `chmod` does not remove an entry of a list; a locked file is reported as one that could not be closed (3.2).
- **The small apps the builders make, and the project's folders in `~/Library`.** **[measured]** Nothing in
  `S734M.app`, the game's app or `~/Library/Application Support/1launcher` is writable by group or others, and
  the folders are under `~/Library` (1.3).
- **The probe wrappers in the workspace.** They are under `~/Library`.
- **The maintainer's scripts that run `wine64` in a real wrapper themselves** (`scripts/steam-render-cell.sh`,
  `settings-series.sh`, `capture-freeze.sh`, `install-webhelper-shim.sh` and their kin). They are run by hand,
  on a Mac whose wrappers the launcher has closed.
- **`~/Applications` itself.** It stays as it is: other programs keep apps there.
- **Moving the wrappers under `~/Library`** (KD11). There the door would be macOS's own, which the template's
  program cannot reopen, and a wrapper would leave Spotlight and Launchpad, which
  `wrapper-opened-directly.md` wants too. It is a move of every installed wrapper and of every place that
  looks for one, and so its own plan; `l1w_close` works wherever a wrapper is.
- **`wrapper-opened-directly.md`'s candidate A.** It would stop the template's program from running on a
  double-click, and so stop the re-opening at its source. It stays its own plan; this one does not wait for it.
- **A process umask for Wine.** The group-writable entries of 1.2 come under the default umask, so a `umask`
  line in the launchers would not prevent them.

## 3. The design

### 3.1 The rule, in three parts

1. **The door.** The wrapper's own folder (the `.app`) is mode 700. No other account can open anything in it
   by its path, whatever the modes inside are at that moment.
2. **Inside, at every closing.** Every entry inside, symbolic links excepted, that is writable by group or
   others loses all its bits for group and others (777 and 775 become 700, 666 and 664 become 600). An entry
   that is not writable by them keeps its mode (644, 755 and 700 stay).
3. **Inside, when the door is found open** (KD10 (a)). Every entry inside, links excepted, loses all its bits
   for group and others (777 and 755 become 700, 666 and 644 become 600, 444 becomes 400). Whatever was in the
   wrapper while its door was open could be linked to from outside, or be the working folder of another
   account's process; after this, such a link opens nothing and such a process can enter no folder
   **[measured, pass 1: a folder set to no access cut off a process whose working folder was inside; the
   other name of a hard-linked file shows the new mode, measured 2026-12-21]**. Entries made later, behind a
   closed door, keep their read bits: nobody could have linked to them by their path (section 2 names the one exception). An entry found writable again behind
   a closed door is not such an entry: the template's program sets 666 and 777 on files that were there
   before (KP4b), so the second part treats it as one that could have been linked to, and takes its read
   bits too.

A symbolic link is never changed and never followed. An owner's bits never change.

**Why all three.** The door alone rests on one folder's mode, and leaves what another account arranged
beforehand as it was. The second alone leaves everything readable, and leaves the entries Windows programs
keep making group-writable (1.2) reachable until the next start. The third is what makes "closed" true for a
wrapper that stood open for months. #29 as written asks only for the second
part; KD8 (a) added the door and KD10 (a) the third, both decided on 2026-12-21.

### 3.2 `l1w_close`, in `common/wrappers.sh`

One function does it, so that every caller closes the same way: `l1w_close <app> [--check]`, and the same from
the command line as `bash wrappers.sh close <app> [--check]`. The work is in `_l1w_close <app> <uid> [--check]`,
which `l1w_close` calls with `$(/usr/bin/id -u)`: a test calls it with another number to see the `not-yours`
branch without being root. No environment variable changes whose entries count as the player's.

1. **How it runs.** The work runs in a subshell, so the caller's working folder never changes. `find`, `chmod`,
   `stat`, `tr` and `awk` are called by their full paths (`/usr/bin/find`, `/bin/chmod` and so on): the tests
   below are BSD `find`'s (`-perm +022`), and neither another `find` earlier in a player's `PATH` nor an
   exported shell function of that name may answer for it. Standard error of `find` and `chmod` is dropped: a
   locked file would otherwise print `chmod`'s own complaint.
2. **Only a wrapper is closed.** Trailing slashes are cut from `<app>` first (a link named with one would
   pass for a folder). `<app>` must be a real folder, not a symbolic link, that holds a folder
   `Contents/SharedSupport/prefix` and a file `Contents/Info.plist`. Anything else prints one line
   `not-a-wrapper <path>` and returns 3, with nothing changed. (1.4: a path from `l1w_find` can be anything a
   player typed. Without this, `CS2_WRAPPER="$HOME"` would close the home folder.) A link to a wrapper is
   refused too: the game still starts through it, and it is never closed.
3. **The quick look.** `cd` into `<app>` (`CDPATH=` unset), then
   `find -P . \( ! -user <uid> -o \( ! -type l -perm +022 \) -o \( -path . -perm +077 \) \) -print -quit`
   (the last test is the door's: the top folder with any bit for group or others). When it prints nothing and
   exits 0, the wrapper is closed and wholly the player's: return 0, print nothing. A `find` that fails (a
   folder it cannot read) is never "clean".
4. **Before.** Whether the door is open (`stat -f %Lp .`), and the list of open entries inside:
   `find -P . -mindepth 1 ! -type l -perm +022`.
5. **The closing** (skipped under `--check`), the inside first and the door last:
   - inside, one walk, which reaches a folder before what is in it:
     `find -P . -mindepth 1 ! -type l -user <uid> -perm <test> -exec chmod -h go-rwx {} +`, where `<test>` is
     `+077` when step 4 found the door open (3.1's third part: every entry with any bit for group or others),
     and `+022` when it found it closed (3.1's second part: the entries writable by them);
   - then the door: `chmod -h go-rwx .`.
   The open door is the only record that 3.1's third part is still owed for every entry, so it is closed last: a closing cut
   short (Control-C, a power cut) is found open at the next run and done again from the start.
   `-h` makes `chmod` act on a link itself if an entry was exchanged for one between the test and the change
   **[measured for the last part of a path: `chmod -h go-w` on a link left its target at 666]**.
6. **The reading the result is taken from.** The door's mode again, and two more walks: entries still open
   (`-mindepth 1 ! -type l -perm <test>`, with step 5's `<test>`: after a first closing, any bit for group
   or others), and entries not the player's (`! -user <uid>`,
   links and `.` included). The result rests on this reading only, not on what step 5 reported. A reading walk
   that fails counts as unread.
7. **What it prints and returns.** Lines on standard output, each starting with a fixed word. A line with a
   count is followed by at most five paths, one per line: indented two spaces, relative to the wrapper with no
   leading `./`, every control character replaced by `?`, cut at 200 characters. Every list is taken as
   `find … -print0 | tr '\n\000' '?\n'`, so a name that holds a line break is one line and one count, and
   cannot write a line that starts with a fixed word **[measured 2026-12-21]**. `find`'s own exit status is
   read through that pipe (`set -o pipefail` in the subshell): without it a failed walk reads as a clean one.
   - `closed-folder`: the door was open and is 700 now;
   - `closed <n>`: the count of step 4 less the count of entries still writable by group or others after the
     closing (a `+022` test, whichever `<test>` step 5 used), when above 0, with the first five of step 4;
   - `open-folder` and `open <n>`: under `--check`, what a closing would close;
   - `still-open <n>`: what the closing could not close, the door counted and listed as `.` (a volume that
     keeps no modes, a locked file; an entry that is open and not the player's is counted here and under
     `not-yours`);
   - `unread`: a part of the wrapper could not be read;
   - `not-yours <n>`: entries owned by another user.
   Returns 3 for `not-a-wrapper`; else 1 when any entry is not the player's; else 2 for `still-open` or
   `unread` (under `--check`: when anything is open); else 0.

**`l1w_close_say <app> [--check]`** is the same call with sentences for a person: it runs `l1w_close`, prints
the sentence of 3.4 that fits, and returns `l1w_close`'s code. From the command line:
`bash wrappers.sh close-say <app> [--check]`. Every caller but `make-wrapper.sh` and the clone makers uses it,
so the words exist once.

### 3.3 Who calls it

**S2 always stops its caller,** with `--check` or without, with two exceptions named below (the Windows
Steam's wrapper in Cities: Skylines II's setup, and the clone makers). Any other return
(2, 3, or 127 from an older deployed `wrappers.sh` that has no such function) goes on.

| Caller | Where | What it does |
|---|---|---|
| `common/make-wrapper.sh` | after the marker (`:237-239`), before the wrapper is moved into place (`:240-241`); `wrappers.sh` is read always, not only with `--mark` | `l1w_close`. Any return but 0 fails the step as its other steps fail, with the function's lines and "The new wrapper could not be closed to the other accounts of this Mac."; nothing is left at the target |
| `common/install-core.sh`, `core_wine` | in the branch where the wrapper already exists (`:410`), so before `core_lock`, D3DMetal's copy, Steam's installer and Steam | `l1w_close_say "$W"`, with `--check` under `CHECK=1` (setup never runs in that mode, so this is the one call a `--check` install makes: S4 is a line of its report and its exit code is as before). On 1: the sentence and "The installer stops here.", exit 1. Any other return goes on |
| each game's `scripts/setup.sh`: **the look** | in the part that changes nothing. Cities: Skylines II: directly after the `--mac-only` block (`:272-281`), so before the report's `wine64 --version` (`:292`). Surviving Mars: after `find_wrapper` and the stops that follow it (`:117-160`), before `--check`'s lines (`:184`) | `l1w_close_say "$WRAPPER" --check`. On 1: the sentence and "Setup stops here, before it moves or copies anything.", exit 1. S4 is printed whenever it comes: under `--check` it is the report's line, and without it the closing follows a few lines later |
| each game's `scripts/setup.sh`: **the closing** | directly after the `--check` exit (Cities: Skylines II `:314-315`, after `caution_ask`; Surviving Mars `:190`), before anything is moved, copied or renamed | `l1w_close_say "$WRAPPER"`. On 1 (an entry that appeared since the look): as the look. Cities: Skylines II's then does the same for the Windows Steam's wrapper (`l1w_find steam`; none found or two marked: skipped), where a 1 is said with "Setup goes on: the game does not use that folder." and does not stop |
| each game's launcher | a block `close-wrapper`, the same in both, directly after the line `[ -n "$APP" ] \|\| die …` (`launch-cs2-dxmt11.sh:135`, `launch-relaunched.sh:189`): before `rosetta-preflight`, whose `wine64 --version` is Cities: Skylines II's first Wine process (`:153`), and before `game_running` and the lock in both | `l1w_close_say "$APP"`, its output kept and its standard error dropped (an older `wrappers.sh` would print bash's "command not found"). On 1: `die` with the sentence and "The game is not started from this folder." Else the output, if any, is printed with `printf` (not `note`: no pop-up) |
| `S734M.app`'s `launch` file | after its test that the wrapper is whole (`make-steam-shortcut.sh:176-179`), before either line that starts Wine | `bash "$WRAPPERS_SH" close-say "$WRAPPER"`, standard error dropped. On 1: its alert with the sentence and "Steam is not started from this folder.", exit 1 |
| the two clone makers | after `l1w_mark` (`make-steam-shortcut.sh:128`, `surviving-mars-relaunched/tools/split-wrapper.sh:132`) | Before the clone, `l1w_close_say <source>`: any return but 0 or 2 stops the script (as built). After it, `l1w_close`. A return but 0 is said and the script goes on: the next setup or start closes or stops. (`split-wrapper.sh` runs under `set -eu`, `:23`: there the call is written `l1w_close "$CLONE" \|\| …`, or a return of 2 would end the script) |

- **Who says S1.** Whichever caller closes first: under an update or an install that is the installer
  (`core_wine`), and setup then finds the wrapper closed and says nothing; from a checkout it is setup. In
  Cities: Skylines II's setup the closing comes before the rename (`:467`), so S1 can name a wrapper by its
  old name.
- **S1 is said only when the door was open,** which is a wrapper's first closing or one after something
  reopened it. What a later closing finds inside were behind a closed door: a few entries after a session of Windows
  programs (1.2), some two thousand after a direct open that started a program (KP4b). A sentence about them
  would alarm for nothing.
- **`--mac-only` closes nothing:** both setups leave before the look. `install-core.sh:360` reads an exit 1
  from that run as "Rosetta is missing", so nothing of this plan may sit above it.
- **A stop in setup or in the installer** is an exit 1. Under an update, `common/update-games.sh:139-145`
  already reports an installer that did not finish, counts it, and goes on to the next game. Nothing was
  copied, so the launcher already installed stays, and that one has no `close-wrapper` block: the game still
  starts as before, and the update is offered again. KD3 says so.
- **A launcher's closing runs before its lock, on purpose,** so that it comes before the first Wine process.
  Two starts can then walk one wrapper at once: a closing only clears bits, so that is harmless. The block is
  not to be moved behind the lock.
- **A wrapper the player named** is closed like any other when it is a wrapper. A path that is not (3.2, step
  2) returns 3, which goes on, and the launcher's own tests then stop. So does an empty `$WRAPPER` at a
  setup's look, when no wrapper was found: setup's own report says that. On a volume that keeps no modes a
  wrapper gives `still-open`, which goes on.
- **The two lines of `make-wrapper.sh:215-216` go** (KD4): nothing needs the modes they set, and the closing
  would undo them a moment later.

### 3.4 The words

They are `l1w_close_say`'s, once, in `common/wrappers.sh`. `<wrapper>` is written with `~`.

| | When | Words |
|---|---|---|
| S1 | `closed-folder`, and nothing not the player's | `Closed to the other accounts of this Mac: <wrapper>. Until now they could read what is in it and write to <n> files and folders in it.` When `<n>` is 0, the second sentence ends after "what is in it." |
| S2 | `not-yours`, whatever else was found | `Something in <wrapper> does not belong to your account: <n> in all, the first is <path>. If you put it there yourself, take it out and try again. If you did not, another account of this Mac wrote into this folder while it was open to them, and may have changed other files in it too: to be safe, remove the game and install it again (the guide, "Uninstall"). Removing what another account put there may need an administrator.` Then the caller's own last sentence (3.3) |
| S3 | `still-open` or `unread`, and no S2 | `<wrapper> could not be closed to the other accounts of this Mac: <n> files and folders stay open, the first is <path>.` For `unread`: `…: a part of it could not be read.` |
| S4 | under `--check`: `open-folder` | `Would close <wrapper> to the other accounts of this Mac: they can read what is in it and write to <n> files and folders in it.` |

Nothing is said for `closed <n>` or `open <n>` alone, nor for `not-a-wrapper`.

A path inside a wrapper can hold a Steam account's number (`userdata/<number>`): these lines go to the
player's screen and to nothing else. A path under S2 was written by another account, which is why 3.2 strips
it of control characters and cuts it. Both launchers and `S734M.app` pass an alert's text to `osascript` as an
argument (`on run a`), never as source, so a name cannot run anything **[record: `launch-cs2-dxmt11.sh:62-64`,
`make-steam-shortcut.sh:177`]**. While a Wine or a Steam of the wrapper runs, a first closing can count in S3 any ordinary file (644) written
between its walk and its reading, which tests every bit for group and others: S3 then says the wrapper could
not be closed while its door is 700. S3 goes on, and the next closing, with the door found closed, finds
nothing. A later closing can count the same way an entry a Windows program makes group-writable in that
moment; the next closing closes it.

### 3.5 Security of the closing itself

- It only ever clears bits, and only on entries the player owns. The worst a race or a planted hard link can do
  is clear group and others bits on another file the player owns: through a hard link inside the wrapper to a
  file of the player's outside it **[measured, pass 1: the outside file went from 666 to 644, with the form of that time; it is 600 now under
  both forms, measured by the fold's re-check, and KT1's fixture E holds it]**, or through a
  folder higher in a path exchanged for a link in mid-walk by a process already inside
  **[inferred, not measured]**. It never grants anything.
- It never follows a link (`find -P`, `chmod -h`), so `dosdevices/z:` cannot lead it to `/` (KT2).
- When the door was found open it is closed last (3.2, step 5). What another account does during those
  seconds is still caught: an entry it plants belongs to it and is read in step 6, after the door is shut; a
  link it makes to a file not yet reached opens nothing once the walk has passed that file; and it cannot
  reach a file the walk has already passed.
- It removes nothing. An entry that is not the player's is named and left where it is.
- It does not make a wrapper trusted. `l1w_fails` still decides what is a candidate, as before.
- **The stop can be used against the player** while a wrapper's door is open: another account that plants an
  entry stops the game (KD3 (a)). That is the hole of #29 shown, not a new one; after the first closing only a
  process already inside could do it, and 3.1's third part ends that, but for section 2's window.

### 3.6 What a closed door could break

**[measured for Wine, Spotlight's attributes and the template's program: KP2 to KP4, 2026-12-21; KL1 measures the
real wrappers, and Finder's window was not looked at]** Everything that uses a wrapper runs as the player: Wine,
our launchers, Finder, Launch Services and Spotlight's workers. Rosetta's translator runs as its own user,
`_oahd`, and an Intel program inside a 700 folder, itself of mode 700, ran **[measured, pass 1]**; the probe
wrappers under `~/Library` already run Wine behind a 700 folder. What runs as root (Spotlight's server, Time
Machine) reads a 700 folder as any other. So nothing should change for the player. What does change, and is
wanted: another account's Finder shows the wrapper as a folder it cannot open.

## 4. Steps

### 4.1 Probes, before any code (each on James's word: KD5)

All on the Studio. The scratch wrapper is made in `~/Applications` under the name `l1-kp1-scratch.app`, with no
marker, as probe P3 of `wrapper-names.md` did: it must sit where a player's wrapper sits, since KP5a and KP5b ask what
another account can reach there, and the workspace is under `~/Library`, where none can. No script takes an
unmarked app of that name for a wrapper (`l1w_find`'s steps 2 to 4 want a marker, an old name or a game's
program).

- **KP1. A wrapper as a new player gets it.** `bash common/make-wrapper.sh` at `main`, with Cities: Skylines
  II's engine pin (`cities-skylines-2/scripts/install.sh:36-38`). Nothing is downloaded: both public files are
  on this Mac, with the pins' sizes (53,110,672 and 180,784,324 bytes), in Surviving Mars's workspace
  (`probe-f8/downloads/`), and `L1_DOWNLOADS` names that folder (`make-wrapper.sh:18-19`; the script checks
  each file's sha256 itself). Read: the counts of 1.1, and the list of open entries with their modes, kept as
  text in `<workspace>/wrapper-modes/`. This is what the template's program does when it makes a prefix.
- **KP5a. The exposure, shown once** (James types the lines: they need his password). As the user `nobody`,
  with `sudo -u nobody`: `/usr/bin/touch "<scratch>/Contents/kp5-probe"`;
  `/bin/ls "<scratch>/Contents/SharedSupport/prefix"`; `/bin/ln "<scratch>/Contents/Info.plist" /tmp/kp5-link`.
  Expected: all three succeed, and `kp5-probe` belongs to `nobody`. `nobody` is not in `staff`, so this shows
  what "others" can do; "group" needs a second real account (KL3). If he would rather not type them, the modes
  stand for it and KP5a and KP5b are struck.
- **KP2. Closed by hand,** with the commands of 3.2's step 5 typed as they are written there, the door found
  open (so `+077` and `go-rwx`). Read: the door 700; nothing inside with a bit for group or others but
  `kp5-probe`, the one entry not the player's; `wine64 --version` with the library path of
  `make-wrapper.sh:229` answers; Finder shows the app and `open -R` reveals it; `mdls` reads its attributes.
  If Wine does not answer, the inside is put back to `go-w` only, then the door to 755, to see which did it.
- **KP5b.** As `nobody` again: the `touch` line with another file name, the `ls` line, and
  `/bin/cat /tmp/kp5-link`. Expected: "Permission denied" three times. Then `/tmp/kp5-link` is removed (the
  player owns the file it names).
- **KP3. Wine in the closed wrapper.** `wine64 cmd /c` writing one file and making one folder under `drive_c`.
  No Steam is started. Read: the modes of what was made (expected: 644 and 755, behind the closed door).
- **KP4. The template's program on a closed wrapper.** First `plutil -extract "Program Name and Path"` must read
  `/nothing.exe` (so that a direct open shows the settings window and starts no Wine:
  `wrapper-opened-directly.md`, 1.1). Then `open <scratch>`, and Quit in its window, by a person: James, or the
  session through the screen if he says so. Read: the door's mode, and which entries are open again.
- **Kept after the probes:** the scratch wrapper, with `kp5-probe` in it, until KL0, which needs a wrapper
  holding a file of another user. Then it goes to the Trash (`/usr/bin/trash`), and the text outputs stay.

#### What the probes read (2026-12-21, the Studio, at `094d27d`; James: "Run the probes")

Outputs are in `<workspace>/wrapper-modes/` (Cities: Skylines II's workspace). KP2 ran before KP5a, against the
order above, so before KP5a the as-made modes were put back from `kp1-all-modes.txt`, which holds them entry by
entry.

- **KP1, passed.** Made in 42 s from the two copies on this Mac, nothing downloaded. 8,306 entries, 213 of
  them links; 2,038 writable by group or others (1,847 files and 187 folders of mode 777, 4 files of 666); none
  of another user, no ACL (both read then and not kept in the output files; the wrapper holds no ACL now). The door is 755. Open outside the prefix: `Contents` (777), `Contents/Frameworks`
  (777), `Contents/SharedSupport/Logs` (777) with its one log, and `Info.plist` (666). Inside the prefix: the
  `prefix` folder itself and its `.update-timestamp`, `drive_c` and everything of `windows` (1,948 entries), `users`, both `Program Files`
  and `ProgramData`, `dosdevices`, and the three registry files. `Contents/MacOS`, `Contents/SharedSupport` and
  everything of `wine/` are 755 or 644.
- **KP2, passed.** The open form of 3.2's step 5 took 0.20 s, exit 0. After it: the door 700; 0 entries with a
  bit for group or others (4,810 of mode 600, 3,283 of 700); `wine64 --version` answered `wine-11.0
  (PortingKit)`; `mdls` read the bundle's type and name (Wine's exit code was not kept; its answer was). `chmod -h` left the 213 links' own modes (755 and 777)
  as they were, as 3.2 expects. Not done: `open -R`, which would have put a Finder window in front of James;
  KL1 looks at Finder (its last step).
- **KP3, passed.** `wine64 cmd /c` exit 0, `wineserver -w` exit 0. The file made is 644, the folder 755, the
  file in it 644, as expected. **Not expected:** Wine wrote the three registry files again as 644, so a first
  closing's "no read bit inside" lasts until the first session of Wine. Nothing became writable (0 entries),
  and the door stayed 700. This is what 3.1's second part assumes; the door, not the inside, is what keeps
  other accounts from reading after the first session.
- **KP4, passed.** `Program Name and Path` read `/nothing.exe`. The wrapper was opened with `open` and showed
  Wineskin's settings window; Quit was pressed by the session through the screen. No mode changed, while the
  window was up or after it (the three lists of 8,096 entries, before, while open and after, are equal), and
  no process was left.
- **KP4b, added: a direct open that starts a program,** as a Porting Kit wrapper's does. `Program Name and
  Path` was set to `/windows/system32/hostname.exe` for one run and put back. The template's program ran Wine
  (`system.reg` was written six seconds after the open; read then, not kept in the output files) and had
  ended at the second look, ten seconds after the open. This is one run, of one program, on one engine. After it 2,036 entries were writable
  by group or others again: everything under `drive_c` (777, the three entries KP3 made among them),
  `dosdevices` and `Logs` (777), `Info.plist` and the three registry files (666). **Not reopened:** the door
  (700), `Contents`, `Contents/Frameworks` and the `prefix` folder, so no other account could reach what was
  reopened by its path. It also removed `Logs/LastRunX11.log` and made one symbolic link,
  `drive_c/users/crossover`, which points at `Wineskin` (the wrapper has 214 links since). The `.update-timestamp`
  file, 777 as made, was not reopened. (`kp4b.txt`'s own table of changes lists 17 more lines at mode 700:
  they are an artefact of that probe's comparison, and a sorted comparison of the two lists shows 2,036.)
- **KP4c, added: the ordinary closing after that.** The quick look of 3.2's step 3 stopped at its first find
  in under 0.01 s; the closed-door form of step 5 as it was then written (`+022`, `go-w`) took 0.06 s, exit 0. After it: 0 writable
  entries, the door 700, an empty quick look, and Wine answered. The 2,036 entries keep their read bits (755
  and 644), behind the closed door. **That is the defect the pass after the probes found** (below): this form
  now takes those bits too.
- **KP5a, passed: the exposure is real** (James: "Give me the lines"; then "Done, all three ran"). The as-made
  modes were put back first (8,092 entries; the door 755, 2,037 entries writable by group or others). Read by
  the session afterwards: `Contents/kp5-probe` exists and belongs to `nobody`; `/tmp/kp5-link` is a second name
  of the wrapper's `Info.plist` (the same inode, 2 links). The `ls` line's output was not seen by the session:
  it rests on James's word.
- **The closing between them,** the open form of 3.2's step 5: exit 0, the door 700. The one entry left with a
  bit for group or others is `kp5-probe` (644), which is not the player's and is not touched. `Info.plist` is
  600, and so is `/tmp/kp5-link`, being the same file.
- **KP5b, passed** (James: "All three were denied"). The session did not see the three messages; it read that
  no `kp5-probe-2` was made. The third line is 3.1's third part at work: a link made while the door was open
  does not read the file after the first closing. `/tmp/kp5-link` then went to the Trash, where it stays a
  second name of the scratch wrapper's `Info.plist` until the Trash is emptied.
- **KP3b, added after the pass: a registry file that has a second name.** With the wrapper closed (the three
  registry files 600), the session made a second name for `system.reg` and for `user.reg` in the workspace,
  then had Wine add one key to each (`reg add`, exit 0) and waited for `wineserver`. Each file kept its inode,
  its two links and its mode 600, and the new key was read through the outside name. So Wine writes a
  registry file that has several names in place and keeps its mode, where KP3 saw it replace one that has a
  single name with a new file of mode 644. A link made before the first closing therefore still names the
  live file, at mode 600: closed to its maker, until a direct open sets 666 on it (KP4b). The two names went
  to the Trash.
- **Kept:** `~/Applications/l1-kp1-scratch.app` (1.3 GB, closed, its program back at `/nothing.exe`, with
  `Contents/kp5-probe` in it), until KL0; and the text outputs. To the Trash: the copy of its `Info.plist`
  made before KP4b, and `/tmp/kp5-link`.

**What follows for the design.** One thing in 3 changes, found by the pass after the probes: 3.1's second
part and the closed-door form of 3.2's step 5. KP4b set 666 and 777 on entries that already existed, with the
door closed; the closing that follows such a run finds the door closed, and as first written it cleared write
bits only, which left a file another account had linked to beforehand readable through that link for good
(`Info.plist`, the file KP5a linked, went from 600 to 666 in KP4b and to 644 in KP4c). So an entry found
writable behind a closed door now loses every bit for group and others. Until that closing the link reads
and writes (section 2, "Not a target"). KP4b also confirms 3.1's reason for the door: in the one run
measured, a wrapper opened directly with a program had its inside made writable again and kept its door
closed. For KB8's sentence in the guides: "Opening a wrapper directly does not let another account open it by
its path; the next start of the game through its app closes the inside again."

**What a probe can change.** KP2 or KP3 failing (Wine does not answer) stops the plan for a rework: the
fallbacks are KD10 (b), then KD8 (b). KP4 changes no code: whatever it opens, the next start closes. It decides
one sentence of the guides (KB8), and it says in 1.2 whether a direct open reopens the door.

### 4.2 Build

- **KB1. `l1w_close`, `_l1w_close` and `l1w_close_say`** in `common/wrappers.sh`, with the command-line words
  `close` and `close-say`, the usage line and the header's lines. Tests KT1 to KT5.
- **KB2. `common/make-wrapper.sh`:** `wrappers.sh` read always (`:60-63`), and the message for a missing one
  reworded; `:215-216` removed and the header's `:20-22` reworded; the closing before `:240`. In
  `common/test-make-wrapper.sh`: the template's stub (`:149-192`) is made to open what 1.1 lists, in both its
  branches; `:427` asserts closed modes; `:422`'s name is reworded; mutants 18 and 19 are retired; KT6.
- **KB3. `common/install-core.sh`:** the call in `core_wine`. KT8.
- **KB4. Both `scripts/setup.sh`:** the look and the closing of 3.3. KT7. Every fixture wrapper of every test
  that runs a real setup has a 755 door today, so each such run now says S1. Every test file is run, and
  each whose transcript gains an S1 or S4 line is brought to green;
  `cities-skylines-2/scripts/test-install.golden` (setup transcripts, 5,103 lines) is regenerated. Which
  files those are is found by the run: by their text, the two games' `scripts/test-setup.sh` and
  `scripts/test-install.sh`, `test-move-install.sh`, `common/test-wrappers.sh`, and Surviving Mars's
  `tools/test-install-words.sh` and `tools/test-mod-notes.sh` are the likely ones.
- **KB5. Both launchers:** the block `close-wrapper`. `common/test-launcher-parity.sh` gains rule 13 (the
  blocks are the same byte for byte; each launcher holds its block once, after its `[ -n "$APP" ]` line and
  before its first line, comments apart, that runs `"$WINE"`, `$STEAM_WINE` or `wineserver`), in its header
  and its mutant list (the next free number there is 39). KT9.
- **KB6. `cities-skylines-2/scripts/make-steam-shortcut.sh`:** the line in the generated `launch`, and the
  call after its clone; the same call in `surviving-mars-relaunched/tools/split-wrapper.sh`. KT10 and KT12.
- **KB7. `common/test-game-contract.sh`:** KT11. Its scratch copy for mutants (`:40`) copies the game's
  launcher too.
- **KB8. Words outside the code,** at the release that carries this (a guide's change waits for its release):
  `CHANGELOG.md` under "Unreleased" from the first code commit, its bold sentence being "Other accounts of the
  same Mac can no longer read or change your games' files. Nothing to do: the next update or the next start
  closes them, and says so once."; one row in each guide's Troubleshooting for S2, which says what S2 says;
  one sentence where each guide speaks of opening the wrapper directly, as KP4 and KP4b read it (the sentence
  is at the foot of 4.1's "What the probes read").
- **KB9. The record:** an as-built header here; the root `CLAUDE.md`'s table row and its line on
  `common/wrappers.sh`; one line each in `wrapper-names.md` and `wrapper-opened-directly.md` where they say
  #29 is unchanged; #29 closed with the commit and the release named.

Each step is a commit to `main` with its tests green and its mutants seen red. A builder's trap: an untracked
scratch file in the tree that spells an old wrapper name fails WT12's census in `common/test-wrappers.sh`.

### 4.3 Live steps, after the build

- **KL0. The scratch wrapper,** Studio, as the probes left it: closed, nothing run in it since, holding
  `Contents/kp5-probe` (644, the user `nobody`'s). Three runs of `bash common/wrappers.sh close <scratch>`:
  (1) as it is. Expected: exactly `not-yours 1` and `  Contents/kp5-probe`, exit 1; `close-say` gives S2.
  (2) the real mixed case: the door is set to 755 and one file inside to 666 by hand first. Expected:
  `closed-folder`, `closed 1` with that file, `still-open 1` and `not-yours 1`, both with
  `Contents/kp5-probe` (it has read bits and is not the player's), exit 1; the door 700, the file 600;
  `close-say` gives S2 alone.
  (3) KP4b's shape: one file inside is given a second name in the workspace and set to 666, the door left
  700. Expected: `closed 1` and `not-yours 1`, exit 1; both names 600.
  Then `kp5-probe` is removed (the player owns `Contents`) and the command run again: exit 0 and no line. The
  second name goes to the Trash, and then the wrapper.
  **Passed 2026-12-21** (`<workspace>/wrapper-modes/kl0.txt`): every line, count, exit code and mode of the three
  runs as expected, and exit 0 with no line once the probe's file was gone. A closing of this wrapper (no Steam or
  game in it) took 0.18 s, and one with nothing to do 0.04 s. The second name and the wrapper are in the Trash.
- **KL1. The Studio's three real wrappers.** Before anything, with the games and every Steam closed, each
  door's mode and the list of every entry that has a bit for group or others, with its mode, are saved to
  `<workspace>/wrapper-modes/kl1-before.txt` (section 8). Then
  `bash cities-skylines-2/scripts/setup.sh` and `bash surviving-mars-relaunched/scripts/setup.sh` from the
  checkout. Expected: three S1 lines whose counts are within a few of 1.1's. Read directly after each setup, before
  anything is started: each door 700, 0 entries writable by group or others, 0 not the player's, and every
  entry that has a read bit for group or others was born or written after that setup began (Cities: Skylines
  II's setup runs `repatch.sh` after its closing, `setup.sh:542`, and what that writes is 644). Then: `scripts/boot-verify.sh` PASS for
  Cities: Skylines II; Surviving Mars started from its app and seen at its menu by James; `S734M.app` opens
  Steam's window; 14unch3r lists both games and starts one.
  **Then a launcher's own closing, from the app:** with the game and that wrapper's Steam closed, one door is set to 755 and one file
  inside to 664 by hand, the game is started from its app, and after it the door is 700 and the file 600. (A
  closing from Terminal says nothing about whether macOS lets the game's app change a bundle in
  `~/Applications`.) **Last, Finder:** each wrapper shows in `~/Applications` with its icon, and `open -R <wrapper>` reveals it
  (3.6 left this to KL1). The Studio is put back on `release` afterwards, as after every live step: the doors stay
  closed.
  **Passed 2026-12-22**, with James at the Studio, from `dd4c410` (`<workspace>/wrapper-modes/kl1-*.txt`):

  | Wrapper | Door before | Writable by others before | Entries | Read directly after its setup |
  |---|---|---|---|---|
  | `wrapper-0.app` | 755 | 10,373 | 28,205 | door 700; 0 with any bit for group or others; 0 not the player's |
  | `wrapper-3215050.app` | 755 | 9,827 | 40,221 | the same |
  | `wrapper-949230.app` | 755 | 8,326 | 84,802 | the same |

  The two setups took 12 s and 4 s in all. Boot-verify PASS (`20261222-012150`). James saw Surviving Mars's menu,
  Steam's window from `S734M.app`, the three wrappers with their icons in Finder, and both games in 14unch3r;
  Surviving Mars was started from 14unch3r (its launcher's log, 12:33:56).
  The launcher's own closing: door 755 and `windows/win.ini` 664 set by hand, the game started from its app, 700
  and 600 one second later; its log has the S1 line, "write to 1 files and folders".
  **Differs from the step:** that closing and the first look at the menu were one start, not two; the start from
  14unch3r came after the Studio was back on `release` (`v0.5.0`, both stamps), whose launchers do not close.
  **What a run leaves:** Steam and the games write entries open again (after one run each: 1,474 with a bit for group
  or others in Cities: Skylines II's, 86 in Surviving Mars's, 351 in the Windows Steam's; 11 writable in each). The door stayed
  700 through every run, and the next closing takes them back.
- **KL1b. The other two Macs, read before `release` moves.** On the MacBook and on the family iMac, for each
  wrapper: `/usr/bin/find -P <wrapper> ! -user "$(id -u)" -print -quit`. It changes nothing. Expected: no
  line. A line there is an S2 waiting for that Mac, to be looked at before a release carries the stop.
  **Handed over 2026-12-30** (James: "Give me the line"), as one line that needs no checkout: it finds the
  wrappers in the account's own Applications folder by their marker and runs that `find` on each.
  ```bash
  /bin/bash -c 'n=0; for a in "$HOME"/Applications/*.app; do r="$(/usr/libexec/PlistBuddy -c "Print :L1Role" "$a/Contents/Info.plist" 2>/dev/null)"; case "$r" in game-wrapper|steam-wrapper) n=$((n+1)); f="$(/usr/bin/find -P "$a" ! -user "$(id -u)" -print -quit 2>&1)"; echo "${a##*/}: ${f:-nothing owned by another account}";; esac; done; echo "wrappers read: $n"'
  ```
  Tried on the Studio first: four wrappers read, each "nothing owned by another account", in two seconds; in a
  home with no Applications folder it prints `wrappers read: 0`. On the iMac it is run in each account that
  holds a game. A wrapper that still has an old name is read too, since the marker is what is looked for; one
  with no marker (never set up since `v0.3.0`) is not, and the count shows it.
  **One reading back, 2026-12-30,** pasted by James without the Mac's name: `wrapper-0.app`,
  `wrapper-3215050.app`, `wrapper-684450.app` and `wrapper-949230.app`, each "nothing owned by another
  account", `wrappers read: 4`. A wrapper for 684450 exists only on the Studio and on the MacBook (the game is
  not released), so this is not the iMac's; asked, he said: "Yes, the MacBook". **KL1b is passed for the MacBook.**
  **The family iMac, the same day:** James pasted `wrappers read: 0`. The account it ran in holds no wrapper, so
  no stop waits there. He did not say which account it was, and the other one is not known to have been read; a
  game installed there would be read by the same line. With no wrapper in an account, KL3 has nothing to look
  at there either, and KP5b stands for it (as KL3 says).
- **KL2. The MacBook,** at the release, by the update it is offered. Expected: an S1 line per wrapper in the
  update's output, and James plays.
- **KL3. Two accounts,** on the family iMac at the release, with `launcher-all-accounts.md`'s AP1, only if a
  game's wrapper is installed there: from the second account, Finder cannot open the first account's wrapper.
  Both of its accounts are administrators (`launcher-all-accounts.md:42`), whom section 2 leaves out; the
  expectation holds for one who does not use `sudo`. If no wrapper is there, KP5b stands for it.

## 5. Tests

Scratch homes and fixture wrappers, as `common/test-wrappers.sh` builds them (`mkw`). Every mutant is applied
to the real source, seen red, and restored. The modes below are for KD10 (a), decided on 2026-12-21.

| # | File | What it holds | Mutants |
|---|---|---|---|
| KT1 | `common/test-wrappers.sh` | **Fixture A,** shaped as 1.1's installer-made wrapper: door 755; `Contents`, `Frameworks`, the prefix and `drive_c` 777; one folder 775; `Info.plist` 666; `Logs` 777; files of 777, 666, 775, 664, 700, 444 and 644 three folders deep; names with a space, braces and a leading dash; one name that holds a line break followed by `closed-folder`. After `l1w_close`: the door is 700; no entry has a bit for group or others, and every owner's bits are as before (777 to 700, 666 to 600, 644 to 600, 444 to 400); exit 0; the output is the two lines `closed-folder` and `closed <n>`, n the fixture's count of open entries, and its paths; no other line starts with a fixed word; the test's own working folder is unchanged. A second run prints nothing, exit 0. **Fixture B:** door 700, inside one 664 file, one 777 folder and one 644 file: `closed 2` alone; the modes are 600, 700 and 644. **Fixture E,** KP4b's shape: door 700, inside one 666 file that has a second name outside the wrapper: `closed 1` alone, and both names are 600. **Fixture C:** door 755, nothing inside writable: `closed-folder` alone. **Fixture D:** door 700, the one open entry a file whose name holds a line break followed by `closed-folder`: the output is exactly `closed 1` and one path line that ends `?closed-folder`. The counts the test expects are numbers written in it, not taken from a `find` of its own. The door's `chmod` stands after the walk in the function (read from the source) | (a) the closing walk removed: B's file stays 664 (b) the walk's `go-rwx` made `o-rwx`: B's file is 660 (c) `+022` made `+002` in the walk's test: B's file stays 664 (d) the quick look made to say clean always (e) the door's `chmod` removed (f) the door's test dropped from the quick look: C stays 755 (g) the choice of test removed, `+022` always: A's 644 file stays 644 (l) the walk's bits made `go-w`: B's file is 644 and E's outside name is 644 (the output and the exit code do not change: the modes are what the case asserts) (h) `closed`'s count taken after the closing only: no `closed` line (i) the list taken without `-print0` and `tr`: D gives `closed 2` and two path lines (j) the work taken out of its subshell: the working folder changes (k) the door's `chmod` moved before the walk |
| KT2 | the same | Links are neither followed nor changed: the fixture's `dosdevices/z:` points at a folder outside the wrapper that is 777 and holds a 666 file, another link points at a 666 file outside, and one link's own mode is 777 (`chmod -h`). After the closing every outside mode and the links' own modes are as before, and no link is counted as open. A hard link inside the wrapper to a 666 file of the player's outside it: that file is closed with the rest (3.5; a recorded choice). Every `chmod` line of the function carries `-h` (read from the source) | (a) `-P` made `-L` in the closing walk: the 666 file in the outside folder changes (b) `! -type l` dropped from the closing walk: the 777 link's own mode changes (c) `-h` dropped from one `chmod` |
| KT3 | the same | `_l1w_close <app> <another uid>` on a fixture already closed (door 700, nothing open): one line `not-yours <n>`, n every entry and `.`, with five paths; exit 1. On fixture A: `closed-folder` (the door's `chmod` is not tied to the uid, and the test owns the folder), `still-open <m>`, m the entries inside that have a bit for group or others, links apart, and `not-yours <n>`, n every entry with `.` and the links, exit 1; the door is 700 and no mode inside changed. `l1w_close --check` on fixture A: `open-folder` and `open <n>`, exit 2, and every mode as before (modes are compared, not names) | (a) the `not-yours` return made 0 (b) `--check` ignored: modes change (c) `--check`'s return 2 made 0 (d) `-user <uid>` dropped from the closing walk: A's inside changes under the other uid |
| KT4 | the same | `still-open`: a fixture file with the user-immutable flag (`chflags uchg`), open: the line names it, exit 2, the rest is closed (the test's exit trap runs `chflags -R nouchg`). The same with a locked 644 file behind an open door: `still-open 1`, since a first closing reads every bit for group and others. `unread`: a folder of mode 000 holding a 666 file: the line, exit 2. `not-a-wrapper`, exit 3 and nothing changed, for each of: a folder with no `Contents/SharedSupport/prefix` that holds a 777 file; a folder with no `Contents/Info.plist`; a symbolic link to fixture A, named with and without a trailing slash; a plain file; an empty path. The command line: `bash wrappers.sh close <app>` gives the function's lines and exit. A stub `find` and `chmod` first in `PATH`, and an exported shell function `find`, change nothing | (a) the `still-open` reading removed: exit 0 (b) the wrapper test removed: the folder with no prefix is closed (c) its link test removed (d) a reading walk's failure ignored: the 000 case exits 0 (e) `/usr/bin/find` made `find`: the exported function answers (f) the reading after a first closing made `+022`: the locked 644 file gives exit 0 (g) `pipefail` removed: the 000 case exits 0 |
| KT5 | the same | `l1w_close_say`: S1 with the count, and its form for 0; S2 with n and the first path, a control character in that path shown as `?`; S3 and its `unread` form; S4 under `--check`; S2 alone when the door was also open; nothing for `closed <n>` alone or for `not-a-wrapper`; `<wrapper>` written with `~`; the return is `l1w_close`'s; `bash wrappers.sh close-say` the same | (a) S1 said for `closed <n>` alone (b) the return made 0 always (c) S1 said beside S2 |
| KT6 | `common/test-make-wrapper.sh` | A made wrapper has a 700 door and no entry with a bit for group or others, in both branches of step 7 (the template's stub ends by itself; the script ends it), the stub opening what 1.1 lists. A closing that does not return 0 (the stub leaves a locked file): exit 1, the two sentences, and nothing at the target (the case asserts on the target only, and the test's exit trap runs `chflags -R nouchg` on the scratch home: `make-wrapper.sh`'s own cleanup cannot remove a locked file). The file's umask is 022 | (a) the closing call removed: both branches red (b) its failure ignored: the wrapper is moved into place |
| KT7 | each game's `scripts/test-setup.sh` | An open fixture wrapper: after setup it is closed and S1 is said once with the count; a second setup says no such line. `--check`: S4, and every mode as before (modes compared: the files' snapshots `snap` and `snaph` hold names only). `--mac-only`: nothing closed. The `not-yours` case (below): S2 and setup's sentence, exit 1, nothing copied (Cities: Skylines II: `snap` unchanged, and the stub `wine64` never ran; Surviving Mars: no launcher in the state folder), the same under `--check`. Cities: Skylines II's: the Windows Steam's fixture wrapper is closed too, and a `not-yours` in it is said and setup ends 0 | (a) the closing call removed (b) the stop made a go-on: files are copied (c) `--check` dropped from the look: a `--check` setup changes modes (d) Cities: Skylines II: the look moved below the report's Wine line: the stub ran |
| KT8 | each game's `scripts/test-install.sh` | An installer run over an existing open wrapper: the door is 700 before the first stub Wine process (the stub records the door's mode); S1 once in the whole transcript, setup's part silent. The `not-yours` case: S2 and "The installer stops here.", exit 1, no Wine process. `install.sh --check` over an open wrapper: S4, the exit code as before, every mode as before | (a) the call removed from `core_wine` (b) the stop made a go-on (c) the installer made to stop on any return but 0: the `--check` run fails |
| KT9 | `common/test-wrappers.sh`, `common/test-launcher-parity.sh` | The block `close-wrapper`, cut from each launcher and run in a fresh `/bin/bash` under `set -u` with `wrappers.sh` read and a stub `die`: an open fixture is closed and S1 printed; a closed one gives no line; the `not-yours` case calls `die` with S2 and the launcher's sentence; a `wrappers.sh` with no `l1w_close_say`: no line, no `die`. Rule 13 of the parity file: the blocks are the same, and each stands once, in its place (KB5) | (a) a launcher's block moved below its first Wine line: rule 13 red (b) one launcher's block changed: rule 13 red (c) the block's `die` made a go-on |
| KT10 | `cities-skylines-2/scripts/test-make-steam-shortcut.sh` | The generated `launch`, run with that file's stub `wine64`, which records the door's mode, and a `wrappers.sh` in the scratch runtime folder: an open fixture wrapper is closed before the stub runs; the `not-yours` case: the alert (the stub `osascript`'s record) holds S2, exit 1, the stub `wine64` never ran; an older `wrappers.sh` (usage, exit 2) and a missing one: the stub runs. The clone it makes is closed | (a) the line removed from the generator (b) the exit after the alert removed: the stub runs |
| KT11 | `common/test-game-contract.sh` | For every row of `games.tsv`: the setup's source calls `l1w_close_say` twice, once with `--check`; among the game folder's tracked `*.sh` files, tests apart, exactly one holds the line `# >>> find-wrapper`, and it holds both markers of `close-wrapper` | (a) the call removed from one setup (b) the block removed from one launcher |
| KT12 | `surviving-mars-relaunched/tools/test-split-wrapper.sh` | The clone's door is 700 and nothing in it is writable by group or others. With the closing made to return 2 (a locked file in the donor fixture), the script still finishes | (a) the call removed (b) the call written without its `\|\|`: the script ends early |

**The `not-yours` case in a caller's test (KT7 to KT10).** A caller reaches `l1w_close`, which takes no user,
and 3.2 asks `/usr/bin/id` by its full path so that no stub answers for it. So the case changes the scratch
tree's own copy of `common/wrappers.sh` with one `sed` line of its own, checked to have applied, which makes
`l1w_close` pass another number; and puts it back, since WT15 compares the deployed copy with the
repository's. (The test files' `mutate` helpers change `setup.sh` only.) For Cities: Skylines II's case of the Windows
Steam's wrapper, the `sed` line passes the other number only when `<app>` is that fixture's path, so that
the game's wrapper closes as the player's and setup gets that far. No seam is added to the code that
ships. The real mixed case, some entries the player's and one not, is KL0's.

## 6. Decisions for James

**All decided on 2026-12-21.** James, after the probes: "Use your recommendations". So each row's recommended
option holds: KD1 (a), KD2 (a), KD3 (a), KD4 (a), KD6 (b), KD7 (a), KD8 (a), KD9 (a), KD10 (a) and KD11 (a).
KD5 was decided earlier the same day (its row). On KD9: the comment was shown to him and posted the same day on his word ("Yes"): https://github.com/macgameport/1launcher/issues/29#issuecomment-7930650840.
On KD11 he asked "why kd11?" first and was answered with section 2's reasons and the probes' finding that a
direct open leaves the door closed (KP4b); the move under `~/Library` stays a possible later plan.

| # | Question | Options | Recommended |
|---|---|---|---|
| KD1 | The rule for write bits inside | (a) nothing writable by group or others; (b) nothing writable by others, group left as it is | (a). The group of every open entry is `staff`, the group of ordinary accounts, so (b) closes nothing between two family accounts |
| KD2 | Where the closing runs | (a) when a wrapper is made, in the installer, at every setup, and at every start of a game and of the Windows Steam; (b) without the starts | (a). A start's closing costs a quarter of a second to about a second (1.5), and it is the only thing that closes a wrapper the template's program opened again |
| KD3 | Something in a wrapper that belongs to another account | (a) the installer, setup and the launcher stop, with S2; (b) they say S2's first sentences and go on | (a). No such entry exists in the three real wrappers. When one is met, another account wrote there, and starting Wine from that folder is the thing not to do. The cost: the player cannot play until it is gone, which can mean installing again, or an administrator's hand for a folder another account made; and on a Mac being updated the old launcher stays and still starts the game, with the update offered again until then |
| KD4 | `make-wrapper.sh:215-216`, the two lines that copy the template's modes | (a) removed, with their mutants 18 and 19; (b) kept, and closed over | (a) |
| KD5 | The probes that write: KP1's scratch wrapper in `~/Applications` (no download: the copies on this Mac); KP2 to KP4 on it; the `sudo` lines of KP5a and KP5b, which he types | yes to each, or struck | **Decided 2026-12-21: yes to all. James, "Run the probes" (KP1 to KP4), then "Give me the lines" (KP5a and KP5b, which he typed).** Recommended was: yes to KP1 to KP4. KP5a with KP5b is the one test at the Studio that another account truly cannot read, write or follow a link, so yes if he is at the Studio |
| KD6 | The release's number | (a) the third (a fix); (b) the second | (b). The second number is for a change a player notices: S1 is said in every update's output, another account's Finder can no longer open a wrapper, and S2 can ask a player to act |
| KD7 | Whether KL3 is wanted on the iMac | (a) at the release, with AP1; (b) not at all, KP5b stands for it | (a) if a game is installed there by then |
| KD8 | The door: reading, which #29 does not ask for | (a) in this plan, as 3.1's first part: the wrapper's folder 700; (b) not here: the inside only, and the reading as its own issue | (a). It is one more `chmod` in the same function, it is what keeps Steam's sign-in files from another account's path, and it covers the entries Windows programs keep making group-writable between two starts (1.2) |
| KD9 | What is said on #29, and when | (a) a comment with the measurements of section 1 and this plan's link, now that the plan is checked; (b) nothing until it is built | (a), drafted for him to read first, as every public post is |
| KD10 | What another account arranged while the door was open: a hard link to a file, a process already inside | (a) 3.1's third part: when the door is found open, everything inside loses all its bits for group and others; (b) not closed, and section 2 says so | (a). Without it "closed" is not true for a wrapper that stood open, and a hard link to a sign-in file would go on reading it. Its cost is one changed mode per entry at the first closing, and again for whatever a later closing finds writable; KP2 and KP3 measured that Wine runs so |
| KD11 | Where wrappers live | (a) they stay in `~/Applications`, closed by this plan; (b) a later plan moves them under `~/Library` | (a) now. (b) gives a door nothing can reopen, and is a move on every installed Mac; this plan's closing is needed until then and harmless after |

## 7. Exit criteria

1. KP1 to KP4 are run and written into section 1 and 3.6 in place of each "[inferred, not measured]" they
   settle (**done 2026-12-21**); KP5a and KP5b run or struck on James's word (**run 2026-12-21, passed**).
2. This plan carries a dated `check it` verdict of build-ready, or build-ready-with-fixes with the fixes
   folded, from a pass made after the probes (**the pass of 2026-12-21: build-ready-with-fixes, folded**), and
   that fold's own re-check found nothing that stops the build (**done 2026-12-21**).
3. KB1 to KB7 are built; every test file is green; each mutant of section 5 was applied and seen red (**done
   2026-12-21**).
4. KL0 (**passed 2026-12-21**) and KL1 (**passed 2026-12-22**) on the Studio: each real wrapper's door 700 and 0 entries not the player's; 0 entries
   writable by group or others when read directly after a closing with every Steam closed; boot-verify PASS,
   the other starts seen, a launcher's closing seen from the app, Finder looked at.
5. A wrapper not closed yet is still found by `l1w_find` (WT5 and its mutant 10 unchanged and green).
6. KL1b read on the MacBook and the iMac before `release` moves.
7. Released, with `CHANGELOG.md`'s section and the guides' lines (KB8); KL2 passed; KL3 passed or struck.
8. Everything a probe or a live step made is in the Trash, or named in the record with its reason.
9. No published name, address or exit code changes. `close` and `close-say` are new words of a deployed
   file, read only by the copies setup deploys with it.
10. The record of KB9 is written, and #29 closed with a comment naming the commit and the release.

## 8. Rollback

- **The code** is reverted by a commit before a release, and by a successor release after one. A successor
  that takes the door back must also open it: it sets each wrapper's folder to 755 at setup and at a start,
  since a closed door stays closed otherwise.
- **The modes.** A closing loses nothing but mode bits. KL1 saves each door's mode and the list of entries
  with their modes first; `chmod` from that list puts a wrapper back as it was. If the door or 3.1's second or third
  part breaks something no probe saw, `chmod 755 <wrapper>` and `chmod -R go+rX <wrapper>` open it again, and
  KD10 (b) and KD8 (b) are the fallbacks.
- **A stop that should not have been one** (KD3 (a) met where no one else wrote anything, a file the player's
  own `sudo` left): the player takes out the named entry, as S2 says, and starts again. There is no setting
  that switches the check off.

## Review corrections (check it, 2026-12-21, pass 1)

Four lenses read the plan at `57ca728`; each gave build-ready-with-fixes. What they found, and where it went:

- **A folder that is not a wrapper could be closed** (architecture; blocker). `l1w_find` returns a
  player-named path untested, and the launcher's block runs before anything that would reject it. Folded: 3.2
  step 2, 1.4, 3.3, KT4.
- **Setup's call had no place that fitted** (builder; blocker, and architecture). Both setups copy first and
  rename afterwards, and Cities: Skylines II's runs `wine64 --version` in its report. Folded: the look and the
  closing as two calls with their lines, 3.3; KT7 with its mutants (c) and (d).
- **The installer starts Wine in an existing wrapper before setup** (architecture). Folded: the `core_wine`
  row of 3.3, KB3, KT8.
- **The door does not end what was arranged beforehand** (security): a hard link, a process already inside.
  The draft claimed more. Folded: 3.1's third part, KD10, 1.3, section 2, 3.5, KP5a and KP5b.
- **S2's remedy and cause were wrong** (security, architecture): a folder of another account cannot be put in
  the Trash by an ordinary account; a foreign entry means other files may have been changed; a root-owned
  entry is not "someone else". And on an updating Mac the old launcher still starts the game. Folded: S2's
  words, KD3's cost, 3.3, section 8.
- **Paths printed from another account's names** (security, builder): control characters and forged lines.
  Folded: 3.2 step 7 (`-print0`, measured), 3.4, KT1 and KT5.
- **Things a builder would have had to decide alone** (builder): the subshell, full paths against a stub or a
  function, how `closed <n>` is counted, `-mindepth 1`, the form of path lines, a code of its own for a
  refused path, a failed walk, the sentences' edge forms, where words live. Folded: 3.2 and 3.4
  (`l1w_close_say`), 1.5's cost.
- **Tests that could not show what they claimed** (builder, correctness): the launcher block's position
  (now rule 13 of the parity file), KT2's and KT3's stated outcomes, the stub in `test-make-wrapper.sh`, the
  `mutate` helper that does not exist, the names-only snapshots, the contract's way to a launcher, the golden
  transcript and the test files that run a real setup. Folded: section 5, KB2, KB4, KB5, KB7.
- **Facts** (correctness): about two thirds of the open entries are Steam's, not nearly all; both downloads
  are already on this Mac; 54,658 leaves out links; `:64-77`; the engine pin is three lines; Rosetta's
  translator is not root; a birth time can be set later. Folded: section 1, 3.6, KP1, KD5.
- **Rollout** (architecture): a successor that takes the door back must reopen it; a launcher's closing from
  the app is its own live step; the other two Macs are read before `release` moves; the clone makers; the
  release's number. Folded: section 8, KL1, KL1b, 3.3, KD6.
- **Named and left:** moving wrappers under `~/Library` (KD11); the maintainer's scripts; a file held open.

### The fold's re-check (2026-12-21)

One agent verified the fold: it ran 3.2 as written on fixtures, read every placement of 3.3 against the code
(all fit), and checked the fold both ways. Verdict build-ready-with-fixes, no blocker. Folded from it:

- **A first closing cut short left a wrapper that read as closed** with its read bits still on, and nothing
  read 3.1's third part. Now the door is closed last, and the reading after a first closing is of every bit
  for group and others: 3.2 steps 5 and 6, 3.5, KT1 (k), KT4 (f).
- **Tests:** KT3's output on fixture A; fixture D and KT1 (i); the Steam-wrapper case's seam; the installer's
  `--check` (KT8 (c)); `split-wrapper.sh` under `set -eu` (3.3, KT12, KB6); KT6's locked file.
- **Details:** `pipefail` for the walks' status (KT4 (g)); trailing slashes; standard error dropped in the
  launchers' call; two sentences of 3.3 that overstated; KD2's cost; KB4's list of files, which was a guess.

### The pass after the probes (2026-12-21)

One agent on Fable 5.2, at `1eb7105`: the probe block against its output files, the plan against the two
findings no one predicted, thirty `file:line` references, and the decisions paragraph. Verdict:
**build-ready-with-fixes.** Every number of the probe block held. Its blocker was read again by the session
against the probe outputs before it was accepted.

- **Blocker: 3.1's third part was undone by a direct open, with the door never opening.** KP4b set 666 and 777
  on entries that already existed; the closing after it found the door closed and cleared write bits only, so
  a file linked to beforehand stayed readable through the link. Folded: 3.1's second part and the
  closed-door form of 3.2's step 5 now take every bit for group and others from an entry found writable;
  section 2 names the window between a direct open and the next closing; KT1's fixture B (600, 700, 644), its
  new fixture E and mutant (l), and mutants (b) and (g) reworded; KL0's third run; KD10's cost; the guides'
  sentence. This stays inside KD1 (a) and KD10 (a) as decided, and costs a player nothing; James is told of it
  in the same turn.
- **Live steps that expected what cannot be:** KL0 named a state the scratch wrapper is not in; KL1 and exit
  criterion 4 expected no read bit at a time when Wine, Steam or `repatch.sh` has written files (KP3). Folded:
  KL0's three runs; KL1 read directly after each setup; criterion 4. KL1 gains the look at Finder that 3.6 and
  KP2 left to it.
- **Claims wider than their measurement:** 1.2 (the footprint is the scratch wrapper's, one run each, and the
  real wrappers do not carry it); "every time"; S3 while a Wine runs (3.4).
- **Decided things still worded as open:** section 0, section 2, 3.1, section 5's first paragraph.
- **Details:** `.update-timestamp`; the link KP4b made; numbers read during the probes and not kept in a file;
  `closed <n>`'s count; KB8's pointer.
- **A gap it named, measured the same day (KP3b):** Wine writes a registry file that has a second name in
  place and keeps its mode, so a link made beforehand names the live file at mode 600.

### The re-check of that fold (2026-12-21)

One agent on Fable 5.2, at `d9def04`. It typed 3.2 as a function in a scratch folder and ran KT1's fixtures A
to E, the mutants (b), (g) and (l), and KL0's three runs: every output, count, exit code and mode the plan
states is what the function gives. **Nothing that stops the build.** Folded:

- **Section 2's window said too little:** a process already inside can make links from a reopened folder, and a
  file at 644 at the next closing keeps its read bits. Reworded there, in 3.1 and in 3.5. It offered a wider
  mechanism (the `+077` test whenever a folder is found writable by others); not taken, since the window is
  conceded in section 2 and candidate A is what ends it.
- **The `+022` test's premise was unread:** all 18 `chmod` commands of the template's program were read by the
  session; none sets a mode that group or others can read and not write (1.2).
- **Details:** KT1 (c)'s outcome; which `go-rwx` mutants (b) and (l) change; KT3's two counts; a sixth walk at a
  first closing (1.5); a measured value of 3.5 that the function no longer gives; S3 at a later closing (3.4);
  section 8.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-21 | 1 | architecture with rollout; security with platform facts; correctness; builder simulation with test-plan audit | four agents; both blockers and every placement read again inline; three shell details measured inline | Fable 5.2 | `57ca728` | build-ready-with-fixes, folded |
| 2026-12-21 | 1, the fold's re-check | the fold: 3.2 executed, 3.3's placements, two-sided consistency, the added facts | one agent, fitted | Fable 5.2 | `57ca728` and the working tree | build-ready-with-fixes, folded |
| 2026-12-21 | the pass after the probes | the probe block against its outputs; the plan against the probes' findings; thirty `file:line` references; the decisions | one agent; the blocker read again inline; KP3b run for a gap it named | Fable 5.2 | `1eb7105` (no key path moved since `57ca728`) | build-ready-with-fixes, folded |
| 2026-12-21 | the re-check of that fold | 3.2 typed and run on KT1's fixtures, three mutants, KL0's runs; two-sided consistency; what the change could break | one agent, fitted; the template's 18 `chmod` commands read inline | Fable 5.2 | `d9def04` | nothing that stops the build; corrections folded |

Key paths: `common/wrappers.sh`, `common/make-wrapper.sh`, `common/install-core.sh`, `common/test-wrappers.sh`,
`common/test-make-wrapper.sh`, `common/test-launcher-parity.sh`, `common/test-game-contract.sh`,
`common/update-games.sh`, both games' `scripts/setup.sh`, `scripts/test-setup.sh` and `scripts/test-install.sh`,
`cities-skylines-2/launchers/launch-cs2-dxmt11.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`cities-skylines-2/scripts/make-steam-shortcut.sh` and its test, `surviving-mars-relaunched/tools/split-wrapper.sh`.
