# 14unch3r for every account of a Mac: what the signed copy leaves open

**Status: Reworked 2026-12-19, not yet checked.** James asked for it on 2026-12-01 ("Plan it now, but make it dependent
on the signed app"): 14unch3r installed once for every account of a Mac, in `/Applications`, as an option. The draft of
that day designed an Apple Installer package for it (its last text is `3ff9495:docs/plans/launcher-all-accounts.md`).
The signed app (`docs/plans/signed-app.md`, released as `v0.5.0` on 2026-12-17) did most of it another way, by the drag
into `/Applications`, so on 2026-12-19 James chose to keep this plan "to the remaining gaps", without the package
(James: "Keep to the remaining gaps"; on Opus 5.5 by his word, "Opus is fine").

Facts are marked **[record]** (a file of this repository, read on 2026-12-19 at `019e08d`), **[measured]** (a live step,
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

- The window reads its games table and its update tool from its own bundle when it is signed
  (`common/launcher-window.swift:2598`, `:1332`), its update folder from the running account's home, and its tiles from
  that account's `~/Applications` only: a signed copy does not add its own folder (`windowFolders()`, `:376-382`).
- Its one preference, the last game, and `keptOldCopy` are kept by macOS per account under `local.1launcher.window`.
- In each account, a compiled 14unch3r in `~/Applications` is offered for the Trash once per version (`oldCopy`,
  `:517` on; `docs/plans/signed-app.md` 3.6), and the Desktop shortcut is pointed at the signed copy when it was the
  project's.
- `common/signed-app.sh`'s `l1s_find` looks in `/Applications` first, so every account's setups, its pasted line and its
  update build no 14unch3r while the shared copy is there (`docs/plans/signed-app.md` 3.6; SL3).
- **SL4, 2026-12-19, the family iMac:** a copy one administrator dragged in opened in a second administrator's account
  with no question from macOS, showed both games as grey tiles in that account's own window, and a click asked before
  installing. [measured]

**1.2 Who can update it in place.** `canReplace()` (`common/launcher-window.swift:502-510`) holds only when the copy is
installed and whole, carries both requirements, **is owned by the running account** (`st_uid == getuid()`), and its
folder is writable by it. A drag by Finder leaves the bundle owned by the account that dragged it [inferred, not
measured]. Every other account gets the release page: "<version> is out, and this copy is <version>. It cannot replace
itself here. On the release page, download 14unch3r.dmg, quit 14unch3r, and drag the new one over the old one in
Applications." (`Look.pageText`, `Look.byHand`, `:1494-1498`), with the games' update beside it when there is one. [record]

**1.3 Why the owner test is there.** The in-place update copies the new bundle into a hidden folder beside the old one
and exchanges the two with one `renamex_np(…, RENAME_SWAP)`, then moves the old bundle to the Trash
(`docs/plans/signed-app.md` 3.5, steps 5 and 7). `/Applications` is `drwxrwxr-x root admin` with no sticky bit
[measured 2026-12-01, `ls -ld /Applications`], so any administrator may rename entries in it. Moving a folder to a
different parent folder also rewrites its `..` entry, which needs write permission on the folder itself; a second
administrator has none on a bundle the first one owns [inferred, not measured]. The exchange is across parents (the
hidden folder and `/Applications`), so for a second administrator it would likely fail, and the test keeps the window
from offering what it cannot do.

**1.4 What the guides say.** Both `INSTALL.md`s lead with the download since 2026-12-19, and their update paragraphs say
a downloaded copy updates itself. Their uninstall lines say a 14unch3r in `/Applications` is the project's and goes to
the Trash in the Finder. Nothing says that the copy serves every account, or that only one account updates it in place.
[record]

## 2. The gaps

- **G1. A second administrator's update.** Does the drag the window asks for work over a copy another administrator
  owns: does Finder replace it, ask for a password, or refuse? Who owns the result? [not measured]
- **G2. The first administrator afterwards.** If G1's drag makes the second administrator the owner, the first one's
  next update falls to the release page too, and the copy's owner moves with each drag. Harmless, but a player meets
  it, and the guides should say so or the rule should change (AD1). [not measured]
- **G3. In-place update for any administrator** (AD1 (b)). Would the exchange of 1.3 work for a second administrator if
  `canReplace()` asked only for a writable folder? If the `..` rule refuses it, the answer is no and the rule stays.
  [inferred, not measured]
- **G4. The guides.** One short paragraph in both `INSTALL.md`s, under the download: one copy in Applications serves
  every account of the Mac; each account installs its own games; the account that dragged it in updates it from the
  window, and any other account is sent to the release page to drag the new one over; removing it removes it for
  every account. Its wording follows G1 to G3's results.

## 3. Steps

- **A0. Probes, at the next release** (it needs a copy one version behind), on the family iMac, each on James's word,
  in the two administrator accounts of SL4, with the `v0.5.0` copy the first one dragged in:
  - **AP1 (G1).** In the second account: the window's foot line names the release page (not Update); download the
    image there and drag 14unch3r over the old one in Applications. Record what Finder asks, whether the copy is
    replaced, its owner afterwards (`stat -f %Su /Applications/14unch3r.app`), and that it opens in both accounts.
  - **AP2 (G2).** In the first account, at the release after (or with a probe build one version ahead, signed and
    served from the Studio as SP2 was): which form the window offers, Update or the release page.
  - **AP3 (G3), only if AD1 (b) is wanted.** In the second account, a small program (written for the probe, not
    shipped) exchanges two folders owned by the first account across parents with `renamex_np(…, RENAME_SWAP)`, in
    scratch folders under `/Applications/.l1-probe-<n>/` that it removes. If it is refused, AD1 is (a) and nothing
    changes.
- **A1. The guides' paragraph** (G4), in both `INSTALL.md`s, worded from A0's results, read by James before it is
  pushed. The uninstall lines gain "for every account".
- **A2. Only if AD1 (b) is decided and AP3 passed:** `canReplace()` asks for membership of `admin` and a writable
  folder in place of ownership; its test in `common/test-launcher-window.sh` with a mutant; a live step in the second
  account. Otherwise nothing in `common/` changes.
- **A3. Records:** this plan's as-built note; the root `CLAUDE.md` names nothing new (no new place outside the repo:
  `/Applications/14unch3r.app` is SA11's), and the README's roadmap item for this plan is taken out once A1 is pushed.

## 4. Decisions for James

| # | Question | Options | Recommended |
|---|---|---|---|
| AD1 | Who may update the shared copy in place? | (a) only the account that owns it, as built; (b) any administrator, if AP3 shows the exchange works for one | (a), unless AP1 shows the drag fails or asks for a password in a way a player would not get past. (b) is a change to code that updates an app every account runs, for a case one person on a Mac meets |
| AD2 | When do the probes run? | (a) at the next release, which also gives SL5; (b) now, with a probe build one version ahead served from the Studio | (a): nothing waits on them, and the next release needs the iMac anyway for SL4's second half |

## 5. Tests

None, unless A2 is built: AP1 and AP2 measure what Finder and the built code already do, and A1 is a guide's paragraph.
For A2: `common/test-launcher-window.sh`, a copy owned by another uid in a writable folder, for a member of `admin`
(a stub) and for one who is not; mutant: the group test dropped.

## 6. Exit criteria

1. AP1 and AP2 run, and their results stand in section 1 in place of each "[inferred, not measured]" they settle.
2. AD1 decided from them; A2 built and its mutant seen red only if (b).
3. The guides' paragraph pushed, after James read it; the README's roadmap item for this plan taken out.
4. No published name, address or exit code changes, and a Mac with one account behaves as before.

## 7. Rollback

A1 is a paragraph, reverted by a commit. A2, if built, is reverted the same way before a release, and after one by a
successor release that puts the owner test back; a copy that replaced itself under (b) stays signed and working.

## Review log

Not yet checked.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|

Key paths: `common/launcher-window.swift` (`canReplace`, `windowFolders`, `oldCopy`, `Look.pageText`), `common/signed-app.sh`,
both `INSTALL.md`s, `docs/plans/signed-app.md` (3.5, 3.6).
