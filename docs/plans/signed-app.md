# A ready-built, signed 14unch3r: download, drag into Applications, open

> **Status: check-it'd 2026-12-14 — build-ready-with-fixes (pass 3, 2026-12-16, on Fable; its fixes folded).**
> Pass 1 had said needs-rework. SA1 to SA12 are decided (section 5). Being built since 2026-12-16 (James: "Start building"); the as-built note below says how far. Drafted and reworked on 2026-12-14 on James's word
> ("Write the plan", then "Opus" after the Fable agent briefed for it stopped at its usage limit, then "Check it
> now"); pass 3 is the Fable re-read his rule for plans asks for. Tracking issue: none yet.
> Code is cited by file and function name as it stands at `main` `c4de42b`. Facts are marked **[record]** (a file of
> this repository, or a page of Apple's or GitHub's read on 2026-12-14), **[measured]** (run on the Studio on
> 2026-12-14, macOS 27.2) and **[inferred, not measured]**. Decisions carry the prefix SA, probes SP, build steps SB,
> tests ST, live steps SL.
> **SA1 decided 2026-12-14: the organisation's team signs** (James: "Organization"); **SA2 to SA12 the same day, all as recommended** (James: "Take as recommended"). The Developer ID
> Application certificate and a working notary profile are on the Studio since 2026-12-14.

> **🔧 As-built (2026-12-16):** partial, on `main`, nothing signed or released.
> - **SB1** (`updates.sh`, ST7 to ST9 as mutants 37 to 50 of `common/test-updates.sh`). Chosen while building: `--install <ID>`
>   takes `--signed` as a second word, for 3.9's sentence in `manual` and one of its own when the record is not at its place;
>   `--signed-ready` looks at all three folders, the data root among them, before it makes or removes anything; a version that
>   is none gives `unknown` and no notes.
> - **SB2** (the window; ST1 to ST4 and ST6 as mutants 115 to 134 of `common/test-launcher-window.sh`). `Own` says once which
>   copy this is, and `CopyNotice` what keeps a signed one from installing (damaged, elsewhere, misnamed, record not ready): one
>   notice feeds the foot line, its sheet, every grey tile and the menu item, ahead of all else. Text modes `--own`,
>   `--own-ready`, `--place` and `--copy-sheet`. The foot line for a misnamed copy is "This copy is not named 14unch3r. Click to
>   see what to do.", because 3.2's sentence is wider than the narrowest window; its sheet says what to do. The window reads
>   `--signed-state` since SB6.
> - **SB3** (`common/signed-app.sh`, `make-launcher-app.sh --release`; ST12 as mutants 1 to 11 of `common/test-signed-app.sh`,
>   ST10 and ST5 as mutants 14 to 24 of `common/test-make-launcher-app.sh`). The requirement text was also tried on an installed
>   app with a real Developer ID: its own team passed, another was refused. `--release` refuses `--name` and takes its program from
>   the same commit whatever `L1_WINDOW_SRC` says. `--probe-swap <new> <installed> [trash]` names the step that failed and macOS's
>   error number; the old copy goes to the Trash only with the third word, so that no test reaches the Trash. The probe's download
>   address comes with the download, in SB6, and the function that adds `--check-notarization` in SB5, its first user.
> - **SP0 passed 2026-12-16** on the Studio: a `--release` build of `v0.0.1`, ad hoc signed with the hardened runtime, in a scratch
>   home. Its own version, the fixed folder and its own tool; the folders made by `--signed-ready`; both tiles ask to install; a
>   real refresh gave `none`, the offer `v0.4.0` and `fetched`, and `--signed-state` said `behind`. Its files were unchanged
>   afterwards and its signature held, strictly.
> - **SB4** (3.6's table; `check-identifiers.sh`). ST11 as mutants 25 to 28 of `common/test-make-launcher-app.sh`, ST13 as 67 to
>   70 and 32 to 35 of the two `test-setup.sh`, ST14 as 33 to 36 of `common/test-update-games.sh`, ST15 as 17 to 21 of
>   `common/test-install-launcher.sh`, ST22 as 1 to 6 of `common/test-check-identifiers.sh`, and ST21 a case of
>   `common/test-paths.sh`: every suite that names such a script points `L1_APPLICATIONS` at `/var/empty`. Chosen while building:
>   the driver leaves a signed copy alone, with the reason in its closing line and exit 3, when the record's folder cannot be made
>   ready or the copy's version cannot be read; `--release` too is refused over a signed copy; the name is also looked for without
>   its company form. On the Studio the two new classes count 0, and the accepted residual is still 9.
> - **SB5, the tool** (`common/sign-launcher.sh`, with `l1s_notarized` and `l1s_check_image` in `common/signed-app.sh` and
>   `--binaries` in `common/check-identifiers.sh`; ST16 as mutants 1 to 23 of `common/test-sign-launcher.sh`, 12 to 15 of
>   `common/test-signed-app.sh` and 7 of `common/test-check-identifiers.sh`). Chosen while building: a version whose image is there
>   already is refused; each notary wait ends after 45 minutes; a missing timestamp or any entitlement stops it; the image may hold
>   the app and the link alone; what Apple's programs print is shown only when a step fails, its last 12 lines, with the name, the
>   team, the hash, the profile and the home folder taken out; and the whole built app, its program included, goes through
>   `check-identifiers.sh`, with `--binaries`.
> - **The screen must be unlocked for a signing run** [measured, once each way]: on 2026-12-16, with the Studio's screen locked,
>   `notarytool` found no item for the profile; after the unlock the same call answered. The tool tries the profile before it signs
>   anything, and says so.
> - **SP1 passed 2026-12-16** on the Studio (James: "Whole enchilada"): `--probe` of `0b9258c` as `v0.0.2`, on `main`. Apple accepted
>   the app's ZIP and the image, each within a minute, each with an empty issue list. `notarytool submit --wait` exits 0 and
>   answers with one JSON object whose `id` and `status` are read. Every check of 3.7 step 7 passed, and the image is 749,240
>   bytes. `codesign -d -r-` of the app shows 3.6's clauses, in order (it writes `/* exists */` for `exists` and the team without
>   quotes), ending in `subject.OU = <team>`. The app passes `l1s_check --strict` and `l1s_notarized` with its own team and is refused
>   with another. Two apps notarized by other teams are refused; with their identifiers allowed too, our team still refuses them
>   and their own teams pass, so it is the certificate that decides. The run took two hours because macOS asked for the key a second
>   time, for the image, and nobody was there; the tool now says beforehand that it may ask twice.
>   Its image went to the Trash when SP3's newer one could take its place for the rest of SP2.
> - **SP2 passed in part, 2026-12-16**, on the family iMac in an existing administrator's account (James, at the iMac). The image was
>   served by the Studio on the home network and the server stopped once it had been fetched, with Brave in place of Safari. **From
>   the image:** one question, '"14unch3r" is an app downloaded from the Internet. Are you sure you want to open it?', with "Apple
>   checked it for malicious software and none was detected."; then the window with "Drag 14unch3r into Applications, then open it
>   there." **The drag asked for no password. From Applications:** the same question once, without the lines about the image; the
>   foot line was gone; a second open asked nothing. No warning about the developer at any point.
>   **Not tried yet:** a first open with the network off, a standard account (what Finder asks at the drag), Safari, and that
>   nothing is written by a copy on the image. **Found:** there, both tiles still said "Not set up. Click to install.", though
>   nothing can be installed from the image. Fixed the same night (James: "Yes, fix it"): where the foot line says why this copy
>   installs nothing (on the image, misnamed, damaged), a tile says only "Not set up.", "In your Steam library." or "Install not
>   finished.", its tooltip the same, and VoiceOver "says why it cannot install" (mutants 135 to 138 of
>   `common/test-launcher-window.sh`). Not yet seen on screen in a signed build: the next trial image has it.
> - **SB9 begun 2026-12-17 night** (James: "Start it now"; the version his word, "v0.5.0"). The team is set in
>   `common/signed-app.sh`, read from the certificate and never printed, and `CHANGELOG.md` has `v0.5.0`'s section, which takes
>   the two entries that waited under Unreleased. With the team set, every test file passed but two whose checks said the file
>   held no team: `common/test-signed-app.sh` now checks that the file names one team of a team's form, that a caller's own is
>   replaced by it, and that a copy with it taken out finds none; `common/test-make-launcher-app.sh` that a release carries the
>   two texts of the file's team, and none when the team is taken out. **The release, in 3.8's order, each step on James's
>   word, the same night:** a probe `v0.0.11` of `c870990`, accepted by Apple and installed in `/Applications`, with every test
>   file green beside it (exit criterion 2), then moved to the Trash; the tag `v0.5.0` on `c870990` and its page with
>   `--latest=false`; `sign-launcher.sh v0.5.0` ("Yes, sign v0.5.0"), the team matching the certificate's, both accepted;
>   the upload ("Yes, upload it"), `14unch3r.dmg`, 1,508,703 bytes, sha256 `461897af…4454`, fetched back with no account
>   byte for byte; the gate, ok to all six questions; `release` moved to `c870990` and `v0.5.0` marked latest ("Yes, move
>   release"). **SL1 passed:** both addresses give the file with that sha256, and the gate said ok to all six.
>   **SL1b passed the same night** on the Studio: James ran the update from the window's offer, and the compiled 14unch3r was
>   rebuilt in `~/Applications` at 22:43, with the stamps of both games and of the launcher at `release v0.5.0 c870990`; it
>   stayed a compiled copy in the home folder, as 2.1 says ("A compiled copy behaves exactly as it does today"). A Mac changes
>   to the signed copy only by the download and the drag (SL3 on the Studio).
>   **SL3 passed on the Studio on 2026-12-18 and 2026-12-19,** with the yes first and the no after: James downloaded
>   `14unch3r.dmg` from the release page in a browser, dragged it into `/Applications` and opened it; at the question he chose
>   Move to Trash, and the compiled copy went to the Trash and the Desktop shortcut was written over in place to open the
>   signed copy. He dragged the old copy back from the Trash; the next open asked again, Keep It was remembered for `v0.5.0`
>   and the open after it asked nothing. With the answer cleared (by `defaults delete`, with 14unch3r closed: a copy left
>   open wrote its own settings back when it quit, which only an edit from outside can meet), the question came again and
>   Move to Trash moved it, with the shortcut left as it was, since it already opened the signed copy, and the update
>   folder's `launcher` stamp removed. Both games' pasted lines then ran with exit 0, each saying "the signed copy at
>   /Applications/14unch3r.app is used", Cities: Skylines II's with 10 of 10 patches and "nothing was built"; Spotlight
>   knows one 14unch3r app; and both games reached their menus from it and quit (James, 2026-12-19).
>   **SL2a and SL2b were dropped the same day** (James: "Drop it", twice; the table says what covers each). **SL4 passed on the
>   iMac on 2026-12-19:** in one administrator's account James moved the `v0.0.10` probe copy to the Trash, downloaded
>   `14unch3r.dmg` from `releases/latest/download` and dragged it into `/Applications`; its first open there brought macOS's
>   question about an app downloaded from the Internet, and both games as grey tiles. In the iMac's other administrator's
>   account the same copy opened with no question from macOS, its own window showed both games as grey tiles, "Not set up.
>   Click to install.", and a click on one asked before any install. So the guides may link the image (exit criterion 4);
>   SL4's other half, the release page offered to that account, comes at SL5's release.
>   **The guides lead with the download since 2026-12-19** (James: "Yes, apply it", to a draft he read): the root
>   `README.md`'s first quick start is the image, `releases/latest/download/14unch3r.dmg`, with the pasted line kept below
>   it; both `INSTALL.md`s open "The quick way" with three steps "With the download", and their update paragraphs say a
>   downloaded copy updates itself; the roadmap's item for this plan is taken out; `CHANGELOG.md` has the line under
>   `## Unreleased`. Neither says Apple checked a game's install.
> - **SP2 passed, 2026-12-17 night**, on the family iMac in the same administrator's account (James: "i am at the imac"). The
>   `v0.0.10` image (signed at `6b4aa89`) was served once by the Studio on the home network, fetched whole by Brave, and the
>   server stopped by itself. Dragged into Applications without opening it from the image, the image ejected, **Wi-Fi off**,
>   then opened: one question, the same words as on 2026-12-16 ("Brave downloaded this file today at …" and "Apple checked it
>   for malicious software and none was detected"), Open, and the window: both games as grey tiles, "Not set up. Click to
>   install.", and the foot line of the offer this account had kept. **Not tried, and not to be** (James: "brave is fine"):
>   Safari; a standard account (struck, above); that nothing is written by a copy on the image is the window's tests' alone.
> - **SP3 passed 2026-12-16** on the Studio, in James's account (an administrator's), so **SA3 is (a): a signed copy replaces
>   itself where it can**. Two probes of `71c82d0`, `v0.0.3` and `v0.0.4`, were both accepted by Apple. James dragged the older in
>   from a quarantined image and opened it (one question, the usual one), and left its window open. Then, by the app's own
>   process, started with `open -n <app> --args --probe-swap`: the copy, the checks and the one `RENAME_SWAP` gave `swapped` in
>   `/Applications` and in `~/Applications`, the second on a copy made by `ditto`. macOS asked nothing (James: "no questions");
>   the new bundle passed `l1s_notarized`, carried no quarantine mark, and no hidden folder stayed. The same version again was
>   refused (`failed`, `version`). **Opening the new copy:** `open` while the old one runs only brings the old one forward;
>   `open -n` opens the new one beside it; `open` after the old one has quit opens the new one. So 3.5's step 8 is `open -n`, then
>   the old one quits. **Not done:** (b) and (c), because only the window's own process may do it and it can; the lists of App
>   Management and Full Disk Access, which a session cannot read (the app that made the change was new on this Mac that evening);
>   and an account that did not drag the app in, which 3.5 sends to the release page anyway.
>   **Found, for SB7:** with a compiled copy in `~/Applications` too, James's Desktop alias opened that one beside the signed one:
>   two windows, two programs, one identifier. It is what the question about a compiled copy (3.6) is for.
>   **Kept:** `v0.0.4`'s image, in `<workspace>/signed/v0.0.4/`, for the rest of SP2 (it has the tile words fixed since `v0.0.2`);
>   it goes to the Trash after that. Every other copy is in the Trash, and the Studio's update record is as it was before.
> - **SB6 built 2026-12-16** (James: "Yes, build it"); SP6 passed on 2026-12-17 (below). The window reads `--signed-state` beside
>   every state line (`OwnState`), one pure function says which of five things is offered (`offered`: none, games, own, page, both),
>   and `Replacement` does 3.5's steps 1 to 7 off the main thread, under a sheet whose one button stops it. `probeSwap` and the
>   update share `refusal` and `exchange`. ST17 and ST18 are `common/test-launcher-replace.sh`, a suite of its own (mutants 1 to
>   32), because it needs a second compile, a server and disk images. It fetches over 127.0.0.1 with the real `curl`, attaches real
>   images and makes the real exchange. The refused exchange is a home on an HFS+ volume, which has no `RENAME_SWAP` [measured].
>   **Chosen while building:** a live `installing` or `updating` is met at the lock, with the tool's own sentence ("An install is
>   running in Terminal. …"), and not by offering the release page: it passes by itself, so it is not a failure and is not
>   remembered as one. A game in use does not hold up 14unch3r's own update, only the games'. While the copy is behind and can
>   replace itself, the sheet says that the games' update comes after. A hidden folder that a window killed in the middle left
>   behind goes at the next update. Cancel after the exchange comes too late: the new copy opens. Quitting waits ten seconds at
>   most for the clean-up. When the lock cannot be written (a full disk) the tool says that, and no longer that an update runs.
>   A text mode `--probe-update [--update-dir <dir>] <version> [<seconds>]`, in probe builds alone, runs it without the Trash.
>   **Read by one agent that had not seen the work** (2026-12-16, on the finished code): no way found for a copy that fails the
>   requirement to stay installed, but for a double failure. Folded the same night: when the check at the final path fails and the
>   old one cannot be put back, the old one is kept beside it as `14unch3r before the update.app` (it was deleted); the version
>   fetched is the one its sheet spoke of, though a later answer came while it was up; after a copy was refused (signature, version,
>   macOS, nothing there) the release-page sheet says why and tells nobody to drag that in; and a copy whose own standing cannot be
>   read offers nothing. **Kept as they are:** the copy's 120 seconds are looked at between files, and the signature checks have no
>   limit (Quit works within ten seconds); a window that is killed can leave the image mounted and its temporary folder until the
>   Mac restarts.
>   **Run the same night:** all 32 mutants red, those of the two other suites this step touches too, and every test file of the
>   repository exit 0 (`test-paths.sh` only because it lists tracked files: it failed once the new suite was committed, and was mended on
>   2026-12-17) but `surviving-mars-relaunched/tools/test-game-running.sh`, which refuses to run while the game is being
>   played, as it was; nothing it tests has changed.
>   **What no test reaches, and SP6 was for:** the sheets on a screen, the button and Cancel, quitting in the middle, the old copy in
>   the Trash, and the reopen. To try there also: Update while an install runs (its answer comes while the first sheet is closing), and
>   Command-Q in the middle of a download.
>   What SP6 tried is in the next point.
> - **SP6 passed 2026-12-17** on the Studio, in James's account (an administrator's), his hands on the buttons (his yes: "Yes, next
>   time", then "studio is unlocked"). `v0.0.5` and `v0.0.6` were signed at `ae2c189` and accepted by Apple; nothing was uploaded.
>   The image came from a server on 127.0.0.1 behind a 302, whose log and a watcher on the Mac's state are the evidence, beside
>   what he said. With `v0.0.5` in `/Applications`, in this order: **Cancel** and **Command-Q** in the middle of a download; **Update while an
>   install was noted as running** (no download was asked for); **a download that broke off** half way. After each the copy was
>   whole and still `v0.0.5`, with no hidden folder, no lock, no temporary folder and no image left, and he says each did what it
>   should. Then, opened again, **the whole update**: the new copy was in place within 5 seconds of the download and open within
>   14, by itself; the old window was gone, `v0.0.6` was sealed, stapled and "Notarized Developer ID" to macOS, its state was
>   `unknown` with no offer, and nothing was left mounted, hidden or locked. He mentioned no question from macOS (asked to say so if there was one).
>   **Found:** a key prompt left open for 36 minutes made the signing fail ("timestamps differ"), with nothing sent to Apple; the
>   same trial number was used for the run after it, since nothing with it existed. His first try at Cancel and quit reached no
>   server, so it was done again: what a person reports and what the server saw are both needed. **Put back:** the record as it
>   was, file by file; both images and the installed copy in the Trash; the two logs stay in `<workspace>/signed/sp6/`. **Not tried here:** a standard account, and the update of
>   the games after 14unch3r's own (SL5).
> - **The window of the disk image built 2026-12-17.** James, on seeing the image of `v0.0.5`: "other install screens of other apps
>   have larger icons and looke cooler and more freindly. can we make ours better?"; on the picture of a trial: "Yes, build it
>   in". `launcher-window --image-background` draws the picture from the window's own gradient and mark and prints the six
>   measures; `common/image-window.py` writes the volume's `.DS_Store` by them, with Finder never asked; `common/sign-launcher.sh` makes the
>   image writable first, lays it out, then converts it (3.7, steps 1, 5 and 7). The image is HFS+ now, the form the layout was tried
>   in. ST16's mutants 24 to 31 and the window suite's 139 and 140 are its tests, and what Finder makes of it was looked at on macOS
>   27 in Dark Mode. **Found:** Finder writes the names in black over a picture, in Dark Mode too, so each has a light plate; and the
>   alias and bookmark macOS itself makes for the picture hold the signing Mac's disk name, its identifier and the image's path,
>   so the alias is written by hand and the finished look goes through `check-identifiers.sh`. **Not looked at:** Light Mode, an older
>   macOS, and an image made by a real signing run; the next one (SP4, `v0.0.7`) shows the last.
> - **SB7 built 2026-12-17** (James: "Yes, build it"), before SP5, which the table puts first: SP5 now runs with SP4, with the
>   question's own move in place of a move by hand. At open, after the update parts, a signed copy installed and whole asks
>   about `~/Applications/14unch3r.app` when `oldCopy` finds it (a real folder, the identifier, no SharedSupport, failing
>   `L1Requirement`), unless the player kept it under this version (`keptOldCopy` in the window's preferences file); not over
>   another sheet or a start, and then at the next open. `retire` does the yes in 3.6's order, off the main thread, with
>   `NSWorkspace.recycle`; a failure is said and changes nothing, and a move that worked says nothing. Text modes `--old-copy`,
>   `--old-copy-sheet`, `--old-copy-answer`, and `--old-copy-move` in probe builds only, with a folder of the test's in place of
>   the Trash. ST19 is `common/test-launcher-replace.sh`, mutants 33 to 41. **Chosen while building:** the words, "Keep It"
>   first (it is what Escape gives in every sheet of the window, and the default) and "Move to Trash" second; the sheet's text
>   says that macOS may ask about the Desktop folder, and that a kept copy is asked about again after the next update.
>   **Not looked at:** the sheet on screen, macOS's question about the Desktop, and Put Back from the Trash; SP4 and SP5 see them.
>   **SP5 and SP4 have James's word for his next time at the Studio** (2026-12-17, "Yes, next time"): one signing run as
>   `v0.0.7`, then the question with a compiled copy in `~/Applications`, the Desktop shortcut, Put Back, and the image's window.
> - **SB8 built 2026-12-17** (James: "Yes, build it"). `common/check-release-move.sh` asks a sixth question when the
>   `common/signed-app.sh` of the commit, or of `origin/release`, has the team set (read from that revision, never from the
>   checkout): it fetches the tag's `14unch3r.dmg` with `curl -L` over https, with no account, under 50 MB, and holds only when
>   `l1s_check_image`, `l1s_notarized` on the app in it (attached read-only in a temporary folder, and detached), and
>   `l1s_version` give the tag and the commit. No image (the answer's code is named), no answer, an image that cannot be
>   opened, and a commit no tagged release names each fail; the team is never printed. On `main` today it says no image is
>   asked for. ST20 is in `common/test-check-release-move.sh`: 14 cases against a server on 127.0.0.1 standing in for the
>   release pages (a redirect first, as GitHub's), real disk images and a stand-in `codesign`; mutants 12 to 20, every one
>   observed red with the eleven before them. The root `CLAUDE.md` gained the signed app's published names, the release order
>   of 3.8 under "Releases", SA11's line, `keptOldCopy` in the preferences file's description, and the alias's new rule. Both
>   guides' uninstall lines say to move a 14unch3r in `/Applications` to the Trash in the Finder: true on every Mac today,
>   so it does not wait for the release (the root `CLAUDE.md`'s rule for a guide's change for an unreleased feature). **Chosen
>   while building:** the Finder, not `rm`, for `/Applications`, which a standard account cannot write; GitHub's immutable
>   releases were not switched on (they are a GitHub setting, on James's word, and the order above holds without them).
> - **SB9 waits for the live steps** (James, 2026-12-17: "Wait for them"): the rest of SP2 on the iMac (a first open with
>   the network off) and what SP4 could not try on the Studio come before the first signed release.
> - **SP4's other parts, 2026-12-17 evening**, on the Studio, James's hands (James: "Yes, sign v0.0.9"). `v0.0.9` was signed at
>   `8e48137` and accepted by Apple; nothing was uploaded. **After Don't Allow** (James switched 14unch3r's Desktop access off in
>   Privacy & Security, which is what Don't Allow leaves): Move to Trash moved the compiled copy, macOS asked nothing, and the
>   window said nothing, but **the Desktop shortcut was left opening the copy in the Trash**, and Finder then says it "can't
>   be opened because the original item can't be found", with Fix Alias and Delete Alias. Fixed the same night (James: "Yes, fix
>   it"): when the Desktop is there and cannot be listed, the old copy still goes, the alias is left as it is, and the window says
>   "The older 14unch3r is in the Trash." with why and what to do (`desktopUnseen`, the outcome `unseen`; ST19's two new cases,
>   mutants 42 to 44, and 36 brought up to date). Its live check passed the same night with `v0.0.10`, signed at `6b4aa89` (the
>   first run stopped at the signing, Apple's timestamp service off by 41 minutes while this Mac's clock was right; the second
>   was accepted): with the Desktop access still off, Move to Trash moved the copy and the window said the shortcut may open
>   nothing. Put back as before; the update record equal to the copy made first. **An install in
>   Terminal:** with Surviving Mars's own app moved aside (its wrapper kept), its tile said "Install not finished. Click to carry
>   on."; the question came, Carry On opened Terminal, the published line ran its seven steps and ended "Installed", and the
>   setup of `v0.4.0` built a compiled 14unch3r again in `~/Applications`. macOS asked nothing. The `.command` file was in the
>   app's temporary folder, mode 755, with **no quarantine mark** (its one extended attribute is the last-used date), and was
>   run by Terminal's login shell; it was gone at the end, as written. Its shell's environment was not read: the install had
>   ended before the second look. **`v0.4.0`'s builder at a signed copy in `~/Applications`** (run from a worktree of `v0.4.0`):
>   exit 0, and it put a compiled copy in the signed copy's place with nothing said, an `Info.plist` equal to the one a setup
>   writes. Only a setup older than the release with an image does this; the signed copy in `/Applications` is not touched.
>   **Put back:** both test copies in the Trash, the compiled copy in `~/Applications` (the one `v0.4.0`'s builder made) and the
>   shortcut opening it; the update record kept as the install left it (both stamps `release v0.4.0`, a new time). Left:
>   14unch3r's Desktop access is off. **SP4 is done.** Its last part, the environment of the Terminal 14unch3r starts, is dropped (James, 2026-12-17: "Drop it"):
>   the install ran to its end, and the list would change nothing a player meets.
> - **No live step uses a standard account** (James, 2026-12-17: "most users are admins on their own machines, especially
>   if they are installing games"). Struck from SP2, SP4 and SA12; SL4 is a second administrator's account. The code for a
>   standard account stays as built and tested (3.5: it is offered the release page; the guides send it to the Finder), and
>   the "Not tried" lists above that name one are history, not work left.
> - **SP5 passed and SP4 passed in part, 2026-12-17**, on the Studio in James's account (an administrator's), his hands on the
>   buttons ("studio is unlocked"; v0.0.8 on his "Yes, build it and sign v0.0.8"). `v0.0.7` was signed at `c707f3f` and `v0.0.8`
>   at `30dc90d`, both accepted by Apple; nothing was uploaded. **The image's window** from a real signing run looks as the trial
>   did. **The question** came at the first open of each, over the window, with the compiled copy made by a real setup in
>   `~/Applications` and the Desktop alias that setup made in Terminal. After Move to Trash macOS asked once, in the words
>   "“14unch3r.app” would like to access files in your Desktop folder." with the app's own reason under them, and James chose
>   Allow; at `v0.0.8` nothing was asked. **SP5:** with the compiled copy in the Trash, Spotlight finds only the signed copy and
>   Launch Services gives it for the identifier (it still lists the one in the Trash beside it). Opened from the Desktop
>   alias afterwards: one window. **A refresh:** Check for Updates gave the signed copy's own sheet ("A newer 14unch3r is out",
>   `v0.4.0`, as for any trial version). **A game start:** Surviving Mars started from the signed window and reached its menu (its
>   launcher offered a waiting Steam update first; James chose Play anyway). **Found, and fixed in `30dc90d`:** at `v0.0.7` the
>   move of the alias to the Trash was refused ("You do not have permission to move the file “14unch3r” to the trash."), on a
>   Desktop kept in iCloud Drive; a scratch alias there went to the Trash from a shell, so the refusal is the signed copy's.
>   The alias is now written over in place (3.6 step 3), and at `v0.0.8` it was: the same file, opening the signed copy.
>   **Found:** Finder offers no Put Back for what `NSWorkspace.recycle` moved, nor for the copy SB6's update leaves in the Trash
>   (its folder, the hidden one, is gone); both can be dragged back by hand, which is how the compiled copy came back twice. Two
>   copies of the same name in the Trash are told apart only by Get Info's version. **Put back:** the compiled copy in
>   `~/Applications`, the alias opening it (written over in place), the update record equal to the copy made first (the signed
>   copy had removed `launcher` and changed `offer` and `tried`), both test copies and images in the Trash. Left: 14unch3r's leave
>   for the Desktop folder, in Privacy & Security, which James may take away there. **Not tried:** Don't Allow at the Desktop
>   question, an install in Terminal (every game of the table is set up on the Studio), `v0.4.0`'s builder at a signed copy in
>   `~/Applications`, a standard account; they stay SP4's.
> - **A signing run asks for the key at each signature unless "Always Allow" is chosen** [measured]: "Allow" covers one signature,
>   and a run has two.
> - **Until the team is set (SA8) nothing of SB4 can be met on a player's Mac:** `l1s_find` says no everywhere, so every script
>   does what it did.
>
> **Verify against:** `common/updates.sh`, `common/test-updates.sh`, `common/launcher-window.swift`,
> `common/test-launcher-window.sh`, `common/test-launcher-replace.sh`, `common/test-paths.sh`, `common/signed-app.sh`, `common/test-signed-app.sh`,
> `common/make-launcher-app.sh`, `common/test-make-launcher-app.sh`, `common/install-launcher.sh`, `common/update-games.sh`,
> both `scripts/setup.sh`, `common/check-identifiers.sh`, `common/sign-launcher.sh`, and their suites.

This is the "signed-app plan" that three places wait for: LFD2 in `docs/plans/launcher-first-install.md` (14unch3r
"compiled on the player's Mac until we are a registered developer"), the root `README.md`'s roadmap, and
`docs/plans/launcher-all-accounts.md`, whose section 2 (N1 to N9) lists what it needs of this plan (section 4 here).

## 0. What James asked for (2026-12-14)

"How easy would it be to make the software install drag and drop now that I am an apple developer", and, after the
answer (signing is about a day; fitting it to how this project installs and updates is a plan), "Write the plan".

## 1. What it is, and what decides it

A player opens the project's release page, downloads `14unch3r.dmg`, opens it, drags 14unch3r into Applications and
opens it. macOS asks once whether to open an app downloaded from the internet, and the window opens with every game
of the table as a tile: grey for a game that is not set up, as today. A click on a grey tile starts that game's
install in a Terminal window, as today. Nothing is typed and nothing is compiled before the first window.

- **The window is today's program,** compiled from `common/launcher-window.swift` at a release's tag, signed with a
  Developer ID, notarized, and put in a disk image. No second program is written.
- **The games' installs are today's:** the window hands the game's published line to Terminal (`updates.sh
  --install`).
- **The pasted line stays,** and so does the compiled copy of everyone who has one. **A compiled copy behaves exactly
  as it does today:** every new rule below is for a signed copy only, unless it says otherwise.

**What decides is the ease check (SL2a):** someone who is not James installs 14unch3r from the release page alone,
with nothing typed. A download that passes every test and fails this is not linked from the guides. **Dropped on
2026-12-19** (James: "Drop it"), after he was told what it alone measures: whether someone new to the project gets from the
link to a working 14unch3r without help. The guides will lead with the download without anyone having watched a newcomer
use it; what a player meets instead is SP2's dialogs and the guides' own words.

**What it saves, said plainly.** It removes the wait before the first window: today Apple's Command Line Tools (a box
from Apple, then ten minutes or more) and a compile (27 s cold, 4 s warm, `launcher-first-install.md` LP1). **It does
not remove Apple's tools from a game's install.** Cities: Skylines II needs them for `python3`, Surviving Mars for
`nm` (`TOOLS_PART` in each `scripts/install.sh`), and both compile `common/launch-progress.swift` at setup
(`cities-skylines-2/scripts/make-shortcut.sh`, `surviving-mars-relaunched/make-app.sh`). Apple's box moves from before
the first window to the first game's install. Removing it there is out of scope (section 11).

**What the signature vouches for, and what it does not.** It vouches for the window, its table of games and its update
tool. It does not vouch for the installers: they are fetched from the branch `release` over HTTPS and run unsigned, as
with the pasted line today. Whoever controls that branch controls what a signed copy installs, under an app that
carries the organisation's name. What protects it is what protects it now: the rulesets, the release gate and the
GitHub accounts. The release page and the guides never say or imply that Apple has checked a game's install.

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| 14unch3r is compiled into `~/Applications/14unch3r.app`. It has the linker's ad hoc signature and no `Contents/_CodeSignature`, and `codesign --verify --strict` on it fails. Built with no `-target`, the Studio's copy needs macOS 27.2 | `common/make-launcher-app.sh`; [measured] | A downloaded copy must be signed and notarized to open without Open Anyway, and must be compiled with a target, or it opens on no older macOS |
| `Info.plist`: identifier `local.1launcher.window`, `CFBundleVersion` the constant `1.0`, `LSMinimumSystemVersion` 14.0; `L1UpdateDir` is added when the update tool is deployed | the builder's heredoc and the lines after it | Nothing can be written after signing (N1), so a signed copy finds its folder another way (3.2) |
| `own_app` accepts an absent target, or a real folder with the identifier and no `SharedSupport` | `make-launcher-app.sh` | It would accept a signed copy in `~/Applications` and compile over it (3.6) |
| Each game's setup runs the builder, into `~/Applications` unless `SM_APP` names a place; any non-zero exit is "not built", and `launcher_stays` then says the window "will go on offering this update until it can be built" | both `scripts/setup.sh` | False for a signed copy, which needs its own exit code and sentence (3.6) |
| Cities: Skylines II's setup makes the Desktop shortcut and names 14unch3r in its last line only when it built the window itself | `desktop_step`, `WINDOW_BUILT`, `WINDOW_APP` | Both would be lost with a signed copy (3.6) |
| The update's driver rebuilds 14unch3r when its stamp follows the fetched line and is older | `common/update-games.sh`, `the_launcher`, `launcher_app` | It must leave a signed copy alone, and say something true (3.5, 3.6) |
| The state's installed version is the **lowest** among the games' stamps and `launcher`; in the state `ready` both the window (`clickAnswer`, `.tellUpdateFirst`) and the tool (`l1u_install`) refuse every install | `common/updates.sh`, `_l1u_state`; `launcher-window.swift` | **A signed copy counted there and not yet updated would block every install** (3.3) |
| In the states `off`, `none` and `manual` nothing is fetched | `l1u_refresh` | A signed copy on a Mac with one game set up from a checkout would never learn of its own update (3.3) |
| With no tool, a click on a grey tile opens the game's guide in the browser | `clickAnswer`, `.guide` | A dragged copy on a Mac with nothing set up must carry its own tool to install anything (N5) |
| The tool is run with `L1_UPDATE_DIR` set to the tool's own folder, and with the window's whole environment | `askUpdate`, `runChild` | Folder and tool must be told apart (3.2); a signed copy builds the child's environment itself |
| Run by hand with no `L1_UPDATE_DIR`, the tool uses the folder it lies in; it makes no folder (`l1u_own` only checks, `install-launcher.sh` makes them) | the last block of `updates.sh` | Inside a bundle that would write into the signed app (3.2) |
| `l1u_install` refuses unless the record's folder is the default one and exists | its here/there test | The folder must be made before the first click (3.3) |
| The window lists apps in `~/Applications` and in the folder it lies in | `windowFolders` | In `/Applications` it would show any app there with the project's marker (3.2) |
| The window never writes over an existing alias | `makeAlias`, `aliasState` | Replacing the project's alias needs its own rule and test (3.6) |
| `release` moves only to a `v` tag's commit, after `common/check-release-move.sh`'s five questions, which use only `git` | root `CLAUDE.md` | 3.8 adds a question that needs the network |
| The Studio has Xcode with `notarytool` and `stapler`; one valid Developer ID Application identity is in the keychain, no Developer ID Installer identity (not needed here, SA2); `notarytool history` with James's profile answers, with no submission yet | [measured] | The identity and the profile are given at run time and their names are not written here |

## 3. Design

### 3.1 The bundle

Built from a clean copy of a commit (3.7), never from a working tree:

| In the bundle | From | Notes |
|---|---|---|
| `Contents/MacOS/launcher-window` | `common/launcher-window.swift`, `-target arm64-apple-macos14` | The only code. Hardened runtime, secure timestamp, no entitlement |
| `Contents/Resources/games.tsv`, `updates.sh`, `14unch3r.icns` | `common/`; the icon drawn as today | `updates.sh` is new here (N5). A `--release` build fails when the icon fails |
| `Contents/Info.plist` | the builder's heredoc | As today, plus: `CFBundleShortVersionString` and `CFBundleVersion` (the version without its `v`), `L1Commit` (40 hex digits), `L1Requirement` (3.6's requirement text for the app, `and notarized` in it), `L1ImageRequirement` (the same for the image's identifier, without `notarized`) and `NSDesktopFolderUsageDescription` (3.6's alias). Never `L1UpdateDir` |

The builder's new form is `make-launcher-app.sh --release <version> <commit> --dest <folder>`. It refuses a version or
commit that does not match `_L1U_VER` or `_L1U_COMMIT`, refuses without `--dest`, and refuses `~/Applications` and
`/Applications` as the destination. A compile that fails is exit 1 here, not 3.

**The team in the two requirement keys** comes from `L1_SIGN_TEAM` when `sign-launcher.sh` sets it, else from
`signed-app.sh` (3.6). With neither, they are not written, and such a copy never replaces itself and never asks about a
compiled one. **The window holds no test path:** what a copy must satisfy is sealed data, and only the builder varies it.
For suites `L1_TEST_REQUIREMENT` and `L1_TEST_IMAGE_REQUIREMENT` give the two texts. `sign-launcher.sh` refuses to run with
either set, and 3.7 step 7 and the gate compare both keys of the finished app, as text, with what `l1s_keys` gives (3.6).

**A probe build** is one of version `v0.0.<n>`, compiled with `-D L1_PROBE`. Only it holds (a) the text mode `--probe-swap
<new app> <installed app>`, which does 3.5's steps 5 to 7 with every check of step 6 but "is the offer" (a probe is valid for
ever, so it must not be a tool that puts any bundle over an installed one), and (b) the download address
`http://127.0.0.1:<port>/14unch3r.dmg`, the port in its key `L1ProbePort`, which the builder writes from `L1_PROBE_PORT`, in place of GitHub's, fetched with `--proto '=http'`. A build of any other
version has neither in it (ST10).

**The identifier stays `local.1launcher.window`** (SA4), so the scripts keep one test and the preference file carries
over. Its cost: two copies can exist under one identifier (3.6 ends that), and a privacy permission given to a
compiled copy does not carry to the signed one. [record]

**"A signed copy", asked by the window about itself,** is a bundle that has both `Contents/_CodeSignature` and the key
`L1Commit`. It says which kind of build this is and is never used to judge another bundle. At start a signed copy
checks its own bundle, resources included, with the Security framework and **without the strict flag**: a Finder colour
label on the app fails the strict check and passes this one, and a changed `updates.sh` fails both [measured]. If the check
fails it has no tool, and says to download 14unch3r again. (Changing a sealed `updates.sh` does not stop the program from starting [measured], so
macOS does not do this for us.)

### 3.2 The folder and the tool

One function gives the pair (record folder, tool), and the window and every text mode use it. `askUpdate` and its
callers take the pair instead of a path.

| | Folder | Tool |
|---|---|---|
| A compiled copy, as today | `--update-dir`, else `L1UpdateDir`, else none | `<folder>/updates.sh` |
| A signed copy | `--update-dir` (tests), else the fixed folder `$HOME/Library/Application Support/1launcher/_update` | its own `Contents/Resources/updates.sh`, always |

- The fixed folder is the third spelling of one rule: `common/paths.sh` and `_l1u_default_dir` in `updates.sh` are the
  others. ST1 holds all three equal, and `common/test-paths.sh`'s exact list of files that may spell a root goes from
  sixteen to seventeen. Overrides of the roots are not seen by a signed copy; only tests use them.
- **A signed copy starts its tool as `/bin/bash -p`** with an environment it builds itself: `HOME`, `TMPDIR`, a fixed
  `PATH`, the locale, `USER`, `LOGNAME`, `SHELL`, `SSH_AUTH_SOCK` and `L1_UPDATE_DIR`. So `BASH_ENV`, `L1_CURL`, `L1_OPEN` and
  `L1_SYSCTL` from outside do not reach it, and it ignores `L1_OWNED_HELPER`. (The tool itself needs only `HOME`, `PATH` and
  the folder [measured]. The rest is for a Terminal that `open` starts, which may inherit it [inferred, not measured;
  SP4].) **Tests get their recorders in by changing the built bundle and signing it ad hoc again:** its own
  `Resources/updates.sh` is moved to `updates-real.sh`, the case failing if it is not there, and a small `updates.sh` takes
  its place that sets `L1_OPEN` and `L1_CURL` and `exec`s the moved one (as a child, the tool's parent would not be the
  window, which the lock's options ask).
- `updates.sh`, run with no `L1_UPDATE_DIR` from a folder ending in `.app/Contents/Resources`, uses the default folder.
- **Installed or not.** A signed copy counts as installed when the real path of its bundle is
  `/Applications/14unch3r.app` or `$HOME/Applications/14unch3r.app`. Anywhere else (the mounted image, Downloads, a path
  macOS made up for it) it shows "Drag 14unch3r into Applications, then open it there" in the foot line and as the
  answer to a grey tile, ahead of every other answer and of the update's line. It then makes no call to the tool that
  writes or fetches: no `--signed-ready`, no `--refresh`. It asks nothing about another copy, and does not update itself. Games that
  are set up still start. Apple gives no supported way to ask whether an app was moved to a made-up path [record], so
  the rule names the two good places and no bad ones. A third answer: in one of the two folders under another name (Finder's
  "Keep Both" gives `14unch3r 2.app`), it says "This copy is not named 14unch3r. Put it in place of the other one in
  Applications", and is otherwise as not installed. `$HOME` here and in the fixed folder is what `windowFolders` reads: the
  environment's `HOME`, else the account's home. The test is a pure function of the bundle's path, the home and the
  applications folder, each resolved to its real path first; a text mode gives it all three, so a test can reach it.
- A copy in `/Applications` lists the account's `~/Applications` only, and not `/Applications` itself.

### 3.3 The signed copy keeps no stamp

**A signed copy's version is in its own sealed bundle and nowhere else.** The window knows its own, and the scripts read it
with `l1s_version` (3.6). The record holds the games' stamps and, for a compiled copy only, `launcher`. So the state line is
today's, unchanged, and speaks for the games. `updates.sh` gains, which its contract allows (3.5 adds the lock's two):

| Call | What it does |
|---|---|
| `--signed-ready` | Makes the record's folders if they are absent, by the rules of `install-launcher.sh`, checks them (`l1u_own`), and removes `launcher`. Answers `ready`, or `failed` TAB a sentence. Sourced, it is `l1u_signed_ready` |
| `--signed-state <version>` | `behind`, `current` or `unknown`, TAB that version, TAB the offer. `unknown` with no offer, or while the file `off` is there |
| `--refresh --signed [--now]` | As `--refresh`, but it fetches in `none` and `manual` too. `off` still fetches nothing |
| `--notes --signed <version>` | The notes of every version newer than that one |

**Why `launcher` is removed:** left from a compiled copy it would count in the lowest version, and an old one would hold the
state on `ready` and refuse every install. A signed copy that is behind never does that, since nothing in the record says so.

**Run on 2026-12-16** in a scratch copy of the tool with these four added: games {none, current, behind, from a checkout, off,
off and from a checkout}, window {current, behind}, with and without an old `launcher`, 24 cases. Installs opened for none,
current and off, and were refused for behind ("update first"), from a checkout, and off with a checkout, as today. The fetch
came once in every case but `off`. `--signed-state` and the notes were right in all. `test-updates.sh` passed unchanged.

**When they are called.** At open the window checks itself (3.1), then runs `--signed-ready` off the main thread, **before any
other call to the tool.** `answered` stays false for every caller, `applicationDidBecomeActive` among them, until it returns:
a click waits. On `failed` the tiles of installed games work, a grey tile answers with the tool's sentence, and there are no
update parts. Then `--refresh --signed`, and `--signed-state` beside every reading of the state line. The menu item "Check for
Updates…" asks `--signed-state` first: `behind` gives the signed copy's sheet whatever the games' word is. `current` with the
word `none` says that this version is the newest, with the signed copy's own number.

### 3.4 First open

1. macOS's question for a downloaded app. SP2 records its words and whether it comes once.
2. The window, its check of itself, the record's folders (3.3). On a Mac with nothing set up every tile is grey; a click asks the
   install's question, and a yes hands the published line to Terminal.
3. If a compiled copy is there, the question of 3.6.

### 3.5 Updating

**The window first, then the games.** The signed copy asks `--signed-state` beside the state line.

| Signed copy | Games | What the player is offered |
|---|---|---|
| current | current | Nothing |
| current | `ready` | Today's sheet; its words leave 14unch3r out |
| behind | any | "A newer 14unch3r is out", with Update. After the reopen the state line offers the games' update, if there is one |
| behind, and it cannot replace itself | `ready` | Both: a button that opens the release page ("drag the new one over the old one"), and today's update of the games |
| behind, and it cannot replace itself | not `ready` | The release page button alone; Terminal is not opened |

In every row a grey tile installs, unless the games themselves are `ready` (update first) or `manual` (refused as
today).

**It can replace itself** when SP3 finds a way macOS allows, and, asked each time before anything is downloaded: it is
installed (3.2), the bundle is this account's own, and its folder can be written to. A live `installing` or `updating` is met
at step 1 instead, with the tool's sentence and nothing fetched (SB6). A standard account, or a second administrator with a copy someone else dragged in, gets the
release page. **So the release-page form is built whatever SP3 finds** (SA3).
**A replacement that failed counts as "cannot replace itself" until the window is next opened.** So after any failure the
release page is offered, and the games' update with it when the games are `ready`; otherwise a signature that is refused
each time would hold the games' update back for good.

**How it replaces itself.** Each step that fails stops the update, shows one sentence, and leaves the installed copy as
it was. Every way out, quitting among them, detaches the image, removes the folders it made and lets the lock go. A button
cancels the download, and `hdiutil` and the copy each have 120 seconds, so that nothing that hangs can hold the window.

1. Take the lock `updating` for the window's own process: `--signed-lock <pid>`, `--signed-unlock <pid>`. `l1u_lock_take`
   and `l1u_lock_release` gain an optional second argument, the holder, which is `$$` when absent: run as a child they
   would lock for a process that is gone as soon as it answers [measured]. The options refuse a number that is not the
   tool's own parent. As in the driver, the lock is taken first and `installing` looked at after it; if that is live, the
   lock is let go and nothing is fetched. `l1u_install`'s sentence for a live `updating` ("An update is running in
   Terminal") gets words that fit both.
2. Fetch the offered version's image (3.8) into a new folder only the player can read: `/usr/bin/curl -q --proto '=https'
   --tlsv1.2 -sSL --max-redirs 5 --connect-timeout 10 --max-time 600 --max-filesize 52428800 -o <file> -w '%{http_code}'`.
   `-L` is needed: GitHub answers a release's address with a 302 [measured]. The code is the last answer's, only 200 will
   do, and the file's size is checked again.
3. Check **the image's** signature against `L1ImageRequirement` from the window's own sealed `Info.plist`, before it is
   attached.
4. `hdiutil attach -nobrowse -readonly -noautoopen -mountrandom <that folder> -plist`. (macOS 27 prints that this verb
   is giving way to `diskutil image attach` [measured]; `hdiutil` is kept while macOS 14 is supported.)
5. Take only an item named `14unch3r.app` that is a real folder and not a link. Copy it with `FileManager`, in the
   window's own process, into a new hidden folder beside the installed bundle.
6. Check **that copy**, with the Security framework, strictly, nested code and resources included, against
   `L1Requirement` from the window's own sealed `Info.plist`. Its version must be the offer **and newer than the running
   copy's own sealed version**; its `L1Commit` must be 40 hex digits; its `LSMinimumSystemVersion` must not be above this
   macOS, or the sentence names the macOS it needs and the release page.
7. Exchange the two bundles with one `renamex_np(…, RENAME_SWAP)` in the window's own process, so that there is no moment
   without an app (it exchanges two folders in one call [measured]; whether macOS allows it for a notarized app is SP3's).
   Two renames, the old one back if the second fails, only if SP3 finds the exchange refused. Check at the final path; if
   that fails, exchange them back and say so. Then the old bundle goes to the Trash.
8. Let the lock go, and open the new copy in the way SP3 finds to work while the old one is still running.

**The requirement is evaluated, never compared as text.** `codesign -d -r-` prints whatever text the signer wrote: an
ad hoc bundle given the project's requirement as text passes `--verify --strict` and prints that text, and is refused
only when the requirement is passed with `-R` [measured]. A file `curl` fetched carries no quarantine mark, so this
check is the only one the new copy gets. A copy refused here is said to be refused for its signature, with the release
page named, and no way past the check is offered.

No `NSUpdateSecurityPolicy` is ever added to admit `/bin/bash` or another general program: any script could then change
the app. If only a child process is allowed to make the change, the release page is the answer.

**The driver of the games' update** (`update-games.sh`, `the_launcher`), with a signed copy on the Mac: it builds
nothing. It reads the version from the bundle `l1s_find` verified and calls `l1u_signed_ready`, so that an old `launcher` goes
even when the app was dragged in and never opened (seen in pass 2: left there, it refused every install and no update could
clear it).

| The signed copy's own version | Closing line | Last line | Exit |
|---|---|---|---|
| the fetched one | none; counts as up to date | as today | as today |
| older | "14unch3r is at vX. Open it: it offers its own update." | With a game set up and nothing failed: "The games are up to date: 1launcher vY." With no game: "No game is set up on this Mac." Otherwise as today | by the games; 0 with none |
| newer | "14unch3r is at vX, newer than what GitHub sent (vY)." | as today | as today |

**A player who drags the signed copy to the Trash** has no window until a game's next setup or update, which compiles
one, as it does today for anyone who removes theirs.

### 3.6 Two copies, and the scripts

**The scripts' test** is in a new `common/signed-app.sh`, sourced: `l1s_find` prints the first signed copy of the
project's and returns 0, or returns 1. It looks at `${L1_APPLICATIONS:-/Applications}/14unch3r.app`, then at
`$HOME/Applications/14unch3r.app`: a real folder, no `SharedSupport`, the identifier, and `codesign --verify
-R="<requirement>"`, not strict, for a Finder label's sake (3.1). The requirement is the Developer ID form [record; its shape measured on installed apps]: the
identifier, `anchor apple generic`, the two Developer ID certificate markers, and the team. The file holds the text
and the team once, and `--release` builds take 3.1's two keys from it. A second function adds `notarized` with
`--check-notarization`, which asks Apple, and is used only by 3.7 and 3.8. The parts have names: `l1s_requirement <team>` the
text, `l1s_keys <team>` the two texts of 3.1 made from it (`and notarized` added; the image's identifier in place of the app's), `l1s_check <app> <team> [--strict]` the test of one app, strict in 3.7 and 3.8, where the copy is fresh, `l1s_version <app>` the version and commit of one that passed, and
`l1s_find` the search, with the file's own team.

- **`L1_APPLICATIONS` is a test variable.** `/Applications` does not move with a scratch `HOME`, so without it the suites
  on the Studio go red as soon as a signed copy is installed there (33, 13 and 52 failures in three of them, measured by
  the check's build). Every suite that runs the builder, the launcher's installer, the driver or a real setup sets it.
- **`L1_CODESIGN`** (default `/usr/bin/codesign`) is the other, so that a suite can have a yes. `sign-launcher.sh` and
  `check-release-move.sh` unset both first.
- **The team stays unset until the first image is released** (SA8). Unset, `l1s_find` always says no.

**What the scripts do when it finds one:**

| Script | Today | With a signed copy |
|---|---|---|
| `make-launcher-app.sh` | builds | For the default destination, however it was named (the real paths are compared): exit **4**, "the signed 14unch3r is at <place>; nothing was built". With another `--dest` it does not look for a signed copy elsewhere, or the Studio could not build its next release, but it never replaces one: a target that passes `l1s_check` is refused, exit 4 |
| both `scripts/setup.sh` | `launcher_stamp`, or `launcher_stays` | Exit 4 has its own line, "14unch3r: the signed copy at <place> is used". Not `launcher_stays`, no stamp; `l1u_signed_ready` removes an old `launcher`, as in the driver (not with `SM_APP` set). Cities: Skylines II then uses that place for `--desktop` and its last line |
| `install-launcher.sh` (N9, SA7) | asks for the tools, builds | After its refusals and the look at the locks, before Apple's tools: says where it is, opens it (not under `L1_UPDATE=1`), exit 0. The same ending when the builder answers 4, for a copy dragged in during the wait for the tools |
| `update-games.sh` | `launcher_app`, rebuild | 3.5's table |
| `common/mac-inventory.sh`, `surviving-mars-relaunched/make-app.sh` | look in `~/Applications` | Look in both places |

**The question about a compiled copy.** An installed signed copy that finds `~/Applications/14unch3r.app` as a real
folder with the identifier, no `SharedSupport`, and not passing `L1Requirement`, asks: "An older 14unch3r, built on this
Mac, is in your Applications folder. Move it to the Trash?" Only the button that says so moves it; the other button and
Escape do not. (Since 2026-12-31, on `main` and in no release yet, the question reads "… is in the Applications folder of your home folder. Move it to the Trash?", and its text says that a kept older copy stays at its version and no longer updates: `docs/plans/launcher-in-applications.md`, QD9, QB5.) The test is run again at the yes, before anything moves. A no is remembered for this version in the window's preferences file. On a yes, in this order:

1. Only now is the Desktop looked at, so that macOS's question about it, if it comes, follows the player's own click.
   The alias counts as the project's only when it **resolves to that compiled copy** (`aliasState`'s `have`).
2. The compiled copy goes to the Trash (`NSWorkspace.recycle`; Finder offers no Put Back for it, SP4, but it can be dragged back). A failure changes nothing and is
   said.
3. If the alias was the project's, it is written over in place to open the signed copy: the same file, neither moved
   nor deleted (SP4: macOS refused the signed copy a move of it to the Trash on a Desktop kept in iCloud Drive). Anything
   else by that name is left alone, and where there was none, none is made.

**Seen on 2026-12-29, nothing changed yet (James, of the MacBook's Desktop: "desktop app is goofy").** Where the
Desktop is kept in iCloud Drive the shortcut is one file on every Mac of the account. The Studio's signed copy wrote
it over on 2026-12-18 to open `/Applications/14unch3r.app` (read on the Studio: the file names that path and resolves
there). On the MacBook, the same file (752 bytes, the same date) shows Finder's question mark. Not read from here:
whether the MacBook holds a signed copy in `/Applications`; if it holds none, step 3 on one Mac is what broke the
shortcut on the other, and a signed copy dragged into the MacBook's Applications mends it for both, since the path is
the same on each (**read 2026-12-30** by the probe QP1b of `launcher-in-applications.md`, section 6: the MacBook
held none; with none there macOS resolved the shortcut to the compiled copy in the home's folder, which is what Get
Info showed, and with a signed copy placed in its Applications the shortcut opened that copy and showed its icon).
Selecting a new original on the MacBook would break it on the Studio instead, and the Trash on one
Mac removes it from both (`launcher-window-look.md`, section 7). **James, the same day: "i think this would confuse a
user".** So it is a fault to mend, not a quirk of two Macs: a player whose Desktop is in iCloud gets a dead shortcut on
a second Mac, with nothing said. The choices put to him, none built:
- **(a) No shortcut on a Desktop kept in iCloud.** Setup does not offer one there and says why in a line; a signed
  copy that retires the older one still mends a shortcut that is there, and says in one sentence that the shortcut is
  shared with the player's other Macs and opens there once 14unch3r is in their Applications too.
- **(b) Words only:** the sentence of (a) at the rewrite, and setup keeps offering the shortcut.
- **(c) No Desktop shortcut at all** from the next release: setup stops making it, and one that exists is left alone.
  The signed copy is in Applications, Spotlight and Launchpad without it.
Whichever he takes gets its own short plan and check before any code (it changes words a player reads, the window's
code and three setups).

**And the larger point, the same day (James, with a picture of the MacBook's Applications folder, which has no
14unch3r in the part shown): "we have to relocate the main app rther than leave it in the user apps folder".** Read
from the code today: a setup compiles 14unch3r into `~/Applications` (`common/make-launcher-app.sh`, `DEST`) unless a
signed copy is found (`common/signed-app.sh` looks in `/Applications` first); only the downloaded image puts one in
`/Applications`, the folder Finder's sidebar opens. `/Applications` can be written by an administrator's account
with no password, and by no other account. The choices put to him, none built:
- **(1) One 14unch3r, the signed one, in `/Applications`.** A setup stops compiling its own copy: where no signed copy
  is there it fetches the release's image, tests it as the window's own update does, and puts the app in
  `/Applications`; an account that may not write there is told to ask the Mac's administrator, or gets it in
  `~/Applications` (to decide). A checkout keeps its compile, for development. The older compiled copies go to the
  Trash as 3.6 already offers. The shortcut's path is then the same on every Mac, which mends the fault above.
- **(2) The compiled copy moved to `/Applications`.** Not recommended: an unsigned copy in the place where the signed
  one is looked for and updates itself, and the image's drag would then ask to replace it.
- **(3) No code:** the guides already lead with the download; each Mac gets the signed copy by hand.
The games' own apps and their wrappers stay in `~/Applications` either way (each belongs to one account and its
Steam: `wrapper-modes.md`), unless he says otherwise. (1) meets `launcher-all-accounts.md` and the contract of
`install.sh launcher` (section 9 of `launcher-first-install.md`), so it is a plan of its own, checked before any code.
**He took (1)** ("Write that plan", 2026-12-29): `launcher-in-applications.md`, drafted the same day.

**A limit.** Code published before this plan does not know a signed copy. A `v0.4.0` setup, run between the upload and
the move of `release` or by a pasted line that names `v0.4.0`, compiles one into `~/Applications`, and where the signed copy lies there it compiles over it (run on a scratch bundle; whether
macOS blocks that for a notarized one is SP4's to see). 3.8 keeps upload, move
and "latest" in one sitting.

### 3.7 Signing a release

One tool, `common/sign-launcher.sh`, run by hand on the Studio (SA9). It uploads nothing and calls no `gh`.

- `sign-launcher.sh <tag>`, for a release. Refuses unless the tag on `origin` (`git ls-remote`, peeled) names the same
  commit as the local tag, that commit is on `origin/main`, and its `CHANGELOG.md` heading is the tag.
- `sign-launcher.sh --probe <commit> <version>`, for the probes. The version must be `v0.0.<n>`, below every release,
  because a notarized probe build satisfies the team's requirement for ever and must never look like an update. The
  image is named `14unch3r-probe.dmg`, and the tool says it is never to be uploaded.

**Given at run time:** `L1_SIGN_IDENTITY`, the certificate's SHA-1 hash, which names nobody in a process list, and
`L1_NOTARY_PROFILE`, a keychain profile's name. The password and account are never an argument, a variable or output.
The tool captures what Apple's programs print and shows its own verdicts; the team is shown as "matches" or "does not
match". A release build needs the team of `signed-app.sh` set and equal to the certificate's; a probe build reads it
from the certificate.

**Each step stops the rest when it fails:**

1. `git archive` of the commit into a new folder; `make-launcher-app.sh --release` from that copy, with `L1_SIGN_TEAM` from
   the certificate. The built app then draws the picture for the image's window (`--image-background`), so that a failure
   there stops the run before anything is signed.
2. `common/check-identifiers.sh --dir <folder> --binaries` on the bundle (SB4 built what it allows there). It skips binary files
   otherwise, and with the second word it searches the program itself for the same values.
3. Sign the app: `codesign --force --options runtime --timestamp`. Read the flags back.
4. Notarize the app as a ZIP and staple **the app**, so that a dragged copy carries its own ticket. A ticket stapled
   only to the image does not travel with the app [record].
5. `ditto` the app and a link `Applications` into a folder that holds the picture in `.background`; make a writable HFS+
   image of it; `common/image-window.py` writes its `.DS_Store`, which gives the window its size and the icons their size and
   places; `hdiutil convert -format UDZO`; sign the image with the identifier `local.1launcher.window.dmg`; notarize and staple it.
6. For both submissions: read `status` from the JSON answer, never only the exit code. Fetch the log every time, and stop
   on any issue in it.
7. Attach the finished image and check **the app inside it**: `l1s_check` with the certificate's team, and `notarized`; `spctl -a -t exec`,
   `syspolicy_check distribution`, the version and `L1Commit`. Then the image: `stapler validate` and `spctl -a -t open
   --context context:primary-signature`. The image holds the app, the link, `.DS_Store` and `.background/background.tiff` and
   nothing else, and the last two pass `check-identifiers.sh`.
8. Leave the image in `<workspace>/signed/<version>/`, print its path, size and sha256, and remove everything else, after
   Control-C too.

**James's yes:** each run of the tool (it signs in the organisation's name and sends a file to Apple), each upload, and, as
now, each tag and each move of `release`.

**If the key or an account is lost.** James revokes the certificate in the developer account. Apps signed with a revoked
certificate may no longer open [inferred, not measured], so players are told to use the pasted line until a new one signs. A new certificate
of the same team satisfies the same requirement. A different team does not: every installed copy would refuse it and
name the release page.

### 3.8 The image's name, its address, and the release

- **The name is always `14unch3r.dmg`** (SA6). One version's address is
  `https://github.com/macgameport/1launcher/releases/download/v<x>.<y>.<z>/14unch3r.dmg` (N7). The guides link
  `https://github.com/macgameport/1launcher/releases/latest/download/14unch3r.dmg`, which finds the asset on the release
  GitHub calls latest.
- **From the first release with an image, every `v` release has one.** A release without one would break the guides' link
  and leave signed copies with an offer they cannot fetch.
- **An uploaded image is never replaced** (no `--clobber`). A bad one: the release before it is marked latest again, and
  a successor follows with its own image. The sha256 goes into the root `CLAUDE.md` beside the record of the release.
  Whether GitHub's immutable releases should be switched on is looked at in SB8; the order below would then be draft,
  attach, publish.
- **The order, in one sitting:** first a `--probe` of the same commit that Apple accepted, since a tag cannot be taken back
  and every release now needs an image; then the tag; the release page with `--latest=false`; `sign-launcher.sh`; the upload; the gate;
  the move of `release`; `gh release edit --latest`. Left alone, GitHub picks latest by date and version, and a tag can be
  published before `release` moves to it, as `v0.4.0` was.
- **The gate's sixth question** (`check-release-move.sh`): asked when the commit's `common/signed-app.sh` has its team
  set, or `origin/release`'s does. It fetches the tag's image with `curl -L`, with no account, and holds only when the image
  and the app in it pass 3.6's test with `notarized`, the version is the tag, and `L1Commit` is the commit to move to. No
  image, no answer, or an unreadable one is a failure.

**Published for ever** from the first image: the asset's name and the form of its address, the identifier, the team, and
the new options of `updates.sh`. And what the first shipped copy asks of every later image: its signing identifier, a size
under 50 MB, the app at its top level as a real folder named `14unch3r.app`, and the forms of `CFBundleShortVersionString`,
`L1Commit` and `LSMinimumSystemVersion`. They join the root `CLAUDE.md`'s "Published addresses".

### 3.9 Words that change

`Look.updateText` ("runs the installer again for 14unch3r and each game"), `Look.installText` ("it may also bring a newer
14unch3r") and `Look.checkoutText` each get a form for a signed copy. So do `Look.notFromHereText` and the sentence of
`l1u_install` for `manual`, which speak of how 14unch3r was set up. The compiled copy's words stay. `test-updates.sh`'s source gates count sheets, tool calls and
sentences, and are raised in the commit that changes them.

## 4. What `launcher-all-accounts.md` needs (N1 to N9)

| # | Here |
|---|---|
| N1 Nothing written after signing | Met: 3.1, 3.2 |
| N2 The version in `Info.plist` | Met for signed builds: 3.1 |
| N3 One identifier | Met: kept (SA4) |
| N4 The Team ID in the repository, and one command that says signed and notarized | Met by `signed-app.sh` (3.6) for an app, from the first release with an image (SA8) |
| N5 Its own `games.tsv` and `updates.sh` | Met: 3.1, 3.2 |
| N6 A signed installer package | **Not met:** a disk image (SA2). A package stays that plan's, which dropped it on 2026-12-19 and finished without one on 2026-12-30 (`launcher-all-accounts.md`) |
| N7 A fixed address | Met: 3.8 |
| N8 Not sandboxed | Met; SP4 checks the hardened runtime |
| N9 `install.sh launcher` | Met: 3.6 |

That plan's 3.4 gives a shared copy no stamp and lets the games alone decide the state. The result here is the same, because a
signed copy keeps no stamp at all (3.3). And since every account can open a copy in `/Applications` and keeps its own
record, the drag already gives one window for several accounts. Only the account that dragged it in can update it in
place. That plan is reworked before its check.

## 5. Decisions (all decided 2026-12-14)

SA1 by its own question (James: "Organization"); **SA2 to SA12 each as the last column recommends** (James: "Take as
recommended"). One of them leaves something to settle later: SA3 is (a) or (b) by what SP3 finds. (SA12 also needed a new standard
account on the family iMac; James struck it on 2026-12-17, above.)

| # | Question | Options | Recommended |
|---|---|---|---|
| SA1 | Whose signature? | (a) the organisation's team; (b) an individual membership; (c) stay compiled | **Decided 2026-12-14: (a)** (James: "Organization"), knowing that it ties this project's publishing identity to the organisation publicly. The name and the team stay out of tracked files until the first signed release (SA8) |
| SA2 | What is downloaded | (a) a disk image with an Applications link; (b) a ZIP; (c) a package | (a): the drag James asked for, and the image is itself signed |
| SA3 | How a signed copy is updated | (a) it replaces itself where it can, and names the release page where it cannot; (b) the release page always | (a) if SP3 finds a way that works in both folders with no question from macOS; otherwise (b). **Settled 2026-12-16: (a), by SP3.** The driver never does it: macOS blocks other software from changing a notarized app unless the person allows it [record] |
| SA4 | The identifier | (a) keep it; (b) a new one | (a) |
| SA5 | A compiled copy beside a signed one | (a) ask once to move it to the Trash; (b) leave both | (a) (3.6) |
| SA6 | The image's name | (a) always `14unch3r.dmg`; (b) with the version | (a) (3.8) |
| SA7 | Processors, and the pasted line | (a) arm64 only, and the pasted line keeps compiling where there is no signed copy; (b) universal | (a): nothing here has run on an Intel Mac |
| SA8 | When the Team ID enters the repository | (a) with the commit of the first release that carries an image; (b) when `signed-app.sh` is built | (a): a Team ID points to the organisation, and SA1 was decided for the first release |
| SA9 | Where signing runs | (a) the Studio, by hand; (b) a hosted runner | (a): (b) puts the key in a service's secrets |
| SA10 | When the first image ships | (a) with an ordinary release, after SP0 to SP6 pass and SB1 to SB9 are built; (b) alone | (a). The guides' link waits for the live steps (section 10) |
| SA11 | `/Applications/14unch3r.app` is a new place outside the repository | (a) yes, with its line in the root `CLAUDE.md`; (b) tell players to drag it to `~/Applications` | (a): it is where an image's link points |
| SA12 | Which accounts and Macs the probes and live steps use | James names them: a clean administrator's account, one Mac without Apple's tools (a standard account struck 2026-12-17) | The family iMac, whose owner's account was emptied after LFL7 |

## 6. Probes

They run between the build steps (section 7). Except for SP0, each uses `--probe` builds and needs James's yes. Those on
the Studio run with a scratch `HOME` where that is possible. Otherwise the record's folder is copied first and put back
after, because a probe build removes `launcher`. A probe number is used once and never again. A probe that refreshes sees the real
offer and shows itself as behind, which is right. Records at this plan's foot say `<team>` and `<organisation>`, never the
values. Every probe image and copy goes to the Trash when its result is written. **SP4 runs after
SB7, and SP6 after SB6:** they try what those steps build.

| # | What | Pass |
|---|---|---|
| SP0 | An **ad hoc** signed `--release` build with the hardened runtime: text modes, `--signed-ready`, a grey tile, a refresh, in a scratch `HOME`. The check's build did most of this on 2026-12-14 and it passed | The answers of 3.2 and 3.3; the bundle's files unchanged and its signature still valid |
| SP1 | `sign-launcher.sh --probe`, whole | Both submissions accepted with an empty issue list; every check of 3.7 step 7 passes; `codesign -d -r-` of the build shows the same clauses as 3.6's text. Recorded: the exit code and form of `notarytool`'s answer. An app notarized by another team is refused by `l1s_check` with this certificate's team, and SP1's own app passes the same call |
| SP2 | SP1's image, served from a folder that holds nothing else to a clean Mac on the home network, the server stopped in the same step: downloaded in Safari, dragged, opened | One question at first open, its words recorded; a second open asks nothing; after a drag, an eject and **with the network off** it still opens. Opened from the image without a drag: 3.2's sentence, nothing written |
| SP3 | Replacing itself. Two probe builds, the older installed and opened once, the newer the new one: the copy and the exchange of 3.5, then the two renames if the exchange is refused, (a) by the window's own process, started with `open -n <app> --args --probe-swap …` so that macOS judges 14unch3r and not Terminal, (b) by a `/bin/bash` child, (c) by bash in Terminal, in both folders. **First record which apps hold App Management or Full Disk Access;** run it in an account where none that takes part does (the Studio if that holds there, else the iMac). Then three ways to open the new copy: `open`, `open -n`, after the old one quits | **Decides SA3:** (a) only if the window's own process does it in both folders with no question from macOS. The new copy opens with no new question. Also recorded: an account that did not drag the app in |
| SP4 | The notarized window doing everything: a game starts, Terminal opens for an install, a refresh, the Trash for a compiled copy made by a real setup, an alias made by Terminal replaced. And `v0.4.0`'s builder run at a signed copy in `~/Applications` | No entitlement needed. Every question from macOS listed with its words, and what happens after Don't Allow. The `.command` file carries no quarantine mark. What a Terminal that 14unch3r started has in its environment. If an entitlement is needed, it is James's decision, and never one that loosens library validation, executable memory or debugging |
| SP5 | Both copies present, then the compiled one in the Trash | After the Trash, Spotlight and `open -b` both give the signed copy |
| SP6 | **The rehearsal of an update, before anything is released:** on the Studio, an older probe installed, a server on 127.0.0.1 that answers with a redirect first, as GitHub does, and a scratch record with `offer` at the newer probe's version and `tried` at the present time (or the first refresh brings the real offer). The window's own button. Then again with the download cut off | The new copy opens with no new question and says the new version, the foot line is gone, nothing is left mounted, hidden or locked. Cut off: the old copy is whole and opens |

## 7. Build steps, in order

Each is committed to `main` with its tests. Section 5 is answered; SP3 settles which half
of SA3 applies.

| # | What | Tests | Waits on |
|---|---|---|---|
| SB1 | `updates.sh`: 3.3's four calls, `l1u_signed_ready`, the two lock options, the default folder inside a bundle, 3.5's words for a live `updating`, 3.9's for `manual` | ST7 to ST9 | James's word |
| SB2 | `launcher-window.swift`: the folder and tool pair, the child's environment, the installed test, the check of itself, `--signed-ready` before everything, `windowFolders`, 3.9's words; text modes that print the folder, the installed test and that call's answer. Its tests make a signed bundle by hand | ST1 to ST4, ST6, `test-paths.sh` at seventeen | SB1 |
| SB3 | `common/signed-app.sh` with the team unset; `make-launcher-app.sh --release`, every key of 3.1, and the probe build with its `--probe-swap`; then SP0 | ST5, ST10, ST12 | SB2 |
| SB4 | What the scripts do (3.6's table): exit 4; both setups; `install-launcher.sh`; `update-games.sh`; `mac-inventory.sh`; `make-app.sh`; `L1_APPLICATIONS` in every suite that needs it. And `check-identifiers.sh`, which SP1 runs: the organisation's name and the team as classes, read at run time from the Developer ID certificate in the keychain (none on a Mac without one), counted, never printed. The team is allowed in the line of `common/signed-app.sh` that sets it and in the keys `L1Requirement` and `L1ImageRequirement` of a built `Info.plist`; the name nowhere | ST11, ST13 to ST15, ST21, ST22 | SB3 |
| SB5 | `common/sign-launcher.sh`; then SP1, then SP2, SP3, and SP5 with the compiled copy moved by hand | ST16 | SB4 |
| SB6 | Updating (3.5): the release-page form, and replacing itself if SP3 allows; then SP6 | ST17, ST18 | SB5, SP3 |
| SB7 | The question about a compiled copy and the alias (3.6); then SP4 | ST19 | SB5, SP5 |
| SB8 | The gate's sixth question; the root `CLAUDE.md` (releases, published addresses, SA11's line, the preferences file's description; the team only as "the team in `common/signed-app.sh`"); the uninstall lines of both guides | ST20 | SB5 |
| SB9 | With the release: the team set in `signed-app.sh`, the changelog. Then every suite again (exit criterion 2). The guides' download link comes after section 10's steps | all | SB6, SB7, SB8 |

## 8. Tests

**Method.** Scratch `HOME`, `L1_APPLICATIONS` in a scratch folder, recorders for `curl` and `open`, a made-up team. No test
signs with a real identity, reaches a host other than 127.0.0.1 or opens a window. ST17 and ST18 run an ad hoc probe build
whose two requirement keys ask for the identifier only, against a server the test starts: with the real text every ad hoc
copy is refused at step 3, and nothing behind it could be tested [measured]. Tests may sign **ad hoc**, which needs no certificate.
A stub that says yes proves nothing about `codesign`, so refusals run the real program on ad hoc bundles and on an app of
Apple's, and the yes of a real signature is SP1's and SP6's. Every mutant is applied to the real source and seen red.

| # | File | What it holds | Mutants |
|---|---|---|---|
| ST1 | `test-launcher-window.sh` | Signed: the folder equals `paths.sh`'s and `_l1u_default_dir`'s. Compiled with no key: none, in a home where the tool is deployed. `--update-dir` wins. Only one of the two marks: compiled | the path misspelled; the rule applied to a compiled copy; the AND made an OR |
| ST2 | same | A signed copy runs its own tool with the fixed folder, though the folder holds another; `BASH_ENV` and `L1_OPEN` from outside do not reach it | the folder's tool used; the tool's own folder passed; the environment inherited |
| ST3 | same | A really ad hoc signed bundle: its files and its strict verification unchanged after every text mode and `--signed-ready`. With `updates.sh` changed, it has no tool and says so; with a Finder label on the app it works | a file written into the bundle; the self-check dropped; the strict flag put back |
| ST4 | same | Not installed (under `/Volumes`, Downloads, a made-up path): nothing written, no question, no update, the sentence. In `/Applications`, another app with the marker there is no tile. The sentence comes before every other answer to a click. Under another name in Applications: its own sentence | the installed test dropped; `/Applications` listed |
| ST5 | same, joined, as LFT12 | A real `--release` build, its own tool moved behind the recorder as 3.2 says, a home with nothing in it: `--signed-ready`, then the first tile asks to install, then the recorded `.command` holds the ID. No real Terminal opens | that call dropped; `updates.sh` not copied in |
| ST6 | same, a source gate | `--signed-ready` comes before every other call to the tool, and `answered` is set only after it | the order swapped |
| ST7 | `test-updates.sh` | `--signed-ready`: the folders made, `launcher` gone, the games' stamps untouched; a link, a group-writable folder and one that cannot be made give `failed` with exit 0, and nothing is removed | the removal dropped; the ownership test dropped; the removal before the test |
| ST8 | same | 3.3's 24 cases, each with its word, fetch, `--install`, `--signed-state` and notes. **An old `launcher` beside a signed copy that is behind: `--install` opens.** Without `--signed`, `none` and `manual` fetch nothing. Run from `.app/Contents/Resources` with no folder given, the tool uses the default one | the fetch in `none` or in `manual` dropped; `--signed` assumed; `off` not read |
| ST9 | same | The lock options: the link holds the parent's number and stays live after the tool ends; refused when another is live and for a number that is not the parent's; let go only by its holder | the tool's own number written; the holder not compared; the parent not compared |
| ST10 | `test-make-launcher-app.sh` | `--release`: arm64, macOS 14.0 by `vtool`, the keys, the table, the icon, the tool, no `L1UpdateDir`; its refusals; with no team, no `L1Requirement`. A release version's program holds no `127.0.0.1` and refuses `--probe-swap` | the probe flag set for every version; `-target` dropped; `L1UpdateDir` written; a refusal dropped |
| ST11 | same | With a signed copy: the default destination exits 4 and changes nothing, also when it is named by `--dest`; **`--release` and another `--dest` still build**, but not over a signed copy | the exemption dropped; exit 3 for 4; the target not looked at |
| ST12 | `test-signed-app.sh` | The requirement compiles with `csreq`. Refused by the real `codesign`: an ad hoc bundle with the identifier, **one that carries the project's requirement as its own text**, a tampered one, an app of Apple's. A stub that reads the `-R` text finds identifier, team and both markers. Order of the two places. Team unset: no. With an identifier-only text: a Finder label passes, and fails with `--strict` | `-R` dropped; the team dropped; the two places swapped |
| ST13 | both `test-setup.sh` | Exit 4: its line once, `launcher` gone and nothing written for it, not `launcher_stays`; a failed compile keeps today's line; Cities: Skylines II's `--desktop` points at the signed copy | the stamp written; the old sentence kept |
| ST14 | `test-update-games.sh` | Every row of 3.5's driver table, and a launcher-only Mac. **A signed copy never opened, beside an old `launcher`: afterwards the state is not `ready`** | "Everything is up to date" for an older signed copy; `l1u_signed_ready` not called |
| ST15 | `test-install-launcher.sh` | A signed copy in either place: opened, no ask for tools, no build; not opened under an update; a live lock still refuses; the builder's 4 has the same ending | the step after the tools; the fixed path opened |
| ST16 | `test-sign-launcher.sh` | Each refusal of 3.7, local and remote tag apart among them; `--probe` refuses any version but `v0.0.<n>`; an uncommitted edit is not in the bundle; a notary that exits 0 with `Invalid` stops it; a real ad hoc signature shows the runtime flag; a real small image holds the app and the link; nothing is left after Control-C; no output holds the identity, the team or a home path; no `gh` | each refusal dropped; the exit code trusted; the working tree copied; the trap dropped |
| ST17 | `test-launcher-replace.sh` (built as a suite of its own) | The five rows of 3.5's first table, words included; the conditions asked before a download; after a failure with the games `ready`, the games' Update is offered | the failure not remembered; a launcher-only update opening Terminal; the ownership condition dropped |
| ST18 | same | 3.5's steps. A redirect is followed; the exchange leaves both bundles whole. Every failure: no network, a 404 page, a cut-off image, an image refused before it is attached, no app, a link for an app, a full disk, an exchange that fails, a check at the final path that fails, an `hdiutil` that hangs, the window quit during the download, one that needs a newer macOS, a candidate with a forged text, an older one than the running copy, one that is not the offer. After each: the installed copy byte for byte the same, nothing mounted, hidden or locked, one sentence | `-L` dropped; the time limit dropped; the macOS test dropped; the HTTP code not read; the image's check dropped; the text compared; the newer test dropped; the exchange back dropped; the detach dropped |
| ST19 | same (mutants 33 to 41) | 3.6's question: found and not found; only the one button; the no remembered; a failed move; the alias replaced only when it resolved to the compiled copy, read before the move, anything else byte for byte the same | Escape moves it; the no not stored; the alias judged by its name; read after the move |
| ST20 | `test-check-release-move.sh` | The sixth question: no image, no answer, a wrong app, version or commit each fail; not asked before the first image; asked for the first one (mutants 12 to 20) | the trigger reads another file; each comparison dropped; no answer read as no image |
| ST21 | `test-paths.sh`, `test-mac-inventory.sh`, `test-make-app.sh` | Seventeen files; both places; a source gate: every suite that runs the builder, the launcher's installer, the driver or a setup sets `L1_APPLICATIONS` | (their own); the setting taken out of one suite |
| ST22 | a new `test-check-identifiers.sh`, with made-up values given to it | The team allowed on its one line and in its two keys, counted anywhere else; the name counted everywhere; neither printed | the allowance made a whole file; the key's name not compared |

## 9. Live steps

| # | Where | What | Pass |
|---|---|---|---|
| SL1 | Studio | The first release with an image, in 3.8's order | Both addresses give the file with the printed sha256, the window's own `curl` line gets 200 from the version's address, and the gate answers ok to all six questions |
| SL1b | A Mac with today's compiled copy | The built-in update to that release | 14unch3r is rebuilt, opens, and behaves as before |
| ~~SL2a~~ | Dropped 2026-12-19 (James: "Drop it") | ~~The ease check: the release page, the drag, the open, a grey tile, Terminal opens~~ | |
| ~~SL2b~~ | Dropped 2026-12-19 (James: "Drop it"): Apple's box on a Mac without the tools is LFL7's (2026-12-01, `common/tools.sh`, which every game's installer reads), the window's hand-over to Terminal is the probes' and the suites', and a first open without the tools is SP2's; only the moment of the box, in a game's install rather than before a build, is left unseen | ~~The install to the game's first start~~ | |
| SL3 | Studio | The signed copy over the compiled one: first no, then yes; the old one put back from the Trash and moved again; both games' pasted lines run again | Both games start; one 14unch3r in Spotlight; the setups build none and say so |
| SL4 | The family iMac, a second administrator's account there (no new account is made on the Studio, LFD15; no standard account, 2026-12-17) | It opens the `v0.5.0` copy one account dragged into the iMac's `/Applications` from the release image (the `v0.0.10` probe copy moved to the Trash first) | Its own record and its own games; a grey tile works. At SL5's release: it is offered the release page |
| SL5 | Studio, both games on `release` | The next release: the first real update of a signed copy | 3.5, as SP6 showed it |

**SL5, 2026-12-30, the Studio, the day `v0.6.0` came out (James: "Yes, the Studio"): the copy's own update passed;
the games' update was not offered, and why.** Driven by the session in the background, with 14unch3r and Terminal
granted. Before: nothing of Wine or Steam running; `/Applications/14unch3r.app` the `v0.5.0` copy; the record's offer
`v0.5.0` from 2026-12-27. Opened, the window fetched the offer within ten seconds and showed "1launcher v0.6.0 is out.
Click to see what changed." Its sheet: "A newer 14unch3r is out. v0.6.0 is out, and this copy is v0.5.0. Update
downloads it from GitHub, checks that it is signed as this one is, puts it in this one's place and opens it.", the
changelog's section `v0.6.0` under it, buttons Update and Not Now. Update, and twelve seconds later: the copy in
`/Applications` is 0.6.0 with `L1Commit` `40389e9`, owned by the account as before, `l1s_check --strict` and
`l1s_notarized` 0 for the team, `spctl` "accepted", "Notarized Developer ID"; no hidden folder is left in
`/Applications`; the new copy had opened by itself, with four tiles and no foot line; `updating` is gone from the
record. **Not read:** the old copy in the Trash (a session cannot list it), and macOS asked nothing that was seen.
**The games:** the sheet had no sentence about them and nothing ran in Terminal, because this Mac's update state is
`manual`: Surviving the Aftermath's stamp says `checkout` (HL1 installed it from a checkout), and the other two
stay on `release` `v0.5.0`. That is the rule as built (a setup from a checkout switches the offer off), not a
fault; so the half of SL5 that 3.5 calls "the games after 14unch3r's own" is **still not run**, here or anywhere.
It needs a Mac whose games are all on `release`.

**SL5's second half, the same day, the Studio: passed** (James: "Yes, run it", for the published line that came
first). The published line for Surviving the Aftermath put that game on `release` `v0.6.0`
(`surviving-the-aftermath-install.md`, 4.3), and the state went to `ready`. Opened again, the `v0.6.0` window showed
the foot line, and its sheet was the games' own: "1launcher v0.6.0 is out. This Mac has v0.5.0. Update opens Terminal
and runs the installer again for each game set up here. It may ask you a question there.", buttons Update and Not Now.
Update: Terminal ran the update in under twenty seconds and asked nothing. Read from its window: Cities: Skylines
II's setup from "a temporary copy of macgameport/1launcher at release", all 8 checks passed, "10 of 10 patch scripts
finished without error", each already applied; "The signed 14unch3r is at /Applications/14unch3r.app; nothing was
built"; S734M rebuilt; Surviving Mars's seven steps each OK and its setup complete; and the closing lines "Surviving
the Aftermath: updated. Cities: Skylines II: updated. Surviving Mars: Relaunched: updated. Everything is up to date:
1launcher v0.6.0. Updated. You can close this window." **Afterwards, on disk:** the three stamps are `release`
`v0.6.0`, the state `current`; each deployed launcher and the deployed `updates.sh` are byte for byte the tag's; the
four wrappers' doors are `drwx------` and `wrappers.sh close --check` prints nothing for any; nothing of Wine or
Steam runs; the update's temporary folder and its lock are gone; 14unch3r had quit. **Not read:** whether the
output had a "Closed to the other accounts" line per wrapper (the window was read in parts, and it is closed now),
and no game was started afterwards. So **SL5 is passed in both halves**, with those two things not read.

**A start after the update, the same day** (James: "Yes, run it"): `cities-skylines-2/scripts/boot-verify.sh`, detached,
13:25:04 to 13:28:06, through `v0.6.0`'s deployed launcher. The game was up at +45 s, `MainMenu reached` at 13:26:51,
`WM_CLOSE` after the 120 s dwell, the game gone five seconds later, "Game exited (rc=0)", Steam down and no crash
marker; `GameManager destroyed` 1, `InvalidProgramException` 0; **`GRACEFUL: yes`, `VERDICT: PASS`**. Run folder
`<workspace>/boot-verify/20261230-132504` (96 KB, no ID in its logs). The start left one crash-report dump of 108 MB
(`GOTCHAS.md`, 2026-11-26), which went to the Trash; two older ones there (2026-12-19 and 2026-12-22) were not this
run's and went to the Trash later that day on James's word ("Trash them"). **Surviving Mars: Relaunched, the same afternoon:** James started it himself and played from 13:30
to 13:46 (his word: "SMR runs fine"). Its launcher's log of that run, through `v0.6.0`'s deployed launcher: the five
start-up steps, "Steam Cloud: saves up to date.", "Game build 27381670 is current.", then "Game exited (rc=0)",
"Steam Cloud: saves uploaded.", "closed"; afterwards nothing of Wine or Steam ran and there was no crash marker.
**Surviving the Aftermath, right after it:** James played from 13:47 to 13:57 (his word: "STA runs fine"). Its
launcher's log: the five start-up steps, "Steam Cloud: saves up to date.", "Game build 20299819 is current.", "Game
exited (rc=0)", "Steam Cloud: saves uploaded.", "closed"; nothing of Wine or Steam ran afterwards and there was no
crash marker. It is the game's first start since it was set up from `release`. **So all three games have been
started on the Studio after the update,** and SL5 has nothing unread but the "Closed to the other accounts" lines.


## 10. Exit criteria

1. SA1 to SA12 answered by James, with his words and the date (done 2026-12-14), and SA3's half settled by SP3.
2. SB1 to SB9 built, every mutant of section 8 seen red and then green, and every suite green **on the Studio with a
   notarized copy installed, the last run after SB9's commit** (before the team is set `l1s_find` says no, and the run proves
   nothing).
3. SP0 to SP6 pass before the first image is released. SP6 above all: the code that updates signed copies ships in the
   first one, and a fault in it strands every copy.
4. SL1 to SL4 pass before the guides link the image (SL2a and SL2b dropped, 2026-12-19); SL5 passes at the release after.
5. The documents of section 12 say what is true, and nothing of a probe is left on a Mac or on GitHub.

**The way back.** Before the guides link it: the release before it is marked latest and the pasted line goes on as ever.
After: the link is taken out of the guides and a successor is released. A signed copy already on a Mac keeps starting the
games, and installs are never blocked by it (3.3).

## 11. Not in this plan

- Removing Apple's Command Line Tools from a game's install: the next thing a new player meets, and the natural next plan.
- An install inside the window in place of Terminal; a package for every account (`launcher-all-accounts.md`).
- Signing the games' own apps or the Wine wrappers: they are made on the Mac and carry no quarantine mark.
- Signing or hashing what `install.sh` fetches (section 1).
- The unsigned installer app of `common/make-installer-app.sh`, never released.

## 12. Files

**Changed, in `common/`:** `launcher-window.swift`, `make-launcher-app.sh`, `updates.sh`, `update-games.sh`,
`install-launcher.sh`, `check-release-move.sh`, `check-identifiers.sh`, `mac-inventory.sh`, and the test of each;
`test-paths.sh`. **In the games:** both `scripts/setup.sh`, `scripts/install.sh` (their lists of files that must be there, as `install-launcher.sh`'s, gain `signed-app.sh`),
`scripts/test-setup.sh` and `scripts/test-install.sh`; `surviving-mars-relaunched/make-app.sh` and its test.
**New, in `common/`:** `signed-app.sh`, `sign-launcher.sh`, `test-signed-app.sh`, `test-sign-launcher.sh`,
`test-check-identifiers.sh`.
**Documents:** the root `CLAUDE.md` and `README.md`, `cities-skylines-2/CLAUDE.md`, both `INSTALL.md` (the download, the
uninstall and what the daily question sends), `CHANGELOG.md`, `launcher-all-accounts.md`, `launcher-first-install.md` (LFD2).
**Outside the repository:** the certificate and the notary profile in James's keychain; images in `<workspace>/signed/`;
`/Applications/14unch3r.app` on players' Macs (SA11).

## 13. Review corrections (check-it pass 1, 2026-12-14)

Six lenses; four said needs-rework, two build-ready-with-fixes. The blockers, each looked at again before it was accepted:

| Blocker | Found by | Where it went |
|---|---|---|
| A signed copy behind the offer put the state on `ready` and blocked every install | architecture, correctness, build, tests (read again in `_l1u_state`, `l1u_install`, `clickAnswer`) | 3.3's own file, 3.5's tables, ST8, ST14 |
| The check of an update compared printed requirement text, which anyone can write | security (reproduced: the forged bundle passed, and `-R` refused it) | 3.5 steps 3 and 6, 3.6, ST12, ST18 |
| Probes and build steps waited on each other, and the tool refused the probes' versions | architecture, correctness, build, tests | Section 7's order, `--probe` in 3.7 |
| The builder's refusal would have stopped the Studio's next release | build (run), tests | Exit 4 for the default destination only, ST11 |
| `/Applications` could not be replaced in tests | build (run: 98 failures), tests | `L1_APPLICATIONS`, exit criterion 2 |
| The fixed folder changed compiled copies | tests, build (run) | 3.2's table, ST1 |
| Moving the old copy to the Trash and replacing the alias had no test, and could have run from the disk image | tests, architecture, platform | 3.2 "installed or not", 3.6's order, ST4, ST19 |

Also folded: a ticket stapled to the app itself; a release without an image; the child's environment; the bundle's check of
itself; downgrade; standard and second accounts; the Team ID's date; the identity kept out of output; the Desktop question;
both setups' words; the places that looked only in `~/Applications`; the rehearsal before the first release.
**Not taken:** a scratch `origin` in place of `--probe` (a switch that accepts only `v0.0.<n>` is simpler to hold, ST16). No
separate lens was run for Macs already installed; the architecture and correctness lenses covered it.

### Second-pass re-check (2026-12-14)

One agent on the rework, which built 3.3's state rules in a scratch copy and ran 48 combinations of games, signed copy and
offer: every word, fetch and install answered as 3.3 says. Seven blockers, all in the rework's new text, each folded:

| Blocker | Where it went |
|---|---|
| The download followed no redirect, and GitHub answers with one (measured again: 302) | 3.5 step 2, SP6, ST18, SL1 |
| Steps 3 to 7 still waited on each other; probe builds had no team and no address | 3.1's probe build, 3.6's named parts, sections 6 and 7 |
| A signed copy dragged in and not yet opened left the old stamp, which blocked installs | The version from the bundle: 3.5's driver table, 3.6, ST13, ST14 |
| A replacement that fails every time held the games' update back | 3.5, ST17 |
| The gate's sixth question looked for the team in a file that never holds it | 3.8, ST20 |
| The identifier check would have refused the team where the plan puts it | SB8, 3.7 step 2, ST22 |
| A test would have opened a real Terminal | 3.2, ST5 |

And its should-fix points: the builder never replaces a signed copy, the lock's holder, no quitting during a replacement,
the answers for `off` and `manual`, a probe before each tag.

### Third pass, on Fable (2026-12-16)

One reader with a scratch build; its measurements run again by the session before the fold. The order of steps holds, apart
from tests and one rule that stood at the wrong step. One blocker: no case behind the signature check could be reached by a
test, so half of ST18's mutants could never go red (3.1's sealed requirements, section 8's method).

Folded besides: the strict check, which a Finder colour label fails; one exchange in place of two renames, and no window that
cannot be quit; a probe that checks what it installs; the needed macOS; what is fixed for ever; SL4's Mac; a tests column in
section 7; nine small points.

**Simplified on its advice: the file `launcher-signed` is gone.** Pass 1's rework had added it to keep a signed copy from
blocking installs. The bundle already holds the version, so 3.3 now passes it as an argument, and the rules that kept the
file true went with it. The two tables above name it as it then was. Built and run before the fold: 3.3's 24 cases.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-14 | 1 | architecture, correctness, security, Apple platform facts, build simulation, test plan | six agents; the blockers read or reproduced by the session | Opus 5.5 | `c4de42b` | needs-rework; reworked the same day |
| 2026-12-14 | 2 | fitted re-check of the rework, with a scratch build | one agent; redirect, lock, identifier check and setup call read or measured by the session | Opus 5.5 | `388f470` | build-ready-with-fixes, folded |
| 2026-12-16 | 3 | whole plan: order, the fold of pass 2, judgment, security, prose | one reader with a scratch build; the session measured its claims again and built 3.3 | Fable (reader), Opus 5.5 (fold) | `8c61d5b`, code as at `c4de42b` | build-ready-with-fixes, folded |

Key paths: `common/launcher-window.swift`, `common/make-launcher-app.sh`, `common/updates.sh`, `common/update-games.sh`,
`common/install-launcher.sh`, `common/paths.sh`, `common/check-release-move.sh`, both games' `scripts/setup.sh` and
`scripts/install.sh`.
