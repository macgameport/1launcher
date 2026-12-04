# A long game update: the app waits while Steam is moving, and says how far it is

Written 2026-12-04 on `main` at `046599f`. Tracking issue: #17 (the launcher's check for a waiting game update).

> **Status: not checked. Run `check it` before any build.**

Words used below. **The block** is the text between `# >>> update-check` and `# <<< update-check`, which both
launchers hold (Cities: Skylines II: `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`; Surviving Mars:
`surviving-mars-relaunched/launch-relaunched.sh`) and `common/test-launcher-parity.sh` (rule 2) compares.
**The manifest** is Steam's file for the game, `steamapps/appmanifest_<Steam app ID>.acf`. **The download
folder** is `steamapps/downloading/<Steam app ID>`, beside the manifest. **A tick** is one "so far" line of
the wait, every `UPDATE_TICK` seconds (60). **The window** is the start-up progress window,
`common/launch-progress.swift`. **The player's line** is the step line the window shows.

## 0. Asked by James (2026-12-04, at the MacBook, while it updated Cities: Skylines II)

1. "we probably need to add that directive onto the screen when that happens": the message when the app stops
   waiting says what to do next. **Built the same day** (`046599f`), with the "-> 0" of the question. Not part
   of this plan; section 1 describes the code as that commit left it.
2. "the progress bar in launcher just stays at 0.6 despite the download progressing".
3. "yes, go ahead and write the plan and check it".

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
| 11 | Each game's app compiles the window from `common/launch-progress.swift` when setup builds the app, and the launcher is deployed by setup, so an installed Mac gets a change of either by the built-in update or by running setup | `cities-skylines-2/scripts/make-shortcut.sh:128`, `:158`; `surviving-mars-relaunched/make-app.sh:99` to `:124` |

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
| "preallocated 87 files (73487 MB)" at the first start, 0 files at the second | 73,487 MB is 77.06 thousand million bytes: the stage total |
| The manifest's `BytesDownloaded` and `BytesStaged` at every 30 s read, minute 0 to minute 37 | 12 MB and 1113 MB, unchanged: the values of the log's "update started : download 13352032/…, stage 1167509596/…" at 21:34:37 |
| The same two at minute 38 | 64,210 MB and 73,497 MB |
| Free space on the disk | fell from 161 GB to 96 GB between minute 0 and minute 37, by about 1 GB every 30 s, then stood still |
| The phases, from Steam's log | "Downloading, Staging" 21:34:37 to 22:12:15 (37 min 38 s); "Verifying Staged" to 22:13:58 (1 min 43 s for 73,497 MB); "Committing" within the same second; `StateFlags` 4 and the new build in the manifest at minute 39 |
| "Current download rate" lines in Steam's log | 37, one every 61 or 62 s, from 0 to 258 Mbps |
| The manifest after the update | `BytesStaged` equals `BytesToStage` (77,067,439,482), `BytesDownloaded` equals `BytesToDownload` |

### 2.2 The MacBook, 2026-12-04 (through the app, "Update first")

**Config.** The MacBook's install, updated to `v0.4.0` minutes before; the launcher of `v0.4.0`. James signed in
through Steam's sign-in window (the saved sign-in was refused), then chose "Update first". No session reads
anything on that Mac: every value below is from his screenshots and from the output of one command he pasted
(sizes and Steam's counts only).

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

### 2.3 Inferred, not measured

1. **The manifest's two counts are written when an update starts or stops, not while it runs.** Both Macs show
   them standing still for many minutes while data arrived, and on the Studio they equal the "update started"
   line's numbers. That is why the player's line stood at 0.6.
2. **The download folder grows as the update is staged, and ends near the stage total.** Measured: it grew by
   about 15 MB a second on the MacBook, and the Studio's free space fell by the download's size. Inferred:
   that its size at the end is `BytesToStage`, from Steam's "preallocated … 73487 MB" and "Verified 73497 MB".
   Nobody has read the folder's size at the end of an update, or during "Verifying Staged".
3. **`du` counts what is written, not what Steam preallocated.** At 02:44 the folder held 55.7 thousand million
   bytes of a preallocated 77.1, so on APFS under Wine the preallocation does not show as used space.
4. **Not known:** whether Steam's main window comes on screen when the update is started by the launcher with a
   saved sign-in (on the MacBook James had signed in through Steam's window first; on the Studio nobody
   looked); what the manifest and the folder do while Steam first verifies the installed files (the launcher's
   `steam://validate`); and whether a Mac left alone sleeps during an update.

## 3. Target

1. While Steam is moving the update forward, the app keeps waiting, however long it takes, and starts the game
   when the update is in.
2. The player's line shows how far the update is, from a number that moves.
3. When nothing has moved for a set time, the app stops and says what to do.
4. The window stays up as long as the launcher is still reporting.

## 4. Design

### 4.1 The measure: the size of the download folder

In the block, after the `UPDATE_` settings:

```bash
UPD_DL="${MANIFEST%/*}/downloading/949230"    # where Steam stages an update's files (3215050 in Surviving Mars)
update_staged_kb() {   # KB on disk in the download folder; 0 when there is none
  local kb
  kb=$(du -sk "$UPD_DL" 2>/dev/null | cut -f1)
  case "$kb" in ''|*[!0-9]*) kb=0 ;; esac
  echo "$kb"
}
```

`MANIFEST` is set before the block in both launchers (`launch-cs2-dxmt11.sh:362`, `launch-relaunched.sh:107`),
and each test sets it before it sources the block. `du` is called by its plain name, as `sed` and `head` are in
the same block, so that a test can put its own `du` first on `PATH`. `du` does not follow a symbolic link it
meets inside the folder (its default), and the folder's path is never built from anything but `MANIFEST`.

### 4.2 The size in the player's line

`update_size` takes three values and keeps its output form, ", 55.6 of 77.0 GB":

```bash
update_size() {   # <KB in the download folder> <BytesToStage> <BytesStaged> -> ", 55.6 of 77.0 GB", or nothing
  case "$1" in ''|*[!0-9]*) return 0 ;; esac
  case "$2" in ''|*[!0-9]*) return 0 ;; esac
  case "$3" in ''|*[!0-9]*) return 0 ;; esac
  [ "$((10#$2))" = 0 ] && return 0                # Steam gives no total
  [ "$((10#$3))" = "$((10#$2))" ] && return 0     # equal: what an idle manifest keeps from the last update
  local got=$((10#$1 * 1024)) total=$((10#$2))
  [ "$got" -gt "$total" ] && got=$total           # blocks on disk can round up past the total
  echo ", $((got / 1000000000)).$((got / 100000000 % 10)) of $((total / 1000000000)).$((total / 100000000 % 10)) GB"
}
```

At a tick:

```bash
      kb=$(update_staged_kb); total=$(acf_field BytesToStage); staged=$(acf_field BytesStaged)
      size=$(update_size "$kb" "$total" "$staged")
      echo "Still updating the game — $((waited / 60)) min so far (StateFlags $(acf_field StateFlags), $kb KB in the download folder, to stage ${total:-?} bytes)."
      step 4 "Updating the game: $((waited / 60)) min so far${size}…"
```

- **The total is `BytesToStage`**, not `BytesToDownload`: the folder holds staged files, so it is measured
  against what will be staged. With the MacBook's numbers at 02:44:32 the line reads "55.6 of 77.0 GB".
  Steam's own window counts the download (67.3 GB), so the two totals differ; decision GD3 is whether to say
  a per cent instead.
- **The equal rule moves to the stage pair.** Section 2.1's last row: an idle manifest holds `BytesStaged`
  equal to `BytesToStage`. Until Steam has worked out a new update it still holds the last one's totals, and
  then no size is shown, as today.
- **A manifest without the two keys** (none seen: both games' manifests on the Studio hold them) gives no size.
- The comment on `acf_field` ("the three keys used here occur once") is corrected: the keys read are
  `StateFlags`, `buildid`, `TargetBuildID`, `BytesToStage`, `BytesStaged` and `BytesDownloaded`, and
  `BytesDownloaded` and `BytesToDownload` occur a second time, indented deeper, inside a depot's entry
  (the MacBook's output in 2.2 shows them); `head -1` takes the first, which is the app's.

### 4.3 The wait: no limit while something moves, a limit on standing still

```bash
UPDATE_STALL="${CS2_UPDATE_STALL:-1800}"     # give up when nothing has moved for this long
UPDATE_TIMEOUT="${CS2_UPDATE_TIMEOUT:-0}"    # give up after this long in all; 0 = no such limit
case "$UPDATE_STALL" in ''|*[!0-9]*) UPDATE_STALL=1800 ;; esac
case "$UPDATE_TIMEOUT" in ''|*[!0-9]*) UPDATE_TIMEOUT=0 ;; esac
```

In `apply_game_update`, with `moved`, `mark` and `seen` added to its locals:

```bash
  seen="$(update_staged_kb) $(acf_field StateFlags) $(acf_field BytesDownloaded) $(acf_field BytesStaged)"
  "$WINE" "$STEAM" "steam://validate/949230" >/dev/null 2>&1 & disown
  while [ "$UPDATE_TIMEOUT" = 0 ] || [ "$waited" -lt "$UPDATE_TIMEOUT" ]; do
    sleep "$UPDATE_POLL"; waited=$((waited + UPDATE_POLL))
    update_pending; rc=$?
    if [ "$rc" = 1 ]; then echo "Game updated to build $UPD_FROM."; step 4 "The game is updated…"; return 0; fi
    steam_exe_up || die "Steam exited while updating the game. Start the game again and choose Update first."
    if [ $((waited - last)) -ge "$UPDATE_TICK" ]; then
      last=$waited
      kb=$(update_staged_kb); total=$(acf_field BytesToStage); staged=$(acf_field BytesStaged)
      mark="$kb $(acf_field StateFlags) $(acf_field BytesDownloaded) $staged"
      if [ "$mark" != "$seen" ]; then seen=$mark; moved=$waited; fi
      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "<the words of 4.4, standing still>"
      size=$(update_size "$kb" "$total" "$staged")
      echo "Still updating the game — …"; step 4 "Updating the game: …"      # as in 4.2
    fi
  done
  die "<the words of 4.4, the limit in all>"
```

- **What counts as moving:** a change, between two ticks, in the folder's size in KB or in the manifest's
  `StateFlags`, `BytesDownloaded` or `BytesStaged`. Steam's `content_log.txt` is not used: it grows by a rate
  line every minute even at 0 Mbps (2.1), so it shows that Steam is alive, not that the update moves.
- **The limit on standing still is 30 minutes** (GD2). It must be longer than the longest phase in which
  nothing in the mark changes. Measured: "Verifying Staged" took 1 min 43 s for 73,497 MB on the Studio.
  Not measured: Steam's first pass over the installed files after `steam://validate`. At the Studio's rate
  (about 700 MB a second) 80 GB is two minutes; a disk that reads 45 MB a second needs 30. On a slower disk
  the app stops with 4.4's words while Steam goes on, which is what happens today at 60 minutes.
- **No limit in all** unless `CS2_UPDATE_TIMEOUT` (`SM_UPDATE_TIMEOUT`) sets one (GD1). A 67 GB update at
  10 Mbps takes 15 hours; a limit that ends a moving update is the fault this plan removes. The setting stays
  so that tests can bound a case, and for anyone who wants a limit.
- `waited` counts the seconds slept, as today: time the Mac spends asleep does not count toward either limit.
- The check for standing still is made at ticks only, so it fires at the first tick at or after the limit.

### 4.4 The words (GD7: James reads them before they are built)

Standing still:

> The game update has not moved for 30 minutes, so Cities: Skylines II will not start this time. Steam is still
> open: its window shows what it is waiting for. When Cities: Skylines II shows a Play button in Steam's
> library, quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app.

The limit in all (reached only when someone set one), as built in `046599f`:

> The game update is not finished after N minutes, so Cities: Skylines II will not start this time. Steam is
> still updating it: leave Steam open. When Cities: Skylines II shows a Play button in Steam's library, quit
> Steam (in Steam's menu, Steam > Exit), then start the game again from its app.

The number in the first is `$((UPDATE_STALL / 60))`. Surviving Mars's copies carry its name. **Both messages
send the player to Steam's window, and section 2.3 (4) says nobody knows whether that window is on screen in
every case.** Probe G0 (section 6) looks. If it is not, the launcher forwards `steam://open/downloads` to the
running Steam just before either message, which is what G0 also tries; if that does not bring the window up
either, the words are changed before they are built, and this plan is checked again for that part.

### 4.5 The window stays up while the launcher reports

The rule `if sinceStart >= 5400 { return false }` goes, with its parameter: `staysUp` and `--decide` lose
"seconds since start", so `--decide` takes `<log> <since grew> <since final, or -1> <parent 1|0>`. What still
closes the window: an `ERROR:` line, 5 s after the final step, 900 s without a new line in the log, a shim that
has gone, and the player's click on its close button. During an update the launcher writes a line every tick,
so the 900 s rule does not fire while the wait is alive; when the launcher stops with `die` the `ERROR:` line
closes the window, and when the launcher is gone without a word the 900 s rule does. The comment above
`staysUp` is rewritten to say this, and the header's sentence about the 60 minutes is corrected.

### 4.6 The sentence about time (GD4)

The question's "Updating takes several minutes." and the first line's "This can take several minutes…" were
written from one update of 5.1 GB (6.5 minutes). The measured range is now 6.5 to about 60 minutes. Proposed,
the same in both games, which removes one kept difference from the parity list (the list then holds 13 lines):

- the question: "Updating can take from a few minutes to over an hour."
- the first line: "Updating the game. A large update can take over an hour…"

### 4.7 What does not change

How an update is found (`update_pending`), the question's buttons and its two-minute limit, `steam://validate`,
the patches applied again afterwards, the game starting by itself after the update (GD6), the window's bar
(GD5), and what `die` does to Steam (nothing).

## 5. Not in this plan

- **The phase in words** ("Checking the downloaded files…"). Steam's `content_log.txt` names the phases, but
  reading it ties the launcher to the wording of a log Steam can change with any client update.
- **Keeping the Mac awake during an update.** Not known to be needed (2.3 (4)). GL1 notes what the Mac did; a
  finding becomes its own issue.
- **The bar as a measure of the update** (GD5).
- **An update Steam begins by itself** during a sign-in, outside the launcher's question (2.1). The launcher's
  check finds it at the next start, as it did on both Macs.
- **A first install of a game.** The installers do not wait for Steam's download; the guides do that part.

## 6. Steps

| Step | What | Files |
|---|---|---|
| G0 | **Probe, on James's word, at the Studio, no other Steam of the account running, the game not running.** Start the Cities: Skylines II wrapper's Steam as the launcher does (`-silent`, saved sign-in), forward `steam://validate/949230`, and every 10 s until `StateFlags` is 4 again record: the folder's size, the mark's three manifest values, the count and sizes of Steam's windows (`winid`, no capture looked at), and the last "App update changed" phase in Steam's log. Then forward `steam://open/downloads` and list the windows again. Stop Steam with `-shutdown`, run `repatch.sh`, and `boot-verify.sh`. It answers 2.3 (4)'s first two questions and decides 4.4's last paragraph. The validate fetches the patched files again, which is what every update through the launcher does | a script in `<workspace>/long-game-updates/`, its output beside it; the result in this plan |
| G1 | 4.1 and 4.2 in both launchers' blocks | the two launchers |
| G2 | 4.3 and 4.4 in both blocks | the two launchers |
| G3 | 4.6, if GD4 says so, in both blocks; the parity list and its count | the two launchers, `common/test-launcher-parity.sh` |
| G4 | 4.5 | `common/launch-progress.swift`, `common/test-launch-progress.sh` |
| G5 | The tests of section 7, each mutant applied and seen red, then every test file | the two `test-update-check.sh`, `common/test-launcher-parity.sh`, `common/test-launch-progress.sh` |
| G6 | The record: `CHANGELOG.md` under Unreleased (the bold first sentence says what a player notices); `cities-skylines-2/GOTCHAS.md` (the manifest's counts are checkpoints; measure the folder); a row in `cities-skylines-2/EXPERIMENTS.md`'s register, by that file's conventions, for 2.3 (1) and (2), and row C74's status after GL1; the header comments of both tests; this plan's as-built note | those files |
| G7 | At the release that carries it, not before: `cities-skylines-2/INSTALL.md`, "After a game update" ("several minutes; it shows progress"), and the 60 minutes in `docs/plans/launch-experience.md`'s as-built note | those files |

G1 to G6 are committed to `main`. The release is a third-number one (a fix: nothing is asked of a player).

## 7. Tests

Both `test-update-check.sh` files get the same cases (the Surviving Mars one with its own numbers and names).
A fake `du` first on `PATH` prints the number in a file the case names, so a case can make the folder grow.

| ID | Case | Passes when | The mutant that must turn it red |
|---|---|---|---|
| GT1 | The size comes from the folder: fake `du` says 54391316, the manifest holds `BytesToStage` 77067439482, `BytesStaged` 7967037004, `BytesDownloaded` 640342208 of 67329044880 | the player's line is "Updating the game: 0 min so far, 55.6 of 77.0 GB…", and no line holds "0.6 of 67.3" | the tick reads `BytesDownloaded` and `BytesToDownload` again |
| GT2 | The real `du`, no fake: a file of 2048 KB written into `downloading/<id>` beside the fixture manifest | the log line holds a KB number from 2048 to 2200 | `update_staged_kb` measures the manifest's folder instead of `downloading/<id>` |
| GT3 | No download folder | the log line says "0 KB in the download folder", no error text, and the size is "0.0 of 77.0 GB" | `update_staged_kb` without its fallback to 0 |
| GT4 | `BytesStaged` equal to `BytesToStage`; and `BytesToStage` 0; and the key absent | no " GB" in the player's line | the equal rule removed; the zero rule removed (today's mutant 4) |
| GT5 | The folder bigger than the total (fake `du` 80000000) | "77.0 of 77.0 GB" | the cap removed |
| GT6 | Standing still: the mark never changes, `UPDATE_STALL` 2, tick 1, no limit in all | `DIE` with "has not moved for 0 minutes", the title twice, "Steam > Exit", "start the game again from its app"; no patches applied | the stall check removed (the case then runs to the test's own limit and fails) |
| GT7 | Moving: the fake `du` number rises every second for 6 s, `UPDATE_STALL` 2, the limit in all 8 | `DIE` with "is not finished after", and no "has not moved" | the folder's size left out of the mark |
| GT8 | No limit in all: `UPDATE_TIMEOUT` unset in the case, the folder grows for 5 s, Steam finishes at 6 s, `UPDATE_STALL` 3 | "Game updated to build", patches applied (Cities: Skylines II) | the default limit put back to 3600 is not caught by this case, so also a source gate: the block holds `UPDATE_TIMEOUT="${CS2_UPDATE_TIMEOUT:-0}"`; mutant: the loop's `[ "$UPDATE_TIMEOUT" = 0 ] ||` removed (the case then ends at once with the limit's message) |
| GT9 | A limit in all still works: today's case 8 (`UPDATE_TIMEOUT` 3) with the folder growing | `DIE` with "is not finished after 0 minutes" | today's mutant 9 of the Cities: Skylines II test (8 of Surviving Mars's) |
| GT10 | A setting that is no number: `CS2_UPDATE_STALL=abc`, `CS2_UPDATE_TIMEOUT=abc` | the case behaves as with the defaults for 3 s and prints no shell error | the two `case` lines removed |
| GT11 | Parity: the two blocks differ only in the listed lines, and the list's count is right | rule 2 of `common/test-launcher-parity.sh` | its mutants 2 and 3, as today |
| GT12 | The window: `--decide` with a step in progress, a log that grew 10 s ago, parent alive | "show" (there is no "since start" to give) | the 5400 rule put back with its parameter: the case's four values are then a usage error |
| GT13 | The window still closes: 900 s of silence; `ERROR:`; 5 s after the final step; the parent gone | "close" in each | today's mutants 6, 7, 8 and 10; mutant 9 is retired with the rule it removed |

Every case caps its own run (the tests set a limit in all of 15 s where the case does not set one), so a
mutant that never finishes fails and does not hang. After G5: every test file in `common/`,
`cities-skylines-2/scripts/`, `surviving-mars-relaunched/tools/` and `surviving-mars-relaunched/scripts/`.

## 8. Live steps (on James's word)

| ID | What | Passes when |
|---|---|---|
| G0 | The probe of section 6 | its table is in this plan, and 4.4's last paragraph is settled one way |
| GL1 | The next real game update of either game, on either Mac, set up from the commit that holds G1 to G4: start from the app, choose "Update first", leave it | the log's tick lines show a KB number that rises between ticks; the player's line shows a size that rises (seen once by a person); the game starts by itself after the update, with the fixes applied (Cities: Skylines II: "Patches ensured"); if the update takes more than 60 minutes, the wait goes on past them. Also noted, pass or not: whether the Mac slept, and the size the folder had at the last tick against `BytesToStage` |

Nothing can bring a real update on demand, so GL1 waits for one. Until then the change rests on the fixtures
made from section 2's numbers.

## 9. Exit criteria

1. G0's result is recorded here before G2 is built.
2. GT1 to GT13 pass; each mutant named in section 7 was applied to the real source and seen red, then put back.
3. Every test file passes on the commit.
4. `common/test-launcher-parity.sh` passes with its list's count stated in the commit.
5. The words of 4.4 and 4.6 are the ones James read.
6. The as-built note names the commits, what differs from this plan, and the files to verify against.
7. Issue #17 carries a line on what was built, and stays open until GL1 has passed.
8. G7's guide change is made with the release, not before.

## 10. Rollback

`git revert` of the commits of G1 to G4, then every test file. On an installed Mac the launcher and the window
come from setup or the built-in update, so a release that carried this is put right by a successor release; no
file of a game, a wrapper or a save is touched by this change, and nothing is migrated.

## 11. Decisions for James

| ID | Question | Recommended | Other answers |
|---|---|---|---|
| GD1 | A limit on the whole wait? | None while something moves; the setting stays for anyone who wants one | 24 hours; keep 60 minutes |
| GD2 | How long may nothing move before the app stops? | 30 minutes | 15; 60 |
| GD3 | The size in the player's line | "55.6 of 77.0 GB", measured against what Steam will stage | "about 72 % done"; minutes only |
| GD4 | The sentence about time in the question and the first line | 4.6's two sentences, the same in both games | leave them |
| GD5 | Should the window's bar show how far the update is? | No: it shows the step, and the line beside it carries the size | yes, in a later plan |
| GD6 | After an update of any length, start the game by itself? | Yes, as today | ask first when the update took more than some minutes |
| GD7 | The words of 4.4 | as drafted, after G0 | his own |

## Review log

Key paths: `cities-skylines-2/launchers/launch-cs2-dxmt11.sh`, `surviving-mars-relaunched/launch-relaunched.sh`,
`cities-skylines-2/scripts/test-update-check.sh`, `surviving-mars-relaunched/tools/test-update-check.sh`,
`common/test-launcher-parity.sh`, `common/launch-progress.swift`, `common/test-launch-progress.sh`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
