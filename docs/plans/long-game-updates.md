# A long game update: the app waits while Steam is moving, and says how far it is

Written 2026-12-04 on `main` at `046599f`. Tracking issue: #17 (the launcher's check for a waiting game update).

> **Status: check-it'd 2026-12-04 — build-ready-with-fixes (pass 1b). The fixes of pass 1 (seven lenses) and of
> pass 1b (a reader and a builder, fitted to the fold) are folded. The decisions of section 11 are answered
> (2026-12-04, all as recommended). Being built: steps G1 to G6 done, probe G0 run (8.1); G7 done 2026-12-21, after the release (`v0.5.0`, 2026-12-17) it waited for. GL0 is planned (8.2): its section was check-it'd 2026-12-05 — build-ready-with-fixes (pass 2b), folded (pass 2 the same day said needs-rework, and the section was reworked). Its decisions GLD1 to GLD4 were taken as recommended on 2026-12-04; GLD3a and GLD5 were taken as recommended on 2026-12-05. GL0 and GL2 ran on 2026-12-05 at the Studio (8.3). GL2 passed. GL0 is counted passed on James's word ("Count it passed", 2026-12-05): two real updates ran through the wait, one each way, but no direction met "Passes when" 1 to 7 as written (the count of condition 2 failed as an instrument, condition 5 was met only in GL2's start, condition 6 was not watched). The release (GD10, GLD4) no longer waits for GL0; nothing is tagged. GL1 is still to come.**
>
> **🔧 As-built (2026-12-05): partial. Steps G1 to G6 built (2026-12-04); GL0 and GL2 run (2026-12-05), GL0 passed by James's decision, GL2 passed; G7 done 2026-12-21; GL1 to come. #17's post (exit criterion 8) is up since 2026-12-21, on James's word ("Post it"): issuecomment-7924892836.** G7 (2026-12-21, found missing by an `open up` audit four days after the release): `cities-skylines-2/INSTALL.md`, "After a game update", drops "several minutes" and gains a paragraph from the `v0.5.0` notes and `launch-cs2-dxmt11.sh`'s `apply_game_update` (the wait up to a day, the lid, the stop after an hour with no progress and its three steps), with the caveat of section 8's sentence. G1 (`43b509e`): `acf_field` returns a value only when it is a
> number of at most 18 digits, in its three copies, with 4.0's text; the fixtures at `<temp>/Program Files
> (x86)/Steam/steamapps/` with the new keys; GT31 and the cases `flagsword` and `noflags`. G2: in both launchers
> 4.0's settings through `upd_num` (with `…_UPDATE_STALL`, new), 4.1's folder measure, 4.2's line, 4.3's wait with
> `caffeinate` disowned, 4.4's three messages, and 4.6's first line. Both `test-update-check.sh` files carry the
> simulated clock (`sim_case`) and GT1 to GT33 except G3's rows (GT11, GT26 but its first-line check, GT29) and
> GT30; a real-time GT32 case under `/bin/bash` checks that no "Terminated" line is written. Mutants: Cities:
> Skylines II 1 to 52, Surviving Mars 1 to 51 (one less from 10 on), all 103 applied and seen red; old 1, 3, 4
> and 9 (8) rewritten, 5 (6) kept until G3. The test is built from the second builder's reference test
> (`<workspace>/long-game-updates-p1/`), cut to G2. `CHANGELOG.md`'s Unreleased paragraph is G6's already, since
> the old one said the app stops after 60 minutes. **Deviations:** `UPD_ASK_WORDS` is left for G3, where it is
> used (4.0 put it in G2); GT30 and `upd_show_steam` are not built, since G0 found Steam's window on screen; in
> `common/test-wrappers.sh` the mutant that names the old "Steam exited" sentence is 28, not 25 (25 adds an
> older line and still applies). G3: 4.6's question in both launchers, its text as `osascript`'s arguments and
> `UPD_ASK_WORDS` in both forms, with the sentence "To stop waiting, quit Steam." that 4.6 adds when G0 finds Steam's
> window (8.1 found it); the comment above `btn=` rewritten. GT26 in both update tests (the arguments whole, a
> `buildid` holding text, the Terminal form), mutants 53 to 55 (Surviving Mars 52 to 54); mutant 10 (9) also turns
> GT26 red. The old mutant 5 (Surviving Mars 6) is retired: its number exits 2 and says so. In
> `common/test-launcher-parity.sh` the list of kept differences holds 13 lines (GT11), and GT29 checks both
> launchers' default tick against `sinceGrew >= 900` in `common/launch-progress.swift`, with mutants 37 (one
> launcher) and 38 (both, so that rule 2 stays green). The AppleScript was compiled with `osacompile` and not shown;
> the real dialog is seen at GL0 or GL1. G4: 4.5 in `common/launch-progress.swift` (the rule since the window
> opened gone with its parameter, `--decide <log> <since grew> <since final, or -1> <parent 1|0>`, the timer on
> `ProcessInfo.processInfo.systemUptime`, the comments and `usage()`); in `common/test-launch-progress.sh` the
> `--decide` cases in the new form, GT13 (the four that close) and GT28 (the source holds no `sinceStart`, `5400`
> or `Date()`; the old five-argument form exits 2; a long update's line shows), mutant 9 now puts a limit since the
> window opened back in the timer, and a new mutant 11 puts the clock's time in place of awake time; all 11 red. The
> window's awake-time counting is not run in a window here; the apps installed on the two Macs keep the old window
> until their next setup. G5, at `a8a0b7b` in a detached worktree: every mutant of the four test files and of
> `common/test-wrappers.sh`, 187 numbers. 185 exit 1, each with a FAIL line; the two retired ones (Cities: Skylines
> II 5, Surviving Mars 6) exit 2 and say so. By file: the Cities: Skylines II update test 54 of 55, Surviving
> Mars's 53 of 54, parity 38 of 38, the window test 11 of 11, the wrappers test 29 of 29. Each run's exit code and
> FAIL line are in section 12. Then all 50 test files exit 0 at that commit, each started directly. G6: the changelog
> paragraph needed no change (G2 put in this plan's); three sections at the foot of `cities-skylines-2/GOTCHAS.md`
> (the manifest's counts are checkpoints; the leading zero, with the error skipping an `||` measured again in a scratch
> script; the `disown`); `cities-skylines-2/EXPERIMENTS.md` rows C93 (2.4 (1)) and C94 (2.4 (2) and (3)), both
> `PARTIAL`, and C74's notes, still `PARTIAL` until GL1; `docs/plans/launch-experience.md`'s table rows, its point 3
> and 4 and LX1, each with the old text kept and dated; the five update settings in both launchers' headers. The
> tests' headers and `cities-skylines-2/scripts/README.md:40` were already current from G2 and G3 (55 mutants, 5
> retired; a run took 53 s at G5). `check-experiments.py` and `check-links.py` exit 0. Verify against: the two launchers' update-check blocks, the two
> `test-update-check.sh` files, `common/test-wrappers.sh` (OT15 (c), mutant 28), `common/test-launcher-parity.sh`
> (rules 2 and GT29), `cities-skylines-2/scripts/test-install.sh` (copies equal), `common/launch-progress.swift` and
> `common/test-launch-progress.sh`. **GL0 and GL2 (2026-12-05, the Studio, set up from `75c618f`; 8.3):** Surviving
> Mars was switched to its `1.0.7` branch and back, each a real update through the app's "Update first" (8.34 GB and
> 8.72 GB staged, under two minutes of Steam's work each), and on the way back James paused the update in
> Steam until the app stopped waiting. Seen on a real Steam: the question in both its forms, tick lines with a rising
> KB number that agree with a sampler beside them, the "GB written" line, "no progress for 5 min" and "6 min", the
> stop with 4.4's first message 7 min 18 s after the mark's last change, "Game updated" and the game's start, both
> ways. GL2 passed. GL0 is counted passed on James's word ("Count it passed", 2026-12-05) and not by 8.2's letter:
> condition 2's count failed as an instrument (`ps eww` shows no environment on macOS 27.2.1), condition 5 was met
> only in GL2's start, and condition 6 was not watched. **Deviations from 8.2:** James went on at step 5 with the
> count at 0; no line of the window was read on the way out; `SM_UPDATE_STALL` was still set on the way back; Steam
> took the paused update up by itself before the question (8.3, finding 1). The Mac is back on `release`, `v0.4.0`.
> Not seen: an update of over an hour, Cities: Skylines II's launcher, the Terminal form, sleep. Verify against: 8.3;
> `<workspace>/long-game-updates-gl0/` (`step5-7-notes.txt`, `gate-3a.log`, `gate-8a.log`, `sampler.csv`,
> `content-phases.txt`, `PUT-BACK.md`); `cities-skylines-2/EXPERIMENTS.md` C74, C93 and C94;
> `surviving-mars-relaunched/launch-relaunched.sh` (the comment above the block);
> `surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md` (U3); `CHANGELOG.md` under Unreleased.

Words used below. **The block** is the text between `# >>> update-check` and `# <<< update-check`, which both
launchers hold (Cities: Skylines II: `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`; Surviving Mars:
`surviving-mars-relaunched/launch-relaunched.sh`) and `common/test-launcher-parity.sh` (rule 2) compares.
**The manifest** is Steam's file for the game, `steamapps/appmanifest_<Steam app ID>.acf`. **The download
folder** is `steamapps/downloading/<Steam app ID>`, beside the manifest. **A tick** is one "so far" line of
the wait, every `UPDATE_TICK` seconds (60). **The window** is the start-up progress window,
`common/launch-progress.swift`. **The player's line** is the step line the window shows. **The mark** is what the
wait compares between two ticks to tell whether the update moves (4.3). **Awake time** is time the Mac is not
asleep.

## 0. Asked by James (2026-12-04, at the MacBook, while it updated Cities: Skylines II)

1. "we probably need to add that directive onto the screen when that happens": the message when the app stops
   waiting says what to do next. **Built the same day** (`046599f`), with the "-> 0" of the question. Not part
   of this plan; section 1 describes the code as that commit left it.
2. "the progress bar in launcher just stays at 0.6 despite the download progressing".
3. "yes, go ahead and write the plan and check it".
4. "keep in mind, i was downloading via the home vpn, so it was extra slow" (of the MacBook's update, 2.2).

## 1. What is true today (`046599f`)

| # | Fact | Where |
|---|---|---|
| 1 | The wait for an update ends after `UPDATE_TIMEOUT` seconds, 3600 unless `CS2_UPDATE_TIMEOUT` (`SM_UPDATE_TIMEOUT`) says otherwise, whatever Steam is doing | `launch-cs2-dxmt11.sh:365`, `:402`, `:417`; `launch-relaunched.sh:439`, `:474`, `:489` |
| 2 | Each tick prints a line of detail for the log and the player's line. The size in the player's line is `BytesDownloaded` of `BytesToDownload`, both read from the manifest | `launch-cs2-dxmt11.sh:407` to `:411`; `launch-relaunched.sh:479` to `:483`; `update_size`, `:384` and `:458` |
| 3 | `update_size` prints nothing when the total is 0 or the two numbers are equal (what an idle manifest keeps from the last update) | the same function; `test-update-check.sh` cases 9b |
| 4 | The update counts as finished when `update_pending` returns 1: `StateFlags` is 4 and `TargetBuildID` is empty, 0 or equal to `buildid` | `launch-cs2-dxmt11.sh:371` to `:379`, `:404`; `launch-relaunched.sh:445` to `:453`, `:476` |
| 5 | A Steam that has gone ends the wait at once ("Steam exited while updating the game. …") | `launch-cs2-dxmt11.sh:406`; `launch-relaunched.sh:478` |
| 6 | At the time limit the launcher stops with `die`. `die` shows an alert from the app and exits; the only thing done on exit is to release the launch lock, so Steam keeps running | `launch-cs2-dxmt11.sh:114` to `:122`, `:256`; `launch-relaunched.sh:238` |
| 7 | The update is started by forwarding `steam://validate/<Steam app ID>` to the running Steam, which was started with `-silent` | `launch-cs2-dxmt11.sh:401`; `launch-relaunched.sh:473` |
| 8 | The window closes when the log has not grown for 900 s, and when 5400 s have passed since it opened, whatever the log says. Its comment gives the reason for 5400: "a game update is allowed 60 minutes and can run a little past that, so 90 in all" | `common/launch-progress.swift:63` to `:77`; `common/test-launch-progress.sh`, the `--decide` cases and mutants 8 and 9 |
| 9 | The window's bar shows the step number of the step total (4 of 5 during an update); it does not show how far the update is | `common/launch-progress.swift:130` to `:133`, `:155` and `:156` |
| 10 | The question before an update says "Updating takes several minutes." (Cities: Skylines II) or "Updating can take several minutes." (Surviving Mars), and the first player's line of the update says "Updating the game. This can take several minutes…" | `launch-cs2-dxmt11.sh:433`, `:396`; `launch-relaunched.sh:505`, `:470` |
| 11 | Each game's app compiles the window from `common/launch-progress.swift` when setup builds the app, and the launcher is deployed by setup, so an installed Mac gets a change of either by the built-in update or by running setup | the compile: `cities-skylines-2/scripts/make-shortcut.sh:222` to `:225`, `surviving-mars-relaunched/make-app.sh:127` to `:130`; the launcher the app runs: `make-shortcut.sh:127`, `make-app.sh:24` and `:72` |
| 12 | `acf_field` exists in three copies that must stay equal: both launchers' blocks (parity rule 2) and `common/install-core.sh:142`, which `cities-skylines-2/scripts/test-install.sh:243` to `:245` compares with the Cities: Skylines II launcher's, first line and comment included. `cities-skylines-2/scripts/licence-wait-probe.sh:153` to `:157` takes `acf_field` and `update_pending` out of an installed launcher, from the line `acf_field() {` to the first line that starts with `}`. Every value any copy reads is a number (`StateFlags`, `buildid`, `TargetBuildID`, `BytesDownloaded`, `BytesToDownload`; `install-core.sh:193`, `:528`) | those files |
| 13 | The block's four settings are used as given, with no check (`launch-cs2-dxmt11.sh:364` to `:367`; `launch-relaunched.sh:438` to `:441`). A value with a leading zero that is no octal number (`08`) makes the arithmetic of the limit's message fail; bash then drops the rest of the function and goes on with the script's next top-level line, **which starts the game in the middle of the update, with no alert and no patches** (measured in a scratch script under `/bin/bash` 3.2.57 on 2026-12-04, by the security lens and again at the fold) | the same lines; `:417`, `:489` |
| 14 | The question before an update is built as AppleScript source with the manifest's build numbers pasted in (`launch-cs2-dxmt11.sh:433`, `launch-relaunched.sh:505`), while every other text the launchers show travels as an argument (`_alert`, `_notify`: `launch-cs2-dxmt11.sh:54` to `:57`, `launch-relaunched.sh:115` to `:118`). `acf_field` returns whatever stands between the quotes, number or not | those lines |
| 15 | The window's timer counts wall-clock time (`Date()`): a Mac that sleeps for 15 minutes wakes to a log that "has not grown for 900 s", and the window closes while the launcher goes on | `common/launch-progress.swift:147` to `:166` |
| 16 | Nothing in the launchers keeps the Mac awake. The installers do, with `caffeinate -i -w $$` | `common/install-core.sh:350` |
| 17 | A launcher reuses a Steam that is already running. The Cities: Skylines II launcher does so only when the last 20 lines of Steam's connection log hold a sign-in line, and stops otherwise ("Steam is running but not logged in"), so after a long update the player must quit Steam before starting the game again | `launch-cs2-dxmt11.sh:333` to `:336`; `launch-relaunched.sh:398` |
| 18 | While a launcher waits it holds the launch lock: a second start of the same game stops after 90 tries, and that game's installer, and so the built-in update for it, is refused | `launch-cs2-dxmt11.sh:255`; `common/install-core.sh:340` to `:345` |

## 2. Measured (two updates of one build, 26404411 to 26983845; Config, Measured and Inferred kept apart)

### 2.1 The Studio, 2026-12-03 (Steam alone, started `-silent`; not through the launcher)

**Config.** The Studio's wrapper of Cities: Skylines II, its own Wine 11.16, an internal APFS disk. Steam had
begun the update by itself during a sign-in at 21:27 and was stopped two seconds later; it was started again at
21:34:27 and left alone. The record: `<workspace>/wrapper-opened-directly/upd-26983845.log` (one line every
30 s) and Steam's `logs/content_log.txt` in that wrapper, read on 2026-12-04 for line shapes, times and sizes
only.

**Measured.**

| What | Value |
|---|---|
| Steam's totals, from its log line "update started" | download 67,329,044,880 bytes; stage 77,067,439,482 bytes (of which reuse 4,993,994,047 and delta 990,778,735) |
| "preallocated 87 files (73487 MB)" at the first start, 0 files at the second | Steam's MB is MiB: 73,487 MiB is 77,056,704,512 bytes, 10 MiB under the stage total (73,497 MiB) |
| The manifest's `BytesDownloaded` and `BytesStaged` at every 30 s read, minute 0 to minute 37 | 12 MB and 1113 MB, unchanged: the values of the log's "update started : download 13352032/…, stage 1167509596/…" at 21:34:37 |
| The same two at minute 38 | 64,210 MB and 73,497 MB |
| Free space on the disk (`df -g`, so GiB) | fell from 161 to 96 between minute 0 and minute 37, by about 1 every 30 s, then stood still: 65 GiB, 69.8 GB. In that run Steam downloaded 67.3 GB and staged 75.9 GB; the fall equals neither, and nobody has explained the difference |
| The phases, from Steam's log | "Downloading, Staging" 21:34:37 to 22:12:15 (37 min 38 s); "Verifying Staged" to 22:13:58 (1 min 43 s for 73,497 MB); "Committing" within the same second; `StateFlags` 4 and the new build in the manifest at minute 39 |
| "Current download rate" lines in Steam's log | 37, one every 61 or 62 s while the download ran: 36 between 206.5 and 257.9 Mbps, and one of 0.0, 16 s into "Verifying Staged". None follows it: the lines stop when the download stops |
| The manifest after the update | `BytesStaged` equals `BytesToStage` (77,067,439,482); `BytesDownloaded` equals `BytesToDownload`, both 67,330,089,968, which is 1,045,088 more than the "update started" total |

### 2.2 The MacBook, 2026-12-04 (through the app, "Update first")

**Config.** The MacBook's install, updated to `v0.4.0` minutes before; the launcher of `v0.4.0`. The download went
through a VPN, which made it slower than that Mac's own connection (James). James signed in
through Steam's sign-in window (the saved sign-in was refused), then chose "Update first". No session reads
anything on that Mac: every value below is from his screenshots and from the output of two commands he pasted
(the folder's size with Steam's counts, and the update-check lines of the app's log).

**Measured.**

| When | The player's line | Steam's own window |
|---|---|---|
| The question | "build 26404411 -> 0" (fixed in `046599f`) | |
| 14 minutes into the wait | "0.6 of 67.3 GB" | 29 % |
| 39 minutes | "0.6 of 67.3 GB" | 67 %, 155 Mbps |

| Time | The download folder, `du -sk` | The manifest |
|---|---|---|
| 02:44:32 | 54,391,316 KB | `StateFlags` 1046; `BytesDownloaded` 640,342,208 of 67,329,044,880; `BytesStaged` 7,967,037,004 of 77,067,439,482; `TargetBuildID` 26983845 |
| 02:45:02 | 54,853,796 KB (462,480 more) | the same, every value |
| 02:45:32 | 55,301,828 KB (448,032 more) | the same, every value |

`steamapps/temp` held 0 KB at all three reads. Steam's main window was on screen during the update.

**The app's log of that wait** (its tick lines, pasted afterwards):

| What | Value |
|---|---|
| Tick lines | 60, minute 1 to minute 60, every one `StateFlags` 1046 and 640,342,208 of 67,329,044,880 bytes |
| The end | the stop at the 60-minute limit; Steam's library showed Play when James next looked, so Steam finished within about a minute of the stop, before or after it |
| The next start | "Patches ensured (10, dxmt11 target)" and the badge patch applied to the new build; no warning or error after it. James played the game ("game ran fine") |

**An earlier update in the same log** (build 25127643 to 26404411, 215,589,248 bytes to download; its date is not in
the lines): tick lines at minutes 1 and 2 with `StateFlags` 6 and "0 of 0 bytes", at minute 3 with `StateFlags`
1190 and 0 of 215,589,248, then "Game updated" before minute 4 and "Patches ensured (10, dxmt11 target)".

### 2.3 Steam's own logs on the Studio (read by the platform lens on 2026-12-04: times, sizes and state names only)

**Config.** `logs/content_log.txt` of the Studio's three wrappers (they share lines from before the wrappers
were cloned), the manifests' fields that name no account, and a manifest saved in the workspace in October.
Steam client build at the 2026-12-03 update: 1794536281.

**Measured.**

| What | Value |
|---|---|
| Steam's first pass after a forwarded `steam://validate` ("Verifying Installed") | 2026-10-10, Cities: Skylines II: 138 s for 97.75 GB in 5,313 files (708 MB a second), after 12 s of "Reconfiguring". 2026-11-07, Surviving Mars: 17 s for 10.82 GB (636 MB a second) |
| The longest stretch in which no phase changed and no download ran | 150 s (2026-10-10, from the validate to "update started"); next, "Verifying Staged", 103 s (2026-12-03). That the mark stood still in them is inferred: nobody read the manifest or the folder then |
| "Verifying Staged" | not always a full pass: 4 s after a 93.9 GB first install, 93 s for 64,996 MiB, 103 s for 73,497 MiB |
| The bits of `StateFlags`, from the state names Steam prints beside the hex values | 2 Update Required, 4 Fully Installed, 8 Update Queued, 16 Update Optional, 32 Files Missing, 128 Files Corrupt, 256 Update Running, 1024 Update Started, 8192 App Running. So 1046 is 1024 + 16 + 4 + 2, and 1190 is 1024 + 128 + 32 + 4 + 2 |
| The manifest against the log's state, 2026-12-03 | the manifest read 1046 for 38 minutes while the log's state also held Update Queued and Update Running: the manifest does not carry bits 8 and 256 |
| `StateFlags` values seen in a manifest on these Macs | 4, 6, 1046, 1190 |
| A manifest saved when an update was found and not begun (October, `StateFlags` 6) | `BytesToStage` 0 with `BytesToDownload` 5,106,814,956 |
| The manifest's counts across restarts (2026-11-01, six stops in 8 hours) | each restart read back a higher count: the counts are written when an update stops, and (2026-12-03, minute 38) when the download completes |
| 2026-11-10, an update Steam had begun by itself, with the launcher's validate behind it | Steam finished the update and its state read plain "Fully Installed"; four seconds later the forwarded validation of the new build began; 36 s into it the game's start cancelled it, and it never resumed |
| Where Steam stages | every commit line reads from `steamapps\downloading\<app id>` to `steamapps\common\<game>`. Beside the folder Steam keeps `downloading\state_<app id>_<depot>` files, which the folder's size does not count. After a commit the game's folder under `downloading` is gone |
| The files after a commit | almost no holes: 105,089 MiB allocated of 105,134 MiB |
| `du -sk` on this macOS, on APFS | counts allocated blocks: a sparse 1 GiB file reads 16 KB, 100 MiB written into it 102,416 KB, written zeros count, and 1 GiB truly preallocated (`F_PREALLOCATE`) reads 1,048,576 KB with nothing written. Output is the number, one TAB, the path. A missing path gives exit 1 and no output. On the game's folder (6,636 files) it takes 0.14 s cold, 0.03 s warm; 100,000 files 0.15 s |
| `du` and links (security lens and test audit, in scratch folders) | a link inside the folder is not followed; the folder itself being a link reads 0 KB (`-H` or a trailing slash would follow it); a link higher in the path is followed; a path with a space and parentheses, unquoted, gives no output |
| How long real runs took, in these logs | updates from 15 s (0.22 GB, 2026-11-10) to 39 min (67.3 GB, 2026-12-03); a first install of 83.9 GB took 81 min. The MacBook's update of 2026-12-04 took about 60 min through a VPN (2.2) |
| The power log for 21:34 to 22:14 on 2026-12-03 | 190 assertion lines, none naming Wine or Steam: Steam does not keep the Mac awake. The Studio itself is set never to sleep, so it cannot show what a laptop does |

### 2.4 Inferred, not measured

1. **The manifest's two counts are written when an update stops and when its download completes, not while it
   runs.** Both Macs' reads show them standing still for up to an hour while data arrived (2.1, 2.2).
   Whether one is written at the start of an update that was never stopped is not shown.
2. **The download folder grows as the update is staged.** Measured: it grew by about 15 MB a second on the
   MacBook. Inferred: that it ends near the stage total, from Steam's "preallocated" and "Verified" sizes and
   from the committed files having almost no holes. It may end several GB below it, by the files Steam reuses
   (the Studio's free space fell by less than the stage total, 2.1). Nobody has read the folder's size at the
   end of an update, or during "Verifying Staged". **It shrinks while Steam commits**, since a commit moves
   the files out (2.3), so in the last minute the number runs backwards.
3. **`du` counts what is written, not what Steam preallocated**, only because Wine's preallocation does not
   allocate blocks: at 02:44 the MacBook's folder held 55.7 thousand million bytes of a preallocated 77.1.
   That is measured for the Cities: Skylines II engine and not for the Surviving Mars engine. On a volume
   without sparse files the folder would show its full size at once and then stand still.
4. **During Steam's first pass over the installed files the app has no number to show.** Measured on the
   MacBook's earlier update: two ticks with `StateFlags` 6 and no total. Inferred: that the folder does not
   exist yet then.
5. **Not known:** whether Steam's main window comes on screen when the update is started by the launcher with
   a saved sign-in (on the MacBook James had signed in through Steam's window first; on the Studio nobody
   looked); whether `steam://open/downloads` brings it up under Wine after `-silent` (the platform lens: on
   Valve's list of `steam://open/` names, perhaps 70 % that it does); whether `BytesToStage` is written at
   the start of an update that runs without a stop; and whether a laptop left alone sleeps during an update
   (2.3's last row says Steam does nothing to prevent it).

**Since GL0 (2026-12-05, 8.3, finding 10), measured on Surviving Mars's engine and two updates of about 8.5 GB:** of
(1), the two counts read 0 through an update that was never stopped, until its download had ended, and each stop
wrote them; of (2), the folder ended at the stage total (under 0.1 % above it), stood there during "Verifying
Staged", and the last tick's number was lower; of (3), the folder rose from under 2 GB and did not show its full
size at once; of (5), `BytesToStage` was written when the download began, and Steam's window was on screen (James
read its progress and paused in it).

## 3. Target

1. While Steam is moving the update forward, the app keeps waiting, and starts the game when the update is in.
   It never stops sooner than it does today (60 minutes).
2. The player's line shows a number that moves while the update moves, and says so when nothing has moved for
   five minutes.
3. When nothing has moved for a set time, the app stops and says what to look for and what to do.
4. The window stays up as long as the launcher is still reporting, also across a sleep of the Mac.
5. The Mac does not fall asleep by itself during the wait.
6. No setting and no value in Steam's manifest that is not a plain number can break the wait or reach a
   dialog.

## 4. Design

The shell fragments of 4.0 to 4.3 were run together on a simulated clock, in a scratch folder under
`/bin/bash` 3.2.57, when the reviews were folded (2026-12-04). The line counts and the words that section 7
states are from that run. The Swift of 4.5 and the dialog of 4.6 were not run.

### 4.0 Settings and the manifest's values: plain numbers only

The four settings of section 1's row 13, and the new one, go through one function, at the head of the block
(step G2; `UPD_ASK_WORDS` of 4.6 is set with them):

```bash
upd_num() {   # <value> <default> <least> -> the value as a plain number of at most 9 digits, or the default
  case "$1" in ''|*[!0-9]*|??????????*) echo "$2"; return 0 ;; esac
  local n=$((10#$1))
  if [ "$n" -ge "$3" ]; then echo "$n"; else echo "$2"; fi
}
UPDATE_POLL=$(upd_num "${CS2_UPDATE_POLL:-}" 10 1)            # seconds between manifest reads while updating
UPDATE_TICK=$(upd_num "${CS2_UPDATE_TICK:-}" 60 1)            # seconds between "so far" lines while updating
UPDATE_STALL=$(upd_num "${CS2_UPDATE_STALL:-}" 3600 1)        # give up when nothing has moved for this long
UPDATE_TIMEOUT=$(upd_num "${CS2_UPDATE_TIMEOUT:-}" 86400 0)   # give up after this long in all; 0 = no such limit
UPDATE_ASK_SECS=$(upd_num "${CS2_UPDATE_ASK_SECS:-}" 120 1)   # unanswered question -> launch the installed build
[ "$UPDATE_TICK" -le "$UPDATE_STALL" ] || UPDATE_TICK=$UPDATE_STALL   # the standing-still check is made at ticks
UPDATE_QUIET=300                                              # the player's line says so when nothing has moved for this long
```

Surviving Mars's copy reads `SM_UPDATE_…`. Measured: `08` gives 8 and `0800` gives 800; `abc`, empty, 23
digits, `-1` and ` 5` give the default; `0` and `00` give the default where the least is 1, and 0 (no limit)
for `UPDATE_TIMEOUT`. So a standing-still limit of 0 is not a setting: it means the default.

`acf_field` returns a value only when it is a number, in all three copies of section 1's row 12:

```bash
acf_field() {   # first "<key>" "<value>" pair, if its value is a number of at most 18 digits; otherwise nothing
  local v
  v=$(sed -n "s/^[[:space:]]*\"$1\"[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$MANIFEST" 2>/dev/null | head -1)
  case "$v" in *[!0-9]*|???????????????????*) v= ;; esac
  echo "$v"
}
```

- The first line, comment included, is the same in the two launchers and in `common/install-core.sh`. It
  names no count of keys, so it is true in all three.
- `head -1` stays the selector and the number rule comes after it. A top-level value that is rejected reads
  as empty; it does not fall through to a key of the same name deeper in the file (the security lens ran the
  other order and it did).
- A manifest key can occur a second time, deeper, inside a depot's entry. The MacBook's pasted output showed
  a second `BytesDownloaded` and `BytesToDownload` pair; the Studio's manifests hold each key once. The
  fixtures of section 7 hold a deeper pair.
- What changes for a reader: a `StateFlags` that is no number now reads as an unreadable manifest
  (`update_pending` returns 2, "update check skipped"), and a `buildid` that is no number as an empty build
  number. A manifest read while Steam rewrites it can give empty values for one read, as today.
- The function ends with `}` at the start of a line, which is what `licence-wait-probe.sh` cuts at.

### 4.1 The measure: the size of the download folder

In the block, after the settings:

```bash
UPD_DL="${MANIFEST%/*}/downloading/949230"    # where Steam stages the files of an update of this game
update_staged_kb() {   # KB on disk in the download folder; 0 when there is none
  local kb
  kb=$(du -skP "$UPD_DL" 2>/dev/null | cut -f1)
  case "$kb" in ''|*[!0-9]*|???????????????*) kb=0 ;; esac
  echo "$kb"
}
```

- `MANIFEST` is set before the block in both launchers (`launch-cs2-dxmt11.sh:362`, `launch-relaunched.sh:107`).
  Its path holds a space and parentheses ("Program Files (x86)"), so `"$UPD_DL"` stays quoted; unquoted, `du`
  prints nothing and the fallback turns that into 0 without a word (2.3).
- The comment names no game: a comment that named the other game's ID would be one more line that differs
  between the two launchers.
- `du` is called by its plain name, as `sed` and `head` are in the same block, so that a test can put its own
  first. Nothing named `du` is in a wrapper's `wine/bin`, which is first on the launchers' `PATH` (the
  security lens listed the Studio's).
- `-P` is `du`'s default and is written out: a download folder that is itself a link reads 0, and a link
  inside it is not followed (2.3).
- **The fallback hides faults.** A wrong path, an unreadable folder and a broken fake `du` in a test all read
  as 0 KB. So every test that uses the folder's size asserts the KB number in the log line (section 7).

### 4.2 The player's line

```bash
upd_mins() {   # <seconds> -> "14 min"; from an hour on "1 h 5 min", and "2 h" on the hour
  local h=$(($1 / 3600)) m=$(($1 % 3600 / 60))
  if [ "$h" = 0 ]; then echo "$m min"; elif [ "$m" = 0 ]; then echo "$h h"; else echo "$h h $m min"; fi
}
update_size() {   # <KB in the download folder> <the most KB seen in this wait> -> ", 55.6 GB written", or nothing
  case "$1" in ''|*[!0-9]*|???????????????*) return 0 ;; esac
  case "$2" in ''|*[!0-9]*) return 0 ;; esac
  local kb=$((10#$1)) top=$((10#$2))
  [ "$kb" -lt 97657 ] && return 0     # under 0.1 GB: nothing to say yet
  [ "$kb" -lt "$top" ] && return 0    # less than before: Steam is moving the files into the game
  local b=$((kb * 1024))
  echo ", $((b / 1000000000)).$((b / 100000000 % 10)) GB written"
}
```

The line a player reads at a tick is one of three:

| When | The line |
|---|---|
| Nothing in the mark has changed for five minutes or more (`UPDATE_QUIET`): this row wins over the next | "Updating the game: 47 min so far, no progress for 12 min…" |
| The folder holds 0.1 GB or more, and not less than at an earlier tick | "Updating the game: 39 min so far, 55.6 GB written…" |
| Otherwise (Steam's first pass over the files; the folder shrinking at the commit) | "Updating the game: 2 min so far…" |

- **The amount alone, with no total** (GD3). The folder is measured in bytes staged, and Steam's own window
  counts the download: for the update of 2026-12-04 that is 77.0 GB against 67.3 GB, and a player who has
  both windows open would see two totals that disagree. The folder may also end below the stage total (2.4
  (2)), and before an update starts Steam may hold no stage total at all (2.3). "Written" is a different word
  from Steam's "downloaded", it is true in every state, and it moves: with the MacBook's numbers at 02:44:32
  the line reads "55.6 GB written".
- **No number that runs backwards.** `top` is the most KB seen in this wait; a smaller size is not shown.
- **Minutes past 60** are written "1 h 5 min so far". The log line keeps plain minutes.
- **The window cuts a line at about 60 characters** and does not wrap (`common/launch-progress.swift:125` to
  `:129`: one label, 368 points, 12-point system font; the words lens measured each candidate). The longest
  lines the code can write before the limit of 24 hours, "Updating the game: 23 h 59 min so far, 110.1 GB
  written…" and "Updating the game: 23 h 59 min so far, no progress for 59 min…", are 56 and 62 characters.
  The words lens's report gives 330 of the 368 points for "…12 h 55 min so far, 100.4 GB written…" and 364 for
  the "no progress" line at its longest. A standing-still limit set above an hour can make the "no progress"
  line longer than 62 characters (67 at most), and the window then cuts its end: accepted, for a setting. Parity rule 6 holds a step
  text to 62 characters as written and to no `"` inside it, so the step line calls `upd_mins $waited`
  without quotes (the value is the loop's own number).
- So advice about sleep, and how to end the wait, cannot go in the window. It goes in the question (4.6).

### 4.3 The wait: as long as something moves, a limit on standing still, a far limit in all

```bash
apply_game_update() {
  local waited=0 last=0 moved=0 top=0 rc kb total size mark seen caf
  echo "Updating the game through Steam ($(upd_desc))…"
  step 4 "Updating the game. A large update can take over an hour…"
  caffeinate -i -w $$ >/dev/null 2>&1 & caf=$!; disown   # the Mac does not fall asleep by itself during the wait (GD9)
  seen="$(update_staged_kb) $(acf_field StateFlags) $(acf_field BytesDownloaded) $(acf_field BytesStaged)"
  "$WINE" "$STEAM" "steam://validate/949230" >/dev/null 2>&1 & disown
  while [ "$UPDATE_TIMEOUT" = 0 ] || [ "$waited" -lt "$UPDATE_TIMEOUT" ]; do
    sleep "$UPDATE_POLL"; waited=$((waited + UPDATE_POLL))
    update_pending; rc=$?
    if [ "$rc" = 1 ]; then kill "$caf" 2>/dev/null; echo "Game updated to build $UPD_FROM."; step 4 "The game is updated…"; return 0; fi
    steam_exe_up || die "<4.4: Steam closed>"
    if [ $((waited - last)) -ge "$UPDATE_TICK" ]; then
      last=$waited
      kb=$(update_staged_kb); [ "$kb" -gt "$top" ] && top=$kb
      total=$(acf_field BytesToStage)
      mark="$kb $(acf_field StateFlags) $(acf_field BytesDownloaded) $(acf_field BytesStaged)"
      if [ "$mark" != "$seen" ]; then seen=$mark; moved=$waited; fi
      echo "Still updating the game — $((waited / 60)) min so far (StateFlags $(acf_field StateFlags), $kb KB in the download folder, to stage ${total:-?} bytes, last change at $((moved / 60)) min)."
      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "<4.4: standing still>"
      if [ $((waited - moved)) -ge "$UPDATE_QUIET" ]; then size=", no progress for $(upd_mins $((waited - moved)))"
      else size=$(update_size "$kb" "$top"); fi
      step 4 "Updating the game: $(upd_mins $waited) so far${size}…"
    fi
  done
  die "<4.4: the limit in all>"
}
```

The comment above today's limit message (`launch-cs2-dxmt11.sh:414` to `:416`) is rewritten for the two
messages.

- **The mark** is the folder's size in KB and the manifest's `StateFlags`, `BytesDownloaded` and
  `BytesStaged`. A change in any of the four between two ticks counts as moving. `seen` is taken before the
  validate is forwarded, so the first tick is compared with the state before the update.
- **The order inside a poll matters and is tested:** the update being in wins over everything; a Steam that
  has gone wins over standing still; the log line of a tick is written before the standing-still check, so
  the log's last line shows the state at the stop.
- **The limit on standing still is 60 minutes** (GD2). With it the app never stops sooner than it does
  today. What it has to outlast is the longest phase in which nothing in the mark changes, and the longest
  measured is 150 s (2.3). Steam's first pass reads about 700 MB a second on the Studio's disk; the installed
  game is 110.2 GB, so the pass is about 156 s there, and it would take a disk that reads under 31 MB a
  second to fill 60 minutes. A download that is only slow, as through a VPN, still changes the folder's size
  at every tick and is not standing still.
- **The limit in all is 24 hours of awake time** (GD1), and `0` switches it off. Any change counts as
  moving, so a Steam that tries and fails in a loop would otherwise hold the wait for ever, and while a wait
  lasts the launch lock is held (section 1, row 18). A real update that needs longer (67 GB at 5 Mbps is 30
  hours) meets the limit's message, which is right for it: Steam goes on, and the player starts the game
  when it is in.
- **Steam's `content_log.txt` is not read.** Its wording can change with any Steam client update, and its
  rate lines stop when the download stops (2.1), so it would not show a later phase moving either.
- **`waited` counts the seconds slept**, as today. `sleep` does not run while the Mac is asleep, so both
  limits are in awake time.
- **Keeping the Mac awake** (GD9): `caffeinate -i` holds off the sleep a Mac falls into when left alone, as
  the installers do (`common/install-core.sh:350`). `-w $$` ends it with the launcher if the launcher stops
  with `die`; when the update is in, it is ended at once, so that a game session does not keep the Mac awake
  on the launcher's account. It does not stop the sleep of a closed lid or of an empty battery; the question
  says so (4.6). **`disown` after `caf=$!` is needed:** without it bash 3.2 writes a line "… Terminated: 15
  caffeinate …" with the launcher's path to stderr when the job is ended, and the app's shim sends stderr to
  the log (both re-checks measured it; with `disown` it is silent).
- **What standing still can be, that the app cannot tell apart:** an update paused in Steam, one queued
  behind another app's download, a full disk, a lost connection, the account's Steam session taken by a
  Steam in another wrapper (the other game started, or the Windows Steam opened), or Steam busy checking
  files on a very slow disk. The message of 4.4 names the first four.
- **How a player ends the wait:** by quitting Steam. The launcher then stops with the "Steam closed" message
  and Steam takes the update up again at the next "Update first". Closing the progress window does not end
  the wait.

### 4.4 The words (GD7: James reads them before they are built)

Standing still. The time is `$(upd_mins $UPDATE_STALL)`: "1 h" by default.

> The app has seen no progress in the game update for 1 h, so it has stopped waiting and Cities: Skylines II
> will not start this time. Steam is still open. Look at the Downloads page in Steam's window: the update may
> be paused, waiting behind another download, or stopped because the disk is full or the internet connection
> is gone. Once it runs again, leave Steam open and keep the Mac awake. When Cities: Skylines II shows a Play
> button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game
> again from its app.

The limit in all. The time is `$(upd_mins $UPDATE_TIMEOUT)`: "24 h" by default.

> The game update is not finished after 24 h, so Cities: Skylines II will not start this time. Steam is still
> open and may still be updating it: leave Steam open and keep the Mac awake. When Cities: Skylines II shows a
> Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the
> game again from its app. If no Play button comes, look at the Downloads page in Steam's window for what
> holds the update up.

Steam closed (today: "Steam exited while updating the game. Start the game again and choose Update first."):

> Steam closed before the game update was finished. To go on with it, start the game again and choose Update
> first.

- Surviving Mars's copies carry its name.
- **"Do not press it":** Steam's Play button starts the game without the launcher, and so without the fixes
  the launcher applies after an update.
- **"Quit Steam" stays** (section 1, row 17): after a long update the Cities: Skylines II launcher would
  refuse the Steam it finds running.
- **The words that depend on probe G0** (section 8): "Look at the Downloads page in Steam's window" in the
  first message, the last sentence of the second, and the question's sentence about quitting Steam (4.6). If G0 shows Steam's window is not on screen, the launcher
  forwards `steam://open/downloads` to the running Steam just before the first two messages, from one
  function both call:
  `upd_show_steam() { steam_exe_up && { "$WINE" "$STEAM" "steam://open/downloads" >/dev/null 2>&1 & disown; }; return 0; }`
  (one more line that differs between the launchers, for `$STEAM_WINE`: the parity list counts both sides of a
  difference, so it then holds 15). The `steam_exe_up` test in it is held by reading and by no test: no case
  can have Steam gone at that point, since the same poll has just found it running.
  If that does not bring the window up either, the words are changed before they are built, and this plan is
  checked again for that part.
- Not verified: that the Windows Steam draws its menu inside its own window, where "Steam > Exit" is. James
  followed the same words on the MacBook on 2026-12-04 and the next start worked.

### 4.5 The window: no limit since it opened, and awake time

- The rule `if sinceStart >= 5400 { return false }` goes, with its parameter: `staysUp` and `--decide` lose
  "seconds since start", so `--decide` takes `<log> <since grew> <since final, or -1> <parent 1|0>`.
- The timer counts awake time. `started` (`:143`) goes; `lastGrew` (`:145`) starts as
  `ProcessInfo.processInfo.systemUptime`, `now` (`:148`) is that value at each firing, `finalAt` (`:146`)
  becomes a `TimeInterval?`, and the two `timeIntervalSince` calls (`:164`, `:165`) become subtractions. The
  value does not advance while the Mac sleeps, where today's `Date()` does. So a Mac that slept does not wake to "900 s without a line". Not run; Apple documents the value
  as the time the system has been awake since its last restart.
- What still closes the window: an `ERROR:` line, 5 s after the final step, 900 s awake without a new line in
  the log, a shim that has gone, and the player's click on its close button. During an update the launcher
  writes a line every tick (60 s, and never more than the standing-still limit), so the 900 s rule does not
  fire while the wait is alive; a test holds the tick's default below the window's number (GT29).
- Every place that names the old form: in `common/launch-progress.swift` the header (`:9`, `:10`), the
  comment above `staysUp` and the function (`:63` to `:77`), `usage()` (`:80`), the `--decide` parsing
  (`:94` to `:98`) and the timer with its declarations (`:143` to `:166`); in `common/test-launch-progress.sh` the header (`:16`),
  line `:43`, the `--decide` cases (`:84` to `:95`) and the usage case (`:99`, which becomes `1 x 1`); and in
  `docs/plans/launch-experience.md` lines `:176` and `:177` (the old first line and "3.4 of 5.1 GB"), `:209`
  to `:210` and `:214` to `:215`.

### 4.6 The question before the update, and the first line (GD4)

One sentence, used by both forms of the question:

```bash
UPD_ASK_WORDS="Updating can take a few minutes, or more than an hour for a large update. Keep a laptop plugged in and its lid open."
```

- **The dialog's text travels as arguments**, as `_alert`'s does, and no longer as AppleScript source:

  ```bash
  btn=$(osascript -e 'on run a' -e 'button returned of (display dialog (item 1 of a) buttons {"Play anyway", "Update first"} default button "Update first" with title (item 2 of a) giving up after ((item 3 of a) as integer))' -e 'end run' -- "$msg $UPD_ASK_WORDS" "$TITLE" "$UPDATE_ASK_SECS" 2>/dev/null)
  ```

  The security lens ran this against a fake `osascript` under `/bin/bash`: a message holding AppleScript
  arrived whole as one argument, the button list was not brace-expanded, and the button compare worked. It
  was not run against the real `osascript`; GL0 or GL1 shows the real dialog. With `$TITLE` and one
  sentence, the two launchers' `btn=` lines are equal, so the parity list holds 13 lines (15 today).
- **The Terminal form** (`printf`, both launchers) carries no sentence about time today; it gains the same
  one: `printf '%s %s\nUpdate first? [Y/n] …' "$msg" "$UPD_ASK_WORDS" "$UPDATE_ASK_SECS"`.
- **The first line** of the update: "Updating the game. A large update can take over an hour…" (56
  characters). It is part of 4.3's fragment and so lands with step G2.
- The comment above `btn=` about bash 3.2 expanding the braces inside `[` is history once the text is in
  single-quoted arguments: it is rewritten, and the mutant that put the test inside `[` (Cities: Skylines II 5,
  Surviving Mars 6) is retired, since nothing can turn it red any more (measured by the second builder).
- The fake `osascript`'s record holds a `--` argument between `end run` and the message.
- **If G0 shows Steam's window can be reached**, the sentence gains: "To stop waiting, quit Steam."
- The measured range is 15 seconds to 81 minutes (2.3); the size is not known when the question is asked, so
  the sentence names the cause of a long wait instead of a number.

### 4.7 What does not change

How an update is found (`update_pending`), the question's buttons and its two-minute limit,
`steam://validate`, the patches applied again afterwards, the game starting by itself after the update
(GD6), the window's bar (GD5), and what `die` does to Steam (nothing).

## 5. Not in this plan, and known limits

- **The phase in words** ("Checking the downloaded files…"): 4.3 says why Steam's log is not read.
- **The bar as a measure of the update** (GD5).
- **An update Steam begins by itself** during a sign-in, outside the launcher's question (2.1). The launcher's
  check finds it at the next start. In that case the manifest can read "fully installed" while Steam still has
  a validation of the new build queued (2.3, 2026-11-10); the launcher then patches and starts the game, and
  the game's start cancels the validation. Unchanged here; GL1 notes it if it is seen.
- **A second click on the game's tile in 14unch3r** starts a second launcher, which after its 90 tries
  writes an `ERROR:` line into the same log and so closes the first launcher's window. It exists today and
  matters more with a long wait: an issue, on James's word.
- **With no window** (a launcher run without its app, quiet) every tick line is a notification, now for up
  to 24 hours instead of 60 minutes.
- **A volume without sparse files** would show the folder at its full size at once (2.4 (3)); the app would
  then say "no progress" for an hour and stop, as it does today at 60 minutes. Not checked for.
- **`du` can be slow or blind:** an unreadable folder inside the download folder is undercounted without a
  word, and a dead network mount behind a link in the path would hold a tick for as long as `du` hangs.
  macOS has no `timeout`. Accepted.
- **A first install of a game.** The installers do not wait for Steam's download; the guides do that part.

## 6. Steps

Each code step lands with its tests in one commit. All are committed to `main`.

| Step | What | Files |
|---|---|---|
| G0 | The probe of section 8, on James's word | a script in `<workspace>/long-game-updates/`, its output beside it; the result in this plan |
| G1 | 4.0's `acf_field` in its three copies, with GT31 and the fixtures' new place and keys (section 7). Nothing a player sees changes | the two launchers, `common/install-core.sh`, the two `test-update-check.sh`; `cities-skylines-2/scripts/test-install.sh` and `test-licence-wait-probe.sh` must pass unchanged |
| G2 | 4.0's settings and 4.1 to 4.4 in one commit, with the first line of 4.6, after G0 and after GD1 to GD4 and GD7 to GD9. The settings do not land before the wait that uses them: `main` never holds the 24-hour limit without the standing-still rule. Tests GT1 to GT5, GT7, GT9, GT10, GT14 to GT23, GT25, GT27, GT32, GT33, and GT30 if G0 says so. Today's cases 7b, 8, 9 (`steamgone`, the "Steam closed" words) and 9b rewritten; today's mutants that no longer apply as written: Cities: Skylines II 1 and Surviving Mars 2 (the old first line), 3 and 4 (the "Game updated" line now begins with `kill`), 4 and 5 (the zero-total rule is gone: the number takes GT4's "0.1 GB rule removed"), 9 and 8 (rewritten against the new limit message). `common/test-wrappers.sh`: OT15 (c) and its mutant 25 name the old "Steam exited" sentence in both launchers | the two launchers, the two `test-update-check.sh`, `common/test-wrappers.sh` |
| G3 | The rest of 4.6: the question as arguments, `UPD_ASK_WORDS`, the Terminal form. Tests GT11, GT26 and GT29; today's case 9c; mutant 5 (Surviving Mars 6) retired; the parity list and its count | the two launchers, the two `test-update-check.sh`, `common/test-launcher-parity.sh` |
| G4 | 4.5. Tests GT13 and GT28 | `common/launch-progress.swift`, `common/test-launch-progress.sh` |
| G5 | Every mutant of all four test files and of `common/test-wrappers.sh` applied and recorded (exit criterion 3), then every test file | no file changes but the record |
| G6 | The record: `CHANGELOG.md` under Unreleased, where the paragraph of `046599f` (line 18, "It stops after 60 minutes…") is replaced by the one in the review corrections below; `cities-skylines-2/GOTCHAS.md` (the manifest's counts are checkpoints, measure the folder; a setting with a leading zero dropped the launcher to its next top-level line; a background job ended with `kill` prints a line unless it was disowned); rows in `cities-skylines-2/EXPERIMENTS.md`'s register, by that file's conventions, for 2.4 (1) and (2), and row C74's evidence; the two tests' headers and `cities-skylines-2/scripts/README.md:40` (the mutant count and the run time); `docs/plans/launch-experience.md` at the lines 4.5 names; the settings' names where the launchers' headers list settings; this plan's as-built note | those files |
| G7 | At the release that carries it, not before: `cities-skylines-2/INSTALL.md`, "After a game update" | that file |

## 7. Tests

**Two runners.** Today's `run_case` (real time, a fake wine that rewrites the manifest after a delay) stays for
the cases that exist today. The new cases use `sim_case`, on a simulated clock:

- It runs the block under `/bin/bash`, with `sleep`, `du`, `caffeinate`, `kill`, `steam_exe_up`, `step`,
  `note`, `die` and `ensure_patches` defined as shell functions before the block is read.
- `sleep` adds its argument to a clock, then calls the case's scenario, which sets the fake `du`'s number and
  rewrites the fixture manifest for that time. After the case's poll cap (400 unless the row says otherwise)
  `sleep` prints `CAP` and ends the case, which is a failure. So no case waits in real time, and a mutant that
  never finishes is red. The block's two `&` lines (`caffeinate`, the validate) run as short subshells of
  those functions, so no test relies on which of the two writes its record first.
- The fake `du` writes the arguments it was given to a file and prints `<number><TAB><the path it was
  given>`; told the folder is missing, it prints nothing and returns 1.
- `sim_case` sets no `…_UPDATE_…` setting by itself. A row that says "defaults" sets only the poll, to 60, so
  that an hour is 60 polls.
- **Every fixture manifest, old and new, is at `"$T/Program Files (x86)/Steam/steamapps/"`**, and
  `mk_manifest` gains `BytesToStage`, `BytesStaged`, a way to leave a key out, and a second, deeper
  `BytesDownloaded` and `BytesToDownload` pair inside a depot's entry.
- **The real-time runners** (`run_case`, `dialog_case`, `tty_case`) set `TITLE`, which the block now reads
  under `set -u`, and put a fake `caffeinate` on `PATH`, or the real one would run. `run_case` gains a real
  time limit of 40 s for a case (the second builder used `python3` with `signal.alarm` and `execvp`), so that
  a real-time mutant that never ends is red.
- The simulated `step` prints `STEP <n>: <text>`, as today's stub does; `[4/5]` is the real launcher's form
  and appears only in GT27 and GT28.
- Both `test-update-check.sh` files get the same cases, the Surviving Mars one with its own ID, title and
  setting names. Parity makes both titles and both IDs equal before it compares, so **only a game's own GT23
  and GT25 can catch the other game's ID or name in its copy.**

Counts below are for a poll of 60 unless the row gives another, and were measured at the fold (section 4's
first paragraph). "Log lines" are the "Still updating" lines; "step lines" the "Updating the game: …" lines.

| ID | Case | Passes when | The mutants that must turn it red |
|---|---|---|---|
| GT1 | The size comes from the folder: defaults; fake `du` 54391316; the manifest holds `StateFlags` 1046, `BytesToStage` 77067439482, `BytesStaged` 7967037004, `BytesDownloaded` 640342208 of 67329044880; Steam finishes at 120 s | the one step line is "Updating the game: 1 min so far, 55.6 GB written…"; no step line holds "0.6" or " of " | the tick gives `update_size` the manifest's `BytesDownloaded` in KB, as both of its values, instead of the folder's size (the line then shows "0.6") |
| GT2 | The real `du` (no fake) on the real form of the path: a file of 2048 KB in `downloading/<this game's ID>`, and 4096 KB in `downloading/<the other game's ID>` beside it | the log line holds "2048 KB in the download folder" | `update_staged_kb` measures `${MANIFEST%/*}`; `"$UPD_DL"` unquoted; the other game's ID in `UPD_DL` |
| GT3 | No download folder, the real `du` | the log line holds "0 KB in the download folder"; nothing on stderr; the step line is "Updating the game: 1 min so far…" | `update_staged_kb` without its fallback to 0 |
| GT4 | `update_size` called directly: `97656 97656`; `97657 97657`; `54391316 60000000`; `abc 0`; an empty first value; ` 5 5`; a first value of 15 digits; and, in a run, a fake `du` that prints `abc<TAB>path` | nothing; ", 0.1 GB written"; nothing for each of the rest, with nothing on stderr; the run's log line holds "0 KB in the download folder" | the 0.1 GB rule removed; the "less than before" rule removed; the first guard narrowed to the empty case; `update_staged_kb`'s guard narrowed to the empty case |
| GT5 | The size never runs backwards: fake `du` 50000000, 75000000, 20000000, 0 at ticks 1 to 4, Steam finishes at 300 s | step lines 1 and 2 hold "51.2 GB written" and "76.8 GB written"; step lines 3 and 4 hold no " GB"; "Game updated to build" | `top` not raised at the tick |
| GT6 | folded into GT16 | | |
| GT7 | Moving until the limit: `…_UPDATE_STALL=120`, `…_UPDATE_TIMEOUT=600`, the folder grows at every poll, Steam never finishes | `DIE` with "is not finished after 10 min"; no "seen no progress"; exactly 10 log lines | the folder's size left out of the mark; `moved` set at the first change only |
| GT8 | folded into GT18 | | |
| GT9 | Today's case 8, in real time (`…_UPDATE_TIMEOUT=3`), with the words of 4.4 | `DIE` with the whole limit message, "after 0 min", this game's title twice, "do not press it" and "Steam > Exit" | mutant 9 of the Cities: Skylines II test (8 of Surviving Mars's), rewritten to strip the directive from the new limit message; the loop's condition replaced by `while :` (red through `run_case`'s 40 s limit) |
| GT10 | Settings that are no plain number. Directly, after the block is read with each of `08`, `0800`, `0`, `00`, `abc`, empty, 23 digits, `-1` given as all five settings: the values of 4.0's paragraph. In a run: `…_UPDATE_STALL=08`, poll 1, tick 1, nothing moves. In a second run: `…_UPDATE_TICK=999999`, `…_UPDATE_STALL=120`, nothing moves | the values; first run: `DIE` with "for 0 min" after exactly 8 log lines, nothing on stderr; second run: `DIE` after exactly 1 log line | `10#` removed from `upd_num`; the "at least" rule removed (a standing-still limit of 0 then stops a growing update at its first tick: a third run, `…_UPDATE_STALL=0`, the folder growing, Steam finishing at 180 s, expects "Game updated"); the line that holds the tick to the standing-still limit removed (`CAP`) |
| GT11 | Parity: the two blocks differ only in the listed lines, and the list holds 13 (15 with GT30's function) | rule 2 of `common/test-launcher-parity.sh`; rule 6 for the new step texts | its mutants 2 and 3, as today |
| GT12 | folded into GT28 | | |
| GT13 | The window still closes: 900 s of silence; `ERROR:`; 5 s after the final step; the parent gone | "close" in each | today's mutants 6, 7, 8 and 10 |
| GT14 | Moved, then stopped: defaults; the folder grows for 10 minutes, then nothing changes | `DIE` with "seen no progress in the game update for 1 h"; exactly 70 log lines, the last holding "70 min so far" and "last change at 10 min"; step lines "15 min so far, no progress for 5 min…" and "1 h 9 min so far, no progress for 59 min…" | `seen=$mark` dropped (`CAP`); `moved` set at the first change only (61 log lines); the `UPDATE_QUIET` branch removed |
| GT15 | The manifest moves, the folder does not: defaults; three runs that change only `StateFlags` (1046 and 1302 in turn), only `BytesDownloaded`, only `BytesStaged` at every tick for 65 minutes, then Steam finishes | "Game updated to build" and no `DIE`, after 65 log lines, in each | one per key: that key left out of `mark` and `seen` |
| GT16 | Nothing moves, defaults (no `…_UPDATE_STALL`, `_TICK` or `_TIMEOUT` in the case) | `DIE` with the whole standing-still message (GT25) and "for 1 h"; exactly 60 log lines and 59 step lines; the step line of minute 4 holds no "no progress", that of minute 5 holds "no progress for 5 min"; no `ENSURE_PATCHES`; no `-shutdown` in the wine log | the default 3600 changed; `seen` left empty before the loop (61 log lines) |
| GT17 | The time in each message follows its own setting: `…_UPDATE_STALL=600`, `…_UPDATE_TIMEOUT=7200`; one run with nothing moving, one with the folder growing at every poll | "seen no progress in the game update for 10 min" after 10 log lines; "is not finished after 2 h" after 120 | the standing-still message built from `UPDATE_TIMEOUT`; the limit message built from `UPDATE_STALL` |
| GT18 | A long update on defaults: the folder grows at every tick, and Steam finishes at 7560 s | 125 log lines, among them "60 min so far" and "125 min so far"; step lines that hold "1 h so far, " and "2 h 5 min so far, "; a later step line shows a larger size than an earlier one; "Game updated to build"; one `ENSURE_PATCHES` (Cities: Skylines II) | the limit in all put back to 3600; `upd_mins` printing plain minutes; the tick's size taken from a value read once before the loop |
| GT19 | The check is made at a tick, not between: poll 10, tick 60, `…_UPDATE_STALL=90`, nothing moves | `DIE` after exactly 2 log lines | the standing-still check moved outside the tick's `if` (1 log line) |
| GT20 | Steam gone wins over standing still: nothing moves, `steam_exe_up` fails from the first poll; poll 1, tick 1, `…_UPDATE_STALL=1` | `DIE` with "Steam closed before the game update was finished"; no "seen no progress" | the tick placed above the `steam_exe_up` line |
| GT21 | The update lands at the poll where the app would stop: defaults, nothing moves, Steam finishes at 3600 s. The fixture waits by its target build alone (`StateFlags` 4, `TargetBuildID` another build), and the finish rewrites only `buildid`, so that the finish itself changes nothing in the mark | "Game updated to build", no `DIE`, 59 log lines | the tick placed above the `update_pending` check (60 log lines and a `DIE`) |
| GT22 | The log line's form, in GT1's case | the line is exactly `Still updating the game — 1 min so far (StateFlags 1046, 54391316 KB in the download folder, to stage 77067439482 bytes, last change at 0 min).`; with `BytesToStage` left out, or holding `1). Sign in (2`, it reads "to stage ? bytes" and holds none of that text | `${total:-?}` written `$total` |
| GT23 | The call and the path: in GT1's case the fake `du`'s record; and the real `du` with `downloading/<this game's ID>` a link to a tree of 4096 KB | the record holds one form only, `-skP` and the one argument `<T>/Program Files (x86)/Steam/steamapps/downloading/<this game's ID>`; the link reads "0 KB in the download folder" | `-P` changed to `-H` (4096) |
| GT24 | folded into GT4 | | |
| GT25 | The whole standing-still message, each game's own | one pattern for every sentence of 4.4's first message with this game's title twice; the other game's title is not in it | the sentence that begins "Look at the Downloads page" removed; "do not press it" removed |
| GT26 | The question and the first line | the fake `osascript`'s record: the `-e` arguments equal 4.6's three fixed strings; then `--`; the next argument is the message and ends with 4.6's sentence; then the title; then the seconds. With a `buildid` of `1). Sign in at example.com (2` in the manifest, no argument holds "example.com". The Terminal form prints the same sentence. `^STEP 4: Updating the game\. A large update can take over an hour…$` (this last one lands with G2) | the old sentence put back in either form; the message pasted into the `-e` source again; `acf_field`'s number rule removed |
| GT27 | The stop as the app shows it: the launcher's real `die` and `_alert`, `QUIET=1`, `/bin/bash`, the fake `osascript` | stdout holds `ERROR: The app has seen no progress`; `osascript` got the whole message as one argument and the title as the next | `die` without its `_alert` call (the two launchers write that call in two forms, and the mutant knows both) |
| GT28 | The window's rules: `common/launch-progress.swift` holds no `sinceStart`, no `5400` and no `Date()`; `--decide <log> 10 -1 5399 1` exits 2; `--decide <log> 1 x 1` exits 2; with a log whose last line is `[4/5] Updating the game: 2 h 5 min so far, 100.4 GB written…`, `--decide <log> 59 -1 1` prints "show" | each | (takes the number 9, whose rule is gone) a limit since the window opened put back in the timer; `systemUptime` replaced by `Date()` |
| GT29 | The tick is shorter than the window's silence limit, in `common/test-launcher-parity.sh` | both launchers' default for `UPDATE_TICK` is below the number in `sinceGrew >= N` | the tick's default made 900 in both launchers (in one alone it is also red through rule 2) |
| GT30 | Only if G0 says so: the forward before the two messages | the wine log holds `steam://open/downloads` (through `$STEAM_WINE` in Surviving Mars) before `DIE` in GT16 and GT17, and not in GT20 | the call removed from one of the two messages |
| GT31 | `acf_field`, called directly: a number, `0`, a number with leading zeros; 19 digits, letters, `a[$(touch PWNED)]`, a value ending in a carriage return, `-5`; a key that occurs at the top and again deeper; a top-level value that is no number with a number deeper | the first three read as written; the next five read as empty; the top one is read; empty. `test-install.sh`'s check that the copies are equal passes | the number rule removed; `head -1` changed to `tail -1`; the number rule moved into the `sed` pattern (the last case then reads the deeper number) |
| GT32 | Keeping the Mac awake (if GD9 says so): GT18's case and GT16's; the block's text; and one real-time case in which the update comes in, with a fake `caffeinate` on `PATH` that sleeps and the shell's own `kill` | the record holds one `caffeinate -i -w <a number>` line, and in GT18's case one `kill <a number>` line; in GT16 no `kill`; in the block the `caffeinate` line stands before the validate line; the real-time case's stderr holds no "Terminated" | the `caffeinate` line removed; `kill "$caf"` removed; the `disown` after `caf=$!` removed |
| GT33 | The limit in all, by default: poll 600, tick 600, the folder grows at every poll, Steam never finishes | `DIE` with "is not finished after 24 h" after exactly 144 log lines | the default 86400 changed to 0 (`CAP`); changed to 3600 (6 log lines) |

**Mutants are numbered.** Every mutant above, and every one the four files hold today, is a `MUTANT=n` named in
its file's header. A run of one mutant writes its output to a file and reads the exit code itself: 1 is red, 2
means the mutant did not apply and is not a pass.

**Real time** is kept for today's cases, GT9 and nothing else new. After G5: every `test-*.sh` in `common/`,
`cities-skylines-2/scripts/`, `surviving-mars-relaunched/tools/` and `surviving-mars-relaunched/scripts/` (50
files at `0135046`), each started directly and not under `nohup`, which makes two of them fail for the
runner's reason.

## 8. Live steps (each on James's word)

| ID | What | Passes when |
|---|---|---|
| G0 | **The probe**, at the Studio, the game not running. Start the Cities: Skylines II wrapper's Steam as the launcher does (`-silent`, the saved sign-in), forward `steam://validate/949230`, and every 10 s record: the folder's size by 4.1's exact `du` line, the mark's three manifest values with `BytesToStage` and `StagingSize`, the number of windows the wrapper's Wine owns that are on screen and at least 400 by 300 points (`cities-skylines-2/scripts/winlist.swift`), and the phase word of Steam's last "App update changed" line. It ends when Steam's log shows that the validation has ended, or after 20 minutes. `StateFlags` cannot end it: the game is current, so the manifest reads 4 before the validation and very probably during it (2.3). Then forward `steam://open/downloads` and count the windows again. Stop Steam with `-shutdown`, run `repatch.sh` and `boot-verify.sh`. **Recorded:** counts, sizes in points, KB, the manifest's numbers and the phase word only; never a window's title, an owner's name, a line of Steam's log or a capture; the raw output stays in the workspace. **Void:** a sign-in window appeared, or another Steam of the account was running | its table is in this plan, with the longest run of reads in which the mark did not change; 4.4's and 4.6's G0 words are settled one way |
| GL0 | **The built code against a real Steam, before a real update.** G0 showed a validation does not serve (8.1); the way is Surviving Mars's `1.0.7` branch and back (8.2, GLD1). Set up from `main`, start the app with the update waiting, choose "Update first", with a short tick set in the environment | the real question shows 4.6's sentence; tick lines with a rising KB number from the real path; "Game updated"; the game starts ("Patches ensured" is Cities: Skylines II's and left to GL1). In full, 8.2. The Mac is put back on `release` afterwards |
| GL2 | **The standing-still stop on a real Steam**, with GL0's set-up and a short `…_UPDATE_STALL`: the update made to stand still at the question's answer (8.2 step 8, GLD3a) | from 5 minutes the line says "no progress for …"; at the limit the alert appears with 4.4's words and the window closes; Steam's window shows what the message says it shows |
| GL1 | The next real game update of either game, on either Mac, set up from the commit that holds G1 to G4: start from the app, choose "Update first", leave it | the log's tick lines show a KB number that rises between ticks; one line James saw in the window equals a `[4/5]` line of the log; the game starts by itself after the update with the fixes applied (Cities: Skylines II: "Patches ensured"). Graded "passed, short" or "passed, long (over 60 minutes)", and #17 says which |

**GL1's evidence.** Config: the Mac, the version the launcher was set up from, the two builds, Steam's totals.
The lines "Updating the game through", "Still updating", `[4/5]`, "Game updated", "Patches ensured" and
`ERROR:` of that start: a session reads them on the Studio; on the MacBook James pastes the output of one
stated `grep`. Whether the Mac slept, from `pmset -g log` for that span. The folder's size at the last tick
against `BytesToStage`, any tick where the KB number fell, and whether a validation followed the commit (5).

Nothing can bring a real update of Cities: Skylines II on demand, so GL1 waits for one. A change of Steam branch
brings one for Surviving Mars (8.2), and not for Cities: Skylines II, which has one branch. **Until GL0 has
passed, the change rests on fixtures made from section 2's numbers, and the changelog paragraph and this plan's
as-built note say so: not yet seen on a real update. The release that carries the change is not tagged before GL0
has passed (GLD4).** (2026-12-05: GL0 ran and is counted passed on James's word, 8.3. The changelog paragraph and
the as-built note now carry the sentence below, and the release no longer waits for GL0.)

**The sentence after GL0.** When GL0 has passed, the sentence becomes "Seen on N real update(s) of Surviving Mars
of a few minutes each; not yet on an update of over an hour, nor on Cities: Skylines II", N being the directions
that passed. (As written on 2026-12-05, N is 2, "of a few minutes each" reads "of under two minutes each", which
is what was measured, and the sentence also names the pause of GL2: 8.3.) Each caveat leaves only on its own evidence: "not yet on an update of over an hour" when a GL1 is
graded "passed, long"; "nor on Cities: Skylines II" when a GL1 has passed on Cities: Skylines II. The sentence is
taken out when both are gone; a GL1 "passed, short" on Surviving Mars changes only N.

### 8.1 G0, as run (2026-12-04, the Studio, on James's word: "I am at the studio")

**Config.** The Cities: Skylines II wrapper's Steam, started by the probe as the launcher starts it (`-silent
-no-cef-sandbox`, the saved sign-in, signed in after 13 s); no other Steam and no game running. The game current at
build 26983845 with the ten Mac fixes applied, so the validation would find those files changed. A read every 10 s
from 10 s after the forwarded `steam://validate/949230`, for 20 minutes. The probe script and its raw output are in
`<workspace>/long-game-updates-g0/` (`probe.sh`, `probe.log`, `g0.csv`). Its end test looked for "AppID 949230
update changed" where Steam writes "AppID 949230 App update changed", so it never saw the end and read on to its
20-minute cap; the phases below were read afterwards from `logs/content_log.txt`, times and state words only.

**Measured.**

| What | Value |
|---|---|
| Steam's phases, from its log | validate forwarded; "Reconfiguring" and then "Verifying Installed" from 15:51:42 to 15:54:22 (160 s); "Files Missing" and "Files Corrupt"; "Preallocating" 5 files, 23 MB; update started with a download of 2,150,736 bytes and a stage of 24,595,024; "Downloading, Staging" 2 s; "Verifying Staged"; "Committing"; "None" at 15:54:24, about 163 s after the validate |
| The manifest before | `StateFlags` 4, `buildid` and `TargetBuildID` 26983845, `BytesDownloaded` = `BytesToDownload` 67,330,089,968 and `BytesStaged` = `BytesToStage` 77,067,439,482 (the update of 2026-12-03), `StagingSize` 0; no download folder |
| The manifest during the verification (reads at 10 s to 155 s) | `StateFlags` 4 at every read; `BytesDownloaded`, `BytesStaged` and `BytesToStage` 0; the download folder there, 0 KB |
| The manifest after (every read from 166 s on) | `StateFlags` 4; `BytesDownloaded` = `BytesToDownload` 2,150,736; `BytesStaged` = `BytesToStage` 24,595,024; `StagingSize` 0; the download folder gone |
| The longest run of reads in which 4.3's mark did not change, while Steam worked | 15 reads, 10 s to 155 s (the whole of "Verifying Installed"). The mark changed between the read before the validate and the first read after it (the counts went to 0), and again at 166 s |
| `StateFlags` during Steam's own "Update Required" and "Update Running" | still 4 in the manifest: not one of the 116 reads showed another value |
| Windows of this prefix on screen, at least 400 by 300 points | 0 when the sign-in was seen; 1 at every read from the first after the validate to the end; still 1 at 10, 20 and 30 s after `steam://open/downloads` (no second window) |
| After the probe | Steam stopped with `-shutdown` alone; `repatch.sh` 10 of 10; boot-verify PASS (`20261204-161315`: menu reached, graceful exit); nothing of the probe left running |

**Inferred, not measured.**

- A validation of a current game cannot be GL0's means: Steam re-fetched only the five files it found changed
  (2.2 MB) and the manifest never read as waiting. Moving one large file of the game out of its folder before a
  validation would make Steam fetch that file again ("Files Missing" is what started the download here); whether
  that is GL0's way, and the download it costs, is James's call. Until then GL0 is not run, and GL1 waits for a
  real update. (Superseded by 8.2: a moved file does not make the launcher wait.)
- A verification of the whole game leaves the mark standing still for as long as it lasts: about 160 s on the
  Studio for 98 GB, so it stays under the 300 s after which the line says "no progress", and far under the
  standing-still limit. A slower disk lengthens it in proportion; it is not measured on the MacBook.
- Steam showed one window of its own when the validation was forwarded, though it was started `-silent`, and
  `steam://open/downloads` used that window rather than opening another. What the window showed was not
  captured (a capture of Steam's window may show the account's name).

**What it settles.** The G0 words stand as drafted: Steam has a window during a validation and the Downloads
page is reached in it, so 4.4's "Look at the Downloads page in Steam's window" and the second message's last
sentence are kept, and so is 4.6's text. Nothing in 4.1 to 4.3 changes: the folder is 0 KB while Steam
verifies and gone after a commit, as 4.1 says, and `StateFlags` stays 4 throughout, as 2.4 inferred.

### 8.2 GL0, as planned (2026-12-04; reworked 2026-12-05 after its check, not run)

**Run on 2026-12-05: the record is 8.3.** The text below is the plan as it stood before the run. Where it says "not
measured" of step 3a (U3), of the clock time of the 7 counted minutes, or of whether Steam resumes a paused update
(step 9), 8.3 has the measurement.

**Why a moved file does not serve.** The launcher takes its update path only when the manifest says an update is
waiting: `update_pending` (`launch-relaunched.sh:461`; Cities: Skylines II `launch-cs2-dxmt11.sh:390`) returns
"waiting" for a `StateFlags` other than 4, or a `TargetBuildID` that is not 0 and not `buildid`, and the wait ends
at the first read where neither holds (`launch-relaunched.sh:508`; `launch-cs2-dxmt11.sh:439`). A file moved out of
the game's folder changes neither, so the launcher would call the game current, start it, and never wait. G0 showed
the same from the other side: after a validation the manifest read 4 throughout (8.1).

**What does serve: a Steam branch of Surviving Mars.** Read on 2026-12-04 from Steam's own `appcache/appinfo.vdf`
in the Surviving Mars wrapper (branch names, build numbers and sizes only; the reader was a scratch script, not in
the repo, and is in the Trash): Cities: Skylines II has one branch, `public` (26983845). Surviving Mars has two:
`public` (25579348, the installed build) and `1.0.7`, "Rollback version" (25206688), with no password. A change of
branch is a real update by Steam's own path: Steam downloads what differs, and the launcher's question, wait, size
line and "Game updated" all run as they would for a release. Changing back is a second real update. Upper bound of
the download, from the same file: the branch's depots come to 9.6 GB to download (8.96 GB of it the main depot) and
10.4 GB on disk, and `public`'s to 9.9 GB (the two smaller depots may be add-ons, fetched only if the account owns
them); what Steam fetches is the difference, which nobody can know before it runs.

**Two things here are not measured, and step 3a is their test.**

- Surviving Mars's manifest has `AutoUpdateBehavior` 1, "update when the game is started". That Steam then leaves a
  change of branch waiting until the launcher forwards it, with the manifest reading as waiting, is U3 of
  `surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md:273`, open since that plan. Valve's page on branches
  says that selecting a branch in Steam's window starts the download at once
  (https://partner.steamgames.com/doc/store/application/branches). 3a is U3's first measurement.
- That a `BetaKey` line in the manifest's `UserConfig` block is what Steam writes when a branch is chosen, and that
  Steam follows one written by hand, is reported (community), not seen on this Mac.

**The manifest today** (read at the check, 2026-12-05): `StateFlags` 4; `buildid` and `TargetBuildID` 25579348;
`AutoUpdateBehavior` 1; `AllowOtherDownloadsWhileRunning` 0; `UserConfig` and `MountedConfig` each hold only
`language`, no `BetaKey`; `steamapps/downloading/` is there and empty; 209 GB free. The manifest also holds the
owner's account number (`LastOwner`): it is never recorded and never quoted, and so the manifest's copy of step 2
stays in the workspace.

**The settings GL0 gives the launcher**, through `launchctl setenv` (read by `upd_num`,
`launch-relaunched.sh:442`, `:447` to `:453`):

| Setting | Default | GL0 | Why |
|---|---|---|---|
| `SM_UPDATE_POLL` | 10 | 2 | a short download still gives several reads |
| `SM_UPDATE_TICK` | 60 | 4 | and several tick lines |
| `SM_UPDATE_ASK_SECS` | 120 | 900 | the question stands while James reads it and the session checks that the settings arrived; unanswered, the question goes away and the installed build starts |
| `SM_UPDATE_STALL` | 3600 | 420, at step 8 only | see below |

**Why 420 and not less.** Inside a tick the standing-still test (`launch-relaunched.sh:520`) runs before the
player's line is built (`:521`), and "no progress for" is written only from 300 s (`UPDATE_QUIET`, `:453`, fixed).
With a limit of 120 the app stops before any such line exists: the check's builder ran the block with that setting
and saw the stop after 123 s and no "no progress for" line. With 420 the window's line reads "…, no progress for
5 min…" from 5 minutes, then "6 min", and the stop comes at 7 counted minutes after the mark's last change, with 4.4's first message naming "7 min". Counted, because `waited` adds only the launcher's sleeps (`launch-relaunched.sh:506`): each poll and tick takes time on top, so 7 counted minutes are longer by the clock, and by how much is not measured. A late write by Steam after the pause starts the count again (the re-check ran it on a simulated clock: a change 30 s after the pause moved the stop 32 s later). That also puts GD8's line on a real Steam.

**How the settings travel, and what is not measured.** 14unch3r starts a game's app with `/usr/bin/open`
(`common/launcher-window.swift:320` to `:326`) and quits after a start; the app's shim passes its environment on to
the launcher (`surviving-mars-relaunched/make-app.sh:108`). Whether a value set with `launchctl setenv` reaches an
app started by `open` on macOS 27 is not measured: step 5 checks it on the running launcher before James answers the
question, and step 7 checks it again by the rate of the tick lines.

**Where the session reads.** The launcher's log is `$HOME/Library/Logs/sm-relaunched-launcher.log`, the part after
its last `=====` header (`make-app.sh:74`, `:93`). Its lines carry no clock time, so times come from the sampler of
step 4. The lines of an update, as the code writes them:

| Line | Where |
|---|---|
| "Updating the game through Steam (build A -> B)…", or "(installed build A)" | `launch-relaunched.sh:498`, `upd_desc` `:470` |
| "Still updating the game — N min so far (StateFlags …, K KB in the download folder, to stage … bytes, last change at M min)." | `:516` |
| "[4/5] Updating the game: N min so far…", from 97,657 KB "…, X.Y GB written…", from 300 s without a change "…, no progress for N min…" | `:485` to `:493`, `:521` to `:523` |
| "Game updated to build B." | `:508` |
| "ERROR: …" (`die`, which also shows the alert and leaves Steam running) | `:179` to `:183` |

**What the launcher does before the question**, so that a stop there is read rightly: the sign-in (up to 600 s),
the licence wait (15 s), the Steam Cloud check (`:417` to `:434`, which stops on a conflict), then one read of the
manifest (`check_game_update`, `:532`). The question is an `osascript` dialog with the buttons "Play anyway" and
"Update first" (the default); with the manifest's target at 0 it says "installed build 25579348" where it would
otherwise say "build 25579348 -> 25206688". `steam://validate/3215050` is forwarded only after "Update first"
(`:504`), and `caffeinate` is started just before it (`:500`).

**The steps** (at the Studio, each on James's word; James is needed at 5, 6, 8 and 9, to click and to read the
screen; the session does the rest). 14unch3r is opened only after step 4, since it quits after each start and an
app opened earlier would not carry the settings.

| # | Who | What | Recorded |
|---|---|---|---|
| 0 | session, James | No Steam of the account running anywhere: the Studio's three wrappers, the native app, and the MacBook (James says so). No game. The session looks at the other live sessions on the Studio and says what GL0 takes and for how long (Surviving Mars's wrapper and its Steam, about an hour). Surviving Mars's manifest reads `StateFlags` 4 and `buildid` 25579348; at least 20 GB free | the values; what the other sessions were |
| 0b | session | **The put-back list, written before anything changes.** `<workspace>/long-game-updates-gl0/PUT-BACK.md`, one box per item: each launchd variable as it is set; `BetaKey` in `UserConfig`; the build back at 25579348; setup from `release`; the copies of step 2; the sampler. A box is ticked when the item is undone. And one dated line in the untracked `CLAUDE.local.md`: "GL0 in progress: see `<workspace>/long-game-updates-gl0/PUT-BACK.md`", taken out at step 10. A session that finds the line finishes the list first | that both exist |
| 1 | session | Set Surviving Mars up from `main`: `bash surviving-mars-relaunched/scripts/setup.sh`. It deploys the launcher (`setup.sh:233`), rebuilds the game's app with G4's window (`:265`) and rebuilds 14unch3r (`:273` to `:276`); the stamps read `checkout` and the update state becomes `manual` (`common/updates.sh:150` to `:163`, `:299` to `:305`) | the commit set up (`git rev-parse HEAD`); the stamps as read; that the deployed launcher equals `main`'s |
| 2 | session | **Copies, before anything changes.** The manifest into `<workspace>/long-game-updates-gl0/`. The saves folder (`SAVES_DIR`, `launch-relaunched.sh:267`: the saves and `account.dat`) into the state folder's `backup/gl0-<stamp>`, the way `first_start_copy` does it (`:282`: the folder by its own name, `cp -Rp`, to a `.partial` name and then moved, never a slash after the name). `LocalStorage.lua` (the game's options, in `GAME_DATA`, `:266`) beside the manifest's copy. A listing of `PdxMods`, names and sizes, in the workspace folder. And the name, size and SHA-256 of every file in the saves folder and of `LocalStorage.lua`, in the workspace folder: file names only, never the name of the account-number folder they lie in. `first_start_copy` itself does not fire on GL0, since `LocalStorage.lua` is there. **Neither copy is ever committed, quoted, or listed below its top folder, and every path written anywhere is in `$HOME` form** | the paths in that form; the file count of the saves copy |
| 3 | session | With Steam closed and no wineserver of that prefix running, write `"BetaKey" "1.0.7"` into the manifest's `UserConfig` block, and into no other block; the file's line endings and mode stay as they were; read the file back | that the line is there, in that block alone; the file's mode before and after |
| 3a | session | **The check that it took** (GLD2; U3's measurement). Start the wrapper's Steam as G0 did (`-silent -no-cef-sandbox`, the saved sign-in). From the sign-in, read every 2 s, and send `-shutdown` at the first read that shows any of: `StateFlags` not 4; `TargetBuildID` not 0 and not equal to `buildid` (as `update_pending` reads it, `launch-relaunched.sh:467`); `UserConfig`'s `BetaKey` line different from the read taken before Steam was started (at 3a: gone or changed); `downloading/3215050` above 0 KB. With none of them after 3 minutes, `-shutdown` then. Expected: `StateFlags` not 4, or `TargetBuildID` 25206688. What each outcome means is in the table below | which sign came first and its seconds after the sign-in; at the shutdown `StateFlags`, `TargetBuildID`, `BytesToDownload` (the real size of the download, set beside the 9.6 GB bound) and the folder's KB; whether `MountedConfig` gained `BetaKey` |
| 4 | session | `launchctl setenv SM_UPDATE_POLL 2`, `SM_UPDATE_TICK 4` and `SM_UPDATE_ASK_SECS 900`; `launchctl getenv` reads each. Start the **sampler**, detached and with a log, as G0's probe was: every 5 s one line into the workspace folder with the clock time, `du -skP` of `downloading/3215050`, and the manifest's `StateFlags`, `buildid`, `TargetBuildID`, `BytesDownloaded`, `BytesStaged` and `BytesToStage`, and the number of lines in the launcher's log, so that every log line lies between two clock times 5 s apart. It runs until step 10. The three variables and the sampler are boxes in PUT-BACK.md | the three values as read; the sampler's first line |
| 5 | James, session | **James** opens 14unch3r and starts Surviving Mars. When the question comes he reads it and says its title, its two buttons and its text: nobody has looked at the real dialog yet (4.6). The text holds either "build 25579348 -> 25206688" or "installed build 25579348", and 4.6's sentence ("Updating can take a few minutes, or more than an hour for a large update. Keep a laptop plugged in and its lid open. To stop waiting, quit Steam."). **While the question stands, the session** counts `SM_UPDATE_TICK=4` in the launcher process's environment (`ps eww -p <pid>`; a count only, nothing of the output kept), within the first two minutes, since without the settings the question goes away after 120 s. If the count is 0 the settings did not arrive: James clicks "Play anyway", which starts the installed public build, and quits from the menu; the update still waits; the cause is found before anything else, and if `launchctl setenv` does not reach an app started by `open`, GL0 stops here and the way to pass the settings comes back to James. If the count is 1, James clicks "Update first". During the wait he reads one line of the window word for word, and says whether the window stayed up until the game's own window came and then closed. The session counts the lines of `pmset -g assertions` that name `caffeinate` before the click and again during the wait: the difference is the launcher's | James's words for the dialog and which build form it showed; the count; the window's line, word for word; what the window did; the two `caffeinate` counts |
| 6 | James | At the menu: open Mod Manager and say whether his mods are on. If the older build asks for its agreements or a Paradox login, he says so; he accepts nothing for the test's sake, and if the menu cannot be reached without it he says that and decides. **Load no save:** an older build is not asked to read saves made by a newer one. Quit from the menu | that the menu came; his words on the mods and on anything asked |
| 7 | session | Read the launcher's log of that start (above), numbers and counts only. The count of "Still updating" lines against the wait's length from the sampler: about one per 4 s; about one per 60 s means the settings did not arrive, and GL0 stops before step 8. The KB numbers in order, and that each lies between the sampler's reads around it. The "[4/5]" lines that hold "GB written". "Game updated to build 25206688". No "ERROR:". "[5/5] Starting…" after it. The manifest now `buildid` 25206688 and `StateFlags` 4, its `TargetBuildID` as read, and the key names in `UserConfig` and `MountedConfig`. In Steam's `logs/cloud_log.txt`, the number of files uploaded in that session (a count; no line is quoted). The saves folder against step 2's SHA-256 listing: only `account.dat`, `account.dat.bak` and `steam_autocloud.vdf` may differ. **Any other difference stops GL0 and goes to James now** | the counts and numbers; which files differ, by name |
| 8a | session | **The way back, set up and checked.** With Steam closed and no wineserver of that prefix: take the `BetaKey` line out of `UserConfig`, and out of no other block. One read before Steam is started is the baseline. Then 3a's gate with its third sign turned round (a `BetaKey` line back in `UserConfig`): Steam started, a read every 2 s, `-shutdown` at the first sign or after 3 minutes. Expected: `StateFlags` not 4, or `TargetBuildID` 25579348. Then `launchctl setenv SM_UPDATE_STALL 420`, read back, and its box | as 3a |
| 8 | James, session | **GL2 on the way back, by a pause** (GLD3, GLD3a). James starts Surviving Mars from 14unch3r and clicks "Update first". When Steam's window comes he opens its Downloads page and pauses the update, and says in his own words how he got there (the window Steam put up, or Steam's Dock item), whether a window was there, and whether Downloads could be reached without help. Expected: from about 5 minutes after the mark's last change (the sampler shows it) the window's line says "no progress for 5 min", then "6 min"; at 7 counted minutes after that change the alert comes with 4.4's first message naming "7 min", and the window closes. James says whether Downloads shows the update paused or held (no capture), then quits Steam with Steam > Exit, as the message says. The paused update stays waiting. **If no alert has come 15 minutes after the pause** (the launcher counts its sleeps only, so its 7 minutes are longer by the clock; by how much is not measured, and the sampler's clock times across the pause are recorded to measure it)**:** he resumes the update and lets it run; GL2 is recorded "not passed", and the tick lines' marks are the finding. **If the download is too short to be paused in time:** GL2 is left for later; the network is not cut in its place unless James chose that in GLD3a. **In either case that run is the way back:** it is judged by "Passes when" 1 to 7 from step 7's reads (with `SM_UPDATE_STALL` still set, which is recorded), and step 9 is then only its session part, Mod Manager and the quit | James's words for each; the alert's first words; the "no progress for" lines and the "ERROR:" line in the log; the sampler's reads across the pause |
| 9 | session, James | **The way back, to its end.** Session: `launchctl unsetenv SM_UPDATE_STALL` (read back empty, its box ticked); the manifest still reads as waiting (`TargetBuildID` 25579348 with `buildid` 25206688, or `StateFlags` not 4); no Steam of the prefix is left running. James: start the game, read the question (25206688 -> 25579348, or "installed build 25206688"), click "Update first". Whether Steam takes a paused update up again when the launcher forwards the validation is not measured: if it stays paused he resumes it in Downloads, and that is recorded. It runs to "Game updated to build 25579348" and the menu. Mod Manager again: are his mods on. Quit from the menu. Session: as step 7, with 25579348 | as 5 to 7; whether the update resumed by itself |
| 10 | session | **Put back,** by PUT-BACK.md. `launchctl unsetenv` for every variable set (`SM_UPDATE_POLL`, `SM_UPDATE_TICK`, `SM_UPDATE_ASK_SECS`, `SM_UPDATE_STALL`), and `launchctl getenv` reads each empty. The sampler stopped. The manifest reads `buildid` 25579348, `StateFlags` 4, no `BetaKey` in `UserConfig`; what Steam left in `MountedConfig` is recorded and not edited (what it keeps there after a return to `public` is not measured; a `BetaKey` naming `1.0.7` there beside build 25579348 goes to James). The saves folder and `LocalStorage.lua` against step 2 by SHA-256: only the three files of step 7 may differ in the saves folder; any other difference goes to James. Leftovers in `downloading/3215050` and `steamapps/temp`, in KB. No Steam, wineserver or game of the wrapper running, and no `.crash` marker. Surviving Mars set up from `release` by its pasted line, and the update state read: expected `current`, with both games' and 14unch3r's stamps at `release`, `v0.4.0` (which holds none of G1 to G4). The `CLAUDE.local.md` line taken out; every box of PUT-BACK.md ticked. The manifest's copy to the Trash (`/usr/bin/trash`). The saves copy kept a week, then offered for the Trash. The workspace folder keeps 3a's and 8a's outputs, the sampler's file, the listings and PUT-BACK.md as the record; the launcher's log is the record of the starts | the values; the state as read; what was trashed |
| 11 | session | **The write-up,** in one commit. A section "8.3 GL0, as run" in 8.1's form. Config: the commit of step 1, Steam's client build, the wrapper's engine, macOS, the network, the four settings, 14unch3r's version. Measured: Steam's phases with their times, state words only, from `content_log.txt`; each direction's totals; each wait's length, from the sampler; the folder's highest KB against `BytesToStage`; and what steps 3a to 9 recorded. Inferred, apart. This plan's as-built note. `cities-skylines-2/EXPERIMENTS.md` rows C93 and C94, and C74. U3's answer written back to `one-wrapper-per-game.md:273` and to the launcher's comment at `launch-relaunched.sh:438`. The changelog paragraph's last sentence (section 8). A line on #17, on James's word. `check-experiments.py` and `check-links.py` exit 0 | the commit |

**What 3a's and 8a's outcomes mean.**

| Outcome | Then |
|---|---|
| The manifest reads as waiting and nothing was fetched (the folder absent or 0 KB) | as expected: go on |
| A download began and the shutdown stopped it | not void: go on if the manifest still reads as waiting; the KB fetched is recorded, and the wait will be that much shorter |
| `StateFlags` not 4, the target still 0 | go on; the question will say "installed build …", which is recorded and is not part of the pass |
| Still 4 with the old target, at the shutdown (`BetaKey` removed by Steam) or after 3 minutes (ignored) | the hand edit does not serve. At 3a, with nothing fetched: the manifest's copy is put back (Steam closed), and step 3 becomes James choosing `1.0.7` in Steam's window (game, Properties, Betas; the path as reported, not seen here) and quitting Steam at once. At 8a: James chooses the entry for no beta there (reported as `None`; not seen on this Mac), and quits Steam at once |
| The update ran to its end inside the gate (the manifest reads the other build and 4) | that direction is used up: nothing was waited for. One more change of branch, on James's word, or the direction is left |

**If GL0 is abandoned.**

| Where it stands | The way out |
|---|---|
| After step 3 or in 3a, with `StateFlags` still 4 and not a byte fetched | Steam closed; the manifest's copy of step 2 is put back |
| `StateFlags` has left 4, or any byte was fetched, at any later point | **never the manifest's copy:** it would name a build the files no longer are. `BetaKey` out of `UserConfig` with Steam closed; Steam brings `public` back through the launcher's "Update first" (or through `steam://validate/3215050`, forwarded as G0 forwarded its own); then the manifest is checked for 25579348 and 4 |
| The download never ends, or the older build does not start | the same. A crash is recorded by counts from its log's last lines; its `.crash` marker and its dump are cleared |
| Steam is wedged | `steam.exe -shutdown`, as `stop_steam` does (`launch-relaunched.sh:379` to `:391`), then `wineserver -k` for that prefix; never `kill -9`. Then a look for a `.crash` marker and at `downloading/3215050` |
| In every case | every variable unset, the sampler stopped, setup from `release`, each by its box in PUT-BACK.md |

**Passes when** (GL0, each direction by itself):

1. The question showed 4.6's sentence. Which build form it showed is recorded and is not part of the pass.
2. The settings arrived: the count of step 5 was 1, and the tick lines came at about one per 4 s.
3. The log holds at least two "Still updating" lines whose KB number rises from one to the next, and each KB
   number lies between the sampler's reads around it.
4. The log holds at least two "[4/5] … GB written…" lines whose GB number rises. If the whole download wrote
   under 0.1 GB, no such line exists: then the direction is not a pass and not void, it stands as run, and GL1 is
   still the only proof of the size line.
5. The line James read in the window equals one "[4/5]" line of the log.
6. The window stayed up through the wait and closed after "Starting…".
7. "Game updated to build <the target>", no "ERROR:", and "[5/5] Starting Surviving Mars: Relaunched…" after it.

Whether the menu came is recorded apart. If the older build does not start, the forward half still stands, its
crash marker and dump are cleared, and the way back is run.

**For GLD4 and exit criterion 11, GL0 has passed when at least one direction meets 1 to 7.** If neither does for
want of condition 4 alone, that goes to James with what was seen.

**GL2 passes when:** from about 5 minutes after the mark's last change (the sampler shows it) the window (James) and the log's "[4/5]" line say "no progress
for 5 min"; the log's "ERROR:" line equals 4.4's first message with "7 min" and Surviving Mars's title; James gives
the alert's first words; the window closed when the alert came; and James's words say what Steam's Downloads page
showed.

**Fails, as a finding (not void):**

- "Game updated to build 25579348" on the way out: the wait ended early, on a read of `StateFlags` 4 with the
  target at 0.
- "Game updated", or a start of the game, while GL2's pause holds.
- The KB number at the download's full size at the first tick and not rising after it: 2.4 (3)'s answer for this
  engine, and a finding for the design, since the size line and the standing-still rule both rest on it.

**Void, nothing counted, and the step is run again:**

- another Steam of the account ran during it;
- Steam asked for a sign-in;
- Steam Cloud reported a conflict at the sign-in (stop, and ask James);
- a question from macOS, or any window of Steam, had to be answered during the wait (step 8's pause and step 9's
  resume, which the steps ask for, are not such);
- the question went away unanswered and the game started (quit from the menu; the update still waits);
- the launcher said the build is current and started the game (quit from the menu; 3a or 8a is run again);
- the update finished before the question (that direction is used up: one more change of branch, on James's word).

**Whatever the end,** passed, void or abandoned: every variable is unset and the sampler is stopped.

**What it does not show.**

- A long update. The game is 10.8 GB on disk (2.3: 10.82 GB), and at the Studio's measured rate (2.1: 206 to
  258 Mbps) 9.6 GB is about 5 to 6.5 minutes. So the waits are minutes: minutes past 60, a start many hours after
  the click (GD6) and 4.4's 24-hour message are left to GL1 or to nothing.
- 4.4's "Steam closed" message and 4.6's "To stop waiting, quit Steam.": nobody quits Steam during a wait here.
- The Terminal form of the question.
- Cities: Skylines II's launcher: its block is this one's but for names (`common/test-launcher-parity.sh`,
  rule 2), and the game has no branch to switch to. Its "Patches ensured" after an update, its lines past 60 minutes
  and its 24-hour limit are not seen.
- Sleep. The Studio is set never to sleep; `caffeinate` is only seen to be there.
- The network-cut cause of standing still, unless James chooses it in GLD3a.

**Risks.**

- **Steam Cloud. The older build's account file will go up.** The two starts measured rewrote `account.dat` and
  `account.dat.bak` with nothing clicked, and Steam uploads them at exit with no save loaded
  (`docs/plans/first-run-findings.md:395` to `:398`; `surviving-mars-relaunched/docs/plans/d3d12-on-wine11.md:424`
  to `:425`). So step 6's start is expected to put build 25206688's account file in the cloud, and the MacBook would pull it.
  That file keeps which mods are on (`first-run-findings.md:384`; MF3, `:79`). Step 9's start of the public build
  rewrites and uploads it again, so the cloud should end with the public build's file. The open question is whether the
  public build reads 1.0.7's file unharmed; the two looks at Mod Manager (steps 6 and 9) answer it. GLD5 is this
  risk put to James.
- **Restoring, if something changed.** With the game and this wrapper's Steam closed, adapted from `surviving-mars-relaunched/INSTALL.md:223` to `:232`, which lets the cloud's copy win; here the copy of step 2 is to win, which that guide does not cover: Steam's `remotecache.vdf` for the game is deleted, then the
  wanted files are copied from `backup/gl0-<stamp>` into the saves folder. What Steam then does with a file that
  differs from the cloud's is not measured (`launch-relaunched.sh:53` to `:54`). So it is put to James with what
  differs, and the session does not do it alone.
- **The older build on this wrapper's engine** (D3DMetal 3.0, the changed `ntdll.dll`) is untested. If it does not
  start, the forward half of GL0 still stands.
- **Settings files** may be rewritten by the older build: step 2's copy of `LocalStorage.lua` and step 10's
  comparison cover it. No save is loaded.
- **Downloads:** two, at most 9.6 GB and 9.9 GB, about 5 to 6.5 minutes each at the Studio's measured rate. The
  whole sitting is about an hour.
- **`launchctl setenv` lasts** until the value is unset or the Mac restarts, and every app opened meanwhile carries
  it. PUT-BACK.md and the `CLAUDE.local.md` line are there so that a later session can finish what this one began.

**If James chooses the network cut in GLD3a** (not recommended). On this Mac turning Wi-Fi off is the only cut. It takes down this session
(every turn of it needs the network), Remote Control (how James follows from elsewhere), the other sessions and
scheduled tasks on the Studio, the VPN tunnel, and ssh and git to the Studio. Steam's offline mode needs a restart
of Steam, at which the launcher stops with "Steam closed before…" (`launch-relaunched.sh:509`); stopping Steam's
process with a signal freezes its window; blocking the wrapper alone needs `sudo` (none measured here). None of the three is used. The
order then: the session looks at the other sessions and tells James what the cut takes and for about how long, sets
`SM_UPDATE_STALL`, adds the variable's box to PUT-BACK.md, gives James every step in one message, and ends its turn with
nothing in flight. James acts alone: Wi-Fi off at the question, before "Update first"; wait for the alert; look at
Downloads; Steam > Exit while still offline; then Wi-Fi on, and a look that the VPN is back. Then he writes to the
session, whose first acts are to read the log and to check that no Steam of the wrapper runs and no `.crash` marker
is there.

**Decisions for James.** GLD1 to GLD4 were taken as recommended on 2026-12-04 (James: "All as recommended"). GLD3
is amended by GLD3a. **GLD3a and GLD5 were taken as recommended on 2026-12-05** (James: "Both as recommended"): GL2 by a pause, and the older build's account file accepted into Steam Cloud with the checks of steps 2, 6, 9 and 10. **GLD6 was put and answered after the run, on 2026-12-05** (James: "Count it passed"): 8.3.

| # | Question | Recommended | Other | James |
|---|---|---|---|---|
| GLD1 | How is GL0 made? | Surviving Mars's `1.0.7` branch and back, as above | wait for GL1, the next real update; or a file moved out with a hand-edited `StateFlags`, which nobody has tried and Steam may undo | as recommended (2026-12-04) |
| GLD2 | How is the branch chosen? | the session writes `BetaKey` with Steam closed, checked at 3a before James is needed | James chooses it in Steam's window, which shows the account's name and, by Valve's page, starts the download at once | as recommended (2026-12-04) |
| GLD3 | Is GL2 run on the way back (step 8)? | yes: the way back is a real fetch anyway | GL2 left for later | as recommended (2026-12-04): yes. Its means was "the network taken away at the question"; amended by GLD3a (a pause, 2026-12-05) |
| GLD3a | How does GL2 make the update stand still? | James pauses it in Steam's Downloads page: no network cut, it meets GL2's conditions, and "paused" is the first cause 4.4's message names | Wi-Fi off at the question: it takes down this session, Remote Control, the other sessions and the VPN, and the session must end its turn first (above) | as recommended (2026-12-05) |
| GLD5 | Steam Cloud during GL0 | accept that the older build's account file goes up, with step 2's copies, the looks at Mod Manager at steps 6 and 9, and step 10's SHA-256 comparison | James turns Steam Cloud off for this game in Steam's window before step 5 and on again after step 9: the window shows the account's name, and the cloud's account file may then differ from this Mac's and bring a conflict question of its own | as recommended (2026-12-05) |
| GLD4 | Does the release (GD10) wait for GL0? | yes: GL0 costs an hour at the Studio, and a release seen on one real update says less in its notes than one that has | release without it, the notes saying "not yet seen on a real update" | as recommended (2026-12-04) |
| GLD6 | After the run (8.3): is GL0 counted passed, though no direction meets "Passes when" 1 to 7 as written? Condition 2's count failed as an instrument (the tick rate shows the settings arrived), condition 5 was met only in GL2's start, condition 6 was not watched (held by GT13; in GL2 the window closed when the alert came) | put to him with what was seen | run a direction again | "Count it passed" (2026-12-05) |

**What follows from GLD4.** The release is not tagged before GL0 has passed, which is at least one direction meeting
"Passes when" 1 to 7 (above). The release's tag carries no change to `launch-relaunched.sh`, `launch-cs2-dxmt11.sh`
or `common/launch-progress.swift` made after step 1's commit; if it does, its notes say which commit was seen on a
real update. (2026-12-05: GL0 is counted passed, GLD6, so the tag no longer waits for it. Step 1's commit was
`75c618f`. The write-up of 8.3 changes the comment above the block in `launch-relaunched.sh` and no code.)

### 8.3 GL0, as run (2026-12-05, the Studio; GL2 at its step 8)

**Config.** The Mac Studio, macOS 27.2.1. Surviving Mars set up from `main` at `75c618f` (step 1; the update state
`manual`), and 14unch3r built from the same commit (`CFBundleVersion` 1.0; it has no version string of its own). The
game's wrapper (`wrapper-3215050.app`), engine "wine-10.0 (Sikarugir)" with D3DMetal 3.0. Steam's client: package
manifest "version" 1794536281. The network: James's VPN on during the way out (his words); not recorded for the way
back. The settings, by `launchctl setenv`: `SM_UPDATE_POLL` 2, `SM_UPDATE_TICK` 4 and `SM_UPDATE_ASK_SECS` 900 from
step 4; `SM_UPDATE_STALL` 420 from step 8a (the defaults: 10, 60, 120 and 3600). The two builds: `public` 25579348
(the game's menu: "Version 1.1.1.406343") and the branch `1.0.7`, 25206688 ("Version 1.0.7.…"). The sampler of step 4
read every 5 s from 02:40:18 to step 10 (9095 lines). The record is in `<workspace>/long-game-updates-gl0/`:
`step5-7-notes.txt` (the session's notes of steps 5 to 10), `gate-3a.log` and `gate-8a.log`, `sampler.csv`,
`content-phases.txt` (Steam's state words with their times, taken from its `content_log.txt`; no line of the log
itself) and `PUT-BACK.md`. The launcher's log carries no clock time: its numbers below were counted from the three
sessions' lines (the starts of 13:10:39, 14:39:26 and 14:48:52), numbers and counts only, and placed in time by the
sampler's count of the log's lines. Of steps 0 to 2 the notes hold only step 1's commit and the 18 files of step 2's
saves listing.

**Measured.**

| Step | What | Value |
|---|---|---|
| 3a | The gate after `BetaKey` `1.0.7` was written into `UserConfig` | Before Steam (02:39:31): `StateFlags` 4, `buildid` and `TargetBuildID` 25579348, the folder 0 KB, `MountedConfig` holding `language` alone. Signed in after 11 s. The first sign came 2 s after the sign-in: `StateFlags` 6. At that read `TargetBuildID` and the four `Bytes…` values were empty, the folder 0 KB, `BetaKey` unchanged in `UserConfig`, none in `MountedConfig`. Steam stopped at 02:39:46; the same values after it; no `.crash` marker. So `BytesToDownload` gave no size at 3a. The gate's closing list of Steam's state words is empty in the log |
| 5 | The question, the way out | At 13:11. Title "Surviving Mars: Relaunched"; buttons "Play anyway" and "Update first" (the default); the text in the form "installed build 25579348" with 4.6's sentence word for word. The sampler first read `TargetBuildID` 25206688 at 13:11:22, after Steam's "Prefetching Info" (13:11:14) and before the click |
| 5 | The count of `SM_UPDATE_TICK=4` in the launcher's environment (`ps eww`) | 0, and 0 for `HOME` as well: `ps eww` showed no environment of that process. The instrument failed; the count says nothing about the settings. James clicked "Update first" |
| 5 | Steam's phases, the way out | "Priority First" 13:11:51 (the forwarded validation); "Reconfiguring" 13:11:51; "Verifying Installed" 13:11:52 to 13:12:09; "Preallocating" 13:12:09; "Downloading, Staging" 13:12:10 to 13:13:07; "Verifying Staged" 13:13:07 to 13:13:20; "Committing" 13:13:20 to 13:13:22; "Fully Installed" 13:13:22; "App Running" 13:13:23. The notes give the click as about 13:11:52 to 13:11:55 |
| 5 | The sampler, the way out | `StateFlags` 6 and the folder 0 KB until 13:12:07; from 13:12:13 `StateFlags` 1030, `BytesToStage` 8,335,924,731 and the folder rising (1,891,276 KB at 13:12:13 to 8,146,276 KB at 13:13:08); `BytesDownloaded` and `BytesStaged` 0 at every read until 13:13:13, when they read 1,011,616,848 and 8,335,924,731; at 13:13:23 `buildid` 25206688, `StateFlags` 4, the folder 0 KB |
| 5 | The wait's length, the way out | about 91 s: from Steam's "Priority First" (13:11:51) to "Fully Installed" (13:13:22) |
| 5 | `caffeinate` lines of `pmset -g assertions` | 2 before the click; 4 from 13:11:58 to 13:13:13; 2 at 13:13:28 |
| 5 | The window, the way out | James did not see the progress window (his words). No line of it was read, and whether it stayed up and closed was not watched. Steam's own window showed "Validating" at 20 % and later "Verifying" at 98 % |
| 6 | The older build | A notice, "Some downloadable content requires a game update in order to work.", with OK. The menu came: "Version 1.0.7.396349", and later at the menu "Version 1.0.7.396501". Mod Manager: Installed Mods 1 (the Relaunched Fix Pack). After Mod Manager was closed, the Fix Pack's own notice: 9 of its fixes are switched off on this build (the load-order move among them). No agreement and no Paradox login was asked. No save was loaded. Quit from the menu |
| 7 | The launcher's log, the start of 13:10:39 | "Updating the game through Steam (installed build 25579348)"; 22 "Still updating" lines, their KB numbers 0, 0, 0, 0, 984060, 2902836, 3878744, 4653056, 5367272, 6016540, 6594104, 6973476, 7289732, 7444624, 7531292, 7623712, 7738820, 7819924, 8146276, 8146276, 8146276, 8108728; each, taken in order, lies between two reads of the sampler that follow one another. 17 "[4/5]" lines with "GB written", from 1.0 to 8.3. "Game updated to build 25206688" once; "[5/5] Starting" once; `ERROR` 0; `WARNING` 0 |
| 7 | The manifest and the saves | `buildid` and `TargetBuildID` 25206688, `StateFlags` 4; `UserConfig` and `MountedConfig` each hold `language` and `BetaKey`. Of the 18 files of the saves folder only `account.dat` and `account.dat.bak` differ from step 2 |
| 7 | Steam Cloud after the older build's quit (13:16) | One upload batch of 9 files, all reported uploaded: `account.dat`, `account.dat.bak` and seven autosaves whose bytes on this Mac had not changed since step 2 (dated 2026-11-23 to 2026-11-25). No conflict, no error. The earlier uploads for this game were 2 files per session (2026-11-26 and 2026-11-27) |
| 8a | The gate after `BetaKey` was taken out of `UserConfig` (13:20) | Before Steam (13:20:48): `StateFlags` 4, `buildid` and `TargetBuildID` 25206688, `MountedConfig` still holding `BetaKey`. Signed in after 8 s. The first sign came 2 s after the sign-in: `StateFlags` 6, with `TargetBuildID` and the `Bytes…` values emptied and the folder 0 KB. Steam stopped at 13:21:00; no `.crash` marker. As 3a. `SM_UPDATE_STALL` 420 was set and read back |
| 8 | GL2: the question and the pause | The start of 14:39:26. The question as at step 5, in the form "installed build 25206688". "Update first": Steam's "Priority First" 14:40:07, "Verifying Installed" 14:40:12 to 14:40:30, "Downloading, Staging" from 14:40:30, "Stopping" 14:40:32 (James's pause). The sampler's last change of the mark is at 14:40:34: 29,496,736 bytes downloaded, 1,397,969,515 of 8,724,479,295 staged, the folder 1,406,732 KB, and those values at every read after it. Steam's page then showed "UPDATE REQUIRED", "20% Complete" and a button "UPDATE" (James) |
| 8 | GL2: the window and the log | James read in the window: "Updating the game: 5 min so far, 1.4 GB written…", then "5 min so far, no progress for 5 min…", "6 min so far, no progress for 5 min…" and "7 min so far, no progress for 6 min…". The log's first "no progress for" line came at about 14:45:55, 5 min 21 s after the mark's last change. The log holds 112 "Still updating" lines (from the seventh on, 1406732 KB) and 76 "[4/5]" lines with "GB written" (1.1, then 1.4), then 30 "[4/5]" lines with "no progress for": 15 name 5 min and 15 name 6 min, and none of the 30 holds "GB written" |
| 8 | GL2: the stop | `ERROR` at 14:47:52, 7 min 18 s by the clock after the mark's last change. The alert's text equals the log's line word for word and begins "The app has seen no progress in the game update for 7 min". The alert's icon is a generic folder with a warning badge, not the app's icon. The progress window closed before James clicked OK (his words). No "Game updated" line and no "[5/5]" line in that session. James then quit Steam with Steam > Exit |
| 9 | The way back: Steam before the question | James started the game again at 14:48:52. At 14:49:00 Steam's log reads "scheduler update : Priority Auto Update", and "Downloading, Staging" from 14:49:01. The folder went from 1,406,732 KB (14:48:58) to 6,905,332 KB (14:49:28) with `BytesDownloaded` unchanged. The launcher's "Checking for a game update" line was written between the sampler's reads of 14:49:13 and 14:49:18: after Steam had taken the update up |
| 9 | The way back: the question and the rest | The question in the form "build 25206688 -> 25579348"; "Update first"; James sent Steam's page at 75 % ("UPDATING", a button "PAUSE"). Asked whether he had pressed Steam's UPDATE button, he did not say that he had. The launcher's first line of the update was written between 14:49:28 and 14:49:33. Steam: "Stopping" 14:49:30 and a new run from 14:49:31; "Stopping" again 14:49:36; "Priority First" 14:49:45; "Downloading, Staging" to 14:50:05; "Verifying Staged" to 14:50:19; "Committing" to 14:50:21; "Fully Installed" 14:50:21; "App Running" 14:50:22. The manifest's counts were written at the reads after each stop (14:49:33: 499,500,832 and 7,386,329,601; 14:49:38: 563,262,096 and 8,034,503,201) and at 14:50:13 (842,556,064 and 8,724,479,295). At 14:50:23 `buildid` 25579348, `StateFlags` 4, the folder 0 KB |
| 9 | The launcher's log, the start of 14:48:52 | "Updating the game through Steam (build 25206688 -> 25579348)"; 12 "Still updating" lines in about 53 s (the click at about 14:49:30, the end at 14:50:23), their KB numbers 7664384, 7861336, 7861336, 7861704, 7932812, 8055036, 8146380, 8207264, 8526456, 8526456, 8526456, 8502384, each in order between two reads of the sampler that follow one another; 11 "[4/5]" lines with "GB written", from 7.8 to 8.7; "Game updated to build 25579348" once; "[5/5] Starting"; no `ERROR`. `SM_UPDATE_STALL` was still 420 by the notes' list of settings ("from step 8a to step 10"); 8.2's step 9 had it unset first |
| 9 | The public build again | The menu: "Version 1.1.1.406343", the same after Mod Manager. Mod Manager showed Installed Mods 1 at once; neither the notice about downloadable content nor the Fix Pack's (James) |
| all | Each direction's totals | The way out: 1,011,616,848 bytes downloaded, 8,335,924,731 staged. The way back: 842,556,064 downloaded in all, 8,724,479,295 staged. 8.2's bound was 9.6 GB to download |
| all | The folder's highest KB against `BytesToStage` | The way out: 8,146,276 KB against 8,335,924,731 bytes (8,140,552 KB). The way back: 8,526,456 KB against 8,724,479,295 bytes (8,519,999 KB). Each is above the total by under 0.1 %. In both logs the last KB number is lower than the one before it (8,108,728; 8,502,384), and the sampler's next read is 0 |
| 10 | Put back | `launchctl getenv` empty for all four settings; the sampler stopped. The manifest: `buildid` and `TargetBuildID` 25579348, `StateFlags` 4; `UserConfig` and `MountedConfig` each hold `language` alone (Steam took `BetaKey` out of `MountedConfig` itself on the way back). The saves against step 2: only `account.dat` and `account.dat.bak` differ, 18 files. `LocalStorage.lua` differs from step 2: `Install` (a 10-digit time) rewritten, and an empty `AutoDisableDeprecated` added. Steam Cloud after the way back (14:51): `account.dat` and `account.dat.bak` uploaded; no download, no conflict, no error. `downloading/3215050` absent; `steamapps/temp` 0 KB. No `.crash` marker; nothing of the wrapper running. Surviving Mars set up from `release` by its pasted line (exit 0): the stamps read `release`, `v0.4.0` for both games and for 14unch3r, the state `current`. Both copies of the manifest went to the Trash. The saves copy and the copy of `LocalStorage.lua` are kept until 2026-12-12, then offered for the Trash |

**Judged against 8.2's "Passes when", each direction by itself.**

| # | The way out (25579348 to 25206688) | The way back (25206688 to 25579348, the start of 14:48:52) |
|---|---|---|
| 1 | Met: 4.6's sentence, word for word | Met: the question came in the form "build 25206688 -> 25579348" with 4.6's sentence word for word (James's capture of the dialog, read by the session) |
| 2 | **Not met as written.** The count was 0, because its instrument shows no environment at all. The tick rate is met: 22 lines in the wait of about 91 s, against one line per 60 s by default | No count is recorded. The tick rate: 12 lines in about 53 s |
| 3 | Met: the KB numbers rise from 0 to 8,146,276, each between two sampler reads | Met: from 7,664,384 to 8,526,456, each between two sampler reads |
| 4 | Met: 17 lines, 1.0 GB to 8.3 GB | Met: 11 lines, 7.8 GB to 8.7 GB |
| 5 | **Not met:** James did not see the window | **Not met in this start.** In GL2's start of 14:39:26, the same direction, James read "Updating the game: 5 min so far, 1.4 GB written…", which equals a line of the log |
| 6 | **Not watched** | **Not watched.** In GL2's start the window closed by itself when the alert came |
| 7 | Met: "Game updated to build 25206688", no `ERROR`, "[5/5] Starting" after it | Met: "Game updated to build 25579348", no `ERROR`, "[5/5] Starting" after it |

So neither direction meets 1 to 7 as written: both lack 2's count, 5 and 6, and the way back has 5 only from GL2's
start. Whether the menu came, recorded apart: it came on both builds. None of 8.2's "Fails, as a finding" was seen:
the way out ended on "Game updated to build 25206688", the game did not start while the pause held, and the KB number
rose from 0. The notes record none of 8.2's void conditions: Steam signed in by itself at both gates, and Steam Cloud
reported no conflict.

**GL2, against "GL2 passes when".**

| Condition | As run |
|---|---|
| From about 5 minutes after the mark's last change, the window and the log say "no progress for 5 min" | Met: James read it in the window; the log's first such line came 5 min 21 s after the change |
| The log's `ERROR` line equals 4.4's first message with "7 min" and Surviving Mars's title | Met: the session read the whole line (the watch of that start printed it), and it is 4.4's first message with "7 min" and "Surviving Mars: Relaunched" in both places; the alert James captured shows the same text |
| James gives the alert's first words | Met: the alert's text equals the log's line word for word |
| The window closed when the alert came | Met: it had closed before James clicked OK |
| James's words say what Steam's Downloads page showed | Met: "UPDATE REQUIRED", "20% Complete", a button "UPDATE". How he reached the page, which step 8 also asked, is not in the notes |

GL2 passed. 8.2 left unmeasured how much longer than 7 counted minutes the stop takes by the clock: 18 s here, at a
poll of 2 s and a tick of 4 s.

**James's decision (2026-12-05): "Count it passed".** GL0 is counted passed, though no direction meets 1 to 7 as
written. What he accepted, and why each is acceptable:

- **Condition 2, the count.** Its instrument failed, not the settings: `ps eww` shows no environment of another
  process on macOS 27.2.1, not even `HOME`. The tick rate, one line every 4 to 5 s against the default 60 s, shows
  that the settings arrived.
- **Condition 5, met only in GL2's start.** There James read "Updating the game: 5 min so far, 1.4 GB written…",
  which equals a line of the log.
- **Condition 6, not watched.** That the window closes 5 s after the final step is held by
  `common/test-launch-progress.sh` (GT13), and in GL2 the window closed by itself when the alert came.

With that, GLD4's condition and exit criterion 11 are met, on his word and not by 8.2's letter: the release (GD10) no
longer waits for GL0. Nothing was tagged or released here. Two things stand for the release: 8.2's "What follows from
GLD4" (the commit seen on a real update is `75c618f`; the write-up's commit changes one comment in
`launch-relaunched.sh`, above the block, and no code), and G7.

**Findings.** Each is measured as said; what is inferred is marked.

1. **Steam takes a paused update up by itself at its next start.** 8.2's step 9 said that whether Steam resumes a
   paused update when the launcher forwards the validation "is not measured". Measured: after GL2's pause and
   Steam > Exit, the next start of Steam began the update again at 14:49:00 under "Priority Auto Update", before the
   launcher's "Checking for a game update" line (between 14:49:13 and 14:49:18) and so before the question. The
   launcher's validation came after the click, at about 14:49:30. Steam's log shows "Stopping" at 14:49:30 and at
   14:49:36, each followed by a new run, and "Priority First" at 14:49:45. James did not say that he pressed anything in Steam. So the
   question was asked about an update that was already running, and "Play anyway" was not tried in that state.
   *Inferred, not measured:* that the two stops are Steam starting the job again for the validation.
2. **A waiting update that was never started stays waiting** (U3 of
   `surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md`). With `AutoUpdateBehavior` 1, Steam marked the
   change of branch 2 s after the sign-in (`StateFlags` 6, both ways) and fetched nothing: the folder stayed 0 KB at
   both gates, and at steps 5 and 8 until the forwarded validation, which came 72 s and 41 s after the launcher's
   start. The target build was written later than `StateFlags` 6: at step 5 at 13:11:22, with the question already up,
   and at step 8 after the click. Both first questions named the installed build alone. *Inferred:* that the late
   target is the cause of that form. Not measured: a Steam left running for longer than that.
3. **Steam uploaded seven older autosaves besides the two account files** at the older build's quit, their bytes on
   this Mac unchanged since step 2; no conflict. GLD5 expected the account file alone. After the way back only the two
   account files went up. *Inferred, not measured:* why the seven went up; the notes give no cause.
4. **`ps eww` shows no environment of another process on macOS 27.2.1.** Step 5's instrument cannot work there. A
   later plan that needs to know whether a setting reached a process measures an effect of the setting, as the tick
   rate did here.
5. **The older build's notices.** Build 25206688 showed a notice about downloadable content and, only after Mod
   Manager had been closed, the Relaunched Fix Pack's own notice (9 fixes switched off). The version's last number
   changed between two looks at the menu (396349, then 396501). On 25579348 neither notice came and the version stayed
   1.1.1.406343.
6. **The alert's icon** is a generic folder with a warning badge, not the app's icon.
7. **The player's line drops "GB written" once "no progress for" shows.**
8. **`LocalStorage.lua` changed** (`Install` rewritten, an empty `AutoDisableDeprecated` added). The plan did not ask
   for it to be put back, and it was not.
9. **Both forms of the question were seen:** "installed build N" at the first start of each direction, "build N -> M"
   at the start after the pause.
10. **Playing the installed build with an update waiting (2026-12-09, the Studio; a real update, 25579348 to
    26812332, patch 1.2.0).** This is the state finding 1 left untried. *Measured:* the launcher found the update at
    its check and started the installed build at 06:31 (its log has the WARNING line; whether "Play anyway" was
    clicked or the question ran out after 120 s is not recorded). At 06:31:36 the manifest read `StateFlags` 1046, which
    holds "Update Started". The game then stood at its menu until 15:00. All that time Steam began the update, staged for 3 to 4 s,
    stopped with "Application running" and began again: 2,497 starts in the part of `content_log.txt` that had not
    rotated away (12:31 to 15:00), about 1,000 an hour, each with the download already complete (1.37 GB) and the same
    6.07 of 8.73 GB staged. When the game closed (a `WM_CLOSE`, rc 0), Steam committed the update in about 3 s
    ("finished update", `UpdateResult` 0) while the launcher was waiting for the cloud upload, which also went through.
    The next start said "Game build 26812332 is current" and reached the menu (Version 1.2.0.411514, James).
    *Inferred, not measured:* that the start of the game is what set the download going (`AutoUpdateBehavior` 1 is
    "update when the game is started"); the log of 06:31 had rotated away. *Not measured:* what the loop costs the game
    in frame rate or the disk in writes, and whether Cities: Skylines II's Steam does the same.
    So the comment at `launch-relaunched.sh` 2b ("fetches nothing until this check forwards the validation") holds
    up to the start of the game, as finding 2 measured, and not after it. No change to the launcher is decided.
11. **An update can shut a player out of their colonies, and "Play anyway" put it off by one session only (2026-12-09).** *Measured:*
    1.2.0 refused the save James chose: "This savegame is from an older version of Surviving Mars: Relaunched. To load
    it, right-click the game in Steam, go to Properties > Game Versions & Betas, and select the 1.1.1 version." Steam's
    `appinfo.vdf` in the wrapper holds a branch `1.1.1`. The 15 savegame files are byte for byte those of the backup made
    before 1.2.0; only `account.dat` and its `.bak` changed. The patch notes and the release post do not mention saves. The
    Relaunched Fix Pack reported 4 of its fixes switched off on 1.2.0. *Follows from finding 10:* a player who declines the
    update and plays may find it installed at the next start. *Open:* the question before an update says nothing of
    saves and has "Update first" as its default button, the guide has no section on choosing a version, and neither
    has been changed. *Not measured:* a new colony on 1.2.0, and the other saves.
    James keeps the Studio on 1.2.0 ("Stay on 1.2.0", 2026-12-09).
12. **1.2.0 in play (2026-12-09, the Studio).** James began a colony on 1.2.0, saved it and quit; rc 0, the save uploaded. He
    reports: "The game performance is much more laggy" (seen over Screen Sharing; no frame rate was measured on either
    version). *Measured:* the game's `LocalStorage.lua` now has `Upscaling = "XESS"`; it was `"FSR2"` on 2026-12-05, at the last run
    on 1.1.1 before that day's clones. The resolution is unchanged (2560 x 1440). *Not known that
    afternoon:* whether 1.2.0 changed the upscaler or a person did, and whether it is the cause.
    **Answered that evening, on the MacBook: 1.2.0 did.** *Measured:* with Antialiasing at its default, "TAA", the game picks
    the method itself (`ModTools/Src/CommonLua/Core/options.lua`, `OnMsg.Autorun`), and Upscaling is forced to follow
    Antialiasing. 1.1.1 (read in the Studio's clones) took XeSS only on an Intel card or where FSR 2 is not supported; 1.2.0 takes
    XeSS wherever it is supported. D3DMetal shows the game an AMD card, so the old rule gave FSR 2 and the new one gives XeSS.
    The MacBook had `Upscaling = "XESS"` after the update too, and James found it "very laggy". He set Antialiasing to AMD FSR 2
    and reports "that fixed it"; the file then held `Antialiasing = "FSR2"` and `Upscaling = "FSR2"`. *Not separated:* the frame
    limit was changed as well (120 before, 60 in the file after), and no frame rate was measured. *Also new in 1.2.0, its
    effect not known:* the game's log names feature level 12.2 (12.1 before), and the MacBook's first launch log on 1.2.0 has 12
    shader converter warnings about compute quad operations, where the seven launches before it have none. *Open:* the same
    change on the Studio (James, later).
10. **The manifest's counts and the folder** (2.4 (1), (2), (3) and (5); `cities-skylines-2/EXPERIMENTS.md` C93 and
    C94). In an update that ran without a stop, `BytesToStage` was written when the download began, and
    `BytesDownloaded` and `BytesStaged` read 0 until the download had ended. Each of the three stops wrote both counts
    by the next read. The folder rose with the staging from under 2 GB, on this engine too, ended at the stage total,
    stood there while Steam verified, and was at 0 KB after the commit.

**What it does not show.** 8.2's list stands. Besides: the window on the way out (not seen); the Terminal form; a
question answered with "Play anyway" while Steam already runs a paused update; and why Steam's Cloud upload took the
seven autosaves.

## 9. Exit criteria

1. GD1 to GD4 and GD7 to GD9 are answered before G2, with James's answer and its date written into their
   rows.
2. G0's result is recorded here before G2 is built.
3. Every row of section 7 passes. Every mutant of the four test files and of `common/test-wrappers.sh`, old
   and new, is a numbered `MUTANT=n`,
   was applied to the real source, and the as-built note holds its exit code and its FAIL line.
4. Every test file passes on the commit, started as section 7's last paragraph says; the note names the count.
5. `common/test-launcher-parity.sh` passes, with its list's count stated in the commit.
6. After G6, `python3 cities-skylines-2/scripts/check-experiments.py` and `python3 common/check-links.py` exit 0.
7. The as-built note names the commits, what differs from this plan, and the files to verify against.
8. Issue #17 carries a line on what was built (a post, on James's word) and stays open until GL1 has passed.
9. G7's guide change is made with the release, not before.
10. The sentence of section 8's last paragraph stands in the changelog paragraph until GL0 has passed. Then section 8's
    rule "The sentence after GL0" holds: it becomes "Seen on N real update(s) of Surviving Mars of a few minutes
    each; not yet on an update of over an hour, nor on Cities: Skylines II", which stands in the release's notes;
    each caveat leaves only on its own evidence, and the sentence is taken out when both are gone. (2026-12-05:
    GL0 is counted passed; the changelog paragraph holds the new sentence, with N at 2 and the measured length.)
11. The release that carries this is not tagged before GL0 has passed (GLD4): at least one direction meets 8.2's
    "Passes when" 1 to 7. It also meets what 8.2 says follows from GLD4. (2026-12-05: met on James's word, "Count
    it passed" (GLD6, 8.3), and not by the letter: no direction met 1 to 7 as written. The release may be tagged as
    far as GL0 goes; it is not tagged yet.)

## 10. Rollback

`git revert` of the commits of G1 to G4, then every test file. `acf_field`'s three copies go back together.
On an installed Mac the launcher and the window come from setup or the built-in update, so a release that
carried this is put right by a successor release; no file of a game, a wrapper or a save is touched by this
change, and nothing is migrated. That covers the code. GL0 itself changes a game's files and the account file
for the length of the step: its way out is 8.2's table "If GL0 is abandoned" and its step 10.

## 11. Decisions for James

James answered all ten on 2026-12-04, at the MacBook: "All as recommended".

| ID | Question | Recommended | Other answers | James (2026-12-04) |
|---|---|---|---|---|
| GD1 | A limit on the whole wait? | 24 hours of awake time: far beyond a real update on an ordinary connection, and it ends a Steam that fails in a loop (4.3) | none; 48 hours; keep 60 minutes | as recommended |
| GD2 | How long may nothing move before the app stops? | 60 minutes: never sooner than today, and the line says "no progress" from minute 5 (GD8) | 30; 15 | as recommended |
| GD3 | The size in the player's line | "55.6 GB written", with no total, so that it cannot disagree with Steam's own window (4.2) | "55.6 of about 77 GB"; minutes only | as recommended |
| GD4 | The sentence in the question and the first line | 4.6's, the same in both games | his own | as recommended |
| GD5 | Should the window's bar show how far the update is? | No: it shows the step, and the line beside it carries the amount | yes, in a later plan | as recommended |
| GD6 | After an update of any length, start the game by itself? | Yes, as today. With GD1 that can be many hours after the click | ask first when the update took more than an hour | as recommended |
| GD7 | The three messages of 4.4 | as drafted, after G0 | his own | as recommended: the words as drafted; if G0 shows Steam's window does not offer what they say, the changed words come back to him before G2 |
| GD8 | Say "no progress for N min" in the line once nothing has moved for five minutes? | Yes | no: the amount stands still without comment | as recommended |
| GD9 | Keep the Mac awake during the wait? | Yes, as the installers do; the question asks for a laptop to stay plugged in with its lid open | no, and the question says to keep the Mac awake | as recommended |
| GD10 | Which release carries it | a third-number release (a fix; the one thing asked of a player, a laptop plugged in with its lid open, is said in the question itself), and not before G5; whether it waits for GL0 is his call | a second-number release | as recommended: a third-number release, not before G5. It waits for GL0 (GLD4, 2026-12-04). GL0 is counted passed since 2026-12-05 (GLD6, 8.3) |

If GD3, GD8 or GD9 is answered another way, 4.2, 4.3, 4.6 and their rows in section 7 are rewritten and that
part is checked again before G2 is built. Another answer to GD1 or GD2 changes only numbers: the defaults in
4.0, the times in 4.4 and the changelog paragraph, and the counts of GT14, GT16, GT18, GT21 and GT33.

## 12. G5: every mutant, run at `a8a0b7b`

Each `MUTANT=n` was started directly, one at a time per file, in a detached worktree of `a8a0b7b` (G4's commit), its output written to a file and its exit code read by the runner (section 7). The FAIL line is the first line of the output that starts `FAIL`, cut at 160 characters; for the retired numbers it is the refusal. One number past each file's last was also run: four files refuse it with `REFUSED: no mutant <n>` and exit 2; `common/test-wrappers.sh` has no such refusal and runs as the plain test, exit 0, so it was no mutant.

### `cities-skylines-2/scripts/test-update-check.sh`: 54 of 55 exit 1

| n | exit | FAIL line |
|---|---|---|
| 1 | 1 | FAIL [apply] expected has /^Updating the game through Steam \(build 23700737 -> 25127643\)…$/ — output: |
| 2 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 3 | 1 | FAIL [apply] expected has /^Game updated to build 25127643\.$/ — output: |
| 4 | 1 | FAIL [apply] expected has /^STEP 4: Updating the game: 0 min so far…$/ — output: |
| 5 | 2 | REFUSED: mutant 5 is retired (docs/plans/long-game-updates.md, 4.6) |
| 6 | 1 | FAIL [patches3-q1] expected has /^The game is updated\. Not every Mac fix is out yet for the new build; it may still run\. See INSTALL\.md, After a game upda... |
| 7 | 1 | FAIL [patches3-q1] expected has /^ALERT: The game is updated\. Not every Mac fix is out yet for the new build; it may still run\. See INSTALL\.md, After a ga... |
| 8 | 1 | FAIL [target0pending] expected has /WARNING: game update waiting \(installed build 23700737\) — launching/ — output: |
| 9 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Cities: Skylines II will not start this time\. Steam is still open and may... |
| 10 | 1 | FAIL [flagsword] expected has /update check skipped/ — output: |
| 11 | 1 | FAIL [gt15done] expected has /^Game updated to build 25127643\.$/ — output: |
| 12 | 1 | FAIL [gt31] acf_field read: n[26983845] z[0] lz[007] d19[] let[] inj[] cr[] neg[] twice[111] bad[333] absent[]  |
| 13 | 1 | FAIL [gt1] expected has /^STEP 4: Updating the game: 1 min so far, 55\.6 GB written…$/ — output: |
| 14 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 15 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skP></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.galcBO2zfQ/Program><Files><(x86)/... |
| 16 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skP></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.6wl04hXVCE/Program Files (x86)/St... |
| 17 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 18 | 1 | FAIL [gt4: update_size, seven calls] got 'a[] b[, 0.1 GB written] c[, 55.6 GB written] d[] e[] f[] g[] ', want 'a[] b[, 0.1 GB written] c[] d[] e[] f[] g[] ' |
| 19 | 1 | FAIL [gt4: update_size, seven calls] got 'a[] b[, 0.1 GB written] c[] d[] e[] f[] g[, 126419751.9 GB written] ', want 'a[] b[, 0.1 GB written] c[] d[] e[] f[... |
| 20 | 1 | FAIL [gt4du] expected has /, 0 KB in the download folder, / — output: |
| 21 | 1 | FAIL [gt5: the four step lines] got 'STEP 4: Updating the game: 1 min so far, 51.2 GB written…\|STEP 4: Updating the game: 2 min so far, 76.8 GB written…\|STEP... |
| 22 | 1 | FAIL [gt23: du was called] got '', want 'yes' |
| 23 | 1 | FAIL [gt7] expected has /^DIE: The game update is not finished after 10 min, so / — output: |
| 24 | 1 | FAIL [apply] expected has /steam.exe steam://validate/949230/ — output: |
| 25 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Cities: Skylines II will not start this time\. Steam is still open and may... |
| 26 | 1 | FAIL [gt10: all five settings given as '08'] got '    \|/var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.dZaQUpfYj9/block.sh: line 4: 08: value too great ... |
| 27 | 1 | FAIL [gt10: all five settings given as '0'] got '0 0 0 0 0\|', want '10 60 3600 0 120\|' |
| 28 | 1 | FAIL [gt10b] expected has /^DIE: The app has seen no progress in the game update for 2 min, so / — output: |
| 29 | 1 | FAIL [gt14] expected has /^DIE: The app has seen no progress in the game update for 1 h, so / — output: |
| 30 | 1 | FAIL [gt14] expected has /^STEP 4: Updating the game: 15 min so far, no progress for 5 min…$/ — output: |
| 31 | 1 | FAIL [gt15flags] expected has /^Game updated to build 25127643\.$/ — output: |
| 32 | 1 | FAIL [gt15done] expected has /^Game updated to build 25127643\.$/ — output: |
| 33 | 1 | FAIL [gt15staged] expected has /^Game updated to build 25127643\.$/ — output: |
| 34 | 1 | FAIL [gt10: all five settings given as '0'] got '10 60 7200 0 120\|', want '10 60 3600 0 120\|' |
| 35 | 1 | FAIL [gt1] expected has /^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage 77067439482 bytes, last chan... |
| 36 | 1 | FAIL [gt10a] expected has /^DIE: The app has seen no progress in the game update for 0 min, so / — output: |
| 37 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Cities: Skylines II will not start this time\. Steam is still open and may... |
| 38 | 1 | FAIL [gt10: all five settings given as 'abc'] got '10 60 3600 3600 120\|', want '10 60 3600 86400 120\|' |
| 39 | 1 | FAIL [gt14] expected has /^DIE: The app has seen no progress in the game update for 1 h, so / — output: |
| 40 | 1 | FAIL [gt5: the four step lines] got 'STEP 4: Updating the game: 1 min so far…\|STEP 4: Updating the game: 2 min so far…\|STEP 4: Updating the game: 3 min so fa... |
| 41 | 1 | FAIL [gt16: log lines and step lines] got '60:60', want '60:59' |
| 42 | 1 | FAIL [gt20] expected has /^DIE: Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\.$/ — output: |
| 43 | 1 | FAIL [gt1: one step line] got '2', want '1' |
| 44 | 1 | FAIL [gt22a] expected has /^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage \? bytes, last change at 0... |
| 45 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skH></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.GO9M1WNuOB/Program Files (x86)/St... |
| 46 | 1 | FAIL [gt16] expected has /^DIE: The app has seen no progress in the game update for 1 h, so it has stopped waiting and Cities: Skylines II will not start thi... |
| 47 | 1 | FAIL [gt16] expected has /^DIE: The app has seen no progress in the game update for 1 h, so it has stopped waiting and Cities: Skylines II will not start thi... |
| 48 | 1 | FAIL [gt27: osascript got the whole message as one argument and the title as the next] got '', want 'Cities: Skylines II' |
| 49 | 1 | FAIL [gt32: gt18's record] got 'kill \|wine steam.exe steam://validate/949230\|', want 'caffeinate -i -w N\|kill N\|wine steam.exe steam://validate/949230\|' |
| 50 | 1 | FAIL [gt32: gt18's record] got 'caffeinate -i -w N\|wine steam.exe steam://validate/949230\|', want 'caffeinate -i -w N\|kill N\|wine steam.exe steam://validate/... |
| 51 | 1 | FAIL [gt32rt] expected lacks /Terminated/ — output: |
| 52 | 1 | FAIL [gt10: all five settings given as 'abc'] got '10 60 3600 0 120\|', want '10 60 3600 86400 120\|' |
| 53 | 1 | FAIL [gt26: osascript's arguments] got '-e\|on run a\|-e\|button returned of (display dialog (item 1 of a) buttons {"Play anyway", "Update first"} default butto... |
| 54 | 1 | FAIL [gt26: the Terminal form prints the same sentence] got '0', want '1' |
| 55 | 1 | FAIL [gt26: osascript's arguments] got '-e\|button returned of (display dialog "Steam has a game update waiting (build 23700737 -> 25127643). Mods follow the ... |

### `surviving-mars-relaunched/tools/test-update-check.sh`: 53 of 54 exit 1

| n | exit | FAIL line |
|---|---|---|
| 1 | 1 | FAIL [headless] expected has /WARNING: game update waiting \(build 25579348 -> 25600000\)/ — output: |
| 2 | 1 | FAIL [apply] expected has /^Updating the game through Steam \(build 25579348 -> 25600000\)…$/ — output: |
| 3 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 4 | 1 | FAIL [apply] expected has /^Game updated to build 25600000\.$/ — output: |
| 5 | 1 | FAIL [apply] expected has /^STEP 4: Updating the game: 0 min so far…$/ — output: |
| 6 | 2 | REFUSED: mutant 6 is retired (docs/plans/long-game-updates.md, 4.6) |
| 7 | 1 | FAIL [target0pending] expected has /WARNING: game update waiting \(installed build 25579348\) — launching/ — output: |
| 8 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Surviving Mars: Relaunched will not start this time\. Steam is still open ... |
| 9 | 1 | FAIL [flagsword] expected has /update check skipped/ — output: |
| 10 | 1 | FAIL [gt15done] expected has /^Game updated to build 25600000\.$/ — output: |
| 11 | 1 | FAIL [gt31] acf_field read: n[26983845] z[0] lz[007] d19[] let[] inj[] cr[] neg[] twice[111] bad[333] absent[]  |
| 12 | 1 | FAIL [gt1] expected has /^STEP 4: Updating the game: 1 min so far, 55\.6 GB written…$/ — output: |
| 13 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 14 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skP></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.rjiSEVHPDr/Program><Files><(x86)/... |
| 15 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skP></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.QfOEJT8IcB/Program Files (x86)/St... |
| 16 | 1 | FAIL [apply] expected has /^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 m... |
| 17 | 1 | FAIL [gt4: update_size, seven calls] got 'a[] b[, 0.1 GB written] c[, 55.6 GB written] d[] e[] f[] g[] ', want 'a[] b[, 0.1 GB written] c[] d[] e[] f[] g[] ' |
| 18 | 1 | FAIL [gt4: update_size, seven calls] got 'a[] b[, 0.1 GB written] c[] d[] e[] f[] g[, 126419751.9 GB written] ', want 'a[] b[, 0.1 GB written] c[] d[] e[] f[... |
| 19 | 1 | FAIL [gt4du] expected has /, 0 KB in the download folder, / — output: |
| 20 | 1 | FAIL [gt5: the four step lines] got 'STEP 4: Updating the game: 1 min so far, 51.2 GB written…\|STEP 4: Updating the game: 2 min so far, 76.8 GB written…\|STEP... |
| 21 | 1 | FAIL [gt23: du was called] got '', want 'yes' |
| 22 | 1 | FAIL [gt7] expected has /^DIE: The game update is not finished after 10 min, so / — output: |
| 23 | 1 | FAIL [apply] expected has /steam.exe steam://validate/3215050/ — output: |
| 24 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Surviving Mars: Relaunched will not start this time\. Steam is still open ... |
| 25 | 1 | FAIL [gt10: all five settings given as '08'] got '    \|/var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.SJ4tnTffUZ/block.sh: line 4: 08: value too great ... |
| 26 | 1 | FAIL [gt10: all five settings given as '0'] got '0 0 0 0 0\|', want '10 60 3600 0 120\|' |
| 27 | 1 | FAIL [gt10b] expected has /^DIE: The app has seen no progress in the game update for 2 min, so / — output: |
| 28 | 1 | FAIL [gt14] expected has /^DIE: The app has seen no progress in the game update for 1 h, so / — output: |
| 29 | 1 | FAIL [gt14] expected has /^STEP 4: Updating the game: 15 min so far, no progress for 5 min…$/ — output: |
| 30 | 1 | FAIL [gt15flags] expected has /^Game updated to build 25600000\.$/ — output: |
| 31 | 1 | FAIL [gt15done] expected has /^Game updated to build 25600000\.$/ — output: |
| 32 | 1 | FAIL [gt15staged] expected has /^Game updated to build 25600000\.$/ — output: |
| 33 | 1 | FAIL [gt10: all five settings given as '0'] got '10 60 7200 0 120\|', want '10 60 3600 0 120\|' |
| 34 | 1 | FAIL [gt1] expected has /^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage 77067439482 bytes, last chan... |
| 35 | 1 | FAIL [gt10a] expected has /^DIE: The app has seen no progress in the game update for 0 min, so / — output: |
| 36 | 1 | FAIL [timeout] expected has /^DIE: The game update is not finished after 0 min, so Surviving Mars: Relaunched will not start this time\. Steam is still open ... |
| 37 | 1 | FAIL [gt10: all five settings given as 'abc'] got '10 60 3600 3600 120\|', want '10 60 3600 86400 120\|' |
| 38 | 1 | FAIL [gt14] expected has /^DIE: The app has seen no progress in the game update for 1 h, so / — output: |
| 39 | 1 | FAIL [gt5: the four step lines] got 'STEP 4: Updating the game: 1 min so far…\|STEP 4: Updating the game: 2 min so far…\|STEP 4: Updating the game: 3 min so fa... |
| 40 | 1 | FAIL [gt16: log lines and step lines] got '60:60', want '60:59' |
| 41 | 1 | FAIL [gt20] expected has /^DIE: Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\.$/ — output: |
| 42 | 1 | FAIL [gt1: one step line] got '2', want '1' |
| 43 | 1 | FAIL [gt22a] expected has /^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage \? bytes, last change at 0... |
| 44 | 1 | FAIL [gt23: du is called in one form, -skP and the folder] got '<-skH></var/folders/59/rxmbr05s4_58_55rj60jtkym0000gn/T/tmp.w7ubEcVBMV/Program Files (x86)/St... |
| 45 | 1 | FAIL [gt16] expected has /^DIE: The app has seen no progress in the game update for 1 h, so it has stopped waiting and Surviving Mars: Relaunched will not st... |
| 46 | 1 | FAIL [gt16] expected has /^DIE: The app has seen no progress in the game update for 1 h, so it has stopped waiting and Surviving Mars: Relaunched will not st... |
| 47 | 1 | FAIL [gt27: osascript got the whole message as one argument and the title as the next] got '', want 'Surviving Mars: Relaunched' |
| 48 | 1 | FAIL [gt32: gt18's record] got 'kill \|wine steam.exe steam://validate/3215050\|', want 'caffeinate -i -w N\|kill N\|wine steam.exe steam://validate/3215050\|' |
| 49 | 1 | FAIL [gt32: gt18's record] got 'caffeinate -i -w N\|wine steam.exe steam://validate/3215050\|', want 'caffeinate -i -w N\|kill N\|wine steam.exe steam://validate... |
| 50 | 1 | FAIL [gt32rt] expected lacks /Terminated/ — output: |
| 51 | 1 | FAIL [gt10: all five settings given as 'abc'] got '10 60 3600 0 120\|', want '10 60 3600 86400 120\|' |
| 52 | 1 | FAIL [gt26: osascript's arguments] got '-e\|on run a\|-e\|button returned of (display dialog (item 1 of a) buttons {"Play anyway", "Update first"} default butto... |
| 53 | 1 | FAIL [gt26: the Terminal form prints the same sentence] got '0', want '1' |
| 54 | 1 | FAIL [gt26: osascript's arguments] got '-e\|button returned of (display dialog "Steam has a game update waiting (build 25579348 -> 25600000). Updating can tak... |

### `common/test-launcher-parity.sh`: 38 of 38 exit 1

| n | exit | FAIL line |
|---|---|---|
| 1 | 1 | FAIL  1. the two copies are the same, byte for byte (got 'differ', want 'same') |
| 2 | 1 | FAIL  2. the update-check blocks differ in no line outside the list (got '< apply_game_update() {   # changed in one launcher only |
| 3 | 1 | FAIL  2. every line in the list still differs (got '<   msg="Steam has a game update waiting ($(upd_desc)). Mods follow the newest game version, so the insta... |
| 4 | 1 | FAIL  3. launch-relaunched.sh uses every step from 1 to STEPS and none above (got '1 2 3 4 6', want '1 2 3 4 5') |
| 5 | 1 | FAIL  3. launch-cs2-dxmt11.sh uses every step from 1 to STEPS and none above (got '2 3 4 5', want '1 2 3 4 5') |
| 6 | 1 | FAIL  4. launch-cs2-dxmt11.sh calls licence_wait once, on the recorded line (got '1:  licence_wait 3 "${CS2_LICENCE_WAIT:-}" 30', want '1:  licence_wait 3 "$... |
| 7 | 1 | FAIL  5. launch-cs2-dxmt11.sh: no note call that is not in the list (got 'Steam is already running…', want '') |
| 8 | 1 | FAIL  6. launch-relaunched.sh: every step and note text is one plain literal with no " and no \ (got 'step at line 401: "Starting \"Steam\" and signing in…"'... |
| 9 | 1 | FAIL  8. sm-licence-wait-probe.sh: its wait_lines finds that line for 15 and not for 45 (got '0:0', want '1:0') |
| 10 | 1 | FAIL  4. launch-cs2-dxmt11.sh calls licence_wait once, on the recorded line (got '1:licence_wait 3 "${CS2_LICENCE_WAIT:-}" 15', want '1:  licence_wait 3 "${C... |
| 11 | 1 | FAIL  7. launch-relaunched.sh: die begins by printing ERROR:, calls _alert, and has no osascript of its own (got '  echo "$1":1:0', want '  echo "ERROR: $1":... |
| 12 | 1 | FAIL  7. launch-cs2-dxmt11.sh: die begins by printing ERROR:, calls _alert, and has no osascript of its own (got '  echo "ERROR: $1":0:1', want '  echo "ERRO... |
| 13 | 1 | FAIL  7. launch-relaunched.sh defines note and step once each, inside the block (got '3:1', want '2:0') |
| 14 | 1 | FAIL  3. launch-cs2-dxmt11.sh uses step 0, and only inside acquire_lock (got '2:1', want '1:1') |
| 15 | 1 | FAIL  6. launch-relaunched.sh: no step text is longer than 62 characters as written (got '[63: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx... |
| 16 | 1 | FAIL  9. the two copies are the same, byte for byte (got 'differ', want 'same') |
| 17 | 1 | FAIL  10. launch-relaunched.sh: the number is that of its one "Starting Steam and signing in…" step (got '1', want '2') |
| 18 | 1 | FAIL  10. launch-cs2-dxmt11.sh holds no loop of forty polls (got '1', want '0') |
| 19 | 1 | FAIL  10. launch-cs2-dxmt11.sh: the hint in the block is one plain literal, sent with the caller's step number (got '1:0', want '1:1') |
| 20 | 1 | FAIL  10. launch-relaunched.sh: a die behind the call names the question from macOS (got '0', want '1') |
| 21 | 1 | FAIL  10. launch-cs2-dxmt11.sh defines that function once, outside the block (got '0', want '1') |
| 22 | 1 | FAIL  10. launch-cs2-dxmt11.sh calls signin_wait once, outside the block (got '2', want '1') |
| 23 | 1 | FAIL  10. launch-cs2-dxmt11.sh: the hint in the block is one plain literal, sent with the caller's step number (got '0:1', want '1:1') |
| 24 | 1 | FAIL  10. launch-relaunched.sh: the call is signin_wait <number> <function> steam_exe_up start_steam \|\| ... (got '0:0', want '1:1') |
| 25 | 1 | FAIL  11. the two copies are the same, byte for byte (got 'differ', want 'same') |
| 26 | 1 | FAIL  11. launch-relaunched.sh holds the block once, after its one acquire_lock call and before its first step 1 (got '1:1:1:not after:before', want '1:1:1:a... |
| 27 | 1 | FAIL  11. launch-cs2-dxmt11.sh holds the block once, after its one acquire_lock call and before its first step 1 (got '1:1:1:after:not before', want '1:1:1:a... |
| 28 | 1 | FAIL  5. launch-cs2-dxmt11.sh: every note in the list is still called (got '1launcher $_l1v is out. Open the 14unch3r app to update.', want '') |
| 29 | 1 | FAIL  10. launch-cs2-dxmt11.sh: the call is signin_wait <number> <function> steam_exe_up start_steam \|\| ... (got '0:0', want '1:1') |
| 30 | 1 | FAIL  12. launch-relaunched.sh: no line of start_steam holds nohup, setsid, env, exec or bash -c (got '1', want '0') |
| 31 | 1 | FAIL  12. launch-cs2-dxmt11.sh: a BEFORE= line and the rm -f of the .crash marker stand before it in the function (got '1:0', want '1:1') |
| 32 | 1 | FAIL  12. launch-relaunched.sh: a BEFORE= line and the rm -f of the .crash marker stand before it in the function (got '0:1', want '1:1') |
| 33 | 1 | FAIL  12. launch-cs2-dxmt11.sh holds one start line, and it ends >/dev/null 2>&1 & disown (got '2:2', want '1:1') |
| 34 | 1 | FAIL  12. launch-cs2-dxmt11.sh: the restart text in the block is one plain literal, sent with the caller's step number (got '1:0', want '1:1') |
| 35 | 1 | FAIL  12. launch-cs2-dxmt11.sh holds one -shutdown line, inside the markers, in the background with its process id kept (got '1:0', want '1:1') |
| 36 | 1 | FAIL  12. launch-relaunched.sh: that line stands directly under if steam_exe_up \|\| { sleep 1; steam_exe_up; }; then (got 'no:   if true; then', want 'yes') |
| 37 | 1 | FAIL  2. the update-check blocks differ in no line outside the list (got '< UPDATE_TICK=$(upd_num "${X_UPDATE_TICK:-}" 60 1)            # seconds between "so... |
| 38 | 1 | FAIL  2. launch-cs2-dxmt11.sh: the tick's default is one number, below the window's silence limit (got '1:not below (900, 900)', want '1:below') |

### `common/test-launch-progress.sh`: 11 of 11 exit 1

| n | exit | FAIL line |
|---|---|---|
| 1 | 1 | FAIL  the last step wins (got '1 5 one', want '2 5 two') |
| 2 | 1 | FAIL  only the last session counts: its own step (got '5 5 Starting the game…', want '1 5 one') |
| 3 | 1 | FAIL  ERROR: before a later step in one session: error (got '2 5 two', want 'error') |
| 4 | 1 | FAIL  a number above its total is no step: [6/5] x is ignored (got '6 5 x', want '2 5 two') |
| 5 | 1 | FAIL  the game's own lines after the final step change nothing (got 'error', want '5 5 Starting the game…') |
| 6 | 1 | FAIL  GT13: 5 s after the final step: close (got 'show', want 'close') |
| 7 | 1 | FAIL  GT13: ERROR: close at once (got 'show', want 'close') |
| 8 | 1 | FAIL  GT13: 900 s of silence: close (got 'show', want 'close') |
| 9 | 1 | FAIL  GT28: the source holds no sinceStart, no 5400 and no Date() (got '1', want '0') |
| 10 | 1 | FAIL  GT13: the parent is no longer the starter: close (got 'show', want 'close') |
| 11 | 1 | FAIL  GT28: the source holds no sinceStart, no 5400 and no Date() (got '2', want '0') |

### `common/test-wrappers.sh`: 29 of 29 exit 1

| n | exit | FAIL line |
|---|---|---|
| 1 | 1 | FAIL: WT1 a marked bare wrapper among unmarked apps is found |
| 2 | 1 | FAIL: WT2 the named wrapper is printed, its trailing slash gone |
| 3 | 1 | FAIL: WT3 with a marked bare wrapper beside it, the marked one is printed |
| 4 | 1 | FAIL: WT1 ...and nothing for the other game |
| 5 | 1 | FAIL: WT4 two wrappers marked alike: exit 2, standard output empty |
| 6 | 1 | FAIL: WT5 not a candidate: a symlink to a whole marked wrapper (find) |
| 7 | 1 | FAIL: WT5 not a candidate: a quarantine attribute (find) |
| 8 | 1 | FAIL: WT5 not a candidate: no wine64 (find) |
| 9 | 1 | FAIL: WT5 step 4 passes over a symlink |
| 10 | 1 | FAIL: WT5 a candidate shaped as P3 read an installer-made wrapper (folder 755, Contents and prefix 777) |
| 11 | 1 | FAIL: WT5b ...and Surviving Mars |
| 12 | 1 | FAIL: WT5b one that holds the program but is marked steam-wrapper is passed over |
| 13 | 1 | FAIL: WT2 SM_WRAPPER for Surviving Mars, and not for Cities: Skylines II |
| 14 | 1 | FAIL: WT5 ...list shows it under its own ID |
| 15 | 1 | FAIL: WT5c incomplete: exit 1 when it has a prefix |
| 16 | 1 | FAIL: WT5c incomplete: exit 1 for a CS2.app or a system-folder CS2dxmt11.app with no prefix |
| 17 | 1 | FAIL: WT12 the code files that spell an old wrapper name are the census list |
| 18 | 1 | FAIL: WT12 the code files that spell an old wrapper name are the census list |
| 19 | 1 | FAIL: WT15 the CS2 launcher in a runtime folder, wrappers.sh beside it, finds the marked wrapper |
| 20 | 1 | FAIL: WT15 the SM launcher in a state folder finds its marked wrapper |
| 21 | 1 | FAIL: WT15 the badge patch run by hand finds the marked wrapper |
| 22 | 1 | FAIL: WT4b the CS2 launcher with two marked alike: exit 1, the duplicates line, no Wine started |
| 23 | 1 | FAIL: WT4b the SM launcher with two marked alike: the duplicates line, no Wine started |
| 24 | 1 | FAIL: WT4b the badge patch with two marked alike: the duplicates line |
| 25 | 1 | FAIL: OT15 (a) no line sends a player to open the Steam inside a wrapper, outside the list |
| 26 | 1 | FAIL: OT15 (a) no line sends a player to open the Steam inside a wrapper, outside the list |
| 27 | 1 | FAIL: OT15 (a) no line sends a player to open the Steam inside a wrapper, outside the list |
| 28 | 1 | FAIL: OT15 (c) launch-cs2-dxmt11.sh: an update Steam left asks for a new start and Update first |
| 29 | 1 | FAIL: OT15 (b) every entry of the list matches a line |

## Review corrections (triple-check 2026-12-04)

Pass 1 ran seven lenses on `0c25d18`, each a separate agent that read the code and, where it could, ran it:
architecture, security, correctness, a builder that built the whole plan in a scratch worktree, platform
facts (Steam's logs on the Studio), the test plan, and the words a player reads. Six said
build-ready-with-fixes; the test-plan audit said section 7 needed rework. No lens found a fault in the
design that blocks it. The builder's tree passed all 50 test files; its patch against `0c25d18`, of the plan
as first drafted, is in `<workspace>/long-game-updates-p0/` with its notes.

**Folded, and where.**

| # | Finding (lens) | Where it landed |
|---|---|---|
| 1 | GT7 as drafted failed on correct code: the folder stopped growing two seconds before the limit, so the standing-still rule fired first (correctness; the builder measured it) | GT7 rewritten |
| 2 | Section 7 could not catch an unquoted path, "moved, then stopped", three of the mark's four parts, either default, or the other game's name in a copy; six rows had mutants that stayed green; real-time cases were fragile (test plan, correctness, builder) | section 7 rewritten around a simulated clock; GT14 to GT33 |
| 3 | A setting with a leading zero starts the game in the middle of an update; a standing-still limit of 0 stopped at the first tick (security, correctness, test plan) | section 1 row 13; 4.0; GT10 |
| 4 | Manifest text reaches the question as AppleScript source, and the log raw (security) | section 1 row 14; 4.0 (`acf_field`); 4.6; GT22, GT26, GT31 |
| 5 | `acf_field` has a third copy, held equal by a test the plan did not name (builder) | section 1 row 12; 4.0; G1 |
| 6 | "55.6 of 77.0 GB" disagrees with Steam's window, may never reach its total, runs backwards at the commit, and reads "0.0 of 77.0" during the first pass (words, platform, test plan) | 4.2; GD3; GT4, GT5 |
| 7 | Minutes past 60; a frozen number says nothing (words) | 4.2 (`upd_mins`, `UPDATE_QUIET`); GD8; GT14, GT18 |
| 8 | 30 minutes can stop a healthy update sooner than today; the first pass's duration was measured and the plan said it was not, with the wrong size (architecture, platform) | 2.3; 4.3; GD2 |
| 9 | Any change counts as moving, so a Steam failing in a loop holds the wait, and the lock, for ever (security, architecture) | section 1 row 18; 4.3; GD1; GT33 |
| 10 | A Mac that sleeps closes the window; nothing keeps a Mac awake; the plan called sleep "not known to be needed" (architecture, words, platform) | section 1 rows 15 and 16; 4.3; 4.5; 4.6; GD9; GT28, GT32 |
| 11 | The messages skip the act, name no cause, and do not say how to end the wait; "Steam exited" will be read far more often (words, architecture) | 4.3; 4.4; 4.6; GT25 |
| 12 | G0's stop rule would end the probe at its first read; it named no rule for what may be recorded, and a tool that does not exist (platform, security) | section 8, G0 |
| 13 | 4.3 gave Steam's log a property it does not have (rate lines "even at 0 Mbps") (platform) | 2.1; 4.3 |
| 14 | Units and totals in 2.1; the free-space claim in 2.3 (platform, correctness) | 2.1; 2.4 |
| 15 | Tests must land with their code; the stall `die` came before the tick's log line; locals; the comment that would add a parity line (architecture, builder, correctness) | section 6; 4.1; 4.3 |
| 16 | The 5400 rule's other places; a limit left in the timer would pass every `--decide` test (correctness, builder, test plan) | 4.5; GT28 |
| 17 | GL1 could pass without the main behaviour; no live step for the stop; the first release would be unverified on a real update (test plan, architecture) | section 8; exit criterion 10 |
| 18 | Documents the plan did not own (architecture, builder) | G6 |
| 19 | Section 1 row 11's line numbers (correctness) | section 1 |
| 20 | A second click on the tile; no window; the other game taking the session; a volume without sparse files; `du`'s blind spots (architecture, security, platform) | section 5; 4.3 |

**The changelog paragraph for G6** (it replaces the paragraph of `046599f`; the first sentence says what a
player notices; its last sentence is replaced when GL0 has passed, and each of its caveats leaves only on its own evidence, by
section 8's rule "The sentence after GL0"):

> **While a game update runs, the app now waits for as long as the update is moving, up to a day, and shows
> how much has been written.** It used to stop after 60 minutes, which a large update can pass, and its size stood at one
> number throughout. Keep a laptop plugged in with its lid open while it runs. If the app sees no progress
> for an hour it stops and says what to do: look at Steam's window for what holds the update up, wait until
> the game shows a Play button in Steam's library, quit Steam (Steam > Exit), and start the game again from
> its app. And when Steam has marked an update as needed before writing the new build's number, the question
> before the update names the installed build alone, where it used to say "-> 0". This wait has been tested
> against the recorded numbers of two real updates and has not yet been seen on a real update.

**Not taken, with the reason.**

- *Drop "quit Steam" from the messages, since the launchers reuse a running Steam* (words): section 1, row 17.
- *A per cent instead of a size* (the first draft's other answer to GD3): it would claim the same thing as
  Steam's per cent and disagree with it (words).
- *30 minutes until the folder is first seen to change, then less* (architecture): one limit of 60 minutes
  does the same job with one rule fewer.
- *`/usr/bin/du` behind a variable* (security, offered as optional): the plain name is what lets a test put
  its own first, and nothing named `du` is in a wrapper's `wine/bin`.
- *A test of the folder's `-d` and `-L` before `du`* (security): not run by the lens; `-P` written out and
  GT23 hold the same behaviour.
- *The unquoted path as a blocker* (test plan): the drafted code quotes it. It was a gap in the tests, and
  is now GT2 and GT23.

### Second-pass re-check (2026-12-04, of the fold at `f73176a`)

Two agents, fitted to the fold. **A reader** traced every test row by hand from 4.3's fragment, checked the
plan against itself and every line reference the fold added against the code. **A builder** built steps G1 to
G3 of the folded plan in a scratch worktree (the Swift of G4 not built) with both test files' rows and 106
numbered mutants, and ran every gate: all 50 test files exit 0, parity and `test-install.sh` pass, every count
section 7 states was met, and every mutant was red except one of today's that the new design retires. Its
patch against `f73176a` and its notes are in `<workspace>/long-game-updates-p1/`. Both said
build-ready-with-fixes. What they found is folded above:

| # | Finding (which agent) | Where it landed |
|---|---|---|
| 1 | Step G1 carried all of 4.0: its test could not pass before G2's wait existed, and `main` would have held the 24-hour limit with no standing-still rule (reader; the builder agreed from reading) | section 6, G1 and G2 |
| 2 | 4.3's fragment already holds 4.6's first line (reader) | 4.6; G2; exit criterion 1 |
| 3 | `common/test-wrappers.sh` asserts the old "Steam exited" sentence and was in no file list (builder: 2 of its checks failed) | section 6, G2 and G5; exit criterion 3 |
| 4 | Ending `caffeinate` prints a "Terminated" line into the log (both, measured) | 4.3 (`disown`); GT32 |
| 5 | Mutants that stayed green or no longer applied: GT21's, GT9's two, GT30's second, and four of today's (reader, builder) | GT9, GT21, GT30; section 6, G2 and G3; 4.6 |
| 6 | The real-time runners need `TITLE`, a fake `caffeinate` and a time limit; the simulated `step` prints `STEP 4:` (builder, reader) | section 7's runner text; GT26 |
| 7 | The limit-in-all message said "Steam is still updating it", which is false for the failing loop the limit exists for (reader) | 4.4 |
| 8 | The parity list counts both sides of a difference: 15 with the G0 function, where the fold said 14 (reader) | 4.4; GT11 |
| 9 | The changelog paragraph lacked the "not yet seen on a real update" sentence and the day's limit (reader) | the paragraph above; exit criterion 10 |
| 10 | The Swift change was described incompletely; five line references were a few lines off (reader) | 4.5; 4.2; section 1 row 17 |
| 11 | Row wording: GT1's and GT27's and GT29's mutants, GT15's count, GT18's finish, GT20's "nothing moves", GT31's clause that could not fail, GT32's order (builder, reader) | those rows |
| 12 | The first two rows of 4.2's table overlap; a long standing-still limit lengthens the line past the window (reader, builder) | 4.2 |

### GL0's check (2026-12-05, section 8.2)

Pass 2 ran four lenses on `a46d88c`, on section 8.2 alone: correctness with a builder (it ran the update block in
a scratch harness with GL0's settings), platform facts (Steam's files in the wrapper, read under the privacy
rules, and Valve's page on branches), safety and rollback, and the test plan with the plan against itself. The
test-plan lens said 8.2 needed rework; the other three said build-ready-with-fixes. The main session checked their
blockers against the code and the cited plans before the fold. 8.2 is rewritten as one procedure; the table says
where each finding landed.

| # | Finding | Where it landed |
|---|---|---|
| 1 | GL2's pass condition could not occur: with a standing-still limit of 120 s the app stops before a "no progress for" line exists (the stall test runs before the line is built, and the line starts at 300 s; the builder measured the stop at 123 s with no such line) | `SM_UPDATE_STALL 420`: 8.2's settings table and "Why 420", steps 8a and 8, GL2's pass; section 8's GL2 row |
| 2 | The way back had no gate: nothing checked that taking `BetaKey` out left an update waiting before James was needed | step 8a, with 3a's outcomes table |
| 3 | "Nothing new should go up" was wrong: every start rewrites the account file and Steam uploads it at exit | 8.2's risks (Steam Cloud, restoring); steps 2, 6, 7, 9 and 10 (the copies, Mod Manager, the SHA-256 comparison, the upload count); GLD5 |
| 4 | Taking the network away takes down the session that runs the step, Remote Control, the other sessions and the VPN | GL2 by a pause in Steam's Downloads page (step 8); GLD3a; the network cut kept as James's other choice, with its order |
| 5 | The question goes away after 120 s, less than a read and a check need | `SM_UPDATE_ASK_SECS 900` (settings table, step 4) |
| 6 | Nothing showed that the settings reached the launcher, and the log's lines carry no clock time | step 5's count on the running launcher; step 7's tick rate; the sampler of step 4 |
| 7 | 3a read every 10 s for 3 minutes, required two signs at once ("and"), and let a download run on | 3a: every 2 s, `-shutdown` at the first sign, "or"; what is recorded; the outcomes table |
| 8 | Steam was to be quit after the network came back, so it could have gone on by itself | Steam > Exit while the update is held: step 8, and the network cut's order |
| 9 | A sitting that is interrupted leaves launchd variables, a branch and a set-up behind with nothing that says so | step 0b: PUT-BACK.md and the `CLAUDE.local.md` line; step 10 |
| 10 | No way out was written for a step that goes wrong, and the manifest's copy would be wrong once anything was fetched | the table "If GL0 is abandoned" |
| 11 | The pass could be met without the size line, without the window, or on a run that proved nothing; void and fail were one list | "Passes when" 1 to 7, GL2's pass, "Fails, as a finding", "Void", "Whatever the end" |
| 12 | Citations: `update_pending` and the wait's end were cited by Cities: Skylines II's lines, one of them off by one (`:438` for `:439`) | 8.2's first paragraph: Surviving Mars's lines, the other game's in parentheses |
| 13 | `AutoUpdateBehavior` 1 leaving a change waiting, and `BetaKey` in `UserConfig`, were stated as fact | 8.2, "Two things here are not measured"; U3 written back at step 11 |
| 14 | "At most an hour or so" for the downloads, and "10.8 GB" without saying of what | 8.2's risks and "What it does not show" |
| 15 | No write-up step; no rule for what the release may carry after GL0 | step 11; "What follows from GLD4"; exit criterion 11 |
| 16 | The plan against itself: the status line; section 8's GL0 and GL2 rows and its last paragraph; 8.1's first inferred bullet; GD10's row; exit criterion 10 and the changelog paragraph's rule; section 10 | those places |

**Not taken, with the reason.**

- *Writing `"BetaKey" "public"` as the way back's fallback* (platform facts): an unverified community claim. The fallback is James choosing the entry for no beta in Steam's window (reported as `None`; not seen on this Mac).


#### Fitted re-check (2026-12-05, of the fold at `6b6fa02`)

One reader opened every citation of the fold, ran its timing on a simulated clock in a scratch harness, and read
the procedure against itself. Verdict: build-ready-with-fixes. The main session checked the blocker inline. Folded:

| # | Finding | Where it landed |
|---|---|---|
| 1 | Blocker: 8a's gate was tripped by its own edit, since "`BetaKey` gone" is true the moment 8a takes it out, and a target of 0 tripped the second sign | 3a's signs (target as `update_pending` reads it; the `BetaKey` line against a read before Steam starts); 8a (baseline read, third sign turned round); step 7 records `TargetBuildID` |
| 2 | The launcher's minutes are counted sleeps, not clock time, and a late write by Steam starts the count again | "Why 420"; step 8 (15 minutes; "after the mark's last change"); GL2's pass |
| 3 | The void rule would have voided the pause and resume the steps ask for | "Void", fourth item |
| 4 | A step 8 that ends "not passed" or "too short" left the way back unjudged | step 8's last sentence |
| 5 | The log's lines had no clock bracket | step 4's sampler counts the log's lines |
| 6 | "GL0 has passed" was not defined for GLD4 | after "Passes when"; "What follows from GLD4"; exit criterion 11 |
| 7 | The release-notes sentence claimed two updates whatever passed, and one short GL1 would have removed both caveats | section 8, "The sentence after GL0"; exit criterion 10; the changelog paragraph's lead-in |
| 8 | Three citations a few lines off, and the restore cited a guide that lets the cloud win | 8.2's risks |
| 9 | `None` and the path to Betas written as seen | 3a's outcomes table; "Not taken" above |
| 10 | One `caffeinate` count cannot tell the launcher's from another's | step 5 |
| 11 | 3a's "does not serve" row merged two times of detection | that row |
| 12 | Steam Cloud's behaviour stated as a law from two starts | 8.2's risks |
| 13 | The Studio's network described at more length than needed; three claims about Steam not marked unmeasured | the network-cut paragraph |

## Review log


Key paths: `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`cities-skylines-2/scripts/test-update-check.sh`, `surviving-mars-relaunched/tools/test-update-check.sh`,
`common/test-launcher-parity.sh`, `common/launch-progress.swift`, `common/test-launch-progress.sh`,
`common/install-core.sh` (`acf_field`), `cities-skylines-2/scripts/test-install.sh`,
`cities-skylines-2/scripts/licence-wait-probe.sh`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-04 | 1 | architecture, security, correctness, builder, platform facts, test plan, words | seven agents, each reading and running code; the builder built the first draft's code steps in a scratch worktree; blockers and the leading-zero fault checked again inline; the folded fragments of 4.0 to 4.3 run on a simulated clock | Claude Fable 5.2 (agents and fold) | `0c25d18` (lenses); `0135046` (fold: docs only since) | build-ready-with-fixes from six lenses, needs-rework for section 7 from the test-plan audit; folded |
| 2026-12-04 | 1b, fitted to the fold | a reader (the plan against itself and the code, every row traced by hand) and a builder (steps G1 to G3 built in a scratch worktree, 106 mutants, all 50 test files) | two agents; their findings checked inline where they named a file (`common/test-wrappers.sh`, the Swift lines) | Claude Fable 5.2 (agents and fold) | `f73176a` | build-ready-with-fixes from both; folded |
| 2026-12-05 | 2, of section 8.2 (GL0) | correctness and builder (ran the update block in a scratch harness with GL0's settings), platform facts (Steam's files in the wrapper, read under the privacy rules; Valve's branches page), safety and rollback, test plan and the plan against itself | four agents; the main session checked their blockers against the code and the cited plans inline; the fold written by a fifth agent | Claude Fable 5.2 (lenses and fold); Claude Opus 5.5 (main session: synthesis and spot-checks) | `a46d88c` | needs-rework for 8.2 from the test-plan lens (GL2's pass condition cannot occur at STALL 120; no gate on the way back), build-ready-with-fixes from the other three; reworked |
| 2026-12-05 | 2b, fitted to the fold | one reader: every citation opened, the timing run on a simulated clock in a scratch harness, the procedure against itself | one agent; the blocker checked inline by the main session | Claude Fable 5.2 (re-check and fold); Claude Opus 5.5 (main session) | `6b6fa02` | build-ready-with-fixes; folded |
