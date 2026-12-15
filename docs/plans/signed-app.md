# A ready-built, signed 14unch3r: download, drag into Applications, open

> **Status: drafted 2026-12-14 on James's word ("Write the plan"), not checked.** Nothing is built from it before
> `check it` has passed it, and nothing is signed before James has made the certificate and said yes to the first
> signing. Written on Opus 5.5 on James's word ("Opus") after the Fable agent that was briefed for it stopped at its
> usage limit with nothing written; under his rule for plans it gets a Fable re-read before or with its check.
> Code is cited by file and function name as it stands at `main` `d3f9708`. Facts are marked **[record]** (a file of
> this repository, or a page of Apple's read on 2026-12-14), **[measured]** (a command run on the Studio on
> 2026-12-14) and **[inferred, not measured]**. Decisions carry the prefix SA, probes SP, build steps SB, tests ST and
> live steps SL. **SA1 decided 2026-12-14: the organisation's team signs** (James: "Organization"); SA2 to SA10 open. The Developer ID Application certificate is in the Studio's keychain since 2026-12-14 (section 2).

This is the "signed-app plan" that three places wait for: LFD2 in `docs/plans/launcher-first-install.md` (14unch3r
"compiled on the player's Mac until we are a registered developer"), the root `README.md`'s roadmap item "A
ready-built, signed 14unch3r", and `docs/plans/launcher-all-accounts.md`, whose section 2 (N1 to N9) lists what it
needs of this plan. Section 4 answers those nine one by one.

## 0. What James asked for (2026-12-14)

"How easy would it be to make the software install drag and drop now that I am an apple developer", and, after the
answer (signing is about a day; fitting it to how this project installs and updates is a plan), "Write the plan".

## 1. What it is, and what decides it

A player opens the project's release page, downloads one file, `14unch3r.dmg`, opens it, drags 14unch3r into
Applications and opens it. macOS asks once whether to open an app downloaded from the internet, and the window opens
with every game of the table as a tile: grey for a game that is not set up, as today. A click on a grey tile starts
that game's install in a Terminal window, exactly as today's window does. Nothing is typed and nothing is compiled
before the first window.

It is the smallest change that makes that true:

- **The window is today's program,** compiled from `common/launcher-window.swift` at a release's tag, signed with a
  Developer ID, notarized, and put in a disk image. No second program is written.
- **The games' installs are today's.** The window hands the game's published line to Terminal (`updates.sh
  --install`, `docs/plans/launcher-first-install.md` 3.8); everything after it is fetched by `curl` and carries no
  quarantine mark, as now.
- **The pasted line stays.** `install.sh launcher` and each game's line keep working for anyone who prefers them, and
  for a Mac with an Intel processor (SA7).

**What decides is the ease check (SL2):** someone who is not James installs 14unch3r from the release page alone, on
an account that never held the project, with nothing typed, and starts a game's install from the window. A download
that passes every test and fails this is not linked from the guides.

**What it saves, said plainly.** It removes the wait before the first window: today Apple's Command Line Tools (a box
from Apple, then a download of ten minutes or more, `common/tools.sh`) and a compile (27 s cold, 4 s warm on the
Studio, `launcher-first-install.md` LP1). **It does not remove Apple's tools from a game's install.** Every game still
needs them: Cities: Skylines II for `python3`, which runs its patches (`TOOLS_PART=python3`,
`cities-skylines-2/scripts/install.sh`), Surviving Mars for `nm`, which its engine swap uses (`TOOLS_PART=nm`,
`surviving-mars-relaunched/scripts/install.sh`), and both compile `common/launch-progress.swift` at setup. So with a
signed window, Apple's box moves from before the first window to the first game's install. [record] Removing it from
the games is out of scope (section 11).

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| 14unch3r is compiled on the Mac into `~/Applications/14unch3r.app`, signed ad hoc by the linker, with no quarantine | `common/make-launcher-app.sh`; LP1 in `launcher-first-install.md` | A downloaded copy carries the quarantine mark, so it must be Developer ID signed and notarized to open with one question and not Open Anyway (SF6's stranding, `docs/plans/shared-installer.md` section 9) |
| Its `Info.plist` is written by a heredoc: identifier `local.1launcher.window`, `CFBundleVersion` the constant `1.0`, `LSMinimumSystemVersion` 14.0; then `plutil` adds the name, the icon and, when the update tool is deployed, `L1UpdateDir` | `make-launcher-app.sh`, after the icon | A signed app cannot be written after signing (N1), so `L1UpdateDir` cannot be how a signed window finds its folder (3.2). It has no version a script can read (N2) |
| `own_app` replaces only an app that is a real folder, has no `Contents/SharedSupport` and carries the identifier | `make-launcher-app.sh`, `own_app` | A signed copy with the same identifier passes this test, so a game's setup would compile over it, or beside it in another folder (3.6) |
| Every game's setup runs the builder: Surviving Mars beside its own app, Cities: Skylines II into `~/Applications`; the update's driver runs `install-launcher.sh` when 14unch3r's stamp is older than the fetch | `surviving-mars-relaunched/scripts/setup.sh` (the step "14unch3r, beside the game's app"); `cities-skylines-2/scripts/setup.sh` (`WINDOW_BUILDER`); `common/update-games.sh`, `the_launcher` | Each must leave a signed copy alone (SB4) |
| `launcher_app` tests `~/Applications/14unch3r.app` by path | `update-games.sh`, `launcher_app` | A copy in `/Applications` is not seen (3.6) |
| `install-launcher.sh` ends by opening `~/Applications/14unch3r.app` | its step 8 | With a signed copy installed it should open that one and build nothing (N9, SB7) |
| The window lists the apps in `~/Applications` and in its own folder | `launcher-window.swift`, `windowFolders` | A copy in `/Applications` still lists the games in the account's `~/Applications`. [record] |
| It reads its games table from its own bundle, `Contents/Resources/games.tsv` | `launcher-window.swift`, `gamesTable` | Unchanged: the image's copy carries the release's table |
| Its update folder is `--update-dir` or `L1UpdateDir`; its tool is `updates.sh` in that folder, a regular file; with no tool it has no update parts **and no installs**: `install(_:)` returns at `guard let tool` | `updateKey`, `updateTool`, `let tool = updateFolder.flatMap(updateTool)`, `install(_:)` | A dragged copy on a Mac where no setup ever ran has no deployed tool, so a click on a grey tile would do nothing. It must carry its own tool (N5, 3.2) |
| The tool is run with `L1_UPDATE_DIR` set to **the tool's own folder** | `askUpdate` | With the tool inside the bundle that would be the bundle's `Resources`: the tool would write its record into the signed app. 3.2 sets the folder apart from the tool |
| `updates.sh`'s options and output lines are a contract between versions: a later version may add an option or a field at the end, never change or remove one | `common/updates.sh`, header | 3.3 adds one option |
| The launcher's stamp is `<data root>/_update/launcher`, the same form as a game's (line, version, commit, time), written by `l1u_stamp_launcher` after a build | `updates.sh`; `install-launcher.sh` step 7; both setups' `launcher_stamp` | A signed copy needs a stamp written without a build (3.3) |
| An installer app for a release page exists as a builder, unsigned and never released | `common/make-installer-app.sh`; `installer-<n>` tags in the root `CLAUDE.md` | Its address rules (a tag never moved) are a precedent for 3.8. It is not replaced by this plan |
| `release` moves only to a `v` tag's commit, after `common/check-release-move.sh` and on James's word; a `v` tag and an `installer-*` tag can be neither moved nor deleted (rulesets) | root `CLAUDE.md`, "Published addresses" and "Releases" | The image's address is a new published thing (3.8) |
| The Studio has full Xcode (`xcode-select -p` is Xcode's folder), with `notarytool` and `stapler`; `security find-identity -v -p codesigning` lists two Apple Development identities and **no Developer ID Application identity** | the Studio, 2026-12-14 | [measured] The certificate is the first thing missing, and only the account holder can make it. **Later the same day James added the certificates** ("certificates have been added to the keychains"): the same command then listed one valid Developer ID Application identity beside the two Apple Development ones [measured]; `security find-identity -v` listed no Developer ID Installer identity, which this plan does not need (SA2). James made the notary profile (3.7) the same day; `xcrun notarytool history` with it answered, with no submission yet [measured]. Its name, like the identity's, is given at run time and is not written here |

## 3. Design

### 3.1 The bundle

The same layout as today's, built by a new tool from a clean copy of a tag (3.7), so that nothing of a working tree
reaches it:

| In the bundle | From | Notes |
|---|---|---|
| `Contents/MacOS/launcher-window` | `common/launcher-window.swift`, compiled with `-target arm64-apple-macos14` | The only code. Signed with the hardened runtime and a secure timestamp; no entitlements unless SP4 finds one is needed |
| `Contents/Resources/games.tsv` | `common/games.tsv` | As today |
| `Contents/Resources/updates.sh` | `common/updates.sh` | New (N5). Run with `/bin/bash`; a resource, sealed by the signature |
| `Contents/Resources/14unch3r.icns` | drawn by the program, as today | As today |
| `Contents/Info.plist` | the builder's heredoc | As today, plus `CFBundleShortVersionString` (the tag without its `v`) and `L1Commit` (the tag's commit, 40 hex digits), `CFBundleVersion` the same number as the short version; never `L1UpdateDir` |

**The identifier stays `local.1launcher.window`** (SA4's recommendation). Apple does not register an identifier for
Developer ID signing **[record, from Apple's documentation; not measured]**, the preference file
`~/Library/Preferences/local.1launcher.window.plist` (the last game started) carries over, and the scripts that test
for 14unch3r keep one identifier. The cost is that two copies, one compiled and one signed, can exist under one
identifier; 3.6 keeps that from lasting.

### 3.2 The update folder and the tool, without `L1UpdateDir`

The window decides in this order, once at start:

1. `--update-dir <dir>` (tests and text modes), as today.
2. `L1UpdateDir` in its own `Info.plist`, as today. Only a compiled copy has it.
3. **The fixed folder:** `$HOME/Library/Application Support/1launcher/_update`, the value `common/paths.sh` gives
   `L1_UPDATE_DIR` when no root is set. `HOME` is read as `windowFolders` reads it. This is the rule of `paths.sh`
   written a second time, in Swift; ST1 holds the two equal by running both.

And the tool, in this order:

1. **A signed copy uses its own `Contents/Resources/updates.sh`, always** (as `launcher-all-accounts.md` 3.2 also
   asks). So the signed window and its tool are always of one version, and a deployed tool of an older or newer
   version is never run by it.
2. A compiled copy uses `<folder>/updates.sh`, as today.

"Signed" means here: the bundle holds `Contents/_CodeSignature` and its `Info.plist` holds `L1Commit`. That is a
test of which kind of build this is, made by the builder, not a test of trust: trust is macOS's job at open, and
3.6's test (SB4) is the one that decides what scripts may touch.

**`askUpdate` sets `L1_UPDATE_DIR` to the folder chosen above, not to the tool's folder.** For a compiled copy the
two are the same folder, so nothing changes there. For a signed copy the tool lies in the bundle and the record lies
in the fixed folder.

**The fixed folder may not exist yet** on a Mac where nothing of the project was ever set up. The window does not
make it. The tool already makes the folders it writes to with its own rules (the record's folders must be the
player's own and not writable by others: `install-launcher.sh`'s `own_folder`); 3.3 gives the signed window's first
call to the tool the job.

### 3.3 The launcher's stamp, written without a build

`updates.sh` gains one option, which the contract allows:

`bash updates.sh --launcher-stamp <version> <commit>`: writes `<L1_UPDATE_DIR>/launcher` as `release`, the version,
the commit and the time, making the record's folders first under the same ownership rules as `install-launcher.sh`;
prints `stamped`, `same` (the stamp already says that version and commit; nothing written) or `failed` TAB a
sentence. The version must match `_L1U_VER` and the commit `_L1U_COMMIT`, or it writes nothing.

The signed window calls it once at each start, before its first `--refresh`, with its own `CFBundleShortVersionString`
(with `v` put back) and `L1Commit`. So the record says what the player runs, the state line compares it with the
offer as it compares a game's stamp, and the foot line offers an update when `release` is newer.

The line is `release` because a signed copy is only ever built from a tagged release (3.7). A compiled copy keeps
writing its stamp as today, after a build.

### 3.4 First open

1. macOS's own question for a downloaded app, once. **[inferred, not measured]** Its words on macOS 27 are recorded
   by SP2.
2. The window: the stamp call (3.3), then the tiles. On a Mac with no game set up every tile is grey; a click asks
   the install's question and, on a yes, `updates.sh --install <ID>` hands the game's published line to Terminal, as
   today. The install's lock, `installing`, lives in the fixed folder, which the stamp call has made.
3. If a compiled copy is found in `~/Applications` (3.6), one question before the tiles.

### 3.5 Updating the signed copy

Today an update rebuilds 14unch3r from source (`update-games.sh`, `the_launcher`, which runs
`install-launcher.sh`). For a notarized app that cannot stay:

- **App Management:** from macOS 13, software that is neither of a notarized app's own team nor allowed by its
  `NSUpdateSecurityPolicy` is blocked from changing it, and the person is told an app wants to manage other apps.
  Apps of the same team may change each other's bundles. **[record, from Apple's documentation and a WWDC session;
  not measured]** So bash in Terminal, which is not of the team, may be blocked from replacing it.
- **A compile cannot sign.** A rebuilt window on the player's Mac would be ad hoc signed, a different program under
  the same identifier.

So **the update's driver never touches a signed copy** (SB4), and the window updates itself (SA3's recommendation):

1. The window's update sheet, when the offer is newer than its own version, says so in its own line beside the games'
   update, and on a yes downloads `14unch3r.dmg` of the offered version from its fixed address (3.8) with
   `/usr/bin/curl` into a new temporary folder.
2. It attaches the image read-only and without a window (`hdiutil attach -nobrowse -readonly -mountrandom`), copies
   the app out with `ditto` into a hidden folder beside its own bundle, and detaches.
3. It checks the copy with macOS's own tools, each one stopping the update when it fails: `codesign --verify
   --strict` on the app; its designated requirement equal to its own (`codesign -d -r-`, same team, same identifier);
   `spctl -a -t exec`; its `CFBundleShortVersionString` equal to the offered version.
4. It swaps by two renames in its own folder (old bundle aside, new into place, the old back if the second fails), as
   `make-launcher-app.sh` swaps, moves the old bundle to the Trash, and opens the new one.

Whether macOS lets the window do step 4, and whether it must do it in its own process rather than in a `/bin/bash`
child, is SP3. **If SP3 finds it blocked,** the fallback is the one-sentence update: the sheet says that a new
14unch3r is out, opens the release page, and says to drag it over the old one, where Finder asks whether to replace
it. Either way the games' update runs as today, in Terminal.

### 3.6 A compiled copy and a signed copy

The rule: **a signed copy wins, and no script compiles over it or beside it.**

- **The test of "the project's signed copy"** (SB4, a function in `common/wrappers.sh`'s manner, in a new
  `common/signed-app.sh`): a bundle whose identifier is `local.1launcher.window` and that `codesign --verify --strict`
  passes against a requirement of the Developer ID form (`anchor apple generic`, Apple's Developer ID markers on
  the intermediate and leaf certificates, `certificate leaf[subject.OU] = "<team>"`, `identifier
  "local.1launcher.window"`), where `<team>` is the Team ID written in the repository (N4, SA8). **[record, from
  Apple's documentation; not measured]** The exact text is taken at SP1 from `codesign -d -r-` of the first notarized
  build and written into the test then, not typed from memory. It looks in
  `/Applications/14unch3r.app` and `~/Applications/14unch3r.app`. Stubs stand in for `codesign` in tests.
- **`make-launcher-app.sh`** exits 3, "the signed 14unch3r is installed at <place>; nothing was built", when the test
  finds one. Both setups already treat exit 3 as "not built, not a problem"; their line is then `launcher_stays`, and
  they do not write the launcher's stamp (the signed window writes its own, 3.3).
- **`update-games.sh`'s `the_launcher`** leaves a signed copy alone: when the test finds one, it does not run
  `install-launcher.sh`, and its closing line says "14unch3r: updates itself; open it." `launcher_app` looks in both
  folders.
- **The signed window, at open,** finds a compiled copy in `~/Applications` by `make-launcher-app.sh`'s own test
  (`own_app`: identifier, no `SharedSupport`, not a link) plus "not signed by the team", and asks once: "An older
  14unch3r, built on this Mac, is in your Applications folder. Move it to the Trash?" On a yes it moves it with
  `NSWorkspace.recycle`, so it can be put back. On a no it asks again at the next open only after a newer signed
  version. (SA5.)
- **The Desktop alias** of `cities-skylines-2/scripts/setup.sh` (`desktop_step`, `WINDOW_APP`) names
  `~/Applications/14unch3r.app`. An alias follows its target by file identity, so once that copy is in the Trash the
  alias is broken. The signed window's question says so, and on a yes also replaces an alias of the project's (it
  knows the name `14unch3r`) with one to itself. **[inferred, not measured]** that an alias can be made from the
  hardened, unsandboxed window; SP4 checks.

### 3.7 Signing a release

**Where:** on the Studio, in James's own account, by one tool run by hand, `common/sign-launcher.sh`. Not on a hosted
runner: that would put the certificate's key and the notary's credential into a service's secrets for a file made a
few times a year (SA9).

**Its inputs:** a `v` tag that exists on `origin`; `L1_SIGN_IDENTITY`, the name of the Developer ID Application
identity in the login keychain; `L1_NOTARY_PROFILE`, the name of a keychain profile made once by James with `xcrun
notarytool store-credentials`, in a Terminal window of his own outside any session, so that no password or account
address reaches a transcript. Neither name is written in the repository. The tool passes the notary a profile name
and nothing else.

**What it does, in order, each step stopping the rest when it fails:**

1. Refuses unless the tag is on `origin` and names a commit on `origin/main`, and the tag's `CHANGELOG.md` heading is
   the tag (the root `CLAUDE.md`'s `sec` and `updates.sh --version-of`).
2. `git archive` of the tag into a new folder made by `mktemp`; builds the bundle of 3.1 from it with the builder's
   own steps (SB2 gives `make-launcher-app.sh` an option for this: `--release <version> <commit>`, which writes the two
   keys, copies `updates.sh` in, and never writes `L1UpdateDir`).
3. `codesign --force --options runtime --timestamp --sign "$L1_SIGN_IDENTITY"` on the app; then checks the leaf
   certificate's team equals the Team ID in the repository, and stops if not.
4. A folder holding the app and a link `Applications` to `/Applications`, copied with `ditto`; `hdiutil create
   -volname 14unch3r -srcfolder <folder> -format UDZO 14unch3r.dmg`; the image signed with `codesign --timestamp
   --sign "$L1_SIGN_IDENTITY" -i local.1launcher.dmg`.
5. `xcrun notarytool submit 14unch3r.dmg --keychain-profile "$L1_NOTARY_PROFILE" --wait`. Anything but an accepted
   answer stops here, and the tool prints the notary's log.
6. `xcrun stapler staple 14unch3r.dmg`; then `codesign --verify --strict` on the app, `stapler validate` and `spctl -a
   -t open --context context:primary-signature` on the image.
7. Prints the image's path, size and sha256. It writes nothing in the repository, uploads nothing, and removes its
   folder but for the image.

**Upload is a separate act on James's word:** `gh release upload v<x>.<y>.<z> 14unch3r.dmg` (the project identity
checked first, as for every release). Before Apple's facts in steps 3 to 6 are trusted, SP1 runs them once on a
scratch build. **[record, from Apple's documentation; not measured]**: notarization needs the hardened runtime and a
secure timestamp; a disk image may be submitted; stapling attaches the ticket so Gatekeeper needs no network; nested
code is signed from the inside out and only the outermost container is submitted.

**Which steps are James's yes:** making the certificate and the profile; each run of `sign-launcher.sh` (it signs in
the team's name and sends a file to Apple); each upload; and, as now, each tag and each move of `release`.

### 3.8 The image's name and address

**The name is always `14unch3r.dmg`** on every release that carries one (SA6). So the address of one version is
`https://github.com/macgameport/1launcher/releases/download/v<x>.<y>.<z>/14unch3r.dmg`, a form a script builds from a
version (N7), and the window's update (3.5) fetches the offered version by it.

**The guides link the newest by GitHub's form `releases/latest/download/14unch3r.dmg`.** That follows the release
GitHub marks latest, which today is whichever was created last. A `v` tag can be published before `release` moves to
it (as `v0.4.0` was on 2026-12-01), so a release that `release` does not yet hold would be offered to a new player.
To keep the download and the pasted line one version: from the first release that carries an image, **a `v` release
is created with `--latest=false`, and marked latest (`gh release edit --latest`) in the same act as the move of
`release` to it.** `check-release-move.sh` gains a question (SB8): when the commit's tag has a release with an image,
the image's app is the project's (3.6's test) and its version is the tag. The image is attached before the move.

**What becomes published for ever:** the asset name `14unch3r.dmg` and the form of its address; the identifier
`local.1launcher.window` and the team named in its requirement (a new team would be a new requirement, and every
installed signed copy's self-update in 3.5 would refuse the new one); the option `--launcher-stamp` of `updates.sh`.
These join the root `CLAUDE.md`'s "Published addresses" when the first image is uploaded.

### 3.9 `install.sh launcher` once a signed app exists (N9)

Unchanged as a word and as a contract. `install-launcher.sh` gains one step before Apple's tools: when 3.6's test
finds a signed copy, it says "14unch3r is installed at <place>; opening it", opens it, builds nothing, and exits 0. A
Mac without one keeps compiling, as today. So the pasted line never asks for Apple's tools on a Mac that has the
signed window.

## 4. What `launcher-all-accounts.md` needs (N1 to N9)

| # | Needed | Here |
|---|---|---|
| N1 | Nothing written into the app after it is signed | Met: 3.1 and 3.2 (no `L1UpdateDir`; record in the fixed folder) |
| N2 | The version in `Info.plist` as `CFBundleShortVersionString` | Met: 3.1, for signed builds. Compiled builds keep `1.0`: they are stamped by file, and a compiled copy's version is not read by anything |
| N3 | One identifier, fixed for good, in the repository | Met: `local.1launcher.window`, kept (SA4) |
| N4 | The Team ID in the repository, and one command that says whether an app or a package is the project's, signed and notarized | Met if SA8 says yes: `common/signed-app.sh` (3.6). For a package, the same command with `pkgutil --check-signature` is that plan's, since no package is made here |
| N5 | `games.tsv` and `updates.sh` of the app's own version in `Resources` | Met: 3.1, and the signed window always runs its own (3.2) |
| N6 | Released as a signed, notarized installer package, not only a disk image | **Not met: met differently.** This plan releases a disk image (SA2): a drag is what James asked for, and the dragged copy in `/Applications` is the account holder's. A package for every account stays that plan's to add, with a Developer ID Installer certificate; that plan is reworked before its check, as its own "Depends on" says it must be when this plan differs |
| N7 | A fixed form for the address | Met: 3.8 |
| N8 | Not sandboxed | Met: no sandbox entitlement; the hardened runtime only, which SP4 checks against what the window does |
| N9 | What `install.sh launcher` does | Met: 3.9 |

**And one thing this plan decides that changes that plan:** a dragged copy in `/Applications` is opened by every
account of the Mac, and each account's window keeps its own record in its own home (3.2). So the first half of what
`launcher-all-accounts.md` wants, one window for every account with games per account, comes with the drag. What
that plan still adds is an install that no one account owns (its AD1).

## 5. Decisions (all open)

| # | Question | Options | Recommended |
|---|---|---|---|
| SA1 | **Whose signature?** A Developer ID signature carries the name of the membership's holder, shown in macOS's dialogs and in the app's signature, and its team is in every copy for ever (3.8) | (a) the organisation's team, whose membership is granted; (b) an individual membership, which carries the legal name (declined once, K3 in `docs/plans/simple-install.md`); (c) none: stay compiled on the Mac | **Decided 2026-12-14: (a)** (James: "Organization"), knowing that it ties this project's publishing identity to the organisation publicly. The organisation's name stays out of tracked files until the first signed release shows it |
| SA2 | What is downloaded | (a) a disk image with an Applications link; (b) a ZIP; (c) an installer package | (a): a drag is what was asked for; a ZIP cannot be stapled **[record]**; a package is the all-accounts plan's |
| SA3 | How the signed copy is updated | (a) it replaces itself (3.5), if SP3 allows; (b) the sheet sends the player to the release page to drag again; (c) the update driver replaces it | (a), with (b) as the fallback SP3 may force. (c) is what App Management blocks |
| SA4 | The identifier | (a) keep `local.1launcher.window`; (b) a new one for signed builds | (a): one identifier for every script's test and the preference file. (b) would make two apps that both say 14unch3r in Spotlight with no rule between them |
| SA5 | A compiled copy when a signed one is installed | (a) the signed window asks once to move it to the Trash, scripts never compile beside the signed one; (b) leave both | (a) (3.6) |
| SA6 | The image's name, and how the newest is found | (a) always `14unch3r.dmg`, the guides link `releases/latest/download/14unch3r.dmg`, a release marked latest only when `release` moves to it; (b) a versioned name and the guides edited each release | (a) (3.8) |
| SA7 | Which processors | (a) arm64 only; (b) universal | (a): nothing of the project has run on an Intel Mac (`install-launcher.sh` says so), and the pasted line keeps compiling for one |
| SA8 | The Team ID in the repository | (a) yes, in `common/signed-app.sh`; (b) given at run time only | (a): the requirement of 3.6 needs it, and it is public in every signed copy anyway. With SA1 decided (a), it is written there at SB4, not before |
| SA9 | Where signing runs | (a) the Studio, James's account, by hand, each run his yes; (b) a hosted runner | (a) (3.7) |
| SA10 | When the first image ships | (a) with the next release after SP1 to SP4 pass and SB1 to SB8 are built; (b) as a release of its own | (a): a release that changes nothing else would still change `updates.sh` and the window, so it is an ordinary release |

## 6. Probes first

Each runs on the Studio unless said, and is recorded at this plan's foot with what was seen. The ones marked
"certificate" wait (SA1 is decided: the organisation's team) for the certificate and the profile, and for James's yes to each run.

| # | What | Needs | Pass |
|---|---|---|---|
| SP0 | A bundle built as 3.1 from `main`, signed **ad hoc** with `--options runtime`, run in a scratch `HOME`: its text modes, the stamp call, a click on a grey tile with the tool's `L1_OPEN` replaced by a recorder, `--refresh` against a recorder for `curl` | Nothing | Every call answers as the compiled copy's does; nothing is written inside the bundle (its tree listed and hashed before and after) |
| SP1 | `sign-launcher.sh` on a scratch tag-like build (a `git archive` of `main`, with a version that is not a real release): the notary's answer and log | Certificate | Accepted, with no warning in the log; `stapler validate` and `spctl -a -t open --context context:primary-signature` pass. The image is then moved to the Trash: it is never uploaded |
| SP2 | SP1's image downloaded in Safari from a file the Studio serves only to the iMac on the home network (no upload), on the family iMac's second account, which never held the project; dragged to `/Applications`; opened | SP1's image; James at the iMac | macOS's dialogs counted and their words recorded; one question at first open; the window opens with grey tiles. Also recorded: whether a standard account is asked for an administrator's password at the drag **[inferred, not measured]**, and what macOS shows if the app is opened from the image without dragging |
| SP3 | App Management. A notarized copy in `/Applications` (and, second, in `~/Applications`), and a second notarized build of a higher version: the swap of 3.5 step 4 done (a) by bash in Terminal, (b) by a `/bin/bash` child of the window, (c) by the window's own process with `FileManager` | SP1, twice | Which of the three macOS allows, with what it shows for each; that the swapped-in copy then opens with no new question. **Decides SA3** |
| SP4 | The notarized window doing everything it does: start a game, `updates.sh --install` opening Terminal, `--refresh` with `curl`, `NSWorkspace.recycle`, making an alias on the Desktop | SP1 | Nothing refused under the hardened runtime with no entitlement. If one is refused, the entitlement that allows it is named and SP1 runs again with it |
| SP5 | Two copies under one identifier: a compiled one in `~/Applications`, a signed one in `/Applications` | SP1 | What Spotlight offers for "14unch3r", and which one `open -b local.1launcher.window` opens. Informs only the words of 3.6's question |

## 7. Build steps

Each is committed to `main` with its tests, in this order. SB1 to SB4 and SB7 need no certificate; SB5's real run and
SB6 wait for the probes named.

| # | What | Waits on |
|---|---|---|
| SB1 | `launcher-window.swift`: the update folder and the tool of 3.2 (the fixed folder; the signed copy's own tool; `askUpdate` given the folder, not the tool's folder); the stamp call of 3.3 at start for a signed copy | Check |
| SB2 | `make-launcher-app.sh --release <version> <commit>`: 3.1's bundle (the two keys, `updates.sh` copied in, no `L1UpdateDir`, `-target arm64-apple-macos14`); builds into `--dest` only, never `~/Applications` | SB1 |
| SB3 | `updates.sh --launcher-stamp` (3.3) | Check |
| SB4 | `common/signed-app.sh` (3.6's test, with the Team ID, if SA8 is yes); `make-launcher-app.sh` exits 3 when a signed copy is found; both setups say so; `update-games.sh` leaves a signed copy alone and `launcher_app` looks in both folders | SA1, SA8 |
| SB5 | `common/sign-launcher.sh` (3.7) | SB2, SB4; its real run is SP1 |
| SB6 | The window's self-update (3.5), or the fallback sentence | SP3 |
| SB7 | `install-launcher.sh`'s step for a signed copy (3.9) | SB4 |
| SB8 | `check-release-move.sh`'s sixth question (3.8); the root `CLAUDE.md`'s "Releases" and "Published addresses"; the guides, the root `README.md` and both games' install guides (a download link above the pasted line, once SL2 passes); `CHANGELOG.md` | SB5, and the guides after SL2 |
| SB9 | The signed window's question about a compiled copy and the Desktop alias (3.6) | SP4, SP5 |

## 8. Tests

Every test below runs with stubs for `codesign`, `spctl`, `notarytool`, `stapler`, `hdiutil`, `curl`, `open` and `gh`,
in a scratch `HOME`, and none signs, notarizes, uploads or opens a real window. Each mutant is applied to the real
source and seen red, then restored green, at the build.

| # | File | What it holds | Mutant that must turn it red |
|---|---|---|---|
| ST1 | `common/test-launcher-window.sh` | With no `--update-dir` and no key, the window's folder equals `bash common/paths.sh`'s `L1_UPDATE_DIR` for the same `HOME` | The Swift path spelled `.../1launcher/update` |
| ST2 | same | A bundle marked signed (stand-in: `_CodeSignature` and `L1Commit`) runs its own `Resources/updates.sh` even when the fixed folder holds another (a recorder tool in each, the call landing in the bundle's) | The signed branch of the tool choice removed |
| ST3 | same | The tool is run with `L1_UPDATE_DIR` equal to the fixed folder, not the bundle's `Resources` (the recorder prints its environment) | `askUpdate` back to the tool's own folder |
| ST4 | same | A run of every text mode and of the stamp call leaves the bundle's tree byte for byte as it was (listed and hashed) | The stamp written to `Resources` |
| ST5 | `common/test-updates.sh` | `--launcher-stamp v0.5.0 <40 hex>` writes the stamp in the stamp's form with the line `release`; prints `same` on a second call; refuses `0.5.0`, `v0.5`, a 39-digit commit and a value with a newline, writing nothing; makes the record's folders with the owner-only rule and refuses a group-writable one | The version match dropped; the `same` test dropped |
| ST6 | `common/test-make-launcher-app.sh` | `--release` writes `CFBundleShortVersionString` and `L1Commit`, copies `updates.sh`, and has no `L1UpdateDir` even when a deployed tool exists; refuses without `--dest` | `L1UpdateDir` written under `--release` |
| ST7 | same | With a stub `codesign` that passes the requirement for `/Applications/14unch3r.app`, a plain build exits 3 with the sentence and leaves `~/Applications` untouched | The signed-copy test skipped |
| ST8 | `common/test-signed-app.sh` | The test answers yes only for the identifier and a passing requirement with the repository's team; no for a wrong team, a wrong identifier, a link, a wrapper (`SharedSupport`), a failing verify | The team removed from the requirement |
| ST9 | `common/test-update-games.sh` | With a signed copy, `the_launcher` runs no `install-launcher.sh`, says its line, and counts it up to date; with a compiled copy in either folder as today | `launcher_app` back to one folder; the signed branch removed |
| ST10 | `common/test-install-launcher.sh` | With a signed copy, it opens that copy, asks nothing of Apple's tools, builds nothing, exits 0 | The new step moved after the tools' step |
| ST11 | `common/test-sign-launcher.sh` | Refuses: no identity, no profile, a tag not on `origin`, a tag off `origin/main`, a CHANGELOG heading that is not the tag, a leaf team not the repository's, a notary answer other than accepted (and then no staple), a failing `spctl`; on the stub path: `--options runtime` and `--timestamp` on the app, the image signed after the app and before the submission, only `--keychain-profile <name>` given to the notary, the image holds the app and an `Applications` link, nothing written in the repository, no `gh` called | Each refusal removed in turn; `--options runtime` dropped; the staple moved before the notary's answer |
| ST12 | `common/test-check-release-move.sh` | The sixth question: fails for a release whose image's app is not the project's or whose version is not the tag; holds for a release with no image | The version comparison removed |
| ST13 | `common/test-launcher-parity.sh` | Updated for the setups' new lines; still fails when the two launchers drift | (its own existing mutants) |
| ST14 | Swift self-update (SB6), in `test-launcher-window.sh` with a text mode `--self-update-check <app>` | A candidate is refused for a failing verify, another team, another identifier, a version other than the offer; accepted otherwise; the swap leaves the old bundle back when the second rename fails | The version check removed; the rename's undo removed |

## 9. Live steps

| # | Where | What | Pass |
|---|---|---|---|
| SL1 | Studio | The first real image, of the release SA10 names: `sign-launcher.sh`, upload on James's word, the release marked latest at the move of `release` | The image on the release page; its app is the project's by `signed-app.sh`; `spctl` accepts the downloaded copy |
| SL2 | the family iMac, an account that never held the project | **The ease check.** Someone who is not James, from the release page alone: download, drag, open, a grey tile, an install in Terminal to the game's first start | No word typed; dialogs counted against SP2; the game starts. A finding that fails it holds the guides' link back |
| SL3 | Studio, James's account | The signed copy over a compiled one: the question, the Trash, the alias; the games start from it; Surviving Mars and Cities: Skylines II setups run again and build nothing | Both games start (Cities: Skylines II by `boot-verify.sh` PASS); one 14unch3r in Spotlight |
| SL4 | Studio | The first update of a signed copy, at the release after SL1 | 3.5 (or the fallback) brings the new version; the stamp says it; the foot line is gone |

## 10. Exit criteria

1. SP0 to SP5 run and recorded; SA1 to SA10 answered by James, with his words and the date.
2. SB1 to SB9 built on `main`, each with its tests; every mutant of section 8 applied and seen red, then green.
3. Every `common/test-*.sh` passes on the commit that is released with the first image.
4. SL1 to SL3 pass; SL4 passes at the following release.
5. The root `CLAUDE.md`'s "Published addresses" names the asset, its address form, the identifier and the team
   requirement; the README's roadmap item is moved to what is done; `launcher-all-accounts.md` is reworked for N6 and
   the drag (section 4).
6. Nothing of the probes is left: scratch images and bundles in the Trash, any scratch `HOME` removed, no upload but
   SL1's.

## 11. Not in this plan

- **Removing Apple's Command Line Tools from a game's install** (Python for the patches, `nm` for the engine swap, the
  progress window's compile). Each is its own question; a signed window makes it the next thing a new player meets,
  so it is the natural next plan.
- **An install inside the 14unch3r window** in place of Terminal (the README's roadmap).
- **An installer package for every account** (`launcher-all-accounts.md`).
- **Signing the games' own apps or the Wine wrappers.** They are made on the Mac and carry no quarantine.
- **The unsigned installer app** of `common/make-installer-app.sh`, never released; whether it is retired is a
  question for when this ships.

## 12. Files

**Changed:** `common/launcher-window.swift`, `common/make-launcher-app.sh`, `common/updates.sh`,
`common/update-games.sh`, `common/install-launcher.sh`, `common/check-release-move.sh`,
`cities-skylines-2/scripts/setup.sh`, `surviving-mars-relaunched/scripts/setup.sh`, their tests, and
`common/test-launcher-parity.sh`.
**New:** `common/signed-app.sh`, `common/sign-launcher.sh`, `common/test-signed-app.sh`,
`common/test-sign-launcher.sh`.
**Documents when it ships:** the root `CLAUDE.md` (layout table, "Published addresses", "Releases"), `README.md`, both
install guides, `CHANGELOG.md`, `docs/plans/launcher-all-accounts.md`, `docs/plans/launcher-first-install.md` (LFD2's
condition met).
**Outside the repository:** the certificate and the notary profile in James's login keychain; the image in a
temporary folder until it is uploaded.

## 13. Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| | | | | | | |

Key paths: `common/launcher-window.swift`, `common/make-launcher-app.sh`, `common/updates.sh`,
`common/update-games.sh`, `common/install-launcher.sh`, `common/paths.sh`, `common/check-release-move.sh`, both games'
`scripts/setup.sh` and `scripts/install.sh`.
