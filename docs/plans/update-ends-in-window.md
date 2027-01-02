# An update and an install end in 14unch3r's window

**Status: check-it'd 2027-01-01 — build-ready-with-fixes (pass 2, a fitted re-check of pass 1's fold), the fixes
of both folded the same day (the section "Review corrections" at the foot). Drafted 2027-01-01 on James's word ("Yes, plan it"); ED1 to ED4 decided as
recommended the same day ("Take all four"). The check put three more decisions, ED5 to ED7, decided as
recommended the same day ("Take all three"): sections 3 and 7 are written to them. Built 2027-01-01 on `main`
("Start the build"; `266341f`). EL1 to EL3 passed on the Studio the same day ("Run EL1 now", "Run EL2", and "Yes" to EL3). The release's
sitting began the same day ("Yes" to "Prepare the v0.7.1 release now?"): `CHANGELOG.md` has its section
`v0.7.1` and the guides say what it does (`0a5d3ae`). All 59 test files passed on that commit (21:54 to 22:25),
Apple accepted a trial image of it (`v0.0.14`, 23:10; "Run the trial"), and the tag `v0.7.1` names it since
2027-01-01 23:11 ("Yes, tag it"), its page not marked latest. Its image is uploaded since 23:15 ("Yes, sign and
upload"): `14unch3r.dmg`, 1,508,791 bytes, sha256 `0df5e7074d412be0fbb1fe4201e5f86379e44ed00a3adc1ede74d01fd525f2a4`; `common/check-release-move.sh` answered ok to all seven questions on that commit (23:16), **`release` moved to it
at 23:19 ("Yes, move release"), and the page was marked latest after it: released in `v0.7.1`.** EL4 and EL5
are left. No tracking issue.

> **🔧 As-built (2027-01-01): built, and released in `v0.7.1` the same day; no tracking issue.** EB1 to EB5 in one commit
> (`266341f`; this header in the commit after it). All 59 test files passed on that tree, one at a time. Every
> mutant of section 7 was applied to a copy of the real source and seen to fail its suite (exit 1, none refused):
> the driver's 1 to 61, Surviving Mars's 51 to 65, Surviving the Aftermath's 16 to 30, Cities: Skylines II's 95
> to 110 and 58 (the installer's suite) and 59 and 78 to 80 (the setup's), and ET24's three by hand. The recorded
> transcript (`test-install.golden`) was recorded again and its diff read: 244 cases where 234 were (ET8, three of
> ET15, ET25, two of ET20i, ET9, and two headings of the real setup inside ET9's run), six more lines "14unch3r
> opens now" (ET6, ET6b, ET8, both of ET20i, and the driver's in ET9), the install's file's three closing lines in
> ED3's words, and the later cases' scratch homes renumbered. **Not as planned:** (1) the numbers 57, 22 and 101
> are not retired: each is now "the test of the quiet end dropped", red on QT23 (6) and on ET25. (2) ET9's
> fixture is a copy built on the Mac and no signed one: the mutant shows as a second `open` all the same, and
> UT7b's scratch home needs no second Applications folder. Surviving Mars's and Cities: Skylines II's suites
> hold it. (3) ET1's mutant "the sentence printed before the closing block" is "an empty line put after the
> sentence", which the row's last three lines catch; the other would have needed the block moved. (4) ET24: all
> ten suites went on the list of those excused, each with its reason; none can run the driver or an installer to
> a good end. A second check beside it fails on an excuse that is stale (the file gone, or holding the line).
> (5) ET20i has a second row in Cities: Skylines II's suite, at the game's exit 5. **Live steps:** EL1 to EL3 passed 2027-01-01 (section 8); EL4 and EL5 come after the release. **Tagged `v0.7.1` at `0a5d3ae`
> 2027-01-01** (the changelog's section and the guides' lines; 59 test files ended 0 on it; trial image `v0.0.14`
> accepted by Apple: 1,516,262 bytes, never uploaded). **Its image is on its page since 2027-01-01 23:15**
> (`14unch3r.dmg`, 1,508,791 bytes, sha256 `0df5e7074d412be0fbb1fe4201e5f86379e44ed00a3adc1ede74d01fd525f2a4`, signed and
> notarized from the tag, fetched back from the page and equal byte for byte). **Released 2027-01-01 23:19:** the release check
> answered ok to all seven questions, one push moved `release` to `0a5d3ae`, the page was marked latest, and the
> guides' link then served that image, byte for byte. The test run's files and the trial image went to the Trash
> the same night on James's word ("Trash them"); the released image stays in the workspace's `signed/v0.7.1/`.
> **Verify against:** `common/update-games.sh` (step 7), `common/install-core.sh` (`open_window`),
> `common/updates.sh` (the install's file), `cities-skylines-2/scripts/setup.sh` (`desktop_step`, the arm
> `unlooked`), `common/test-paths.sh` (ET24), and the suites of section 7.

## 1. What was seen

On 2027-01-01 the Studio took `v0.7.0` from 14unch3r's window (`launcher-in-applications.md`, section 10, QL3).
The update worked. At its end no 14unch3r was open, and Terminal's finished window stood there
("[Process completed]"). James: "nothing prompts to clse the terminal window". The run's last line says the
window can be closed; nothing brings the player back to the games.

The same run printed, from Cities: Skylines II's setup, "Desktop:   no shortcut made. To add one, open the
installer again and answer y.", on a Mac whose Desktop has the shortcut.

## 2. What is there today, read from the code at `43bfaf1`

| Fact | Where |
|---|---|
| The window quits itself when it hands an update to Terminal, and when it hands an install | `common/launcher-window.swift`, the update `:3105-3122` (it quits at `:3119`), `install` `:2872-2886` (`:2883`) |
| A window that is running reads the games, the install's lock and the update's state again each time it becomes the active app; named again while it is already the active app it is only brought to the front | `common/launcher-window.swift:2765-2768` (`applicationDidBecomeActive`), `:2770-2773` (`applicationShouldHandleReopen`) |
| The update's file runs the root `install.sh update` of `release` and then prints, by the exit code, "Updated. You can close this window.", "Not everything was updated: see the lines above. You can close this window." (3), or "The update did not finish: …" | `common/updates.sh:440-463` (the three lines `:453-455`) |
| The install's file ends "Installed. Open 14unch3r to play. You can close this window." at exit 0 and at 5 | `common/updates.sh:586-592` (the two lines are `:586` and `:589`) |
| Both files are written by the tool the window runs: for a copy built on the Mac, the `updates.sh` the last setup deployed; for a signed copy, the one sealed in its own bundle | `common/make-launcher-app.sh:233-234`; `common/launcher-window.swift:50-53` |
| The update's driver opens the signed copy at an end that worked (exit 0, or 3 when an installer ran) only when the copy came with this run, or when a copy built on the Mac still lies in the home's Applications folder. What it opens is always the signed copy | `common/update-games.sh:245-266` (`release_lock` `:263`, `open` `:264`) |
| A game's installer has the same rule, never under `--check` and never under an update. It is asked at every exit, whatever closing line was or was not printed | `common/install-core.sh:118-139` (`open_signed`), called from `on_exit` at `:109`, after both locks are let go (`:96-97`) and the closing line printed (`:98-108`) |
| Some ends of a game's installer are exit 0 and print no closing line (`END=quiet`): `--no-setup`, and a wrapper given that the game's app does not start ("a test, and gets no app") | `cities-skylines-2/scripts/install.sh:110`; `surviving-mars-relaunched/scripts/install.sh:217`, `:222-225`; `surviving-the-aftermath/scripts/install.sh:128`, `:133-136` |
| The launcher's own installer always opens 14unch3r at its end, unless it runs under an update | `common/install-launcher.sh:109-114` and `:210-216` |
| "A copy built on this Mac" has one test, which prints no path: `~/Applications/14unch3r.app` is a real folder, holds no `Contents/SharedSupport`, carries the window's identifier, and fails the signed test. The driver's `launcher_app` is the same test without the last part | `common/signed-get.sh:40-46` (`l1s_compiled`); `common/update-games.sh:172-178` |
| Cities: Skylines II's setup, under an update, does not look at the Desktop where it would have asked; the state stays "not looked", and the line of "none" is printed for it. With `--desktop` it looks, under an update too. The two other games' setups have no Desktop line | `cities-skylines-2/scripts/setup.sh:623-654` (`:634`, `:650`), printed at `:745` |
| Every suite that runs the driver, a game's installer or the launcher's installer to an end refuses to run unless its stand-in for `open` is first on `PATH` | `common/test-update-games.sh:85`; `cities-skylines-2/scripts/test-install.sh:476`; `surviving-mars-relaunched/scripts/test-install.sh:298`; `surviving-the-aftermath/scripts/test-install.sh:194`; `common/test-install-launcher.sh:190`; `common/test-make-launcher-app.sh:579` |
| `open` of a path that is not there prints "The file <the whole path> does not exist." and returns 1 | run on the Studio, 2027-01-01, macOS 27.3 |

So the rule of `launcher-in-applications.md`, 3.4, opens the window in the two cases where a player would
otherwise be left with the wrong copy, and in no other. On a Mac that holds only the signed copy, which is
every Mac after that plan's own question is answered with Move to Trash, every later update and every install
from the window ends in Terminal.

## 3. The change

### 3.1 The rule, in the driver and in a game's installer

At an end that worked, after the script's own lock is let go, **14unch3r is opened once.** The sentence "opens
now" below is "14unch3r opens now: it is the window that lists every game."; "3.6's sentence" is the one of
`launcher-in-applications.md`, 3.6, that says where the signed copy now is. No new words.

| What is on the Mac at the end | The driver at exit 0; a game's installer at exit 0 with its closing line, or at 5 with the game's words | The driver at exit 3 after an installer ran (ED5) |
|---|---|---|
| A signed copy that was not there when the script began | 3.6's sentence, the signed copy opened (as today) | the same (as today) |
| A signed copy that was there, and a built copy beside it | "opens now", the signed copy opened (as today) | the same (as today) |
| A signed copy that was there, alone | **"opens now", the signed copy opened (new)** | nothing (as today) |
| No signed copy; a built copy | **"opens now", the built copy opened (new)** | nothing (as today) |
| Neither | nothing said, nothing opened | nothing |

- **Which copy.** The signed one where `l1s_find` finds one, so the Mac's Applications folder before the
  home's. Else the built copy, where `l1s_compiled` holds: its path is `$HOME/Applications/14unch3r.app`,
  spelled in each script beside the call (the function prints none, and `common/signed-get.sh` is not changed),
  and the same string is tested and opened. A link, a Wine wrapper or another app at that path opens nothing.
- **The built copy is opened without a signature test** (ED7). This takes back one sentence of
  `launcher-in-applications.md`, 3.4: "it only ever opens a signed copy that is there". Whatever lies at that
  path with the window's identifier and is not a signed copy is opened: a copy no run rebuilt, and a signed copy
  in the home's folder whose seal is broken, included. It is the path the player's own click, the Desktop
  shortcut and `common/install-launcher.sh:215` open already, and only this account or an administrator can
  write there, so no new boundary is crossed; but the scripts now do it at every good end.
- **"An end that worked"** for a game's installer: exit 0 where its closing line "Done. …" was printed, or 5
  where the game has its "no fix yet" words. **Never at a quiet end** (ED6): `--no-setup`, and an install into a
  wrapper that is a test, print no closing line and open nothing. For the driver: exit 0, whatever ran (a Mac
  with the signed 14unch3r and no game included, and one whose closing line says "Open it: it offers its own
  update.": the `open` does what that line asks). At the driver's exit 3 after an installer ran, today's rule
  stays (ED5): Terminal's lines ask something of the player there, and the window is brought in front of them
  only in the two cases of today. Exit 3 with an installer run includes a run whose only installer stopped.
- **Never** under `--check`, which is a quiet end too (`common/install-core.sh:147`) and is held by that one
  test, and never by a script that runs under an update (`L1_UPDATE=1`): the driver opens, once, after the last
  game.
- **The order is today's in each script.** The driver: its closing lines, a blank line, the sentence, its lock
  let go, the `open`. A game's installer: both locks let go, its closing line, a blank line, the sentence, the
  `open`. In both the script's own lock is gone before the `open`: a window that opened under a live lock would
  answer every click with "An update is running" or "An install is running".
- **The `open` itself** is as today's four: the bare name `open` (each suite's stand-in and its refusal depend
  on the name), one argument, the bundle's path. No `-a`, no `--args`, no `--env`, and never the bundle's
  program run directly. What `open` prints is shown, as today. A failing `open` changes no exit code and no
  closing line.
- Exit codes do not change.

`common/install-launcher.sh` is not touched: it opens already, and its path, its call and its exit codes are a
contract between versions (`launcher-first-install.md`, section 9).

**What this costs, said once:** every install and every update that worked now takes the front when it ends. A
long download that ends while the player is in another app, or in a game, brings 14unch3r forward. And a run by
a session or a live step in the real home opens the real window: a run in a scratch home sets `L1_APPLICATIONS`
and has a stand-in `open` first on `PATH`.

### 3.2 The two files the tool writes

The install's file says "Open 14unch3r to play." after the installer has opened it; its closing line for an end
that worked, at exit 0 and at 5, becomes "Installed. You can close this window." (ED3). The update's file keeps
its words.

Which version's words a Mac sees follows from who writes the file (section 2):

- A signed copy that can replace itself offers its own update before the games' (`launcher-window.swift`,
  `offered`, `:1099-1103`). So on such a Mac the first update after the release runs the new tool with the new
  tree. One that cannot replace itself (an account that does not own the copy: the family iMac's case) offers
  the games' update beside the release page, and runs its old sealed tool with the new tree: harmless, since
  the update's file keeps its words.
- The old words with the new tree: an install started from a window whose tool is old while `release` is
  already new and the Mac's daily check has not seen it yet (`common/updates.sh` refuses an install once it
  has). "Installed. Open 14unch3r to play." is then printed after the window opened: harmless.
- The new words with the old tree: the new tag's image used before `release` moves (the release's own sitting),
  or a release that went back (section 10). ED3's line is printed and nothing is opened.

### 3.3 The Desktop line under an update

When Cities: Skylines II's setup runs under an update and did not look at the Desktop (`L1_UPDATE=1`, the state
"not looked"; with a terminal and without one), it prints no Desktop line (ED4): an update has nothing to say
about the Desktop. An update's run with `--desktop` looks, and says its line as ever. A run that did not look
and is not an update (`--yes`, or no terminal) keeps today's line (section 11).

### 3.4 What this does not change

Terminal's window stays open after the run: Terminal keeps a finished window by its own setting. Whether a
script that runs in that window can close it without a question from macOS is not measured (section 5). With
14unch3r opened in front, the finished window is behind it.

At an end that did not work the window is not opened again: after the driver's exit 1, its exit 3 with no
installer run, and its exit 3 after an installer ran except in today's two cases (3.1's table); and after any
end of a game's installer but 0 with its closing line and 5 with the game's words. The install's file tells
the player to open 14unch3r there; the update's file does not.

## 4. Decisions, each James's

**ED1 to ED4 decided as recommended on 2027-01-01** (James: "Take all four"): ED1 (b), ED2 the built copy, ED3
(a), ED4 (a). **ED5 to ED7 came from the check of the same day and were decided as recommended then** (James,
to the three put to him: "Take all three"): ED5 (b), ED6 (a), ED7 (a).

| | Question | Recommended |
|---|---|---|
| ED1 | Which ends open 14unch3r: (a) the update's driver only; (b) the driver and a game's installer, whatever started them; (c) only runs the window started | **(b). Decided.** An install from the window has the same gap. (c) needs a mark handed through the file the tool writes. With (b) a line pasted by hand also ends in the window, and a run from a checkout opens it too |
| ED2 | Which copy, when no signed one is there: the copy built on this Mac, or nothing | **The built copy. Decided.** By `l1s_compiled`: a Mac set up from a checkout, or one whose fetch failed, has only that one |
| ED3 | The install's file, after an end that worked: (a) "Installed. You can close this window."; (b) keep "Installed. Open 14unch3r to play."; (c) new words that say 14unch3r is open | **(a). Decided.** It stays true whichever version's installer ran and whether or not the `open` worked |
| ED4 | Cities: Skylines II's Desktop line under an update: (a) no Desktop line at all; (b) a line that says the Desktop was not looked at; (c) leave it | **(a). Decided.** Built as 3.3 says: no line when the update's run did not look |
| ED5 | An update that ends "Not everything was updated" after at least one installer ran (exit 3): (a) the window opens as after a full update; (b) today's rule stays there, so it opens only when the signed copy came with this run or an older built copy is still there | **(b). Decided.** Terminal's lines ask something of the player at that end; a window in front covers them and may offer the same update again |
| ED6 | A game's installer that ends 0 without its closing line (`--no-setup`; a wrapper that is a test): (a) nothing opened; (b) opened like any exit 0 | **(a). Decided.** Nothing was installed for a player; these are a developer's and a probe's runs |
| ED7 | What test the built copy passes before a script opens it: (a) `l1s_compiled` as it is, and the plan says plainly that no signature is tested; (b) a second, stricter test for opening: the bundle, its `Contents` and `Contents/MacOS` real folders of this user's that group and others cannot write (the rule of `own_folder`, `common/install-launcher.sh:80-85`) | **(a). Decided.** The path is the one a click opens; (b) adds a function and its rows for no boundary that is not there already. The security lens of the check leaned to (b) |

## 5. Not known

- **What an open window does when `open` names it again: answered by reading** (section 2). A window that is
  not the active app, which is the ordinary case since Terminal is active at the end of a run, reads the games,
  the locks and the update's state again when `open` brings it forward. One that is already the active app (the
  player clicked it during the run and left it in front) is only brought to the front and shows what it last
  read until it next becomes active. Read, not run: EL1 looks at it.
- **`open` with no window session** (a run over `ssh`, nobody at the screen): what it prints and returns is not
  read. The design does not depend on it: a failing `open` changes nothing (3.1, ET20 and ET20i). Its words may carry the
  copy's whole path (section 2), which for a copy in the home's folder names the home; it is the player's own
  Terminal, and today's four `open` calls have the same exposure. A reading is made if a live step gives the
  chance; none is planned for it.
- **Whether a script in Terminal can close its own window without a question from macOS.** The first draft said
  it cannot; nothing was measured. It decides only whether a later plan could close the window (section 11):
  a probe of one pasted line, on James's word, and not needed for this build.

## 6. Build steps

- **EB1. `common/update-games.sh`, step 7:** the rule of 3.1, and the two comments that describe the old one
  (the header, `:20-24`; step 7's, `:245-248`). The variable `SIGNED_NOW` keeps its name, though it may now
  hold the built copy's path, and its comment says so: the suite's mutants 38, 39, 44 to 46 and 48 anchor on the name.
  `common/test-update-games.sh`: the rows and mutants of section 7.
- **EB2. `common/install-core.sh`:** `open_signed` becomes `open_window`, with the rule of 3.1. Today's
  `app="$(l1s_find)" || return 0` (`:123`) leaves before any second copy, so the function is rearranged, not
  extended. The quiet end is tested on `END`, and that test takes the place of today's test of `--check`
  (`:120`): every `--check` run is a quiet end, so two tests would leave one that no mutant can show. The comments that describe the old rule (`:5-7`, `:43-45`,
  `:112-117`, and the one beside `SIGNED_AT_START`), and one line more in `game_cleanup`'s contract
  (`:19-21`): "it touches only this run's own temporary files", since it now runs after the window opened. The
  three games' `scripts/test-install.sh`, which all run the core and each name `open_signed "$rc"` in a mutant.
  `cities-skylines-2/scripts/test-install.golden` is recorded again: its rows are put right first (the suite
  refuses to record from a run with a failure), then `GOLDEN=record`, then the diff is read and the record
  says what changed in it.
- **EB3. `common/updates.sh`, the install's file** (ED3): the lines `:586` and `:589`. The words are held in
  `common/test-update-games.sh:513` and `:528`, `surviving-mars-relaunched/scripts/test-install.sh:704`,
  `cities-skylines-2/scripts/test-install.sh:1122`, and on four lines of the golden (`:5058`, `:5159`, `:5261`,
  `:5363`).
- **EB4. `cities-skylines-2/scripts/setup.sh`, `desktop_step`** (ED4): the arm `none|unlooked` (`:650`) is
  split. `cities-skylines-2/scripts/test-setup.sh:828` and the rows of section 7.
- **EB5. The words.** `CHANGELOG.md`'s section, whose bold sentence says that 14unch3r opens again after an
  update or an install. This file's as-built header. Dated lines in the older plans: in
  `launcher-in-applications.md`, 3.4 (the rule, the sentence this plan takes back, and the note "As built
  (QB4)" about `--no-setup`), its section 9 (the rows QT12c, QT12d and QT23, which say "no open" for states
  that now open) and its three mentions of `open_signed`; in `built-in-update.md`, where it describes the
  update's end; in `launcher-first-install.md`, 3.8 and its as-built header, which give the install's closing
  lines ED3 changes. The root `CLAUDE.md`'s row. No guide holds any of these words (0 hits for "close this
  window", "Open 14unch3r to play" and "opens now" in `README.md` and the games' guides, 2027-01-01): a guide
  is changed only if the release's sitting finds a line, and then in that sitting.

**EB1, EB2 and EB3 are one unit.** A release that held EB1 and not EB2 would open the window after an update and
not after an install; one that held EB3 without EB2 would drop the pointer to 14unch3r and open nothing.

## 7. Tests

Each row is run with the stand-in `open` the suites have, which writes down what it was asked and whether the
lock was held. A mutant is applied to the real source, seen red, and taken out again. A row named after one of
today's is that row with its expectation turned round, not a second row.

### 7.1 The driver: `common/test-update-games.sh`

| | Case | Passes when | Mutant, which must fail it |
|---|---|---|---|
| ET1 | Exit 0; a signed copy there before; no built copy (today's QT12c, first row) | exit 0; the last three lines are the closing line, an empty line, "opens now"; one `open` of the signed copy's path with the lock gone | in the branch for a copy that was there, the exit-0 half dropped, so that only `l1s_compiled` decides; the sentence printed before the closing block; the blank line dropped |
| ET1b | Exit 0; a signed copy alone in the home's folder, there before (QT12c, second row) | "opens now", not 3.6's sentence for the home's folder; one `open` of the home's path | the look before the games dropped (today's 41) |
| ET2 | Exit 0; no signed copy; a built copy (`app`) | "opens now"; one `open` of `$H/Applications/14unch3r.app`, the lock gone | the fallback's `l1s_compiled` made false (a new number) |
| ET2b | Exit 0 with a game updated; no signed copy; at the home's path a link, a Wine wrapper, an app with another identifier (`app link`, `app wrapper`, `app foreign`) | in each: no sentence, no `open`, exit 0 | the fallback's test made `[ -d "$HOME/Applications/14unch3r.app" ]` (a new number) |
| ET3 | Exit 0; neither copy | no sentence, no `open` | the sentence and the `open` with no copy found |
| ET4 | Exit 1 (an installer failed, though it brought the signed copy); exit 3 with no installer run, a signed copy and a built one there (today's two QT12c rows, fixtures unchanged: each mutant needs its copy there to show) | none; none | the test of the exit code dropped (45); exit 3 counted with no installer run (46) |
| ET4b | Exit 3 after one installer ran (ED5): (i) a signed copy there before, alone, in the Mac's folder and, a second form, in the home's; (ii) no signed copy, a built one; (iii) the signed copy came with this run (today's QT12c row); (iv) a signed copy there before and a built one | (i), both forms, and (ii) nothing; (iii) 3.6's sentence and one `open`; (iv) "opens now" and one `open` of the signed copy | exit 3 given the rule of exit 0 (red on (i) and (ii)); exit 3 after an installer ran not counted (44; red on (iii) and (iv)); at exit 3, "an older copy is still there" dropped (42; red on (iv)); at exit 3, `l1s_compiled` made `launcher_app` (43; red on (i) in the home's form: a signed copy there passes the one test and not the other) |
| ET5 | The signed copy came with this run (QT12, QT12b, unchanged) | 3.6's sentence as the last line, one `open`, the lock gone | today's 37, 38, 39, 47 and 48, aimed again |
| ET13 | Exit 0; a signed copy there before and a built one (QT12c, third row, unchanged) | one `open`, of the signed copy's path, and no other | the order of "which copy" swapped: the built copy tried first |
| ET17 | The signed 14unch3r and no game: at the fetched version; older than it (today's ST14 rows, exit 0) | in each: exit 0, "opens now" once and last, one `open` | "at least one installer ran" asked of exit 0 too |
| ET18 | A built copy with an older stamp and no game, which the launcher's installer rebuilt (today's QT12d) | "14unch3r: updated.", exit 0, then "opens now" and one `open` of the built copy, the lock gone | ET2's |
| ET20 | The stand-in `open` returns 1 (a new switch of the stand-in), at exit 0 | exit 0 all the same; the lock gone; the closing lines unchanged | `open … \|\| RC=1` |
| ET21 | Two games, both updated; a signed copy there before | one `OPENED` line in the whole run; the sentence once, after the second game's lines | the `open` copied into `one_game`, so that it runs after each installer |
| ET10 | The install's file at exit 0 (LFT3) | "Installed. You can close this window.", the whole line; the words for 3, 4, a signal, 1 and a failed fetch unchanged | the old line put back at exit 0 |
| ET22 | The install's file at exit 5 | "A Mac fix is not out yet…", then ED3's line, the whole line | the old line put back in the exit-5 branch alone (the helper `inst` reaches only a first occurrence: it gains a count) |

Rows of that suite that go red for another reason, and are changed with the build: "LFT4 the same with the stamp
at the tree's version" (`:354-355`) and the two ST14 rows at `:570-573` count every line that starts with or
holds "14unch3r", and the sentence is one; each pattern is narrowed to the line it means and each row also says
what was opened.

The register of today's mutants 37 to 48 after the build: 37, 38, 39, 41 and 44 to 48 aimed again at the new
lines; 40 unchanged; 42 and 43 stay on the test that exit 3 keeps (ET4b), where the rule still asks whether an
older copy is there. The fallback's two mutants (ET2, ET2b) and the other new ones get numbers of their own.

### 7.2 A game's installer: the three `scripts/test-install.sh`

Every row is written in all three suites, as QT23 is today; the half "exit 5 with the game's words" only in
Cities: Skylines II's, the one game that has such words.

| | Case | Passes when | Mutant, which must fail it |
|---|---|---|---|
| ET6 | Exit 0; a signed copy there before, alone (today's QT23 (3)) | the last three lines are "Done. Start the game from Applications: …", an empty line, "opens now"; one `open` of the signed copy, the install's lock gone | before "opens now", a return when no built copy lies there (today's condition put back) |
| ET6b | The signed copy alone in the home's folder, there before (QT23 (4)) | "opens now", not 3.6's sentence; one `open` of the home's path | the look at the start dropped (62, 27, 106) |
| ET8 | No signed copy; a built one (`qcompiled` alone) | "opens now"; one `open` of the home's path | the fallback's `l1s_compiled` made false (53, 18, 97, aimed again: the installer has no second use of the test) |
| ET15 | No signed copy; at the home's path an app with another identifier, a link, a Wine wrapper (a new helper beside `qcompiled`) | in each: no sentence, no `open`, exit 0 | the fallback's test made `[ -d … ]` (54, 19, 98, aimed again) |
| ET13i | A signed copy there before and a built one (QT23 (2), unchanged) | one `open`, of the signed copy | the order of "which copy" swapped |
| ET7 | The exclusions (QT23 (5) to (8), unchanged): an install that failed; `--check`; under an update; exit 5 with no words for it. In Cities: Skylines II's suite also exit 5 with the game's words: one `open` | none; none; none; none; one | today's mutants for the exit code, exit 5 and the update (55, 56, 58; 20, 21, 23; 99, 100, 102, 107), aimed again. The `--check` row is held by ET25's mutant, since the quiet end's test is the one that stops it; 57, 22 and 101 are retired. The failing code of (5) stands for 3 and 4 too: the rule tests the code against 0 and 5 only |
| ET25 | `--no-setup`, exit 0, a signed copy there before; in Surviving Mars's and Surviving the Aftermath's suites also a wrapper given that the game's app does not start (ED6) | nothing said, nothing opened | the test of the quiet end dropped (red here and on QT23 (6), `--check`) |
| ET20i | The stand-in `open` returns 1, at exit 0; in Cities: Skylines II's suite also at 5 | the installer's exit code is what it is with a working `open` | `open "$app" \|\| exit 1` |
| ET9 | UT7b in Surviving Mars's and Cities: Skylines II's suites: the real driver, one real installer and one stand-in, with a signed copy there before (the fixture gains one) | one `open` in the whole run, the driver's | the core's `L1_UPDATE` test dropped (58, 102) |
| ET10b | The install's file, run (LFT8: Surviving Mars `:704`, Cities: Skylines II `:1122`) | its last line is ED3's | EB3's, in the driver's suite |

The register of today's mutants on the core, in each suite (Surviving Mars 51 to 62, Surviving the Aftermath 16
to 27, Cities: Skylines II 95 to 107): all aimed again but 57, 22 and 101, which are retired (ET7). 51, 16 and 95 name `open_signed "$rc"`, which is
renamed; 52, 17 and 96 sit on a line the rearranging changes. Each suite refuses a mutant that did not apply, so
a pattern left behind shows as "REFUSED" and not as a pass; each of them is aimed again, run, and seen red.

### 7.3 Cities: Skylines II's setup: `scripts/test-setup.sh`

| | Case | Passes when | Mutant, which must fail it |
|---|---|---|---|
| ET23a | Under `L1_UPDATE=1`, at a terminal (today's UT5, `:828`) and with no terminal | no question, no call of `--alias`, no line that starts "Desktop:"; the rest of the closing block unchanged | the update's test in the arm "not looked" dropped (the old line back) |
| ET23b | Not under an update and not looking: `--yes` at a terminal; no terminal and no option | today's line "Desktop:   no shortcut made. …" still printed | ED4 widened to every run that did not look |
| ET23c | Under `L1_UPDATE=1` with `--desktop` | the shortcut made once, "Desktop:   14unch3r shortcut added" | ED4 widened to every state under an update |

The five lines of a run that looked (made, have, other, none, failed) keep today's rows.

### 7.4 The gates

| | Case | Passes when | Mutant, which must fail it |
|---|---|---|---|
| ET24 | `common/test-paths.sh`: every `test-*.sh` that, outside a comment, names `update-games.sh`, `install-core.sh` or a game's `scripts/install.sh` | it holds the line that refuses to run without its stand-in for `open` first on `PATH`, or it is named in a list in `test-paths.sh` with its reason (it only reads the file; it runs recorders; it names the file in a message) | that line taken out of one suite |
| ET12 | Every `test-*.sh` that `git ls-files` lists (59 today), one at a time | each exit 0 | none: a run |

With an `open` at every good end, a new suite that ran the driver or the core without the stand-in would open
the real app: ET24 is what holds that. Six suites hold the line today (section 2). Ten name one of the three
files and do not: `common/test-bootstrap.sh`, `test-game-contract.sh`, `test-updates.sh`, `test-launch-lock.sh`,
`test-make-installer-app.sh`, `test-start-steam.sh`, `test-make-wrapper.sh` and `test-launcher-window.sh`,
`cities-skylines-2/scripts/test-setup.sh`, and `surviving-mars-relaunched/tools/test-mod-notes.sh`. The build
reads each: one that can run the driver or a game's installer to a good end gets the stand-in and the line; the
others go on the list, each with its reason. The stand-in also covers a suite that did not move `HOME`, since nothing
real can be opened through it.

## 8. Live steps, each on James's word

A step that runs in the real home opens the real window; that is what these read. Before the first: on the
Studio no `14unch3r.app` lies in the home's Applications folder (with a built copy there, today's rule opens
already and the steps prove nothing), the three stamps say `release`, and the state is `current`.

- **EL1. The Studio, before the release: each game's published line with `main` named**, the first of them with
  14unch3r open and not in front. Pass, for each: the last line above the prompt is "opens now"; `echo $?`
  prints 0; 14unch3r is in front of Terminal. Read at the first: what the window's foot showed before and after
  (section 5, first question); not a pass condition. Each leaves that game's stamp on the line `main` and the
  state `manual`.

  **EL1 passed, 2027-01-01, 20:56 to 20:57, on the Studio** (James: "Run EL1 now"; `main` at `835e301`). Each
  line ran in a Terminal window of its own, as the launcher's own install runs one (a `.command` file opened
  with `open`), with the signed 14unch3r `0.7.0` open. For each of the three, in the order Surviving Mars,
  Surviving the Aftermath, Cities: Skylines II: the last line of the run is "14unch3r opens now: it is the window
  that lists every game."; the exit code is 0; and four seconds after the end 14unch3r is the app in front, the
  same window and the same process as before and no second copy. At the first, 14unch3r was open behind another
  app. The window's foot showed no line before and none after, so it shows nothing of whether the window read
  again; section 5's first question stays answered by reading. After the three: three stamps on the line
  `main`, the state `manual`, no `14unch3r.app` in the home's Applications folder. Each run ended within 20 seconds of
  its start, asked nothing, and left no Steam, wineserver or game running. Cities: Skylines II's lines hold
  "Desktop:   the 14unch3r shortcut is already there": a run in a Terminal looks at the Desktop, as before.

  **Seen at a first try, two minutes earlier, and not a fault of the step:** Surviving Mars's line ended 0 and
  14unch3r was in front, and within a second Surviving the Aftermath was started from the window and Terminal
  and 14unch3r were closed, before Terminal's lines were read (James, who was at the Studio: "sorry, i might
  have interrupted that"). He quit the game and the three lines were run again; the record above is that run.
  **For James to see:** the window now comes forward by itself at the end of a run in Terminal, with the game
  last started selected, and Return, Enter or Space starts the selected game (`common/launcher-window.swift`,
  the key table of its plan's 2.7). A key meant for Terminal that lands a moment late starts a game. Whether
  that is what happened here is not known. Nothing is changed for it.
- **EL2. The Studio, after EL1: the published update line with `main` named**, 14unch3r quit. It must come
  after EL1: an update with `main` named leaves every game whose stamp is on another line
  (`common/update-games.sh:135-137`), and with no installer run it ends 3 and opens nothing. Pass: three
  installers run; exit 0; the window comes forward once, at the very end and not after each game, which no suite
  can read; "opens now" is the last line; Cities: Skylines II's lines hold no Desktop line.

  **EL2 passed, 2027-01-01, 21:03, on the Studio** (James: "Run EL2"; `main` at `9a46fef`). 14unch3r was quit
  first; the line ran in a Terminal window of its own, and a second loop wrote down once a second which app was
  in front and whether 14unch3r ran. The three installers ran, in the order Surviving the Aftermath, Cities:
  Skylines II, Surviving Mars; the closing block says "updated." for each and "Everything is up to date:
  1launcher v0.7.0."; the last line is "14unch3r opens now: it is the window that lists every game."; the exit
  code is 0. No 14unch3r ran from the start (21:03:17) until 21:03:39, when one was started and was in front,
  and it was still the one in front four seconds after the end: the window came once, at the very end, and not
  after a game. Cities: Skylines II's closing lines go from "Play:" to "Log:" with no Desktop line between, and
  no game's own lines hold "opens now". Nothing was asked; no Steam, wineserver or game was left running; the
  three stamps stay on the line `main` and the state `manual`. **Seen and not explained:** from 21:03:34 to
  21:03:38, during the last installer, the app in front was the one this session runs in and not Terminal; what
  brought it there was not read, and the window came in front of it all the same.
- **EL3. The Studio, after EL2: the plain line of each game**, which puts the deployed files and the stamps back
  on `release`. These run `v0.7.0`'s installer, so nothing opens; that is expected. Read back: three stamps
  `release`, the state `current`. The steps make no file to clear; no Steam, wineserver or game is left running
  by them.

  **EL3 passed, 2027-01-01, 21:44 to 21:45, on the Studio** (James: "Yes" to "Run EL3 on the Studio now?").
  14unch3r was quit first, and each plain line ran in a Terminal window of its own. Each ended with exit code
  0, within 20 seconds. Read back: three stamps on the line `release`, `v0.7.0`, at the commit `release` names
  (`225688c`); the state `current`; no `14unch3r.app` in the home's Applications folder. No 14unch3r ran at any
  moment of the three runs or after them (read once a second): nothing opened, as expected of `v0.7.0`'s
  installer. No Steam, wineserver or game was left running. **Not read:** Terminal's lines, since the Studio's
  screen had locked before the runs and a locked screen gives no picture of a window; they are no pass
  condition of this step. The run files of EL1 to EL3 went to the Trash.
- **EL4. After the release, the first update from the window on any Mac:** it ends in the window, under
  "Updated. You can close this window.", and James says whether the finished Terminal window behind it still
  bothers.
- **EL5. After the release, an install from the window** of a game the Mac does not have: it ends with the
  window open and "Installed. You can close this window." It cannot be run before the release (the install's
  file fetches `release` only). It rides on `launcher-first-install.md`'s LFL6; if no such Mac is at hand, the
  record says the reading was not made.

## 9. Exit criteria

1. ED1 to ED7 are decided, in James's words, in this file. **Met 2027-01-01** (section 4).
2. The plan carries a dated verdict of `check it` that says build-ready, and its fixes are folded. **Met
   2027-01-01** (the Review log).
3. Section 5's first question is answered in this file (**met**, by reading; EL1 looks). Its second and third
   are recorded as read or as not read.
4. Every row of section 7 passes and every mutant in it was seen red, the aimed-again ones included.
5. EL1 to EL3 passed before `release` moved (**EL1 to EL3 passed 2027-01-01**). EL4 is recorded after it; EL5 is recorded as made or as not made.
6. `CHANGELOG.md` and the three older plans say what the release does. (**Met 2027-01-01:** the section
   `v0.7.1`, and a line each in the root `README.md` and the three games' guides.)
7. This file has its as-built header.

## 10. The way back

A release that puts the old condition back in the two scripts and the old line back in `common/updates.sh`.
Nothing on a player's Mac has to be undone: the scripts make no file and keep no record. Until a Mac's tool is
replaced, a copy with ED3's line prints "Installed. You can close this window." after an install that opened
nothing.

## 11. Not in this plan

- Closing Terminal's window (3.4; section 5's third question).
- The window after an end that did not work (3.4), and any change to the update's file.
- The launcher's installer, which opens already.
- A window that comes back by itself without Terminal, which would be an update that does not use Terminal at
  all.
- The Desktop line of a run that did not look and is not an update: it says "no shortcut made" on a Mac that
  has the shortcut, as under an update before this plan. Seen at the check, not changed.
- `common/test-paths.sh` holds its ST21 block twice (`:126-140`). Seen at the check, not changed.

## Review corrections (triple-check 2027-01-01)

Pass 1, five lenses, each an independent agent that read the plan against the code at `43bfaf1` and edited
nothing: architecture and rollout, security, correctness, a builder that built the plan in a scratch copy and
ran five suites before and after, and the audit of the test plan. All five: build-ready-with-fixes. Both
blockers were checked against the code before they were folded.

**Blockers, folded:**

- **The first live step could not pass.** An update with `main` named leaves every game stamped `release`, so on
  the Studio no installer would run and nothing would open; and it moves no stamp, so "the plain lines put the
  stamps back" put back nothing. The steps are reordered and renumbered: the games' lines first (EL1), then the
  update (EL2), then the way back (EL3). Section 8, exit criterion 5.
- **ET9 could not fail under its own mutant**, and its fixture has two games, not three. The driver's suite runs
  stand-in installers; the exclusion is in the core. It is now ET21 (the driver's half) and ET9 on UT7b (the
  installer's half). Section 7.
- **The rows that change were not named** (the builder's run: 19 existing rows red across five suites, six of
  them for a reason the draft did not foresee), **and the golden transcript was named nowhere.** Sections 6
  and 7 now name the rows, the other holders of ED3's words, the order of the golden's recording, and what
  becomes of each of today's mutants.

**Should-fix, folded:**

- The quiet exit-0 ends of a game's installer would have opened the window: 3.1, ED6, ET25.
- The driver's exit 3 after an installer ran would have brought the window in front of lines that ask something
  of the player, every time and not in two rare cases: 3.1's table, ED5, ET4b.
- The built copy is opened with no signature test, which takes back a sentence of the older plan; the draft did
  not say so: 3.1, ED7, EB5. With it: the path's one spelling, the rule for the `open` itself, and the line
  added to `game_cleanup`'s contract.
- Nothing held "something else at the built copy's path opens nothing" once the old rows are turned round:
  ET2b, ET15, with 54, 19 and 98 aimed at them and a new mutant in the driver's suite.
- 3.2 named the wrong tool for a signed copy, which runs the one sealed in its bundle: section 2, 3.2.
- ED4 keyed on the update alone would have swallowed the line of an update's run with `--desktop`, and missed an
  update with no terminal: 3.3, ET23a to ET23c.
- No row for a failing `open`, and no gate that a new suite carries the stand-in: ET20, ET24.
- ED3's words have two lines and four other holders; `launcher-first-install.md` specifies them: EB3, EB5,
  ET22, ET10b.
- EB3 is tied to EB2: section 6.

**Minor, folded:** the line ranges of section 2; the order in 3.1, which was the driver's only; the way back's
missing line; "the five lines of a run that looked"; section 5's first question answered from the code, and a
third added (the draft's claim about closing Terminal's window was not measured).

**Not taken:** a second, stricter test for opening the built copy was put to James as ED7 (b), and he took (a). Sending `open`'s output away, so that a failure could not show a path under the home, is
not taken: it is the player's own Terminal, today's four calls show it too, and a line of our own in its place
would be new words.

**Seen by the builder, for the build to know:** the four code changes typed in at +34 and -27 lines and parsed;
the mutants of ET1 and ET2 were applied there and seen red; after the change today's 44, 45, 46 and 48 were
refused ("did not apply") and 43 turned nothing red (on a build that gave exit 3 the new rule; with ED5 it has
its row again, ET4b); a first baseline run under `nohup` failed one row of the
driver's suite (a hangup is ignored under it), so the suites are not run under `nohup`.

### Second-pass re-check (2027-01-01, fitted)

One agent read the fold alone, against the code at `43bfaf1` and against the plan itself: build-ready-with-fixes,
no blocker. It confirmed 3.1's table cell by cell against today's code, every cite of section 2, the rows,
helpers and mutant numbers of section 7, and that EL1 to EL3 work on a Mac with the signed copy alone. Folded:

- ED5 and ED6 were decided into the plan after the builder's run, and three things did not follow them. With the
  quiet end tested, the `--check` test can no longer be shown by a mutant: EB2 drops it for the one test, and
  57, 22 and 101 are retired (3.1, EB2, ET7, ET25). Today's 43 is not equivalent once exit 3 keeps today's test:
  it stays there with 42, and ET4b's first case gains a second form (ET4b, the register). 3.4 said nothing opens
  at the driver's exit 3, against 3.1's table.
- 3.2 said a signed copy always updates itself first; one that cannot replace itself does not.
- ET4's fixtures named; the golden holds the words on four lines, not three; ET24's list is ten suites, named;
  the two row names used in both tables told apart (ET13i, ET20i); EB1's cite and its count of mutants.

Not confirmed by it, and left for the build to read: where the window refuses an install while its own copy is
behind; whether UT7b's runs find a signed copy the fixture plants (ET9); the builder's count of 19 rows.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2027-01-01 | 1 | architecture and rollout; security; correctness; builder simulation (scratch copy, five suites run before and after, two mutants seen red); test-plan audit | five independent agents; both blockers and the measured facts of section 2 checked inline | Fable 5.2 | `43bfaf1` | build-ready-with-fixes, folded |
| 2027-01-01 | 2, fitted | the fold: 3.1's table against the code, section 2's cites, section 7 against the suites, the plan against itself, the live steps | one agent; its three should-fix read against the code inline | Fable 5.2 | `43bfaf1` | build-ready-with-fixes, folded |

Key paths: `common/update-games.sh`, `common/install-core.sh`, `common/updates.sh`, `common/signed-get.sh`,
`common/signed-app.sh`, `common/install-launcher.sh`, `common/launcher-window.swift`,
`cities-skylines-2/scripts/setup.sh`, the three games' `scripts/install.sh`, and the suites
`common/test-update-games.sh`, the three games' `scripts/test-install.sh` with
`cities-skylines-2/scripts/test-install.golden`, `cities-skylines-2/scripts/test-setup.sh`, `common/test-paths.sh`.
