# 14unch3r for every account of a Mac: what the signed copy leaves open

> **🔧 As-built (2026-12-30): finished; no code, by AD1 (a).** AP1 ran on the family iMac the day `v0.6.0` came out
> (section 3, "Handed over"): a second administrator is sent to the release page, Finder replaces the first one's
> copy after a password, and the copy then belongs to the account that dragged it. The guides say so since the
> same day (A1; James read the draft: "Use it as drafted"). **Deviations:** A1 also changed Surviving the
> Aftermath's guide, which did not exist when the plan was written (its uninstall sentence only); two sentences of
> G4 were left out of the guides because nothing measured them (another account's Desktop shortcut, and its next
> setup building a 14unch3r of its own); AP3 and A2 were not run, as decided. **Not read:** a standard account,
> and the foot of either window after the drag. **Verify against:** `cities-skylines-2/INSTALL.md` and
> `surviving-mars-relaunched/INSTALL.md` ("More than one account on this Mac"), `surviving-the-aftermath/README.md`
> ("Uninstall"), `common/launcher-window.swift` (`canReplace()`, `Look.byHand`). Tracking: none of its own (no code).

**Status: Reworked 2026-12-19; check-it'd 2026-12-19 — needs-rework (pass 1), reworked the same day (fold below); re-checked the same day (pass 2, fitted): build-ready-with-fixes, folded. AD1 and AD2 decided as recommended the same day: AP1 at the next release, then the guides. AP1 ran on the family iMac on 2026-12-30, the day `v0.6.0` came out (3, "Handed over"): the drag works for a second administrator after a password, and the owner moves. A1, the guides' paragraph, was drafted, read by James and pushed the same day, and A3 with it: the plan is finished.** James asked for it on 2026-12-01 ("Plan it now, but make it dependent
on the signed app"): 14unch3r installed once for every account of a Mac, in `/Applications`, as an option. The draft of
that day designed an Apple Installer package for it (its last text is `3ff9495:docs/plans/launcher-all-accounts.md`).
The signed app (`docs/plans/signed-app.md`, released as `v0.5.0` on 2026-12-17) did most of it another way, by the drag
into `/Applications`, so on 2026-12-19 James chose to keep this plan "to the remaining gaps", without the package
(James: "Keep to the remaining gaps"; on Opus 5.5 by his word, "Opus is fine").

Facts are marked **[record]** (a file of this repository, read on 2026-12-19 at `93e66ed`; nothing under `common/` changed since `019e08d`), **[measured]** (a live step,
with its date) or **[inferred, not measured]**.

## 0. What is open, in one paragraph

A signed 14unch3r dragged into `/Applications` by one administrator opens in every account of the Mac, and each account
keeps its own record, games and last game (1.1). **Only the account that dragged it in can update it in place**; every
other account is sent to the release page, with "drag the new one over the old one in Applications" (1.2). Whether that
drag works for a second administrator, over a folder the first one owns, has not been measured, and neither has what it
does to the next update of the first. The guides do not yet say that one copy serves every account, or who updates it.
Those are the gaps.

**Not in this plan:** the games. A game's Wine wrapper, the Windows Steam, its files, saves and sign-in stay in each
account, and a second account downloads each game itself (as in the draft). Standard accounts are not tested (James,
2026-12-17: "most users are admins on their own machines, especially if they are installing games"); what such an
account sees is read from the code (1.2), not run.

## 1. What is true now

**1.1 One copy, several accounts.** [record, and measured at SL4]

- Every copy reads its games table from its own bundle (`common/launcher-window.swift:2598`); a signed copy, while its
  seal holds, also its update tool (`:1330-1332`). A signed copy keeps its record in the running account's
  `~/Library/Application Support/1launcher/_update` (`:1325-1327`, from `$HOME`), and reads its tiles from that
  account's `~/Applications` only: it does not add its own folder (`windowFolders()`, `:376-382`). With `--signed`, the
  tool's daily refresh fetches the offer even in an account that never set up a game (`common/updates.sh:337`).
- Its two preferences, the last game and `keptOldCopy`, are kept by macOS per account under `local.1launcher.window`.
- In each account, a compiled 14unch3r in `~/Applications` is offered for the Trash once per version (`oldCopy`,
  `:517` on; `docs/plans/signed-app.md` 3.6), and the Desktop shortcut is pointed at the signed copy when it was the
  project's. A second **signed** copy in `~/Applications` is never offered (`:512-516`, `:524`), so such an account has two.
- `common/signed-app.sh`'s `l1s_find` (`:74-81`) looks in `/Applications` first, so every account's setups, its pasted
  line and its update build no 14unch3r while the shared copy is there (`docs/plans/signed-app.md` 3.6; SL3).
- **SL4, 2026-12-19, the family iMac:** a copy one administrator dragged in opened in a second administrator's account
  with no question from macOS, showed both games as grey tiles in that account's own window, and a click asked before
  installing. [measured]
- **The option James asked for is met the other way round.** He asked (2026-12-01) for a copy for every account as an
  option, with one per account the default. The image's window points at `/Applications` (SA11), so the copy for every
  account is now the default; a copy for one account is still had by dragging into `~/Applications` instead (`l1s_find`
  looks there; SP3 replaced a copy there), or by the pasted line on a Mac with no signed copy in `/Applications`.
  (From `v0.7.0` that last way is gone on an administrator's account: the pasted line, run from a release, puts
  the signed copy in `/Applications`, for every account, unless one is in `~/Applications` already:
  `docs/plans/launcher-in-applications.md`, 3.2.)

**1.2 Who can update it in place.** `canReplace()` (`common/launcher-window.swift:504-510`, its comment at `:502`) holds
only when the copy is installed and whole, carries both requirements, **is owned by the running account**
(`st_uid == getuid()`, `:508`), and its folder is writable by it (`:509`). A drag by Finder leaves the bundle owned by the
account that dragged it, group `admin`, mode `drwxr-xr-x`, the same throughout [measured, AP1, 2026-12-30, on both the
first drag and the second account's]. Every account sees the same foot line, "1launcher <version> is out.
Click to see what changed." (`footText`, `:1140-1141`; `Look.foot`, `:1447`). In an account where `canReplace()` is false,
the sheet behind it says "<version> is out, and this copy is <version>. It cannot replace itself here. On the release
page, download 14unch3r.dmg, quit 14unch3r, and drag the new one over the old one in Applications." (`Look.pageText`,
`Look.byHand`, `:1495-1498`), with the buttons Not Now and Open the Release Page, and Update the Games beside them when
the games' update is ready and no game is running (`offered`, `:1099-1103`; `updateSheet`, `:1153-1157`). [record]

**1.3 Why the owner test is there.** The in-place update copies the new bundle into a hidden folder
`/Applications/.14unch3r-update.<UUID>`, mode `0700` and the running account's (`hiddenFolder`, `:494-497`; `run()`,
`:650-656`), exchanges the two with one `renamex_np(…, RENAME_SWAP)` (`:483`), then moves the old bundle, now in the
hidden folder, to the running account's Trash (`:675`, its failure silent) (`docs/plans/signed-app.md` 3.5, steps 5 and
7). `/Applications` is `drwxrwxr-x root admin` with no sticky bit [measured 2026-12-01 and 2026-12-19, `ls -ld
/Applications`], so any administrator may rename entries in it. Moving a folder to a different parent folder also
rewrites its `..` entry, which needs write permission on the folder itself: `rename(2)` gives `EACCES` when "the
requested operation requires writing in a directory (e.g., new, new/.., or old/..) whose modes disallow this" [record:
`man 2 rename`, macOS 27, read 2026-12-19]. Both the exchange and the move to the Trash cross parents. A second
administrator has no write permission on a bundle the first one owns: Finder leaves it `drwxr-xr-x`, group `admin`
[measured, AP1, 2026-12-30]. So for a second administrator the exchange would likely fail; and if it did
not, the move to the Trash could, leaving the old bundle in a `0700` folder in `/Applications` that neither account can
empty. The owner test keeps the window from offering that.

**1.4 What the guides say.** Both `INSTALL.md`s lead with the download since 2026-12-19, and their update paragraphs say
"A 14unch3r downloaded from the release page updates itself the same way" (`cities-skylines-2/INSTALL.md:82`,
`surviving-mars-relaunched/INSTALL.md:96`): true only for the account that owns it. Their uninstall lines say a
14unch3r in `/Applications` is the project's and goes to the Trash in the Finder. Nothing says that the copy serves every
account, or that only one account updates it in place. [record]

**1.5 Several accounts logged in at once.** Each account's locks `updating` and `installing` are in its own `_update`,
so nothing stops the owner's in-place update, or another account's drag, while a second account has 14unch3r open from
the same bundle. That process goes on running; it reads the new bundle's `games.tsv` and `updates.sh` on its next look
(`ownBundle()`, `:359-365`) while its own version is the one cached at its start (`:389`). [record; its effect inferred,
not measured: probably harmless until it is quit.] `Look.byHand`'s "quit 14unch3r" reaches only the account that reads it.

## 2. The gaps

- **G1. A second administrator's update.** Does the drag the window asks for work over a copy another administrator
  owns: does Finder replace it, ask for a password, or refuse? Who owns the result, with which group and mode, and is
  the ownership the same throughout the bundle? **[measured, AP1, 2026-12-30]: Finder asks for a password, then
  replaces it; the new copy is the second administrator's, group `admin`, `drwxr-xr-x`, the same throughout. At its
  first open there macOS asks its question for a downloaded app, and in the first account nothing is asked.**
- **G2. The first administrator afterwards.** If G1's drag makes the second administrator the owner, the first one is
  sent to the release page next time, and the copy's owner moves with each drag (**the owner did move: AP1, 2026-12-30**). It follows from `canReplace()`'s uid
  test once G1's owner is read, so it needs no step of its own. Harmless, but a player meets it, and the guides should
  say so or the rule should change (AD1).
- **G3. In-place update for any administrator** (AD1 (b)). Would the exchange and the move to the Trash of 1.3 work for
  an account that does not own the old bundle, if `canReplace()` asked only for a writable folder? If the `..` rule
  refuses either, the answer is no for the update as built. (An exchange between two entries of `/Applications` itself
  would rewrite no `..`, but would leave the old bundle where the second account can neither trash nor empty it; it is
  not proposed.) [inferred, not measured]
- **G4. The guides.** One short paragraph in both `INSTALL.md`s, under the download, and the update sentence of 1.4
  rewritten: one copy in Applications serves every account of the Mac, and dragging it into your own Applications
  folder instead keeps it to one account; each account installs its own games; the account that dragged it in updates
  it from the window, and any other account is sent to the release page to drag the new one over; quit 14unch3r in every
  account first. And for removal: moving it to the Trash removes it for every account; each other account keeps its own
  record, preferences and a Desktop shortcut that now opens nothing, and its next setup or update builds a 14unch3r of its
  own [inferred, not measured, from `l1s_find`]. Its wording follows G1 and G3's results.

## 3. Steps

- **A0. Probes**, each on James's word. Everything a probe makes goes to the Trash once its result is recorded (root
  `CLAUDE.md`, "Clean up after every test"); the record names what was kept, if anything.
  - **AP1 (G1, G2), at the next release, on the family iMac**, in the two administrator accounts of SL4, with the
    `v0.5.0` copy the first one dragged in. Everything it uses is part of macOS: no Apple tools are needed. **Order:**
    the second account runs it before the first account **updates** at that release (an update by the first would make
    the copy current, and AP1 would have nothing to show), after the second account's window has fetched the offer (its
    foot line shows the new version), and with 14unch3r quit in the first account, or that account logged out (1.5).
    1. Before: `stat -f '%Su:%Sg %Sp' /Applications/14unch3r.app /Applications/14unch3r.app/Contents`, `ls -led
       /Applications/14unch3r.app` (an access control list, which `stat` does not show), and `xattr
       /Applications/14unch3r.app` (the names only), read in Terminal by James, or by a session given what they print.
    2. In the second account, click the foot line: pass if the sheet's buttons are Not Now and Open the Release Page
       (and Update the Games when a game update is ready and no game is running), not Update.
    3. Download the image there and drag 14unch3r over the old one in Applications. Record what Finder asks, and
       whether the copy is replaced.
    4. After: the same three readings, and `find /Applications/14unch3r.app ! -user <the new owner> | head -3` and
       `find /Applications/14unch3r.app ! -group <the new group> | head -3` (both empty: the ownership is the same
       throughout). G2 is read from the owner here: if it moved, the first account is sent to the release page next
       time, by `canReplace()`'s uid test.
    5. It opens in both accounts; record any question macOS asks in either.
    **Handed over 2026-12-30**, the day `v0.6.0` came out (James: "Give me the steps"). Steps 1 and 4 are one
    line, the same before and after, tried on the Studio first (it prints the owner, the group and the modes of the
    bundle and its `Contents`, the `ls -led` line, the names of the extended attributes, the version, the first
    three entries of another owner or group, and who ran it):
    ```bash
    /bin/bash -c 'a=/Applications/14unch3r.app; stat -f "%Su:%Sg %Sp %N" "$a" "$a/Contents"; ls -led "$a"; echo "xattr: $(xattr "$a" | tr "\n" " ")"; echo "version: $(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$a/Contents/Info.plist")"; o=$(stat -f %Su "$a"); g=$(stat -f %Sg "$a"); echo "of another owner: $(find "$a" ! -user "$o" | head -3)"; echo "of another group: $(find "$a" ! -group "$g" | head -3)"; echo "I am: $(id -un), administrator: $(id -Gn | tr " " "\n" | grep -cx admin)"'
    ```
    The iMac is the one that arrived in mid-December, the one SL4 ran on.
    **Step 1, read 2026-12-30** (pasted by James, run in the account that owns the copy, an administrator): the
    bundle and its `Contents` are `<first account>:admin drwxr-xr-x`; `ls -led` shows no access control list
    (the `@` is the extended attributes) and the date Dec 17 22:38; the attributes are `com.apple.macl`,
    `com.apple.provenance` and `com.apple.quarantine`; the version is 0.5.0; nothing in it has another owner or
    another group. So 1.2's inference holds as measured: Finder's drag left the bundle owned by the account
    that dragged it, group `admin`, not writable by the group. **The same line in the second account, the same
    day:** every line equal, and that account is an administrator too. So the "before" reading is taken in the
    account that does the drag.
    **Step 2, the same day, passed:** in the second account the foot line came and its sheet had the buttons
    Not Now and Open the Release Page (James: "Not Now and Release Page"), and no Update.
    **Step 3, the same day, in part:** at the drag over the first account's copy, **Finder asked for a password**
    (James: "Asked for a password"), and with it replaced the copy.
    **Step 4, the same day** (the same line, in the second account): the bundle and its `Contents` are now
    `<second account>:admin drwxr-xr-x`, dated Dec 30 11:25; no access control list; the one attribute left is
    `com.apple.quarantine`; the version is 0.6.0; nothing in it has another owner or another group.
    **So G1 is measured:** for a second administrator, Finder replaces a copy the first one owns after a
    password, and the new copy is the second account's throughout, group `admin`, not writable by the group.
    **And G2 follows** from `canReplace()`'s uid test: the first account is sent to the release page at the next
    version, and the owner moves with each such drag. `Look.byHand`'s words do not mention the password.
    **Step 5, the same day, in part** (a capture James sent, not kept): at the first open in the second account,
    macOS asked its question for a downloaded app once, "“14unch3r” is an app downloaded from the Internet. Are
    you sure you want to open it?", with "Firefox downloaded this file today at 11:45. Apple checked it for
    malicious software and none was detected.", buttons Cancel and Open. That is the question the guides tell a
    player to expect.
    **A second capture, the same day** (not kept; James did not say which account): the window open with the
    sheet "An older 14unch3r, built on this Mac, is in your Applications folder. Move it to the Trash?", buttons
    Keep It and Move to Trash, over tiles that read "Not set up", the third of them Surviving the Aftermath's
    with "Click to install". So that account holds a compiled 14unch3r in its own Applications folder, and the
    `v0.6.0` copy offers it for the Trash as `signed-app.md` 3.6 says (once per version). Which account, what
    was answered, the foot of the window, and the other account's open are not back yet.
    **A third capture, the same day** (not kept): macOS's question "“14unch3r” would like to access files in
    your Desktop folder.", with the program's own reason under it ("14unch3r looks for its own shortcut on your
    Desktop, to make it open this copy."), buttons Don't Allow and Allow. It comes after Move to Trash, as the
    sheet before it said it may. What was answered there is not back yet.
    **All three captures are the second account's** (James, the same day), the one that did the drag. So that
    account held a compiled 14unch3r of its own, and chose Move to Trash.
    **The second account's window, the same day** (a fourth capture, not kept): "Not set up on this Mac" over
    three grey tiles with the initials CS, SM and ST (Cities: Skylines II, Surviving Mars: Relaunched,
    Surviving the Aftermath), each "Not set up. Click to install.". The capture ends above the foot of the
    window, so its foot line is not read.
    **The reading line in the first account, afterwards, the same day:** the bundle is the second account's
    (`<second account>:admin drwxr-xr-x`, uniform), version 0.6.0, and its attributes are again
    `com.apple.macl`, `com.apple.provenance` and `com.apple.quarantine`: the first two came back after the copy
    was opened (step 4, before any open, had `com.apple.quarantine` alone). So in the first account
    `canReplace()` is now false by its uid test, which is G2 as measured from the owner.
    **The open in the first account, the same day** (a fifth capture, not kept; James: "no warning or password
    prompt on launch", and, asked which account, "under my account"): no question from macOS and none from the
    program, and the same three grey tiles.
    **AP1 is run, in its order, and every step is back.** Not read: the foot of either window (both captures end
    above it; the copy is current, so none is expected), and what the second account answered at the Desktop
    question. Left on the iMac by the step: the downloaded image in the second account, for its Trash, and that
    account's older compiled copy, in its Trash already.
  - **AP3 (G3), only if AD1 (b) is wanted, after AP1, on the Studio**, no second account needed, each signing on James's
    yes (it sends files to Apple), as SP3 was run:
    1. Two probe builds of one commit, both new numbers, `v0.0.<n>` and `v0.0.<n+1>`, made with `bash
       common/sign-launcher.sh --probe <commit> <version>`. A probe build is `v0.0.<n>`, below every release
       (`docs/plans/signed-app.md`, 3.7), so it is never offered as an update; `--probe-swap` refuses a new bundle
       that is not newer than the program that runs it (`refusal`, `common/launcher-window.swift:469-470`), so the
       older one runs and the newer one comes in.
    2. In a scratch folder of James's own, not sticky, `sudo ditto` (James types the password) puts the older build
       there, and `sudo chown -R` gives it to another account with **the group and mode AP1 measured**, applied
       throughout (and its access control list, if AP1 found one).
    3. As James: `open -n <scratch>/14unch3r.app --args --probe-swap <the newer build's app> <scratch>/14unch3r.app
       trash`. `probeSwap` (`:684-697`) makes the `0700` hidden folder itself, copies the new bundle into it,
       exchanges, and moves the old one to the Trash, as `run()` does, and it calls no `canReplace()` (`:2533-2535`).
    4. Pass only if it prints that the exchange was made and the old bundle is in the Trash (not `swapped\tnot in the
       Trash`), and `ls -a <scratch>` shows no `.14unch3r-update.*`.
    5. Clean-up: `sudo chown -R` back to James whatever is left of the scratch folder, and of the old bundle if it
       reached his Trash (it would be another account's there), then `/usr/bin/trash` them; the two probe images in
       `<workspace>/signed/v0.0.*/` and the copies taken out of them go to the Trash too.
- **A1. The guides' paragraph** (G4), in both `INSTALL.md`s, and the update sentence of 1.4, worded from A0's results,
  read by James before it is pushed; `python3 common/check-links.py` after the edit. The uninstall lines gain "for every
  account" and what each other account keeps.
  **Drafted 2026-12-30** (James: "Draft it"), shown to him, and **put into the guides the same day as drafted**
  (James: "Use it as drafted"); the checks that read the guides passed afterwards (`check-links.py`,
  `test-make-installer-app.sh`, `test-game-contract.sh`, `test-launcher-parity.sh` and four more). Three changes, the same in
  Cities: Skylines II's and Surviving Mars's `INSTALL.md`; the third also in Surviving the Aftermath's guide, whose
  uninstall lines have the same sentence (its updates are said by a pointer to Surviving Mars's "Good to know").
  1. A new point in "Good to know", directly after "Updates":
     > - **More than one account on this Mac.** A 14unch3r in Applications is one copy for every account of the
     >   Mac. Each account opens the same app and installs its own games, with its own Steam sign-in and saves. To
     >   keep 14unch3r to one account, drag it into the Applications folder in your home folder instead. Only the
     >   account that put the copy in Applications updates it from the window. Any other account is sent to the
     >   release page: download the new 14unch3r.dmg, quit 14unch3r in every account, and drag the new one over the
     >   old one in Applications. Finder asks for a password before it replaces it. The copy then belongs to the
     >   account that dragged it, so from then on that account is the one that updates it from the window. This was
     >   tried between two administrator accounts; a standard account has not been tried.
  2. The update sentence of 1.4: "A 14unch3r downloaded from the release page updates itself the same way**, in
     the account that put it in Applications**: Update fetches the new 14unch3r from this project's release page on
     GitHub, checks its signature, and puts it in place of the old one before it runs the installers. **Another
     account of the Mac is sent to the release page instead (the next point).**"
  3. The uninstall sentence, after "move it to the Trash in the Finder.": "**That removes it for every account of
     the Mac. Each other account's games, and its own record and preferences, stay.**"
  **Left out on purpose,** because nothing measured them: that another account's Desktop shortcut then opens
  nothing, and that its next setup builds a 14unch3r of its own (G4, both inferred from `l1s_find`).
- **A2. Only if AD1 (b) is decided and AP3 passed:** `canReplace()` asks for membership of `admin` and a writable
  folder in place of ownership (in `/Applications` a writable folder already means `admin`; the group test matters in a
  folder any account can write to, such as `/Users/Shared`). Its tests in `common/test-launcher-replace.sh`: the splice
  of `ctl/other-owner` onto the owner test (`:167`) and mutant 18 (`:110`) rewritten for the new line, and a new seam for
  "a member of `admin`"; mutants: the group test dropped, and mutant 19 (`:111`, the writable-folder test dropped)
  kept. The splice is `must: False`, so a rewritten line it no longer matches would drop it silently: check that it
  still applies. A `## Unreleased` entry in
  `CHANGELOG.md`, opening with a bold sentence. A live step in the second account at the release after.
  Otherwise nothing in `common/` changes.
- **A3. Records**, at the last step that is built: this plan's as-built note; the README's roadmap item for this plan
  taken out; `docs/plans/signed-app.md` section 4, row N6, says the package was dropped here (2026-12-19). The root
  `CLAUDE.md` names nothing new: `/Applications/14unch3r.app` is SA11's.

## 4. Decisions for James

**Decided 2026-12-19** (James: "Take as recommended"): AD1 (a) and AD2 (a). So no code changes: AP3 and A2 are not
built, and what is left is AP1 at the next release on the family iMac, then A1 and A3.

| # | Question | Options | Recommended |
|---|---|---|---|
| AD1 | Who may update the shared copy in place? | (a) only the account that owns it, as built; (b) any administrator, if AP3 shows the exchange and the move to the Trash work for one | (a). Finder's question, if it asks for a password, is one an administrator gets past; (b) changes code that updates an app every account runs, for a case one person on a Mac meets, and AP3 is likely to refuse it (1.3) |
| AD2 | When does AP1 run? | (a) at the next release, which also gives SL5 and SL4's second half; (b) now: the first account drags in a probe build `v0.0.<n>`, which shows itself behind the real offer, and the second account drags the released `v0.5.0` over it; the Mac ends on `v0.5.0` and the probe goes to the Trash | (a): nothing waits on it, and the iMac is needed at the next release anyway |

## 5. Tests

None, unless A2 is built: AP1 measures what Finder and the built code already do, and A1 is a guide's paragraph whose
check is James reading it. For A2, section 3's tests and mutants, each applied to the real source and seen red.

## 6. Exit criteria

1. AP1 run in its order, and its results stand in section 1 in place of each "[inferred, not measured]" it settles.
2. AD1 decided from it. Under (b) only: AP3 passed first, A2 built, its mutants seen red, every test file green, and
   its live step passed.
3. The guides' paragraph and the rewritten update sentence pushed, after James read them.
4. Everything a probe made is in the Trash, or named in the record with its reason.
5. No published name, address or exit code changes, and a Mac with one account behaves as before.
6. A3 done at the last step.

## 7. Rollback

A1 is a paragraph, reverted by a commit. A2, if built, is reverted the same way before a release, and after one by a
successor release that puts the owner test back; a copy that replaced itself under (b) stays signed and working.

## Review corrections (check it, 2026-12-19)

Two lenses on Opus 5.5 at `ef90770`. Correctness and platform: build-ready-with-fixes. Architecture, scope and tests:
needs-rework. Folded above:
- **AP2's probe build "one version ahead" cannot exist:** a probe is `v0.0.<n>`, below every release, so that it never
  looks like an update (`docs/plans/signed-app.md`, 3.7), and the offer comes from `release`, not the probe's server.
  AP2 is dropped (G2 follows from AP1's owner), and AD2 (b) rewritten with a probe below `v0.5.0`.
- **AP1 expected a foot line the code never shows:** the foot line is the same in every account; the difference is the
  sheet's buttons. AP1 also records group, mode, uniform ownership and the extended attributes' names before and after,
  and runs before the first account updates.
- **AP3 tested the wrong shape** (both folders the first account's; no move to the Trash) **with a program the iMac
  cannot compile**: it now uses the probe build's `--probe-swap … trash` on the Studio, with an old bundle `sudo`
  makes another account's, and passes only if the move to the Trash and the removal of the hidden folder succeed too.
- **A2 named the wrong test file:** `canReplace()` is tested in `common/test-launcher-replace.sh` (the `other-owner`
  splice and mutant 18). A2 also gains its changelog entry.
- **1.1 to 1.4 corrected:** the games table is read from the bundle by every copy; two preferences; the line ranges; the
  hidden folder, the silent Trash move and the update sentence of the guides; 1.5 (several accounts at once) is new.
- **Scope:** the option of James's ask is met the other way round (1.1); G4 covers removal for every account and what
  other accounts keep; a second signed copy in `~/Applications` is never offered for the Trash (1.1); the clean-up rule,
  AP3 as A2's gate, and A3 at the last step are in the exit criteria; N6 of the signed-app plan is fixed at A3.

### Second-pass re-check (2026-12-19)

One fitted agent on the fold: every new cite accurate but two, and three things to fix, folded above. AP3 now runs as SP3
did (two probe builds, the older one running `--probe-swap` on the newer, so that `refusal`'s version rule does not fail
it), with AP1's measured group and mode, a pass condition that reads the hidden folder, and a clean-up by `chown` and
`/usr/bin/trash`. AP1's step 5 asked to see an offer that cannot be there after the drag; G2 is read from its owner.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-19 | 1, full | correctness and platform; architecture, scope and tests | two agents, inline spot checks (the `v0.0.<n>` rule, `--probe-swap` without `canReplace()`, `rename(2)`) | Opus 5.5 | `ef90770` | needs-rework; reworked the same day |
| 2026-12-19 | 2, fitted re-check of the fold | the fold's cites, landing, AP1 and AP3 | one agent | Opus 5.5 | `93e66ed` | build-ready-with-fixes; folded: AP1's order, readings and step 5; AP3 as SP3 ran it (two probe builds, `open -n`, AP1's mode); A2's mutant 19 and the splice; cites |

Key paths: `common/launcher-window.swift` (`canReplace`, `windowFolders`, `oldCopy`, `Look.pageText`), `common/signed-app.sh`,
`common/updates.sh`, `common/test-launcher-replace.sh`, both `INSTALL.md`s, `docs/plans/signed-app.md` (3.5, 3.6, 3.7).
