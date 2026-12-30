# One 14unch3r, the signed one, in the Mac's Applications folder

**Status: drafted 2026-12-29; check-it'd 2026-12-29 — needs-rework (pass 1), reworked the same day; re-checked the
same day (pass 2, fitted): build-ready-with-fixes, folded (both passes are in "Review corrections" at the foot). Its
decisions QD1 to QD9 are all decided as recommended (James, 2026-12-29, to the nine put to him: "Take all nine").
**QP1a ran on the Studio the same day and passed** ("Run QP1a"; its record is in section 6, and one finding is
folded: a run killed with `kill -9` leaves an image attached). **QP1b ran on the MacBook on 2026-12-30** ("Give me
the lines"): the placing in `/Applications` worked and macOS asked nothing; its findings were folded the same day ("fold
them in"; sections 3.5, 5 and 10, not re-read by a reviewer), and of its three open readings one is answered and
two ride QL1 (section 6). No code is written from it yet: its release follows
Surviving the Aftermath's (QD7), and the plan is checked again before the build if `main` moved under it.** James asked for it on 2026-12-29, after the MacBook showed a dead Desktop shortcut and no
14unch3r in the Applications folder Finder's sidebar opens ("we have to relocate the main app rther than leave it in
the user apps folder"; then, to the three choices recorded in `signed-app.md`, 3.6: "Write that plan", which is
choice 1 there; then "Check it now"). Tracking issue: none yet; one is opened on his word.

Facts are marked **[record]** (a file of this repository, read on 2026-12-29 at `dcc4da5`), **[measured]** (a run,
with its date; "by the check" means one of the review's lenses ran it in a scratch folder that day),
**[documented]** (Apple's or another named source) or **[not established]**.

## 1. What it is

Today a Mac gets 14unch3r in one of two ways. The download from the release page is signed and notarized and is
dragged into `/Applications`. Every other way (a game's pasted line, `install.sh launcher`, an update on a Mac with
no signed copy) compiles a copy on the Mac and puts it in `~/Applications`, the Applications folder inside the
player's home folder, which Finder's sidebar does not open. So a player has two kinds of 14unch3r in two places,
and which one they have depends on how they came in.

After this plan a setup from a release brings the signed one. **Where no signed copy is on the Mac, a setup from a
release fetches that release's `14unch3r.dmg`, tests it, and puts the app in `/Applications`; it compiles nothing.**
A copy already there is used as it is, as today. The compiled copies of people who have one are retired by the
signed copy's own question, which is built. Three cases keep the compile, each for its reason: a checkout or a ref
that is no release (no image exists for such a commit, QD6); a fetch that failed (QD2); and an account that may not
write to `/Applications` and already has a compiled copy in its own (QD8).

**What it does not change:** the games' own apps and their Wine wrappers stay in `~/Applications` (QD4); the
download and the drag stay as the guides give them; the signed copy's own update (`signed-app.md`, 3.5) is
untouched; the release gate is untouched (3.1); no published name or address changes (section 7).

**What it also mends, and what it does not.** On Macs whose account is an administrator's, the Desktop shortcut
then names the same path, `/Applications/14unch3r.app`, so a Desktop kept in iCloud Drive carries a shortcut that
works on each of them once each is updated (`signed-app.md`, 3.6, "Seen on 2026-12-29"). Between the first Mac's
update and the second's, the shortcut is dead on the second (section 13 and the release note, 3.6). On a standard
account's Mac the copy is in `~/Applications` and the shortcut there names that. And `install.sh launcher` from a
release needs neither Apple's Command Line Tools nor a compile, unless the fetch fails.

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| The builder compiles into `~/Applications` by default (`DEST`). For that place, when `l1s_find` finds a signed copy, it prints where and exits 4, "nothing was built". It reads `signed-app.sh` only when that file is in the tree (`[ -f ]`), and `updates.sh` only under `--release` | `common/make-launcher-app.sh:37`, `:63`, `:90-97` | The one point every caller passes through: the three setups, `install-launcher.sh:175`, and `sign-launcher.sh` with `--release --dest` [the check's architecture lens]. A fetch placed here reaches all of them with exit 4, which each already handles |
| The builder replaces only its own app: `own_app` is true for an absent target or a real folder with no `Contents/SharedSupport` that carries the identifier `local.1launcher.window`. Its header: "A bundle is never moved onto a bundle: mv then puts it inside (X.app/X.app) and exits 0" | `common/make-launcher-app.sh:28-32`, `:81-88` | The rule for placing (3.1) and for QD8 |
| `l1s_find` looks at `${L1_APPLICATIONS:-/Applications}/14unch3r.app`, then at `~/Applications/14unch3r.app`, and tests the bundle against the team's requirement | `common/signed-app.sh:74-81` | A signed copy put in either place by a script is found from then on, by every account's scripts for the first place |
| Each game's setup runs the builder and reads its exit: 0 "built" and the launcher's stamp; 4 "the signed copy at … is used", no stamp, and `l1u_signed_ready` removes an old `launcher` stamp; anything else "not built" and `launcher_stays`. Surviving Mars's and Surviving the Aftermath's capture the builder's output and print it only for "not built"; Cities: Skylines II's lets it through | `cities-skylines-2/scripts/setup.sh:587-603`, `surviving-mars-relaunched/scripts/setup.sh:293-300`, `surviving-the-aftermath/scripts/setup.sh:277-284` | Exit 4 is unchanged. What is new is one line when the copy came with this run (3.3) |
| The launcher's installer: refusals, then `l1s_find` and `use_signed` (says where, opens it unless under an update, exit 0; it removes no stamp: "Its window makes the record ready itself"); else Apple's tools are judged and asked for, the record's folders are made and the lock `installing` taken, the tools waited for, the compiler checked, the builder run, the stamp written, the lock let go, and `~/Applications/14unch3r.app` opened | `common/install-launcher.sh:103-111`, `:124-130`, `:132-145`, `:173-194` | On a release the fetch comes before Apple's tools are asked for (3.4) |
| The update's driver runs the games first, then `the_launcher`: with a signed copy, `the_signed` (removes an old stamp, says when the copy is behind); with a compiled copy whose stamp is older, the launcher's installer, and "14unch3r: updated." for its exit 0. It skips whatever was set up from another line than the fetched ref | `common/update-games.sh:128-129`, `:172-213` | A Mac with a compiled 14unch3r and no game reaches the signed copy through the installer, where no stamp is removed today (3.4) |
| A game's installer holds the lock `installing` from `install_lock` until its `on_exit`, which lets it go and prints the closing line; the game's setup runs inside it, called by the game's own `scripts/install.sh` on the line before `core_after_setup`. `install-core.sh` opens nothing and reads only `paths.sh` and `updates.sh` | `common/install-core.sh:41`, `:87-104`, `:307`; `cities-skylines-2/scripts/install.sh:122`, `surviving-mars-relaunched/scripts/install.sh:239`, `surviving-the-aftermath/scripts/install.sh:149` | Where an `open` after a pasted line belongs (3.4) |
| The release gate's sixth question fetches a tag's image with `curl` (HTTPS only, at most five redirects, 50 MB), tests the image's signature, attaches it read-only, tests that the app in it is signed for the team of the commit under test and notarized, and that its version and commit are the tag's. Its address and protocol are plain assignments, its suite rewrites them in a scratch copy behind a guard, and it clears `L1_APPLICATIONS` and `L1_CODESIGN` | `common/check-release-move.sh:42-43`, `:104-129`; `common/test-check-release-move.sh:89-91`, `:96`, `:130` | The fetch and the tests of this plan exist as shell and are run at every release. **They are written a second time in `signed-get.sh`, and the gate is not changed** (3.1) |
| The root `install.sh` exports `L1_FETCHED_REF` after a fetch, and `L1_FETCHED_COMMIT` when the commit was read; it unsets the commit when it was not. From a checkout nothing is fetched and neither is set | `install.sh:112-127`, `:163-187` | How a script knows it runs from a release (3.2) |
| `/Applications` is `drwxrwxr-x root admin`, no sticky bit: every administrator's account writes there with no password, no other account does | [measured 2026-12-29 by the check, the Studio, macOS 27.3.1; `launcher-all-accounts.md`, 1.3, measured 2026-12-01 and 2026-12-19] | QD1, and section 5 |
| A signed copy counts as installed in `/Applications` or in the home's Applications, by its real path; the window does not read `L1_APPLICATIONS` | `place(of:)`, `common/launcher-window.swift:417`; `copyNotice()`, `:445-452` | A signed copy in `~/Applications` installs and updates like one in `/Applications`; one in a scratch folder does not, which limits what a scratch probe can read (QP1) |
| It can update itself in place only when the running account owns the bundle and can write to its folder | `canReplace()`, `:504` | A copy a script puts there is owned by the account that ran the script, as after a drag [measured 2026-12-29 by the check's build simulation: owner the account, mode 755, no extended attribute] |
| An installed signed copy that finds a compiled `~/Applications/14unch3r.app` asks once per start of the app (not when a running window is brought forward) whether it may go to the Trash, unless the player kept it under this version, another notice is up, or a sheet or a start is in the way; on a yes it moves it and, when the Desktop shortcut opened that copy, writes the shortcut over to open itself. "Keep It" is the default button | `askAboutOldCopy`, `:2712-2720`, called only from `applicationDidFinishLaunching`, `:2707`; `oldCopy`, `:517`; `retire`, `:543`; the words, `:1481-1483`; SP4 passed in parts and SL3 passed with the yes and the no (`signed-app.md`, as-built header) | The retirement of compiled copies is built and tested. This plan has to bring the player to the signed copy's first open, and its words name one folder where there are now two (QD9) |
| The window quits itself when it hands an install or an update to Terminal | `install`, `:2872-2884`; the update's hand-over, `:3110-3120` | After a hand-over from the window no 14unch3r is running. After a line pasted by hand one may be; what `open` then does is not measured (QP1) |
| A file `curl` fetched carries no quarantine mark | `signed-app.md`, 3.5 [measured there] | No "downloaded from the Internet" question at the first open (section 5) |
| The guides: Surviving Mars's table gives the window's place as `~/Applications/14unch3r.app` and its uninstall removes that path with `rm -rf`; Cities: Skylines II's uninstall has it in one combined `rm -rf`; Surviving the Aftermath's has its own `rm -rf` line; each has a sentence for a copy in `/Applications`. `cities-skylines-2/CLAUDE.md` has the row "Window of every game". The root `README.md` names no path | `surviving-mars-relaunched/INSTALL.md:167`, `:276`; `cities-skylines-2/INSTALL.md:630`; `surviving-the-aftermath/README.md:154`; `cities-skylines-2/CLAUDE.md:27` | They change with the release (3.6) |

## 3. Design

### 3.1 One new file: the fetch, the tests and the placing

`common/signed-get.sh`, read with `.` after `common/updates.sh` and `common/signed-app.sh`. It sets no trap in the
shell that reads it and reads nothing from the environment but what those two files read.

**`l1s_from_release <tree>`** prints `<tag>TAB<commit>` and returns 0 when all of this holds, and returns 1
otherwise: `L1_FETCHED_REF` is `release` or has the form of a version (`_L1U_VER`); `L1_FETCHED_COMMIT` is 40 hex
digits (`_L1U_COMMIT`); the tree's own version (`l1u_version_of <tree>/CHANGELOG.md`) has the form of a version;
and, when the ref is a tag, the two are the same. The tag it prints is the tree's version. It is the one test of
"from a release"; the builder and the launcher's installer both call it and neither has a test of its own.

**`l1s_compiled`** returns 0 when `~/Applications/14unch3r.app` is a copy built on this Mac: a real folder and no
link, with the identifier `local.1launcher.window` and no `Contents/SharedSupport`, **that fails `l1s_check`**. The
last part is what the two tests of today lack: `own_app` (the builder) and `launcher_app` (the driver,
`update-games.sh:165-171`) are both true for a signed copy that lies in the home's folder. It is the one test
behind the rule for opening (3.4) and behind QD8.

**`l1s_get <tag> <commit> <folder>`** runs its whole body in a subshell with its own EXIT, INT, TERM and HUP traps,
so that the caller's traps stand [measured 2026-12-29 by the check, bash 3.2.57: the path or the sentence comes out
clean through `$(…)`, the subshell's EXIT trap runs on every way out, the caller's stands]. It prints the app's
path and returns 0; or prints one sentence and returns 1; or prints one sentence and returns 2, which means "this
folder cannot be written to, try another". It asks nothing. A kill of the caller alone does not stop it: it
finishes and cleans up, and may place the app [measured likewise]. In order:

1. **Refusals.** It refuses when run as root; when `L1_CODESIGN` is set and `L1_APPLICATIONS` is not (a test's
   stand-in for `codesign` must never decide what goes into the real `/Applications`); and when `<folder>` is not a
   real folder.
2. **A look at the name.** When `<folder>/14unch3r.app` exists in any form (`-e` or `-L`): if it passes
   `l1s_check`, that path is printed and it returns 0 (a signed copy came meanwhile); otherwise it returns 1 with
   "Something named 14unch3r is in <folder> and is not the signed one; it was left as it is. Move it to the Trash,
   then run this again." Nothing is fetched in either case.
3. **Leftovers of a killed run.** Each `<folder>/.14unch3r-get.*` that is a real folder and not a link, and is
   owned by this account, is emptied from inside (`cd` into it, relative paths) and removed with `rmdir`. And each
   download folder of step 5 that such a run left, `${TMPDIR:-/tmp}/14unch3r-dl.*`, by the same three tests: the
   image at its `mnt` is detached (`-force`) first, then it is emptied from inside and removed. Without that a
   `kill -9` after step 7 leaves the image attached, not browsable, until the Mac restarts [measured, QP1a].
4. **The hidden folder,** before anything is fetched: `mktemp -d "<folder>/.14unch3r-get.XXXXXX"` (mode 700). If
   it cannot be made, return 2. The subshell changes into it and from there on names the copy only by relative
   path, so that a folder renamed under it cannot redirect a later step.
5. **The fetch,** into a new folder made with `mktemp -d "${TMPDIR:-/tmp}/14unch3r-dl.XXXXXX"` (mode 700), of
   `<base>/<tag>/14unch3r.dmg`, where the base is the published one (`signed-app.md`, 3.8) and stands in the file
   as a plain assignment beside the protocol, as in the gate: `/usr/bin/curl -q -sS -L --proto "$PROTO" --tlsv1.2
   --max-redirs 5 --connect-timeout 10 --max-time 120 --max-filesize 52428800`, the answer's code written out.
   **`curl`'s own exit must be 0 and the code 200.** With a body longer than the limit and no length sent, this
   Mac's `curl` (8.14.1) stops at the limit, exits 63, still writes code 200 and leaves a file of exactly the
   limit [measured 2026-12-29 by the check], so the code alone would let a cut file through. The size is checked
   again all the same, for an older `curl`. These are the gate's options with `--tlsv1.2`, which the signed copy's own update has
   (`signed-app.md`, 3.5), and with two minutes for the transfer, not ten: the image is about 1.5 MB, and a setup
   that prints nothing meanwhile should not hang for ten.
6. **The image's signature** (`l1s_check_image`), before it is attached.
7. **Attach:** `hdiutil attach -quiet -nobrowse -readonly -noautoopen -mountpoint <that folder>/mnt`, standard
   input from `/dev/null`; never `-noverify`.
8. **The item** `mnt/14unch3r.app` must be a real folder and not a link; it is tested there with `l1s_notarized`,
   so that a bad app is never written into the Applications folder.
9. **The copy:** `/usr/bin/ditto` copies the app to `./14unch3r.app` in the hidden folder. **It is tested,** not only the mounted app: `l1s_notarized`; its version equal to `<tag>` and its commit
   equal to `<commit>` (`l1s_version`); and its `LSMinimumSystemVersion` present and not above this macOS, the
   two compared number by number (27.0 is above 9.0), or the sentence names the macOS it needs and the release
   page. Its inode is noted.
10. **The placing.** The name is looked at again as in step 2 (a signed copy that came meanwhile is the answer,
    and `mv` is not run). Then `/bin/mv ./14unch3r.app
    <folder>/14unch3r.app`: within one folder that is a rename. Then **the final path is tested:** it is a real
    folder and not a link, it has the noted inode, and it passes `l1s_check`. When the inode is another, something
    took the name in between and `mv` put the copy inside it or behind a link: if
    `<folder>/14unch3r.app/14unch3r.app` has the noted inode it is moved back into the hidden folder, the name is
    looked at once more as in step 2, and that answer stands. A copy that fails its test at the final path and
    has the noted inode is moved back into the hidden folder; anything else at that name is left, and said. One
    case is not undone: a link, planted in between, to a folder on another volume. `mv` then copies, the inode is
    another, and the copy stays behind the link; the sentence says where to look.
11. **Every way out,** a signal among them, detaches the image if one was attached (`-force`, its output to
    `/dev/null`, guarded as the gate's `:46`), removes the download folder, empties the hidden folder from inside
    and removes it with `rmdir`. Nothing is ever removed by a path that ends in a slash
    or that was not made by this run or matched in step 3. `/usr/bin/trash` is not used (macOS 15 and later only
    [measured 2026-12-29 by the check, its man page], and the window's minimum is macOS 14).

**It never replaces anything.** No rename-if-absent exists in the tools every Mac has (`mv -n` onto a folder puts
the bundle inside it and exits 0 [measured 2026-12-29 by the check]; `python3` needs Apple's tools; Apple does not
promise `/usr/bin/perl`). So step 10 does not try to be free of a race: it finds out afterwards, by the inode,
and undoes its own half. That guards against two runs at once and against accident. It does not guard against
another administrator of the same Mac, who can change `/Applications` before, during and after (section 5).

**The release gate is not changed.** The first draft had the gate call this function. It cannot: the gate takes
the team from the commit under test (`check-release-move.sh:106`), prints a line of its own for each cause
(`:117-127`), places nothing, owns the EXIT trap (`:49`), and its suite pins its fetch line and aims its mutants 14
to 20 at that function (`test-check-release-move.sh:75-81`). So the fetch and the tests are written twice, and one case of the new suite holds the two equal
where they must be (QT18): the address, the protocol, the redirect and size limits, and the order "image's
signature, attach, notarized, version, commit".

### 3.2 The builder: when the fetch runs

`common/make-launcher-app.sh`, at the place where it looks for a signed copy today (`:94-95`). The fetch is tried
only when **no `--dest`, `--name` or `--release` was given**, `signed-get.sh` and `updates.sh` are in the tree, no
signed copy was found, and `l1s_from_release` says yes. Then:

- **The place** is `${L1_APPLICATIONS:-/Applications}` when it is a folder the account can write to, and
  `~/Applications` otherwise (made when it is absent), with one line that says why (QD1). A folder that is
  absent counts as not writable. And when `l1s_get` returns 2 for the first place (the hidden folder could not
  be made there, whatever the folder's mode says), the builder calls it once more for `~/Applications`; so an
  answer of macOS that refuses Terminal there (section 5) leads to the home's folder and not to a failure.
  Nothing was fetched by the first call.
- **When the place is `~/Applications` and a compiled copy is there** (`l1s_compiled`), nothing is fetched: one
  line says so and the compile goes on as today, which refreshes that copy (QD8).
- It prints `14unch3r (signed): fetching the copy of <tag> from the release page` and calls `l1s_get`. Every line
  of this step starts with `14unch3r (signed): `.
- **On success** it ends as it does today for a signed copy, exit 4, with the line `14unch3r (signed): the copy of
  <tag> is at <path>; nothing was built`. No new exit code says "came with this run": each caller looks with
  `l1s_find` before it calls (3.3, 3.4).
- **On failure** it prints `l1s_get`'s sentence and `14unch3r (signed): building one on this Mac instead, as
  before`, and goes on to the compile as today, with today's exit codes (QD2). The next setup or update tries the
  fetch again.
- **From anything else** (a checkout, `main`, another ref, `release` with a commit that was not read): the
  compile, as today (QD6). That last case is what `install.sh:164` leaves, and suites hold it today
  (`common/test-make-launcher-app.sh:268`).

**One new option, `--fetch`:** only the first half. Exit 4 when a signed copy is on the Mac, found or fetched;
exit 5, with a sentence, when this is no release, the fetch failed, or QD8's case holds (then with QD8's line). It
never compiles and never runs `xcrun`, so it is safe on a Mac without Apple's tools. With any other option it is a
wrong option, exit 2. Exit 5 exists for this option alone.

`--release` and `--dest` builds are untouched: the Studio builds the next release's app as it does now.

### 3.3 The three setups

- Before the builder is called, the setup notes whether `l1s_find` finds a signed copy. After exit 4 with none
  before, its line is "14unch3r: installed at <path>, the signed copy from the release page"; with one before,
  "the signed copy at <path> is used", as today. `l1u_signed_ready` runs in both, as today.
- Surviving Mars's and Surviving the Aftermath's setups, which capture the builder's output, print its lines that
  start with `14unch3r (signed): ` for exits 0 and 4, so that a failed fetch is said even when the compile then
  worked (their "not built" branch prints the whole output already). Cities: Skylines II's heading "Building 14unch3r, the window that lists the games:" becomes "14unch3r,
  the window that lists the games:".
- **The setups open nothing.** They run inside the installer's lock or the update's.
- The lines for exit 0 and for "not built", `launcher_stamp` and `launcher_stays` stay as they are: after a failed
  fetch the builder compiled or did not, and both sentences are true of that.

### 3.4 The launcher's installer, a game's installer, and the update's driver

**The rule for opening, the same in all three:** at an end that worked, after the script's own lock is let go,
the signed copy is opened once when it is on the Mac and either it was not there when the script began or a
compiled copy still lies in `~/Applications` (`l1s_compiled`). The second half matters: an install that stopped
after the setup and was run again finds the copy "already there", and a player who kept the older copy would
otherwise go on opening a window that no setup rebuilds any more. The rule holds whatever tree the script came
from, a checkout too: it only ever opens a signed copy that is there.

- **An end that worked** is: for the launcher's installer, its exit 0; for a game's installer, exit 0, or 5 where
  the game has its "no fix yet" words (the install finished; the driver counts it so, `update-games.sh:143`); for
  the driver, exit 0, or exit 3 when at least one installer ran. Never after the driver's exit 1.
- **Nothing is opened** under `--check`, or by a script that runs under an update (`L1_UPDATE=1`: the driver
  opens).
- **What is printed before the `open`,** the same in a game's installer and in the driver: when the copy came with
  this run, 3.6's sentence alone; when it was there before and a compiled copy is left, "14unch3r opens now: it
  is the window that lists every game." alone.

- **`common/install-launcher.sh`**, from a release (`l1s_from_release`), after its refusals and after `l1s_find`
  found nothing: the record's folders and the lock `installing` first (its step 3, made a function and run early
  here, once), then `make-launcher-app.sh --fetch`. Exit 4 leads to `use_signed`, as today: Apple's tools were
  never asked for. Exit 5: its sentence is printed and the script goes on as today, tools, wait, compiler check
  and the builder (which tries the fetch once more, and compiles when that fails again). From a checkout nothing
  changes. Its path, its call with no argument and its exit codes do not change (`launcher-first-install.md`,
  section 9). `signed-get.sh` joins its list of own files (`:50`).
- **`common/install-core.sh`**, for a game's pasted line: it reads `signed-app.sh` and `signed-get.sh` from its
  own folder beside the two it reads today (`:41`); it notes `l1s_find`'s answer at the top of `install_lock`,
  before that function's early return under an update, and reads the note as unset-safe, since `--check` never
  calls `install_lock`; and its `on_exit`, after `l1u_lock_release installing` and the closing line and before
  `game_cleanup`, which stays last, applies the rule above. `signed-app.sh` is already in
  each game's list of own files (`cities-skylines-2/scripts/install.sh:116`,
  `surviving-mars-relaunched/scripts/install.sh:234`, `surviving-the-aftermath/scripts/install.sh:144`);
  `signed-get.sh` joins those lists.
- **`common/update-games.sh`:**
  - It notes `l1s_find`'s answer before the first game.
  - `the_launcher`: after the launcher's installer returned 0, when `l1s_find` now finds a copy, it calls
    `l1u_signed_ready` and its closing line is "14unch3r: installed at <path>, the signed copy." in place of
    "14unch3r: updated."; an answer of `l1u_signed_ready` that is not `ready` is said and counted as left, as
    `the_signed` does (`:177`). `signed-get.sh` joins its list of own files (`:42`). Without this a Mac with a compiled 14unch3r and no game keeps its old `launcher` stamp,
    its state stays `ready`, and every install is refused until the signed copy is opened once [the check, three
    lenses, from `install-launcher.sh:103-110` and `update-games.sh:203-208`].
  - After the closing block, when the rule above holds, it prints the rule's line, lets its lock go by name
    (`release_lock`; today only the EXIT trap does), and opens the copy with `open`, as
    `install-launcher.sh:108` does. Its exit code is as today.

### 3.5 Compiled copies that exist

Nothing new is built for them. On an administrator's Mac with a compiled copy, the first setup or update from
the release that carries this plan puts the signed copy in `/Applications`, beside the compiled one in the home's
folder, and opens it (3.4). The signed copy asks whether the older one may go to the Trash, and mends the
shortcut (`signed-app.md`, 3.6). Until the player says yes there are two, as there are today for anyone who
dragged the signed copy in, and Spotlight lists both [measured, QP1b]; a "Keep It" is kept for that version, and from then on every install and update ends
by opening the signed copy (3.4). **A kept compiled copy is never rebuilt again** (the builder finds the signed
one and exits 4), so it stays at its version and lists the games of its own bundle; the question's words say so
from this release on (QD9). A Dock tile of the older copy follows it into the Trash and is not mended; the
release note says to put the new one in the Dock.

**The Desktop shortcut before the answer** [measured, QP1b]. A shortcut a setup made stores the compiled copy's
path and opens that copy until the signed one mends it. A shortcut whose file already stores
`/Applications/14unch3r.app` (a Desktop kept in iCloud, shared with a Mac whose signed copy wrote it over) opens
the signed copy from the moment one is placed, whatever was answered; and while `/Applications` holds none, macOS
resolves it to the compiled copy, which shares its name and identifier. Either way the signed copy asks its
question at its own start, however it was opened, so nothing in 3.4 changes.

### 3.6 Words

- **Terminal, after a run that brought the copy** (the driver and a game's installer; the path is printed as it
  is): "14unch3r is now at /Applications/14unch3r.app, the Mac's Applications folder, and opens now. If it asks
  about an older copy, that is the one in your home folder's Applications folder: Move to Trash leaves one
  14unch3r." For a copy in the home's folder: "… at ~/Applications/14unch3r.app, the Applications folder in your
  home folder, because this account may not change the Mac's own. In the Finder: Go, Home, Applications."
- **The signed copy's question** (QD9), both strings whole: "An older 14unch3r, built on this Mac, is in the
  Applications folder of your home folder. Move it to the Trash?" and "This copy is the one to use from now on.
  If the 14unch3r shortcut on your Desktop opens the older one, it is made to open this one, and macOS may ask
  first whether 14unch3r may use your Desktop folder. If you keep the older one, it stays at its version and no
  longer updates, and you are asked again after this copy's next update."
- **The three guides,** in the release's own commit, since `common/games.tsv` points at them on `main`: Surviving
  Mars's table row (`INSTALL.md:167`) names `/Applications/14unch3r.app` ("or the Applications folder in your home
  folder, on an account that is not an administrator's"); each uninstall section moves 14unch3r to the Trash in
  the Finder ("that removes it for every account of the Mac") and keeps one line for a copy an older version
  compiled: Surviving Mars `:276`, Cities: Skylines II `:630` (the path taken out of the combined `rm -rf`),
  Surviving the Aftermath `README.md:154`. `cities-skylines-2/CLAUDE.md:27` likewise. The root `README.md` needs
  no change.
- **Root `CLAUDE.md`:** the sentence that allows a signed copy "a player drags to `/Applications/14unch3r.app`"
  gains "or a setup from a release puts there, or in `~/Applications` on an account that may not write to it",
  and the `common/` row gains `signed-get.sh` and `test-signed-get.sh`. James's word of 2026-12-29 is the say-so;
  both change in the commit that builds 3.1.
- **`CHANGELOG.md`,** read in the old window before the yes, so it is where a player with a compiled copy learns
  what follows: **"14unch3r is now installed in the Mac's Applications folder, as the copy Apple checked. After
  this update it opens and asks about the older copy in your home folder: choose Move to Trash, so that one
  14unch3r is left."** Then: Keep It leaves an older window that no longer changes; put the new one in the Dock;
  with a Desktop kept in iCloud the shortcut opens nothing on a second Mac until that Mac is updated too.
- **Headers that would become false** change with their code: `make-launcher-app.sh:22-26` (the exit codes),
  `install-launcher.sh:9-14` (the order of its steps, and "It downloads nothing itself"),
  `update-games.sh:13-19`. The same sentence in
  `launcher-first-install.md` (a finished plan) gets one dated line under it.

## 4. Decisions

**All nine decided as recommended on 2026-12-29** (James, asked whether to take the recommended answer on all nine:
"Take all nine"). The column holds what was recommended and is now decided; the other choice of each row is not taken.

| # | Question | Decided, as recommended |
|---|---|---|
| QD1 | An account that may not write to `/Applications`, with no 14unch3r of its own yet | **(a)** the signed copy goes to its own `~/Applications`, with a line saying why and where. (b) the setup stops and asks for the Mac's administrator. Standard accounts are not tested, by James's word of 2026-12-17; (a) is read from the code and from the check's scratch run only |
| QD2 | The fetch failed | **(b), changed in the rework: compile one as today, and say so.** The draft recommended (a), no 14unch3r and the release page. The check showed (a) is a dead end on a Mac that has a compiled copy: its `launcher` stamp stays the lowest version, the state stays `ready`, every install is answered "Update first", and every update fails again, until the player downloads and drags by hand. (b) keeps every sentence and exit code of today true, and the next update tries the fetch again. Its cost is the one the draft named: such a Mac keeps a compiled copy for now |
| QD3 | The older compiled copy | **(a)** left to the signed copy's own question; the scripts open the signed copy at the end of an install or update by the rule of 3.4. (b) the scripts move it to the Trash themselves, which needs the shortcut mended from a script too, and a question from macOS about the Desktop during an install |
| QD4 | The games' apps and wrappers | **stay in `~/Applications`:** each belongs to one account and its Steam (`wrapper-modes.md`), and a wrapper is closed to the Mac's other accounts on purpose |
| QD5 | The three choices for the shortcut recorded in `signed-app.md`, 3.6 | **none of them now:** this plan makes the path the same on every administrator's Mac set up from a release, and the release note says what happens in the days between two Macs' updates. Looked at again after QL1 |
| QD6 | A checkout, and a ref that is no release | **keep the compile into `~/Applications`:** no image exists for such a commit, and a live step from `main` needs the window of `main` |
| QD7 | Its release | **its own, after the release that carries Surviving the Aftermath,** so that game does not wait for this plan's build. `launcher-all-accounts.md`'s AP1 is due "at the next release", which is that one, so it is measured before this plan makes a copy shared by every account the usual case |
| QD8 | New in the rework. An account that may not write to `/Applications` and already has a compiled copy in its own | **(a)** nothing is fetched; that copy is rebuilt as today, with one line saying why. (b) the signed copy is swapped in over it, which the builder may do by its own rule (it replaces only its own app) but which makes `l1s_get` replace something, on an account kind nobody has tested |
| QD9 | New in the rework. The words of the signed copy's question about the older copy, which name "your Applications folder" where there are now two, and do not say what keeping means | **(a)** change them as in 3.6, in this release's image (`common/launcher-window.swift:1481-1482` and its suite). (b) leave them, and rely on the release note |

## 5. What is trusted, and what is not

- **The trust is today's.** The script that fetches and tests is itself fetched from the branch `release` and run
  unsigned, as every installer is. Whoever controls that branch already controls what a setup does on a Mac
  (`signed-app.md`, section 1). The tests guard against a wrong or damaged file at the release's address, not
  against a changed installer.
- **The requirement is evaluated, never compared as text** (`codesign -R`, as in `signed-app.sh:49,56,63`), with
  the team from the fetched tree's own `common/signed-app.sh`. The signed copy's own update is stronger: there the
  checker is the sealed app with the requirement in its own `Info.plist`.
- **What the tests were seen to refuse** [measured 2026-12-29 by the check's security lens, on copies of the
  installed app]: a byte changed in the program, a byte changed in a resource, a file added in `Resources`, and a
  file added at the bundle's top level are each refused by `l1s_check`, by `l1s_notarized` and by `spctl`; `spctl`
  accepts what `l1s_notarized` accepts.
- **The hidden folder's content is private, its name is not.** It is the account's own and mode 700, but it lies
  in a folder every administrator can write to, so another administrator could rename it away. The copy is
  therefore named only from inside it (3.1, step 4), and nothing is removed by an absolute path under
  Applications.
- **`/Applications` can be changed by every administrator of the Mac, before, during and after.** Scripts test the
  copy again at each use (`l1s_find`); a double-click does not. `l1s_find` has no lowest version, so an older
  genuine release put there is accepted. All of that is true today of a copy that was dragged in. A placed copy
  is the placing account's, group `staff`, its folders `drwxr-xr-x`, in a folder that is `drwxrwxr-x root admin`
  with no sticky bit [measured, QP1b]: another administrator cannot change what is in it, and can rename or
  remove it whole. **New with this
  plan:** such a copy becomes the usual case, it is used by every account of the Mac, and its owner is whichever
  administrator's setup ran first (`launcher-all-accounts.md`, 1.1, whose last bullet this widens).
- **No quarantine mark, so no "downloaded from the Internet" question, and no copy on such a Mac was ever shown
  to the player by macOS.** A copy placed in `/Applications` carried `com.apple.provenance` on every item and
  nothing else, and its first open, from the Desktop shortcut, brought the app's own question and none from
  macOS that James saw [measured, QP1b]. Since macOS 13 Gatekeeper checks the signature of every notarized app at its first
  launch, quarantined or not [documented: Apple, WWDC22 session 10096]. Whether an app with no mark gets an
  online look for its ticket or a revocation at first launch is [not established].
- **The notarization test needs no network for a stapled app** [measured, QP1b: Wi-Fi off, on a Mac that had
  never seen the app, `codesign --check-notarization` with the requirement, `l1s_notarized` and `spctl` all
  passed; only `stapler validate`, which nothing here uses, asks Apple's server and timed out]. `man codesign`
  calls `--check-notarization` "an online notarization check"; the check's own run had passed with the stapled
  ticket removed and `codesign` denied the network, on a Mac that had seen the app before. The release staples
  the ticket; an image whose ticket is not stapled, on a Mac that never saw the app and has no network, is not
  measured.
- **The two test variables.** `L1_APPLICATIONS` names the folder that is written to, and `L1_CODESIGN` stands in
  for `codesign` in `signed-app.sh` today. `l1s_get` refuses `L1_CODESIGN` without `L1_APPLICATIONS` (3.1), so a
  stray stand-in cannot decide what goes into the real folder. No variable names the address or the protocol:
  they are plain assignments in the file, and a suite rewrites a scratch copy, as the gate's does. `curl -q` skips
  `.curlrc` only; a proxy set in the environment still carries the fetch, and the signature tests are what bound
  that.
- **Nothing is written as root, and nothing asks for a password.** `l1s_get` refuses root itself.
- **macOS asked and refused nothing when a shell put a new app into `/Applications`** [measured, QP1b, macOS
  27.2.1, an administrator's account, from Ghostty]: not at the hidden folder, not at the rename, not when the
  hidden folder was removed; and the Finder then moved the app to the Trash with no password. Read for Ghostty
  and not for Terminal, whose App Management switch James found not listed; Ghostty's own switches are not read
  (James, 2026-12-30, asked for them: "not sure i understand why this is needed", so they are not asked for
  again). QL1's first step runs in Terminal and is where Terminal is read. The design does not depend on the
  answer: a refusal to make the hidden folder leads to the home's folder, a refused rename to the compile
  (3.2).

## 6. Probes, each on James's word

- **QP1a, on the Studio, in a scratch folder given as `L1_APPLICATIONS`:** `l1s_get v0.5.0 <its commit> <folder>`
  as a scratch script, with the real fetch of the published image. Read: the owner, group and mode through the
  whole bundle; the names of its extended attributes (a copy of the installed app has three that a fetched one
  will not, so the installed app is no stand-in); `l1s_notarized` at the final path; each rule of 3.1's step 10
  with a name planted before, and planted by a stand-in `mv`; a kill at each step and what is left. Not read
  there: anything of the window, which does not count a scratch folder as installed.

  **QP1a's record (the Studio, macOS 27.3.1, 2026-12-29; James: "Run QP1a"). Passed.** 3.1 was written as a
  scratch script with five hooks a real file will not have (a cached image in place of the fetch, stand-ins for
  `mv` and `ditto`, a trace of the steps reached, a signal to itself at a named step), read after the tree's own
  `updates.sh` and `signed-app.sh`, with the real `codesign` and no test variable set. One run fetched for real;
  one plain `curl` with the same options fetched the image once more as the other cases' cache.
  - **The good case.** Return 0 and the path, in 13 seconds; every step reached once; nothing but the app in the
    folder, nothing left in `TMPDIR`, nothing attached. GitHub answered 200 after one redirect, 1,508,703 bytes
    in about a second, and the file's sha256 is the one root `CLAUDE.md` records for `v0.5.0`. The app: 12 items,
    all owned by the account, group `staff` (the group of the scratch folder it was made in; in `/Applications`
    that folder's group is `admin`, which QP1b reads), folders `drwxr-xr-x`, the program `-rwxr-xr-x`, files
    `-rw-r--r--`. **It carries no extended attribute at all,** where the installed, dragged copy carries
    `com.apple.quarantine` on all 12, `com.apple.provenance` and `com.apple.macl`. `l1s_notarized` and
    `l1s_check --strict` pass at the final path; `spctl` says accepted, "Notarized Developer ID", for the team;
    `stapler validate` worked; version `v0.5.0`, its commit, minimum macOS 14.0; about 1 MB on disk. A second run
    onto it returned its path after step 2 and fetched nothing.
  - **A name taken before the run** (an unsigned folder, a file, a dangling link, a link to a folder): return 1
    with the "Move it to the Trash" sentence after step 2, the item as it was by name, mode, inode and link
    target, nothing behind the link, nothing left.
  - **A name taken at the `mv`** (stand-ins that plant, then move): a folder, and a link to a folder on the same
    volume: the copy went inside or behind, was found by its inode and moved back, the planted item was left
    empty as planted, return 1. A signed copy planted there: the copy went inside it and was moved back out, the
    planted copy passes strictly again with only `Contents` at its top, return 0 with its path. A signed copy
    planted at the `ditto`: found by step 10's look, `mv` never ran, return 0. A copy changed after the `mv` (a
    file added at its top): it failed at the final path, was moved back, nothing was left at the name, return 1.
    **A link to a folder on another volume: as 3.1 says, not undone:** `mv` ran once and copied, the copy stayed
    on the other volume, the hidden folder was empty and removed, return 1 with the sentence that says where to
    look.
  - **Refusals.** A folder that is a link, or a file: return 1 at step 1. A folder with mode 555: **return 2**
    at step 4, nothing fetched. `L1_CODESIGN` set alone: return 1 at step 1. The comparison of macOS versions
    gave the wanted answer for seven pairs (27.4 and 28.0 are above 27.3.1; 9.0, 14.0 and 27 are not).
  - **A signal at each step** (TERM, HUP and INT at steps 5, 6, 7, 8, 9, after the `ditto`, and 10): exit 143,
    129, 130; no app, no hidden folder, nothing in `TMPDIR`, nothing attached, 21 of 21. The same three after the
    `mv`: the app is there, whole, and passes strictly; nothing else is left.
  - **`kill -9`,** which no trap sees, at step 8 and after the `ditto`: the hidden folder stays (mode 700, empty
    or with the copy) and **so does the download folder with its image still attached.** The next run swept the
    hidden folder and returned 0; nothing swept the download folder or the mount. **Folded:** 3.1's step 3 and
    QT16 now cover it. The sweep's three steps (detach, empty from inside, `rmdir`) were then run by hand on the
    two leftovers and worked.
  - **A link named like a leftover** was not swept and its target kept its file.
  - **Two runs at once into one folder, five times:** both return 0 each time, one app that passes strictly, no
    hidden folder. In one of the five both reached the `mv`; the second's copy went inside the first's and was
    moved back out. Not seen, and reasoned only: if the first run's test at the final path fell exactly while the
    second's copy lay inside, both would return 1 and nothing would be placed, which ends in the compile (QD2).
  - **Not read by QP1a:** anything in the real `/Applications`, the window, `open`, Spotlight, a second
    administrator, the notarization test without the network, a Mac that never saw the app, macOS below 27. Those
    are QP1b's and the live steps'.
  - **Kept,** in the workspace, `launcher-in-applications-qp1a/` (40 KB, no account's name in it): the script,
    the three case scripts and their four outputs; QB1 starts from the script. They stay until the build. The
    scratch folder (36 MB, with the cached image and every case's copy) went to the Trash; nothing was left
    attached.
- **QP1b, on the MacBook, in the real `/Applications`, from Terminal, typed by James as a few lines,** with
  Terminal's App Management and Full Disk Access switches read first: the same steps by hand for `v0.5.0`. Read:
  any question or refusal from macOS at the hidden folder, at the rename, and when the hidden folder is removed;
  whether Spotlight and Launch Services know the app before any `open`, and after; what `open` does while the
  compiled copy's window is running; whether the window then says it can replace itself; `l1s_notarized` with the
  network off (the MacBook never saw the signed app, if `/Applications` there holds none, which is read first).
  **Before it:** the sha256 of the Desktop shortcut on both Macs and the path it stores, read on the MacBook: the
  screenshot of 2026-12-29 ("Original: ~/Applications/14unch3r.app" on a file that stores `/Applications/…` on the
  Studio) is not explained by Foundation's rules for a bookmark, which go by path first and never by identifier
  [measured 2026-12-29 by the check; **QP1b measured otherwise on the MacBook, below**]. Afterwards James moves the probe's copy to the Trash in the Finder, so that
  QL1 meets the MacBook as players' Macs are.

  **Prepared 2026-12-30 (James: "Give me the lines"); not run yet.** The steps are one script, `qp1b.sh`, kept in
  the workspace's `launcher-in-applications-qp1b/` and fetched by the MacBook from the Studio, so that James
  types two lines and each step's exit code and error text are recorded as they come; it asks him by words for
  what only eyes can read (the two switches, any question from macOS, the Desktop shortcut, Spotlight's list,
  the new window). It takes the signing rules from `common/signed-app.sh` of `v0.5.0`, fetched and held to their
  sha256. It stops, changing nothing, where `/Applications` already holds something named 14unch3r. A run with
  its test hooks on the Studio, into a scratch folder with a scratch record and a scratch preferences name,
  ended as written; its report is kept beside the script. Read while it was written:
  - **A signed copy's first open changes two things the probe must put back,** both read from the code: it runs
    the tool with `--signed-ready`, which removes the record's file `launcher`, the compiled copy's stamp
    (`common/updates.sh`, `l1u_signed_ready`; `common/launcher-window.swift:1112`), and "Keep It" writes
    `keptOldCopy` (`:2733`). The script copies the stamp before the open and puts it back after the new window
    is quit, and takes `keptOldCopy` out again where there was none. What one open adds to the daily check's
    files is left.
  - **The Desktop shortcut's file names the app's identifier** (`local.1launcher.window`) beside its path [read
    from the Studio's file, sha256 `5463fa6a…`, 752 bytes]. A compiled copy has the same identifier, so a Finder
    that falls back to the identifier where the path holds nothing would show `~/Applications/14unch3r.app` as
    the original: a candidate for the screenshot, which the script's reading on the MacBook confirms or drops
    (the file's sha256, its stored path and where Foundation resolves it, before and after the placing).
  - **Launch Services on the Studio holds 151 copies in scratch folders** that suites and probes made and no one
    opened, QP1a's among them. So "known to Launch Services before any `open`" can come from a test of the app
    alone; the script reads it at once and 20 seconds after the placing, and Spotlight with it.

  **QP1b's record (the MacBook, macOS 27.2.1, an administrator's account, 2026-12-30; run by James, the report
  sent to the Studio and kept beside the script). The placing worked and macOS asked nothing; two readings are
  still open, and the script left one thing undone.**
  - **Before.** `/Applications` is `drwxrwxr-x root admin` and held no 14unch3r. `~/Applications/14unch3r.app`
    was there, built on that Mac (its own word: `compiled`), not running. The record held the stamp `launcher`
    (line `main`, `v0.5.0`, commit `b1b566d`) and the state was `manual`, `v0.4.0` installed, `v0.4.0` on offer.
    Spotlight and Launch Services knew the compiled copy alone. **The script ran in Ghostty, not in Terminal;**
    James read the two switches for Terminal as asked (App Management: not listed; Full Disk Access: on), so
    Ghostty's own switches are not read.
  - **The Desktop shortcut,** the same file as on the Studio (752 bytes, the same sha256), stores
    `/Applications/14unch3r.app`. With nothing at that path, **Foundation resolved it to
    `~/Applications/14unch3r.app`, and called it stale.** The two share the name and the identifier and not the
    path, so the check's "never by identifier" does not hold on a Mac where Launch Services knows another app of
    that identifier, and the screenshot of 2026-12-29 is explained. After the placing it resolved to
    `/Applications/14unch3r.app`, and the icon on the Desktop was the app's, not a question mark.
  - **The fetch.** 200 after one redirect, 1,508,703 bytes in 1.3 s, the recorded sha256; the image's signature
    passed; attached.
  - **Notarization with the network off, on a Mac that had never seen the app.** `codesign
    --check-notarization` with the requirement: exit 0. `l1s_notarized`: 0. `spctl`: accepted, "Notarized
    Developer ID". Only `stapler validate` failed (68: it asks Apple's server, and timed out), and nothing of
    3.1 uses it. So section 5's open point is closed for a stapled app: the test needs no network.
    The network was not back within the script's 60 seconds; the placing ran without it, and needs none.
  - **The placing.** `mktemp -d` in `/Applications`: 0, the folder `drwx------`, group `admin`. `ditto`: 0. The
    copy passed `l1s_notarized`, `v0.5.0`, its commit, minimum macOS 14.0; 12 items, all the account's, **group
    `staff`**, folders `drwxr-xr-x`. `mv`: 0, the same inode at the name, `l1s_check --strict` 0,
    `l1s_notarized` 0. `rmdir`: 0, no leftover. **macOS showed no question, notice or password prompt** (James
    pressed Return for nothing). The copy carries `com.apple.provenance` on all 12 items and no quarantine mark
    (QP1a's copy in a scratch folder carried nothing; whether the folder or the terminal app makes the
    difference is not established).
  - **Before any open.** Launch Services knew `/Applications/14unch3r.app` at once (and the copy in the mounted
    image, which was only tested). Spotlight knew it 20 seconds later and not at once; `mdls` gave its
    identifier and version. The placed copy's own word (`--own`): `signed`, `v0.5.0`, no notice, so it counts
    as installed and whole and can replace itself. **Spotlight then lists two 14unch3r apps** (James: "2").
  - **The open.** No window was running, so the script asked James to open 14unch3r as he usually does, and
    **what opened was the placed copy, not the compiled one:** the script's own `open` then met it already
    running and changed nothing (one window, one Dock icon). The window asked about the older copy and Keep It
    was taken; it shows no foot line. Its first call removed the record's `launcher` and fetched the offer
    (`v0.4.0` to `v0.5.0`, the notes with it); the state stayed `manual`.
  - **Put back, and not.** `keptOldCopy`, which Keep It set, was taken out again. **The stamp `launcher` was not
    put back: a defect of the script,** which copied it just before its own `open`, by when the copy opened by
    hand had removed it; so it reported "none before", which its own first lines contradict. Its four fields
    are in the report, and one typed line writes the file again (given to James 2026-12-30, and run by him the
    same day: "I've run it"; the file is not read from the Studio).
  - **Afterwards** (James, 2026-12-30: "finder did not ask for a password and the desktop icon appears normal
    but i have not touched it"): the Finder moved the copy to the Trash and asked for no password. The shortcut
    keeps the app's icon with nothing in `/Applications`; whether it opens the compiled copy is not tried.
  - **The three readings left open, and James's answers (2026-12-30).** By which way he opened 14unch3r at the
    script's request: **"desktop"**, the Desktop shortcut, as its resolution above says it would. Ghostty's App
    Management and Full Disk Access switches: "not sure i understand why this is needed"; dropped as a reading
    of its own, and Terminal is read by QL1's first step instead. What `open` does while the *compiled* copy's
    window runs (it was not running): "we shall see"; QL1's second step reads it.
  - **Folded 2026-12-30 (James: "fold them in"), by the session and not re-read by a reviewer:** 3.5 (the
    Desktop shortcut before the answer; Spotlight's two entries), section 5 (the placed copy's owner, group and
    modes; its one extended attribute; the notarization test without the network; what macOS asked), QL1's first
    two steps, and `signed-app.md` 3.6. No decision and no step of 3.1 to 3.4 changed.
- **QP2 is answered, by reading:** `install.sh update <tag>` is accepted (`install.sh:105-108`, `:132`), but the
  driver updates only what was set up from that same line (`update-games.sh:128-129`, `:196-197`), and a checkout
  refuses `update` (`install.sh:84`). QL2 is designed around that.

## 7. Published names

Nothing published changes. The image's name and address, the identifier, the team, `install.sh launcher` and
`install.sh update`, the path, the call and the exit codes of `common/install-launcher.sh`, and the stamps' form
stay as they are. The builder's new option `--fetch` and its exit 5 are read only by the `install-launcher.sh` of
the same tree (a caller and its builder always come from one tree), so they are no contract between versions; a
game's installer already uses 5 for "no fix yet" (`common/install-core.sh:10`), another program's code, and the
builder's header says so. `common/signed-get.sh` is read only from the tree it lies in.

## 8. Build steps, in order

- **QB1.** `common/signed-get.sh` (`l1s_from_release`, `l1s_compiled`, `l1s_get`) and `common/test-signed-get.sh`; `signed-get` in
  the name list of `common/test-paths.sh:129` and `:137`; root `CLAUDE.md`'s sentence and `common/` row.
- **QB2.** The builder: 3.2 and `--fetch`; `common/test-make-launcher-app.sh` (its mutants 25 to 28, which are
  aimed at the lines this changes, are aimed again; LFT12's list of copied files gains `signed-get.sh`).
- **QB3.** The three setups (3.3) and the new rule in `common/test-game-contract.sh` that holds their window
  blocks equal; the three `scripts/test-setup.sh`.
- **QB4.** `common/install-launcher.sh`, `common/install-core.sh` with the three `scripts/install.sh` (their lists
  of own files), and `common/update-games.sh` (3.4), with `common/test-install-launcher.sh` (its stand-in builder
  learns `--fetch`, answering 5 unless told otherwise), the three `scripts/test-install.sh` and
  `common/test-update-games.sh`. Every suite of this step has an `open` stand-in on its `PATH` for the whole suite
  and refuses to run without it: today Surviving the Aftermath's `test-install.sh` has none, and Cities:
  Skylines II's and Surviving Mars's have one only inside one case [the check, pass 2].
- **QB5.** The question's words (QD9): `common/launcher-window.swift` and `common/test-launcher-window.sh`.
- **QB6.** The guides, `cities-skylines-2/CLAUDE.md`, `CHANGELOG.md`, in the release's commit; the headers of 3.6
  with their code; the one line each in `launcher-first-install.md`, `launcher-all-accounts.md` (1.1) and
  `signed-app.md` (3.6) that this plan makes untrue.

QB2 to QB4 are one unit: no commit between them is released. `common/check-release-move.sh` and its suite are
not touched, and the build ends with `git diff` showing so.

**How a suite reaches no host.** As `common/test-check-release-move.sh` does (`:96`, `:110-130`): real images made
with `hdiutil create`, a server on 127.0.0.1, a stand-in `codesign` that answers by path, and a scratch copy of
the tree in which `signed-get.sh`'s address and protocol are rewritten, behind a guard that refuses to run when
the line to rewrite is not found. No environment variable names the address. Suites that run the real builder,
installer or driver use such a copied tree. `L1_APPLICATIONS` is exported as `/var/empty/…` at the head of every
such suite (`common/test-paths.sh:130` checks it), an absent folder, which now means "the home's folder": each
case that wants the first place sets a scratch folder it can write to.

**Existing cases that stay true because of QD2 (b):** the ones that set `L1_FETCHED_REF=release` with a commit,
a builder that exits 0, and expect the launcher's stamp (`common/test-install-launcher.sh:198-200`; the three
`test-setup.sh`, e.g. Surviving the Aftermath's `:522-523`): that is now "the fetch failed and the compile
worked". No existing suite runs the real builder with both release variables set [the check's test-plan lens],
so none would reach GitHub after the change; QT1b is the first.

## 9. Tests

Each is an outcome on disk in a scratch home, an exit code or a counted request, and each names the change to the
source that must turn it red; at the build every one is applied and seen red, then restored. **"Refused" means
all of:** nothing at `<folder>/14unch3r.app` that was not there before, no hidden folder, nothing attached, the
download folder gone, `l1s_get` returns 1 with its sentence, and the server saw what the row says.

**`common/test-signed-get.sh`: the function, real images, the stand-in `codesign` of the gate's suite.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT1 | A good image | the app is at `<folder>/14unch3r.app` with the mode it has in the image and no quarantine mark; the path is printed; one request, for `/<tag>/14unch3r.dmg` | the `mv` dropped |
| QT2 | The image is not signed for the team | refused | `l1s_check_image` dropped |
| QT3 | The app's version is another; its commit is another | refused, each with its sentence | each comparison dropped, one at a time |
| QT4 | The app is signed and not notarized, as the stand-in answers for the mounted app; and, apart, only for the copy | refused in both; in the first nothing but the empty hidden folder was ever written into `<folder>` | `l1s_notarized` on the mounted app dropped; and, apart, the one on the copy made `l1s_check` (the stand-in answers by path, so each is seen alone) |
| QT5 | The name is taken by an unsigned folder, a file, a dangling link, a link to a folder | each is as it was, nothing lies behind the link, refused with the "Move it to the Trash" sentence, no request | the look at the name dropped; its `-L` half dropped (the dangling link) |
| QT5b | The name is taken by a signed copy | its path is printed, return 0, no request, nothing else changed | the `l1s_check` of a taken name dropped |
| QT5c | A folder is planted between the look and the `mv` (a stand-in `mv` written into the scratch copy plants it, then moves) | the planted folder is as planted, the copy is not inside it, refused | the inode test dropped |
| QT5d | The copy fails its test at the final path (the stand-in answers by path) | nothing at the name, refused | the test at the final path dropped |
| QT8 | The server answers 404; does not answer; answers 200 with a file that is no image; sends 60 MB with its length; sends 60 MB without a length; cuts the body short of the length it sent | refused, **each with its own sentence** (that is what makes each mutant red: a later test would refuse too, with another sentence) | the 200 test dropped (the 404); the test of `curl`'s exit dropped (the cut body, and 60 MB without a length). The size check has no mutant: this `curl` stops at the limit itself, and the check is kept for an older one. `--max-filesize` is held by QT18 |
| QT14 | `LSMinimumSystemVersion` is above this macOS (a stand-in `sw_vers`); is missing; is 9.0 on macOS 27.0 | refused; refused; accepted | the comparison dropped; made a comparison of text |
| QT15 | The image holds no `14unch3r.app`; one that is a link; one that is a file | refused, the link's target untouched, with the sentence for "not a folder" | the real-folder test dropped |
| QT16 | A hidden folder of an earlier killed run is in `<folder>`; a link of that name pattern is too; a download folder of such a run is in `TMPDIR` with its image still attached | the folder is gone, the link and its target are as they were, the download folder is gone and nothing is attached, the run succeeds | the sweep dropped; its link test dropped; the download folders' half dropped; its detach dropped |
| QT17 | Run as root (a stand-in `id`); `L1_CODESIGN` set and `L1_APPLICATIONS` unset | refused before any request, each | each refusal dropped |
| QT18 | The pin, on the file itself before any rewrite | the address is the published `https://` one and the protocol `=https`, each once and assigned from no variable; the fetch line holds `--proto "$PROTO"`, `--tlsv1.2`, `--max-redirs 5`, `--max-filesize 52428800`; and the gate's own two lines (`check-release-move.sh:43`, `:113-114`) hold the same address, protocol, redirect limit and size | each of those changed in `signed-get.sh`, one at a time |
| QT19 | Two runs at once into one folder | one app, whole and passing; both return 0; no hidden folder | (none: step 10's own undo gives the same end; it holds the claim) |
| QT19b | A signed copy is planted after step 2 (a stand-in `ditto` written into the scratch copy plants it, then copies) | the planted copy byte for byte, its path printed, return 0, and a counting stand-in `mv` never ran | the look at the name in step 10 dropped |
| QT26 | `<folder>` is a link to a folder; is a file; the hidden folder cannot be made in it (a stand-in `mktemp`) | return 1; return 1; return 2; no request in any | the step 1 test dropped; 2 made 1 |
| QT27 | `l1s_compiled`: a compiled copy in `~/Applications`; a signed copy there; a Wine wrapper by that name; a link; nothing | 0; 1; 1; 1; 1 | the `l1s_check` half dropped (the signed copy) |
| QT25 | The way back: `v0.5.0`'s own builder and `signed-app.sh` (from `git show`) against a home where `l1s_get` placed the copy | exit 4, not a byte changed | (none: it holds the claim of section 12) |

**`common/test-make-launcher-app.sh`: the real builder in a copied tree, the compiler a counting stand-in.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT1b | From a release, nothing on the Mac | the app is at `$L1_APPLICATIONS/14unch3r.app`, exit 4, the compiler never ran, nothing in `~/Applications`, one request; a second run: exit 4, no request, **and no `14unch3r (signed): fetching` line** | the call of 3.2 removed; the fetch put before `l1s_find` (the second run, red by that line: `l1s_get`'s own look at the name makes no request either) |
| QT1c | A signed copy is already in `$L1_APPLICATIONS`; in `~/Applications`; in both, with the release variables set | exit 4, no request, no `fetching` line, not a byte changed | as QT1b's second |
| QT6 | `$L1_APPLICATIONS` cannot be written to (mode 555; the suite refuses to run as root); is absent, with no `~/Applications` either | the app is in `~/Applications`, which was made, with the line; exit 4 | the test of writability dropped; the making of the folder dropped |
| QT6b | It cannot be written to, and a compiled copy is in `~/Applications` (QD8) | no request, the compiler ran, exit 0, the line that says why | that case taken out (the "Move it to the Trash" sentence is then printed) |
| QT6d | It can be written to by its mode, and the hidden folder cannot be made there (a stand-in `mktemp` fails for that folder) | the app is in `~/Applications`, with the line; one request; exit 4 | the builder's second call for 2 dropped |
| QT6c | It can be written to, and a compiled copy is in `~/Applications` (QL1's own case) | the signed copy in `$L1_APPLICATIONS`, the compiled one byte for byte, exit 4, the compiler never ran | the place made `$DEST` |
| QT7 | A checkout; the ref `main`; `release` with no commit; a tag whose tree holds another version | the compile, no request, each | one conjunct of `l1s_from_release` dropped at a time, each with its own case |
| QT7b | `--dest "$HOME/Applications"` and `--name`, each with the release variables set (`--release` is held by the builder's `:68` already) | as today, no request | the "no option was given" test dropped |
| QT8b | From a release, the server answers 404 | the two `14unch3r (signed): ` lines, then the compile: exit 0 and a compiled copy; with no compiler, exit 3 as today | the fallback taken out |
| QT9 | TERM to the builder's whole process group while the image is attached (the suite waits for a marker and checks the mount is there before it signals; a signal to the builder alone would only wait for the fetch to finish) | nothing attached, no hidden folder, no download folder; at the name either nothing or a whole app that passes | the subshell's detach dropped |
| QT20 | `--fetch`: from a release with a good image; with a 404; from a checkout; in QD8's case; with `--dest` beside it | 4 and the app; 5 and its sentence; 5 and no request; 5 with QD8's line and no request; 2. The `xcrun` stand-in was never run in any | `--fetch` let through to the compile |
| QT21 | `signed-get.sh` is missing from the tree; `updates.sh` is | the compile as today, each | each `[ -f ]` test dropped |

**The three `scripts/test-setup.sh`, the builder a stand-in that can plant a signed copy; `common/test-game-contract.sh`.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT10 | Exit 4 with a copy that was not there before; exit 4 with one that was | "installed at …, the signed copy from the release page"; "the signed copy at … is used"; in both no `launcher` stamp is left and the setup's exit code is as without the window; nothing was opened | the look before the call dropped |
| QT10b | Exit 0 with a `14unch3r (signed): ` line in the builder's output (Surviving Mars, Surviving the Aftermath) | the line is printed, "built", the stamp written | the printing of those lines dropped |
| QT22 | The three setups' window blocks | each holds the same three fixed strings, whatever it prints them with: `installed at`, `the signed copy from the release page`, `is used` (a new rule of the contract; nothing holds the three equal today) | one of the three changed |

**`common/test-install-launcher.sh` (stand-in builder), and its real-builder section in `common/test-make-launcher-app.sh`.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT11 | From a release, `xcode-select` answers no, `--fetch` gives 4 | Apple's box is not asked for; `installing` is held while the builder runs and gone at the `open`; exit 0; opened once. In the real-builder section the app is in `$L1_APPLICATIONS` | the `--fetch` call moved after the tools; the lock taken after it |
| QT11b | The same, `--fetch` gives 5 | its sentence, then today's path: the tools asked for, exit codes as today, the lock taken once | 5 made a failure |
| QT11c | `release` with no commit, no tools | the tools are asked for and `--fetch` is not called | the installer given a test of its own without the commit |
| QT11d | Under `L1_UPDATE=1`, `--fetch` gives 4 | "Done. The signed 14unch3r is at …", nothing opened, exit 0 | the `open` made unconditional |
| QT11e | TERM to the installer's process group during the fetch (real-builder section) | exit 143, the lock gone, nothing attached | the trap's lock release dropped |

**The three `scripts/test-install.sh`: `common/install-core.sh`.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT23 | (1) A pasted line whose setup brought the signed copy; (2) a signed copy there before and a compiled one in `~/Applications`; (3) a signed copy there before and no compiled one; (4) **the signed copy lies in `~/Applications` and nothing else**; then, each in the state of (2): (5) an install that failed, (6) `--check`, (7) under `L1_UPDATE=1`, (8) an install that ended with the game's exit 5 | one `open` of the signed path, with `installing` gone at that moment, in (1), (2) and (8); 3.6's sentence in (1), in its home-folder form when the copy is there, and "14unch3r opens now" in (2) and (8); no `open` in the others | the `open` put before the lock's release; each half of the rule dropped; `l1s_compiled` made the driver's test (case 4); the test of the exit code dropped; the `--check` test dropped; the `L1_UPDATE` test dropped; each sentence dropped |

**`common/test-update-games.sh`: the installers are recorders that can plant a signed copy.**

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT12 | A compiled copy with an older stamp, and a game whose setup brings the signed copy | the `launcher` stamp gone, the sentence of 3.6, one `open` with `updating` gone at that moment, the compiled copy untouched, exit 0 | the sentence dropped; the `open` dropped; `release_lock` put after the `open` |
| QT12b | A compiled copy with an older stamp and no game; the launcher's installer brings the signed copy and returns 0 | the stamp gone, "14unch3r: installed at …", one `open`, exit 0 | the `l1u_signed_ready` after the installer dropped |
| QT12c | A signed copy there before and no compiled one; a signed copy alone in `~/Applications`; a signed copy there before and a compiled one; the first game's installer runs, a second game is "left as it is" (exit 3) and the copy came with the run; an installer failed (exit 1) | no line and no `open`; none; "14unch3r opens now" and one `open`; 3.6's sentence and one `open`; none | the look before the games dropped; the "compiled copy still there" half dropped; the exit 3 half dropped; the exit 1 test dropped |
| QT12d | The fetch failed everywhere: the installer compiled and returned 0 | "14unch3r: updated.", the stamp at the new version, exit 0, nothing opened | (none new: it holds that QD2 (b) leaves no dead end) |

**`common/test-launcher-window.sh`, QT28:** the question's two strings (QD9) through the window's text mode
(`launcher-window.swift:2563` prints them), equal to 3.6's; mutant: either string left as it is today. (There is
no QT13 and no QT24: the first was the draft's row for the gate, the second was never used.) **`common/test-check-release-move.sh`** runs unchanged and passes, with no line of the gate or
of that suite changed: that is the test of "the gate is untouched".

**Not written as a test, with the reason:** "one update fetches the image at most once" needs the real driver,
real setups and Wine wrappers; QT1b's second run holds that a placed copy is not fetched again, and a failed
fetch is tried once per builder call, each within two minutes, which 3.2 says. A second administrator's account
(the hidden folder renamed away, another owner's leftovers) cannot be made without a second account: QP1b reads
what one account can, and section 5 says the rest.

## 10. Live steps, each on James's word

- **QL1. The MacBook, between the upload of the release's image and the move of `release`,** in this order, so
  that the one Mac with a compiled copy shows each path once:
  1. A game's pasted line with the tag named, **pasted into Terminal** (QP1b ran in Ghostty). Pass: the
     `14unch3r (signed): ` fetch line is printed; macOS asks nothing while it is placed; 14unch3r is in
     `/Applications`, signed, and opens with no question from macOS; it asks about the older copy.
  2. **Keep It** is chosen. Pass: both copies are there. The Desktop shortcut opens the signed copy on this Mac
     already, since its file is the one the Studio's signed copy wrote [QP1b]; a shortcut a setup made on a Mac
     of its own would still open the older one. Then the older copy is opened from `~/Applications` in the
     Finder and its window left open, and the line is run a second time. Pass: it prints no fetch line, says the
     signed copy is used, and ends by opening the signed copy, which does not ask again. **Read there:** what
     that `open` does while the older copy's window is running, which QP1b did not measure.
  3. The plain line of each game is pasted, so that the stamps are on `release` again and the state is not
     `manual` (a tag's line leaves it so).
- **QL2. The update's path, before `release` moves,** in a scratch home on the Studio with `L1_APPLICATIONS` set,
  typed by the session as `launcher-first-install.md`'s LFL steps were (LFD15): `install.sh update <tag>` by its
  pasted form, over stamps written by hand on the tag's line at an older version, which no real install
  produces; the record says so. Run twice: with a game's stamp, and with the launcher's alone. **Not seen there,
  and said in the record:** the old compiled window's own hand-over to the new driver; a real write to
  `/Applications`; the `open` and the signed copy's question after an update; the shortcut.
- **QL2b. The MacBook, after `release` moved:** Update is clicked in the older, compiled window, which step 2
  kept. Pass: the driver runs from the new release, nothing is fetched (the signed copy is there), the update
  ends by opening the signed copy, and the state is `current`. (The older window offers the update only after its
  once-a-day check has seen the new release.) Then 14unch3r is quit, the kept answer is cleared by one typed line
  (`defaults delete local.1launcher.window keptOldCopy`; both copies share that domain), and the signed copy is
  opened, since it asks only at a start: **Move to Trash**. Pass: the
  older copy is in the Trash, and the Desktop shortcut opens the signed copy on the MacBook **and on the
  Studio**. That last line is the complaint this plan started from, and no suite can hold it.
- **QL3. The Studio and the family iMac,** which hold the signed copy: a setup says "the signed copy … is used",
  as today, nothing is fetched and nothing is opened. And the way back, once: `v0.5.0`'s setup on a Mac that
  holds a copy a script placed says the signed copy is used, and that copy later updates itself.

No Mac below macOS 26 runs any of this; the record says so.

## 11. Exit criteria

1. QD1 to QD9 are decided, in James's words, in this file. **Met 2026-12-29** (section 4).
2. The plan carries a dated verdict of `check it` that says build-ready, and its fixes are folded.
3. QP1a and QP1b are recorded. **QP1a: recorded 2026-12-29; QP1b: recorded 2026-12-30** (section 6; of its three open readings one is answered and two are read by QL1).
4. Every row of section 9 passes and every mutant in it was seen red; the mutants of the existing suites that
   QB2 to QB4 aim again were run again; `git diff` shows no line of the gate or its suite changed; and every
   `test-*.sh` that `git ls-files` lists was run on the commit, one at a time, each exit code read (the
   repository has no runner).
5. QL1 and QL2 passed before `release` moved; QL2b and QL3 are recorded after it, and QL2's record names what
   it did not see.
6. The three guides, `cities-skylines-2/CLAUDE.md`, root `CLAUDE.md` and `CHANGELOG.md` say what is true of the
   release, and no header of 3.6 says what the code no longer does.
7. This file has its as-built header.

## 12. The way back

A release that takes the call of 3.2 out again: setups compile as before. A signed copy that a setup put in
Applications stays valid, is found by `l1s_find` (QT25 holds it for `v0.5.0`'s builder), and updates itself;
nothing on a player's Mac has to be undone, and a compiled copy that went to the Trash can be dragged back.

## 13. Not in this plan, and what it leaves

- A package for every account, standard accounts as a tested case, a second administrator's update of a shared
  copy (`launcher-all-accounts.md`; its AP1 comes first, QD7).
- Moving the games' apps or wrappers; removing Apple's Command Line Tools from a game's install.
- The three choices for the Desktop shortcut (QD5). **Left as it is:** with a Desktop kept in iCloud Drive and
  two Macs, a yes on the first Mac writes the one shared shortcut to `/Applications/14unch3r.app`, and it opens
  nothing on the second until that Mac is updated. Before this plan that took a download and a drag; after it,
  it follows from an update. The release note says so.
- The Dock tile of an older copy that went to the Trash.
- `hdiutil attach`, which macOS 27 calls deprecated in favour of `diskutil image attach` [measured 2026-12-29 by
  the check]: the gate, the signed copy's update and this fetch all use it, and all three change together when
  the day comes; with QD2 (b) a fetch that fails for that reason ends in the compile, not in nothing.

## 14. Files

New: `common/signed-get.sh`, `common/test-signed-get.sh`.

Changed: `common/make-launcher-app.sh`, `common/install-launcher.sh`, `common/install-core.sh`,
`common/update-games.sh`, the three `scripts/setup.sh`, the three `scripts/install.sh` (their lists of own
files), `common/launcher-window.swift` (QD9); the suites `common/test-make-launcher-app.sh`,
`common/test-install-launcher.sh`, `common/test-update-games.sh`, `common/test-game-contract.sh`,
`common/test-launcher-window.sh`, `common/test-paths.sh`, the three `scripts/test-setup.sh`, the three
`scripts/test-install.sh`; the three guides, `cities-skylines-2/CLAUDE.md`, root `CLAUDE.md`, `CHANGELOG.md`,
`docs/plans/launcher-first-install.md` (one dated line), `docs/plans/launcher-all-accounts.md` (1.1's last
bullet), `docs/plans/signed-app.md` (3.6).

Read at the build, changed only if they say what is no longer true: `common/mac-inventory.sh` and
`common/make-installer-app.sh`, which each name `Applications/14unch3r` once.

Not changed: `common/check-release-move.sh`, `common/test-check-release-move.sh`, `common/signed-app.sh`,
`install.sh`.

## Review corrections (triple-check 2026-12-29)

Six lenses, each an agent on Fable 5.2 that read the code at `dcc4da5` and edited nothing: architecture,
security, correctness, a build simulation (it wrote the function and the builder's call in a scratch folder, ran
them against a local server, and ran ten existing suites first: all passed), the test plan, and macOS's facts
with the rollout. Verdicts: three "needs rework" (correctness, build simulation, test plan), three "build-ready
with fixes". Every blocker was read against the code by the session before it was taken. The plan above is the
rework; this section says what changed and why.

**Blockers, all taken.**

1. **The gate cannot call `l1s_get`** (correctness, build simulation, test plan, security, architecture): no team
   argument, one sentence where the gate has a line per cause, it places where the gate must not, and a trap that
   would replace the gate's. **Taken another way than the lenses proposed:** they would split the function and
   move the gate onto the shared half, which breaks that suite's pin and seven of its mutants. The gate stays
   untouched and QT18 holds the two equal (3.1). The draft's QB2 and QT13 are gone.
2. **A dead end** (correctness, macOS and rollout; architecture and build simulation as a lesser finding): with
   "never replaces", no compile on failure, and the home's folder for an account that cannot write to
   `/Applications`, a Mac with a compiled copy fails at every update and refuses every install. Taken: QD2's
   recommendation is now (b), and QD8 is new.
3. **No way to write the tests** (test plan, build simulation): how a suite points the fetch at a local server was
   not said, and decides what production code may read. Taken: section 8, the gate suite's way; no variable.
4. **Who opens, and under which lock** (test plan, build simulation, correctness, architecture): 3.3 and QB4 of
   the draft contradicted each other, a setup runs under the installer's lock, and exit 4 could not say "came
   with this run". Taken: 3.4's rule, the `open` in `install-core.sh`'s `on_exit` and in the driver after
   `release_lock`, and a look with `l1s_find` before, in place of a new exit code.
5. **`install-launcher.sh` could not ask the builder for the fetch alone** (build simulation, architecture,
   correctness): two readings of "from a release" could differ, and then the builder would run `xcrun` on a Mac
   without Apple's tools, which raises Apple's box. Taken: `l1s_from_release` once, and `--fetch`.

**Should-fix findings, taken:** the driver's stamp on a Mac with the launcher alone (3.4, QT12b); the placing's
race, its inode test, the cleanup from inside the hidden folder, the sweep of leftovers, the refusals of root
and of a lone `L1_CODESIGN` (3.1, section 5); `--tlsv1.2`, `-noautoopen`, the mounted app tested before anything
is written; `~/Applications` made when absent; `--name` and a named `--dest` fetch nothing; the fetch's lines
shown by the two setups that capture output; the lock taken before the launcher's fetch; QP2 answered and QL2
designed around it; QL1's put-back; the wrong evidence cite (SL1b showed a compiled copy rebuilt, not retired:
section 2 now cites SL3); the guides' lines by file; the files list; headers that would become false; section
5's two sentences that claimed more than was measured; the words of 3.6; the release note for players with a
compiled copy; QD9.

**Findings not taken, with the reason.**
- *A new exit code for "fetched and placed"* (architecture): the callers' own look before the call says the same
  and adds no code path.
- *A `rename(2)` through `/usr/bin/perl`, or `mv -h`* (security): neither is established on macOS 14, and Apple
  does not promise perl. The inode test afterwards is used instead, and the limit is said.
- *"One update fetches the image at most once", as a test* (test plan): section 9 says why not.
- *A time limit on `hdiutil` and `ditto`, as the window's update has* (security): bash has no timeout tool on a
  Mac without Apple's tools; the image is tested before it is attached. Left, and said here.

**What the lenses established that the draft did not know** is marked in the text as measured or documented "by
the check". Two things stay open for the probes: what macOS does when Terminal writes into `/Applications`
(QP1b), and why the MacBook's Get Info showed another path than the shortcut stores (QP1b's first reading).

### Second-pass re-check (2026-12-29, fitted)

One agent on Fable 5.2 read the rework against the code and against itself, measured four of its mechanisms in a
scratch folder (a function body as a subshell under bash 3.2.57; `mv` of a folder onto a free name, a folder, a
link and a dangling link; `rmdir` of the folder the shell stands in; `curl` with a body over the limit and no
length), and edited nothing. Verdict: **build-ready-with-fixes**: every cite of sections 2, 3, 5, 6 and 8 held but
the ones below, the design's shape stands, and three blockers were each a sentence or a row. All are folded above.

1. **[blocker] "A compiled copy of the builder's own" had no definition,** and the two tests of today both take a
   signed copy in the home's folder for one, so under QD1 (a) every install and update would have opened 14unch3r
   for ever. Folded: `l1s_compiled` (3.1), read by the builder, `install-core.sh` and the driver; QT27, and a case
   each in QT23 and QT12c.
2. **[blocker] `l1s_get` could not tell "this folder cannot be written to" from any other failure,** and made the
   hidden folder only after the fetch. Folded: the hidden folder is step 4, before the fetch, and its failure is
   return 2, for which the builder tries the home's folder (3.2); QT6d, QT26.
3. **[blocker] Four mutants could not be seen red.** Folded: QT1b and QT1c assert that no `fetching` line is
   printed; QT19b is the deterministic row and QT19 holds the claim only; QT8 goes by each cause's own sentence,
   tests `curl`'s exit (the rework's sentence "a server that sends no length passes `--max-filesize`" was false on
   this Mac) and says the size check has no mutant; QT6b's parenthesis is corrected.
4. **Should-fix, folded:** a signal to the caller alone does not stop the fetch (3.1, QT9, QT11e); which ends
   open, for each of the three scripts (3.4); which line is printed in which case (3.4); QL2b's order, since the
   question is asked only at a start of the app; QT23's last cases given their state; `--fetch` in QD8's case.
5. **Minor, folded:** the cite for where a game's setup is called; `own_app`'s lines; the suite's lines for the
   release-with-commit case; mutants 14 to 20 named; QT7b's `--dest`; the captured lines for exits 0 and 4 only;
   QD9's two strings whole; a link to another volume in step 10; the installer's header lines; rows for step 1,
   for `--fetch` with another option, for the question's words and for a missing `updates.sh`; the plan files in
   QB6; how `l1s_from_release` finds the changelog (its argument); `l1u_signed_ready`'s other answers in the
   driver; where `install-core.sh` takes its note and where its `open` stands; that the rule holds from a
   checkout; QT22's strings; the scratch folder each case sets under the suites' export; the `open` stand-ins.

Nothing of pass 2 was left out.

**Left behind by the check:** one copy of the signed app, `gone.app`, which a measurement of the macOS lens moved
to the Trash by itself; a session cannot empty the Trash.

## Review log

Key paths: `common/make-launcher-app.sh`, `common/signed-app.sh`, `common/install-launcher.sh`,
`common/install-core.sh`, `common/update-games.sh`, `common/check-release-move.sh`,
`common/launcher-window.swift` (`place`, `canReplace`, `oldCopy`, `retire`, `askAboutOldCopy`), the three
`scripts/setup.sh`, the three `scripts/install.sh`, `install.sh`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-29 | draft | none | written from the code read that day | Fable 5.2 | `7e0fd36` | not checked |
| 2026-12-29 | 1, full | architecture, security, correctness, build simulation, test plan, macOS facts and rollout | six agents, read-only; the build simulation and two others measured in scratch folders; every blocker read against the code by the session | Fable 5.2 | `dcc4da5` | needs-rework; reworked the same day |
| 2026-12-29 | 2, fitted | the rework against the code and against itself | one agent, read-only, four mechanisms measured in a scratch folder; its three blockers read against the code by the session | Fable 5.2 | `dcc4da5` | build-ready-with-fixes, folded |
| 2026-12-29 | probe QP1a | none: a run, not a review | 3.1 as a scratch script on the Studio, one real fetch; its one finding (the sweep of a killed run's download folder) folded into 3.1 and QT16, not re-read by a reviewer | Fable 5.2 | `98e7889` | passed |
| 2026-12-30 | probe QP1b | none: a run, not a review | the same steps as one script on the MacBook, in the real `/Applications`, run by James; nothing folded from it yet | Fable 5.2 | `e9e7a63` | ran: the placing worked and macOS asked nothing; the script left the `launcher` stamp removed, which James put back by one typed line; its findings folded 2026-12-30 into 3.5, 5 and QL1 by the session, not re-read by a reviewer |
