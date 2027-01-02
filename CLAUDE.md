# Claude Instructions — macOS game ports, one folder per game

One repository, one folder per game. A game may keep its own `CLAUDE.md` (Cities: Skylines II does,
Surviving Mars and Surviving the Aftermath do not yet); the rules in this file hold for all of them. Personal-tier project: **no phases, no SPEC.md**; GitHub Issues are enabled and used
for umbrella work. The label `parked` (since 2026-12-21, James: "Do all of it") marks an issue that is still real and not being worked
on: the Steam UI family #1, #6, #7, #11, #12 and #13. Work on one starts with a plan, and the label comes off.

## Layout

| Path | What |
|---|---|
| `cities-skylines-2/` | Cities: Skylines II: notes, patches, launchers, and its own `CLAUDE.md`, `GOTCHAS.md`, `EXPERIMENTS.md` and `docs/` |
| `surviving-mars-relaunched/` | Surviving Mars: Relaunched: launcher, tools and tests, `README.md`, `INSTALL.md`, `docs/plans/`, and its installer in `scripts/` (`install.sh`, `setup.sh`); no `CLAUDE.md` of its own. Its state is outside the repo (below) |
| `surviving-the-aftermath/` | Surviving the Aftermath (Steam app 684450), the third game, released in `v0.6.0`: `README.md` (its guide), `launch-aftermath.sh`, `make-app.sh`, `scripts/` (`install.sh`, `setup.sh`, each with its test) and `tools/` (`fit-wrapper.sh`, which gives the wrapper a Documents folder of its own and changes one byte of its Wine's `mfreadwrite.dll`, the source diff `mfreadwrite-shared.patch`, and the tests) and `docs/` (`wine-bug-59432-comment.md`, the comment posted on Wine's bug 59432 about that byte's fault, with what each of its statements rests on); no `CLAUDE.md` and no plans folder of its own (its plan is `docs/plans/surviving-the-aftermath-install.md`). Its state is outside the repo (below) |
| `common/` | checks and tests shared by every game: `check-links.py`, `check-identifiers.sh`, `test-launch-lock.sh` (the lock code three launchers share), `mac-inventory.sh` (a read-only, redacted report of what a Mac holds of the project) and its test `test-mac-inventory.sh`, `launch-progress.swift` (the start-up progress window all three games' apps compile) with `test-launch-progress.sh`, `test-launch-feedback.sh` (the feedback block three launchers share) and `test-launcher-parity.sh` (fails when the three launchers drift apart; it is also the table of differences kept on purpose) and `test-launcher-steam.sh` (each launcher's start of Steam and its stopping of it, with stub programs); `launcher-window.swift` (14unch3r, the window that lists the games and starts one), `make-launcher-app.sh` (builds `14unch3r.app`; `setup.sh` runs it) and `games.tsv` (every game this repo ports), with `test-launcher-window.sh`, `test-make-launcher-app.sh` and `test-launcher-builders.sh`; `make-installer-app.sh` (builds the double-click installer app of a game and its ZIP for a release page; the app is not in the tree) with `test-make-installer-app.sh`, and `test-bootstrap.sh` (the root `install.sh`); `install-core.sh` (the shared installer: the stages every game's `scripts/install.sh` calls, read with `.` after the game's settings), `make-wrapper.sh` (makes a game's Wine wrapper from Porting Kit's two public files, the engine given as options) with `fetch.sh` (a download checked against a fixed size and sha256) and `test-make-wrapper.sh`; `test-start-steam.sh` (the core's start of Steam: a source gate, and a watch of 30,000 starts for a line of bash's); `check-release-move.sh <commit>` (the gate run before every move of `release`, seven questions, `docs/plans/local-files-layout.md` LT21) with `test-check-release-move.sh`; `paths.sh` (the one rule for where the project keeps its files outside the repo: sourced it sets the folders, run it prints them) with `test-paths.sh`, `wrappers.sh` (the one rule for finding a game's Wine wrapper, by the marker in its `Info.plist` and never by its name, the name a new one gets, and the closing of one to the Mac's other accounts (`l1w_close`, `docs/plans/wrapper-modes.md`): sourced it defines the functions, run it prints) with `test-wrappers.sh`, `move-wrappers.sh` (setup's rename of an old-named wrapper, `docs/plans/wrapper-names.md`) with `test-move-wrappers.sh`, and `check-deploy.sh` (compares what Cities: Skylines II's setup copies with the runtime folder); `wine-wait-race.c` with `wine-wait-race.sh` (the test for the ntdll wait race of issue #30: it needs `x86_64-w64-mingw32-gcc`, and runs under the Wine in a given folder, in a scratch prefix; no wrapper is touched and no Steam is started; exit 3 is a fault); and the built-in update (`docs/plans/built-in-update.md`): `updates.sh` (the one rule for which version each game was set up from and which is on offer: sourced it defines the `l1u_*` functions, run it prints; each setup deploys a copy) with `test-updates.sh`, `update-games.sh` (run only by the root `install.sh update`, from the fetched tree: it runs the installer of every game set up on the Mac) with `test-update-games.sh`, and `test-update-notice.sh` (the notice block three launchers share); and the launcher first (`docs/plans/launcher-first-install.md`): `install-launcher.sh` (the launcher's own installer, run by `install.sh launcher` and by the update's driver: it builds 14unch3r on a Mac that may hold nothing of the project) with `test-install-launcher.sh`, `tools.sh` (the ask and the wait for Apple's Command Line Tools, read by the shared installer and by the launcher's) and `test-game-contract.sh` (what a game must provide, held for every row of `games.tsv`: **a new game is written against it**); and the signed app (`docs/plans/signed-app.md`): `signed-app.sh` (the one rule for what a signed 14unch3r is and where one is looked for, with the team that signs it, unset until the first release) with `test-signed-app.sh`, `sign-launcher.sh` (run by hand, and each time on James's yes: builds, signs and notarizes the disk image players download; it uploads nothing; `image-window.py` lays out how Finder shows that image) with `test-sign-launcher.sh`, which signs with no certificate and reaches no host, `test-launcher-replace.sh` (a signed 14unch3r updating itself: a local server, real disk images, scratch homes) and `test-check-identifiers.sh`; and the signed copy a setup fetches (`docs/plans/launcher-in-applications.md`, built, in `v0.7.0`: the window's builder calls it for a tree fetched from a release, and the shared installer, the launcher's installer and the update's driver open the copy at their end): `signed-get.sh` (read after `updates.sh` and `signed-app.sh`: the one test of "fetched from a release", the test of "a copy built on this Mac", and `l1s_get`, which fetches a release's image, tests it and puts the app into an Applications folder without replacing anything) with `test-signed-get.sh` (real disk images and a server on 127.0.0.1; `MUTANT=<n>` runs one of its 48 changes). Every suite that runs a script which looks for a signed copy sets `L1_APPLICATIONS`, and every suite that can reach that fetch exports a `TMPDIR` of its own, since the fetch clears a killed run's leftovers out of the temporary folder (`test-paths.sh` checks both) |
| `docs/plans/` | repo-level plans. A game's own plans are in `<game>/docs/plans/`, so a plan audit must look in both |
| `docs/images/` | `14unch3r.svg`, the mark the root `README.md` shows. It is written by `launcher-window --svg`, and `test-launcher-window.sh` (W16) fails when the file and the program's output differ |
| `scripts/` | compatibility only: a forwarding `setup.sh` and pointer files at paths that older clones and outside links still use. Nothing new goes here |
| `install.sh` | the way in for a Mac with no checkout (`docs/plans/simple-install.md`, `docs/plans/shared-installer.md`): given a game's Steam app ID, it fetches the repository into a temporary folder, finds the game's folder in `common/games.tsv`, and hands over to that game's `scripts/install.sh`. Run from a checkout it uses the checkout. It has no default game. Two first words are not a number and name no game: `update`, which runs `common/update-games.sh` of what it fetched, and, since `docs/plans/launcher-first-install.md` (3.3), `launcher`, which runs `common/install-launcher.sh` of what it fetched and so installs 14unch3r alone |

**Plans not finished** (as of 2026-12-21). This table holds only what is open and whose word it waits on; each plan's history (commits, live steps, decisions) is in its own status line and `> **🔧 As-built` header. Keep it that way (James, 2026-12-21: "Use it as drafted"): change a row in place, put what happened into the plan's header, and take a row out when nothing is left open. Finished, with nothing open: `launcher-window-look`, `local-files-layout`, `shared-installer`, `patch-outcomes`, `wrapper-names`, `signin-restart`, `signed-app` and `launcher-all-accounts` (all in `docs/plans/`), and `cities-skylines-2/docs/plans/errno-by-name.md`. Parked (label `parked`): `cities-skylines-2/docs/plans/s3-pre-drawable-gap.md` (#13) and `exposed-edge-live-resize.md` (#7).

| Plan | Where it stands | Open, and whose word |
|---|---|---|
| `docs/plans/1launcher-unification.md` (#22) | Phases 0 to 4 built; Phase 5 is the slices below | 3.7: retire the old checkout and the private Surviving Mars repo (deleting it is James's click) |
| `docs/plans/launch-experience.md` | built, on both Macs | the closing banner seen at the Studio itself; a capture in light mode |
| `docs/plans/launcher-window.md` | built, on both Macs | live steps 5 to 7 on the Studio; Spotlight's top hit is #28 |
| `docs/plans/surviving-mars-install.md` | built; ML2 to ML5 passed | ML6; section 5a (MF3, a Paradox mod off in a new install) not checked, not built |
| `docs/plans/simple-install.md` | the pasted line published 2026-11-16 (ND1) | NL4 and NL5, each on James's word |
| `docs/plans/first-run-findings.md` | F1 to F7 built, F8 passed; slice F became `patch-outcomes` | slice E, which waited on ND1, not built |
| `docs/plans/built-in-update.md` (#34, closed) | built, in `v0.3.1`; UL4 passed 2026-12-03 | the findings "Seen and not changed, for James to decide" at its foot |
| `docs/plans/long-game-updates.md` (#17) | G1 to G6 built, in `v0.5.0`; G7 (the guide) done; GL0 and GL2 passed | GL1 at the next real game update (#17 stays open for it) |
| `docs/plans/launcher-first-install.md` (#35, closed) | built, in `v0.4.0` | LFL2c (its account is LFD16, James's) and the guides' change; LFL6 with the third game |
| `docs/plans/launcher-in-applications.md` | drafted 2026-12-29 on James's word ("Write that plan"): a setup from a release fetches the signed 14unch3r into `/Applications` and compiles none, with the compile kept as the fallback; checked the same day ("Check it now"): pass 1 needs-rework, reworked, pass 2 build-ready-with-fixes, folded; QD1 to QD9 decided as recommended the same day ("Take all nine"); QP1a passed on the Studio the same day; QP1b ran on the MacBook 2026-12-30 (the placing worked, macOS asked nothing) and its findings were folded the same day ("fold them in"); checked again 2026-12-30 ("Check it now"): pass 3 and two re-reads of its folds, build-ready-with-fixes, folded (the clean-up of a killed run's leftovers tore down a going run as first worded; a run now marks its folders); the build started 2026-12-30 ("Start now") on `main`: QB1 built the same day (`44f72a3`: the fetch file and its suite); QB2 to QB4, the one unit, built 2026-12-30 and 31 ("Go on with QB2"; `d92a46a`, `6e62876`, `748180f`: the builder's fetch and `--fetch`, the three setups' words, and the opening of the signed copy by the launcher's installer, a game's installer and the update's driver); QB5 built 2026-12-31 ("Go on with QB5"; `c4cca5b`: the new words of the signed copy's question about an older copy); QB6 (the guides and `CHANGELOG.md`'s section `v0.7.0`) written 2026-12-31 ("Prepare it") on the branch `prep-v0.7.0`, which joined `main` the same day ("Yes, join it"; `a3bc491`) and is deleted: the release's sitting has begun, and the guides on `main` describe `v0.7.0`; all 59 test files passed on `225688c`, Apple accepted a trial image of it (`v0.0.13`), and the tag `v0.7.0` names it since 2026-12-31 ("Yes, tag it"), its page not marked latest; its image is uploaded (`14unch3r.dmg`, 1,508,764 bytes, sha256 `1ef9dd36f58a0ff772331c963a599ef904d022d9a2a6bccc939eaea84074d028`, "Yes, sign and upload"); **`release` moved to it on 2027-01-01 ("Yes, move release") and the page was marked latest** | released in `v0.7.0` (QL1 ran on the MacBook 2027-01-01 with its first step's fetch line not read; QL2 passed); QL3 ran on the iMac and the Studio 2027-01-01 (the Studio passed); QL2b on the MacBook (Update in the kept older window, then Move to Trash, and the shortcut on both Macs) and QL3's way back, each on James's word; the two things seen at the Studio (section 10) are the row below, released in `v0.7.1`; no tracking issue |
| `docs/plans/update-ends-in-window.md` | drafted 2027-01-01 on James's word ("Yes, plan it"): an update and an install end by opening 14unch3r again, and Cities: Skylines II's Desktop line under an update says what is true; ED1 to ED4 decided as recommended the same day ("Take all four"); checked the same day ("Check it now"): pass 1, five lenses, and a fitted re-check of its fold, build-ready-with-fixes, folded (the first live step could not pass as written, one test row could not fail, and the rows that change were not named); ED5 to ED7, which the check put, decided as recommended the same day ("Take all three"); built the same day on `main` ("Start the build"; `266341f`: all 59 test files pass, every mutant seen red) | EL1 to EL3 passed on the Studio 2027-01-01 ("Run EL1 now", "Run EL2", "Yes"), and the Studio is back on `release` `v0.7.0`, state `current`; `v0.7.1`'s sitting began the same day ("Yes" to preparing it; `0a5d3ae`: the changelog's section and the guides' lines); all 59 test files passed on that commit, Apple accepted a trial image of it (`v0.0.14`), and **the tag `v0.7.1` names it since 2027-01-01 ("Yes, tag it"), its page not marked latest; its image is uploaded ("Yes, sign and upload": `14unch3r.dmg`, 1,508,791 bytes, sha256 `0df5e7074d412be0fbb1fe4201e5f86379e44ed00a3adc1ede74d01fd525f2a4`); **`release` moved to it on 2027-01-01 23:19 ("Yes, move release") after the release check answered ok to all seven questions, and the page was marked latest**: released in `v0.7.1`; EL4 (the first update from the window on any Mac) and EL5 (an install from the window), each on his word; one thing seen at EL1 for him (the window comes forward with a game selected, and Return starts it); no tracking issue |
| `docs/plans/wrapper-opened-directly.md` (#27, closed) | option N in `v0.5.0` | candidate A, after the probes (OD1) |
| `surviving-mars-relaunched/docs/plans/d3d12-on-wine11.md` (#21) | option B (D20) probed: CX1 to CX3b passed; nothing built | what follows is James's; the report to Apple waits for him to file |
| `docs/plans/wrapper-modes.md` (#29) | built (KB1 to KB8), in `v0.6.0`; KL0, KL1 and KL1b passed | KL2 (the MacBook, by the update it is offered) and KL3 (the iMac, only if a game is installed there), then #29's closing, on James's word |
| `docs/plans/surviving-the-aftermath.md` | investigation; probes mostly passed on Wine 11 + DXMT on 2026-12-22 (4d); its build plan is the row below | AP7 (a frame rate), when there is a grown colony |
| `docs/plans/surviving-the-aftermath-install.md` (#36, closed) | built, in `v0.6.0` (2026-12-30); HL1 and HL2 passed, HL3 ran with three lines never read | `launcher-first-install.md`'s LFL6 (the game's first install from the window on a player's Mac); HD7 (the probes' folder in the Studio's Documents to the Trash), on James's word. HD8 is done: posted 2027-01-01 as comment 8 of Wine's bug 59432 (`surviving-the-aftermath/docs/wine-bug-59432-comment.md`); a reply there is read when James says one has come |
| `docs/plans/workers-and-resources.md` | investigation; WP1 run, WP4 in part | its remaining probes, after Surviving the Aftermath; each on James's word |
| `cities-skylines-2/docs/plans/arm64-migration.md` (#16) | P0, watching; Wine 11.23 brought ARM64 macOS (W1) | re-check P1 to P4 before P1 |
| `cities-skylines-2/docs/plans/perf-pass.md` | P0 to P5 done but two rows of P3 | the vsync decision by feel, and D4: James's |

**Published addresses.** Every pasted installer line and every installer app that has been published fetches
`https://raw.githubusercontent.com/macgameport/1launcher/release/install.sh` and hands it a game's Steam app
ID; that script fetches this repository, finds the ID's row in `common/games.tsv`, and runs
`<that row's folder>/scripts/install.sh`. **A published thing names a game by its Steam app ID and never by
its folder**, so a game's folder may be renamed by changing its row. So: the root `install.sh` and
`common/games.tsv` are never moved, and a row's first field never changes; the names
`macgameport` and `1launcher` are never renamed or given up (a freed name can be claimed by anyone, and every
published installer would fetch from it); the branch `release` only ever moves forward, by a deliberate
`git push origin <commit>:release` after the test suites pass on that commit and on James's word, never by
force and never by the automatic push to `main`; and installer apps are released as `installer-<n>`, created
with `--latest=false`, a tag that is never moved. With the built-in update (`docs/plans/built-in-update.md`, 3.7), from the release that carries it: the root `CHANGELOG.md` is never moved, and the form of its version headings is read by every installed Mac; `install.sh update` is a published word that can never be withdrawn; so, from the release whose `release` holds it, is `install.sh launcher` (`docs/plans/launcher-first-install.md`, section 9), with the form `launcher <ref>`, and with it `common/install-launcher.sh` becomes a contract between versions: its path, its call with no argument and the meaning of its exit codes never change. **A row of `common/games.tsv` is shown:** from that release every row on `release` is a tile in every 14unch3r built from it, so no row reaches `release` before the game's installer works there (a game whose installer has not been seen to work opens its guide with the line `> **Not released.**`, and the seventh question of `common/check-release-move.sh` refuses a commit whose table has such a row: `docs/plans/surviving-the-aftermath-install.md`, 3.7), and no row is ever removed; `release` moves only to a commit a `v` tag names (`common/check-release-move.sh` asks it); and no tag is ever named `release`. **The signed app** (`docs/plans/signed-app.md`, 3.8), from the first release with an image, which is the release that sets the team in `common/signed-app.sh` (its step SB9): the asset's name `14unch3r.dmg` and the form of its address (`https://github.com/macgameport/1launcher/releases/download/<tag>/14unch3r.dmg`; the guides link `releases/latest/download/14unch3r.dmg`), the identifier `local.1launcher.window`, the team in `common/signed-app.sh`, and the options `updates.sh` gained for it (`--signed-ready`, `--signed-state`, `--signed-lock`, `--signed-unlock`) are published for ever; so is what the first shipped copy asks of every later image: its signing identifier, a size under 50 MB, the app at its top level as a real folder named `14unch3r.app`, and the forms of `CFBundleShortVersionString`, `L1Commit` and `LSMinimumSystemVersion`. From that release every `v` release has an image, an uploaded image is never replaced (no `--clobber`), and `release` moves only to a commit whose image passes `common/check-release-move.sh`'s sixth question. **Published since 2026-11-16:** `release` first made at `e4aa901`, with the pasted line only (ND1);
no installer app has been released. Moved forward to `7abda38` the same day (#24's two fixes), on James's
word, after the test suites. Moved forward again to `f978ca7` the same evening (errno-by-name, #24 item 1, and #25), on
James's word, after the test suites. Moved forward to `ce2fcd0`, the commit `v0.1.0` names, the same night (no
installed file changed; `docs/plans/local-files-layout.md` step 1.0 and ON2, on James's word), after the test
suites and `common/check-release-move.sh`. Since then a push to `main` reaches no player until `release` is moved.
**Moved forward to `8678b48`, the commit `v0.3.1` names, on 2026-11-25**, on James's word ("Yes, move release"), after every test file
passed on that commit and `common/check-release-move.sh` answered ok to all five questions: one move from `v0.1.0`, which took the
folder move of `v0.2.0` (ON1), the wrapper rename of `v0.3.0` (W4) and the built-in update with it. From here `release` moves only to
the commit of a tagged release, and each move is offered to every installed Mac within a day.
**Moved forward to `0a61626`, the commit `v0.4.0` names, on 2026-12-01**, on James's word ("Move now"), after every test file
passed on that commit (one intermittent case passed on its reruns) and `common/check-release-move.sh` answered ok to all five
questions. It carries the launcher first (`docs/plans/launcher-first-install.md`), so from here `install.sh launcher` is a
published word, and it is the first version offered to Macs set up from `v0.3.1` (`docs/plans/built-in-update.md`, UL4, passed on the Studio on 2026-12-03).
**Moved forward to `c870990`, the commit `v0.5.0` names, on 2026-12-17**, on James's word ("Yes, move release"), after every test file
passed on that commit with a notarized copy installed and `common/check-release-move.sh` answered ok to all six questions. It is
the first release with a signed image: `14unch3r.dmg`, 1,508,703 bytes, sha256
`461897af1907d7d2b7fa21b239d5f58b61fda630ea0d04b7dcc3eb94ff874454`, signed and notarized for the team in `common/signed-app.sh`,
and from it the names of 3.8 of `docs/plans/signed-app.md` are published. `v0.5.0` was marked latest the same night; the guides
did not link the image before SL4; SL1b, SL3 and SL4 passed on 2026-12-19, and SL2a and SL2b were dropped the same day.
**Moved forward to `40389e9`, the commit `v0.6.0` names, on 2026-12-30**, on James's word ("Yes, move release"), after every test file
passed on that commit, Apple accepted a trial image of it (`v0.0.12`), and `common/check-release-move.sh` answered ok to all seven questions.
Its image: `14unch3r.dmg`, 1,508,726 bytes, sha256 `9783c7e7e7855a5e772a8b2607de91f97ed6ca6785994087911162f6b8c9229b`. It carries the
third game, so **the row 684450 of `common/games.tsv` is published from here and is never removed**, and the closing of the wrappers
(`docs/plans/wrapper-modes.md`). The first push of `release` failed (its message was not kept: the command showed only its last line) and
the page was marked latest about a minute before the second push moved the branch; the order of "Releases" below has the mark last.
**Moved forward to `225688c`, the commit `v0.7.0` names, on 2027-01-01**, on James's word ("Yes, move release"), after every test file
passed on that commit, Apple accepted a trial image of it (`v0.0.13`), QL1 and QL2 of `docs/plans/launcher-in-applications.md` ran, and
`common/check-release-move.sh` answered ok to all seven questions. Its image: `14unch3r.dmg`, 1,508,764 bytes, sha256
`1ef9dd36f58a0ff772331c963a599ef904d022d9a2a6bccc939eaea84074d028`. From it a setup from a release fetches the signed 14unch3r into
`/Applications` and compiles none. One push moved the branch (13:40), and the page was marked latest after it; the guides' link then
served that image, byte for byte.
**Moved forward to `0a5d3ae`, the commit `v0.7.1` names, on 2027-01-01**, on James's word ("Yes, move release"), after every test file
passed on that commit, Apple accepted a trial image of it (`v0.0.14`), EL1 to EL3 of `docs/plans/update-ends-in-window.md` passed on the
Studio, and `common/check-release-move.sh` answered ok to all seven questions. Its image: `14unch3r.dmg`, 1,508,791 bytes, sha256
`0df5e7074d412be0fbb1fe4201e5f86379e44ed00a3adc1ede74d01fd525f2a4`. From it an update and an install that worked end by opening 14unch3r
again. One push moved the branch (23:19), and the page was marked latest after it; the guides' link then served that image, byte for byte.
**Two rulesets on GitHub hold this since 2026-11-25** (`docs/plans/built-in-update.md`, "UD5's rulesets"): `release` cannot be force-pushed or deleted, and a pushed `v*` or `installer-*` tag can be neither moved nor deleted, by anyone, while they stand. A mistyped tag stays, so the checks under "Releases" come before the push of a tag.
`release` and the `v` tags are different names: `release` is what the pasted line installs and moves forward;
a `v` tag is a fixed name for one version, which anyone can ask for, and is never moved.

**Releases** (`docs/plans/local-files-layout.md` 3.7, decided 2026-11-09, O10). A release is an annotated tag
`v<a>.<b>.<c>` and a GitHub release whose text is that tag's section of the root `CHANGELOG.md`, copied by a
command and never typed into the page. The second number rises when a change asks someone with an install to
do or notice something, the third for fixes, and the first stays 0 until James calls a release 1.0; one number
covers the whole repo. `CHANGELOG.md` has one section per release, `## v<number> (<date>)`, newest first, under
`## Unreleased`; no other line in a section starts with `## `, and a link in a section is a full `https://`
address that names the tag. A section is read inside 14unch3r before a player says yes to an update. Each change opens with one bold sentence saying what a player will notice or must do; pointers to plans and to code come after it. A published tag is never moved or deleted: a wrong release gets a successor, its
section gains a first line on `main` naming it, and its page is made equal with
`sec <tag> main | gh release edit <tag> --notes-file -` (asked of James first). Before the commands: the commit
is pushed and on `origin/main`, and the project identity is checked (`gh auth status` shows `iosoceans`):

```bash
sec() { git show "${2:-$1}:CHANGELOG.md" | awk -v v="$1" '{ sub(/\r$/, "") } index($0, "## " v " ") == 1 || $0 == "## " v { p = 1; next } /^## / { p = 0 } p'; }
sec v0.1.0 <commit> | grep -c '[^[:space:]]'     # 0 means a mistyped heading: stop
git show <commit>:CHANGELOG.md > /tmp/changelog-to-tag.md && bash common/updates.sh --version-of /tmp/changelog-to-tag.md   # must print v0.1.0: installed Macs read this heading
git tag -a v0.1.0 -m v0.1.0 <commit> && git push origin v0.1.0
sec v0.1.0 | gh release create v0.1.0 --verify-tag --title v0.1.0 --notes-file -
```

From the release that sets the team in `common/signed-app.sh` (`docs/plans/signed-app.md`, 3.8), every release has a signed
image, in one sitting and in this order: a `--probe` of the same commit that Apple accepted (a tag cannot be taken back);
the tag; the page as above but created with `--latest=false`; `bash common/sign-launcher.sh <tag>`, on James's yes, with
`L1_SIGN_IDENTITY` and `L1_NOTARY_PROFILE` set and never printed; `gh release upload <tag> <workspace>/signed/<tag>/14unch3r.dmg`
(no `--clobber`), with the image's sha256 written here beside the release's record; `common/check-release-move.sh`, whose
sixth question fetches that image as a player would and tests it; the move of `release`; and last
`gh release edit <tag> --latest`. A bad image is never replaced: the release before it is marked latest again and a
successor follows with its own.

**Branches: only when required** (James, 2026-11-26: "branch only when required, at least until someone else joins the project"). Work is committed to `main`. A branch is cut only when something needs one: a second session working at the same time in its own git worktree, since git checks out a branch in one worktree only. `main` is not what players install (`release` is, and it moves only to a `v` tag), so unreleased work is safe there, and a live step installs from it with the root `install.sh`'s ref (`main`). A plan that names a branch is followed on `main` instead, unless it runs beside another session. The guides are the exception that stays: `common/games.tsv` points at them on `main`, so a guide's change for an unreleased feature waits for its release. Revisit this when a second person works on the project.

**A new game is a new folder in this repo:** never a new repo, never a new folder in the home directory. It is written against `common/test-game-contract.sh` (`docs/plans/launcher-first-install.md`, 3.6), and it joins three lists: its row in `common/games.tsv`, its ID and row in `common/wrappers.sh` (`l1w_games`, `l1w_row`), and its folders in `common/paths.sh`.
The only places outside the repo are `~/cs2-patch` (deployed copies and evidence, on a Mac whose install has not been moved yet: `docs/plans/local-files-layout.md`) and the two folders that replace it, the runtime folder `~/Library/Application Support/1launcher/cities-skylines-2/` (what the game runs) and the workspace `~/Library/Developer/1launcher/cities-skylines-2/` (evidence, run folders and the source trees; `bash common/paths.sh` prints both), the wrappers in
`~/Applications` and the apps the builders generate beside them (each game's app, `S734M.app` for the Windows
Steam and `14unch3r.app`: macOS and Spotlight look for apps there), from the first signed release the signed copy
a player drags to `/Applications/14unch3r.app` (`docs/plans/signed-app.md`, SA11: it is where the image's window points;
the copy updates itself there, and its old copy goes to the Trash), or, from the release that carries
`docs/plans/launcher-in-applications.md`, a setup from a release puts there, or in `~/Applications` on an account that may
not write to it (James, 2026-12-29: "we have to relocate the main app rther than leave it in the user apps folder"), the one preferences file of
`14unch3r.app`, `~/Library/Preferences/local.1launcher.window.plist` (the last game started, and, for a signed copy, the
version under which the player kept an older copy built on the Mac (`keptOldCopy`): where macOS keeps
every app's preferences; agreed 2026-11-10), one alias `~/Desktop/14unch3r`, made by `setup.sh` only when
someone says yes (James asked for a Desktop shortcut on 2026-11-10; setup never writes it over anything; a signed copy
writes it over in place only when it opens the older copy the player just moved to the Trash, so that it opens the signed one), each game's state folder under `~/Library/Application Support/1launcher/` (Surviving Mars's holds
`backup/` and `runs/`: saves and logs kept out of a public repo, among them the one copy of the saves its launcher makes before the first start in a new install, `backup/first-start-<stamp>`; and, since its installer, the copy of the launcher and of `tools/frame-fix.exe` that the game's app runs, which `scripts/setup.sh` puts there), and each game's Wine trees under
`~/Library/Developer/1launcher/` (Surviving Mars's standalone `engine/`, and the `probe-*` folders its install plan's probes downloaded into: kept off paths with a space; and, since 2026-11-30 on James's word (D2), `probe-d3d12/`, the scratch wrappers, engine copies and downloads of `surviving-mars-relaunched/docs/plans/d3d12-on-wine11.md`: kept out of `~/Applications` so that no script takes a clone for a real wrapper; and, since 2026-12-05 on James's word ("No, rebuild"), its `build/` folder: the Wine 11.16 tree rebuilt by `cities-skylines-2/scripts/build-engine-1116.sh` with `CS2_BUILD_ONLY=1`, for V1's stock `dxgi.dll` and `d3d11.dll`, to the Trash when the investigation ends; and, since 2026-12-19 on James's word (D21 and D22, "Yes, start CX1"), its `cx1/` folder (CodeWeavers' CrossOver 26.3 source archive, its unpacked Wine tree and the objects of one compile, with the probe's logs and judge) and the two engines built from it beside the other probe engines, `engine-cx263` and `engine-cx263-d3dm30`: to the Trash as that plan's CX1 and CX2 clean-up says; and, since 2026-11-27 on James's word, `workers-and-resources/`, the workspace of that game, which holds the probe wrappers of `docs/plans/workers-and-resources.md`: kept out of `~/Applications` so that no script takes one for a real wrapper; since 2026-11-29, on James's word for its probes, those two wrappers also hold Surviving the Aftermath, and the folder `sta-ap/` beside them the outputs of `docs/plans/surviving-the-aftermath.md`'s probes). Beside the state folders each game's `scripts/setup.sh` makes `~/Library/Application Support/1launcher/_update/` (`docs/plans/built-in-update.md`, 3.1; `bash common/paths.sh` prints it as `L1_UPDATE_DIR`), which holds the record of which version each game was set up from (`installed/<Steam app ID>`), what the daily check for a new version keeps (`offer`, `tried`, `notes.md`, `noted`), a file `off` that a player makes by hand to switch that check off, the lock `updating` of a running update, and the deployed copy of `common/updates.sh`; and each setup writes one file `update-dir`, a line that names that folder, beside its deployed launcher. With `docs/plans/launcher-first-install.md` (3.5 and 3.8; James agreed to the three on 2026-11-26, LFD9) that folder also holds `launcher`, the record of which version 14unch3r itself was built from (one line in the form of a game's; written from the plan's step LF1 on, by each setup after a build of the window that worked), and, from its step LF4a on, the lock `installing` of a running install with the file `installing-game` beside it, which names the game being installed. Agreed on 2026-12-22 for Surviving the Aftermath (`docs/plans/surviving-the-aftermath-install.md`, HD5; James: "Take them. They look reasonable"), and made only when that plan's build makes them: its state folder `~/Library/Application Support/1launcher/surviving-the-aftermath/`, its workspace `~/Library/Developer/1launcher/surviving-the-aftermath/`, its wrapper `wrapper-684450.app` and its app in `~/Applications`, and its app's log `~/Library/Logs/surviving-the-aftermath-launcher.log`, beside the two games' own logs there. Anything
else outside needs James's say-so first, and a line here saying where it is and why.

**Private mirrors.** Two source trees in the workspace hold commits no public remote has; each has a private
mirror on the maintainer's own git server. Where, and the push that keeps them level, is in the untracked
`CLAUDE.local.md`.

**Never search, or grant access, above a `1launcher` folder** in `~/Library`: `~/Library/Application Support` holds other apps' private data.

**Clean up after every test** (James, 2026-12-03). A test, probe or live step that leaves something behind ends by clearing it, in the same session, once its result is recorded:
- **Files it made outside the repo** (a copy or clone of a game, a scratch wrapper or engine, a download, a capture, a run folder, a git worktree in `/tmp`) go to the Trash with `/usr/bin/trash`, never `rm`. Kept are only what the record cites (logs and small outputs, the scripts that ran it) and what a later step needs; each kept thing is named in the record with its reason and how long it stays.
- **A copy made as a way back** (the clone of a game build before an update) stays until what it guards has been used, then is offered for the Trash.
- **Processes and markers:** no Steam, wineserver or game of the test left running, and no `.crash` marker its own run left.
- **Only what that session made.** Anything made earlier, or by another session, goes to the Trash only on James's word; a session lists it with its size instead.
- A capture that may show an account name goes to the Trash as soon as what was measured from it is written down.

Earned: the night of 2026-11-26 found 19.5 GB of crash dumps from earlier runs and the scratch wrapper of an earlier test still on the Studio's disk, and on 2026-12-03 a 73 GB clone of the old game build waited for a question before it went.

**Paths.** The sections below were written when Cities: Skylines II was the whole repo. A path in them,
or in a game's own file, that does not start with a folder from the table is relative to `cities-skylines-2/`.

## GitHub identity

Identity detail lives in the untracked `CLAUDE.local.md` — if that file is absent you are on a
clone or a git worktree: do not push or post until identity is set up; the `gh` invocation rule is
`cities-skylines-2/docs/agent-brief.md` § If you run `gh`.

## Personal info

Repo is intended to be publishable. Keep Steam IDs, `[U:1:<n>]` account ids, real usernames and
absolute `/Users/<name>` paths **out of committed files** — use `$HOME`, `$WINEUSER`, `<REDACTED>`.

**Test artifacts (audited 2026-08-30 — full table in `EXPERIMENTS.md` § Privacy):**

- `stdout.txt` / `windows.txt` — verified clean (only `C:\` / `Z:\` wine-internal paths). Quotable.
- `win-*.png` — Steam client windows carry the **persona name twice** (top-right, and as a nav
  item) plus the avatar. Evidence store only, **never committed unmasked**.
- `known-good.png` — a capture of whatever browser/terminal window was frontmost. **Not retained**;
  only its byte size is. It is the largest accidental-disclosure surface in the harness and its
  only datum is "the capture worked". `scripts/salvage-cells.sh` drops it automatically.
- Evidence lives in **`<workspace>/evidence/`** (the workspace: `bash common/paths.sh` prints it), outside the repo, same reasoning as
  `change-ledger.txt`. `/tmp` is volatile — salvage before a reboot eats the week's evidence.
- ⚠ **Committed images are gated by [`docs/images/AUDIT.md`](cities-skylines-2/docs/images/AUDIT.md)** — a row per
  image saying what is visible, plus its sha256 prefix, enforced by `check-experiments.py`. A new
  image with no row, or one replaced since its audit, fails `button up`. All **four** were audited
  2026-08-30 and are clean. The root `docs/images/14unch3r.svg` is not a capture and has no row: it is drawn
  by the program, and W16 checks it holds no text, image, script or link.
  The two Steam captures among them are clean only because the glyph bug was active — Steam rendered
  no text, so there was no persona name to leak — and that would have expired the moment glyphs work.
- ✅ **Handled at source 2026-08-30: the Steam persona is now a generic placeholder.** The name is a
  *label*, freely editable, so this cost nothing; and it is **account-level**, so it lands in the
  native macOS Steam app and all three wine wrappers alike, protecting captures **whether or not text
  renders**. Verify it in the **native macOS app** — no wine, so the check can't be confounded by our
  own rendering bugs (and a rendered-text shot from there says nothing about wine's glyph handling).
  Don't rename back while capture work continues, and don't re-propose this — it is done.
  Not retroactive: pre-rename captures in `<workspace>/evidence/` still carry the real name, which is
  precisely why that store sits outside the repo. Captures stay there unless deliberately promoted.
  Never mask: a mask you got wrong is worse than no mask.
- **Cheapest durable fix:** the Steam persona name is a *label*, freely editable. Set it to
  something generic while doing capture work and new captures are clean at source. A mask you got
  wrong is worse than no mask, because it looks safe.

## Model tier — this repo is where the rule was earned

> The rule is now global (`.claude/rules/engineering.md` § *Escalate the model tier by SURFACE, not
> by task*), promoted 2026-09-03 after cs2 → homeOne → isnotus. The condensed evidence lives there.
> Kept here: the two in-repo instances in full, because this is where they happened, and cs2's own
> ungated surfaces.

**Instance 1 (2026-09-03).** Execution found the behavioural defects at any tier — three hunks
carrying vendor context rather than the predicted two, `assert()` baking `__LINE__` into the object
so a comment-only edit is not byte-identical, a probe leaking a running churn on its abort path,
the exact anchor a relocated hunk needs. Every one surfaced from a build, a mutant or a
byte-compare. **The gate was the reviewer.** The top tier found what no gate can reach: a plan
asserting a 131-entry unixlib table that is really 132 — its own test gate would have failed red
for the wrong reason; an install step whose `codesign` contradicted the same plan's `cmp` outcome
test; a test stating a pass condition absent from the tool's vocabulary; cites off by one after a
table grew; five nested items missed in a census. First label use:
[#6](https://github.com/macgameport/1launcher/issues/6) — comment accuracy in the
published winemac reference, where `strip-comments.py`, the object comparison and the whole C29
battery all pass while saying nothing about whether the surviving comments are TRUE.

**Instance 2 (2026-09-03).** `check it` on `exposed-edge-live-resize.md` ran six lenses at Fable
5.1, then one fitted Opus 5 agent over the *fold*. The fitted pass found a blocker no gate could
reach: a test's pass condition named the wrong band and the wrong black-threshold for a signature
measured two sections earlier, so **its mutant could never be observed red** while the exit
criteria demanded it red. Pure cross-referencing — the plan against itself.

**cs2's own ungated surfaces:** anything published upstream (wine/DXMT patches and their commit
messages — a maintainer acts on prose, and `git apply --check` says nothing about whether a comment
is true); `check it` folds; claims about Apple/wine platform behaviour drawn from a trace rather
than from docs. **Gated — cheapest tier:** ninja builds, mutants, `cmp`/byte-compares, the C29
battery, `boot-verify.sh`.

⚠ **Promoted on FIT, not on confirmation.** At promotion nothing had been reviewed under the rule
outside this repo, so its whole evidence base is the two instances above. **Do not cite the
three-repo count as three data points.** If it fails to earn its cost somewhere, demote it.

## Deliberate deviations from sibling-repo practice

- **`.claude/rules/` in `.prettierignore`** (from meritmap, declined 2026-08-26) — Python / C / shell (20 py, 17 sh, 16 c); no package.json anywhere, so prettier can never run here. The guard exists because a repo `.prettierrc` whose `printWidth` differs from the global source's default 80 makes format-on-commit fight the session-start sync forever (diagnosed in meritmap, where it had run since 2026-08-14). Adopted in bespoke-tr, isnotus and homeOne, which have a JS toolchain that could grow a `.prettierrc`. Here it would configure a tool that will never exist. **Revisit if this repo ever gains a `package.json`.**
- **`deploy/prod-<date>` tags** (from bespoke-tr, isnotus and meritmap, declined 2026-11-16) — nothing here is deployed to a host; what reaches players is the `release` branch and the `v` tags of "Releases" above, which follow meritmap's own `v0.` tags.

@cities-skylines-2/CLAUDE.md
