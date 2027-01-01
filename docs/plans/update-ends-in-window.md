# An update and an install end in 14unch3r's window

**Status: drafted 2027-01-01 on James's word ("Yes, plan it"). Not yet checked: run `check it` before any build.
No code. Its decisions ED1 to ED4 are all decided as recommended (James, 2027-01-01, to the four put to him:
"Take all four").** It is a fix for the release after `v0.7.0`; no tracking issue yet.

## 1. What was seen

On 2027-01-01 the Studio took `v0.7.0` from 14unch3r's window (`launcher-in-applications.md`, section 10, QL3).
The update worked. At its end no 14unch3r was open, and Terminal's finished window stood there
("[Process completed]"). James: "nothing prompts to clse the terminal window". The run's last line says the
window can be closed; nothing brings the player back to the games.

The same run printed, from Cities: Skylines II's setup, "Desktop: no shortcut made. To add one, open the
installer again and answer y.", on a Mac whose Desktop has the shortcut.

## 2. What is there today, read from the code at `562c603`

| Fact | Where |
|---|---|
| The window quits itself when it hands an update to Terminal, and when it hands an install | `common/launcher-window.swift`, the update `:3110-3120`, `install` `:2872-2884` |
| The update's file runs the root `install.sh update` of `release` and then prints "Updated. You can close this window." It is written by the tool a setup deployed, so by the version the Mac had before the update | `common/updates.sh:440-463` |
| The install's file ends "Installed. Open 14unch3r to play. You can close this window." | `common/updates.sh:586-591` |
| The update's driver opens the signed copy at an end that worked only when the copy came with this run, or when a copy built on the Mac still lies in the home's Applications folder | `common/update-games.sh:245-266` |
| A game's installer has the same rule, never under `--check` and never under an update | `common/install-core.sh:118-139` (`open_signed`), called from `on_exit` `:109` after the lock is let go |
| The launcher's own installer always opens 14unch3r at its end, unless it runs under an update | `common/install-launcher.sh:109-114` and `:214-215` |
| "A copy built on this Mac" has one test | `common/signed-get.sh:40-46` (`l1s_compiled`) |
| Cities: Skylines II's setup does not look at the Desktop under an update, and prints the line of "none" for "not looked". The two other games' setups have no Desktop line | `cities-skylines-2/scripts/setup.sh:624-651`; no such line in the other two `scripts/setup.sh` |
| Every suite that reaches one of these ends refuses to run unless its stand-in for `open` is first on `PATH` | `common/test-update-games.sh:85`; the three games' `scripts/test-install.sh`; `common/test-install-launcher.sh` |

So the rule of `launcher-in-applications.md`, 3.4, opens the window in the two cases where a player would
otherwise be left with the wrong copy, and in no other. On a Mac that holds only the signed copy, which is
every Mac after that plan's own question is answered with Move to Trash, every later update and every install
from the window ends in Terminal.

## 3. The change

### 3.1 The rule, in the driver and in a game's installer

At an end that worked, after the script's own lock is let go, **14unch3r is opened once**:

- **Which copy:** the signed one where `l1s_find` finds one; else the copy built on this Mac, where
  `l1s_compiled` holds; else nothing is opened and nothing is said.
- **"An end that worked"** is unchanged from `launcher-in-applications.md`, 3.4: for a game's installer, exit 0,
  or 5 where the game has its "no fix yet" words; for the driver, exit 0, or exit 3 when at least one installer
  ran.
- **Never** under `--check`, and never by a script that runs under an update (`L1_UPDATE=1`): the driver opens,
  once.
- **What is printed before the `open`:** when the signed copy came with this run, 3.6's sentence of that plan,
  as today; in every other case "14unch3r opens now: it is the window that lists every game.", which is today's
  sentence for the second case. No new words.
- **The order is today's:** the closing lines, then a blank line, the sentence, the lock let go, the `open`.
  Exit codes do not change.

`common/install-launcher.sh` is not touched: it opens already, and its path, its call and its exit codes are a
contract between versions (`launcher-first-install.md`, section 9).

### 3.2 The two files the deployed tool writes

The install's file says "Open 14unch3r to play." after the installer has opened it; its closing line for an end
that worked becomes "Installed. You can close this window." (ED3). The update's file
keeps its words. Both are written by the tool of the version the Mac had before, so on the update that brings
this change the old words are printed once more, after the window has opened.

### 3.3 The Desktop line under an update

Under an update Cities: Skylines II's setup prints no Desktop line (ED4): it did not look, and an update has
nothing to say about the Desktop.

### 3.4 What this does not change

Terminal's window stays open after the run: Terminal keeps a finished window by its own setting, and a script
can close it only by asking macOS for permission to control Terminal, which puts a question on the screen of
every player. With 14unch3r opened in front, the finished window is behind it.

## 4. Decisions, each James's

**All four decided as recommended on 2027-01-01** (James: "Take all four"): ED1 (b), ED2 the built copy, ED3 (a),
ED4 (a). The third column is what is built.

| | Question | Recommended |
|---|---|---|
| ED1 | Which ends open 14unch3r: (a) the update's driver only; (b) the driver and a game's installer, whatever started them; (c) only runs the window started | **(b).** An install from the window has the same gap. (c) needs a mark handed through the file the deployed tool writes, so it could not work on the update that brings it. With (b) a line pasted by hand also ends in the window, and a run from a checkout opens it too |
| ED2 | Which copy, when no signed one is there: the copy built on this Mac, or nothing | **The built copy**, by `l1s_compiled`: a Mac set up from a checkout, or one whose fetch failed, has only that one |
| ED3 | The install's file, after an end that worked: (a) "Installed. You can close this window."; (b) keep "Installed. Open 14unch3r to play."; (c) new words that say 14unch3r is open | **(a).** It stays true whichever version's installer ran and whether or not the `open` worked |
| ED4 | Cities: Skylines II's Desktop line under an update: (a) no Desktop line at all; (b) a line that says the Desktop was not looked at; (c) leave it | **(a).** An update has nothing to say about the Desktop |

## 5. Not known, to be read before the build

- **What an open window does when `open` names it again.** A line pasted by hand with the window open brings it
  forward (`launcher-in-applications.md`, QL1). Whether the window then reads the new state and the new games,
  or shows what it read at its start, is not read (`applicationDidBecomeActive`,
  `common/launcher-window.swift:2765`). If it shows the old state, the plan says so or the check adds a step.
- **`open` with no window session** (a run over `ssh`): what it prints and returns. Today's two cases have the
  same exposure; this plan makes it every run.

## 6. Build steps

- **EB1.** `common/update-games.sh`, step 7: the rule of 3.1. Its suite's rows and mutants (section 7).
- **EB2.** `common/install-core.sh`, `open_signed`: the rule of 3.1; the function's name and comment say what it
  now does. The three games' suites, which all run the core.
- **EB3.** `common/updates.sh`, the install's file (ED3). `common/test-update-games.sh`'s rows for that file.
- **EB4.** `cities-skylines-2/scripts/setup.sh`, `desktop_step` (ED4), with `scripts/test-setup.sh`.
- **EB5.** `CHANGELOG.md`'s section, whose bold sentence says that 14unch3r opens again after an update or an
  install; the guides where they say how an install or an update ends; this file's as-built header; and the
  dated lines in `launcher-in-applications.md`, 3.4, and `built-in-update.md` that say the rule changed.

EB1 and EB2 are one unit: a release that held one and not the other would open the window after an update and
not after an install.

## 7. Tests

Each row is run with the stand-in `open` the suites have, which writes down what it was asked and whether the
lock was held. A mutant is applied to the real source, seen red, and taken out again.

| | Case | Passes when | Mutant, which must fail it |
|---|---|---|---|
| ET1 | The driver, exit 0; a signed copy was there before; no built copy | the sentence, then one `open` of the signed copy's path; the lock is not held at the `open` | today's condition put back |
| ET2 | The driver, exit 0; no signed copy; a built copy in the home's folder | one `open` of the built copy's path, the same sentence | the second half of "which copy" dropped |
| ET3 | The driver, exit 0; neither copy | no sentence, no `open`, exit 0 | the `open` called without a copy |
| ET4 | The driver: exit 1; exit 3 with no installer run; exit 3 with one run | none; none; one `open` | "an end that worked" widened to every exit |
| ET5 | The driver; the signed copy came with this run | 3.6's sentence and one `open`, as today's rows hold it | today's mutants 37 to 39 of `test-update-games.sh`, aimed again |
| ET6 | A game's installer, exit 0; a signed copy was there before; no built copy | the sentence after "Done. Start the game…", one `open`, the install's lock not held | today's condition put back |
| ET7 | A game's installer under `L1_UPDATE=1`; under `--check`; at exit 1, 3 and 4; at exit 5 with and without the game's words | none; none; none; one and none | each exclusion dropped, one mutant each |
| ET8 | A game's installer, no signed copy, a built one | one `open` of the built copy | as ET2 |
| ET9 | An update of three games | exactly one `open` in the whole run | the installers' exclusion under an update dropped |
| ET10 | The install's file at exit 0 and at 5 | ED3's words; the words for 3, 4 and a failure unchanged | the old line put back |
| ET11 | Cities: Skylines II's setup under an update, with and without a shortcut; and not under an update | ED4's outcome; the four lines of a run that looked are unchanged | the old line put back |
| ET12 | Every `test-*.sh` that `git ls-files` lists, one at a time | each exit 0 | none: a run |

Today's rows that hold "nothing is opened" for the case this plan changes are changed with it, and the record
names each.

## 8. Live steps, each on James's word

- **EL1. The Studio, before the release:** the published update line with `main` named, pasted in Terminal with
  14unch3r quit. Pass: the run ends with the sentence and 14unch3r open in front. Then the plain line of each
  game, so that the stamps are on `release` again.
- **EL2. The Studio, before the release:** a game's line with `main` named, with 14unch3r open. Pass: the
  sentence, and the window in front. Read there: section 5's first question.
- **EL3. After the release, the first update from the window on any Mac:** it ends in the window, and James
  says whether the finished Terminal window behind it still bothers.

## 9. Exit criteria

1. ED1 to ED4 are decided, in James's words, in this file. **Met 2027-01-01** (section 4).
2. The plan carries a dated verdict of `check it` that says build-ready, and its fixes are folded.
3. Section 5's two questions are answered in this file.
4. Every row of section 7 passes and every mutant in it was seen red.
5. EL1 and EL2 passed before `release` moved; EL3 is recorded after it.
6. `CHANGELOG.md`, the guides and the two older plans say what the release does.
7. This file has its as-built header.

## 10. The way back

A release that puts the old condition back in the two scripts. Nothing on a player's Mac has to be undone: the
change makes no file and keeps no record.

## 11. Not in this plan

- Closing Terminal's window (3.4).
- The launcher's installer, which opens already.
- A window that comes back by itself without Terminal, which would be an update that does not use Terminal at
  all.

## Review log

No pass yet. Key paths: `common/update-games.sh`, `common/install-core.sh`, `common/updates.sh`,
`common/signed-get.sh`, `common/launcher-window.swift`, `cities-skylines-2/scripts/setup.sh`, and the suites
`common/test-update-games.sh`, the three games' `scripts/test-install.sh`, `cities-skylines-2/scripts/test-setup.sh`.
