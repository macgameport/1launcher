# One 14unch3r, the signed one, in the Mac's Applications folder

**Status: drafted 2026-12-29; not checked, and no code is written from it before `check it`. Its decisions QD1 to QD7
are open, each with a recommendation.** James asked for it on 2026-12-29, after the MacBook showed a dead Desktop
shortcut and no 14unch3r in the Applications folder Finder's sidebar opens ("we have to relocate the main app rther
than leave it in the user apps folder"; then, to the three choices recorded in `signed-app.md`, 3.6: "Write that
plan", which is choice 1 there). Tracking issue: none yet; one is opened on his word.

Facts are marked **[record]** (a file of this repository, read on 2026-12-29 at `7e0fd36`), **[measured]** (a run,
with its date) or **[inferred, not measured]**.

## 1. What it is

Today a Mac gets 14unch3r in one of two ways. The download from the release page is signed and notarized and is
dragged into `/Applications`. Every other way (a game's pasted line, `install.sh launcher`, an update on a Mac with
no signed copy) compiles a copy on the Mac and puts it in `~/Applications`, the Applications folder inside the
player's home folder, which Finder's sidebar does not open. So a player has two kinds of 14unch3r in two places,
and which one they have depends on how they came in.

After this plan there is one kind. **A setup from a release no longer compiles 14unch3r: where no signed copy is on
the Mac it fetches that release's `14unch3r.dmg`, tests it as the release gate does, and puts the app in
`/Applications`.** A copy already there is used as it is, as today. The compiled copies of people who have one are
retired by the signed copy's own question, which is built. A checkout, and a ref that is no release, keep the
compile, because no image exists for such a commit (QD6).

**What it does not change:** the games' own apps and their Wine wrappers stay in `~/Applications` (QD4); the
download and the drag stay as the guides give them; the signed copy's own update (`signed-app.md`, 3.5) is
untouched; no published name or address changes (section 7).

**What it also mends.** The Desktop shortcut then names the same path on every Mac set up from a release, so a
Desktop kept in iCloud Drive no longer carries a shortcut that works on one Mac and not on the other
(`signed-app.md`, 3.6, "Seen on 2026-12-29"). And `install.sh launcher` from a release needs neither Apple's
Command Line Tools nor a compile.

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| The builder compiles into `~/Applications` by default (`DEST`). For that place, when `l1s_find` finds a signed copy, it prints where and exits 4, "nothing was built" | `common/make-launcher-app.sh:37`, `:90-97` | The one point every caller passes through. A fetch placed here reaches the three setups and the launcher's installer with exit 4, which each already handles |
| `l1s_find` looks at `${L1_APPLICATIONS:-/Applications}/14unch3r.app`, then at `~/Applications/14unch3r.app`, and tests the bundle against the team's requirement | `common/signed-app.sh:74-81` | A signed copy put in either place by a script is found from then on, by every account's scripts for the first place |
| Each game's setup runs the builder and reads its exit: 0 "built" and the launcher's stamp; 4 "the signed copy at … is used", no stamp, and `l1u_signed_ready` removes an old `launcher` stamp; anything else "not built" | `cities-skylines-2/scripts/setup.sh:587-601`, `surviving-mars-relaunched/scripts/setup.sh:293-300`, `surviving-the-aftermath/scripts/setup.sh:277-284` | Unchanged for exit 4. A fetch that failed needs its own exit code and line (3.4) |
| The launcher's installer: refusals, then `l1s_find` and `use_signed` (says where, opens it unless under an update, exit 0); else Apple's tools are asked for and waited for, the compiler is checked, the builder runs, the stamp is written, and `~/Applications/14unch3r.app` is opened | `common/install-launcher.sh:105-111`, `:129`, `:175-194` | On a release line the fetch comes before Apple's tools are asked for, so they are never asked for there |
| The update's driver: with a signed copy, `the_signed` (no build; says when it is behind); with a compiled copy whose stamp is older, it runs the launcher's installer | `common/update-games.sh:173-212` | The games' setups run first, so the first of them brings the signed copy and `the_signed` is what the driver then runs |
| The release gate's sixth question fetches a tag's image with `curl` (HTTPS only, at most five redirects, 50 MB), tests the image's signature, attaches it read-only, tests that the app in it is signed for the team and notarized, and that its version and commit are the tag's | `common/check-release-move.sh:104-127`; `l1s_check_image`, `l1s_notarized`, `l1s_version` in `common/signed-app.sh` | The fetch and the tests of this plan exist as shell and are run at every release. They move into one function that the gate and the new step both call |
| The root `install.sh` exports `L1_FETCHED_REF` and `L1_FETCHED_COMMIT` after a fetch; from a checkout nothing is fetched | `install.sh:163-187` | How a script knows it runs from a release (3.2) |
| `/Applications` is `drwxrwxr-x root admin`: an administrator's account writes there with no password, no other account does | [measured 2026-12-29, the Studio; `launcher-all-accounts.md`, 1.3] | QD1 |
| A signed copy counts as installed in `/Applications` or in the home's Applications, by its real path | `place(of:)`, `common/launcher-window.swift:417` | A signed copy in `~/Applications` installs and updates like one in `/Applications` |
| It can update itself in place only when the running account owns the bundle and can write to its folder | `canReplace()`, `:504` | A copy a script puts there is owned by the account that ran the script, as after a drag [inferred, not measured: QP1] |
| An installed signed copy that finds a compiled `~/Applications/14unch3r.app` asks once per version whether it may go to the Trash; on a yes it moves it and, when the Desktop shortcut opened that copy, writes the shortcut over to open itself | `oldCopy`, `retire`, `:517`, `:543`; SP4 and SL1b passed | The retirement of compiled copies is built and tested. This plan only has to bring the player to the signed copy's first open |
| The window quits itself when it hands an install or an update to Terminal | `install`, `:2872-2884`; the update's hand-over, `:3110-3120` | When a setup or an update ends, no 14unch3r is running, so the signed copy can be opened then |
| A file `curl` fetched carries no quarantine mark | `signed-app.md`, 3.5 [measured there] | The copy opens with no question from macOS, and the script's test is the only one it gets (section 5) |
| The guides give the window's place as `~/Applications/14unch3r.app`, and remove it with `rm -rf` of that path, with a sentence for a copy in `/Applications` | `surviving-mars-relaunched/INSTALL.md:167`, `:272-280`; the other two guides likewise [the other two not read for this draft: the check reads them] | They change with the release (3.6) |

## 3. Design

### 3.1 One new function, in one new file

`common/signed-get.sh`, sourced after `common/signed-app.sh`:

- **`l1s_get <tag> <commit> <folder>`** fetches `https://github.com/macgameport/1launcher/releases/download/<tag>/14unch3r.dmg`
  (the published form, `signed-app.md` 3.8) into a new folder only the account can read, with the gate's `curl`
  options; accepts only an answer of 200 and a file under 50 MB; tests the image (`l1s_check_image`); attaches it
  read-only, not browsable, at a mount point inside that folder; takes only an item named `14unch3r.app` that is a
  real folder; copies it with `/usr/bin/ditto` into a new hidden folder inside `<folder>`, mode 700; **tests that
  copy**, not the mounted one: `l1s_notarized`, its version equal to `<tag>` and its commit equal to `<commit>`
  (`l1s_version`), and its `LSMinimumSystemVersion` not above this macOS; renames it to `<folder>/14unch3r.app`
  only if nothing has that name; tests it once more at its final path; prints the path. Every way out, a signal
  among them, detaches the image and removes the two folders it made. It prints one sentence when it fails and
  returns 1; it never asks anything and never runs as root.
- **It never replaces anything.** A `14unch3r.app` already in `<folder>` that passes `l1s_check` is not its
  business (the caller found it with `l1s_find` first). Anything else by that name is left as it is, and the
  sentence says so: "Something named 14unch3r is in Applications and is not the signed one; it was left as it is."
- **The release gate calls the same fetch and tests** (its sixth question keeps its words and its verdicts), so the
  code a player's Mac runs is the code every release is checked with.

### 3.2 When it is called: a setup from a release

The builder is the caller, at the place where it looks for a signed copy today (`common/make-launcher-app.sh:95`),
and only for the usual place. With no signed copy found:

- **From a release:** `L1_FETCHED_REF` is `release` or a tag of the form `v<a>.<b>.<c>`, `L1_FETCHED_COMMIT` is 40
  hex digits, and the tree's own version (`bash common/updates.sh --version-of CHANGELOG.md`) is a tag. Then
  `l1s_get <that version> <that commit> <place>` runs, and on success the builder ends as it does today for a
  signed copy: its line, exit 4. The image exists whenever this is reached from `release`, because `release`
  moves only after the gate's sixth question found it.
- **From anything else** (a checkout, `main`, another ref): the compile, as today, into `~/Applications` (QD6).

**The place** is `${L1_APPLICATIONS:-/Applications}` when the account can write there, and `~/Applications`
otherwise, with one line that says why (QD1). `l1s_find` looks in both, in that order.

**`--release` and `--dest` builds are untouched:** the Studio builds the next release's app as it does now.

### 3.3 The launcher's installer and the update's driver

- **`common/install-launcher.sh`:** after its refusals and its look at the locks, and after `l1s_find` found
  nothing, a run from a release calls the builder at once, before Apple's tools are asked for; exit 4 leads to
  `use_signed`, as today. Its path, its call with no argument and its exit codes do not change (the contract of
  `launcher-first-install.md`, section 9). From a checkout it asks for the tools and compiles, as today.
- **`common/update-games.sh`:** nothing to change in `the_launcher`. The first game's setup brings the signed copy,
  the later ones find it, and `the_signed` removes the old `launcher` stamp. New: when the signed copy was not
  there before the update and is there after it, the closing block says "14unch3r is now in your Applications
  folder. Open it from there." and, after the locks are let go, the driver opens it (QD3). Its first open asks
  about the older copy and mends the Desktop shortcut.
- **An install by a pasted line** already ends with the game's own closing lines, which name 14unch3r. Where the
  signed copy came with this run, the setup's line says where it is, and the installer opens it at its end, as the
  launcher's installer does today (QD3).

### 3.4 When the fetch fails

No copy is compiled in its place (QD2). The builder exits with a new code, **5**, and one sentence from `l1s_get`.
Each setup prints "14unch3r: not installed (the game's own app does not need it):", that sentence, and "Download it
from https://github.com/macgameport/1launcher/releases/latest". It is not a problem for the setup's exit code, as
"not built" is not today. The launcher's installer answers its exit 1, "failed, and said", with the same two
lines. A compiled copy that is already on the Mac stays and works as before; its stamp is left, so its window goes
on offering the update, which is true.

### 3.5 Compiled copies that exist

Nothing new is built for them. On a Mac with a compiled copy, the first setup or update from the release that
carries this plan puts the signed copy beside it, in the other folder, and opens it (3.3). The signed copy asks
whether the older one may go to the Trash, and mends the shortcut (`signed-app.md`, 3.6). Until the player says
yes there are two, as there are today for anyone who dragged the signed copy in; a no is kept for that version.

### 3.6 Words

- **The three guides:** the table's row for the window names `/Applications/14unch3r.app` ("or the Applications
  folder in your home folder, where your account may not write to the first"); the uninstall section moves
  14unch3r to the Trash in the Finder and drops the `rm -rf` of the old path, keeping one sentence for a copy an
  older version compiled. The guides change in the release's own commit, since `common/games.tsv` points at them
  on `main`.
- **Root `CLAUDE.md`:** the sentence that allows a signed copy "a player drags to `/Applications/14unch3r.app`"
  gains "or a setup from a release puts there". James's word of 2026-12-29 is the say-so; the line is changed in
  the commit that builds 3.1.
- **`CHANGELOG.md`:** one bold sentence: 14unch3r is now installed in the Applications folder, signed, and an
  older copy built on the Mac is offered for the Trash at its first open.

## 4. Decisions (all open; each has a recommendation)

| # | Question | Recommended |
|---|---|---|
| QD1 | An account that may not write to `/Applications` | **(a)** the signed copy goes to its own `~/Applications`, with a line saying why. (b) the setup stops and asks for the Mac's administrator. Standard accounts are not tested, by James's word of 2026-12-17; (a) is read from the code only |
| QD2 | The fetch failed | **(a)** no 14unch3r, the sentence and the release page. (b) compile one as today, which keeps two kinds on players' Macs |
| QD3 | The older compiled copy | **(a)** left to the signed copy's own question; the scripts open the signed copy at the end of the install or update that brought it. (b) the scripts move it to the Trash themselves, which needs the shortcut mended from a script too, and a question from macOS about the Desktop during an install |
| QD4 | The games' apps and wrappers | **stay in `~/Applications`:** each belongs to one account and its Steam (`wrapper-modes.md`), and a wrapper is closed to the Mac's other accounts on purpose |
| QD5 | The three choices for the shortcut recorded in `signed-app.md`, 3.6 | **none of them now:** this plan makes the path the same on every Mac set up from a release. Looked at again after QL1 |
| QD6 | A checkout, and a ref that is no release | **keep the compile into `~/Applications`:** no image exists for such a commit, and a live step from `main` needs the window of `main` |
| QD7 | Its release | **its own, after the release that carries Surviving the Aftermath,** so that game does not wait for this plan's check and build |

## 5. What is trusted, and what is not

- **The trust is today's.** The script that fetches and tests is itself fetched from the branch `release` and run
  unsigned, as every installer is. Whoever controls that branch already controls what a setup does on a Mac
  (`signed-app.md`, section 1). The tests guard against a wrong or damaged file at the release's address, not
  against a changed installer.
- **The requirement is evaluated, never compared as text** (`codesign -R`, as in `signed-app.sh`), with the team
  from the fetched tree's own `common/signed-app.sh`.
- **The copy is tested, not the image's content:** between the test and the rename nothing else can write into the
  hidden folder, which is the account's own and mode 700. The rename is refused when the name is taken.
- **No quarantine mark, so no question from macOS at the first open.** That is the same for the signed copy's own
  update today. The notarization test asks Apple over the network; with no answer the fetch fails (3.4).
- **Nothing is written as root, and nothing asks for a password.**
- **Whether macOS asks anything when Terminal's shell puts a new app into `/Applications`** (the App Management
  permission is about changing other apps' bundles) is not known [inferred, not measured: QP1].

## 6. Probes, each on James's word

- **QP1, on the Studio, in a scratch folder given as `L1_APPLICATIONS`, and then once for real on the MacBook as
  QL1's first half:** `l1s_get v0.5.0 <its commit> <folder>` written as a scratch script from the gate's lines.
  Read: the owner, group and mode of the copy and whether they are the same throughout; `xattr` names (no
  quarantine); `l1s_notarized` at the final path; whether `open` brings any question from macOS; whether the
  window then says it can replace itself (`canReplace()` through its text mode, as SP3 read it). The scratch folder
  and the copy go to the Trash once the result is written down.
- **QP2, read at the check, no run:** whether `install.sh update` takes a tag as its ref (its header says each of
  the two words "takes a ref"), so that QL2 can be run before `release` moves.

## 7. Published names

Nothing published changes. The image's name and address, the identifier, the team, `install.sh launcher` and
`install.sh update`, the path and exit codes of `common/install-launcher.sh`, and the stamps' form stay as they
are. **New, and published from the release that carries this:** the builder's exit code 5 is read by setups of
that version only (a setup and its builder always come from one tree), so it is no contract between versions.
`common/signed-get.sh` is read only from the tree it lies in.

## 8. Build steps, in order

- **QB1.** `common/signed-get.sh` with `l1s_get`, and `common/test-signed-get.sh` (QT1 to QT9).
- **QB2.** `common/check-release-move.sh`'s sixth question calls it; `common/test-check-release-move.sh` holds its
  words and verdicts unchanged.
- **QB3.** The builder: the call of 3.2 and exit 5; `common/test-make-launcher-app.sh`.
- **QB4.** The three setups: the line for exit 5, and the line and the `open` for a copy that came with this run;
  `common/test-game-contract.sh` and `common/test-launcher-builders.sh` hold the three equal.
- **QB5.** `common/install-launcher.sh` and `common/update-games.sh` (3.3), with their suites.
- **QB6.** The guides, root `CLAUDE.md`'s sentence and `CHANGELOG.md`, in the release's commit.

Every suite that runs one of these scripts sets `L1_APPLICATIONS` already (`common/test-paths.sh` checks it); the
new suite serves its images from a local server, as `common/test-launcher-replace.sh` does, and reaches no host.

## 9. Tests

Each is an outcome on disk in a scratch home, and each names the change to the source that must turn it red; at
the build every one is applied and seen red, then restored.

| # | Test | Passes when | Mutant that must fail it |
|---|---|---|---|
| QT1 | From a release, nothing on the Mac | the app is at `$L1_APPLICATIONS/14unch3r.app`, the builder exits 4, the compiler's stub was never run, nothing is in `~/Applications` | the call of 3.2 removed |
| QT2 | The image is not signed for the team | nothing in Applications, the sentence, no folder left, nothing attached | `l1s_check_image` dropped |
| QT3 | The app's version, or its commit, is another | refused, each with its sentence | each comparison dropped, one at a time |
| QT4 | The app is not notarized | refused | `l1s_notarized` replaced by `l1s_check` |
| QT5 | An unsigned `14unch3r.app` is already in Applications | it is byte for byte as before, and the sentence | the "nothing has that name" test dropped |
| QT6 | Applications cannot be written to | the app is in `~/Applications`, with the line | the test of writability dropped |
| QT7 | A checkout, and the ref `main` | the compiled copy in `~/Applications`, and the server saw no request | the release test made always true |
| QT8 | GitHub answers 404; no answer; a file over 50 MB | the sentence for each, exit 5, nothing left | `--max-filesize` and the size check dropped; the 200 test dropped |
| QT9 | The script is stopped while the image is attached | nothing attached, both folders gone | the trap's detach dropped |
| QT10 | Each game's setup, after exit 5 and after a copy that came with the run | its two lines; no `launcher` stamp after a signed copy; its exit code as without the window | the setup's case for 5 dropped |
| QT11 | `install-launcher.sh` from a release on a Mac whose `xcode-select` answers no | Apple's box is not asked for, the app is in Applications, exit 0, it is opened once | the order of 3.3 undone |
| QT12 | An update on a Mac with a compiled copy and an older stamp | the signed copy in Applications, the stamp gone, the closing sentence, opened once after the locks are let go; the compiled copy untouched | the driver's sentence and `open` dropped |
| QT13 | The gate's sixth question | its lines and verdicts as before, for a good image and for each bad one | (its own suite's mutants) |

## 10. Live steps, each on James's word

- **QL1. The MacBook, between the upload of the release's image and the move of `release`:** a game's pasted line
  with the tag named. Pass: 14unch3r is in `/Applications`, signed, and opens with no question from macOS; it asks
  about the older copy, and on a yes that one is in the Trash and the Desktop shortcut opens the signed copy on the
  MacBook **and still on the Studio**; a second run of the line says the signed copy is used and fetches nothing.
- **QL2. The update's path.** No Mac of James's will hold a compiled copy after QL1, so the path "Update in an old
  compiled window" is run in a scratch home on the Studio with `L1_APPLICATIONS` set, typed by the session, as
  `launcher-first-install.md`'s LFL steps were (LFD15). It is said plainly in the record that no real Mac ran it.
- **QL3. The Studio and the family iMac,** which hold the signed copy: a setup says "the signed copy … is used",
  as today, and nothing is fetched. On the iMac it rides `launcher-all-accounts.md`'s AP1.

## 11. Exit criteria

1. QD1 to QD7 are decided, in James's words, in this file.
2. The plan carries a dated verdict of `check it`, and its fixes are folded.
3. QP1 is recorded.
4. QT1 to QT13 pass, every mutant was seen red, and every test file of the repository passes on the commit.
5. QL1 passed before `release` moved; QL2 and QL3 are recorded.
6. The three guides, root `CLAUDE.md` and `CHANGELOG.md` say what is true of the release.
7. This file has its as-built header.

## 12. The way back

A release that takes the call of 3.2 out again: setups compile as before. A signed copy that a setup put in
Applications stays valid, is found by `l1s_find`, and updates itself; nothing on a player's Mac has to be undone,
and a compiled copy that went to the Trash can be dragged back.

## 13. Not in this plan

A package for every account, standard accounts as a tested case, a second administrator's update
(`launcher-all-accounts.md`); moving the games' apps or wrappers; removing Apple's Command Line Tools from a game's
install; the three choices for the Desktop shortcut (QD5).

## 14. Files

New: `common/signed-get.sh`, `common/test-signed-get.sh`. Changed: `common/make-launcher-app.sh`,
`common/check-release-move.sh`, `common/install-launcher.sh`, `common/update-games.sh`, the three
`scripts/setup.sh`, their suites, `common/test-game-contract.sh`, `common/test-launcher-builders.sh`, the three
guides, root `CLAUDE.md`, `CHANGELOG.md`.

## Review log

Key paths: `common/make-launcher-app.sh`, `common/signed-app.sh`, `common/install-launcher.sh`,
`common/update-games.sh`, `common/check-release-move.sh`, `common/launcher-window.swift` (`place`, `canReplace`,
`oldCopy`, `retire`), the three `scripts/setup.sh`, `install.sh`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-29 | draft | none | written from the code read that day | Fable 5.2 | `7e0fd36` | not checked |
