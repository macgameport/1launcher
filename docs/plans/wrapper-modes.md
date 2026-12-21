# A wrapper only its owner can use — closing it to the Mac's other accounts (#29)

**Status: Drafted 2026-12-21; not yet checked.** Run `check it` before anything is built. Tracking: #29 (refs #29).
Commits go to `main` (CLAUDE.md, "Branches: only when required"). Written on Fable 5.2.

Facts are marked **[measured]** (read on the Studio on 2026-12-21, at `0cf000c`, unless a date is given),
**[record]** (a file of this repository, with its line) or **[inferred, not measured]**.

## 0. What is open, in one paragraph

A Wine wrapper lives in `~/Applications`, which every account of a Mac can enter. Inside it, other accounts can
**change** files: in a wrapper the installer made, `Contents` itself, the folder of libraries Wine loads and
the prefix are writable by all, and in every wrapper, Porting Kit's too, `Info.plist` and thousands of Steam's
files are. That is #29. The measurements for this plan found a second thing #29 does not name: other accounts
can **read** everything in a wrapper, among it Steam's own configuration files, where its sign-in is kept. This
plan closes both: the wrapper's folder becomes one only its owner can enter, and nothing inside stays writable
by group or others. It is done when a wrapper is made, at every setup, and at every start. It also says what
happens when a file in a wrapper belongs to someone else. Nothing is built; the probes and every decision of
section 6 are James's.

## 1. What is true now

### 1.1 What other accounts can change, wrapper by wrapper

**[measured]** Entries are counted with `find -P <wrapper> ! -type l -perm +022` (not a symbolic link, writable
by group or others). "Not the player's" is `find -P <wrapper> ! -user <uid>`.

| Wrapper | Made by | Entries | Writable by group or others | Folders among them | Not the player's |
|---|---|---|---|---|---|
| the Windows Steam's (`wrapper-0.app`) | Porting Kit | 28,205 | 10,373 | 4 | 0 |
| Surviving Mars's (`wrapper-3215050.app`) | Porting Kit, cloned | 40,132 | 9,827 | 4 | 0 |
| Cities: Skylines II's (`wrapper-949230.app`) | Porting Kit | 84,802 | 8,326 | 19 | 0 |
| `probe-wr-d3dm30.app` (the third game's workspace) | `common/make-wrapper.sh` | 73,930 | 1,996 | 189 | not counted |
| `probe-wr-dxmt.app` (the same) | `common/make-wrapper.sh` | 70,980 | 3,787 | 191 | not counted |

- **An installer-made wrapper** (`probe-wr-d3dm30.app`, and #29's own reading of 2026-11-18: 2,043 entries): the
  bundle folder is 755; `Contents` is 777; `Contents/Info.plist` is 666; `Contents/Frameworks` is writable;
  `Contents/SharedSupport/Logs` is 777; the prefix, `drive_c` and `dosdevices` are 777. `Contents/MacOS`, the
  `wine` folder and `wine64` are 755. Outside the prefix, five entries are open: `Contents`, `Frameworks`,
  `Info.plist`, `Logs` and the file in it.
- **A Porting Kit wrapper** (the Studio's three): every folder of the spine is 755 and `wine64` is closed, but
  `Info.plist` is 666 and 8,000 to 10,000 files are mode 777, nearly all of them Steam's own
  (`Program Files (x86)/Steam/...`), among them about 1,450 `.dll` and 230 `.exe` files in each.
- No entry of the three real wrappers carries an access-control list (`find -acl`: 0).
- Each wrapper holds 230 to 250 symbolic links. Some leave it: `dosdevices/z:` points at `/`, and others at
  mounted volumes and devices. **Anything that walks a wrapper must not follow a link.**

### 1.2 What sets the modes

- **The template's program sets the mass of them.** `Contents/MacOS/wineskinlauncher` (199,536 bytes, the same
  file in all three real wrappers) holds these commands as text **[measured, `strings`]**: `chmod -R 777 "%@"`,
  `chmod -R 777 "%@/drive_c"`, `chmod 666 "%@/Info.plist"`, `chmod 666 "%@/%@.reg"`, `chmod -R 777 "%@/Logs"`,
  `chmod -h 777 "%@/dosdevices"` and a dozen like them. Which of them a given run executes is
  **[inferred, not measured]**: probes KP1 and KP4 read it. Of the entries of the three real wrappers born in
  July 2026, the month they were made with Porting Kit, 14,235 of 14,965 are writable by group or others.
- **`common/make-wrapper.sh:215-216`** **[record]** sets 666 on the three registry files and `Info.plist` and 777
  on `Logs`, in the branch where it ended the template's program itself. It copies what that program does after
  its wait (`:20-22`).
- **Since our launchers took over, in August 2026, few entries are made open, but some are.** **[measured]** Of
  54,658 entries born since 2026-08-01 in the three real wrappers, 109 are writable by group or others. Four of
  them by others: the three `Info.plist` files, written again by the rename of 2026-11-23 with the mode they
  had (1.4), and one `.bak` copy of a patched game file with its original's mode. The other 105 are writable by
  group only (664 and 775): the cache, storage and logs of Steam's web helper, the Package Cache of a Visual
  C++ installer, and temporary files. Some were born on the day of the measurement. Why Wine gives them group
  write is not measured. (A birth time counts here because a program can set it earlier than the truth, as
  Steam does for the files it unpacks, and not later; so an entry born since August was made since August.)
- **So write bits alone do not stay closed.** Windows programs make a few group-writable entries in every
  session, and every account of a Mac is in the group `staff` (1.3).
- **When the template's program runs.** At `make-wrapper.sh:188` **[record]**, once per wrapper; and when a
  person opens the wrapper itself (`docs/plans/wrapper-opened-directly.md`, 1.1: an installer-made wrapper shows
  Wineskin's settings window, a Porting Kit one starts its Steam). Our launchers never run it
  (`docs/plans/wrapper-names.md`, 1.5).

### 1.3 Who can reach a wrapper, and what they can read

**[measured]** The home folder and `~/Applications` are both `drwxr-xr-x`, owned by the player, group `staff`;
each wrapper's own folder is `drwxr-xr-x` too. Every ordinary account of a Mac is in `staff`
**[inferred, not measured on a second account]**. The Studio has one account; the family iMac has two
(`docs/plans/launcher-all-accounts.md`). So on a Mac with a second account:

- **It can write** wherever 1.1 says "writable". What it could do with that is what #29 already says: change
  files the player's launcher then runs as the player.
- **It can read everything.** In each of the three real wrappers, `Steam/config` is `drwxr-xr-x` and all six
  files in it are readable by others, `config.vdf` and `loginusers.vdf` among them; the prefix's registry
  files are 644. Their contents were not opened for this plan. Steam keeps its saved sign-in inside the prefix
  **[inferred, not measured: where exactly was not read]**.
- **By contrast** `~/Library` and `~/Library/Application Support` are `drwx------`: what a Mac program keeps
  there, no other account can enter. The project's own folders are under them. The wrappers are the one part
  of an install that sits where others can go. Two of the fifteen entries of the Studio's `~/Applications` are
  already `drwx------`.

### 1.4 What of ours reads or relies on these modes

- `l1w_fails` (`common/wrappers.sh:64-76`) judges the bundle folder only, on purpose: a test of `Contents` would
  pass over every installer-made wrapper (`common/test-wrappers.sh:175-176`, WT5, and its mutant 10). **This
  stays.** A wrapper that is not closed yet must still be found, or nothing could ever close it. A bundle
  folder of mode 700 passes its test as one of 755 does.
- `l1w_mark` (`common/wrappers.sh:189-212`) writes `Info.plist` again with the mode it had (`:205`);
  `common/test-wrappers.sh:229` and `common/test-move-wrappers.sh:104` hold that mode at 666 for a 666 file. It
  stays: after a closing the mode it keeps is 644.
- `common/test-make-wrapper.sh:427` asserts 666 and 777 on six paths of a made wrapper, and its mutants 18 and 19
  (`:85-86`) remove the two lines of 1.2. These change (KB2).
- Nothing of ours needs group or others to read or write: every launcher, installer and setup runs as the
  player, and `make-wrapper.sh:64` refuses to run as root.
- **Precedent for the rule.** "A folder of your own that only you can write to" is already asked of the
  project's other folders: `own_folder` (`cities-skylines-2/scripts/move-install.sh:47-52`), `_l1u_own1`
  (`common/updates.sh`), and `close_modes`, which runs `chmod -R go-w` over the runtime folder
  (`move-install.sh:70`, test LT26). The wrappers were the exception. No sibling repository has a rule of this
  kind (a search of `~/github/*/docs` for `chmod go-w` on 2026-12-21 found only this repo's plans and
  unrelated notes).

### 1.5 What a closing costs

**[measured]** One walk of the largest wrapper (84,802 entries) with both tests takes 0.25 s; Surviving Mars's
takes 0.16 s. Both were read with the disk's cache warm; a cold walk is not measured. A start that finds
something to close walks four times, so about a second.

## 2. What is wanted, and what is not

**Wanted.** No other account of the Mac can enter a wrapper of ours, and nothing inside one is writable by
group or others. A new wrapper is made that way; an installed one becomes so at its next setup or its next
start, whichever comes first; and it is put back that way if something opens it again. A file in a wrapper
that belongs to another account is noticed and said.

**Not a target.**
- **Finding out whether a file was read or changed before the closing.** Modes say who can now, not who did. A
  player who wants certainty installs again (each guide's "Uninstall") and signs Steam out of its other
  devices in Steam's own settings.
- **An administrator of the Mac.** One can become any user. This is about ordinary accounts.
- **Wrappers shared between accounts.** Each account installs its own games
  (`docs/plans/launcher-all-accounts.md`, section 2); Wine does not run in a prefix another user owns
  **[inferred, not measured]**.
- **Access-control lists and file flags.** None was found (1.1). `chmod` does not remove an entry of a list; a
  locked file is reported as one that could not be closed (3.2).
- **The small apps the builders make, and the project's folders in `~/Library`.** **[measured]** Nothing in
  `S734M.app`, the game's app or `~/Library/Application Support/1launcher` is writable by group or others, and
  the folders are under `~/Library` (1.3).
- **The probe wrappers in the workspace.** They are under `~/Library`.
- **`~/Applications` itself.** It stays as it is: other programs keep apps there.
- **`wrapper-opened-directly.md`'s candidate A.** It would stop the template's program from running on a
  double-click, and so stop the re-opening at its source. It stays its own plan; this one does not wait for it.
- **A process umask for Wine.** The group-writable entries of 1.2 come under the default umask, so a `umask`
  line in the launchers would not prevent them.

## 3. The design

### 3.1 The rule, in two parts

1. **The door.** The wrapper's own folder (the `.app`) is mode 700. No other account can enter it, so none can
   read or change anything in it by its path, whatever the modes inside are at that moment.
2. **Inside.** Every entry inside, symbolic links excepted, has its group-write and others-write bits cleared.
   Nothing else of a mode changes: an owner's bits, read bits and execute bits stay as they are (777 becomes
   755, 666 becomes 644, 775 becomes 755, 700 stays 700). A symbolic link is never changed and never followed.

**Why both.** The door alone rests on one folder's mode, and leaves a hard link another account made to a
writable file beforehand as writable as it was. The inside alone leaves everything readable, and leaves the
entries Windows programs keep making group-writable (1.2) reachable until the next start. KD8 puts the door to
James, since #29 as written asks only for the inside.

### 3.2 `l1w_close`, in `common/wrappers.sh`

One function does it, so that every caller closes the same way: `l1w_close <app> [--check]`, and the same from
the command line as `bash wrappers.sh close <app> [--check]`.

1. **Where it works.** It runs `cd` into `<app>` and walks `.`; an `<app>` that is not a folder returns 2 with
   one line. `PATH` is set to `/usr/bin:/bin:/usr/sbin:/sbin` inside the function, as `l1u_own` does
   (`common/updates.sh`): the tests below are BSD `find`'s (`-perm +022`), and another `find` earlier in a
   player's `PATH` reads them differently.
2. **The quick look.** `find -P . \( ! -user <uid> -o \( ! -type l -perm +022 \) -o \( -path . -perm +077 \) \) -print -quit`
   (the last test is the door's: the top folder with any bit for group or others). When it prints nothing, the
   wrapper is closed and wholly the player's: return 0, print nothing.
3. **The closing** (skipped under `--check`), in this order:
   - the door: `chmod -h go-rwx .`;
   - folders, one `chmod` each, in the order `find` reaches them, which is parents before children:
     `find -P . -mindepth 1 -type d -user <uid> -perm +022 -exec chmod -h go-w {} \;`;
   - everything else, in batches: `find -P . ! -type l ! -type d -user <uid> -perm +022 -exec chmod -h go-w {} +`.
   `-h` makes `chmod` act on a link itself if an entry was exchanged for one between the test and the change,
   so the walk can never change a mode outside the wrapper
   **[measured: `chmod -h go-w` on a link left its target at 666]**.
4. **The reading the result is taken from.** The door's mode, and two more walks: entries still writable by
   group or others (`! -type l -perm +022`), and entries not the player's (`! -user <uid>`, links included).
   The order of step 3 is hardening; the result rests on this reading only.
5. **What it prints and returns.** Lines on standard output, each starting with a fixed word. A line with a
   count is followed by at most five paths, relative to the wrapper, one per line and indented:
   - `closed-folder`: the door was open and is 700 now;
   - `closed <n>`: entries inside that were writable by group or others and are not now (only above 0);
   - `open-folder` and `open <n>`: under `--check`, what a closing would close;
   - `still-open <n>`: what the closing could not close, the door counted as the entry `.` (a volume that keeps
     no modes, a locked file);
   - `not-yours <n>`: entries owned by another user.
   Returns 1 when any entry is not the player's; else 2 when anything is still open (under `--check`: when
   anything is open); else 0.
6. **For the tests:** the work is in `_l1w_close <app> <uid> [--check]`, and `l1w_close` calls it with
   `$(id -u)`. No environment variable changes whose entries count as the player's. A test calls
   `_l1w_close` with another number to see the `not-yours` branch without being root.

### 3.3 Who calls it

| Caller | When | On `closed-folder` | On `closed` alone | On 2 (`still-open`) | On 1 (`not-yours`) |
|---|---|---|---|---|---|
| `common/make-wrapper.sh` | after its step 8 and the marker, before the wrapper is moved into place | goes on, says nothing | the same | fails as any step does, nothing left | the same |
| each game's `scripts/setup.sh` | after the wrapper is found and renamed, before it copies anything; Cities: Skylines II's also for the Windows Steam's wrapper | sentence S1 | says nothing | sentence S3, goes on | KD3: sentence S2 and exit 1 |
| each game's `--check` setup | with `--check` | (S4 for `open-folder`) | says nothing | (does not happen) | sentence S2, as a line of the report |
| each game's launcher | in a block `close-wrapper`, the same in both, after `die` is defined and the wrapper is known, before the first Wine process | the function's lines into the launcher's log | the same | the same, goes on | KD3: `die` with S2 |
| `S734M.app`'s `launch` file | before it starts Wine, by `bash "$WRAPPERS_SH" close "$WRAPPER"` | goes on | goes on | goes on | KD3: its alert with S2, exit 1 |

- **Setup speaks only when the door was open,** which is a wrapper's first closing. The few entries a later
  closing finds inside (1.2) were behind a closed door, and a sentence about them would alarm for nothing.
- **Any other return goes on.** A launcher that meets an older deployed `wrappers.sh` with no `l1w_close` gets
  127 from the call, and `S734M.app` gets the usage exit 2: both start the game as today. Setup copies the new
  `wrappers.sh` beside the launcher in the same run (`cities-skylines-2/scripts/setup.sh:453`,
  `surviving-mars-relaunched/scripts/setup.sh:245`), so this is a run that stopped half-way.
- **A stop in setup** is its exit 1. Under an update, `common/update-games.sh:139-145` already reports an
  installer that did not finish, counts it, and goes on to the next game.
- **A wrapper the player named** (`$CS2_WRAPPER`, `$SM_WRAPPER`: `l1w_find`'s step 1, "taken as it is") is closed
  like any other. On a volume that keeps no modes it gives `still-open`, which goes on.
- **The two lines of `make-wrapper.sh:215-216` go** (KD4): nothing needs the modes they set, and the closing
  would undo them a moment later.

### 3.4 The words

| | Where | Words |
|---|---|---|
| S1 | setup | `closed to the other accounts of this Mac: <wrapper>. They could read what is in it and change <n> of its files. Now only yours can.` |
| S2 | setup; the launcher's `die`; `S734M.app`'s alert | `<n> files in <wrapper> belong to another account of this Mac, so someone else put them there. Nothing is started from that folder until they are gone. Look at them and move the ones you do not know to the Trash, then try again. The first: <path>` |
| S3 | setup | `<wrapper> could not be closed to the other accounts of this Mac: <n> entries stay open (the first: <path>). Going on.` |
| S4 | a `--check` setup | `would close <wrapper> to the other accounts of this Mac: they can read what is in it and change <n> of its files.` |

`<wrapper>` is written with `~`. A path inside a wrapper can hold a Steam account's number
(`userdata/<number>`): these lines go to the player's screen and the launcher's own log, which is outside the
repository, and to nothing else.

### 3.5 Security of the closing itself

- It only ever clears bits, and only on entries the player owns, so the worst a race can do is clear bits of
  a link (`-h`), never of something outside.
- It never follows a link (`find -P`, `chmod -h`), so `dosdevices/z:` cannot lead it to `/` (KT2).
- The door is closed first, so that from that moment nothing new can be planted while the walk runs.
- It removes nothing. An entry that is not the player's is named and left where it is: what to do with it is
  the player's choice (KD3).
- It does not make a wrapper trusted. `l1w_fails` still decides what is a candidate, as before.

### 3.6 What a closed door could break

**[inferred, not measured: KP2b and KL1 measure each]** Everything that uses a wrapper runs as the player: Wine,
our launchers, Finder, Launch Services and Spotlight's workers. What runs as root (Rosetta's translator,
Spotlight's server, Time Machine) reads a 700 folder as it reads any other. So nothing should change for the
player. What does change, and is wanted: another account's Finder shows the wrapper as a folder it cannot open.

## 4. Steps

### 4.1 Probes, before any code (each on James's word: KD5)

All on the Studio. The scratch wrapper is made in `~/Applications` under the name `l1-kp1-scratch.app`, with no
marker, as probe P3 of `wrapper-names.md` did: it must sit where a player's wrapper sits, since KP5 asks what
another account can reach there, and the workspace is under `~/Library`, where none can. No script takes an
unmarked app of that name for a wrapper (`l1w_find`'s steps 2 to 4 want a marker, an old name or a game's
program).

- **KP1. A wrapper as a new player gets it.** `bash common/make-wrapper.sh` at `main`, with Cities: Skylines
  II's engine pin (`cities-skylines-2/scripts/install.sh:36-37`). The two public files are downloaded (53 MB
  and 181 MB; no copy is left in the workspace). Read: the counts of 1.1, and the list of open entries with
  their modes, kept as text in `<workspace>/wrapper-modes/`. This is what the template's program does when it
  makes a prefix.
- **KP5a. The exposure, shown once** (James types it: it needs his password).
  `sudo -u nobody /usr/bin/touch "<scratch>/Contents/kp5-probe"`, and
  `sudo -u nobody /bin/ls "<scratch>/Contents/SharedSupport/prefix"`. Expected: both succeed, and the file
  belongs to `nobody`. If he would rather not, the modes stand for it and KP5a to KP5c are struck.
- **KP2a. The inside closed by hand,** with the last two commands of 3.2's step 3 typed as they are written
  there. Read: nothing writable by group or others; `kp5-probe` the one entry not the player's.
- **KP5b.** The `touch` line with another file name. Expected: "Permission denied". The `ls` still succeeds.
- **KP2b. The door closed by hand:** `chmod go-rwx <scratch>`. Read: `wine64 --version` with the library path
  of `make-wrapper.sh:229` answers (this is Rosetta reading a 700 folder); Finder shows the app and `open -R`
  reveals it; `mdls` reads its attributes.
- **KP5c.** The `ls` line. Expected: "Permission denied".
- **KP3. Wine in the closed wrapper.** `wine64 cmd /c` writing one file and making one folder under `drive_c`.
  No Steam is started. Read: the modes of what was made (expected: closed).
- **KP4. The template's program on a closed wrapper.** First `plutil -extract "Program Name and Path"` must read
  `/nothing.exe` (so that a direct open shows the settings window and starts no Wine:
  `wrapper-opened-directly.md`, 1.1). Then `open <scratch>`, and Quit in its window, by a person: James, or the
  session through the screen if he says so. Read: the door's mode, and which entries are open again.
- **Kept after the probes:** the scratch wrapper, with `kp5-probe` in it, until KL0, which needs a wrapper
  holding a file of another user. Then it goes to the Trash (`/usr/bin/trash`), and the text outputs stay.

**What a probe can change.** KP2b or KP3 failing (Wine does not answer behind a closed door) stops the plan for
a rework, and the fallback is the inside alone (KD8 (b)). KP4 changes no code: whatever it opens, the next
start closes. It decides one sentence of the guides (KB7), and if the door survives a direct open it says so in
1.2.

### 4.2 Build

- **KB1. `l1w_close` and `_l1w_close`** in `common/wrappers.sh`, with the command-line word `close` and the
  usage line. Tests KT1 to KT4.
- **KB2. `common/make-wrapper.sh`:** `wrappers.sh` read always, not only with `--mark` (`:60-63`); `:215-216`
  removed and the header's `:20-22` reworded; the closing before `:240`. In `common/test-make-wrapper.sh`:
  `:427` asserts closed modes, mutants 18 and 19 are retired, and KT5 is added.
- **KB3. Both `scripts/setup.sh`:** the call and the sentences of 3.3. KT6.
- **KB4. Both launchers:** the block `close-wrapper`, added to the blocks `common/test-launcher-parity.sh`
  compares. KT7.
- **KB5. `cities-skylines-2/scripts/make-steam-shortcut.sh`:** the line in the generated `launch`. KT8.
- **KB6. `common/test-game-contract.sh`:** for every row of `common/games.tsv`, the game's setup calls
  `l1w_close` and its launcher holds the block. KT9.
- **KB7. Words outside the code,** at the release that carries this (a guide's change waits for its release):
  `CHANGELOG.md` under "Unreleased" from the first code commit, its bold sentence being "Other accounts of the
  same Mac can no longer read or change your games' files; nothing to do, the next update or the next start
  closes them."; one row in each guide's Troubleshooting for S2; one sentence where each guide speaks of
  opening the wrapper directly, as KP4 read it.
- **KB8. The record:** an as-built header here; the root `CLAUDE.md`'s table row and its line on
  `common/wrappers.sh`; one line each in `wrapper-names.md` and `wrapper-opened-directly.md` where they say
  #29 is unchanged; #29 closed with the commit and the release named.

Each step is a commit to `main` with its tests green and its mutants seen red.

### 4.3 Live steps, after the build

- **KL0. The scratch wrapper,** Studio. `bash common/wrappers.sh close <scratch>` on the wrapper as KP4 left
  it. Expected: `closed` lines for what KP4 opened again, `not-yours 1` with `Contents/kp5-probe`, exit 1. Then
  the file is removed (the player owns `Contents`), the command run again: exit 0 and no line. Then the wrapper
  goes to the Trash.
- **KL1. The Studio's three real wrappers.** Before anything, with the games and every Steam closed, each
  door's mode and the list of open entries with their modes are saved to
  `<workspace>/wrapper-modes/kl1-before.txt` (section 8). Then
  `bash cities-skylines-2/scripts/setup.sh` and `bash surviving-mars-relaunched/scripts/setup.sh` from the
  checkout. Expected: three S1 lines whose counts are 1.1's, and after them each door 700, 0 entries open and
  0 not the player's. Then: `scripts/boot-verify.sh` PASS for Cities: Skylines II; Surviving Mars started from
  its app and seen at its menu by James; `S734M.app` opens Steam's window; 14unch3r lists both games and
  starts one. The Studio is put back on `release` afterwards, as after every live step: the doors stay closed.
- **KL2. The MacBook,** at the release, by the update it is offered. Expected: an S1 line per wrapper in the
  update's output, and James plays.
- **KL3. Two accounts,** on the family iMac at the release, with `launcher-all-accounts.md`'s AP1, only if a
  game's wrapper is installed there: from the second account, Finder cannot open the first account's wrapper.
  If no wrapper is there, KP5c stands for it.

## 5. Tests

Scratch homes and fixture wrappers, as `common/test-wrappers.sh` builds them. Every mutant is applied to the
real source, seen red, and restored.

| # | File | What it holds | Mutants |
|---|---|---|---|
| KT1 | `common/test-wrappers.sh` | A fixture shaped as 1.1's installer-made wrapper (the bundle folder 755; `Contents`, `Frameworks`, the prefix and `drive_c` 777; `Info.plist` 666; `Logs` 777; files of 777, 666, 775, 664, 700, 444 and 644 three folders deep): after `l1w_close` the bundle folder is 700, `find ! -type l -perm +022` prints nothing, and each mode is the one 3.1 names; exit 0; the lines are `closed-folder` and `closed <n>` with the fixture's count. A second run prints nothing and exits 0. A fixture whose inside is closed and whose door is 755: `closed-folder` alone. One whose door is 700 and which holds one 664 file: `closed 1` alone | (a) the walk of files removed: the deep 666 file stays (b) `go-w` made `o-w`: the 775 folder stays (c) `go-w` made `755`: the 700 file changes (d) the quick look made to return 0 always: nothing is closed (e) the door's `chmod` removed (f) the door's test dropped from the quick look: the 755 door over a closed inside stays |
| KT2 | the same | Links are neither followed nor changed: the fixture's `dosdevices/z:` points at a folder outside the wrapper that is 777 and holds a 666 file, and another link points at a 666 file outside; after the closing all three outside modes are as before | (a) `-P` made `-L` in the closing's walks: the outside folder is closed |
| KT3 | the same | `_l1w_close <app> <another uid>`: one line `not-yours <n>` with the fixture's entry count and five paths, exit 1. `l1w_close --check` on the open fixture: `open-folder` and `open <n>`, exit 2, no mode changed | (a) the `not-yours` return made 0 (b) `--check` ignored: modes change |
| KT4 | the same | `still-open`: a fixture file with the user-immutable flag (`chflags uchg`), open: the line names it, exit 2, the rest is closed; the flag is cleared at the test's end. The command line: `bash wrappers.sh close <app>` gives the function's lines and exit; a path that is no folder exits 2 | (a) the `still-open` reading removed: exit 0 |
| KT5 | `common/test-make-wrapper.sh` | A made wrapper has a 700 bundle folder and no entry writable by group or others, in both branches of step 7 (the template's stub ends by itself; the script ends it). The stub loosens modes as the real program does (`:151-190`) | (a) the closing call removed: both branches red |
| KT6 | each game's `scripts/test-setup.sh` | An open fixture wrapper: after setup it is closed and S1 is said once with the count; a second setup says no such line. `--check`: S4, and nothing changed. The `not-yours` case (below): S2, exit 1, and nothing copied (the snapshot the file's other stop tests use). Cities: Skylines II's: the Windows Steam's fixture wrapper is closed too | (a) the call removed (b) the stop made a go-on: files are copied |
| KT7 | `common/test-wrappers.sh` | The block `close-wrapper`, cut from each launcher and run in a fresh `/bin/bash` under `set -u` with a stub `wine64` that records the modes of the bundle folder and of `Contents` when it starts: an open fixture is closed before the stub runs; a closed one gives no line; a `wrappers.sh` with no `l1w_close` beside it: the stub still runs. `common/test-launcher-parity.sh`: the block is the same in both launchers | (a) the block moved after the first Wine call: the stub records 755 and 777 (b) one launcher's block changed: the parity test is red |
| KT8 | `cities-skylines-2/scripts/test-make-steam-shortcut.sh` | The generated `launch`, run with the stub `wine64` of that file: an open fixture wrapper is closed before the stub runs | (a) the line removed from the generator |
| KT9 | `common/test-game-contract.sh` | For every row of `games.tsv`: the setup's source calls `l1w_close`, and the launcher's source holds both markers of the block | (a) the call removed from one setup |

**Setup's `not-yours` case (KT6).** Setup calls `l1w_close`, which takes no user, and 3.2 fixes `PATH` so that
a stub `id` cannot answer for it. So the case changes the scratch checkout's own copy of `wrappers.sh`, with
the test file's `mutate`, to make `l1w_close` pass another number, and puts it back. No seam is added to the
code that ships. The real mixed case, some entries the player's and one not, is KL0's.

## 6. Decisions for James

| # | Question | Options | Recommended |
|---|---|---|---|
| KD1 | The rule for the inside | (a) nothing writable by group or others; (b) nothing writable by others, group left as it is | (a). Every account of a Mac is in the group `staff`, so (b) closes nothing between two family accounts |
| KD2 | Where the closing runs | (a) when a wrapper is made, at every setup, and at every start of a game and of the Windows Steam; (b) without the starts | (a). A start's look costs a quarter of a second (1.5), and it is the only thing that closes a wrapper the template's program opened again |
| KD3 | A file in a wrapper that belongs to another account | (a) setup stops and the launcher does not start the game, with S2; (b) both say S2's first sentence and go on | (a). No such entry exists in the three real wrappers, so it should never be met by accident; when it is met, starting Wine from that folder is the thing not to do. The cost is a player who cannot play until the file is moved |
| KD4 | `make-wrapper.sh:215-216`, the two lines that copy the template's modes | (a) removed, with their mutants 18 and 19; (b) kept, and closed over | (a) |
| KD5 | The probes that write: KP1's download of 234 MB and a scratch wrapper in `~/Applications`; KP2 to KP4 on it; KP5's `sudo` lines, which he types | yes to each, or struck | Yes to KP1 to KP4. KP5 is the only test in this plan that another account truly cannot read or write, so yes if he is at the Studio |
| KD6 | The release | (a) the third number (a fix); (b) the second | (a): a player has nothing to do and nothing to notice, unless S2 is met |
| KD7 | Whether KL3 is wanted on the iMac | (a) at the release, with AP1; (b) not at all, KP5 stands for it | (a) if a game is installed there by then |
| KD8 | The door: reading, which #29 does not ask for | (a) in this plan, as 3.1's first part: the wrapper's folder 700; (b) not here: the inside only, and the reading as its own issue | (a). It is one more `chmod` in the same function, it is what keeps Steam's sign-in files from another account, and it is what covers the entries Windows programs keep making group-writable between two starts (1.2) |
| KD9 | The title of #29 | (a) a comment on #29 with the measurements of section 1 and this plan's link, once the plan is checked; (b) nothing until it is built | (a), drafted for him to read first, as every public post is |

## 7. Exit criteria

1. KP1 to KP4 are run and written into section 1 in place of each "[inferred, not measured]" they settle; KP5
   run or struck on James's word.
2. This plan carries a dated `check it` verdict of build-ready, or build-ready-with-fixes with the fixes
   folded, from a pass made after the probes.
3. KB1 to KB6 are built; every test file is green; each mutant of section 5 was applied and seen red.
4. KL0 and KL1 passed on the Studio: each real wrapper's door 700, 0 entries open and 0 not the player's,
   boot-verify PASS, the other starts seen.
5. A wrapper not closed yet is still found by `l1w_find` (WT5 and its mutant 10 unchanged and green).
6. Released, with `CHANGELOG.md`'s section and the guides' lines (KB7); KL2 passed; KL3 passed or struck.
7. Everything a probe or a live step made is in the Trash, or named in the record with its reason.
8. No published name, address or exit code changes. `bash wrappers.sh close` is a new word of a deployed
   file, read only by the copies setup deploys with it.
9. #29 closed with a comment naming the commit and the release.

## 8. Rollback

- **The code** is reverted by a commit before a release, and by a successor release after one.
- **The modes.** A closing loses nothing but mode bits. KL1 saves each door's mode and the list of open
  entries with their modes first; `chmod` from that list puts a wrapper back as it was. If the door breaks
  something no probe saw, `chmod 755 <wrapper>` opens it again, and KD8 (b) is the fallback.
- **A stop that should not have been one** (KD3 (a) met where no one else wrote anything): the player moves the
  named files to the Trash, as S2 says, and starts again. There is no setting that switches the check off.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| | | | | | | not yet checked |

Key paths: `common/wrappers.sh`, `common/make-wrapper.sh`, `common/test-wrappers.sh`,
`common/test-make-wrapper.sh`, `common/test-launcher-parity.sh`, `common/test-game-contract.sh`,
`common/update-games.sh`, both games' `scripts/setup.sh` and `scripts/test-setup.sh`,
`cities-skylines-2/launchers/launch-cs2-dxmt11.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`cities-skylines-2/scripts/make-steam-shortcut.sh` and its test.
