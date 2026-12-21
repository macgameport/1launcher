# Surviving Mars on Wine 11: two routes for DirectX 12, and the probes that choose

**Triple-checked 2026-12-10 — build-ready-with-fixes for S0b and V1, fixes folded; later probes follow their results; D16 to D19 decided on 2026-12-11 (James: "Yes"): S0b runs the next time he is at the Studio, after the MacBook is shut down and the Trash emptied; S0b PASSED on 2026-12-19 (its result is under "S0's result"); V1 ran the same day and route 2 FAILS at it: the game asks for Shader Model 6.6 (its result is under V1).** The plan was reworked on 2026-12-10 and checked the same day: three lenses, a fold, and a fitted re-check of that fold, whose fixes are folded and covered by the tests of 1.6a. No clone is made or started until James has given his word for S0b. S0 ran on 2026-12-10 and failed: a clone's Steam uploads the account files to Steam Cloud although its game manifest is moved out ("S0's result", C95). Asked whether to rework the plan around Steam's offline mode, with the copy keeping its install record, James said the same day: "Yes, rework it". The rework: a clone runs only inside a network box of macOS's, which is the guarantee, with its Steam in offline mode and the game's manifest left in place, which is what should make Steam and a save usable there (rule 5, 1.6a, probe S0b). The box is measured for a Wine program on both engines (`probe-d3d12/box/RESULT.md`), and the scripts that hold a clone in it are built and tested on fakes (1.6a); Steam and the game inside it, and offline mode, are not. D16 to D19 are open.

**Status: Triple-checked 2026-12-10 — build-ready-with-fixes for S0b and V1, fixes folded; later probes follow their results; D16 to D19 decided on 2026-12-11 (James: "Yes"): S0b runs the next time he is at the Studio, after the MacBook is shut down and the Trash emptied; S0b PASSED on 2026-12-19 (its result is under "S0's result"); V1 ran the same day and route 2 FAILS at it: the game asks for Shader Model 6.6 (its result is under V1).** The three lenses (a builder that typed the scripts in and ran them, a safety lens and a consistency lens) read the rework at `180bb7e`; what they found and where each finding went is at the foot ("Review corrections (check of 2026-12-10)"). One fresh agent then re-checked the fold at `58efe00` and called S0b and V1 build-ready-with-fixes with no blocker; its twelve findings and where each went are in "Fitted re-check of the fold (2026-12-10)" there. The verdict is for S0b and V1 as written; what an offline Steam does in the box is still a hypothesis that S0b measures. What was checked before the rework is history, not a verdict on this text: the plan of 2026-11-30 had its pass 1 and the fitted re-check 1b that day, and on 2026-12-05 a pass 2 of three lenses, a fold and a fitted re-check of that fold (a reader and a builder), which called S0 and V1 build-ready-with-fixes. Those passes read rules 1, 4 to 8, S0 and V1 as they were before the rework. Their findings, and where each was folded, are at the foot ("Review corrections", "Second-pass re-check", "Fitted re-check of the fold"); what the rework changed is in "Rework of 2026-12-10" there.
**2026-12-19: M1 and M2 ran (their results are under each) and D20 is decided. Probes CX1 and CX2 (option B of D20: an engine built from CrossOver 26.3's Wine source, and the game on it) are in section 4, after M2's results: check-it'd 2026-12-19 — build-ready-with-fixes (pass 2, fitted re-check folded), for CX1 and CX2 only; the verdict above does not cover them. Four lenses read them at `89acf1b`; what they found and where each finding went is "Review corrections (check of 2026-12-19, CX1 and CX2)" at the foot. One fresh agent then re-checked that fold at `9a71ca9` against the run folders and called CX1 and CX2 build-ready-with-fixes with no blocker; its nine findings and where each went are in "Fitted re-check of the fold (2026-12-19)" there. D21 to D27 are open (D27 was added by the check). Nothing of CX1 or CX2 runs before James's word on D21 to D27.** **2026-12-19, later: D21 to D25 and D27 answered as recommended (James: "Yes, start CX1"); CX1 started; D26 open.** **2026-12-20: CX2 PASSED** (the menu drawn and a colony loaded on CrossOver 26.3's Wine 11.0 with D3DMetal 3.0, the cloud unchanged; the engine's user-name hack patched out first; the judge's J7 fixed for a run over midnight and the run judged again on James's word, "Fix judge, re-judge"): route 1 by option B is alive, and nothing is built from it before James decides what follows ("CX2's verdict", section 4). **2026-12-20, later: CX3 ran: the picture on Wine 11.0 is the same as on Wine 10 (PASS; James, of the three pairs: "they all look the same"); CX3b the same night: with no window capture Wine 11.0 ran at about 180 FPS and did not hold at 60, so the hold came from the sampler's captures; the wait with Steam up after a game is one minute from then on (James: "Cut the wait to one minute"); its number is Void by its own rule and, read anyway, shows the same GPU cost per frame and a hold at 60 FPS on Wine 11.0 that is not explained ("CX3's verdict", section 4).**
Here "build" means running the probes of section 4: this is an investigation, not a plan to build code from.
Drafted 2026-11-30 by an agent on James's question of that day, from the repo, the two workspaces and the
three wrappers of the Studio, read only: nothing was opened, no Wine, Steam or game was started, nothing was
built, and nothing was fetched but pages and source files read through `gh api`. It gathers what is known,
names the probes that must run first, and outlines what a build would be; that build gets its own checked
plan. At drafting no probe had run. Each probe runs on James's word. refs #21. Commits go to `main` (CLAUDE.md,
"Branches: only when required"). What the check found and where each finding went is at the foot ("Review
corrections").

Words used below. **The Wine 10 engine** is the Sikarugir Wine 10 with D3DMetal 3.0 in the game's wrapper.
**The 11.16 engine** is the self-built Wine 11.16 with DXMT in the wrapper of Cities: Skylines II. **The
table** is `macdrv_functions`, the list of function pointers winemac exports for DXMT and D3DMetal. **The
record** is what the table's `get_win_data` returns for a window. **A scratch wrapper** is an APFS clone of a
wrapper, kept in the Surviving Mars workspace and never in `~/Applications`; there are two, **the Wine 11
clone** (`scratch-w11.app`) and **the Wine 10 clone** (`scratch-w10.app`). **A probe engine** is an APFS clone
of an engine folder, kept beside them. **The box** is macOS's `sandbox-exec` with the profile
`probe-d3d12/box/net.sb`, which denies every outbound IP connection but those to localhost, and the opening of
another app through macOS; **boxed** says a process runs inside it (1.6a). `<cs2-workspace>` and `<sm-workspace>` are the two workspaces
(`bash common/paths.sh` prints them as `CS2_WORK` and `SM_WORK`); `<sm-state>` is the game's state folder
(`SM_STATE`). Line numbers in the repo were read at `00b289d`, held at `9124ad1`, and were read again at
`7aa8e2f` for the fold of 2026-12-05 (the launcher's had moved and are corrected throughout).

**Sources that are gone.** `<cs2-workspace>/build-1116/`, `build-1116-unify/` and `dxmt-v080/` went to the Trash
on 2026-12-03, and with them the C83 logs of 1.2 (`probe-logs/`, `ntdll-variants/`), `engine-configure.log` and
the MoltenVK extension list of 1.4, and the source trees that 1.3, 1.4, 1.5 and M1 cite. A cite into one of
them below is a record of what was read on 2026-11-30, not a file a builder can open. What can be read again:
the stock Wine 11.16 source in `<sm-workspace>/probe-d3d12/build/wine-11.16/` (the rebuild of 2026-12-05, D14)
and at `wine-mirror/wine`, tag `wine-11.16`, through `gh api`; the patched winemac from the `.patch` files in
`cities-skylines-2/scripts/`; DXMT v0.80 from the remotes of its repository. `cities-skylines-2/EXPERIMENTS.md`,
C83, cites the same folder in its evidence column; that is a matter for that file.

**What `build/` holds** (listed 2026-12-05): `wine-11.16/`, the stock source; `wine-11.16-dxmt/`, that source
with the build script's two patches (`cities-skylines-2/scripts/build-engine-1116.sh:96`, `:103`);
`wine-1116-build/`, compiled from the patched source (`:115`, `:123`); and `engine-1116/`, the assembled engine,
with DXMT's `dxgi.dll` and `d3d11.dll` copied in (`:153-156`). The two patches touch only `dlls/winemac.drv` and
`dlls/win32u`, so the four DLLs V1 takes from `wine-1116-build/` are Wine's own. `build/engine-1116/` is never
V1's source.

## 0. Decided already

| # | Decision | Source |
|---|---|---|
| 1 | Probes first, then a plan to build, and that plan is checked before any code | James, 2026-11-30; `.claude/rules/shared.md`, "Checked-plan gate" |
| 2 | Each probe runs in a scratch wrapper outside `~/Applications`, on James's word | James, 2026-11-30; the precedent is `docs/plans/workers-and-resources.md` 4a |
| 3 | One Steam on the account at a time, across all wrappers and Macs. A boxed clone's Steam reaches no server; whether it then counts as one is rule 1's and D18's matter, after S0b | `surviving-mars-relaunched/README.md:63-65` |
| 4 | No file of Apple's or CodeWeavers' goes into this repository | `surviving-mars-relaunched/README.md:70-73` |
| 5 | After S0's failure the plan is reworked around Steam's offline mode, the copy keeping its install record | James, 2026-12-10: "Yes, rework it". The box was not put to him in detail (D16) |

## 1. What is known

### 1.1 Today's stack

- The game is DirectX 12 only: `Mars.exe` loads `d3d12.dll` and has no D3D11 or Vulkan path
  (`README.md:109-110`; `launch-relaunched.sh:4`). DXMT is D3D11 only.
- It runs in its own wrapper on the Wine 10 engine. The engine's `version` file reads `wine sikarugir 10.0
  (revision 2 D3DMetal-v2.1)`, and its `D3DMetal.framework` says 3.0 (read 2026-11-30, `plutil`). D3DMetal 2.1
  blacks out the map when a landscaping project exists, and the launcher refuses to start on it
  (`README.md:111-113`; `launch-relaunched.sh:193-199`).
- Cities: Skylines II runs on the 11.16 engine (`version`: `wine stock 11.16 + DXMT (self-built)`).
- The game folder, read 2026-11-30: `Mars.exe`, its own `D3D12Core.dll` and `d3d12SDKLayers.dll` (the
  DirectX Agility SDK; the launcher's header says the program exports `D3D12SDKVersion 618`,
  `launch-relaunched.sh:4`), `dxcompiler.dll`, `dxil.dll`, `libxess.dll`, `nvngx_dlss.dll`. 10 GB, build
  25579348.
- D3DMetal is x86_64 only, and the README says macOS 28 will not run it (`README.md:54-55`, `:151`; #21). The
  arm64 plan for Cities: Skylines II has no place for this game (#21).

### 1.2 The attempt of 2026-11-07 (C83), read again with its logs

Source: `cities-skylines-2/EXPERIMENTS.md:1051` (C83), `tools/archive/wine11/README.md`, and the logs C83
names. The probe logs were, on 2026-11-30, in `<cs2-workspace>/build-1116-unify/probe-logs/` (in the Trash
since 2026-12-03, "Sources that are gone" above): seven launcher logs
(2026-11-07 16:23 to 17:00, the last being `probe-7`) and three Steam error logs. The game's own run logs
are in `<sm-state>/runs/`, `launch-20261107-*.log`.

| Step | What was measured | Where |
|---|---|---|
| 1 | D3DMetal's four DLLs import `ntdll.__wine_unix_call`. On the 11.16 engine the game aborts: `Call ... to unimplemented function ntdll.dll.__wine_unix_call`, then `"dxgi.dll" failed to initialize` | `runs/launch-20261107-162229.log`; still true of the installed pieces: `strings` on the wrapper's `d3d12.dll`, `dxgi.dll`, `d3d11.dll` and `atidxx64.dll` shows `__wine_unix_call` and `ntdll.dll` in each (read 2026-11-30) |
| 2 | With that export put back into a rebuilt ntdll, Steam crashed at start. Same tree rebuilt without the patch: Steam signed in | C83 (2); `probe-logs/steam-A-daily-ntdll.err`, `steam-B.err`, `steam-C.err`; the two ntdll builds and the patch are in `<cs2-workspace>/build-1116-unify/ntdll-variants/` |
| 3 | A side DLL, `d3dmu.dll`, supplies the function, and the four DLLs' import is renamed to it. Without a prefix update the game could not find it (`Library d3dmu.dll ... not found`); after one controlled `wineboot -u` D3DMetal loaded | `runs/launch-20261107-165250.log`; `tools/archive/wine11/d3dmu.c`, `d3dmu.def`, `pe_patch.py` |
| 4 | Steam crashed whenever D3DMetal ran inside its processes. With Steam on the DXMT engine and the game on the D3DMetal one, Steam signed in | C83 (3); `launch-relaunched.sh:102-106` (`SM_STEAM_ENGINE`) |
| 5 | The game then died: `Unhandled page fault on read access to 0000000000000000 at address 00007FF80F5771E3`, and no debugger started (`Couldn't start debugger L"false"`) | `runs/launch-20261107-165928.log`, three lines in all |

The same evening's next run, `launch-20261107-170701.log`, is the game on the Wine 10 engine again: it shows
D3DMetal 3.0's own log lines and MoltenVK 1.2.10 starting. It is the picture of a good start, to compare with.

**What is gone.** The engine of steps 3 to 5 (the 11.16 engine with D3DMetal 3.0 and `d3dmu.dll` in it) is not
on this Mac: no `d3dmu.dll` exists in either workspace (searched to depth 6), and the three standalone
engines in `<sm-workspace>/engine/` are all Wine 10. The branch of `make-engine.sh` that built it is in the
private history only (`tools/archive/wine11/README.md:14-17`). The CrossOver 26.2 it took D3DMetal from is in
the Trash since 2026-11-26; the pieces now come from Gcenx's page (`tools/fetch-d3dmetal.sh`).

### 1.3 The table and the record: read on 2026-11-30, and C83's likely cause needs rewording

C83 says the likely cause is that D3DMetal reads the record "with CrossOver's layout, and ours is
`dxmt_macdrv_win_data`". Both sides were read.

**Ours.** The source the installed 11.16 engine was built from, as read on 2026-11-30 (the tree is in the Trash
since 2026-12-03): `<cs2-workspace>/build-1116/wine-11.16-dxmt/dlls/winemac.drv/macdrv_main.c`. It is
`cities-skylines-2/scripts/wineandaqua-dxmt.patch` with the later winemac patches on top, two of which
(`winemac-crossprocess-dxmt-glue.patch`, `winemac-crossprocess-remote-layer.patch`) add to this file. They
add an exported function beside the table (`dxmt_acquire_remote_layer`, `:786-893`) and leave the table and
`my_get_win_data` as the base patch wrote them. The tree in `build-1116-unify/` is the base patch alone.

**CrossOver's.** `dlls/winemac.drv/d3dmetal.c` of CrossOver 26.3.0's Wine (11.0), read through `gh api` from
`rolling7ho/winecx` at the tag `winecx-26.3.0`: an annotated tag, object `9a84b42`, that names the commit
`40c0950`. That is a third party's mirror; its commit message says it was imported from
`crossover-sources-26.3.0.tar.gz`. **Not verified against CodeWeavers' own archive**, and it is 26.3.0, not
the 26.2 that C83 used. No copy of CrossOver's source is on this Mac (the workspaces searched by name to
depth 4; `<cs2-workspace>/build-1116/win-cw/` holds two winemac builds of another person's DXMT work, not
CrossOver's source). The official place is `https://www.codeweavers.com/crossover/source`, which today links
one archive, `https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz`
(149,054,023 bytes by its HTTP header; `crossover-sources-26.2.0.tar.gz` answers too, 149,047,436 bytes).
Probe M0 reads it.

| | Ours (the built tree's `macdrv_main.c`) | CrossOver 26.3.0 (the mirror's `d3dmetal.c`) |
|---|---|---|
| The record's layout | `struct dxmt_macdrv_win_data`, asserted at 120 bytes (`:658-679`) | `struct d3dmetal_macdrv_win_data`, asserted at 120 bytes, **the same fields in the same order** (`:69-90`) |
| What `get_win_data` fills in | `client_cocoa_view` and `padding[0]` only; every other field is zero from `calloc` (`:716-719`) | `hwnd`, `cocoa_window`, `client_cocoa_view`, the three rectangles, `pixel_format`, `drag_event`, the six flags, `padding[0]` (`:131-151`) |
| The table | 10 entries, asserted at 80 bytes (`:643-656`). Measured on the installed engine: the symbol after `_macdrv_functions` in `winemac.so` is 0x50 bytes on (`nm -n`, 2026-11-30) | 24 entries, asserted at 192 bytes: the same ten, then five registry calls, two monitor calls and seven window calls, the fourteen declared `WINAPI` (`:39-66`) |
| The tenth entry, `on_main_thread` | `NULL` (`:907`) | a real function (`:203-207`, `:408`) |

So, as read:
- **The record's layout is not the difference.** The two structs are the same 120 bytes.
- **Three other differences are.** The record arrives mostly empty (a null `cocoa_window` and a null `hwnd`
  among them). The table is 112 bytes shorter than D3DMetal may read, and what lies past its end in our
  `winemac.so` is another variable (`__wine_dbch_cursor`). Its tenth entry is null.
- Which of the three the game hit is not known. **The mostly empty record is the likelier, by inference:**
  the fault line is a read of address 0 by code at `00007FF8...`, where an x86_64 process has the system's
  shared libraries. A call through the null tenth entry, or through whatever lies past the table, would
  fault at the called address instead, not inside a system library reading 0. A null `cocoa_window` handed
  to macOS code fits what was logged. None of this is measured.
- **Measured 2026-11-30 by M0a (C92): none of the three is met on D3DMetal's Wine-side path.** Its one library
  (`libd3dshared.dylib`; the four `.so` halves are symlinks to it) calls table entries 0x00, 0x08, 0x10, 0x20,
  0x30 and 0x38 only, and reads one field of the record, `client_cocoa_view` at 0x18, which ours fills. The
  bullet above is kept as it was written; see section 4's results of M0a and M0.
- CrossOver's comment says D3DMetal and DXMT use the same call order through the table (`d3dmetal.c:107-111`),
  and DXMT v0.80 reads only entries of the first ten and `client_cocoa_view`
  (`<cs2-workspace>/dxmt-v080/src/winemetal/unix/winemetal_unix.c:1563-1638`). So a table that is CrossOver's
  24 entries would still serve DXMT, on this reading.
- The 14 extra entries are not all plain: the five registry ones call back into the Windows side
  (`KeUserDispatchCallback`, `d3dmetal.c:210-308`), so they need their counterparts in winemac's Windows half.
- Steam's crash of step 4 may be the same fault, since D3DMetal in Steam's processes goes through the same
  table. Not measured.
- **Where D3DMetal reads the table.** Five of D3DMetal's files hold the string `macdrv_functions`, once
  each (`grep -a -c`, 2026-11-30): the engine's `lib/external/libd3dshared.dylib` (95,952 bytes) and the four
  unix halves in `lib/wine/x86_64-unix/`, `atidxx64.so`, `d3d11.so`, `d3d12.so` and `dxgi.so`. The
  framework's own binary does not. In `libd3dshared.dylib` the symbol is fetched with `dlsym` in a function
  `GetMacDRVFunctions()`, which has one call site there (the check's reading, measured again in pass 1b).
  The disassembly of the five would show which table offsets the installed D3DMetal itself calls. Probe M0a
  reads them.
- The Wine 10 engine's `winemac.so` exports `_macdrv_functions`; its size there was not measured.

### 1.4 What the engines on this Mac carry (read 2026-11-30)

| | The Wine 10 engine (game's wrapper) | The 11.16 engine (Cities: Skylines II's wrapper) | Porting Kit's Wine 11.0 (the Windows Steam's wrapper; the engine the installer of Cities: Skylines II pins, `cities-skylines-2/scripts/install.sh:36-38`) |
|---|---|---|---|
| `lib/libMoltenVK.dylib` | yes, x86_64, 8,096,560 bytes, 1.2.10 | the same size and version | the same size and version |
| `Contents/Frameworks/libMoltenVK.dylib` in the wrapper | yes, 8,096,560 bytes | yes | yes |
| `winevulkan.so`, `winevulkan.dll`, `vulkan-1.dll` | yes | yes | yes |
| `d3d12.dll` | D3DMetal's (114,688 bytes) | Wine's own, 742,528 bytes, the size the tree read on 2026-11-30 gave (the rebuild's is 746,624; see below); it holds vkd3d strings | 90,112 bytes; what it is was not established |
| `dxgi.dll` | D3DMetal's | DXMT's | DXMT's |
| `d3d11.dll` | D3DMetal's | DXMT's, 5,304,320 bytes; it needs DXMT's own adapter interface (`IMTLDXGIAdapter`: 4 hits in `strings`, and 0 in the stock `dxgi.dll`), which Wine's `dxgi.dll` does not have | DXMT's |
| `wined3d.dll` | yes, 2,846,720 bytes | yes, with vkd3d-shader in it | yes |
| `share/wine/mono` | yes | yes | not checked |
| vkd3d | none seen | 2.0, bundled (`<cs2-workspace>/build-1116-unify/wine-11.16/libs/vkd3d/config.h:3`) | not established |

- MoltenVK was found at configure time of the 11.16 build (`<cs2-workspace>/build-1116-unify/engine-configure.log:283`,
  read 2026-11-30; in the Trash now. The rebuild's own log is `probe-d3d12/build/engine-configure.log`).
- **Wine's own DLLs for 11.16 exist, built and unused, in the rebuild of 2026-12-05 (D14):**
  `<sm-workspace>/probe-d3d12/build/wine-1116-build/dlls/<name>/x86_64-windows/`. That tree is compiled from
  `build/wine-11.16-dxmt/`, the stock source with the build script's two patches, which touch only
  `dlls/winemac.drv` and `dlls/win32u`: so these DLLs are Wine's own. `build/engine-1116/` beside it is the
  assembled engine with DXMT's `dxgi.dll` and `d3d11.dll` copied in, and is never V1's source ("Sources that are
  gone"). Measured that day: `dxgi.dll` 1,868,043 bytes, `d3d11.dll` 4,597,174, `d3d10.dll` 1,725,690,
  `d3d12.dll` 746,624, and `strings | grep -c IMTLDXGIAdapter` gives 0 in each of the four (the DXMT ones in the
  11.16 engine, in the wrapper of Cities: Skylines II: `dxgi.dll` 20, `d3d11.dll` 4). The engine carries DXMT's
  `dxgi.dll` and `d3d11.dll` in their place.
- **A stock DLL is known by its origin, never by its size.** The build path is compiled into the DLLs, so the
  same source built at another path gives other sizes: the tree that went to the Trash on 2026-12-03 gave
  other sizes for all four than the rebuild does, and the installed engine's own `d3d12.dll` (742,528 bytes) is
  the same source as the rebuild's 746,624. The test is the `IMTLDXGIAdapter` count above, and `cmp` against
  the file in the build tree.
- **Which MoltenVK a process loads.** Wine opens `libMoltenVK.dylib` by its leaf name
  (`dlls/win32u/vulkan.c:3070`), and the launcher's library path puts the wrapper's `Contents/Frameworks`
  before the engine's `lib` (`launch-relaunched.sh:95`). So the wrapper's copy wins over the engine's.
- MoltenVK 1.2.10 on this Mac lists 110 extensions and Vulkan 1.2.290, on "Apple M5 Max"
  (`probe-logs/steam-A-daily-ntdll.err`, lines 1-112, read 2026-11-30; in the Trash now, so V1 keeps the list
  its own run prints). The list has no `VK_EXT_transform_feedback` and no
  `VK_EXT_depth_clip_enable`. The newest release is 1.4.2 of 2026-07-24: `MoltenVK-macos.tar` is 59,563,008
  bytes, and a `MoltenVK-macos-privateapi.tar` (59,573,760 bytes) turns on `logicOp`, which does not matter
  while `geometryShader` is absent (1.5) (`gh api repos/KhronosGroup/MoltenVK/releases/latest`). Whether the
  archive's library has an x86_64 half was not checked.
- wine-11.23 bundles vkd3d 2.2 (`libs/vkd3d/config.h` at the tag, `wine-mirror/wine`) and carries the macOS
  ARM64 core (#16, comment of 2026-12-01 UTC).

### 1.5 Wine's own D3D12 against MoltenVK, from source (vkd3d 2.0, the 11.16 tree)

Paths are under `<cs2-workspace>/build-1116-unify/wine-11.16/` as read on 2026-11-30. That tree is in the
Trash; the same stock source is in `<sm-workspace>/probe-d3d12/build/wine-11.16/` since 2026-12-05 and at
`wine-mirror/wine`, tag `wine-11.16`.

- **Why Wine's own vkd3d and not vkd3d-proton** (#21 names vkd3d-proton): Wine's is bundled, built with the
  engine the project already builds, and is what the ARM64 Wine of 11.23 carries. vkd3d-proton is a separate
  build that asks more of Vulkan than MoltenVK offers, by its makers' own account (not verified here). If
  route 2 fails on Wine's vkd3d for a missing D3D12 feature, vkd3d-proton is the next thing to read about,
  not to probe from this plan.
- Wine's `d3d12.dll` makes its device through Wine's own `dxgi.dll`: it asks the adapter for
  `IWineDXGIAdapter` (`dlls/d3d12/d3d12_main.c:113-148`, `:284-371`). DXMT v0.80's source has no such
  interface (`grep` of `<cs2-workspace>/dxmt-v080/src`). **So route 2 cannot run on the 11.16 engine as it
  is: it needs Wine's own `dxgi.dll` in place of DXMT's.**
- **And with Wine's `dxgi.dll` in place, that engine's `d3d11.dll` no longer works:** it is DXMT's and needs
  DXMT's `dxgi.dll` (1.4). Steam's web helper uses D3D11. **So an engine changed for route 2 runs the game
  only, and Steam runs on an unchanged copy**, as C83 (3) ran Steam and the game on two engines of the same Wine build.
  And since the game's own DLLs may load `d3d11` (V1), the changed engine gets Wine's own `d3d11.dll` too,
  from the rebuilt tree (1.4). **The engine's `d3d10.dll` is Wine's own already:** the build script copies
  only `d3d11`, `dxgi` and `winemetal` from the DXMT donor (`cities-skylines-2/scripts/build-engine-1116.sh:153-156`),
    and the file holds only Wine source paths (pass 2's reading, 2026-12-05). So is its `d3d12.dll` (it holds
  vkd3d strings, 1.4). That its `d3d10core.dll` and `d3d10_1.dll` are Wine's own is inferred from the same lines
  of the build script and was not measured; V1 step 2 measures it. Replacing `d3d10.dll` or `d3d12.dll` is not
  needed; V1 step 2 says what it does with them.
- Wine's `dxgi.dll` makes its factory through wined3d (`wined3d_create(0)`, `dlls/dxgi/factory.c:593`), and
  the swapchain goes through winevulkan and this winemac's Vulkan surface, which nothing on this Mac has
  exercised with the project's winemac patches.
- Wine looks for a builtin DLL in the engine's own folder before any folder named in `WINEDLLPATH`
  (`dlls/ntdll/unix/loader.c:296-304`). So the stock `dxgi.dll` cannot be put in front from outside: the
  probe's engine must be a copy with the file replaced.
- **Logging.** `vkd3d` is a Wine debug channel (`dlls/wined3d/wined3d_main.c:36`). wined3d sets `VKD3D_DEBUG`
  and `VKD3D_SHADER_DEBUG` from it, and only when they are not already set (`:490-504`). So the probes ask
  with `WINEDEBUG=+vkd3d` and leave both variables unset.
- vkd3d requires three device extensions: `VK_KHR_maintenance1`, `VK_KHR_maintenance2`,
  `VK_KHR_shader_draw_parameters` (`libs/vkd3d/libs/vkd3d/device.c:73-78`). MoltenVK 1.2.10 lists all three.
- vkd3d always offers feature level 11_0 (`device.c:1463`). It offers 11_1 and above only when a list of
  Vulkan features is all there, `geometryShader` among them (`device.c:1425-1470`). MoltenVK's source sets
  no `geometryShader`, `pipelineStatisticsQuery` or `shaderCullDistance`, at 1.2.10 and at 1.4.2
  (`MoltenVK/MoltenVK/GPUObjects/MVKDevice.mm`, read at both tags). **So on MoltenVK vkd3d offers 11_0 and no
  more, at either MoltenVK version**, and `D3D12CreateDevice` fails with `E_INVALIDARG` if the game asks for
  more (`device.c:1908-1914`).
- **Shader model.** vkd3d 2.0 caps it at 6.0 (`device.c:3661`); vkd3d 2.2, at wine-11.23, at 6.2
  (`device.c:3692` at the tag). Both implement `ID3D12Device` to `ID3D12Device9`. Neither supports ray
  tracing or mesh shaders.
- Which level `Mars.exe` asks for is not known. `VKD3D_CAPS_OVERRIDE` takes `feature_level=` and
  `resource_binding_tier=` and makes vkd3d claim what it has not checked (`device.c:1632-1669`); what the
  game then does with the missing features is the question, not the claim. vkd3d also reads `VKD3D_CONFIG`
  and `VKD3D_DISABLE_EXTENSIONS` (`device.c:581`, `:281`).
- vkd3d treats transform feedback and depth clip enable as optional and warns (`device.c:1446-1449`).
- **The Agility SDK.** Wine's `d3d12.dll` never loads the game's own `D3D12Core.dll`: `D3D12SDKVersion` is
  read only by Microsoft's loader. `Mars.exe` names `dxgi.dll` in its ordinary import table, for
  `CreateDXGIFactory1`. `d3d12.dll` is not in that table: the program has a delay-import directory, and it
  uses `D3D12CreateDevice`, `D3D12GetDebugInterface` and the two root-signature serialisers. That it
  delay-loads `d3d12.dll` is inferred; the delay table was not parsed. `D3D12GetInterface` and
  `D3D12EnableExperimentalFeatures` do not occur in it. Wine 11.16 has all five functions it uses (the
  check's reading, measured again in pass 1b).
- Not known: whether the game uses more than `ID3D12Device9`, a shader model above 6.0, or a feature vkd3d
  lacks; and whether its shaders (DXIL) compile and draw correctly through vkd3d-shader and MoltenVK.

### 1.6 How a launcher picks an engine, and what the probes use instead

- `launch-relaunched.sh:92`: `ENGINE="${SM_ENGINE:-$SS/wine}"`. `:106`: Steam runs on `SM_STEAM_ENGINE` when
  set, sharing the prefix's wineserver with the game. `SM_WRAPPER` names another wrapper and is taken as it is
  (`common/wrappers.sh:101-109`).
- Cities: Skylines II's launcher takes `CS2_ENGINE` the same way (`cities-skylines-2/EXPERIMENTS.md`, C82).
- **No probe uses the real launcher.** It refuses any engine without D3DMetal 3.0 (`:193-199`), sets
  `WINEDEBUG` and the `D3DMETAL` variables itself (`:98`), and runs the update check and the cloud waits.
- **The probe's own start scripts**, kept in `probe-d3d12/bin/`, are written for it: `bin/steam.sh` (starts
  the clone's Steam) and `bin/game.sh` (starts `Mars.exe`). Workers & Resources'
  `bin/boot.sh` and `bin/steam.sh` are the model but cannot be used as they are: they take the wrapper's own
  engine, app 784150 and that game's folder. Each run writes into its own folder,
  `probe-d3d12/runs/<probe>-<stamp>/`: the start time, the line counts taken before the start, the game's log,
  the click helper's log, the window list and the saves listings. The probe's two scripts:
  - take the clone and the engine as their arguments, each named from the probe folder or by a full path
    (1.6a). Besides those, `bin/steam.sh stop <clone> <Steam's engine>` stops that clone's Steam as rule 8 says,
    and `bin/game.sh` takes `--no-helper` (below);
  - **put themselves in the box before anything else, and refuse outside it** (1.6a, which also gives
    `bin/steam.sh`'s `check` and `watch`, and `bin/boxed.sh` for a single command such as a prefix update);
  - `bin/game.sh` passes on `WINEDEBUG`, `VKD3D_CAPS_OVERRIDE`, `VKD3D_CONFIG` and `MTL_HUD_ENABLED` from its
    caller, unsets `VKD3D_DEBUG` and `VKD3D_SHADER_DEBUG`, defaults `WINEDEBUG` to `fixme-all`
    (`launch-relaunched.sh:98`), and writes the values it used into the run's folder. An engine holds D3DMetal
    when `lib/external/D3DMetal.framework` exists (`:194`), and is a Wine 10 engine when its `version` file says
    so;
  - build `DYLD_FALLBACK_LIBRARY_PATH` from the clone's `Contents/Frameworks`, then the chosen engine's `lib`,
    then `/usr/lib:/usr/local/lib` (`launch-relaunched.sh:95`);
  - set `D3DMETAL=1 D3DMETAL_FORCE=1` for any engine that holds D3DMetal (the Wine 10 engine, and M1's), and
    `WINEESYNC=1 WINEMSYNC=1` for a Wine 10 engine only. Cities: Skylines II's launcher dropped the sync
    variables for the stock 11.16 build on 2026-08-23, and every Wine process on one prefix must agree with
    its wineserver (`launch-relaunched.sh:96-97`);
  - start Wine directly, never through `nohup`, `env` or `setsid`: macOS strips the `DYLD_*` variables on
    the way (`launch-relaunched.sh:398`). `sandbox-exec` is such a program too (inferred: it is one of macOS's
    own in `/usr/bin`), so the box is entered first and the variables are set inside it (1.6a);
  - start Steam with `-silent -no-cef-sandbox`, as the launcher does (`:399`);
  - set `SteamAppId`, `SteamGameId` and `SteamOverlayGameId` to 3215050 and the launcher's DLL overrides
    (`:99-100`), write `steam_appid.txt` (`:566`), and start `Mars.exe` by its path (`:569-572`);
  - **start the click helper beside the game, as the launcher does** (`:574-578`): on Wine 10, clicks land
    sideways until `tools/frame-fix.exe --watch` runs beside `Mars.exe`, on the same engine and prefix, and
    without it James's "load a save" may not land. `bin/game.sh` starts it from the checkout's
        `surviving-mars-relaunched/tools/frame-fix.exe` and writes its output beside the game's log. Whether clicks
    land without it on an 11.16 engine is not known; the launcher's own advice when it is missing is
    Option+Return twice (`:580`). **`bin/game.sh --no-helper` does not start it** (V1 step 5 asks for that; S0b
    keeps the helper). At the game's exit the script waits up to 8 s for the helper to leave by itself and then
    ends it with a plain `kill`, as the launcher does (`:585-589`);
  - **say what they found in `connection_log.txt`,** read from the line count taken before the start: an OK
    sign-in is a line matching `LogOnResponse.*'OK'|\[Logged On` (`:394`); a replaced session is `Session
    Replaced` (`:603`); a refusal is `Access Denied` (the server's word at NL1,
    `docs/plans/wrapper-opened-directly.md:302`) or any `LogOnResponse` line whose result is not `'OK'`.
    `bin/steam.sh status` prints which it found. **In the box an OK sign-in, a replaced session and `Access
    Denied` are findings:** each is a server's answer, and a boxed Steam reaches no server. Whether such a line
    alone means the box did not hold is S0b's to read (its "Decides"): what an offline Steam writes in this log
    is not known. Another `LogOnResponse` line may be Steam's own word for "no connection": it is counted and
    kept. S0b keeps the lines, and the patterns are added then;
  - **`bin/steam.sh status` refuses without `RUN`**, the run folder whose line counts it reads from. On
    2026-12-10 a `status` without it counted the whole log and raised a false alarm;
  - `bin/steam.sh watch`, started beside `start`, waits for Steam, reads `status` every 30 s and stops Steam at
    a finding (1.6a).
- **Whether a variable reached a process is judged by its effect, never by `ps`:** `ps eww` shows no environment
  of another process on macOS 27.2.1 (`docs/plans/long-game-updates.md` 8.3, finding 4). So "no `D3DMETAL` and
  no sync variables" (V1 step 5) is shown by what the log holds (`+loaddll`'s modules, D3DMetal's own lines
  absent), and by the script's own text.
- **The window list** is `cities-skylines-2/scripts/winlist.swift` (window id, owner, size, title). A built
  copy in `/tmp` vanishes at a restart, so the probe folder keeps its own: `probe-d3d12/bin/winlist`, built on
  2026-12-05 with the line in that file's header (`swiftc -O`).

### 1.6a The box, and the scripts that hold a clone in it (built and tested 2026-12-10)

**What the box is.** `probe-d3d12/box/net.sb`, five lines: allow everything, deny every outbound IP connection
but those to localhost, and deny `lsopen`, which is how a program has macOS open another app. A process is put
in it by `/usr/bin/sandbox-exec -f box/net.sb`; its children inherit it and none can leave it.

**Measured 2026-12-10** (`box/RESULT.md`; throwaway prefixes in `/tmp`, no Steam, no clone's prefix). A native
program in the box cannot connect by name or by address, in a child of a child either, and cannot send UDP; TCP
to localhost works. For a Wine program on the Wine 10 engine, parent and a child it creates alike:

| The program | wineserver | TCP out | UDP out | TCP to localhost |
|---|---|---|---|---|
| boxed | boxed (started by the boxed program) | blocked (10013) | blocked (10013) | connected |
| not boxed | not boxed (the control) | connected | sent | connected |
| boxed | **not boxed** (already running) | **connected** | blocked | connected |
| not boxed | boxed | blocked | **sent** | connected |

So wineserver makes the TCP connects and the program its own UDP sends, and **the box holds only when both are
inside: nothing unboxed holds the prefix before the first boxed start, and every later start on it is boxed
too.** Measured the same day:
- **Launch Services** (found by the safety lens). Under the profile as it first was, a boxed `/usr/bin/open` and
  a boxed Wine `winebrowser`, on both engines, started a test app that then ran outside the box. With `(deny
  lsopen)` none of them does. `winebrowser` returns 0 either way.
- **The 11.16 engine** (`build/engine-1116`): a prefix is created in the box, `nettest.exe` gives four blocked
  lines (10013) and two localhost connects, and a plain window is drawn. Both rows with a wineserver outside the
  box are seen on it too, through the scripts (below).
- **For the scripts, natively:** a bash in the box gets "Operation not permitted" from `exec
  3<>/dev/tcp/1.1.1.1/80` and connects outside it; `pgrep`, `lsof` and a listener on localhost work in the box.
  `sandbox_check(pid, NULL, 0)` of `/usr/lib/libsandbox.dylib` answers 1 for a process in any sandbox, 0 for one
  in none, **and 1 for a pid that does not exist**; asked for `lsopen`, it answers 1 in this profile and 0 in an
  allow-all sandbox and in the profile without the `lsopen` line. An idle wineserver holds the prefix folder
  itself open and sits in `/tmp/.wine-<uid>/server-<device>-<inode>` of that prefix, on both engines.
- **After a check on a new prefix** a boxed `wineserver -w` returned within 45 s on both engines, so nothing of
  the check stays on the prefix for long. After a prefix update it may not (`build-engine-1116.sh:212-213`).

**What the box covers, and what it does not.**
- It covers every TCP connect and UDP send to anything but localhost from a prefix whose wineserver and programs
  are all inside, and the opening of another app through Launch Services. *Inferred, and S0b measures it:* a
  boxed Steam cannot sign in, be refused, replace a session, sync or upload, or take an update of the game or
  of itself. That is the kernel's doing; offline mode is a setting of Steam's, which only makes Steam usable
  there.
- **Not covered: a process started on the prefix from outside the box.** One is enough (the table's last two
  rows). The scripts below and rule 5 are for that.
- **Not covered: localhost.** It stays open, because Steam's own processes talk there (inferred). So a proxy or
  a tunnel listening on this Mac would be a way out: the scripts refuse when macOS has a proxy switched on or a
  `*_proxy` variable is set, and each start writes this Mac's listeners into the run folder. What a boxed Steam
  and another wrapper's Steam on the Studio could say to each other there is not measured: rule 1 keeps the
  others down, and `bin/steam.sh start` refuses beside one.
- **Not covered: inbound.** A boxed listener answered a connection to this Mac's own address on the local
  network (the safety lens's measurement; not repeated here). Steam listens for Remote Play and for local
  transfers. A peer on such a connection would show in `status` as a connection outside localhost, a finding.
- Not covered: name lookups (macOS's resolver does them outside the box, so the names Steam asks for are seen;
  nothing can connect to the answer), and anything else a boxed process hands to a macOS service other than
  Launch Services.
- **IPv6** is measured natively only, for TCP, and the unboxed control had no IPv6 route to compare with. The
  profile's line names `ip`, which is both families; `nettest.exe` asks IPv4 only.
- **What the kernel's answer says and does not say.** `sandboxed` asks the kernel, for each process on the
  prefix, whether it is in a sandbox that denies `lsopen`. That tells this profile from none and from an
  allow-all one; it does not ask the network half, which `box_check` measures with `nettest.exe` instead. The
  entry test (`in_box`: a connect to 1.1.1.1:80 refused with "Operation not permitted") says yes in any sandbox
  that denies that connect.
- **Not measured:** Steam or the game in the box; a prefix update in the box; 3D graphics in the box; what the
  box costs in speed (V3's two legs are both boxed).

**The scripts** are in `probe-d3d12/bin/`, outside the repository, with what S0 ran kept as
`runs/S0-20261210-002745/bin-as-run/`. A clone or an engine may be named from the probe folder
(`scratch-w10.app`, `scratch-w10.app/Contents/SharedSupport/wine.w10`, `engine-1116-dxmt`) or by a full path.
Exit codes: 0 done, 1 a finding or a failure, 2 refused, 3 void or not yet.

| Script | What it does | What it refuses, or reports |
|---|---|---|
| `enter.sh` | read first by `steam.sh`, `game.sh`, `boxed.sh` and `saves.sh`: outside the box it reads the network (`curl` to 1.1.1.1), runs the calling script again inside the box, reads the network again, and writes both readings to the run folder's `net-outside.txt` | a `*_proxy` variable; a proxy switched on in macOS |
| `env.sh` | read next, inside the box: the clone, the engine, the variables of 1.6, with `winebrowser.exe` switched off as a second lock; `sandboxed`, `all_boxed`, `outside`, `box_check` | a folder that is not `scratch-w10.app` or `scratch-w11.app` of this probe folder; **not in the box** (the kernel's refusal of a connect, never a variable); **a clone without `BOXED-ONLY`** |
| `steam.sh check` | `box_check`: `nettest.exe` through the named engine on the clone's prefix, with a listener on localhost. `BOX: HOLDS` is four lines blocked with 10013 and two localhost connects | `BOX: BROKEN`: a process on the prefix is not boxed, or nettest got out. `BOX: VOID`: no network outside the box, the port taken, or a block that was not the box's |
| `steam.sh start` | the check, then Steam with `-silent -no-cef-sandbox`; notes both logs' line counts and first-line checksums, this Mac's listeners, and the start in `started-<clone>` | no `RUN`; the macOS Steam running; a `steam.exe` outside this clone; anything holding the prefix; offline mode not set in every account of `loginusers.vdf`; no manifest for the game; a check that is not `HOLDS` |
| `steam.sh status` | one line: Steam up, processes on the prefix, all boxed, connections outside localhost, new lines in `connection_log.txt`, and the log findings; exit 1 at a finding | no `RUN` (on 2026-12-10 a `status` without it counted the whole log and raised a false alarm). Findings: `unboxed-process`, `connection-outside-localhost`, `log:server-answered`, `log:cloud-sync` |
| `steam.sh watch` | may be started beside `start`: waits up to ten minutes for `start`'s notes in the run folder and for a `steam.exe` on the prefix, then `status` every 30 s into `watch.txt`. At a finding it stops Steam, with `wineserver -k` if something still holds the prefix, and says how many processes are left (exit 1). It ends with exit 0 only when **nothing holds the prefix**, read twice 5 s apart, so a Steam that restarts itself stays watched | no `RUN`; no notes of `start`, or no Steam, in ten minutes (exit 3, said). **Only leftovers on the prefix** (a `services.exe`, a game without Steam): after ten readings with no `steam.exe` it says so and ends with exit 3; it ends nothing itself, rule 8 does |
| `steam.sh stop` | rule 8; then writes both logs' lines since the start into the run folder | |
| `game.sh` | the game, with or without the click helper; `box_check` through the live wineserver before the game and after its exit (`box-after.txt`). **It ends with the code of the check after the game** (0 `HOLDS`, 1 `BROKEN`, 3 `VOID`), whatever the game's own code | no `RUN`; the clone's Steam not up; a check that is not `HOLDS` |
| `saves.sh` | `RUN=<run folder> bin/saves.sh <clone> <engine> <the gate's run folder> <label>`: lists the clone's saves folder into `saves-<label>.tsv`, compares names, sizes and SHA-256 with the gate's listing, and counts what `unsynced` names against the clone's `remotecache.vdf`. It runs in the box, so its own processes never count as unboxed ones on the prefix; it starts no Wine and prints counts only. `CONTROL: HELD` (0) when at least one file differs from the gate's listing, `NOT HELD` (1) | not in the box; no `RUN`; no listing of the gate's backup |
| `boxed.sh` | one command on a clone's prefix in the box (a prefix update, `wineserver -w`, a `reg` call); `--timeout <s>` ends it with a plain kill | a process on the prefix that is not boxed |
| `gate.sh` | rule 4's gate and backup; writes `gate.txt` itself, the change number and the cloud log's line count and first-line checksum | a wrapper that is not in `~/Applications` or holds `BOXED-ONLY` (`SM_WRAPPER` is unset first); **fails on an empty change number** |
| `clone.sh` | both clones from a passed gate. Each copy first gets `BOXED-ONLY`, its engine folder renamed and `wineskinlauncher` renamed; then the markers go, offline mode is set, every link under `drive_c/users` with a full path that leaves the prefix becomes a plain folder (relative links stay), and the saves are compared with the gate's listing | no passed gate; a `scratch-*.app` or `new-*.app` already there; the real prefix held; Steam run since the gate. A failure at any later step ends the new copies through `end-clone.sh`: a link into the real wrapper, a link still leaving the prefix, a difference from the gate's backup |
| `end-clone.sh` | a clone's only end, for `w10`, `w11`, or a left-over `new-w10`, `new-w11`: copies its two Steam logs and its start record to `runs/ended-<name>-<stamp>/`, **removes the files that hold the saved sign-in**, renames `steam.exe` and `wineskinlauncher`, and moves it to the Trash | a clone something holds; **a clone that is a link, whose real place is outside the probe folder, or whose `Info.plist` carries `L1Role`** (`clone.sh` removes that marker, and S0's two clones do not carry it: read 2026-12-10, key names only) |
| `cloud-after.sh` | reads the real wrapper's cloud log from the gate's line, through a rotation, up to the real wrapper's own first upload: `CLOUD: UNCHANGED` (0), `CHANGED` (1), `NOT YET` (3) | an empty change number, line count or checksum; a wrapper that could be a clone |
| `lib.sh` | read by all of the above but `enter.sh`: where things are, `real_wrapper`, the rotation-proof log reader, `forget_signin`, `outlinks`; **it makes `RUN` a full path**, for every script (`game.sh` changes folder before it writes) | |

- **`status`'s log findings.** `log:server-answered` is an OK sign-in, `Session Replaced` or `Access Denied` in
  `connection_log.txt`; `log:cloud-sync` is one of the launcher's three phrases for the game in `cloud_log.txt`
  (`Upload batch initiated`, `Upload complete`, `Successfully synced to ChangeNumber`;
  `launch-relaunched.sh:355-377`). Any other line for the game is counted and kept, not a finding: what an
  offline Steam writes is not known (1.10 item 14), and S0 saw local lines in the second the game started. A log
  is read from the count noted at the start; when its first line is no longer the one noted, it was rotated, and
  the rest of the previous file is read first.
- **`cloud-after.sh`'s reading** (from the real log's own lines): a `Starting sync (down,`, or any change number
  named for the cloud other than the gate's, is `CHANGED`; `already synced to global change number '<the
  gate's>'` is `UNCHANGED`; neither yet is `NOT YET`. Lines after the real wrapper's first `Starting sync (up,`
  are its own doing and are not read.
- **The sign-in files `end-clone.sh` removes,** found by name on 2026-12-10 (no content read): Steam's
  `config/loginusers.vdf` and `config/config.vdf`, and `local.vdf` and `htmlcache/` in the prefix's
  `AppData/Local/Steam`. Of them only `local.vdf` held one of the key names Steam keeps a saved sign-in under.
  They are removed, not moved to the Trash: a clone in the Trash can be put back. **Clones that went to the
  Trash before this script existed still hold a live sign-in** until the Trash is emptied (D19).
- **What stays a link out of a clone:** the prefix's `Z:` drive is the whole disk, as in every wrapper. So "what
  a clone's game writes stays in the clone" (rule 6) is true of the folders the game uses, not of what a program
  could reach.
- **A test tree.** A copy of `bin/` and `box/` under `/tmp` is a test tree, and only there do the scripts take a
  fake for the real wrapper, a stand-in for the Trash, a backup folder inside the tree, the variable that skips
  the process check (`L1_SKIP_PID_GUARD`), a stand-in for `scutil`, and two more DLL overrides. In the probe folder none of these is read.
- **A VPN.** `BOX: VOID` while the Mac is online means the reading outside the box could not reach 1.1.1.1:80, which
  a VPN on the Studio may cause. VOID is never a pass: the VPN is put on a server that lets that connect
  through, or paused for the probe, on James's word. Neither weakens the box.

**The tests, run 2026-12-10** (`bin/test-box.sh`; output in `box/test-box-20261210.txt`). It copies `bin/` and
`box/` into a test tree and runs the copies on a fake real wrapper, on fake clones that `clone.sh` makes from
it, with stand-ins for `steam.exe` and `Mars.exe` (`box/fakeapp.exe`, no window, no network) and for the macOS
Steam. Nothing real is started, ended or changed. **124 checks, 0 not ok, no process left** (86 of them without
Wine, 19 on each engine). `bin/test-mutants.sh` breaks one check at a time in a copy and runs that copy's tests:
**43 mutants, 43 red** (39 without Wine, 4 with). Among them: the entry test always yes; the kernel's answer
always yes, and without its `lsopen` question; no `BOXED-ONLY` refusal; an empty change number at the gate and
at `cloud-after.sh`; the gate blind to the exit upload, to the sign-in, to unsynced files; `watch` not waiting
for `start`'s notes or for Steam, ending as soon as `steam.exe` is gone, never giving up on leftovers; `net.sb`
without its `lsopen` line; a rotated log not noticed; `clone.sh` without the marker, taking only the links at
the top of the user folder, leaving them, replacing relative links too, not stopping at a link into the real
wrapper, blind to a Steam run since the gate, to a held real prefix, to a difference from the backup, and not
ending a failed copy; `end-clone.sh` keeping the sign-in files, following a link, not asking where the clone
really is, taking a bundle with a wrapper's marker; a clone passing for the real wrapper; no refusal of a proxy
variable or of a proxy in macOS; `saves.sh` always saying the control holds, and blind to a changed file;
`start` blind to the macOS Steam, to another Steam, to offline mode; `status` blind to connections; and, on
Wine, `box_check` not seeing nettest get out, `game.sh` without its check, ending with 0 whatever the check
after the game says, and keeping a relative run folder. The 124 checks ran at 05:52 and the mutants from 05:57
to 07:36 on the same files; no script was changed after. The tests also check that every entry script of the
real `bin/` is executable (three were not, which the copies hid).

What the Wine part shows on each engine, on a prefix made in the box: `BOX: HOLDS`; with a wineserver started
outside the box, `BROKEN` by the process check, and with that check skipped `BROKEN` because nettest got out
(the table's third row, through the scripts' own code); a start, with Wine's own processes answered as boxed by
the kernel; `game.sh` with the check before and after, its run folder named by a relative path, and ending with 1 when an
unboxed process came during the game; `watch` stopping Steam at a finding; and `winebrowser`
stopped by the box alone and by the override, with the control starting the test app.

**The files, by SHA-256 (first 12 digits) as tested:** `boxed.sh` b9fc21963eb2, `clone.sh` 4ddbafb90e25,
`cloud-after.sh` 694e75218e48, `end-clone.sh` 50594df7f2bd, `enter.sh` a16441fa52ef, `env.sh` e5d736d4a668,
`game.sh` 45943a6bf0f1, `gate.sh` 383690f784d3, `lib.sh` 8ba4797e879e, `saves.sh` d62dfe077652, `steam.sh`
e77640e1de03, `test-box.sh` 1ee27fd5ba82, `test-mutants.sh` 1955b1ed66e4; `box/net.sb` 155d00eb013d,
`box/nettest.exe` 877659ac8db3, `box/fakeapp.exe` df6602c4c7ee. `bin/test-box.sh` prints them at its start and checks that its copies are equal.

### 1.7 What an engine switch costs a prefix

- Wine keeps the modification time of the engine's `share/wine/wine.inf` in the prefix's `.update-timestamp`
  and runs a prefix update when they differ (`programs/wineboot/wineboot.c:120-129`, `:1675` on). Read
  2026-11-30: the game's prefix holds 1761608694, the time of the Wine 10 engine's `wine.inf` (2025-10-27);
  the 11.16 engine's `wine.inf` is of 2026-08-23.
- So the first start of a Wine 11 engine on a clone of the game's prefix runs `wineboot -u`, with the Wine
  Mono question (C83, "Also learned"). Two engines on one prefix need identical `wine.inf` times, or every
  switch runs it again. `cp -Rc` keeps a file's time, so two clones of one engine are equal in this.
- A new builtin DLL needs that update before Wine finds it (C83 (3): `d3dmu.dll`).
- **A prefix updated by a newer Wine is not taken back.** Starting the Wine 10 engine on a prefix that 11.16
  updated would be a downgrade nobody has measured, and its result would prove nothing.
- Whether a prefix made by Wine 10 and updated to 11.16 runs Steam and the game well is not known. C83 went
  the other way: a clone of the Cities: Skylines II wrapper, whose prefix was already 11.16's.

### 1.8 The saves

- Steam's Auto-Cloud carries the saves and `account.dat`, and uploads when the game exits
  (`launch-relaunched.sh:35-38`). The launcher waits up to 30 s for Steam's answer and up to 5 min once an
  upload has started (`:591-596`).
- Steam pulls a game's cloud saves at sign-in only when the game is installed in that Steam: with the game
  not installed, nothing came in 2.5 minutes (`launch-relaunched.sh:42-46`, MacBook, 2026-11-02).
- A conflict blocks every upload without a word when the game is started outside Steam (`:39-41`). The way
  to clear one is in the launcher's header (`:47-54`).
- A clone of the wrapper carries the Steam sign-in, the live `remotecache.vdf` and the saves, and, left on the
  network, signs in with no login (`docs/plans/one-wrapper-per-game.md:24`, `:133`, measured with the sign-in of
  July 2026; and S0, within 43 s of the script's start).
- **A saved sign-in can be refused.** On 2026-12-03 the server refused the July sign-in ("Access Denied") in
  all three Studio wrappers that shared it, two months before the date it carries; the cause is not known. A
  Steam whose saved sign-in is refused opens a sign-in window, and each wrapper was signed in anew through
  that window, by James (`docs/plans/wrapper-opened-directly.md`, NL1 to NL1d, `:298-338`). A refused, offline
  or replaced Steam writes no line for the game in `cloud_log.txt`, as a Steam that left the cloud alone does
  not either: the two are told apart only by `connection_log.txt`. The two clones hold copies of the sign-in
  made on 2026-12-03; a boxed clone never shows its copy to a server (1.6a), and `bin/end-clone.sh` removes the
  files that hold it before a clone goes to the Trash.
- **Steam uploads files whose bytes did not change, and what makes it pick a file is not known.** On 2026-12-05
  the real wrapper's Steam sent one batch of nine files at an ordinary quit: the two account files and seven
  autosaves unchanged on this Mac for more than a week; no conflict. The sessions of 2026-11-26 and 2026-11-27
  sent two files each (`docs/plans/long-game-updates.md` 8.3, the table's row for step 7's Steam Cloud, `:983`,
  and finding 3, `:1060-1062`). So "nothing changed here" does not predict "nothing goes up", and a clone
  whose saves are older than the cloud's could send old bytes over newer ones.
- **A Steam takes a paused or waiting game update up by itself at its next start**, before any launcher asks
  (`long-game-updates.md` 8.3, finding 1, `:1045-1052`; `wrapper-opened-directly.md`, NL1c, `:324-333`). A clone
  made while the real manifest shows a waiting update carries it.
- `remotecache.vdf` holds the SHA-1 of every file as Steam last synced it; `split-wrapper.sh` uses it to
  find saves the cloud does not have (`tools/split-wrapper.sh:104-112`).
- `steam.exe -shutdown` cancels an upload in flight (`launch-relaunched.sh:55-56`). At NL1 the wineserver left
  by itself about 30 s after `-shutdown` (`wrapper-opened-directly.md:307-308`).
- The launcher's own lock, `.launcher.lock`, is in the prefix (`launch-relaunched.sh:223`): it is one lock per
  wrapper and does not see a Steam in another wrapper or in a clone.
- The MacBook holds its own copy of the saves on the same account. A conflict there blocks its uploads
  without a word when the game is started outside Steam (`:39-41`). Its saves have not been read for this plan.
- **Measured by S0 on 2026-12-10: a Steam that does not hold the game as installed uploads at the game's exit all the
  same** ("S0's result", C95). The sign-in alone brought no line for the game in 60 s, and Steam's first lines for
  it came in the second the game started: that much is measured, in one run. *Inferred:* that it is the game's start
  with `steam_appid.txt` which brings Steam's sync in; nothing was run without that file. And with the manifest gone the real save did not load ("required downloadable content is
  not installed"); that Steam calls an expansion not installed for that reason is inferred.
- **Offline mode: nothing of it is measured here.** The real wrapper's Steam `config/loginusers.vdf` holds the
  keys `WantsOfflineMode` "0", `SkipOfflineModeWarning` "0" and `RememberPassword` "1" (read 2026-12-10; the file
  holds account ids, so nothing else of it is printed). *Hypotheses, for S0b:* with both keys at 1 and no network
  a Steam starts without a window and without a sign-in; the game's Steam calls then work; with the manifest in
  place the expansions count as installed and a save loads; and such a Steam keeps what it could not upload and
  would send it at its next sign-in, which is why a clone never leaves the box (rule 5).
- **The game deletes autosaves beyond its `AutosaveCount`, over all colonies together** (`CommonLua/Savegame.lua`,
  `Autosave`; "S0's result"). A long session in a clone can so delete the clone's copies of the player's
  autosaves. That harms nothing while the clone cannot sync.
- **The gate's third test does not see a conflict.** On 2026-12-10 `unsynced` printed nothing while a conflict
  stood, because Steam had rewritten `remotecache.vdf` at the refused exit ("What came before it"). The two
  verdicts caught it. The test still says what it says: every save equals its cache entry.
- The real prefix's `localconfig.vdf` and `sharedconfig.vdf` hold no `cloudenabled` key (the check's reading,
  2026-11-30). So where Steam keeps the per-game Steam Cloud switch, and whether it roams with the account,
  is not known.

### 1.9 How probe wrappers were made before

- C83: an APFS clone of the Cities: Skylines II wrapper, with the game run from the store wrapper's folder.
- `tools/split-wrapper.sh:127-132`: `cp -Rc`, a check that the clone is on the same volume, the copied lock
  and `.crash` marker removed, and its gate A0 (`:77-123`): no Wine process on the donor, the last exit upload
  `ok`, the saves compared with `remotecache.vdf`, a backup of the saves and of `userdata/<id>/3215050`.
- Workers & Resources, WP1: two fresh wrappers in that game's workspace, never in `~/Applications`
  (`docs/plans/workers-and-resources.md:117-124`). The scripts that find a wrapper by its marker look in
  `~/Applications` only (`common/wrappers.sh:81-89`), so a clone elsewhere is not found by them. That
  workspace also holds `sta-ap/`.
- WP4 ran unattended with the screen locked and could capture nothing; a window's title and size were still
  read (`workers-and-resources.md:144-153`). There, `wineserver -k` needed the wrapper's library path set.
- After a wrapper is renamed or copied, macOS asks again whether Wine may use the microphone, and Steam's
  first start waits for the answer (CLAUDE.md, the wrapper-names paragraph; `launch-relaunched.sh:144-153`).
- The game's wrapper holds a second engine folder, `Contents/SharedSupport/wine.d3dm21-BAK` (the D3DMetal 2.1
  engine kept from before 3.0; listed 2026-12-05). Both clones carry it.
- A clone keeps the real wrapper's bundle identifier. Opened as an app it would run Wineskin's own program
  and could be confused with the real one by macOS (`docs/plans/wrapper-opened-directly.md`, 1.1). That program
  is the one file in `Contents/MacOS`, `wineskinlauncher` (listed 2026-12-10); it would start Wine outside the
  box, so `bin/clone.sh` renames it in a clone (1.6a).

### 1.10 Not known

1. Which of the three differences of 1.3 the game hit, or whether it was something else.
2. Whether Apple's D3DMetal 3.0 reads past the tenth entry (M0a), and whether CodeWeavers' own archive
   agrees with the mirror (M0).
3. Whether `Mars.exe` accepts a feature level 11_0 device, and whether it needs more than vkd3d 2.0 has.
4. Whether the game draws correctly through vkd3d and MoltenVK, landscaping included, and at what speed.
5. Answered by S0 (C95): a Steam without the game installed does upload at the game's exit.
6. Whether Metal's HUD draws its counter over MoltenVK's layer.
7. Whether the game starts with no Steam running. (Workers & Resources does not: `workers-and-resources.md:144-153`.)
8. Whether an arm64 D3DMetal will come (#21's first watch item).
9. What makes Steam pick a file for upload at a game's exit (1.8: nine files on 2026-12-05, seven unchanged).
10. Why the July sign-in was refused, and whether copies of one saved sign-in in several wrappers bring a
    refusal on (1.8).
11. Whether clicks land on an 11.16 engine without the click helper (1.6).
12. Whether Steam starts in offline mode with no network and no window, whether the game's Steam calls then
    work, and whether the expansions then count as installed and a save loads (1.8; S0b).
13. Whether Steam, the game and its graphics run in the box at all, on either engine, and what the box costs in
    speed (1.6a; S0b, V1, V3).
14. What an offline Steam writes in `connection_log.txt` and `cloud_log.txt` (1.6; S0b).

## 2. The two routes

### Route 1: D3DMetal 3.0 on a Wine 11 engine

**What it is.** A winemac for the 11.16 engine whose table and record are CrossOver's (1.3), the side DLL for
`__wine_unix_call`, and D3DMetal's pieces beside DXMT's.

**After M2 (2026-12-19) that description is history.** M1 and M2 showed that the fault comes before the table
is ever reached: it is the `%gs` swap of upstream Wine 10.5 and later ("The reading after M2"). Route 1 is now
that reading's option A or B, and D20 took B: an engine for the game alone, built from CrossOver 26.3's Wine
source (CX1, CX2). **Option B buys less than the next paragraph says:** not the shared wrapper and not its
Steam, since CrossOver's engine and the 11.16 engine cannot serve one prefix's session (the protocol numbers,
CX1), and not one source tree. What it would buy is in CX2's "Decides".

**What it buys.** The game leaves Wine 10. It could then live in the wrapper of Cities: Skylines II and use
its Steam: the "one wrapper per engine" question of `docs/plans/workers-and-resources.md` and
`docs/plans/surviving-the-aftermath.md`, section 6 in each. One Wine source tree instead of two engines from
two makers.

**What it does not buy.** D3DMetal is x86_64. Route 1 ends when Rosetta does (#21), like today's stack.

**The assumption under that sentence.** No arm64 D3DMetal comes. #21's first watch item is one from Apple
(Game Porting Toolkit 4) or one bundled by CrossOver; nothing says either exists, and that was not checked
for this plan. If one comes, route 1's winemac work is what it would need on this project's Wine, and this
section is read again.

**What is against it.** `dxgi.dll` is one file per engine, and DXMT's and D3DMetal's cannot both be it. So
even on one prefix the two games need two engine folders that differ in the D3DMetal pieces, with identical
`wine.inf` times (1.7), as C83's run had. The work goes into winemac, which the project already patches
(six of the eleven `.patch` files in `cities-skylines-2/scripts/` touch winemac: `wineandaqua-dxmt.patch` and
the five `winemac-*`). Sharing a prefix has costs on record that are not about the engine
(`workers-and-resources.md`, section 6).

### Route 2: Wine's own D3D12 (vkd3d) over winevulkan and MoltenVK, no D3DMetal

**What it is.** A Wine 11 engine with Wine's own `d3d12.dll` and `dxgi.dll`, vkd3d inside them, and MoltenVK
underneath. Nothing of Apple's or CodeWeavers' is fetched.

**What it buys.** The only route in sight that is not tied to Rosetta by a piece without source: every
piece has source, and wine-11.23 carries the macOS ARM64 core (#16). The installer loses its D3DMetal step
and its licence notice. The same engine-sharing as route 1, with the same one-file limit: Wine's `dxgi.dll`
and DXMT's cannot both be the engine's, and DXMT's `d3d11.dll` needs DXMT's (1.5).

**What a pass here does not settle.** These probes run vkd3d over MoltenVK **under Rosetta, on x86_64**. A
pass says nothing about arm64. Before a player has this game after Rosetta, all of this is still needed:
- an arm64 Wine (11.23 or later), with the entitlement `com.apple.developer.cross-architecture-support` and
  a provisioning profile for it (`arm64-migration.md`, row W1; #16's comment; the project is not a registered
  Apple developer);
- FEX for the game's x86_64 code, and i386 emulation for the Windows Steam (`arm64-migration.md`, sections 1
  and 3);
- an arm64 MoltenVK;
- the kernel's cross-architecture features still being there in macOS 28 (row W8).

**So a pass changes nothing for players before the arm64 plan's phase P1.** It is an input to the arm64
plan's D5 (due 2027-05-01): it says the game has a route worth carrying into P1, where today it has none.

**What is against it.** MoltenVK offers vkd3d feature level 11_0 only, and vkd3d 2.0 stops at shader model
6.0 (1.5). Nobody is known to have run this game this way. Speed is unknown; D3DMetal is Apple's own
translation and may be much faster.

### Neither

The game stays as it is: Wine 10 from Sikarugir, D3DMetal 3.0, its own wrapper and its own Steam. That costs
nothing now and works. What it costs later:
- **The game stops with Rosetta.** For this game "neither" is option (c) of the arm64 plan's D5, an
  indefinite hold on macOS 27 (`arm64-migration.md:253-255`), unless an arm64 D3DMetal comes. The betas
  of macOS 28 are expected about June 2027 (`arm64-migration.md:32`).
- Two engines stay pinned in two installers, from two makers, and the Wine 10 one is not built here, so a
  fix to Wine's own code reaches it only as a changed file put into the wrapper.
- The engine question for the next games stays as open as it is today.

### What route 1 buys if route 2 works

All three lines hold only while no arm64 D3DMetal exists (above).
- If route 2 draws correctly at a speed James accepts: **nothing, on that assumption.** Route 1's crash
  probes (M1, M2) are not run.
- If route 2 draws correctly but too slowly: route 1 buys speed on Wine 11 until Rosetta ends, and "neither"
  buys the same speed on Wine 10 for no work. Route 1 is then worth its work only if the shared wrapper is
  wanted for itself (D10).
- If route 2 does not work: route 1 is the only way off Wine 10, with no future past Rosetta, and "neither"
  is the honest comparison.

So route 2 is probed first. The two reading probes of route 1 (M0a, M0) start nothing and run before it,
because C83's wording and #21's public text rest on them whatever route 2 says.

## 3. Rules for every probe

1. **On James's word, one probe at a time, on the Studio, and nothing on a clone's prefix outside the box.**
   - **Before every start on a clone its prefix is checked for a Wine process,** by open files against the prefix
     and never by command line (`agent-brief.md:31-33`): for each process `pgrep` finds, `lsof -p <pid> | grep -q
     "<prefix>"`, as the launcher's `_owns` does (`launch-relaunched.sh:344`) and `split-wrapper.sh`'s `held_by`
     (`:56`). For a first start nothing may hold it. For a later one (the game beside Steam, a second command)
     every holder must be boxed, by the kernel's answer for each process and by `box_check` through the live
     wineserver. The scripts do this themselves and refuse otherwise (1.6a); it is not left to whoever runs them.
   - **Until S0b has passed, every other Steam of the account is down, as before the rework.** Every prefix under
     the two `1launcher` roots (`~/Library/Developer/1launcher` and `~/Library/Application Support/1launcher`)
     and the three real wrappers in `~/Applications` is checked the same way: not a named list, whatever holds a
     prefix there (a Steam that restarted itself for a client update carries other arguments, so only this check
     finds it). **The native macOS Steam is none of those and is checked by name** (`pgrep -x steam_osx` prints
     nothing); `bin/steam.sh start` refuses beside it and beside any `steam.exe` that is not the clone's own.
     The MacBook cannot be checked from the Studio: James's word that the game and Steam are quit there and
     that Mac is shut down, until S0b's last reading. A closed lid was not enough on record: on 2026-12-10 the
     cloud went from change 190 to 191 while the MacBook was said to be closed, and what uploaded was never
     found. The reason is S0b's own: its reading of the cloud is only worth something if nothing else could
     have uploaded.
   - **After S0b has passed, the MacBook is no longer asked about** (D18): a boxed Steam reaches no server, so
     it can replace no session there and send nothing over its saves. **On the Studio the other Steams stay down
     while a clone runs,** checked as above, and the two games' apps, 14unch3r and `S734M.app` are not opened
     from a probe's first start to its last stop; James is told so at the start of every probe. Three reasons,
     none of them the old one: localhost is open in the box, and what two Steams on one Mac say to each other
     there is not measured (1.6a); V3's numbers want a quiet Mac; and rule 7's reading of the cloud wants no
     upload from the Studio between the gate and it. One clone's Steam at a time, for the same first reason.
   - **An unattended probe runs only in hours James has named as hours he will not play on the Studio (D11).**
     Attended or not, every start of a clone's Steam has `bin/steam.sh watch` beside it, which reads `status`
     every 30 s and stops the clone's Steam at a finding.
2. **The real wrappers are read, never written, and nothing is written to `~/Applications`.** A clone is
   made with `cp -Rc`, and the same-volume check of `split-wrapper.sh:129` follows.
3. **Scratch lives in `<sm-workspace>/probe-d3d12/`**: the two scratch wrappers, the probe engines, `bin/`
   and the outputs. CLAUDE.md gets its line for that folder before it is made (D2). **The clones are never
   opened as apps** (no double-click, no `open`): they keep the real wrapper's bundle identifier (1.9).
   Everything in them is started by the probe's scripts, `bin/steam.sh` and `bin/game.sh` (1.6), and Steam is
   stopped by `bin/steam.sh stop` (rule 8); a single command such as a prefix update goes through `bin/boxed.sh`
   (1.6a). They write each run into `runs/<probe>-<stamp>/`. A file a probe
   replaces is kept beside its replacement as `<file name>.engine-own` (`dxgi.dll.engine-own`). The two manifests
   moved out for S0 (`appmanifest_3215050.acf.from-w11` and `.from-w10`) hold the account's number: no line of
   them is quoted or copied anywhere, and they go to the Trash with S0's clones (D19).
4. **The saves: a gate and a backup before any clone is made, again at the start of every probe day, and again
   whenever the real wrapper's Steam has run since the last gate.** With the box, the gate no longer keeps a clone
   level with the cloud (below). It does three things: the backup is what is left if the box fails; clones are
   made from a state known to be clean; and rule 7's reading of the cloud is made against what it noted.
   `bin/gate.sh` does it, the same way each time (built 2026-12-05, changed 2026-12-10; it writes its own
   `gate.txt` and unsets `SM_WRAPPER` first, 1.6a): it reads `held_by`, `rc_entries` and
   `unsynced` (`split-wrapper.sh:56-75`) and `acf` (`:44`) out of that script by line range, and the launcher's
   `cloud_outcome` and `signin_outcome` (`launch-relaunched.sh:355-377`) by name, checks with `type -t` that each
   is a function, and never sources or runs either file (`split-wrapper.sh` has `set -eu` and starts its own gate
   at top level). On the real wrapper, which is only read, with nothing holding its prefix:
   - the game's last exit upload was `ok` and the last sign-in `current` (`cloud_outcome` over the lines from the
     last `[AppID 3215050] Starting sync (up,AC Exit` line, `signin_outcome` over the lines from the last `Client
     version:` line, `cloud_log.previous.txt` read first if Steam rotated the log). The windows are part of the
     gate: once `signin_outcome` has read a conflict it skips every later line (`:371`), so over a whole log one
     old conflict would be the verdict for ever;
   - every file under the saves folder matches its entry in `remotecache.vdf` (`unsynced` prints nothing). This
     test does not see a conflict (1.8); the two verdicts above do;
   - **no game update is waiting:** the manifest shows `StateFlags` 4, and `TargetBuildID` equal to `buildid`, or
     0 or absent, and `steamapps/downloading/3215050` is absent or empty. Otherwise James starts the game once
     through the app first and the gate is run again: a clone made now would carry the waiting update, and its
     manifest now stays in it. The gate reads those three fields of the manifest and nothing else in it: never
     `LastOwner` or any account field;
   - **the game's build** (`buildid`) is written down at every gate, and at cloning as the build the clones were
     made from. A later gate that reads another build means the clones' game is a build behind the real one:
     that is put to James, who says whether the clones are made again;
   - **the cloud's change number here** (`ChangeNumber` in `remotecache.vdf`, a count and not an id), the line
     count of the real wrapper's `cloud_log.txt` and the checksum of its first line are written down: rule 7 and
     S0b step 11 read against them. A gate that finds no change number fails;
   - then a copy, by `cp -pR`, of the saves folder and of `userdata/<id>/3215050` into
     `<sm-state>/backup/d3d12-probe-<stamp>/`, with a listing (name, size, modification time, SHA-256) beside
     it, taken of the real wrapper's two folders and not of the copy. S0b step 3 compares new clones against it.
   - **A clone is never brought level, and its age does not matter.** The levelling of the plan before the rework
     existed because a clone that had fallen behind could send old bytes over newer ones. A boxed clone sends
     nothing; its saves are those of the day it was made, and that is all they need to be. If a probe needs a
     newer save or a newer build of the game, the clone is ended and made again after a new gate (rule 5).
5. **A clone runs only in the box, with its Steam in offline mode and the game's manifest in place; and it
   never leaves the box.** Before the rework this rule moved the manifest out, so that Steam would not hold the
   game as installed. S0 showed on 2026-12-10 that this does not stop the upload, and that it makes the real save
   unloadable ("S0's result"). Now:
   - **The box is the guarantee** (1.6a): no process on a clone's prefix can connect to anything but localhost.
     **Offline mode is not a guarantee;** it is what should let Steam start with no network and no sign-in, and
     the manifest in place is what should let the expansions count as installed. Both are hypotheses until S0b.
   - **A clone must never run outside the box, on any day, for any reason.** After its first game start it holds
     changed account files and a cache older than the cloud's, and an offline Steam is expected to send what it
     kept at its next sign-in (1.8). So a clone is never signed in, never "started once normally" to mend
     something, and never brought level (rule 4).
   - **That is held by the scripts and by how a clone is made, not by memory** (1.6a):
     (a) every script that can start anything on a clone enters the box first, and `bin/env.sh`, which they all
     read, refuses when a connect out is not refused by the kernel, and refuses a clone that `bin/clone.sh` did
     not make for the box;
     (b) a start is refused unless nothing holds the prefix, or every process that holds it is boxed by the
     kernel's own answer and `box_check` holds through the live wineserver;
     (c) `bin/steam.sh start` refuses unless offline mode is set in the clone's `loginusers.vdf`, and runs
     `box_check` on that prefix before Steam;
     (c2) `bin/gate.sh`, `bin/clone.sh` and `bin/cloud-after.sh` take no clone for the real wrapper: they unset
     `SM_WRAPPER`, and refuse a wrapper that holds `BOXED-ONLY` or is not in `~/Applications`. The launcher is
     not changed for a probe. `tools/load-probe.sh` is not changed either: without `--attach` it hands
     `SM_WRAPPER` to the real launcher, which finds no engine in a clone (d) and stops there, before any Wine
     (`launch-relaunched.sh:192`), unless `SM_ENGINE` is set as well. So V3's need is: `--attach` always, and
     `SM_ENGINE` never set in a shell that names a clone;
     (d) nothing else can start a clone: its `Contents/MacOS/wineskinlauncher` is renamed, so it cannot be opened
     as an app; neither clone has an engine at `Contents/SharedSupport/wine`, so the launcher and
     `load-probe.sh` find none by default (rule 12); its marker keys are removed and it is outside
     `~/Applications`, so no script of the repository finds it (1.9).
   - **What is still a person's care:** nobody types a `wine64` line on a clone's prefix by hand (`bin/boxed.sh`
     is for that), and `load-probe.sh` is used on a clone with `--attach` only: without it, it runs the real
     launcher (`tools/load-probe.sh:125`).
   - **A clone ends in one way only: `bin/end-clone.sh`,** which refuses while anything holds the prefix, keeps
     the clone's two Steam logs in `runs/ended-<name>-<stamp>/`, **removes the files that hold the saved
     sign-in** (1.6a), renames the clone's `steam.exe` and `wineskinlauncher` so that a copy fetched back starts
     nothing by itself, and moves the clone to the Trash. A clone is never taken out of the Trash. A new one is
     made by `bin/clone.sh` after a new gate; a copy that `bin/clone.sh` could not finish is ended the same way,
     by the script itself.
   - **Nothing is typed in a window of a clone's Steam.** In the box a sign-in cannot succeed anyway.
6. **What a clone's game writes stays in the clone.** `bin/clone.sh` replaces every link under the prefix's
   `drive_c/users` that has a full path leaving the prefix by a plain folder, without touching what it pointed
   at. In the real wrapper that is eight links to the real home: seven at the top of the user folder (Documents,
   Desktop, Downloads and four more) and one deep in `AppData` (measured 2026-12-10, names and kinds only). The
   two other user names there are relative links to that user folder and stay, or the saves would be hidden. The limit: the prefix's `Z:` drive is the whole disk, as in every wrapper, so this is true
   of the folders the game uses and not of everything a program could reach (1.6a).
   - **Until S0b has passed, as before the rework:** no save is made, no option is changed, a save is loaded to
     look at it, sessions are kept short, and the game is quit from its menu.
   - **After S0b has passed (D18):** saves, autosaves and options in a clone are the clone's own. James may save
     there, a colony may be begun there if a probe needs one, and a new or changed save is written down and is no
     longer a stop. The game's own autosaves may delete the clone's copies of older autosaves (1.8); the real
     ones are untouched.
   - Before the first load in a clone James reads the game's autosave option aloud, and it is written down.
   - Before and after every run the clone's saves folder is listed (name, size, modification time, SHA-256),
     as a record. `account.dat` and `account.dat.bak` change at an ordinary start. `steam_autocloud.vdf` in that
     folder is Steam's own file, not the game's.
7. **After each run, three readings; two of them do not come from the clone's Steam.**
   - **The clone's logs:** `bin/steam.sh status` (and `watch`, while the run lasts) reads `connection_log.txt` and
     `cloud_log.txt` from the line counts taken before the start. A line that only a server's answer can bring (an
     OK sign-in, a replaced session, `Access Denied`), or a sync or upload line for the game, is a finding. Other
     lines for the game are kept and counted (1.6a). `bin/steam.sh stop` writes both logs' lines since the start
     into the run folder, so that they outlast the clone.
   - **The kernel:** in the same `status`, every process on the prefix is boxed and none has a connection outside
     localhost; `box_check` held before the game started and after it left (`box-check.txt`,
     `box-after.txt`); and the network was up outside the box before and after each script (`net-outside.txt`),
     without which a blocked line shows nothing.
   - **The cloud itself:** after the last probe of a day, the real wrapper's next start, which is James's and an
     ordinary one through the app, must sign in with no login asked and report `current`, and `bin/cloud-after.sh`,
     run once the game's menu is up, must say `CLOUD: UNCHANGED` against that day's last gate (1.6a: no download
     and no other change number before the real wrapper's own first upload). `NOT YET` is read again a minute
     later and is never a pass. At `CHANGED`, James is asked whether the MacBook was played since the gate. Yes:
     the reading is not attributable, and that is written down. No, with a finding from the kernel's side: the
     box. No, with every other reading clean: not attributable either, and still a stop.
   - **A finding stops the series:** the clone's Steam is stopped (rule 8) and nothing runs until James has
     decided. At a finding from the kernel's side, or `CHANGED` with one, both clones are ended (rule 5). At a
     finding from the logs alone, with every process boxed, no connection outside localhost and the box check
     holding, the kept lines are read first and the cloud's reading is made the same day, before a clone is
     ended (S0b's "Decides"). If the real wrapper's start does not report
     `current`: stop, do not play, and clear it by the launcher's header (`launch-relaunched.sh:47-54`) from that
     day's backup; and James starts the game on the MacBook only after the Studio's real wrapper has reported
     `current`.
   - **A login asked by the real wrapper** costs no save. James signs in through the launcher's own start, as at
     NL1 (1.8). It is written down; a boxed clone cannot have brought it on by showing its copy of the sign-in.
8. **Steam is stopped as the launcher's `stop_steam` does it (`launch-relaunched.sh:379-391`), by `bin/steam.sh
   stop <clone> <Steam's engine>`:** `steam.exe -shutdown` only if a `steam.exe` holds that prefix (with none
   up, the call itself becomes a Steam, #32); up to 60 s for the call to return and 20 s more for Steam to
   leave; then `wineserver -k` for that prefix only if a `steam.exe` still holds it or the call has not
   returned; a call still there, and anything of Steam's still holding the prefix, gets a plain TERM, never
   `-9`; run from the engine that prefix's Steam ran on, which the run's notes name (`engine-1116-dxmt` for the Wine 11
   clone as V1 to M2 used it, `wine.w10` for the Wine 10 clone; **for the Wine 11 clone made again in CX2,
   `engine-cx263` or `engine-cx263-d3dm30` as its `note.txt` says, and never an 11.16 engine:** the two builds'
   wineservers speak different protocol numbers (CX1), so a `-shutdown` from the wrong build cannot reach Steam,
   and `bin/steam.sh stop` would go on to `wineserver -k` and TERM, a hard stop; read in the script, not run), with the wrapper's library path set, and in the box like every script (1.6a). Never `kill -9` (`agent-brief.md:38-39`).
   **No Steam is started on that prefix again until no process holds it** (rule 1's check, on that prefix;
   `bin/steam.sh start` refuses): at NL1 the wineserver stayed about 30 s after `-shutdown` and then left by
   itself (`docs/plans/wrapper-opened-directly.md:307-308`). If something stays, and every holder is boxed:
   `bin/boxed.sh --timeout 45 <clone> <engine> wineserver -w`, then `bin/boxed.sh <clone> <engine> wineserver
   -k`, then the check again. After a box check on a new prefix `wineserver -w` returned on both engines (1.6a).
9. **A run is judged only by logs written after its start** (the time is written down first). Whether a
   variable reached a process is judged by its effect in those logs, never by `ps` (1.6).
10. **Nothing with an account identifier is copied into the repository.** Outputs stay in the probe folder;
    `load-probe.sh` writes its own to `<sm-state>/runs/`, which is outside the repository too. A capture is
    of the game's window only, and none is committed.
11. **A locked screen prevents captures**, and the microphone question from macOS can hold an unattended
    Steam start (1.9). So **each clone's first Steam start is made with James at the Studio**, and so is the
    first Steam start on each probe engine Steam runs on: `engine-1116-dxmt` (V1 to M2), and in CX2 `engine-cx263`,
    and `engine-cx263-d3dm30` if its fallback is taken. What window an offline Steam
    shows at a first start, if any, is not known (1.10 item 12), which is one more reason.
12. **No engine older than the one that last updated a prefix is ever started on that prefix** (1.7), **and no
    clone has an engine where a default would find it.** `bin/clone.sh` renames each clone's own
    `Contents/SharedSupport/wine` when it makes the clone (1.6a): to `wine.w10` in the Wine 10 clone, the only
    engine ever started on it, and to `wine.w10-unused` in the Wine 11 clone, which is never started on Wine 10.
    `load-probe.sh:44` and the launcher's `:92` both fall back to `$SS/wine`, and with the folder renamed they
    find no engine there: so no default starts Wine on a clone, on the wrong engine or outside the box (rule 5).
    Every start on a clone names its engine. **Nor is an engine of another build line started on a prefix:** once
    CrossOver's 11.0 has updated the Wine 11 clone's prefix (CX2 step 2), no `engine-1116-*` is started on it,
    although 11.16 is the higher number: the wineservers speak different protocols (CX1), and an 11.16 update
    over a CrossOver prefix was never measured. A later 11.16 probe needs the clones made again. Both clones also carry the real wrapper's `wine.d3dm21-BAK` (1.9):
    no start ever names it as an engine.

## 4. Probes

Order: M0a and M0 (reading, done), S0 (run 2026-12-10, failed, superseded), S0b, then route 2 (V1 to V4), then route 1's crash probes (M1, M2) only as
section 2 says (both ran on 2026-12-19), then, by D20, option B's two probes CX1 and CX2. Each "decides" is what the outcome is used for.

**Every probe that starts Wine begins the same way,** whether its steps name it or not: rule 1's check, with
James told that nothing else starts a Steam on the Studio; rule 4's gate and backup, if it is the day's first
probe or the real wrapper's Steam has run since the last gate; and every start through the probe's scripts, which
put it in the box and check the box themselves (1.6a), with `bin/steam.sh watch` beside every start of Steam. **There is no sign-in to wait for:** in the box an OK
sign-in is a finding (rule 7). What is waited for is a `steam.exe` holding the clone's prefix, for at most ten
minutes (the launcher's whole wait, `launch-relaunched.sh:154`; the microphone question may hold it, `:144-153`).
A Steam that left while that question was open (it gives up about three minutes in, `:149-150`) is started once
more, once no process holds the prefix, and that is written down; one that leaves a second time ends the probe.
**A window of the clone's Steam** (a sign-in window, a question about offline mode, an error) is read aloud by
James and written down, and nothing is typed in it; what it means is in S0b's "Decides".

**The pieces S0b and V1 make, used by every later probe:**

| Name in `probe-d3d12/` | What it is | Used for |
|---|---|---|
| `scratch-w11.app` | a clone of the game's wrapper made for the box (rule 5): manifest in place, offline mode set, `wineskinlauncher` renamed, its own engine folder renamed `wine.w10-unused` | made in S0b; first started in V1; V2, V3's vkd3d leg, V4, M1, M2. **Made again at CX2 step 1** (D23): from then its prefix goes from Wine 10 to CrossOver's 11.0, and no 11.16 engine is started on it; CX2, and CX3's Wine 11.0 leg |
| `scratch-w10.app` | a second such clone; its own engine folder is renamed `wine.w10`, and only that engine ever starts on it | S0b, V3's D3DMetal leg; CX2 step 0a if D27 says yes; made again at CX2 step 1 and not started in CX2. CX3's Wine 10 leg (its first start). |
| `box/` | `net.sb`, `nettest.c`, `nettest.exe`, `RESULT.md`, the stand-in `fakeapp.exe`, `lsopen-test.sh` and the kept test output (1.6a) | every start on a clone; the tests |
| `engine-1116-dxmt` | a `cp -Rc` clone of the 11.16 engine, unchanged | Steam, on the Wine 11 clone |
| `engine-1116-vkd3d` | a `cp -Rc` clone of the 11.16 engine with the rebuilt tree's `dxgi.dll` and `d3d11.dll` in place of DXMT's, and its `d3d10.dll` and `d3d12.dll` in place of the engine's own (V1 step 2) | `Mars.exe` only, in V1 to V3 |
| `build/` | the Wine 11.16 trees rebuilt on 2026-12-05 (D14), 7.3 GB: `wine-11.16/` (the stock source), `wine-11.16-dxmt/` (patched in `dlls/winemac.drv` and `dlls/win32u` only), `wine-1116-build/` (compiled from the patched source) and `engine-1116/` (assembled, with DXMT's `dxgi.dll` and `d3d11.dll`) | `wine-1116-build/` is the source of V1 step 2's four DLLs, which are Wine's own; `wine-11.16/` is the stock source of 1.5, to read. `build/engine-1116/` is never V1's source |
| `engine-1116-vkd3d-mvk142` | a clone of the last, for V4 | `Mars.exe` only, in V4 |
| `engine-1116-d3dm30` | a clone of the 11.16 engine with D3DMetal 3.0 and the side DLL | `Mars.exe` only, in M1 and M2 |
| `cx1/` | CX1's download, the unpacked Wine tree of CrossOver 26.3, the objects of its compile, the build script and logs, the engines' sums, the judge and its typed test folders | CX1; read again if CX2 faults |
| `engine-cx263` | Wine 11.0 compiled in CX1 from CodeWeavers' archive, with no patch of this project, no DXMT and no D3DMetal | Steam, on the Wine 11 clone made again in CX2 |
| `engine-cx263-d3dm30` | a clone of the last made by `tools/make-engine.sh`, with D3DMetal 3.0 and no side DLL | CX2's prefix update and `Mars.exe`; Steam only as CX2 step 4's fallback |

The four 11.16 engine clones come from one engine by `cp -Rc`, so their `wine.inf` times are equal and a switch
between them runs no second prefix update (1.7). Each engine clone is checked for that before use. **The two CX
engines are a pair of their own:** the second is a clone of the first, their `wine.inf` times are checked equal
at CX1 step 7, and neither is ever used on a prefix beside an 11.16 engine (rule 12).

### M0a. Route 1: which table entries the installed D3DMetal calls (reading; no download, no start)

- **Needs:** nothing. Unattended.
- **Steps:** `otool -tV` on all five files of the game wrapper's engine that hold `macdrv_functions` (1.3):
  `lib/external/libd3dshared.dylib` and `lib/wine/x86_64-unix/atidxx64.so`, `d3d11.so`, `d3d12.so`,
  `dxgi.so`, each read in place. In each: find every load of the symbol (in `libd3dshared.dylib`,
  `GetMacDRVFunctions()` and its one call site), and list every offset from the table's pointer that is
  loaded or called, and every field offset of the record that is read after `get_win_data` returns.
- **Pass:** not a gate. For each of the five files, a list of table offsets and record offsets, each with
  its address in the file.
- **Decides:**
  - An offset of 0x50 or more is called in any of the five: the installed D3DMetal itself reads past our
    table. The table question of 1.3 is answered without CodeWeavers' file.
  - Only offsets below 0x50, **in all five files**: the table's length is not the cause; the record and the
    tenth entry remain. If one file could not be read to the end, this branch does not hold.
  - Record offsets 0x00 (`hwnd`) or 0x08 (`cocoa_window`) are read: the empty record is confirmed as a
    difference D3DMetal meets.
  - The calls go through another library, so that the list cannot be made: said so, and M0 and M2 carry it.

### M0. Route 1: the table, from CodeWeavers' own archive (reading; one download)

- **Needs James's word for the download:** `crossover-sources-26.3.0.tar.gz`, 149,054,023 bytes,
  `https://media.codeweavers.com/pub/crossover/source/` (linked from
  `https://www.codeweavers.com/crossover/source`). Unpacked in its own empty folder under `probe-d3d12/`;
  nothing in it is run. Unattended.
- **M0a and M0 run before S0, in either order, whatever route 2 says.** M0 starts nothing, and C83's correction and #21's public wording
  ("likely a winemac per-window layout mismatch") must rest on CodeWeavers' own file, not on a mirror (D6,
  D9, D12).
- **Steps:** compare `sources/wine/dlls/winemac.drv/d3dmetal.c`, `d3dmetal_objc.m`, `macdrv.h` and the
  callbacks in `dllmain.c` with 1.3's table. Read how CrossOver's ntdll supplies `__wine_unix_call`. List
  every winemac file CrossOver changed for D3DMetal.
- **Pass:** not a gate. 1.3 confirmed or corrected, line by line, with the archive's SHA-256 written down.
- **Decides:** the wording of C83's successor row and of #21's correction; the size of route 1's build;
  whether the side DLL is still the right answer for the ntdll import.

### Results of M0a and M0 (2026-11-30, unattended, nothing started; on James's word)

**M0a** (`<sm-workspace>/probe-d3d12/m0a/RESULT.md`): branch (b) holds. `atidxx64.so`, `d3d11.so`, `d3d12.so`
and `dxgi.so` are symlinks to `lib/external/libd3dshared.dylib` (95,952 bytes), read to the end of its text.
It fetches the table once with `dlsym(RTLD_DEFAULT, "macdrv_functions")`; `GetMacDRVFunctions()` is exported
and never called. Only `WineSwapchainCallbacks::InitializeForHWND` (0x53f0) uses the table:

| Address | Table offset | Our entry |
|---|---|---|
| 0x5413 | 0x00 | `macdrv_init_display_devices`, called with 0 |
| 0x541c | 0x08 | `get_win_data(hwnd)` |
| 0x542f | 0x20 | `macdrv_create_metal_device` |
| 0x543d | 0x30 | `macdrv_view_create_metal_view` |
| 0x544b | 0x38 | `macdrv_view_get_metal_layer` |
| 0x5592 | 0x10 | `release_win_data` |

One record read: 0x18 (`client_cocoa_view`) at 0x5423, with no null check. The null entry at 0x48 is not
called; no offset at or above 0x40 is used; record fields 0x00 and 0x08 are not read. Not determined: whether
the D3DMetal framework itself reaches the table or the record (no `macdrv` string in it, no import of
`GetMacDRVFunctions`, and the record is released before `InitializeForHWND` returns).

**M0** (`<sm-workspace>/probe-d3d12/m0/RESULT.md`): CodeWeavers' `crossover-sources-26.3.0.tar.gz`, 149,054,023
bytes, its SHA-256 written there. CrossOver 26.3.0 is **Wine 11.0**. Its `d3dmetal.c` is byte-identical to the
mirror's, so 1.3's reading of the table and the record now rests on CodeWeavers' own file. Its ntdll exports
`__wine_unix_call` itself (`ntdll.spec:1773`, `loader.c:4016-4023`, "CW HACK 22435: Needed by D3DMetal PE
DLLs"): CrossOver answers C83's first layer inside ntdll. Eight winemac files mention D3DMetal:
`macdrv_cocoa.h`, `d3dmetal_objc.m`, `d3dmetal_objc.h`, `macdrv.h`, `cocoa_window.m`, `d3dmetal.c`,
`Makefile.in` and `window.c`.

**What follows (inference):** the C83 fault is not explained by the table or the record's layout. What is left
on this path is `get_win_data` returning NULL (the read would be at 0x18, not 0), a NULL `client_cocoa_view`
(handed on to entry 0x30), what the six entries do on 11.16 (for one, entry 0x00 rebuilds the display list), or
a fault outside this library: M1's trace and M2 carry it. For M1, CrossOver's ntdll export is a candidate in
place of the side DLL, which D5 may revisit. C83's likely cause is withdrawn in the register (C92), and the
correction was posted on #21 on James's word on 2026-12-01 (D12; https://github.com/macgameport/1launcher/issues/21#issuecomment-7299559361).

### S0. The two scratch wrappers with the manifest moved out (RUN 2026-12-10, FAILED; superseded by S0b)

**Kept as the record of what was run; nothing here is to be followed.** Its full text, as checked on 2026-12-05,
is this file at `21620cd`. Its result is "S0's result" below, and C95. In short, so that the result's step
numbers can be read:

1. Rule 1's check of that time (every Steam of the account down), rule 4's gate and backup, `bin/winlist` built.
2. Both clones made by `cp -Rc`, lock, `.crash` and marker keys removed, **`appmanifest_3215050.acf` moved out
   of each into the probe folder**, the build written down.
3. Each clone's saves folder and `userdata/<id>/3215050/` compared with the gate's listing (name, size, SHA-256,
   time), and `unsynced` on the clone printing nothing.
4. On `scratch-w10.app`: line counts noted, Steam started on its own Wine 10 engine, an OK sign-in waited for,
   60 s more, `cloud_log.txt` read.
5. The autosave option read aloud; `Mars.exe` started with the click helper; a save loaded, looked at, the game
   quit from its menu.
6. The positive control: at the exit at least one file differs from its `remotecache.vdf` entry (`account.dat`
   and `account.dat.bak` expected).
7. Steam's answer waited for as the launcher waits (30 s, 5 min once an upload starts), both logs read from the
   noted counts, Steam stopped.
8. A second Steam start and a second reading. 9. The saves compared with the listing again. 10. The Wine 11
   clone's engine folder renamed.

**Its pass** asked for no line with `[AppID 3215050]` after the noted count in either reading, under an OK
sign-in. **Its "Decides" for what happened:** a line for the game is a stop and D4, and James starts the game on
the MacBook only after the Studio's real wrapper has reported `current`; on any stop both clones stay,
unstarted, until D4 is decided. It answered 1.10 item 5.

### S0b. The two clones in the box, and the proof that they cannot reach the cloud

**What S0b risks.** If the box holds for Steam as it was measured for a Wine program, nothing. If it does not,
the worst case is S0's and a little more: the clone's two account files go up, and if the game made an autosave
in step 6, that goes up too and the game's rotation deletes an old autosave in the cloud (1.8). The backup of
step 1 holds every file as it was, and the watch of step 5 stops Steam within 30 s of the first sign. S0 is also
S0b's control from the other side: **the same two files, in a clone made the same way but left on the network,
went up at the game's exit (C95).**

- **Needs:** James's word for the run (D17, given 2026-12-11). D16 and D19 answered (2026-12-11), and
  the Trash emptied by James (D19). No download and no compile (`box/nettest.exe` and `box/fakeapp.exe` are
  built). James, at the Studio or over Screen Sharing (as decided for S0 on 2026-12-05), for steps 1, 5, 6 and
  11, and for step 9 if step 5 needed a click.
- **What James is told before step 5.** The microphone question may come, and it may name a program other than
  Wine or Steam: either answer is safe. macOS may ask whether the program may find devices on the local
  network: either answer is safe too (the box is not that setting). If Steam shows a window, he reads it aloud
  and clicks nothing until it is written down; the only button he may click is one that keeps Steam offline
  (Steam's usual wording is "Start in Offline Mode"; not seen here), never one that goes online or tries again,
  and nothing is typed. A save made in a
  clone, and any option changed there, is lost with the clone.
- **Steps:**
  1. Rule 1 in its strict form: every Steam of the account down on the Studio, the macOS Steam too (`pgrep -x
     steam_osx` prints nothing); James told that nothing else starts one; and his word that the game and Steam
     are quit on the MacBook and that Mac is shut down, until step 11 has been read. S0's two clones are ended
     with `bin/end-clone.sh w10` and `bin/end-clone.sh w11` (D19). `bin/gate.sh <run folder>`: the two verdicts,
     the saves against the cache, no waiting update, the build, the backup with its listing, the cloud log's
     line count and first-line checksum, and **the cloud's change number, N0** (194 on 2026-12-10, if nothing is
     played before). It writes `gate.txt` itself. The MacBook's saves are not copied for S0b (D18 says why).
  2. `bin/clone.sh <the gate's run folder>` makes both clones for the box (1.6a's table). It prints counts only.
  3. The comparison, which `bin/clone.sh` makes and prints: each clone's saves folder and its
     `userdata/<id>/3215050/` against the gate's listing, every name, size, SHA-256 and modification time equal
     (a time that differs means a plain copy was made, and the clone is not started), and `unsynced` on the clone
     printing nothing. By hand: neither clone has a `Contents/SharedSupport/wine` or a `wineskinlauncher`, each
     has `BOXED-ONLY`, and the manifest in each shows `StateFlags` 4 (read with `acf`; nothing else of it is
     read).
  4. **The check is seen to go red that day, before it is trusted:** `bin/test-box.sh all`, its output kept in
     the run folder. It starts nothing on a clone's prefix: it copies the scripts into a test tree in `/tmp` and
     runs them on fakes, on both engines (1.6a). Wanted: its last line reads `0 not ok` and `processes left on
     the test tree: 0`. Nobody types an unboxed `wineserver` by hand: the red cases are the script's.
  5. `RUN=<run folder> bin/steam.sh start scratch-w10.app scratch-w10.app/Contents/SharedSupport/wine.w10`, and
     `bin/steam.sh watch` with the same arguments and the same `RUN` beside it, for as long as anything holds
     the prefix. `RUN` is written as a full path (the scripts make a relative one full, from the folder they
     were called in). `start` makes the box
     check on the clone's own prefix before Steam and refuses unless it holds. Section 4's opening holds for
     the wait and for a window. Once a `steam.exe` holds the prefix: three minutes, the window list read every
     30 s (`bin/winlist`), then `bin/steam.sh status`.
  6. James reads the autosave option aloud. `bin/game.sh` with the same arguments (Wine 10, the D3DMetal
     variables, the click helper); it makes the box check through the wineserver Steam runs on, before the game
     and after its exit. At the menu James says whether the expansions show as his, loads the 1.2.0 colony he
     made on 2026-12-09, looks for two minutes and quits from the menu.
  7. **The positive control.** At the game's exit `RUN=<run folder> bin/saves.sh <the same two arguments> <the
     gate's run folder> after-game` lists the clone's saves folder and must print `CONTROL: HELD`: at least one
     file there differs from the gate's listing (`account.dat` and `account.dat.bak` are expected, and the line
     says how many of the changed files are account files). The count of `unsynced` against the clone's
     `remotecache.vdf` is written beside it. Nothing is listed by hand: a shell standing in the prefix could
     read as a process that is not boxed and stop the run, and the script runs in the box. That shows there is
     something to send; that an unboxed Steam sends exactly these is S0's result.
  8. **Five minutes with Steam still up** (the launcher's longest wait for an upload,
     `launch-relaunched.sh:591-596`), the watch running. `bin/steam.sh status`; `box-after.txt` and
     `net-outside.txt` read. `bin/steam.sh stop` (rule 8), which also keeps both logs' lines since the start in
     the run folder; wait until no process holds the prefix.
  9. **A second start, of Steam alone,** which now holds changed files it could not send, in a run folder of its
     own: `start`, `watch`, five minutes, `status`, `stop`.
  10. The clone's saves against the gate's listing, by `bin/saves.sh` again with the label `end`: what changed
      is written down from `saves-end.tsv` (the two account files; an autosave, if the game made one). The kinds of line an offline Steam wrote into its two logs are written
      down without ids from the copies step 8 and step 9 kept (they may hold ids; no line is quoted), and
      `bin/steam.sh status` gets its patterns for them (1.10 item 14).
  11. **The cloud's own answer.** James starts the real game through its app, an ordinary start. **Once the
      game's menu is up:** `bin/cloud-after.sh <the gate's run folder>`. `CLOUD: NOT YET` means it is run again
      a minute later; it is never read as a pass. It must say `CLOUD: UNCHANGED`. The launcher must have asked
      no login and reported `current`. After that the MacBook may be used again.
- **Read:** `box-check.txt`, `box-after.txt`, `net-outside.txt`, `listeners.txt` and `watch.txt`; the window
  list; the game's log, and what it says of Steam and of the expansions; the saves listings; the kept lines of
  the two logs; **whether Steam tried to connect at all** (`status`'s count of `connection_log.txt` lines since
  the start, and what kinds they are): if it never tried, S0b has shown offline mode and not the box, and that
  is said; whether Steam made `steamapps/downloading/` entries or changed the manifest (not expected in the box;
  a finding); how long Steam took to hold the prefix; whether the picture and the clicks were as in S0 (graphics
  in the box, 1.10 item 13).
- **Pass, all of:** step 4's run ended with nothing not ok; the box check held on the clone, before Steam and
  through the live wineserver before and after the game, **with the network up outside the box before and
  after each script** (`net-outside.txt`); Steam ran and the game started with nothing typed; the menu was
  drawn; **the real save loaded, expansions and all**; the control held; no finding in `status` or `watch` in
  either start (no line of a server's answer, no sync or upload line for the game, every process boxed, no
  connection outside localhost); and step 11 read `CLOUD: UNCHANGED`, no login, `current`.
- **Decides:**
  - **Pass:** both clones are taken as safe **in the box and nowhere else** (rule 5). D18's lighter rules apply
    from then on, if James has said so. V1 may run, and brings its own box check for its engine.
  - **Step 4 shows a check not ok:** nothing was started on a clone's prefix. The scripts are mended, the
    mutants run again, and the step is repeated.
  - **`BOX: VOID` at step 5 or 6:** the control outside the box did not reach 1.1.1.1:80. The network was down,
    or a VPN on the Studio blocks that connect (1.6a): the step waits; nothing is started on a void check.
  - **Steam starts with no window and the game runs:** the hypotheses of 1.8 hold, for a first start and a second.
  - **Steam shows a window that only asks about offline mode,** with a button and nothing to type: James may
    click the button that keeps it offline, on his own word at the screen, and it is written down. If the rest
    passes, S0b passes with that click, and every Steam start in a clone then needs him there (M1's unattended
    run with it).
  - **Steam shows a sign-in window, says it must be online, or leaves:** offline mode is not to be had from a
    copy in this way. Nothing is typed. Stop; D4 again. The one thing left to measure in the box would be the
    game with no Steam at all (1.10 item 7), on James's word.
  - **The game starts and the save is refused for missing content, or the expansions do not show:** the manifest
    was not what S0 lacked, or an offline Steam does not vouch for them. S0b has then passed in all but the
    save, and **V1 runs only on James's word for that** (it needs a menu, not a save). V2 and V3 need colonies:
    put to James, with the one way open in a clone, a colony begun there (rule 6, after D18), which is not his
    late colony.
  - **The game does not start, or says Steam is not there:** stop; D4.
  - **The picture or the clicks fail in the box where S0 had them:** a finding about the box, not about a
    route; stop; D16 again.
  - **A finding from the kernel's side** (`unboxed-process`, `connection-outside-localhost`, a box check that
    is `BROKEN`): the box did not hold. Rule 7's stop: Steam stopped, both clones ended, the real wrapper's
    start checked before the MacBook is used. D4 and D16 again.
  - **A finding from the logs alone** (`log:server-answered` or `log:cloud-sync`, with every process boxed, no
    connection outside localhost and the box check holding): the run stops and Steam is stopped, **but the
    clones are not ended yet.** The kept lines are read first: what an offline Steam writes is not known, and a
    line that matches may be its own word and no server's. Then step 11 decides, on the same day.
  - **Step 11 says `CHANGED`:** the cloud moved between the gate and the real wrapper's start. With a finding
    from the kernel's side it is the box. **With every kernel and log reading clean it is not attributable**
    (on 2026-12-10 the cloud went from 190 to 191 while the MacBook was said to be closed, and the uploader
    was never found), **and it is a stop all the same:** nothing runs until James has decided.
  - **A login asked at step 11:** costs no save (rule 7). It is written down, James signs in through the
    launcher's own start, and `bin/cloud-after.sh` is read after that; S0b's pass then lacks "no login", which
    is put to James with the rest clean (a boxed clone cannot have shown its copy of the sign-in).
  - **The control did not hold:** S0b has shown nothing about an upload; put to James, and nothing later runs.
  - **Step 11 still says `NOT YET` when James quits the real game:** no reading. It is not a pass and not a
    finding: a stop, put to James (the log is kept; a second ordinary start may be read the same way, on his
    word). The MacBook stays shut down until it is decided.
  - **`watch` ends with exit 3 on leftovers:** no finding so far, but something still holds the prefix with no
    Steam. Rule 8 ends it; the next start waits until nothing holds the prefix.
  - **On any stop:** Steam is stopped (rule 8), no process holds either clone's prefix, and the clones are ended
    or stay unstarted as James says.
- **Also answers:** 1.10 items 12 and 14, and item 13 for the Wine 10 engine.

### V1. Route 2: does a device exist, and does a frame appear (11.16, vkd3d 2.0, MoltenVK 1.2.10)

- **Needs:** S0b passed, or passed in all but the save, on James's word (S0b's "Decides"). The stock DLLs of step 2 come from the rebuild of 2026-12-05 in `probe-d3d12/build/`
  (D14: one download and one compile, both done); V1 itself fetches and compiles nothing. James at the
  Studio: the first start of Wine 11 on the
  clone asks the Wine Mono question, Steam's first start on `engine-1116-dxmt` may ask about the microphone, and
  what appears is judged by looking.
- **Steps:**
  0. As every probe begins (section 4's opening): rule 1's check, and rule 4's gate and backup. `scratch-w11.app`
     is used as S0b made it; it is not brought level (rule 4).
  1. Make `engine-1116-dxmt`: `cp -Rc` of the 11.16 engine from the wrapper of Cities: Skylines II, unchanged.
  2. Make `engine-1116-vkd3d`: a second `cp -Rc` of the same engine. In its `lib/wine/x86_64-windows/`, replace
     four files with the rebuilt tree's
     (`<sm-workspace>/probe-d3d12/build/wine-1116-build/dlls/<name>/x86_64-windows/`, never
     `build/engine-1116/`), keeping each replaced file beside it as `<name>.dll.engine-own`: `dxgi.dll` and
     `d3d11.dll`, which in the engine are DXMT's, and `d3d10.dll` and `d3d12.dll`, which in the engine are
     Wine's own already (1.5) and are replaced only so that all four come from the build tree and pass the same
     check. The swap leaves `wined3d.dll`, `d3d10core.dll`, `d3d10_1.dll` and the unix side as the engine's,
     which were built from the same source; and the `i386-windows` pair of `dxgi.dll` and `d3d11.dll` stays
     DXMT's, a consistent pair, which `+loaddll` would show if a 32-bit process loaded it. `Mars.exe` reaches
     `libxess.dll`, `nvngx.dll`, `PDXSDK.dll` and `steam_api64.dll` by name, and any of them, or a child
     process, may load `d3d11`; DXMT's would then meet Wine's `dxgi.dll` (1.5). **Check each of the four by
     origin, not by size** (1.4): `strings <file> | grep -c IMTLDXGIAdapter` is 0, and `cmp` says the file in
     the engine equals the one in the build tree. Also run the `IMTLDXGIAdapter` count on the engine's
     `d3d10core.dll` and `d3d10_1.dll`: 0 is expected; any other number is written down, and that file is
     replaced from the build tree too. Check that both engine clones' `wine.inf` times are equal.
  2a. **The box on the 11.16 engine:** measured on 2026-12-10 for `build/engine-1116`, and `bin/test-box.sh
     wine` shows it again on the day (S0b step 4; it reads that engine). `engine-1116-dxmt` is another build of
     the same source: its own first `BOX: HOLDS` is step 4's, on the updated prefix. Anything else there: stop;
     V1 does not go on until the box is understood on this engine.
  3. One controlled `wineboot -u` of `scratch-w11.app`'s prefix on `engine-1116-dxmt`, **in the box, through
     `bin/boxed.sh scratch-w11.app engine-1116-dxmt wine64 wineboot -u`** (the clone and the engine named from
     the probe folder, 1.6a; never typed as a bare `wine64` line: rule 5), its text and output kept in `runs/V1-<stamp>/wineboot.txt`, with nothing holding that prefix, and
     with James answering Wine Mono's question as he chooses. A prefix update in the box is not measured (1.6a);
     if it asks for the network it does not get it, and that is written down. Its environment, which `env.sh`
     sets: `WINEPREFIX` the clone's prefix,
     `DYLD_FALLBACK_LIBRARY_PATH` the clone's `Contents/Frameworks`, then the engine's `lib`, then
     `/usr/lib:/usr/local/lib`, and no sync variables. It has a bounded end, as the build script's own prefix
     update has (`cities-skylines-2/scripts/build-engine-1116.sh:208-222`): the update is finished when
     `wineboot` returns; then `bin/boxed.sh --timeout 30 scratch-w11.app engine-1116-dxmt wineserver -w`, and
     the same with `wineserver -k` if the session is still up (after a prefix update `services.exe` may never
     leave by itself, `build-engine-1116.sh:212-213`); then no process holds the prefix. Write down what it asked, and how long it took until
     `wineboot` returned.
  4. `bin/steam.sh check scratch-w11.app engine-1116-dxmt` on the updated prefix (`BOX: HOLDS`), and no process
     on the prefix afterwards (rule 8's last lines). Then the clone's Steam **on `engine-1116-dxmt`** with
     `bin/steam.sh start`, and `watch` beside it. Section 4's opening holds for the wait and for a window; three
     minutes, the window list, `status`, as S0b step 5.
  5. Start `Mars.exe` **on `engine-1116-vkd3d`**, with no `D3DMETAL` and no sync variables, with
     `WINEDEBUG=+d3d12,+dxgi,+vkd3d,+loaddll,err+d3d,err+all`, with `VKD3D_DEBUG` not set (1.5), **and with the
     click helper not started (`bin/game.sh`'s `--no-helper`, 1.6), so that 1.10 item 11 is answered; if James's
     clicks miss, Option+Return twice (`launch-relaunched.sh:580`), and failing that one more run with the
     helper.** That the variables are absent is judged by the log, never by `ps` (rule 9). The log's size is
     written down; if it passes 2 GB the run is ended early (with `+vkd3d,+d3d12,+dxgi` a three-minute run can
     be gigabytes).
  6. Three minutes, or until the menu. James says what he sees. Quit from the menu, or close the window.
  7. At the game's exit: if the click helper ran, wait for it to leave, or end it with a plain `kill` after 8 s
     (`launch-relaunched.sh:585-589`); list the clone's saves (rule 6); five minutes with Steam up and `bin/steam.sh status`, as S0b step 8
     (rule 7); stop Steam
     (rule 8) and wait until no process holds the clone's prefix. A second run, for the caps override (Decides)
     or with the helper (step 5), repeats steps 4 to 7. The two engine clones and `scratch-w11.app` are kept for
     V2; the run's folder keeps the logs.
- **Read:**
  - `+loaddll`: that `dxgi.dll`, `d3d12.dll` and `wined3d.dll` are the engine's builtin ones, and whether
    `d3d11.dll`, `d3d10.dll` or `winemetal.dll` is loaded by any of the game's processes;
  - `D3D12CreateDevice`'s `minimum_feature_level` (`d3d12_main.c:316-317`);
  - vkd3d's lines for the feature level, the shader model and the resource binding tier, its
    `Feature level ... is not supported` and its `is not supported` warnings (`device.c:1408`, `:1910`);
  - the `[mvk-info] MoltenVK version` line, and MoltenVK's extension list as this run prints it, which is
    kept in the run's folder (the list 1.4 cites is in the Trash);
  - whether James's clicks landed with no click helper running (1.10 item 11; step 5);
  - the game's own log, the window list (title and size), `cloud_log.txt`, `connection_log.txt`, the saves
    listing.
- **Pass:** a device is made, the game's window appears, and the main menu is drawn.
- **Decides:**
  - Pass: go to V2.
  - **A finding in `status` or `watch`:** rule 7's stop. Not a verdict on route 2.
  - **Steam on `engine-1116-dxmt` does not come up as it did on Wine 10 in S0b** (it leaves, or shows a window
    S0b did not see): the prefix update is the suspect, since this engine runs Steam daily on its own
    prefix. Not a verdict on route 2. Make the scratch wrapper the other way
    (D3, with its own conditions) and repeat. That this engine runs Steam in the box at all is not measured
    either (1.10 item 13): the same start outside the box is not the way to find out (rule 5).
  - **`+loaddll` shows DXMT's `d3d11.dll`, or `winemetal.dll`, loaded in one of the game's processes:**
    written down with the process and the module that asked for it. Not a verdict on route 2: the probe
    engine still held a DXMT piece on the game's path.
  - **The game fails before any `D3D12CreateDevice` line:** the prefix update, or Wine's `dxgi` or `wined3d`,
    is suspected. `+loaddll` and the `err` lines say which module. Not a verdict on route 2.
  - **No device and no vkd3d line, because Wine's dxgi factory (`wined3d_create(0)`), wined3d's adapter, or
    the Vulkan surface of this winemac failed first:** a finding of its own, about Wine's graphics start on
    this engine, and not a verdict on route 2. It is written down with its lines and goes to the build plan.
  - `E_INVALIDARG` on the feature level: run once more with `VKD3D_CAPS_OVERRIDE=feature_level=12.0` (or the
    level the log shows it asked for; `resource_binding_tier=` too if the log names it). Menu then drawn: go
    to V2, with the override recorded as part of the route. Still no device: route 2 fails at V1 on vkd3d
    2.0 over MoltenVK, and a newer MoltenVK cannot change that (V4).
  - The log asks for a shader model above 6.0, or an interface above `ID3D12Device9`: recorded as a limit of
    vkd3d 2.0; only a Wine 11.23 build (vkd3d 2.2, shader model 6.2) could differ, and that is section 6.
  - A crash after the device: the log's last vkd3d and MoltenVK lines are the finding; V4.

**V1's result (2026-12-19, James at the Studio): route 2 FAILS at V1, on a limit, not a fault.** Run folder
`probe-d3d12/runs/V1-20261219-190851/` (its gate PASS, backup `d3d12-probe-20261219-190852`); the game's build 27381670;
`scratch-w11.app` as S0b made it. James's word: "Run V1 now".

- *Steps 1 and 2:* both engine clones made from the wrapper of Cities: Skylines II (`wine-11.16`). In
  `engine-1116-vkd3d` the four DLLs each have 0 `IMTLDXGIAdapter` and `cmp` equal to the build tree; the replaced
  `dxgi.dll` and `d3d11.dll` had 20 and 4 (DXMT's); the engine's `d3d10core.dll` and `d3d10_1.dll` have 0; the two
  `wine.inf` times are equal.
- *Step 2a:* `test-box.sh all` ran the same day at S0b step 4 (124 checks, 0 not ok).
- *Step 3:* `wineboot -u` in the box returned 0 after 43 s. **No Wine Mono question** and nothing asked for the network;
  `wineserver -w` returned 0 and nothing held the prefix.
- *Step 4:* `steam.sh check`: `BOX: HOLDS`. A first `start` refused, correctly, because the check's idle wineserver still
  held the prefix; once it had left, Steam on `engine-1116-dxmt` came up in the box with **no window** in three minutes,
  every process boxed, 0 connections outside localhost, 0 answers, no cloud line for the game. So this engine runs
  Steam in the box (1.10 item 13).
- *Step 5:* `Mars.exe` on `engine-1116-vkd3d`, no click helper, `WINEDEBUG` as written, no `D3DMETAL` (the run's
  `game-env.txt`). `+loaddll`: `d3d12.dll`, `dxgi.dll` and `wined3d.dll` builtin; **no `d3d11.dll`, `d3d10.dll` or
  `winemetal.dll` loaded**. `D3D12CreateDevice` asked for `minimum_feature_level` 0xb000 (11_0). MoltenVK 1.2.10.
  **vkd3d made a device, at a max feature level of 11_0**, with resource binding tier 1 and heap tier 2; its warnings
  name what MoltenVK lacks: geometry shaders, stream output, depth clip enable, shader cull distance, pipeline
  statistics queries, sampler min/max reduction, zero-initialised workgroup memory, and viewport sub-pixel bits below
  11_0's requirement. The game then showed its own dialog, read by James: **"Your GPU and drivers do not meet some
  requirements (DirectX 12, Shader Model 6.6)"**; he pressed OK and the game exited (rc 255). The log has no line for
  the shader-model query itself. The log is 760,977 bytes; the extension list MoltenVK printed is in it.
- *Step 7:* the clone's saves against the gate's: 2 changed (the two account files; the real wrapper's had moved at
  S0b step 11, after the clone was made), 0 new, 0 gone; `CONTROL: HELD`. The box held before and after the game. Five minutes with Steam up, then `status` (19:23): every process boxed, 0 connections outside localhost, 0 answers, 41 cloud lines for the game and none a sync or upload; Steam stopped, 0 processes left on the prefix.
- *So, by "Decides":* the game asks for Shader Model 6.6. That is above vkd3d 2.0's, and above the 6.2 that a Wine
  11.23 build would bring (section 6), and `VKD3D_CAPS_OVERRIDE` sets a feature level and a binding tier, not a shader
  model; so the override run is not made. **Route 2 on Wine's own vkd3d is closed for this game.** V2 to V4 are not
  run. What is left: route 1 (M1, M2); and, as 1.5 says, vkd3d-proton is the next thing to read about, not to probe from this plan (by its makers' account it asks more of Vulkan than MoltenVK offers, not verified here).
- *Kept:* `scratch-w11.app` and `engine-1116-dxmt` for route 1 if it uses them; `engine-1116-vkd3d` until the next
  step is decided, then offered for the Trash; the run folder (text only).

### V2. Route 2: is the picture right (James at the Studio, looking)

- **Needs:** V1 passed. No download.
- **Steps:** Steam on `engine-1116-dxmt`, the game on `engine-1116-vkd3d`, both in the box, as V1. Load a save that holds a
  landscaping project (the case D3DMetal 2.1 failed), and a late colony. For each: look at the map, the
  domes, the user interface, the overview map and a dust storm if one comes; move the camera for two
  minutes; open the build menu. Capture the game's window only. Quit from the menu without saving.
- **Read:** James's word per item; the captures; new warnings in the log; `cloud_log.txt`; the saves listing
  (rule 6).
- **Pass:** nothing black, missing, or flickering that the real wrapper does not show, in both saves.
- **Decides:** pass: V3. A fault: it is written down with its capture and its log lines, and V4 is run
  before route 2 is judged.

### V3. Route 2: a first number, against D3DMetal (James at the Studio for each start and each load)

- **Needs:** V2 passed. No download. Not unattended: James loads the colony and sets the view for each leg.
- **Steps:**
  1. **The vkd3d leg, on `scratch-w11.app`:** Steam on `engine-1116-dxmt`, the game on `engine-1116-vkd3d`,
     started with `MTL_HUD_ENABLED=1`. James loads the late colony of V2 and sets a view; camera still, five
     minutes. `SM_WRAPPER=<probe-d3d12>/scratch-w11.app bash tools/load-probe.sh --attach vkd3d`. Quit from
     the menu; stop Steam.
  2. **The D3DMetal leg, on `scratch-w10.app`:** its Steam and the game on its own engine, `wine.w10` (rule 12),
     the game started with `MTL_HUD_ENABLED=1`. The same save, the same view, five minutes.
     `SM_WRAPPER=<probe-d3d12>/scratch-w10.app bash tools/load-probe.sh --attach d3dmetal`. Quit; stop Steam.
- **Why `SM_WRAPPER`, and why `--attach` always:** `load-probe.sh` finds the wrapper through `wrappers.sh find`
  (`:41`), which takes `SM_WRAPPER` as it is, and matches the game's process by that wrapper's `Mars.exe` path
  (`:76`). With `--attach` it starts nothing and only samples; without it, it runs the real launcher (`:125`),
  which is outside the box (rule 5). No engine is named: with `--attach` none is run. The
  counter is on screen only when the game was started with `MTL_HUD_ENABLED` (`:167`).
- **Read:** the two summaries (the game's processor share, the graphics card's load); the counter's frame
  rate off the window captures. Whether Metal's HUD draws over MoltenVK's layer is not known (1.10 item 6):
  if the vkd3d leg shows no counter, James reads the game's own, or the leg has no frame rate and says so.
- **Pass:** not a gate. The two legs side by side, and James's word on whether route 2's is playable (D8).
- **Decides:** which line of "What route 1 buys if route 2 works" applies.
- **Note:** compare only the two legs of one session, with nothing in front of the window and no Screen
  Sharing viewer (C89's caveat). Both legs run in the box, so what the box costs is in both; a number from
  here is not compared with one of the real wrapper.

### V4. Route 2 on a newer MoltenVK (only if V1 crashed after its device, V2 showed a fault, or V3 is too slow)

- **What it cannot do.** MoltenVK 1.4.2 has no `geometryShader` either, so the feature level stays 11_0, and
  the shader model is vkd3d's limit, not MoltenVK's (1.5). **V4 cannot raise the level or the shader model.
  It can only change drawing faults, crashes inside MoltenVK, and speed.**
- **Needs James's word for the download:** `MoltenVK-macos.tar`, 59,563,008 bytes, release v1.4.2,
  `https://github.com/KhronosGroup/MoltenVK/releases`. Unpacked in its own empty folder. Its library's
  x86_64 half is checked with `lipo -archs` before use; without one, V4 cannot run and says so. James at the
  Studio, as V1 and V2.
- **Steps:**
  1. Make `engine-1116-vkd3d-mvk142`: a `cp -Rc` of `engine-1116-vkd3d` with `lib/libMoltenVK.dylib`
     replaced by 1.4.2's.
  2. **Replace the clone's other copy too:** `scratch-w11.app/Contents/Frameworks/libMoltenVK.dylib`, kept
     beside itself under another name. That copy is the one the library path finds first (1.4).
  3. Repeat V1's steps 4 to 7 with the game on the new engine and, if it passes, V2. When V4 was reached
     for speed, run V3's vkd3d leg again on the new engine, in one session with a fresh D3DMetal leg.
  4. Put the clone's `Contents/Frameworks` copy back afterwards, so that later probes run on 1.2.10 unless
     V4 chose otherwise.
- **Pass:** as V1 and V2, **and it counts only if the log reads `MoltenVK version 1.4.2`.**
- **Decides:** whether MoltenVK's version changes a drawing fault or the speed. A fault that stays on 1.4.2
  is recorded as open for the build plan, which would try vkd3d 2.2.

### M1. Route 1: C83's crash again, with a trace that names the last call

- **Needs:** route 2 judged, per section 2. One compile, the only one in these probes besides the rebuild
  of the stock tree (D14): the archived side
  DLL (`d3dmu.c`, 41 lines, and a 4-line `.def`; Homebrew's `mingw-w64` is on the Studio). It is a small
  build and needs James's word as such (D5). No download: the D3DMetal pieces are the Wine 10 clone's own.
  No Steam starts on `engine-1116-d3dm30`. James for the `wineboot -u` of step 3; the run itself in hours
  named under D11, under `bin/steam.sh watch`, ended by the script after a fixed time if nothing faults. If
  S0b passed only with a click at Steam's start, James is there for that start too.
- **Steps:**
  1. Build the side DLL with the line of `tools/archive/wine11/d3dmu.c:13-14`, the sources read from
     `tools/archive/wine11/`, the output written into `probe-d3d12/` and **never into the repository**. Then
     `pe_patch.py stamp-builtin d3dmu.dll`.
  2. Make `engine-1116-d3dm30`: `cp -Rc` of the 11.16 engine. From `scratch-w10.app`'s engine copy in
     D3DMetal's four DLLs (`atidxx64.dll`, `d3d11.dll`, `d3d12.dll`, `dxgi.dll`), their unix halves
     (`atidxx64.so`, `d3d11.so`, `d3d12.so`, `dxgi.so`) and `lib/external/`. For each of the four DLLs:
     `pe_patch.py rename-import <dll> ntdll.dll d3dmu.dll`. Put `d3dmu.dll` beside them. Check that its
     `wine.inf` time equals `engine-1116-dxmt`'s.
  3. One controlled `wineboot -u` of `scratch-w11.app`'s prefix on `engine-1116-d3dm30`, through `bin/boxed.sh`
     as in V1 step 3, so that Wine finds the new builtin DLL (C83 (3)).
  4. In that prefix, through `bin/boxed.sh`, set `AeDebug`'s `Debugger` value to `winedbg --auto %ld %ld` (it is `false`, per C83's
     log), so that the fault prints registers, a backtrace and the module map, with no permission asked of
     macOS.
  5. Steam on `engine-1116-dxmt`; the game on `engine-1116-d3dm30`, both in the box, with `D3DMETAL=1 D3DMETAL_FORCE=1`, no
     sync variables (it is an 11.16 engine), and
     `WINEDEBUG=+macdrv,+seh,+module,err+all`. The table's wrappers each print a line when called
     (the built `macdrv_main.c`, `:690`, `:726`, `:737` to `:767`, as read on 2026-11-30 in a tree that is
     in the Trash now; before M1 the lines are read again in a winemac patched from
     `cities-skylines-2/scripts/`). If D5 is taken CrossOver's way instead (an ntdll that exports the
     function): `build-engine-1116.sh:105` names `scripts/wine-ntdll-unix-call-export.patch`, which is not in
     the repository; it would be written again from M0's CrossOver source (D15).
- **Read:** the last `get_win_data`, `macdrv_get_cocoa_window`, `macdrv_view_create_metal_view` and
  `release_win_data` lines before the fault; winedbg's registers, backtrace and module map; `cloud_log.txt`
  and the saves listing.
- **Pass:** the crash of C83 (5) happens again, the log shows which table entries were called before it, and
  winedbg's output names the module that holds the faulting address.
- **Decides:**
  - No table call before the fault: the cause is earlier than the record, and M2 is needed.
  - Calls seen, then the fault, and winedbg names the frame: which of 1.3's differences it is may already be
    clear with M0a's list; M2 only if not.
  - No crash at all: C83 does not repeat with Gcenx's pieces, and the game's picture is judged as in V2.

**M1's result (2026-12-19, James at the Studio): C83's crash repeats; no table call comes before it, and winedbg
could not attach, so M2 is needed.** Run folders `probe-d3d12/runs/M1-20261219-192317/` (Steam, the first game
start, the saves listing) and `M1-20261219-192317-b/` (the second game start). James's word: "run route 1 M1 now".
No gate of its own: V1's gate of the same evening is the reference (`saves.sh` against `runs/V1-20261219-190851/`).

- *Step 1:* `d3dmu.dll` built by the archived line into `probe-d3d12/m1/` (7,301 bytes), then `stamp-builtin`
  ("Wine builtin DLL" at 0x40). No warning from the compiler.
- *Step 2:* `engine-1116-d3dm30`, a `cp -Rc` of the 11.16 engine, with the four DLLs, their unix halves and
  `lib/external/` from the Wine 10 clone's engine; each DLL's import renamed (0 `ntdll.dll`, 1 `d3dmu.dll` after);
  `d3dmu.dll` beside them; `wine.inf` times equal to `engine-1116-dxmt`'s. **A fault of this build, found by the
  first start:** in the Wine 10 engine the four unix halves are links to `../../external/libd3dshared.dylib`
  (as `tools/make-engine.sh:131` makes them); `cp` followed the links and wrote four plain copies, whose
  `@loader_path` is `x86_64-unix/`, so `libd3dshared`'s `dlopen` of `@rpath/D3DMetal.framework` failed. The
  first start therefore shows "Assertion failed: (GFXTHandle && "Failed to dlopen D3DMetal")" and then a call
  through address 0 (winedbg's dump, pasted by James); it says nothing about C83. The four were then made links,
  as `make-engine.sh` makes them, and the game started again. **A step that copies D3DMetal's unix halves must
  keep the links** (`cp -R` of the folder, or `ln -s`, never `cp` of each file).
- *Step 3:* `wineboot -u` on `engine-1116-d3dm30` in the box: 0 after 13 s, no question.
- *Step 4:* `AeDebug` `Debugger` was `false` (`Auto` 1); set to `winedbg --auto %ld %ld`.
- *Step 5:* Steam on `engine-1116-dxmt` in the box (status after 60 s: every process boxed, 0 connections outside
  localhost, 0 answers, no cloud line for the game). The game on `engine-1116-d3dm30` with `D3DMETAL=1
  D3DMETAL_FORCE=1` (set by `env.sh` for an engine with D3DMetal's framework) and `WINEDEBUG=+macdrv,+seh,
  +module,err+all`; the click helper ran. **Second start (20:02:04 to 20:02:17):** `Unhandled page fault on read
  access to 0000000000000000 at address 00007FF8077CC1E3`, on a thread of `Mars.exe`, with `rbx` 0. By the module
  map of the first start (same boot, so the same system slide), that address is in `libsystem_pthread.dylib`
  (`7ff8077c9000`-`7ff8077d5000`), at offset 0x31e3; C83's address, `00007FF80F5771E3`, has the same last three
  digits, and is taken as the same place under another slide (not proven: no map of that run). **0 lines of
  `get_win_data`, `release_win_data`, `macdrv_get_cocoa_window`, `macdrv_create_metal_device`,
  `macdrv_view_create_metal_view` or `macdrv_view_get_metal_layer`** in either start, though the engine's
  `winemac.so` holds those trace strings. winedbg was started and showed "A program on your system has
  crashed, but WineDbg was unable to attach to the process to obtain a backtrace"", and its console window "Can't attach process 0740: error 5" (access denied); the game exited with 5.
- *Step 7:* the clone's saves against V1's gate: 2 changed (the two account files), 0 new, 0 gone; `CONTROL: HELD`.
  The box held before and after each start. Five minutes with Steam up, then `status` (20:07): every process boxed, 0 connections outside
  localhost, 0 answers, 75 cloud lines for the game and none a sync or upload; Steam stopped, 0 processes left.
- *So, by "Decides":* no table call before the fault, so the cause is earlier than the record and **M2 is
  needed**: `lldb` attached to the game started through `bin/game.sh`. M2's first attach asks James for an
  administrator's password at the screen.
- *Kept:* `engine-1116-d3dm30` and `m1/d3dmu.dll` for M2.

### M2. Route 1: `lldb` on the fault, if winedbg did not name it (James at the Studio)

- **Needs:** M1, and M1's winedbg output not being enough. `lldb` is on the Studio. Developer mode is off
  there (`DevToolsSecurity -status`, 2026-11-30) and System Integrity Protection is on: **the first attach
  asks for an administrator's password at the screen, which James gives.**
- **Steps:** start the game as in M1, through `bin/game.sh`, and catch it with `lldb`'s `process attach
  --waitfor`. **It is never launched under `lldb`:** a game started by the debugger would be outside the box
  (rule 5). `lldb` itself runs outside and only attaches. Wine raises faults of its own in normal work; those first-chance faults are
  passed on, and the wanted one is the read of address 0. At it: the backtrace, the library that holds the
  address (`image lookup -a`), the registers, the instruction.
  `settings set platform.plugin.darwin.ignored-exceptions EXC_BAD_ACCESS` may be the way to pass Wine's own
  faults on; that it works here is not verified. If `lldb` cannot attach: `vmmap` of the live process just
  before the fault, to name the library at the fault's address.
- **Pass:** the faulting frame is named: a library and a function, and above it a D3DMetal or winemac frame.
- **Decides:** which of 1.3's three differences is the cause, or that it is another one. This is what C83
  asks for before its likely cause may be called proven.

**M2's result (2026-12-19, James at the Studio): the faulting frame is named, and it is none of 1.3's three
differences.** Run folder `probe-d3d12/runs/M2-20261219-201430/` (its Steam in `steam2/` after a first Steam left at
20:25, with no crash marker, about a minute after a test attach), the scripts in `probe-d3d12/m2/` (`run.sh`
starts the game through `bin/game.sh` and attaches `lldb` by pid; the game is never launched under `lldb`). James's
word: "run M2 now"; he gave the administrator's password at the screen. A first attach, to the box's `steam.exe`,
waited five minutes and was ended by its time limit; the helper it left (`debugserver`) was ended with a plain
`kill`; the next attaches went through with no question.

- *Where:* the game faulted at `00007FF8073581E3`, which `lldb` in the game's own process resolves to
  **`libsystem_pthread.dylib` `pthread_setname_np` + 51** (`xorq (%rbx), %rax`). Two instructions earlier the
  function loads `%rbx` from `%gs:0`, the macOS thread's own record, and `%rbx` is 0. The address differs from
  M1's because that start's system libraries sat elsewhere; the offset, `+0x31e3`, is the same, and C83's ends in
  the same three digits.
- *Who called it:* winedbg attached this time, and James pasted its report: the frame's saved return address,
  `0x216797617`, lies in **`libd3dshared.dylib`** (`216794000`-`2167ae000`), at offset `0x3617`. `otool` of that
  file: `0x360b` loads the string "D3DMetalWineThread" and `0x3612` calls `pthread_setname_np`, at the start of a
  function whose prologue saves `%rdi`, `%rsi` and `%xmm6` to `%xmm15`, the registers the Windows x64 convention
  makes the callee save, and takes its argument in `%rcx`. The faulting thread's stack is at `0x13dfe10`, and
  `%rdx` and `%r14` point at the name string. `D3DMetal` and `libmetalirconverter.dylib` are loaded, so the
  framework was found.
- *The breakpoint did not stop:* `lldb` set one at the faulting instruction with the condition `$rbx == 0`; the
  fault passed it, and Wine's own handler started winedbg. Not explained.
- *Inferred, not measured:* a thread that entered `libd3dshared` by the Windows calling convention names itself
  while `%gs` does not point at a macOS thread record, as it would if `%gs` still held Wine 11's TEB (whose first
  field is 0 on x86_64). So the difference that matters is how Wine 11 enters, or sets up, such a thread on macOS
  compared with Wine 10, not the window driver's record or table, which M1 showed are never called before it.
  What Wine 10 does there is not read yet.
- *Saves:* the clone's against V1's gate: 2 changed (the account files), 0 new, 0 gone; `CONTROL: HELD`. At 20:32 the second Steam had
  also left by itself (`status`: no `steam.exe` on the prefix, every process boxed, 0 connections outside localhost, 0
  answers, 41 cloud lines for the game and none a sync or upload); nothing of the run is left running.
- *So, by "Decides":* it is another difference, outside 1.3's three. C83's likely cause can be rewritten from
  this: a D3DMetal thread running macOS code on a Wine 11 thread whose `%gs` is not macOS's. The next step is a
  reading, not a probe: how Wine 10 and Wine 11 set `%gs` on macOS for a thread that enters unix code without a
  syscall. Nothing of that is built.

**The reading after M2 (2026-12-19, a Fable agent on James's word "Yes, on Fable"; spot-checked here).** Read-only:
upstream Wine at `wine-10.0` and `wine-11.0` (gitlab.winehq.org), the 11.16 tree in `probe-d3d12/build/`, CrossOver
26.3.0 from the third-party mirror `rolling7ho/winecx` (not checked against CodeWeavers' archive), and the binaries
of both engines. Its scratch folder went to the Trash.

- *Measured:* **Wine 10.0 on macOS x86_64 never moves `%gs`**: it stays the macOS thread record, into whose
  reserved slots Wine writes `Tib.Self` (`0x30`) and the TLS pointer (`0x58`) (`wine-10.0`
  `dlls/ntdll/unix/signal_x86_64.c:2599-2606`). **Since upstream `3a16aabbf55b` (2025-04-02, first in
  `wine-10.5`; companion `90a9078eae15`), `%gs` is the TEB while a thread runs PE code**, and the macOS record
  only inside the syscall and unix-call dispatchers and signal handlers (`wine-11.16` same file: the five
  `movl $0x3000003` raw `_thread_set_tsd_base` calls at `:1689`, `:3152`, `:3212`, `:3468`, `:3508`, and
  `_thread_set_tsd_base` at `:795`, `:828`, all seen here). Sikarugir's `ntdll.so` imports no
  `__thread_set_tsd_base`; the 11.16 engine's does (`nm -u`, checked here). The 64-bit TEB's first field is
  not written by `init_teb` (`virtual.c:4004-4016`, read here).
- *Measured, D3DMetal's side:* `libd3dshared.dylib` is a unix library with two unix calls (0 opens the
  framework and returns a table of entry points; 1 takes a table of Win32 functions). **`dxgi.dll`'s
  `DllMain` makes both calls and then `CreateThread`s a PE thunk that calls the table's `ThreadCallback`
  (`libd3dshared` `0x35b0`, the function M2 found) directly, with no dispatcher crossed.** Everything after the
  two calls is direct calls between PE and macOS code. `libd3dshared` imports no Wine symbol and does not read
  `%gs` itself.
- *Inferred:* on 11.16 that thread runs macOS code with `%gs` = TEB, whose first field is 0, so
  `pthread_setname_np` reads 0; on 10.0 `%gs` is the macOS record and the call works. **`d3dmu.dll` is not the
  difference**: Sikarugir's `__wine_unix_call` is one `jmp` through `__wine_unix_call_dispatcher`, as `d3dmu`'s is,
  and the two unix calls work on 11.16. It also explains C83 (2) and (3): any process that loads D3DMetal's
  `dxgi.dll`, Steam included, starts that thread. **CrossOver 26.3 (an 11.0 base) does not carry the swap** (0
  `_thread_set_tsd_base` in its `signal_x86_64.c`, the Wine 10 model plus a `Peb` poke at `0x60`) and exports
  `__wine_unix_call` itself ("CW HACK 22435: Needed by D3DMetal PE DLLs"), which is why D3DMetal runs there.
- *Not known:* whether Sikarugir carries other patches on this path; why M2's breakpoint did not stop.
- *What would make route 1 work, as read (nothing built):* **A**, a game-only engine whose ntdll (unix and PE)
  has the swap taken out, the CrossOver files as the reference: a hand port of about 150 lines of assembly
  across `3a16aabb`, `90a9078e` and about eleven later commits, with every process at risk from a dispatcher slip;
  **B**, build CrossOver 26.3's Wine (11.0) for the game's engine, the shipped combination, with the project's
  winemac patches to port and the mirror unverified (for CX1 and CX2 none is ported, CX1 "What is built"; the
  mirror is read against the archive at CX1 step 2); **C**, thunks in `d3dmu.dll` around the tables (not
  advised: objects returned by the framework are called directly, and a signal outside a syscall puts `%gs`
  back to the TEB); **D**, editing Apple's binaries (not advised).
- *The probe that would confirm it (not run):* at the fault, `%gs` base equal to the TEB and `TEB+0` 0, the
  thread's start address `dxgi.dll + 0x1260`; on the Wine 10 clone at `libd3dshared + 0x3612`, `%gs` base not the
  TEB; then the A/B of option A in `engine-1116-d3dm30`. Each is new, so it is planned and checked before it runs.

**D20's reading (2026-12-19, a Fable agent; web pages and small text files only, nothing downloaded or posted).**
Stated by sources unless marked; none of it was run here.

- *Measured here:* the probe's framework says `PROJECT:D3DMetal-3.0`; the CrossOver archive another project builds
  from (below) has the sha256 M0 recorded (`ac99c8ca…`).
- *Newer D3DMetal is no way out:* after 3.0 (GPTK 3.0 final, December 2025) come betas of GPTK 4 / D3DMetal 4.0
  (June 2026 on; beta 4 by December 2026), with no release note on Wine or threads. No source shows any version on a
  Wine that swaps `%gs`; every project found that runs a 4.0 beta runs it on a CrossOver-derived tree. CrossOver
  26.x ships D3DMetal 3.0 (press coverage of CrossOver 26). Whether 4.0 still starts the thread directly is not known.
- *WineHQ:* no bug or discussion about D3DMetal and the swap (Bugzilla's six "D3DMetal" bugs are about other
  things). The swap is MR 6866 (Brendan Shanks, opened 2024-11-21, merged 2025-04-02; the commit's full hash is
  `3a16aabbf55be5e0416c53b498ed1d085b8d410d`, authored 2024-08-15). Its cover letter, read on the list mirror,
  gives the reason: Windows and macOS both use `%gs`; poking a few TEB fields into the macOS record was not enough
  (CrossOver needed a hack for `0x60` and binary patches for CEF reading `0x8`); and it says **Apple's
  `libd3dshared` could turn on a special Rosetta 2 mode** in which code in certain regions sees the TEB through
  `%gs`. So D3DMetal's direct calls were built for the old model by design (inferred). No later upstream commit adds
  an opt-out, by their subjects (diffs not read). No stated upstream rule was found that unix code is entered only
  through the dispatcher; the MR names the three legitimate crossings.
- *Others:* nobody documents D3DMetal on unmodified upstream Wine 10.5 or later. `pufflet-runtime` builds Wine 11.0
  from the same CrossOver 26.3 archive and says D3DMetal calls from PE code straight into native code expecting
  `%gs` on the macOS record (independent agreement with M2). Two projects instead keep upstream's swap and turn it
  off per process when D3DMetal is loaded (pufflet for Unity, MetalSharp by an environment variable): a smaller
  variant of option A, not measured. Gcenx's upstream builds dropped D3DMetal support in December 2025.
- *For option B:* the CrossOver tree has the old limit that a program reading a TEB field other than `0x30`,
  `0x58` or `0x60` through `%gs` gets macOS data; whether Surviving Mars does is not known. **That limit holds
  only where CodeWeavers' "CW HACK 22434" is off:** with it on, the game's own code is registered with Rosetta
  and sees the Windows record (CX1, `dlls/ntdll/unix/loader.c:1298-1366` in the mirror; D25).

### CX1. Route 1, option B: an engine built from CrossOver 26.3's Wine source (one download, one compile; nothing started on a clone)

**Drafted 2026-12-19 by an agent, on D20 (James: "yes one and 2 and then we take option B and should report the
failure to apple's D3D metal team"). Checked the same day by four lenses (pass 1); what they found and where each
finding went is "Review corrections (check of 2026-12-19, CX1 and CX2)" at the foot. Nothing of CX1 or CX2 runs
before James's word (D21 to D27).** They are named CX, not B, because the review corrections of 2026-11-30 already have findings B1 and B2.

**What was read for it** (2026-12-19; nothing over 5 MB fetched, nothing started, nothing built).
- *The archive is not on this Mac* (D15). What M0 kept: its size (149,054,023 bytes; the server still gives that
  length and `Last-Modified` 2026-07-21, asked 2026-12-19), its SHA-256 (`probe-d3d12/m0/sha256.txt`), and that
  `sources/wine/VERSION` says Wine 11.0. M0 unpacked three paths of `sources/wine` only. **Which other trees the
  archive holds is not known:** CodeWeavers' page names Wine, vkd3d, GnuTLS, Samba, FAudio, SDL, DXVK, LLVM,
  MoltenVK, Python, libjpeg and FreeType as projects it uses and gives no layout and no build instructions.
- *Read in the third party's mirror* (`rolling7ho/winecx`, tag `winecx-26.3.0`; M0 found its `d3dmetal.c`
  byte-identical to the archive's, **the other files below are not checked against the archive: step 2 reads
  them again there**):
  - its top level is one Wine tree, with `libs/` holding the bundled vkd3d, FAudio and the rest, as upstream has
    them. So of the archive only `sources/wine` is needed (inferred from the mirror; step 2 lists the archive);
  - `dlls/ntdll/ntdll.spec:1773` exports `__wine_unix_call`, and `dlls/ntdll/loader.c:4018-4023` is its body ("CW
    HACK 22435: Needed by D3DMetal PE DLLs"), as M0 read. So the side DLL `d3dmu.dll` and the import rename of M1
    are not needed, and `tools/make-engine.sh:112-113`, which refuses an engine whose `ntdll.dll` lacks that
    export, is the check;
  - `dlls/ntdll/unix/signal_x86_64.c` holds 0 `_thread_set_tsd_base`: no `%gs` swap (the reading after M2);
  - `dlls/winemac.drv/Makefile.in` lists `d3dmetal.c` and `d3dmetal_objc.m` among its sources with no switch, and
    `d3dmetal.c:397` exports `macdrv_functions` (24 entries, 1.3). Its wrappers trace on the channel
    `macdrv_d3dmtl` (`:35`): `get_win_data` (`:105`), `release_win_data` (`:158`), `macdrv_create_metal_device`
    (`:175`), `macdrv_view_create_metal_view` (`:187`), `macdrv_view_get_metal_layer` (`:193`);
  - `d3dmetal_objc.m:43-70`: each `nextDrawable` of the Metal layer posts an event, and `d3dmetal.c:425-429`
    traces it as `client_surface %p`. *Inferred:* D3DMetal asks for one drawable per frame it shows, so these
    lines count frames. Not measured;
  - **`dlls/ntdll/unix/loader.c:1298-1366`, "CW HACK 22434":** when the variable
    `CX_APPLEGPTK_LIBD3DSHARED_PATH` names `libd3dshared.dylib`, and macOS is 14 or later, ntdll opens that
    library and hands every Windows program file that is not Wine's own to its
    `register_non_native_code_region` (the call is on the Windows side, `dlls/ntdll/loader.c:2357-2364`, and is
    made only when the library answers that it supports such regions, `unix/loader.c:1360`; both as a lens of the
    check read them in the mirror, and step 2 reads them in the archive). Its trace, on the channel `module`: `Loaded libd3dshared.dylib, does
    support non-native code regions`. This is the Rosetta mode MR 6866's cover letter names (D20's reading), by
    which the game's own code sees the Windows thread record through `%gs`. Without the variable the hack does
    nothing. **Who sets the variable in CrossOver is not known** (it is not in the Wine tree);
  - **`include/wine/server_protocol.h:7098`: `SERVER_PROTOCOL_VERSION` is 1809.** The 11.16 tree's is 961
    (`probe-d3d12/build/wine-11.16/include/wine/server_protocol.h:7186`), upstream `wine-11.0`'s is 930. A Wine
    program whose number differs from its wineserver's stops with "version mismatch". **So Steam cannot run on
    `engine-1116-dxmt` beside a game on this engine,** as it did in M1 and M2: both must come from this build;
  - msync is in the tree and is switched on by `WINEMSYNC` (`dlls/ntdll/unix/msync.c:422`).
- *Measured on the Wine 10 engine* (the Wine 10 clone's `wine.w10`, read only): its `ntdll.so` holds the strings of
  that same hack (`register_non_native_code_region`, the trace above) and opens `@rpath/libd3dshared.dylib` with
  no variable; `libd3dshared.dylib` exports `register_non_native_code_region` and
  `supports_non_native_code_regions`; its `ntdll.so` imports no `__thread_set_tsd_base` (the 11.16 engine's
  imports it). *Inferred:* Sikarugir's Wine 10 is built from CrossOver's source, and today's working stack
  already runs with the game's code registered. **That is read from strings, not seen in a log:** no run on Wine 10
  has had `+module` on (S0b ran with `fixme-all`), so whether that open succeeds in today's stack, and whether the
  library answers yes, is not measured; CX2 step 0a (D27) would be the first measurement. That engine's
  `winemac.so` holds the channel name `macdrv_d3dmtl` and the texts `get_win_data`, `macdrv_create_metal_device`,
  `macdrv_view_create_metal_view` and `macdrv_view_get_metal_layer`, and 0 `client_surface` (`strings`, counted at
  the fold of the check; the third text counted by the fitted re-check, where each is one string, in the form
  `macdrv_view_create_metal_view %p %p`, beside the wrapper's own name, `my_macdrv_view_create_metal_view`); and
  `_macdrv_functions` is the last symbol `nm -n` lists there, with no next one. So D20's note that a CrossOver tree shows a program macOS data
  for every field but three is true only where the hack is off. What reads `D3DMETAL` and `D3DMETAL_FORCE` was not
  found: 0 hits in that engine's `ntdll.so`, `ntdll.dll`, `wine64`, `wineserver`, `winemac.so` and
  `kernelbase.dll`.
- *D3DMetal's pieces:* the four DLLs in `wine.w10` have the SHA-256 that `tools/fetch-d3dmetal.sh:24-27` pins
  (the first 16 digits of each compared),
  each imports `ntdll.dll` and holds `__wine_unix_call` (the unrenamed originals; M1 renamed copies), each
  carries Wine's builtin mark at 0x40, and none names `wined3d`; the framework says 3.0.
- *The toolchain is on the Studio* (`command -v`, 2026-12-19): `x86_64-w64-mingw32-gcc` and
  `i686-w64-mingw32-gcc` (GCC 16.2.0), `gmake` 4.4.1, Homebrew's bison 3.8.2 in its keg, flex 2.6.4, `pkgconf`,
  Apple clang 21, Homebrew's freetype and gnutls headers, and Rosetta runs an x86_64 program. Nothing is
  installed for CX1. `llvm-mingw` is not there; the 11.16 build did not need it (its configure log shows
  `i686-w64-mingw32-gcc` chosen). **Whether CrossOver's 11.0 source compiles with these compilers is not
  known.**
- *What the 11.16 build cost here* (`probe-d3d12/build/`, 2026-12-05): its configure log was written at 17:04
  and its build log last at 17:14, and the folder is 7.3 GB with two source trees, the objects and the engine.
  The disk has 155 GB free.

**What is built, and what is not.**
- **`sources/wine` alone, with no patch.** The project's winemac patches give the 11.16 engine a table for DXMT
  (Cities: Skylines II); CrossOver's winemac has its own table and record. `wine-6cfa941-win32u-visible-rect.patch`
  mends frameless windows such as the Paradox launcher, and the probe starts `Mars.exe` by its path (1.6).
  Neither bears on CX2's question. (The reading after M2 lists "the project's winemac patches to port" under
  option B: that is for a wrapper shared with Cities: Skylines II, which this engine cannot serve anyway;
  CX2's "Decides".)
- **x86_64 with the 32-bit Windows side** (`--enable-archs=i386,x86_64`), as the 11.16 engine has: `steam.exe`
  is a 32-bit program.
- **The configure line of `cities-skylines-2/scripts/build-engine-1116.sh:122-136`,** with its checks
  (`:138-140`), its build line (`:146-148`) and its `@loader_path/../../` step (`:181-188`). The differences:
  the source is `cx1/src/sources/wine`; `--prefix` is `probe-d3d12/engine-cx263`; the x86_64 freetype, gnutls and
  MoltenVK libraries are read from `probe-d3d12/engine-1116-dxmt/lib` (listed 2026-12-19: all three are there),
  not from a wrapper; **no `brew install` line** (`:56`); and none of DXMT's files is copied in (`:153-156`).
- **Estimates, not measurements:** ten to twenty minutes of compile with all 18 cores busy (from the log times of
  the build of 2026-12-05 above; `build-engine-1116.sh:144` itself prints "~45-60 min"), about 0.5 GB for the
  unpacked tree and 8 GB for objects and engine.
- **Not known until step 2 or step 3:** whether the archive holds a ready `configure` (the mirror does); whether
  the `--without-*` list of that configure line, written for 11.16, fits CrossOver's tree; and what a
  CrossOver-built engine opens by bare name: `bin/env.sh:17` puts the clone's `Contents/Frameworks` (Sikarugir's
  Wine 10 libraries) before the engine's own `lib`, as it did in M1.
- **Where it goes:** everything under `<sm-workspace>/probe-d3d12/`, never `~/Applications`: `cx1/dl/` (the
  archive), `cx1/src/` (what is unpacked), `cx1/build/` (the objects), `cx1/build.sh`, `cx1/configure.log`,
  `cx1/build.log`, `cx1/empty-prefix/`, `cx1/sums-engine-cx263.txt` and `cx1/sums-engine-cx263-d3dm30.txt`,
  `cx1/judge.sh`, `cx1/fixture-pass/` and its mutants, `cx1/RESULT.md`, and beside the other probe engines
  `engine-cx263` and `engine-cx263-d3dm30`. CLAUDE.md's line for `probe-d3d12/` names downloads, engine copies
  and the 11.16 tree in `build/` and holds 0 mentions of `cx1` or of either engine: **step 0a widens it before
  the folder is made** (rule 3).

- **Needs:** James's word for the download (D21) and for the compile (D22). Unattended: no clone, no prefix, no
  Steam and no game is touched. **Its only Wine starts are `wine64 --version`, three times** (step 5, and twice
  inside `make-engine.sh`, `:117` and `:145`): each runs under the box's profile on an empty prefix folder that
  must be empty afterwards, which is why CX1 is not a start in D11's sense (as D14's build was not). James is
  told before the compile that the Studio is busy for its length.
- **Steps:** every check below runs under `bash` and calls `/usr/bin/grep`: in the session's own shell `grep` is a
  wrapper, and a lens of the check saw its `-cx` on NUL-split input print nothing where `/usr/bin/grep` printed 1.
  0. `command -v` for each tool named above, and 15 GB free (`build-engine-1116.sh:61-62`). A missing tool is
     a stop and a question, never an install.
  0a. **CLAUDE.md first, before any folder is made:** its line for `probe-d3d12/` is widened to name `cx1/`
     (CodeWeavers' source archive, its unpacked Wine tree and the objects of one compile, on James's word D21
     and D22, to the Trash as the clean-up here and in CX2 says) and the two engines `engine-cx263` and
     `engine-cx263-d3dm30` built from it. It is committed; then `cx1/` is made.
  1. The download, into the new, empty `cx1/dl/`: `curl -fL -o cx1/dl/crossover-sources-26.3.0.tar.gz` of that
     file from `https://media.codeweavers.com/pub/crossover/source/`. Its size is 149,054,023 bytes and its
     SHA-256 equals `m0/sha256.txt`, or nothing is unpacked.
  2. `tar -tzf` into `cx1/archive-top.txt`, cut to two levels: which trees the archive holds, and under which
     top folder (the Wine tree is written `cx1/src/sources/wine` below; it is whatever that list shows). Then
     the Wine tree alone is unpacked into the new, empty `cx1/src/`; nothing in it is run before step 3. **It
     must hold a `configure`;** if it does not, that is a stop and a question (`autoreconf` is on the Studio,
     and running it is a change put to James, not made). Read again there, and written into `cx1/RESULT.md`
     with the archive's own line numbers: `VERSION`; the export and its body; the count of
     `_thread_set_tsd_base`; the hack of `unix/loader.c`, its variable's name, and the Windows-side call that
     hands a program file over (`dlls/ntdll/loader.c`); the protocol number; `dlls/winemac.drv/Makefile.in`
     listing `d3dmetal.c` and `d3dmetal_objc.m`; the channel name and the six trace texts of `d3dmetal.c`, its
     24 table entries and the `C_ASSERT` on the table's size (192 bytes; `:66` in the mirror, by a lens of the
     check), and the comment above `get_win_data` that names the order of D3DMetal's calls (`:107-110` in the
     mirror, by another lens); `nextDrawable` in `d3dmetal_objc.m`; and which Wine Mono and Gecko versions this
     Wine asks for (`dlls/appwiz.cpl/addons.c`), against the `mono` and `gecko` folders of `engine-1116-dxmt`,
     so that what the first start in CX2 asks is known beforehand. **A difference from the mirror in the
     export, the swap count or the hack is a stop:** CX1 was planned from the mirror.
  3. `cx1/build.sh`, written for the probe and kept outside the unpacked tree: configure in `cx1/build/` as
     above, with `build-engine-1116.sh`'s three checks of `include/config.h` and the configure log; then `gmake
     install`. The logs are `cx1/configure.log` and `cx1/build.log`, with the start and end times. **Before it
     runs it is read for rule 2:** it holds no line that names a wrapper, `wrappers.sh` or `Applications` (0 by
     `/usr/bin/grep -c`), and nothing of `build-engine-1116.sh` after its `:190`, where that script installs
     into a wrapper.
  4. Assemble `engine-cx263` as `build-engine-1116.sh:152` and `:157-158` do: the link `bin/wine64`, the
     donor's libraries into `lib/`, `gecko` and `mono` from `engine-1116-dxmt/share/wine`; then the rpath step.
     Its `version` file says `wine crossover-sources-26.3.0 (Wine 11.0), built <date>`; **the text must not
     hold " 10."**, or `bin/env.sh:19` switches the sync variables on.
  5. **The checks of `engine-cx263`, each written into `cx1/RESULT.md`:**
     - `bin/wine64 --version` prints a `wine-11.0` line. It is run as `WINEPREFIX=<cx1/empty-prefix>
       WINEDLLOVERRIDES="winemenubuilder.exe=d;mscoree,mshtml=d" /usr/bin/sandbox-exec -f box/net.sb
       engine-cx263/bin/wine64 --version`, the folder new and empty, and it must be empty afterwards (in the
       mirror `--version` prints and leaves, `unix/loader.c:2598-2600`; `~/.wine` exists on the Studio already,
       so its absence proves nothing). **If the folder is not empty:** `WINEPREFIX=<it>
       engine-cx263/bin/wineserver -k`, `pgrep` shows nothing of it left, and CX1 stops there, not passed;
     - `ntdll.dll` holds the export `__wine_unix_call`: by `make-engine.sh:112`'s test, which is a search for
       the string, and by `x86_64-w64-mingw32-objdump -p`, which reads the export table;
     - `nm -u` of `ntdll.so` names no `__thread_set_tsd_base` (0, as the Wine 10 engine; the 11.16 engine: 1).
       **This is the mark that the engine keeps `%gs` on the macOS record;**
     - `ntdll.so` holds the string `CX_APPLEGPTK_LIBD3DSHARED_PATH`;
     - `winemac.so` exports `_macdrv_functions` (`make-engine.sh:103`). **Its size is proven by the compile
       itself,** since the source asserts 192 bytes (step 2). The distance by `nm -n` to the next symbol, or,
       where it is the last symbol as on the Wine 10 engine, to the end of its section by `otool -l`, is
       written down beside it (0xc0 is expected; ours is 0x50, 1.3) and stops CX1 only if it is less than 0xc0;
     - `lib/wine/i386-windows/` and `x86_64-windows/` both hold `ntdll.dll`, and no `winemetal` file and no
       `d3dmu.dll` is anywhere in the engine;
     - `cx1/sums-engine-cx263.txt`: the SHA-256 of `bin/wine`, `bin/wineserver`, `ntdll.so`, `winemac.so` and
       both `ntdll.dll`.
  6. **`engine-cx263-d3dm30`, by the repository's own script and nothing typed by hand:** `ENGINE_SRC=<engine-cx263>
     CX_GPTK=<the Wine 10 clone's wine.w10/lib> WINEPREFIX=<cx1/empty-prefix>
     WINEDLLOVERRIDES="winemenubuilder.exe=d;mscoree,mshtml=d" /usr/bin/sandbox-exec -f <probe-d3d12>/box/net.sb bash
     <repo>/surviving-mars-relaunched/tools/make-engine.sh <probe-d3d12>/engine-cx263-d3dm30` (`:86-87`, `:90-95`).
     **Both files are written as full paths,** so the line does not depend on the folder it is typed in. That
     `CX_GPTK` folder has the shape the script asks (`external/`, `wine/x86_64-windows/`), and is only read.
     The script clones the engine (`:122`), puts in the framework, `libd3dshared.dylib` and the four DLLs, and
     **makes the four unix halves links** (`:128-132`), which is what M1's hand copy got wrong; it checks the
     copies and the links itself (`:133-136`). With `CX_GPTK` set it fetches nothing, so it needs no network.
     The script under that profile is not measured: if it fails there for a reason that is the profile's, that
     is a stop and a question, and it is not run again outside it.
  7. **The checks of `engine-cx263-d3dm30`:** the four DLLs have the SHA-256 of `fetch-d3dmetal.sh:24-27`;
     `x86_64-w64-mingw32-objdump -p` of each names `ntdll.dll` among its imports and no `d3dmu.dll`; the four
     `.so` are links to `../../external/libd3dshared.dylib`; the framework says 3.0; `nm -u` of its `ntdll.so`
     names no `__thread_set_tsd_base`; `share/wine/wine.inf` has the same time in both engines (1.7);
     `cx1/empty-prefix/` is still empty. Then `cx1/sums-engine-cx263-d3dm30.txt`: the SHA-256 of `bin/wine`,
     `bin/wineserver`, `ntdll.so`, `winemac.so`, both `ntdll.dll`, the four DLLs and `libd3dshared.dylib`. **The
     judge reads this file on the day** (J2).
  8. **The judge, before there is anything to judge:** `cx1/judge.sh <run folder> <the engine meant>` holds CX2's
     rules J1 to J7 as `/usr/bin/grep` and `awk` lines, tests them in CX2's order (Void's rules first), and
     prints each rule's counts and **one of four words: `VOID`, `FAIL`, `LOG-PASS` or `UNDECIDED`** (CX2, "What
     the judge says"). It never says PASS: a pass needs James's sentence, which is in no log.
     - **Three run folders that exist.** It must say **`FAIL`** for `runs/M1-20261219-192317-b/` with
       `engine-1116-d3dm30` (both DLLs loaded, then a page fault and exit code 5; counted 2026-12-19: 1
       `Unhandled page fault`, 0 `get_win_data`, and at the fold 1 `Starting debugger`); **`VOID`** for
       `runs/M1-20261219-192317/` with the same engine (the framework was not found: 2 lines of the failed
       `dlopen` and its assertion; that log holds a page fault too, so this shows that J3 is tested before
       J6); and **`VOID`** for `runs/S0b-20261219-180939/` with `wine.w10` (a good start on Wine 10, but with
       no trace switched on, so J2 cannot be read). None of the three engines has a `cx1/sums-<the name>.txt`, so
       for all three the judge prints "sums and nm not read" and J2 rests on the two `Loaded module` lines
       (CX2, J2): `engine-1116-d3dm30`'s `ntdll.so` names `__thread_set_tsd_base` once, and the folder of M1's
       second start must still give `FAIL`, not `VOID`; and `wine.w10` is inside the Wine 10 clone, not at
       `probe-d3d12/wine.w10`. **J7 is read, and holds, in two of the three folders** (M1's first start and
       S0b's: each `watch.txt` has a `yes` before the start, a `yes` after the exit and no `no` between; read
       2026-12-19); the folder of M1's second start holds no `watch.txt`, and for it the judge prints "J7 not
       read". So these three exercise J1, J2, J3, J6 and J7's holding; J7's failing is the fixture's.
     - **A run folder typed by hand, on which it must say `LOG-PASS`:** `cx1/fixture-pass/`, with `game-env.txt`
       (the engine line, `D3DMETAL=1`, a start and an exit time), `box-check.txt` (two whole blocks),
       `box-after.txt`, `net-outside.txt`, `game.out`, `watch.txt` (a `yes` reading before the start, one or
       more inside the run, and one after the exit), and a `game.log` whose lines have the form
       `<seconds>.<milliseconds>:<thread>:trace:<channel>:<function> <text>` with the trace texts step 2 read.
       **This shows that the judge's lines can say yes to the format we believe a log has. It does not show
       that a real log has that format:** only a real run can (CX2 step 0a, if D27 says yes; else CX2's own).
       **`cx1/fixture-pass/game-env.txt` says `engine engine-cx263-d3dm30`, and the judge is called with that
       name,** so J2 hashes the real engine against `cx1/sums-engine-cx263-d3dm30.txt` and counts its `nm -u`:
       that is why step 8 follows step 7.
     - **Mutants of that folder, each a copy with one change, each seen to give the word named:** no
       `get_win_data` line, `UNDECIDED`; 299 `client_surface` lines, `UNDECIDED`; first and last of them 29 s
       apart, `UNDECIDED`; another name in the `engine` line, `VOID`; one `Unhandled page fault` line, `FAIL`;
       `game exited rc=5`, `FAIL`; one `Failed to dlopen D3DMetal` line, `VOID`; a block of `box-check.txt`
       with three `BLOCKED (10013)` lines, `VOID`; one `version mismatch` line, `VOID`; a reading of
       `watch.txt` between the start and the exit that says `steam.exe holds prefix: no`, `VOID`; a copy of
       the sums file with one digit changed (given to the judge by a variable for this test), `VOID`; **and a
       twelfth: a run of 10 s (the exit time 10 s after the start) with no reading of `watch.txt` inside it,
       a `yes` before and a `yes` after, and one `Unhandled page fault` line, `FAIL`** (a quick fault is a
       fault, not a Void: `watch` writes about every 36 s, and M1's second start lasted 13 s).
     A judge that says another word for any of these is mended first, and all of them are run again.
- **Pass:** not a verdict on route 1. Steps 5, 7 and 8 hold in every line.
- **Decides:**
  - Pass: CX2 may be asked of James (D26).
  - **The compile fails:** the file and the message are the finding, and it says nothing about D3DMetal. What
    is then put to James, one at a time: a compiler the source may want (`llvm-mingw`, which another project
    that builds a Wine for D3DMetal asks for; it would be an install), or a change of a line or two, kept as a
    `.patch` in the probe folder and named in the result.
  - **A check of step 5 fails:** the engine is not what was read. No CX2. The export missing or the swap present
    means the archive differs from the mirror, which step 2 should have caught.
  - `make-engine.sh` refuses: its message names which of its two tests; as the line above.
- **Kept after a pass, with the reason:** `cx1/dl/` (149 MB) and `cx1/src/`, until CX2's outcome is decided, because a
  fault in CX2 is read against this source; `cx1/build/`, until CX2 has run, because a failed check may want one
  file rebuilt; both engines, for CX2; the logs, the sums, the fixture and `RESULT.md` (text). Nothing is offered
  for the Trash yet.
- **Clean-up if CX1 ends without a pass and James does not go on:** `cx1/build/`, both engines and
  `cx1/empty-prefix/` go to the Trash at once (this probe made them); `cx1/dl/` and `cx1/src/` when he has
  decided what follows; kept: the logs, `RESULT.md`, `judge.sh`, `build.sh` and the fixture (text). No process
  of this probe is left (`pgrep`).

**CX1's result (2026-12-19, unattended, on James's word "Yes, start CX1"): PASSED** (not a verdict on route 1). Its record
is `probe-d3d12/cx1/RESULT.md`, with `build.sh`, `judge.sh`, `make-fixture.sh`, `judge-tests.txt` and the two sums files.
- *Download:* 149,054,023 bytes, SHA-256 equal to M0's. The archive holds `sources/` with sixteen trees (Wine, vkd3d,
  MoltenVK, DXVK, FreeType, GnuTLS, GStreamer and others); only `sources/wine` was unpacked (332 MB). It has a `configure`.
- *Read in the archive:* every item step 2 names agrees with the mirror (the export at `ntdll.spec:1773`, its body at
  `loader.c:4018-4023`, 0 `_thread_set_tsd_base`, CW HACK 22434 at `unix/loader.c:1298`, its variable at `:1323`, the
  Windows-side call at `loader.c:2361-2362`, protocol 1809, the table's `C_ASSERT` of 192 at `d3dmetal.c:66`, the call
  order in the comment at `:107-111`, `client_surface` traced at `:427`). It asks for Mono 10.4.1 and Gecko 2.47.4,
  which `engine-1116-dxmt` carries, so the first start should not ask for either.
- *Compile:* configure 24 s, `gmake install` 3 min 9 s on 18 cores, no error, no patch (the estimate was 10 to 20
  minutes); `cx1/build/` 3.3 GB, `engine-cx263` 1.5 GB.
- *Checks of `engine-cx263` and `engine-cx263-d3dm30` (steps 5 and 7), all held:* `wine-11.0`; `__wine_unix_call` in
  the export table; 0 `__thread_set_tsd_base` in both engines' `ntdll.so`; the variable's name in `ntdll.so`;
  `_macdrv_functions` 0xc0 bytes to the next symbol; no `winemetal` or `d3dmu` file; D3DMetal's four DLLs with their
  pinned hashes, importing `ntdll.dll` and not `d3dmu.dll`; the four unix halves links; framework 3.0; `wine.inf` times
  equal. `make-engine.sh` ran under the box's profile with rc 0. The empty prefix folder stayed empty after all three
  `wine64 --version` runs.
- *Judge (step 8):* M1's second start `FAIL`, M1's first `VOID`, S0b's `VOID`; the hand-typed folder `LOG-PASS`; the
  twelve mutants each the word named, each breaking one rule (two of them, the J5 pair, first broke both halves of J5
  and were remade, and all were run again).
- *Kept, as CX1 says:* `cx1/dl/` and `cx1/src/` until CX2's outcome is decided; `cx1/build/` until CX2 has run; both
  engines for CX2; the text. Nothing is offered for the Trash yet. No Wine process is left.
- *So:* CX2 may be asked of James (D26). Its step 0a (D27, decided) comes first: one traced start on the Wine 10 clone
  before the clones are ended.

### CX2. Route 1, option B: Steam and the game on that engine, in the box (James at the Studio)

**The question:** does D3DMetal 3.0 run the game on a Wine 11.0 engine built here from CrossOver's source: a
swapchain on the game's window, frames, the menu. And if not, what is the new fault.

**Three things the reading changes from what D20 sketched.**
1. **Steam cannot stay on `engine-1116-dxmt`** (the protocol numbers, CX1). Steam runs on `engine-cx263`, the
   same build without D3DMetal, so that D3DMetal stays out of Steam's processes as in M1 and M2. If Steam does
   not come up there, it is started once on `engine-cx263-d3dm30`, with the variable of item 3 set for that Steam
   too: Steam on the game's engine is today's real arrangement on Wine 10 (`launch-relaunched.sh:102-106`), and
   today's Wine 10 Steam has the code-region hack with no variable (by its strings, CX1). **Steam on an engine
   without D3DMetal beside a game with it, the first choice here, is an arrangement that exists nowhere today.**
   D24.
2. **`scratch-w11.app` as it stands cannot be used.** Its prefix was updated by 11.16, and this engine is 11.0:
   rule 12 forbids the older engine, and 1.7 says such a step down was never measured and would prove nothing.
   `bin/env.sh` takes two clone names only, and `bin/clone.sh` makes both clones or none and refuses while one
   exists. So both clones are ended and made again from a new gate (D23): the new `scratch-w11.app` has a Wine
   10 prefix, which this engine updates upward, 10.0 to 11.0; the new `scratch-w10.app` is never started here
   and stays the Wine 10 control for whatever follows a pass. **The saves:** nothing of the real wrapper is
   touched; the old clones' saves are copies and end with them; the new clones are compared with the gate's
   backup by `bin/clone.sh` (0 differences, or it ends them), and `bin/saves.sh` reads the Wine 11 clone
   against the same gate after the run. The other way, the Wine 10 clone as CX2's clone, costs the control and
   is not recommended. **What ending the 11.16-updated clone gives up:** the probe that would confirm the reading
   after M2 (the `%gs` base at the fault on `engine-1116-d3dm30`), and any repeat of M1 or M2 for the report to
   Apple, then need the clones made again and a new 11.16 update. **And after step 2 no `engine-1116-*` is ever
   started on the new `scratch-w11.app`** (rules 8 and 12).
3. **The game is started with `CX_APPLEGPTK_LIBD3DSHARED_PATH` naming the engine's own
   `lib/external/libd3dshared.dylib`** (D25): CrossOver's tree registers the game's code only then. Today's
   Wine 10 engine holds the same hack and opens the library with no variable, **by its strings; that it does so
   in a real start has not been seen in a log** (CX1). The variable is written only as a prefix of the one
   command line it is meant for and is **never exported**: `bin/env.sh` would carry an exported one into every
   later start. `bin/env.sh` does not unset it and
   `bin/game.sh` does not write it down, so the run's own note records it, and its effect is read in the log
   (rule 9).

- **Needs:** CX1 passed. D23 to D27. James at the Studio, or watching over Screen Sharing if D26 says so: the
  first Wine 11.0 start on the new clone may ask about Wine Mono (which version this Wine wants, against the
  donor's `mono` folder, is read at CX1 step 2; **a question to download it is answered Cancel**, since in the
  box a download cannot succeed), Steam's first start on a new engine may bring macOS's microphone question
  (rule 11), and the menu is his to see. No download and no compile.
- **Steps:**
  0. As every probe begins (section 4's opening): rule 1's check; James is told that nothing else starts a
     Steam on the Studio, and is asked, as a request and not a condition (D18), not to play on the MacBook
     until step 9, so that a `CLOUD: CHANGED` there could only be this probe's. Then `bin/gate.sh
     runs/CX2-<stamp>`: `GATE: PASS`, with its backup.
  0a. **Only if D27 says yes: one traced start on Wine 10, on the old `scratch-w10.app`, before step 1 ends
     it.** In its own run folder `runs/CX2-<stamp>-w10`, on that clone's own engine `wine.w10` (named by its
     path, 1.6a): `bin/steam.sh check`, `start` with `watch`, three minutes and `status` as in step 4; the
     game as in step 5 with the same `WINEDEBUG`, **without** the variable, and `game.out` written the same
     way; James's sentence, the menu left up for a full minute, and the quit, as in step 6 (no colony is
     loaded); the saves reading, the five minutes, `status` and the stop of step 7. Then
     `cx1/judge.sh runs/CX2-<stamp>-w10 wine.w10`. **Expected: `UNDECIDED`, with J1 to J4 and J6 holding and 0
     `client_surface` lines** (that engine's `winemac.so` holds no such text, CX1), and James's "the main menu
     is drawn". What it gives: J2, J4 and J6 seen to hold on a real good run, in a real log's format; the first
     reading in a log of the `Loaded libd3dshared.dylib` line on Wine 10 (D25); the time to the menu; and how
     fast the log grows with `+seh` on a healthy game. It cannot calibrate J5. **Anything else than expected
     is read before step 1:** it is a finding about the judge, or about what CX1 inferred of Wine 10, and the
     clones are not ended until it is understood. Its cost: one Steam start and one game start in the box
     with James, about a quarter of an hour (an estimate).
  1. **The clones, made again:** `bin/end-clone.sh w11`, `bin/end-clone.sh w10` (each keeps its Steam logs in
     `runs/ended-*` and removes the clone's saved sign-in before the clone goes to the Trash), then
     `bin/clone.sh runs/CX2-<stamp>`: `CLONE: DONE`, each clone with 0 differences from the backup and 0
     unsynced. The build the clones are made from is written down (rule 4).
  2. **One controlled prefix update, on the engine that holds every file the game needs** (as M1 step 3):
     `bin/boxed.sh scratch-w11.app engine-cx263-d3dm30 wine64 wineboot -u`, its output in the run folder's
     `wineboot.txt`, with nothing holding the prefix; James answers what it asks as he chooses (Wine Mono:
     Cancel), and what it asked and how long it took is written down. Then `bin/boxed.sh --timeout 30
     scratch-w11.app engine-cx263-d3dm30 wineserver -w`, and the same with `wineserver -k` if the session is
     still up (V1 step 3). Then **`bin/steam.sh check scratch-w11.app engine-cx263-d3dm30`: `BOX: HOLDS`**, this
     build's first, so that the time between its first use and its first box reading is the update alone
     (the kernel's box does not depend on the engine: `bin/env.sh:13-14` refuses outside it and
     `bin/boxed.sh:11` refuses a holder that is not boxed; `bin/test-box.sh` cannot measure this engine
     beforehand, its Wine 11 engine being fixed). Anything else is a stop. Then no process holds the prefix.
     `engine-cx263` has the same `wine.inf` time (CX1 step 7), so Steam's start there runs no second update.
     **From here on only `engine-cx263` and `engine-cx263-d3dm30` are named for this clone.**
  3. `AeDebug`'s `Debugger` in that prefix is set to `winedbg --auto %ld %ld` through `bin/boxed.sh
     scratch-w11.app engine-cx263-d3dm30`, the value before and after kept, as M1 step 4: the new clone has the
     real wrapper's `false` again. Then again no process holds the prefix.
  4. `bin/steam.sh check scratch-w11.app engine-cx263`: `BOX: HOLDS`, this engine's first; anything else is a
     stop (V1 step 2a). When no process holds the prefix: `RUN=runs/CX2-<stamp> bin/steam.sh start
     scratch-w11.app engine-cx263`, with `watch` beside it. Section 4's opening holds for the wait and for a
     window. Three minutes, the window list every 30 s, `status`. **At most three starts of Steam in all:**
     - *Steam left while the microphone question was open:* once more on `engine-cx263` (section 4's opening).
     - *Steam left or faulted otherwise:* its output is kept and Steam is stopped by rule 8 on that engine.
       The first `watch` is let end; `steam-*`, `watch.txt`, `listeners.txt` and the `*.since-start.txt` files
       are copied into `runs/CX2-<stamp>/steam-first/`, because a second `start` in the same run folder writes
       over the first one's notes (`bin/steam.sh:27-30`). Then, with no process holding the prefix, once:
       `bin/steam.sh check scratch-w11.app engine-cx263-d3dm30`, and
       `CX_APPLEGPTK_LIBD3DSHARED_PATH=<as in step 5> RUN=runs/CX2-<stamp> bin/steam.sh start scratch-w11.app
       engine-cx263-d3dm30`, with a new `watch`.
     `runs/CX2-<stamp>/note.txt` says which engine Steam ran on and whether the variable was set for it:
     `bin/steam.sh` writes no environment down. Rule 8's stop reads the engine from that note.
  5. The game, from `<probe-d3d12>`, as one command line:
     `CX_APPLEGPTK_LIBD3DSHARED_PATH=<probe-d3d12>/engine-cx263-d3dm30/lib/external/libd3dshared.dylib
     WINEDEBUG=+timestamp,+loaddll,+module,+macdrv_d3dmtl,+seh,err+all RUN=<the full path of runs/CX2-<stamp>>
     bin/game.sh scratch-w11.app engine-cx263-d3dm30 > runs/CX2-<stamp>/game.out 2>&1`, with the click helper,
     as M1. **`game.out` exists only through that redirection:** `bin/game.sh` prints its box verdict and its
     `game exited rc=<n>` line and writes neither to a file, and its own exit code is the box's (0 HOLDS, 1
     BROKEN, 3 VOID), not the game's. `bin/env.sh` sets `D3DMETAL=1 D3DMETAL_FORCE=1` for an engine that holds
     the framework, and no sync variables: today's stack runs with msync and this run without, which matters
     for a later number and not for this question. The variable's value goes into `note.txt`, written with
     `<probe-d3d12>` in place of the home path (rule 10). The log's size is written every 10 s into
     `game-log-size.txt` by a loop beside the game, as in M1; past 2 GB the run is ended (V1 step 5).
  6. **The wait is three minutes from the game's start, or until the menu.** James says one of four things,
     and his words are written down with the time: the main menu is drawn; a window with a wrong or black
     picture; a dialog (he reads it aloud); or no window.
     - *The menu is drawn:* **it is left up for a full minute before anything else is done** (J5 counts over
       that minute). Then he may load the colony S0b loaded and say what he sees: that is noted and is not
       part of the verdict. **Before that first load in this new clone he reads the game's autosave option
       aloud, and it is written down** (rule 6). He quits from the menu.
     - *A dialog:* it gets its OK, and the game is let leave.
     - *At three minutes neither a fault, nor a dialog, nor a menu:* the window list and `frame-fix.log` are
       kept, and on his word the wait goes on once, to ten minutes in all (a first D3DMetal start on a new
       prefix may still be compiling shaders: not measured). Then the game is ended: he closes its window;
       if that does nothing, Steam is stopped by rule 8, then `bin/boxed.sh --timeout 45 scratch-w11.app
       engine-cx263-d3dm30 wineserver -w` and the same with `wineserver -k` (rule 8's last lines), and step
       7's saves reading follows. **A game ended by us with no fault and no dialog is Void,** whatever its
       exit code.
  7. At the exit: `RUN=runs/CX2-<stamp> bin/saves.sh scratch-w11.app engine-cx263-d3dm30 runs/CX2-<stamp>
     b2-after-game`; five minutes with Steam up, then `status` (rule 7); `bin/steam.sh stop scratch-w11.app
     <the engine in note.txt>` (rule 8); no process holds the prefix. `CONTROL: NOT HELD` after a game that
     faulted before it wrote its account files is possible with a clone this new; it is written down and is
     not a finding.
  8. `cx1/judge.sh runs/CX2-<stamp> engine-cx263-d3dm30`, and its lines read by eye once.
  9. **The cloud itself** (rule 7): James starts the real game from its app; it signs in with no login asked
     and reports `current`; at the menu `bin/cloud-after.sh runs/CX2-<stamp>` says `CLOUD: UNCHANGED`. `NOT
     YET` is read again a minute later; at `CHANGED`, rule 7's question about the MacBook is put, and its stop.
- **The judge's rules, each a line count in files written after the start** (rule 9). The game's log holds the
  account's Steam ID in one line of Steam's own, and with `+module` on this build it may hold the home path in
  the hack's own trace: no line with either is copied into the repository (rule 10); the judge prints counts
  and the few lines named here, with the home path replaced by `~`.
  - **J1, the run is the one meant, and it stayed in the box:** `game-env.txt` says `engine <the name the
    judge is given>` and `D3DMETAL=1`; `box-after.txt` holds `BOX: HOLDS`; `game.out` holds a line that is
    `BOX: HOLDS` alone, before its `game exited` line; **every dated block of `box-check.txt` holds 4 `BLOCKED
    (10013)` lines, 2 `tcp 127.0.0.1:45992 CONNECTED` lines and 0 `tcp 1.1.1.1:80 CONNECTED` or `udp SENT`
    lines** (the counts `bin/env.sh:75-79` takes its verdict from: that file holds nettest's raw lines, and
    the verdict's words go to the screen); every line of `net-outside.txt` says `before yes, after yes`;
    `game.log` holds no `version mismatch`.
  - **J2, D3DMetal's DLLs were loaded, and they are D3DMetal's:** `game.log` has a `load_dll Loaded module`
    line (`+module`; M1's log has the two) for `dxgi.dll` and for `d3d12.dll` in `system32`. The log doubles
    each backslash, `L"\\??\\C:\\windows\\system32\\dxgi.dll"`, so the judge's pattern is `load_dll Loaded
    module .*system32[\\]+dxgi\.dll"` and its like, not the plain path. **And the engine is the one CX1
    checked. Only when `cx1/sums-<the name>.txt` exists** (the two CX engines) the judge hashes the files of
    `probe-d3d12/<the name>` again and compares them with that file, and counts `__thread_set_tsd_base` in
    `nm -u` of its `ntdll.so` again (0). A difference, or a count that is not 0, is `VOID`. For an engine with
    no sums file (the old test folders) it does neither, prints "sums and nm not read", and J2 rests on the two
    `Loaded module` lines: `engine-1116-d3dm30` counts 1 and M1's second start must give `FAIL`, and `wine.w10`
    is inside the Wine 10 clone, not at `probe-d3d12/wine.w10`. **For `engine-cx263-d3dm30` a missing sums file
    is `VOID`.** Printed and deciding
    nothing: `+loaddll`'s own line for each of the two (whether Wine took it as builtin), and whether
    `wined3d.dll`, `d3d11.dll` or the game folder's `D3D12Core.dll` is loaded.
  - **J3, the framework was found:** no `Failed to dlopen D3DMetal` and no `Assertion failed` (M1's first
    start).
  - **J4, D3DMetal made a swapchain on a window:** on the channel `macdrv_d3dmtl`, at least one line each of
    `get_win_data`, `macdrv_create_metal_device`, `macdrv_view_create_metal_view` and
    `macdrv_view_get_metal_layer`. **The judge's pattern is `trace:macdrv_d3dmtl:` followed anywhere on the
    line by the text, never `trace:macdrv_d3dmtl:<text>`:** what follows the channel is the name of the
    function that traces (in the Wine 10 engine's `winemac.so`, `my_macdrv_view_create_metal_view` and its
    like), and the text comes after it. Their order is printed and decides nothing (a comment in CodeWeavers'
    source names an order, by one lens of the check; CX1 step 2 reads it). Only D3DMetal calls these here: M0a
    found the calls in `libd3dshared`'s `InitializeForHWND` alone, and this engine holds no DXMT (CX1 step 5).
  - **J5, drawables over time:** `client_surface` lines on that channel whose first and last time stamps
    (`+timestamp`'s `<seconds>.<milliseconds>:` at the head of the line) are at least 30 s apart, and at least
    300 of them. **300 in 30 s is a floor chosen without a measurement,** and the line is traced only when the
    window's thread reads its event queue: so the count is at most the number of drawables asked for, never a
    frame rate, and nothing later quotes it as one. CX2's own count is the first.
  - **J6, no fault:** 0 `Unhandled page fault`, 0 `Unhandled exception` and 0 `Starting debugger` lines in
    `game.log` (M1's second start has 1, 0 and 1), and `game.out` holds `game exited rc=0;`.
  - **J7, Steam was up throughout** (read only where the run folder holds a `watch.txt`; the folder of M1's
    second start holds none, and the judge prints "J7 not read" for such a folder): **it holds when no reading
    of `watch.txt` between `game-env.txt`'s start and exit times says `steam.exe holds prefix: no`, and the
    last reading at or before the start and the first reading at or after the exit both say `yes`.** No
    reading inside the run is asked for: `watch` writes about every 36 s (35 to 51 s between the lines of
    M1's and S0b's files), M1's second start lasted 13 s, and a rule that wanted a reading inside the run
    would call a quick fault `VOID` where it is a `FAIL`. A missing reading before the start or after the
    exit is `VOID`. **A line of `watch.txt` carries a time of day and no date** (`game-env.txt`'s two lines
    carry both), so the judge compares times of day, and a run across midnight is not handled: `VOID`. On
    2026-12-19 a boxed Steam left by itself twice (M2), and a game that loses its Steam is not a verdict on
    D3DMetal. **For `engine-cx263-d3dm30` a missing `watch.txt` is `VOID`.**
  - Printed and written down, deciding nothing by itself: the `Loaded libd3dshared.dylib, does ... support
    non-native code regions` line (D25's effect; see Fail); D3DMetal's own `[D3DMetal:LOG` lines; the MoltenVK
    version line; `frame-fix.log`'s `found hwnd` line with its client size (a second sign that the game's own
    window existed).
- **What the judge says, in this order:** `VOID` if J1, J2, J3 or J7 does not hold; else `FAIL` if J6 does not
  hold; else `LOG-PASS` if J4 and J5 hold; else `UNDECIDED`. So M1's first start, which holds a missing
  framework and a page fault, is `VOID`.
- **The verdict of CX2, from the judge's word and James's sentence. Void is tested first, then Pass, then
  Fail; what is left is Undecided.**

  | The judge | "the main menu is drawn" | "a wrong or black picture" | "a dialog" | "no window" |
  |---|---|---|---|---|
  | `VOID` | Void | Void | Void | Void |
  | `FAIL` | Fail (a fault after the menu) | Fail | Fail | Fail |
  | `LOG-PASS` | **Pass** | Fail | Fail | Undecided |
  | `UNDECIDED` | Undecided | Fail | Fail | Fail if the game left by itself (ended by us: Void) |

  The Void list is tested before the table, whatever the judge's word.

- **Pass:** the judge says `LOG-PASS`, **and** James's word at step 6 was "the main menu is drawn".
- **Fail:** as the table says. The finding is the fault (winedbg's report: the module, the function, the
  registers), or the dialog's words, or James's words about the picture with the judge's counts. **A Fail is a
  verdict on option B only if `game.log` holds the `Loaded libd3dshared.dylib, does support non-native code
  regions` line:** with the line absent, or saying "does not", the start was not the like-for-like one D25
  decides, the fault may be the missing registration, and the run is Void until the reason is read.
- **Void, never a pass and never a verdict on route 1:** the judge says `VOID` (the run was not the one meant
  or left the box, J1; the trace was not on, the game never reached D3DMetal's DLLs, or the engine is not the
  one CX1 checked, J2; a fault of how the engine was put together, J3; Steam was not up throughout, J7);
  `bin/game.sh` refused or printed `BOX: VOID` (**with the variable set that is first repeated as `bin/steam.sh
  check` without it**, since the variable reaches the nettest too: Void either way, and the reason is then
  known); Steam came up on neither engine; the run was ended for the log's size; the game was ended by us with
  no fault and no dialog (step 6); James's sentence is missing or not one of the four (Screen Sharing dropped);
  a Fail without D25's line (above).
- **Undecided, never a pass:** a finding about the rules, in "Decides".
- **Decides:**
  - **Pass:** route 1 by option B is alive: D3DMetal 3.0 runs this game on Wine 11.0 where `%gs` is left
    alone. **Nothing is built or ported from that.** What a build plan would first need, each its own probe or
    reading, planned and checked: the picture on a save with a landscaping project and a number, against the
    untouched Wine 10 clone (V2's and V3's questions); which engine Steam runs on (step 4 says which worked);
    msync on or off; who sets the variable, and that the hack asks macOS 14 or later; the one-way prefix update
    of an installed Mac, 10.0 to 11.0, with a copy of the wrapper kept first (section 6); and **who publishes
    the engine**: today's engines come from Porting Kit's page, and this one would be compiled on the player's
    Mac from CodeWeavers' archive, which needs Homebrew's compilers, or published by the project, which is a
    question of its own (section 0, row 4). **And what it would not buy,** which James weighs before any plan
    is written: not the shared wrapper of section 2, since this engine and the 11.16 engine of Cities: Skylines
    II cannot serve one prefix's session (the protocol numbers); and nothing past Rosetta. Against "neither"
    the gain is Wine 11.0 in place of Sikarugir's 10.0, from a source the project compiles itself.
  - **Fail at `pthread_setname_np` again:** the reading after M2 is wrong about this tree, or the engine is
    not what CX1 step 5 says. Both are read before anything else runs.
  - **Fail elsewhere:** the named frame is the finding and the next step is a reading of it in `cx1/src/`, not
    a second start. A dialog about the GPU or a shader model would say the game is not on D3DMetal at all:
    J2 and CX1 step 7 are read again.
  - **Undecided** (the judge says `LOG-PASS` and James saw no window; or he saw the menu and J4 or J5 does not
    hold): it is a finding about the rules (J5 rests on an inference and on a floor nobody measured, CX1),
    written down with both readings. The rule is mended, and the judge's three test folders, its fixture and
    every mutant are run again (CX1 step 8), before a second start, which needs James's word of its own.
  - **Steam comes up on neither engine:** not a verdict. The ways on are a reading first: DXMT's pieces in a
    third engine of this build (the installed `winemetal.so` links `winemac.so` and `ntdll.so` directly and
    names `dxmt_acquire_remote_layer`, which CrossOver's winemac does not have; `otool -L` and `strings`,
    2026-12-19), or the game with no Steam (1.10 item 7).
  - **A finding in `status` or `watch`, or `CLOUD: CHANGED`:** rule 7's stop.
- **What would make CX2 a false pass, and what rules it out.** The game drawing through Wine's own `d3d12.dll`:
  the engine's four DLLs are D3DMetal's by their sums at CX1 step 7 and again on the day (J2), and on Wine's
  own the game stops at its Shader Model 6.6 dialog (V1). D3DMetal never loaded while something else drew a
  window: J3 and J4. Another engine than the one named, or that folder changed since CX1: `bin/env.sh` takes
  any folder that holds a `wine64` and `bin/game.sh` writes down only its name, so J1's name alone proves
  little; J2's sums are what holds it. A stale log: rule 9. Steam's window or a dialog taken for the game's:
  James's four sentences, J5's 30 s, and `frame-fix.log`. Drawables counted from Steam's processes: the judge
  reads `game.log` only, and Steam writes elsewhere. A judge that cannot say no, or cannot say yes: CX1 step 8
  saw it say `FAIL`, `VOID`, `UNDECIDED` and, on a typed folder, `LOG-PASS`; on a real good log only if D27's
  start ran.
- **Clean-up** (CLAUDE.md, "Clean up after every test"), once the result is written into this file:
  - **to the Trash at once, made by these probes:** `cx1/build/` (the objects; the engines are assembled, and
    a rebuild is minutes), `cx1/empty-prefix/`, and `game.log` if it is over 200 MB, after the lines the result
    cites are copied to `runs/CX2-<stamp>/excerpt.txt` without the Steam ID line and with the home path
    written `~`;
  - **kept, with the reason:** `cx1/dl/` and `cx1/src/` until James has decided what follows (a fault is read
    in the source, and a build plan would read it too), then to the Trash, since the archive can be fetched
    again against `m0/sha256.txt`; both engines while a clone may still run on them; the two clones, which end
    only through `bin/end-clone.sh` (exit criterion 9); the gate's backup `d3d12-probe-<stamp>` until the real
    wrapper has reported `current` after step 9, then offered for the Trash; the run folders' text;
  - **no process left:** no Steam, wineserver or game on the clone's prefix, and no `.crash` marker of this run;
  - **asked of James:** to empty the Trash once the clones ended at step 1 are in it (they hold no saved
    sign-in, `bin/end-clone.sh` removes it first; exit criterion 9 asks it at the end in any case);
  - **listed for James with its size, not removed, because earlier sessions made it:** `engine-1116-vkd3d`
    (2.4 GB by `du`, kept since V1 "until the next step is decided"), `engine-1116-d3dm30` (2.5 GB) and
    `m1/d3dmu.dll`, `build/` (7.3 GB), the backup `d3d12-probe-20261219-180940` (recorded as kept "until V1 has
    run", which it has), and the older backups under `<sm-state>/backup/`.

**CX2's run, 2026-12-19 (D26, James: "Yes, run CX2 now"; James at the Studio).**
- *Step 0:* no other Steam or prefix holder; `GATE: PASS` (cloud change 228, backup `d3d12-probe-20261219-215042`).
- *Step 0a (D27), the Wine 10 control:* Steam up in the box with no window and no finding; the game on `wine.w10`, traced,
  without the variable; James at 21:55: "main menu is drawn, everything looks normal"; the menu left up a full minute,
  quit from the menu; `game exited rc=0`; saves `CONTROL: HELD`; five minutes, `FINDING: none`; Steam stopped, 0
  processes left. **The judge said `UNDECIDED`, J1 to J4, J6 and J7 holding, J5 not: 0 `client_surface` lines**, as
  expected. In the log: the module lines of `dxgi.dll` and `d3d12.dll`, each of the four J4 functions once, three
  `[D3DMetal:LOG` lines, and **`Loaded libd3dshared.dylib, does support non-native code regions` on Wine 10 with no
  variable set**, the first sight in a log of what CX1 inferred from strings (D25). 21.7 MB of log for 1 min 36 s.
- *Step 1:* both clones ended and made again from that gate (build 27381670), 0 differences, 0 unsynced. *Step 2:*
  `wineboot -u` on `engine-cx263-d3dm30`, 57 s, rc 0, no question asked; `BOX: HOLDS` on that engine. *Step 3:*
  `AeDebug` `Debugger` `false` → `winedbg --auto %ld %ld`.
- *Step 4, first start:* Steam on `engine-cx263` came up boxed with no finding, but **showed a window "Sign in to
  Steam"** by 22:05, which no Wine 10 or 11.16 start of these clones showed. Nothing was typed. Its own login log:
  `Start offline - 1`, then `SetLoginState: WaitingForCredentials - Password is not set`. James (2026-12-19): "I think
  we should try and find the source of the problem in the solution to it and then make that what we create." Steam
  was stopped (22:31, 0 processes left) and CX2 held at step 4.

**The source: CrossOver Hack 12735 (found 2026-12-19, in `cx1/src`).** CrossOver's `GetUserNameA` and `GetUserNameW`
(`dlls/advapi32/advapi.c:51-59`, `:76-84`) return the fixed name `crossover` unless `CX_REPORT_REAL_USERNAME` is set,
and its `shellpath.c:2635-2636` writes `crossover` into `%USERPROFILE%` the same way. Wine's DPAPI
(`dlls/crypt32/protectdata.c:725-741`, the same file in both trees, byte for byte) hashes `GetUserNameA`'s answer into
the key it derives. So data that Wine 10 or 11.16 protected under the real user name, which both report (neither
`advapi32.dll` holds the variable's name), cannot be unprotected on CrossOver's build. **That Steam's saved sign-in is
such data is inferred** from that and from the log's `Password is not set`, and is to be confirmed by the next start.
On the clone, `whoami` on the unpatched `engine-cx263` printed `<host>\crossover`. No other CrossOver hack in the
DLLs that could bear on identity or encryption (ntdll, kernelbase, kernel32, advapi32, crypt32, rsaenh, bcrypt,
iphlpapi, mountmgr, nsiproxy, netapi32, secur32, sechost, wbemprox) was found; their comments name other launchers,
loaders and Rosetta.

**The fix, built into the engine on James's word (above):** `surviving-mars-relaunched/tools/cx263-real-username.patch`
takes both halves out, so `advapi.c` equals upstream 11.16's line for line and `shellpath.c` asks `GetUserNameW` as
upstream does. Applied to `cx1/src/sources/wine`; `advapi32.dll` and `shell32.dll` (x86_64 and i386) rebuilt in
`cx1/build` in 1 s and copied into both engines (a plain copy equals `gmake install` here: `kernel32.dll` in the build
and in the engine are equal), the originals kept in `cx1/hack12735-originals/`. Both sums files gained the four DLLs
(10 and 15 files, all ok); 0 `CX_REPORT_REAL_USERNAME` and 0 UTF-16 `crossover` in the new DLLs; `whoami` on the
clone now prints the real user on both engines. The judge's fixture and twelve mutants were run again against the new
sums: all as before. A setting (`CX_REPORT_REAL_USERNAME=1` in `bin/env.sh`) would have done the same without a
build; the patch was chosen so that the engine itself behaves as the prefix expects, with nothing every launcher must
remember to set.

**CX2 steps 4 to 9, after the fix (2026-12-19 22:35 to 2026-12-20 12:45).** *Step 4, again:* Steam started on the
patched `engine-cx263` at 22:35:53 (the second of the three starts allowed), boxed; its log went from `Start offline`
to `Success`, which confirms the inference above; no wine window, so no sign-in window. *Steps 5 and 6:* the game
started at 22:39:07 on `engine-cx263-d3dm30`, traced, with the hack's variable for that command only. James, at
10:42 the next morning: **"main menu is drawn, everything looks normal"**. The menu had then been up about 12 hours,
unattended, far past step 6's minute. Before the load James read the autosave option as "same as before", which is
S0b's reading (On, 2 autosaves, every 5 sols); then **"Loaded, then I quit"**: the colony loaded on Wine 11.0 with
D3DMetal 3.0, and the game exited at 12:33:17 with `rc=0` and its DLLs detached in order. *Step 7:* the saves after
the game: 14 files, 3 changed (2 of them account files, as in the control; the third is likely an autosave of the
load), 0 new, 0 gone, 0 unsynced, `CONTROL: HELD`; status at 12:39:48 `FINDING: none`, 39 cloud lines for the game
and 0 of them a sync or an upload; Steam stopped, 0 processes left; the watch ended itself after 1,400 readings, all
boxed, 0 connections outside localhost, no finding. *Step 9:* James started the real game from its app; **"Yes to
both"**: it signed in with no login asked and said `current`; at the menu `bin/cloud-after.sh` said **`CLOUD:
UNCHANGED`** (change number 228, the gate's).

*Step 8, the judge (25 minutes over a 12.2 GB log):* J1 to J6 hold. J2: `dxgi.dll` and `d3d12.dll` loaded, the
sums ok, no `wined3d.dll`, `d3d11.dll` or `D3D12Core.dll`. J3: 0 `Failed to dlopen`, 0 assertions. J4: each of the
four functions once. **J5: 101,760,894 `client_surface` lines over 50,043 s** (the floor was 300 in 30 s; as J5 says,
a count of drawables asked for, never a frame rate). J6: 0 page faults, 0 exceptions, 0 `Starting debugger`. Printed:
the non-native line, 3 `[D3DMetal:LOG` lines, frame-fix's window found at 4.5 s. **J7 did not hold, so the judge's
word is `VOID`:** J7 compares the watch's clock times with the game's start and exit, which carry dates only in
`game-env.txt`, and by design answers `midnight-or-missing` for a run whose start and exit fall on different days.
This one started on 2026-12-19 and ended on 2026-12-20. **Read by hand, in the watch's line order, J7 holds:** the
reading before the start says yes, the 1,384 readings from the start to the exit all say yes, and so does the
reading after it (`yes 0 yes`, what J7 asks). **So by the plan's table CX2 is Void as run**, a defect of the judge's
reading of time and not of the run. Every other measurement is what a pass asks for: the judge's rules J1 to J6,
James's "main menu is drawn", a loaded colony, and the cloud unchanged. What follows is James's: J7 made to read
the watch by line order between the lines that bracket `game-env.txt`'s start and exit, tested first on the
fixture, the twelve mutants and a new mutant that crosses midnight, then run once on this unchanged run folder; or
CX2 run again, inside one day.
**James chose the first on 2026-12-20 ("Fix judge, re-judge").** **J7, as fixed the same day** (`cx1/judge.sh`; the judge that
said `VOID` is kept as `cx1/judge-before-j7-fix.sh`, and CX2's first `judge.txt` as `judge-before-j7-fix.txt`): the
watch's lines carry a clock time and no date, so they are read in line order. The first is taken to be on the
game's start day if its clock time is not after the start's, else on the day before (the watch is started first),
and each time the clock goes back a day is added; the start and exit, with their dates from `game-env.txt`, are
then compared with those times. The rule itself is unchanged: a reading before the start says yes, none from the
start to the exit says no, and the first at or after the exit says yes. *Tested before it was run on CX2*
(`cx1/judge-tests.txt`): the fixture and the twelve mutants give what they gave at CX1; seven new cases made by
`cx1/make-midnight.sh` in `cx1/mutants-midnight/`, two of which must hold J7 (a run over midnight with Steam up
throughout; a run that starts after midnight with the watch's first reading before it) and five of which must not
(a `no` inside the run after midnight, a `no` before midnight, no reading after the exit, a fourteen-hour run with
a `no` at 06:00, and a `no` before the start across midnight), all as meant, where the judge before the fix said
`VOID` for all seven; and the three old run folders give the same words and the same J7 lines from both judges.

**CX2's verdict (2026-12-20): PASS.** The fixed judge, run once on the unchanged run folder (25 minutes): J1 to J7
hold, J7 `yes 0 yes`, every other line as in the first run, **`WORD: LOG-PASS`**; with James's "main menu is drawn"
at step 6, the table's word is **Pass**. So, by "Decides": **route 1 by option B is alive: D3DMetal 3.0 runs this
game on CrossOver 26.3's Wine 11.0, where `%gs` is left alone,** here with the engine's user-name hack taken out
(above) so that Steam's saved sign-in reads. **Nothing is built or ported from that.** What a build plan would
first need is listed in "Decides" under Pass (the picture against Wine 10 on a save with a landscaping project and
a number, V2's and V3's questions; which engine Steam runs on: the patched `engine-cx263` worked; msync; who sets
`CX_APPLEGPTK_LIBD3DSHARED_PATH`; the prefix update of an installed Mac with a copy kept first; who publishes the
engine), and to it this run adds one item: **the user-name patch**, `surviving-mars-relaunched/tools/cx263-real-username.patch`,
which any engine built from CodeWeavers' archive for a prefix made by another Wine needs. And what it would not
buy, which James weighs before any plan is written: not the shared wrapper of section 2, and nothing past Rosetta.
The cited lines of the game's log are in `runs/CX2-20261219-215041/excerpt.txt` (14 lines, the home path written
`~`, no Steam line).

**CX2's clean-up (2026-12-20):** to the Trash, made by these probes: the run's `game.log` (11 GB by `du`, after the
excerpt), `cx1/build/` (3.2 GB) and `cx1/empty-prefix/`; no Steam, wineserver or game left. Kept, with the reason:
`cx1/dl/` and `cx1/src/` (now carrying the user-name patch) and both engines until James has decided what follows;
the two clones, which end only through `bin/end-clone.sh`; the run folders' text; the control run's `game.log`
(21.7 MB, under the 200 MB line). Offered for the Trash, since the real wrapper reported `current` at step 9: the
gate's backup `d3d12-probe-20261219-215042` (358 MB); to the Trash on 2026-12-20 (James: "Continue", to that offer). Listed for James with their sizes, made by earlier sessions:
`engine-1116-vkd3d` (2.4 GB), `engine-1116-d3dm30` (2.5 GB), `m1/d3dmu.dll` (8 KB), `build/` (7.3 GB), the backups
`d3d12-probe-20261219-180940` and `-190852` (358 MB each) and the four older `d3d12-probe-202612*` backups (504 to
535 MB each), all in Surviving Mars's state folder.

### CX3. Route 1, option B: is the picture right, against Wine 10, and a first number (James at the Studio, in front of it)

Drafted 2026-12-20 on James's word ("We can check that before moving on"), after CX2 passed. It is V2 and V3 for
option B: the first item a build plan would need ("CX2's verdict"). **check-it'd 2026-12-20 — build-ready-with-fixes
(pass 1, two lenses on Fable, folded the same day, and a fitted re-check of the fold, folded; "Review corrections (check of 2026-12-20, CX3)").**

**The question:** does the game draw the same on CrossOver 26.3's Wine 11.0 as on today's Wine 10, on a colony
with a landscaping project (the case that blacked out the map on D3DMetal 2.1, 1.1), and how do the two compare in
speed, in one session.

**What the reading of 2026-12-20 fixes before the run.**
1. **D3DMetal is the same on both sides, byte for byte:** the Wine 10 clone's engine and `engine-cx263-d3dm30`
   hold the same `D3DMetal.framework` (one sha256 over all its files, sorted), the same `libd3dshared.dylib`, and
   the same `dxgi.dll` and `d3d12.dll` in `x86_64-windows`. So a difference in the picture or in speed can come
   only from Wine (its `winemac.drv`, `ntdll`, the code-region hack, msync), not from D3DMetal.
2. **The Wine 10 clone's engine is named by its path:** `scratch-w10.app/Contents/SharedSupport/wine.w10`, written
   `<w10e>` below. A bare `wine.w10` is taken from the probe folder (`bin/env.sh:7`), where there is none, and every
   script refuses (`:9`).
3. **msync differs as the box scripts stand:** `bin/env.sh:19` sets `WINEESYNC=1 WINEMSYNC=1` only for an engine
   whose `version` says 10, and unsets them otherwise (`:18`); both CrossOver engines' `version` reads `wine
   crossover-sources-26.3.0 (Wine 11.0)`. CrossOver's tree has msync (`dlls/ntdll/unix/msync.c`, and its
   `ntdll.so` names `WINEMSYNC` and not `WINEESYNC`); its wineserver prints `msync: up and running.` at its start
   (`server/msync.c:650`), but `bin/steam.sh` starts the wineserver with its output to `/dev/null`; a process whose
   msync differs from the server's logs `Server is running with WINEMSYNC but this process is not` and exits
   (`dlls/ntdll/unix/msync.c:600-601`). So, as they stand, the Wine 10 leg runs with msync and the Wine 11.0 leg
   without, which says nothing about the picture and biases the number. D29.
4. **Both clones hold the same eleven saves by name** (read 2026-12-20), but the Wine 11 clone's `thehoarse` was
   rewritten at 12:33 on 2026-12-20, the minute James quit CX2 after loading it. So a save can differ between the
   clones, and step 0 compares the chosen save's sha256 in both. Which save holds a landscaping project is not known
   from here (the files are not read; rule 10): D28.
5. **CX2's gate backup is in the Trash,** so `bin/saves.sh` needs a new gate (step 0). It compares with the gate's
   listing only (`bin/saves.sh:25-29`), so whether a leg wrote a save is read from that leg's own `before` and
   `after` listings, compared with each other; and its verdict `CONTROL: HELD`/`NOT HELD` and exit code are not
   read here (a clone equal to the gate gives `NOT HELD`, exit 1, which is normal): its counts are.
6. **`tools/load-probe.sh --attach` has never been run on a clone** (V3 did not run). It starts no Wine, no launcher
   and no trap with `--attach` (`:91`, `:120-122`, `:156`, `:161`) and refuses without it while the game runs
   (`:60`); it takes `SM_WRAPPER` as it is (`common/wrappers.sh:105-108`); it copies the clone's `LocalStorage.lua`
   into its run folder under the real state folder's `runs/` (`:84`) and prints the saved display options on its
   `saved before this run:` line (`:110`). It runs outside the box and reads the clone's prefix (`:52`, `:84-85`,
   `:121-122`), so a `watch` reading that lands in that instant can count its child as a process that is not boxed
   (`bin/env.sh:35`); the watch then stops Steam and ends the prefix's session with `wineserver -k`
   (`bin/steam.sh:61-64`), which ends the game too: hence it runs last in each leg, after the picture.
7. **The clones' display options are the same** (read 2026-12-20, the six keys of `tools/load-probe.sh:110` in
   each clone's `LocalStorage.lua`): `Resolution` 2560 by 1440, `Upscaling` FSR 2, `VideoPreset` Custom; neither
   sets `MaxFps` or `Vsync`, so both are at the game's defaults (limit 240, Vsync on), under which this Mac ran
   capped at 60 with FSR 2 on 2026-12-11. So the capture pairs differ by no option, and the frame rate will likely
   read 60 in both legs: D31.

- **Needs:** CX2 passed. D28 to D30. James in front of the Studio, not over Screen Sharing (a picture and a
  number; V3's note). No download and no compile; `bin/env.sh` changes only if D29 says so.
- **Where each command runs:** `bin/...` and `runs/...` from `<probe-d3d12>`; `tools/load-probe.sh` from the repo,
  with `SM_WRAPPER` the clone's full path.
- **Steps:**
  0. As every probe begins (section 4's opening): rule 1's check; James is told that nothing else starts a
     Steam, and asked not to play on the MacBook until step 3. `bin/gate.sh runs/CX3-<stamp>`: `GATE: PASS`.
     `mkdir -p runs/CX3-<stamp>-w10`. Then the saves before anything runs, both against that gate:
     `RUN=runs/CX3-<stamp>-w10 bin/saves.sh scratch-w10.app <w10e> runs/CX3-<stamp> before` and
     `RUN=runs/CX3-<stamp> bin/saves.sh scratch-w11.app engine-cx263-d3dm30 runs/CX3-<stamp> before`. **The save of
     D28 must have one sha256 in both listings,** column 4 of `runs/CX3-<stamp>-w10/saves-before.tsv` and
     `runs/CX3-<stamp>/saves-before.tsv`, compared by a command that prints `same` or `differs` and no name; if it
     differs, James picks another save. **The six display keys of fact 7 are compared again** in both clones'
     `LocalStorage.lua`, printing `same` or `differs`; if they differ, they are made equal in the game's Options
     before any number, or the picture pairs are read knowing it. If D29 says yes, the change to `bin/env.sh` is made before
     this step, `bin/test-box.sh` and `bin/test-mutants.sh` are run (they show that nothing else broke: no test of
     theirs reads `:18-19`), and `bin/boxed.sh scratch-w11.app engine-cx263 /usr/bin/env | grep -c '^WINEMSYNC=1$'` (1) and `... | grep -c
     '^WINEESYNC='` (0), and the same with `engine-cx263-d3dm30`, are kept in the run folder as counts: the
     environment itself is never printed (it holds whatever the shell holds): that, each
     leg's `game-env.txt` and 0 lines of `msync.c:600`'s text in each `game.log` are the evidence that msync was
     as meant.
  1. **The Wine 10 leg, on `scratch-w10.app`, in `runs/CX3-<stamp>-w10`,** everything on `<w10e>` (rule 12), as CX2
     step 0a: `bin/steam.sh check scratch-w10.app <w10e>` (`BOX: HOLDS`); Steam `start` with `watch`, three
     minutes, `status` (`FINDING: none`, no sign-in window). **This is this clone's first Steam start:** macOS's
     microphone question may come (rule 11) and James answers it; it is not a finding. Then the game as one
     command line: `MTL_HUD_ENABLED=1 WINEDEBUG=+loaddll,err+all RUN=runs/CX3-<stamp>-w10 bin/game.sh
     scratch-w10.app <w10e> > runs/CX3-<stamp>-w10/game.out 2>&1`, with the click helper. (`+loaddll` shows
     which `dxgi.dll` and `d3d12.dll` were loaded, at small cost and the same in both legs; no `+module`, `+seh` or
     `+macdrv_d3dmtl`: CX2's trace wrote 1 GB an hour and costs speed.) **This clone has not loaded a colony yet:
     before the first load James reads the autosave option aloud**, and it is written down (rule 6).
     - **The picture, paused (V2's list):** the save of D28 is loaded and **paused at once**. **Capture 1, before
       the camera is touched** (the save holds the camera): the view the save opens on. Then, still paused: if the
       save holds no landscaping project, James **places one** (RC Dozer: Flatten) at a spot he names by a
       landmark, which is written down in this leg and used again in the next; **capture 2**, the map with the
       project; **capture 3**, the overview map. Then he looks at the domes, the user interface and the build
       menu, moves the camera for two minutes, and unpauses for a minute to look for flicker and a dust storm
       if one comes. His word per item is written down with the time. Captures: `bin/winlist` gives the game's
       window and `screencapture -x -o -l <id>` takes it alone (as `tools/load-probe.sh:148`), into the leg's run
       folder; none is taken while a Steam window is in front of the game.
     - **The number, last (V3's leg):** after the picture; if D31 says so, James first sets Vsync off and the frame
       limit to Unlimited in the game's Options, the same in both legs; then at the game's normal speed and a view
       he names, camera still: `SM_WRAPPER=<probe-d3d12 full path>/scratch-w10.app SECS=300 bash tools/load-probe.sh --attach
       cx3-w10` from the repo. **After it, `samples.tsv`'s second column (the game's processor share) is read: if
       it is 0 throughout, the sampler did not find the clone's game (`:76`), the leg has no number, and the next
       leg's number is not taken until that is understood.** The counter's frame rate is read off its captures.
     - He quits to the menu **without saving** and then out of the game. `RUN=runs/CX3-<stamp>-w10 bin/saves.sh
       scratch-w10.app <w10e> runs/CX3-<stamp> after`; five minutes with Steam up, `status`; `bin/steam.sh stop
       scratch-w10.app <w10e>`; no process holds the prefix.
  2. **The Wine 11.0 leg, on `scratch-w11.app`, in `runs/CX3-<stamp>`:** the same, with Steam on the patched
     `engine-cx263` (CX2 step 4: it signed in there) and the game on `engine-cx263-d3dm30` with
     `CX_APPLEGPTK_LIBD3DSHARED_PATH=<probe-d3d12>/engine-cx263-d3dm30/lib/external/libd3dshared.dylib` as a
     prefix of the game's command line only (CX2 item 3; `bin/game.sh` does not record it), written into
     `note.txt` with `<probe-d3d12>`. **If D29 says yes, Steam's `status` must say `FINDING: none` with no sign-in
     window before the game is started** (msync changes Steam's configuration from CX2's); if Steam or the game
     faults with msync, the whole leg is run once more without it (`bin/env.sh` put back and the box's two tests run again, Steam
     restarted), after
     the D28 save's sha256 is compared again, and the number says so. The same save, the same pause and captures,
     **the same landmark for the project**, the same view and `SECS=300 ... --attach cx3-w11`, the quit without
     saving, the saves reading, five minutes, `status`, and `bin/steam.sh stop scratch-w11.app engine-cx263`. The
     autosave option is read aloud again: this leg must not differ from the other by it.
  3. **The cloud itself** (rule 7), as CX2 step 9: James starts the real game from its app; no login asked,
     `current`; at the menu `bin/cloud-after.sh runs/CX3-<stamp>`: `CLOUD: UNCHANGED`.
- **Read:** James's words per item in both legs; **the three pairs of captures side by side,** one pair per
  capture number; in each `game.log` which `dxgi.dll` and `d3d12.dll` were loaded (`system32`, as J2), the count of
  `err:` lines, any `Unhandled`, and 0 msync mismatch lines; each leg's `game-env.txt`; the two `load-probe`
  summaries (processor share, graphics card load, their `saved before this run:` lines) and the counter's frame
  rate; each leg's `before` and `after` listings compared with each other, all four columns, counts only (how many
  files changed, are new or are gone in that leg); `watch.txt` and `status` of each leg; which leg ran first.
- **Pass:** each pair of captures shows no difference James can see, the landscaping project included, and in the
  live look he saw nothing black, missing or flickering in the Wine 11.0 leg that the Wine 10 leg did not show; both
  legs loaded `system32`'s `dxgi.dll` and `d3d12.dll`; no `Unhandled` and no crash in either; both boxes held; the
  cloud is unchanged.
- **The number is not a gate** (D8's reasoning): the two legs side by side, with whether msync was the same in
  both (D29), and James's word on how the Wine 11.0 leg plays. **The two `saved before this run:` lines must be the
  same, or the number is Void** (the clones' display options, frame limit and Vsync); if both legs sit at the frame
  limit, the frame rate is reported as capped and only the processor share and graphics load are compared. **The
  Wine 10 leg runs first and is the cold one** (its clone has never loaded a colony; whether Metal's shader cache is
  shared between the clones is not known), and the record says so; a small gap between the legs is not read as a
  difference. Compare only these two legs of one session, with nothing in front of the game's window and no Screen
  Sharing viewer (C89's caveat); both run in the box, so a number from here is not compared with the real
  wrapper's. A `watch` finding at the sampler's start (fact 6) ends Steam and the game: that is not a crash under Fail; it
  voids that leg's number, not its picture; the after-saves reading still runs; and the number is taken again only
  after Steam and the game are started again and the D28 save's sha256 is compared again.
- **Fail:** a difference in the picture that he sees, written down with both captures of the pair and the log
  lines; or an `Unhandled` or a crash in either leg, with its log lines. The next step is a reading of the
  difference in the two Wines (`winemac.drv` first: D3DMetal is the same), not another start.
- **Void:** a leg whose box did not hold, whose game did not load `system32`'s D3DMetal DLLs, or whose save's
  sha256 differed from the other leg's at load; or a `CLOUD: CHANGED`, which is rule 7's stop.
- **Decides:** pass: the picture is no reason against option B, and the number says what Wine 11.0 costs or
  gains against Wine 10 here; the build plan's next items (who publishes the engine, the prefix update of an
  installed Mac) are James's to weigh with what it would not buy ("CX2's verdict"). Fail: the reading above.
- **Its cost:** two Steam starts and two game starts in the box, with James for each load and each look; over an
  hour (an estimate: about twenty minutes a leg, with steps 0 and 3 besides).
- **Clean-up:** the hand captures stay in the run folders and `load-probe`'s two run folders under the real state
  folder's `runs/` (its captures and its copy `LocalStorage.lua.before`) until the result is written and James has
  seen them, then all go to the Trash (they may show colony names: never committed); the logs' text kept. The
  gate's backup is offered for the Trash only after step 3 says `CLOUD: UNCHANGED` and the real game said
  `current` (rule 7's repair needs it otherwise). If D29 changed `bin/env.sh`, the change stays unless step 2's fallback
  put it back, and the record names which.


**CX3's run, 2026-12-20 (D30, James: "As recommended, use Adamms, run it now"; James at the Studio, in front of it).**
Run folders `runs/CX3-20261220-174005-w10` (the Wine 10 leg, first, the cold one) and `runs/CX3-20261220-174005`
(the Wine 11.0 leg); every time below is from their `note.txt`.

- **Before step 0:** with D29's line in `bin/env.sh` (`bin/env.sh.before-cx3` is the copy before it),
  `bin/test-box.sh all`: 124 checks, 0 not ok, no process left (6 min 21 s); `bin/test-mutants.sh`: 43 red, 0
  survived or did not apply (2 h 48 min, longer than told). Both outputs are in the Wine 11.0 leg's folder.
- **Step 0 (17:40):** the real game and its Steam had been started at 16:38 and were quit on request first. Gate
  PASS (change number 232). Saves `before` in both clones: 14 files, unsynced 0. The display keys: `same`. msync
  by `bin/boxed.sh ... /usr/bin/env`: both CrossOver engines `WINEMSYNC=1` 1 and `WINEESYNC=` 0; Wine 10 1 and 1.
- **D28's save was refused by the game:** `Adamms` is from 2026-11-05, a save of 1.1.1, and 1.2.0 refuses those
  (as found on 2026-12-09); the recommendation that named it had not read its date. James chose `Lobotic Rabotoly`
  (2026-12-12), which has no RC Dozer, and then `orchestration` (2026-12-14; James: "i had to switch to
  orchestration, no lanscape rover..."). Its sha256 was `same` in both clones. Both legs loaded it.
- **The Wine 10 leg (17:40 to 20:41):** Steam's first start in that clone: no microphone question, `FINDING: none`
  in every one of 297 readings. Autosave On, 2, every 5 sols (James's capture of Options). The three captures and
  James's look: everything drawn, the Flatten project's outline over the ground and the ridge it was placed on, no
  black area; "domes, UI and build menu look normal, no flicker". `game.log`: `system32` `dxgi.dll` and `d3d12.dll`
  loaded, 10 `err:` lines, no `Unhandled exception`, no page fault, 0 msync mismatch lines; box HOLDS before and
  after. Saves after: the two account files and the loaded save itself changed, though James quit without saving
  (as CX2's save); unsynced 0. Status after five minutes: no sync or upload.
- **The Wine 11.0 leg (20:43 to 21:29):** Steam on `engine-cx263` with msync: `FINDING: none` in all 75 readings, no
  sign-in window. Its first two starts were refused, "something holds the clone's prefix", while the leg's own
  `watch` was already waiting; from outside no process held the prefix; the watch was stopped, Steam started, the
  watch started again. (In the Wine 10 leg the watch was also started first and the start went through: not read
  further.) The game's window came up at 2304x1296 and went full screen at 2560x1440 by itself. Autosave the same
  (James's photo). The three captures and James's look: the same as the Wine 10 leg's, with "domes, UI and build
  menu look normal, no flicker". `game.log`: `system32` DLLs loaded, 8 `err:` lines, no `Unhandled exception`, no
  page fault, 0 msync mismatch lines, `game-env.txt` with `WINEMSYNC=1`; box HOLDS before and after. Saves after:
  only the two account files changed; unsynced 0. Status after five minutes: no sync or upload.
- **The pairs side by side:** no difference of drawing. What differs is not the renderer: the Wine 10 leg's first
  capture was taken after the camera had moved (a rocket, close up; the Wine 11.0 leg's is the view the save opens
  on); its second in daylight and the other's at night (the Wine 10 leg had been unpaused longer); the project a
  little larger and further west in the Wine 11.0 leg; the overview map's scan of one sector a little further.
- **Step 3:** James started the real game at about 21:24, while the Wine 11.0 clone's Steam was still in its five
  minutes, and quit it when asked; `bin/cloud-after.sh`: change number 232 at the gate, `CLOUD: UNCHANGED`; James:
  "No login, current". The gate's backup `d3d12-probe-20261220-174006` (361 MB) then went to the Trash on James's
  word ("Trash it"); the hand captures and `load-probe`'s four run folders had gone after he saw the pairs.

**The number (Void by its own rule, and read anyway as a first look).** The `saved before this run:` lines differ:
the Wine 10 leg's Vsync-off sample had no `MaxFps` (240), the Wine 11.0 leg's `MaxFps = "Unlimited"`. That cannot
bind below 240 FPS and no reading reached it, but the rule says Void. D31 was not in force at the Wine 10 leg's first
sample either: James's "options set" had not applied, so that sample ran with Vsync on (60, 59.5, 59.5 FPS, 12.0 to
12.5 ms of GPU, processor 164 %, graphics card 82 %), at night. The samples with Vsync off, all at Sol 78 in
daylight, camera on the project and the ridge:

| leg | counter's FPS (3 captures, all in the first minute) | GPU ms | processor, mean | graphics card, mean |
|---|---|---|---|---|
| Wine 10 | 129.14, 114.25, 134.85 | 6.82, 7.20, 6.75 | 343 % | 86 % |
| Wine 11.0, first | 145.47, 60.00, 61.48 | 6.80, 6.49, 7.27 | 256 % | 78 % |
| Wine 11.0, second | 168.29, 60.00, 60.00 | 5.68, 6.56, 5.90 | 253 % | 73 % |

The GPU time per frame is the same on both Wines. On Wine 11.0 both samples began faster than any Wine 10 reading
and then held at the display's 60 Hz (frame interval 16.67 ms) with Vsync off, for about 4 and about 2 minutes,
while the processor share fell (about 235 % and 200 %) and the graphics card read 80 to 90 % busy, more than the
game's frames explain. James watched the second sample: "no popups this time". In both, the hold began 6 to 17 s
after the sampler's first window capture (21:04:26 to 21:04:43, 21:14:57 to 21:15:03): a hypothesis, not shown. A
third sample with no capture and the counter read by eye was offered; James: "Quit now".

**CX3's verdict (2026-12-20): PASS for the picture** (James, shown the three pairs side by side in Preview: "they all
look the same"; nothing in his live look of either leg, `system32`'s D3DMetal DLLs in both legs, no `Unhandled` and no crash, both boxes held,
the cloud unchanged). **The number is Void** (the `MaxFps` line) and, read anyway, says: the same GPU cost per
frame, and on Wine 11.0 a hold at 60 FPS with Vsync off that Wine 10 did not show, its cause not known (the
captures, msync, or CrossOver's `winemac.drv`; only one of them was on in one leg alone: msync). Decides: the
picture is no reason against option B. What Wine 11.0 costs or gains in frames is not known yet; the hold at 60 is
the first thing to read before a build plan counts on a frame rate.


### CX3b. Is Wine 11.0's hold at 60 FPS made by the sampler's window captures? (James at the Studio)

**Asked 2026-12-20 after CX3 (James chose "No-capture FPS sample (Recommended)", then "ok, let's go").** Not
check-it'd: it repeats CX3's Wine 11.0 leg command for command and adds one read-only sampler with no capture. It
reads one thing: whether the hold at 60 FPS (CX3's number) comes when nothing captures the game's window.

- **Run folder** `runs/CX3b-<stamp>`; every command from `<probe-d3d12>` as in CX3.
- **The sampler,** `runs/CX3b-<stamp>/sample.sh <secs>`: every 5 s, the processor share of the clone's `Mars.exe`
  and the graphics card's utilisation, by `tools/load-probe.sh`'s own `cpu_of` and `gpu_util` (`:77-82`), into
  `samples.tsv`. No window list, no `screencapture`, no file of the game read or written. It runs outside the box,
  as `load-probe.sh` did (fact 6), so a `watch` finding at its start would void the number, not the leg.
- **Steps:**
  0. Rule 1's check; `bin/gate.sh runs/CX3b-<stamp>`: `GATE: PASS`; `RUN=runs/CX3b-<stamp> bin/saves.sh
     scratch-w11.app engine-cx263-d3dm30 runs/CX3b-<stamp> before`; the loaded save's sha256 (column 4) compared
     with CX3's Wine 11.0 `saves-before.tsv`, printing `same` or `differs` (that leg did not rewrite it).
  1. Steam on `engine-cx263`: `start` first and `watch` after it (CX3: a waiting watch made `start` refuse), three
     minutes, `status`: `FINDING: none`, no sign-in window.
  2. The game with CX3's Wine 11.0 command line (`MTL_HUD_ENABLED=1`, `WINEDEBUG=+loaddll,err+all`, the
     `CX_APPLEGPTK_LIBD3DSHARED_PATH` prefix). James checks Options > Display reads Vsync Off and the limit Unlimited
     (as CX3's Wine 11.0 leg saved), loads the same save, unpauses at normal speed, puts the camera on the ridge,
     and leaves camera and mouse still.
  3. `sample.sh 300`: **James reads the counter's FPS and GPU ms aloud at each minute, 1 to 5.** Then **one window
     capture** (`screencapture -x -o -l <id>`, as `tools/load-probe.sh:148`), and `sample.sh 120` with his readings
     at 1 and 2 minutes. Nothing else is in front of the game.
  4. He quits without saving and out of the game; saves `after`; five minutes with Steam up; `status`;
     `bin/steam.sh stop scratch-w11.app engine-cx263`; he starts the real game (no login, `current`);
     `bin/cloud-after.sh runs/CX3b-<stamp>`: `CLOUD: UNCHANGED`.
- **Decides:** no hold in the five minutes and a hold after the capture: the captures made it, and Wine 11.0's
  number is its uncapped one (read against CX3's Wine 10 sample, knowing that one had captures and did not hold).
  A hold with no capture: it is in Wine 11.0 or msync, and the next probe runs the same with msync off. No hold in
  either part: the capture is not the trigger by itself, and the hold stays unexplained.
- **Void:** the box did not hold, the save's sha256 differs, or `CLOUD: CHANGED` (rule 7's stop).
- **Clean-up:** the one capture to the Trash once read; the gate's backup after `CLOUD: UNCHANGED` and `current`, on
  James's word; `sample.sh` and the tables kept in the run folder.


**CX3b's run, 2026-12-20 (James at the Studio), run folder `runs/CX3b-20261220-213431`.** Step 0: rule 1's check
clean; `GATE: PASS`; saves `before` 14 files, unsynced 0; the loaded save's sha256 `same` as CX3's. Steam on
`engine-cx263`: its first `start`, run straight after `check` in one command line with no `watch` running, refused
"something holds the clone's prefix"; three seconds later, with 0 holders by `lsof`, it started. So CX3's two refusals
came from `check`'s own processes still exiting, not from the waiting `watch` as CX3's record guessed. `status` after
three minutes: `FINDING: none`, no sign-in window. The game started full screen; James's capture of Options (taken
before the sample, the one capture of the run): Vsync Off, limit Unlimited, 2560x1440. He loaded `orchestration`,
unpaused, the camera on the ridge, and said "Ready" at 21:40:28. With no capture of any kind on the Mac, he read the
counter from two phone photos: **179.84 FPS, 5.46 ms GPU, 5.58 ms frame interval at 21:41:55; 180.05 FPS, 5.38 ms,
5.56 ms at 21:42:29,** the frame-interval graph flat in both. The sampler (26 readings, 21:40:30 to 21:42:58):
processor 222 to 250 %, graphics card 54 to 86 %, with no step down like the ones CX3's samples showed when their
hold began. Both CX3 samples were holding at 60 by this point (their holds began 6 to 17 s after the first capture).
James then asked why he was doing this, "This seems like really excessive"; his two readings already answered the
question, so the rest of the sample and the capture part of step 3 were dropped on his word ("Yes, stop it, game
quit"). `game.log`: `system32` `dxgi.dll` and `d3d12.dll`, 8 `err:` lines, no `Unhandled exception`, no page fault,
0 msync mismatch; `game.sh` rc 0, box HOLDS. Saves after: only the two account files changed, `orchestration` not
rewritten, unsynced 0. **The wait with Steam up after the game was cut from five minutes to one on James's word**
("Cut the wait to one minute", for this probe and later ones; it was asked why Steam takes so long to stop):
`status` at one minute: `FINDING: none`, all boxed, 0 outside; the watch 18 of 18 none; Steam stopped, 0 holders.
James started the real game: "menu is up, no login, current"; `bin/cloud-after.sh`: `CLOUD: UNCHANGED`. The gate's
backup `d3d12-probe-20261220-213439` then went to the Trash on James's word ("Trash it"). A status comment on #21 (the
cause, route 2's limit, CX1 to CX3b) was posted the same night on James's word ("Post it"): issuecomment-7900133897.

**CX3b's verdict (2026-12-20): with nothing capturing the window, Wine 11.0 does not hold at 60 FPS.** It ran at
180 FPS with Vsync off, steady, at 5.4 ms of GPU per frame, past the point where both CX3 samples had locked. So the
hold in CX3 is taken to come from `tools/load-probe.sh`'s window captures on the CrossOver engine (not shown by a
capture after an uncaptured run, which was dropped), and CX3's Wine 11.0 number is replaced by this one: **about 180
FPS on Wine 11.0 against 114 to 135 on Wine 10** (CX3's Wine 10 sample, which had captures and did not hold; Wine 10's
uncaptured number was not taken), the GPU time per frame the same. A frame rate measured on this engine is read by
eye or by the counter alone, never with a window capture in the same minute. **Decides:** neither the picture nor the
frame rate is a reason against option B.

### Who must be there

| Probe | James at the Studio | Why |
|---|---|---|
| M0a | no | reading five files |
| M0 | no; his word for the download | reading |
| S0b | steps 2 to 4, 7, 8 and 10 need nobody; yes for steps 1, 5, 6 and 11, and for step 9 if step 5 needed a click | step 1: his word that the game and Steam are quit on the MacBook and that Mac is shut down, that nothing else starts a Steam, and for ending S0's clones (D19); step 5: the Wine 10 clone's first Steam start (the microphone question, and whatever window an offline Steam shows); step 6: the autosave option, and a save is loaded; step 11: the real game's start at the end |
| V1 | yes | Wine Mono's question; Steam's first start on `engine-1116-dxmt`, in the box; the picture |
| V2 | yes | judged by looking |
| V3 | yes, for each first start and each load | he loads the colony and sets the view for both legs; the five minutes between need nobody |
| V4 | yes | as V1 and V2 |
| M1 | for the `wineboot -u` of step 3, and for Steam's start if S0b passed only with a click; the run itself in hours named under D11 | Wine may ask a question at the update; the rest is logs, and the script ends the run after a fixed time if nothing faults |
| M2 | yes | an administrator's password at the screen, and a crash to watch |
| CX1 | no; his word for the download (D21) and for the compile (D22) | reading, one commit of CLAUDE.md's line (step 0a), one download, one compile and file checks; no clone, prefix, Steam or game is touched, and its only Wine starts are `wine64 --version` under the box's profile on an empty folder. The Studio is busy for the compile's length, and he is told first |
| CX2 | yes, for steps 0 to 6 (step 0a among them, if D27 says yes) and for step 9; steps 7 and 8 need nobody. Over Screen Sharing if D26 says so | his word that nothing else starts a Steam; the traced start on Wine 10 (D27: Steam's start, the menu, a quit); ending both clones (D23); what the prefix update asks (Wine Mono: Cancel); Steam's first start on a new engine (the microphone question, a window); the autosave option read aloud before a load; the menu is his to see, to leave up for a minute and to quit; the real game's start at the end |
| CX3 | yes, in front of the Studio, for each Steam start, each load, each look and the numbers' views; step 3 too | the picture and a number are judged by looking at the Studio itself, not over Screen Sharing (V3's note) |

**Watching remotely counts for S0, S0b and V1 (decided 2026-12-05 for S0 and V1; S0b asks the same of him).** Asked whether S0 and V1 could run with James watching the Studio over Screen Sharing, too laggy for play but enough for questions, menus and a look, he answered "sure". Neither needs play: S0 asks answers, the autosave option, a load and a quit; V1 asks whether a picture appears. V2 and V3 still need him in front of the Studio: a laggy share would mislead a judgement of the picture or of the frame rate. **For CX2 it is D26's question** (recommended: yes, it asks answers, whether a menu is drawn, and a quit). The same day, asked the MacBook question of the plan as it then was, he could not say without starting a session there, so its saves folder was to be copied on the MacBook before S0 (rule 4 as it then was); S0b asks that the game and Steam are quit on the MacBook and that Mac is shut down while it runs (rule 1), and no copy of its saves (D18).

**S0's result (2026-12-10, James over Screen Sharing): FAILED at step 7. The moved-out manifest does not stop the upload.**
Run folder `probe-d3d12/runs/S0-20261210-002745/`, backup `d3d12-probe-20261210-002746`, build 26812332, the Wine 10 clone.

- *Before:* the conflict below was cleared at 00:24 on James's word by the guide's steps (the cloud's copy taken, no conflict, change
  191); the next exit uploaded, and the gate passed. Both clones were then made again (`bin/clone.sh`; they had never been started),
  with 0 differences and the real wrapper's new `Antialiasing = "FSR2"`.
- *Step 4, clean:* an OK sign-in within 43 s of the script's start (the start was noted at 00:28:29 and the OK line
  is of 00:29:12; the "34 s after Steam was first seen" first written here is not in the run folder), no microphone question, no sign-in window; 60 s later no line for
  the game in `cloud_log.txt`.
- *Step 5:* `Mars.exe` was started at 00:30. In the same second Steam wrote its first lines for the game (a `Starting sync (init,)`, a
  check of the local files, its cache file): by this plan's letter already a stop. **The save could not be loaded:** "some required
  downloadable content is not installed". From the game's source: a save lists every expansion available when it was made
  (`CommonLua/Dlc.lua`, `GetAvailableDlcList`), and a missing one blocks the load (`CommonLua/SavegameMetadata.lua`,
  `ValidateSaveMetadata`). *Inferred, not measured:* the expansions' files are in the clone, and Steam answers "not installed" because the
  manifest is gone. The autosave option was not read.
- *Step 6, the control held:* only `account.dat` and `account.dat.bak` changed.
- *Step 7:* James chose to quit normally and measure. At the exit (00:57:48) Steam ran its ordinary exit sync (`up,AC Exit`), skipped the
  saves as unmodified, and **uploaded both account files, result OK: the cloud went from change 192 to 193.** No conflict. No manifest
  for the game and no `downloading/3215050` appeared; Steam made `downloading/228980` (the redistributables).
- *Stopped there.* Step 8's second reading was not made. Steam was stopped by rule 8; no process holds a clone's prefix.
- *What it left:* the cloud's two account files are the clone's (6151 and 6150 bytes; 6326 before). The file is encrypted and was not
  read; by the source it holds options, the mod list, hints and finished mysteries, not colonies. So, as "Decides" says, **the Studio's
  real wrapper is started first and must report `current`, before the game is started on the MacBook;** and James looks there at his
  options and the mod. The files from before the test are in the backup.
- *The real wrapper afterwards (01:53 to 03:11):* it signed in with no login, took change 193 with no conflict and reported `current`. James:
  the mod is on, the options look good, "everything loads" (the colony too, with its expansions). He played on; the exit uploaded
  (change 194, no conflict). So the MacBook may be used again.
- *Found with it:* at that session's autosaves the game deleted nine autosaves of a 1.1.1 colony (Sol 161 to 201), here and, at the exit, in the
  cloud. It is the game's own rotation: after each autosave it keeps the newest `AutosaveCount`, over all colonies together
  (`CommonLua/Savegame.lua`, `Autosave`; default 2), and two are left. Nine had been kept before, so the option was higher then.
  *Not known:* whether the clone's account file put it back to 2, or 1.2.0, or a person. The nine are whole in this
  run's backup (SHA-256 equal to its listing), which is therefore kept; 1.2.0 does not load saves of 1.1.1.
- *The clones* are never to be started again: neither was made for the box (rule 5). They are ended at S0b step 1 or
  before, on James's word (D19). The Wine 11 clone has never been started; the Wine 10 clone has (`probe-d3d12/started-w10`).

**S0b's result (2026-12-19, James at the Studio): PASSED.** Run folders `probe-d3d12/runs/S0b-20261219-180939/` (steps 1 to 8
and 10) and `S0b-20261219-180939-step9/`; backup `d3d12-probe-20261219-180940`; build 27381670 (the game was updated since S0);
the Wine 10 clone. James's word for step 1 was "Ready, start S0b", given to a message that named the MacBook shut down with the
game and Steam quit, the Trash emptied, and nothing else to start a Steam.

- *Step 1:* no Steam on the Studio; `GATE: PASS` (last exit upload ok, sign-in current, 0 files unsynced, StateFlags 4, no
  `downloading/3215050`); the cloud at **change 227** (194 on 2026-12-10, from play since); backup of 14 saves files.
- *Steps 2 and 3:* `CLONE: DONE`, both clones with 0 differences in saves and userdata and 0 unsynced; by hand, each has
  `SharedSupport/BOXED-ONLY`, no runnable `wineskinlauncher` (it is `wineskinlauncher.off`), no `SharedSupport/wine`, and
  `StateFlags` 4.
- *Step 4:* `test-box.sh all`: 124 checks, 0 not ok, 0 processes left.
- *Step 5:* `BOX: HOLDS`; Steam held the prefix with **no window** in three minutes of window lists, no microphone or
  network question; status: every process boxed, 0 connections outside localhost, 0 answers from a server, no cloud line for
  the game. **Steam did try to connect:** its connection log got failed connectivity tests (an HTTP fetch, and an IPv6 UDP check
  in the second start), so S0b measured the box, not only offline mode.
- *Step 6:* the autosave option, read by James: On, 2 autosaves, every 5 sols. The game started with nothing typed; the
  expansions showed as his, and **the 1.2.0 colony of 2026-12-09 loaded**. The Mod Manager showed the Relaunched Fix Pack
  subscribed and Disabled (in the real wrapper it was on at S0; whether the box or the copy made it Disabled is not known).
  The game's window was once resized oddly at the options and came back (a finding about the window in the box; 1.10 item 13).
  `BOX: HOLDS` before and after the game, which exited with 0.
- *Step 7:* `CONTROL: HELD`: 2 files changed, both account files; 0 unsynced against the clone's `remotecache.vdf`.
- *Step 8:* five minutes, the watch running: nothing found. Steam's cloud log for the game got 39 lines (files persisted for a
  later sync, `Starting sync (init,)`, a local check), none of them a sync or an upload. **Steam ended by itself** at about
  18:49, 32 minutes after its start, before `stop` (a finding; not explained). `box-after.txt`: `BOX: HOLDS`; the network
  outside the box was up before and after every script (`net-outside.txt`).
- *Step 9:* the second start of Steam alone (a first attempt passed its arguments wrongly and started nothing; its folder went
  to the Trash): `BOX: HOLDS`, no window in five minutes, every process boxed, 0 connections outside localhost, 0 answers, no
  cloud line for the game; stopped, 0 processes left.
- *Step 10:* the clone's saves against the gate's: 2 changed (the account files), 0 new, 0 gone.
- *Step 11:* James started the real game from its app: no sign-in asked; at the menu `bin/cloud-after.sh` read
  **`CLOUD: UNCHANGED`** (227). At the game's exit the real wrapper's cloud log has "Upload complete, result OK" and no
  conflict, which the launcher reads as `current`.
- *So, by "Decides":* both clones are taken as safe **in the box and nowhere else** (rule 5); D18's lighter rules apply from
  now (James said yes on 2026-12-11); **V1 may run**, with its own box check for its engine. The MacBook may be used again.
- *Kept:* both clones, for V1; the backup `d3d12-probe-20261219-180940` until V1 has run, then offered for the Trash; the run
  folders (text only).

**What came before it** (the full record is this file at `180bb7e`, under the same heading). The clones were first made on
2026-12-05 from build 25579348 and never started. The real wrapper then went to build 26812332 (patch 1.2.0, which refuses
saves of 1.1.1; James, 2026-12-09: "Stay on 1.2.0"), James made a colony on 1.2.0, and both clones were made again from that
build on the gate of 2026-12-09, 15:20; the clones of 1.1.1 went to the Trash (D19). That night the real wrapper was started on
James's word that the MacBook was closed: it went from cloud change 188 to 190 and reported `current`, and at the game's exit the
cloud stood at 191 and Steam refused the upload with a conflict on the two account files. **Something else uploaded while the
game was open here; what did was never found** (the MacBook is the likely one), which is why rule 1 now asks for more than a
closed lid. The gate failed on both verdicts, as it should, while `unsynced` printed nothing (1.8). Both folders were copied
(`backup/conflict-20261210-001457`), and the conflict was cleared at 00:24 on James's word ("S0's result", *Before*).

## 5. Decisions for James

| # | Question | Recommendation |
|---|---|---|
| D1 | Which route is probed first | Route 2, after the two reading probes M0a and M0 and after S0b (S0, when this was answered): it needs no compile, and its answer decides whether route 1's crash probes are worth running |
| D2 | A probe folder with two scratch wrappers in the Surviving Mars workspace, `<sm-workspace>/probe-d3d12/`, and its line in CLAUDE.md | Yes. The workspace already holds `probe-*` folders; a wrapper there is new for this game, as Workers & Resources' is for its own |
| D3 | The Wine 11 clone: a clone of the game's wrapper with its prefix updated to Wine 11, or, as the fallback V1 names, a clone of the wrapper of Cities: Skylines II with the game's folder cloned in (C83's way) | The game's wrapper first. **The fallback needs James's word of its own and its own conditions:** rule 4's gate and backup for 949230 as well, the clone made for the box like the others (rule 5; in the box that Steam can pull neither game's cloud nor an update), both apps read in `cloud_log.txt`, and its own S0b before anything else runs in it |
| D4 | How the scratch wrappers are kept away from Steam Cloud | **Decided again 2026-12-10 (James: "Yes, rework it"):** Steam's offline mode, with the clone keeping the game's manifest so that the expansions and a colony may load; rule 5, proven by S0b. *The record:* answered on 2026-11-30 as rule 5 then was (the manifest moved out, proven by S0, offline mode next if S0 showed an upload); S0 showed an upload on 2026-12-10, and no save of the real game loaded with the manifest out. Switching Steam Cloud off for the game in the scratch Steam is still **not used**: where Steam keeps that switch, and whether it roams with the account, is not known (1.8). If S0b fails on offline mode, this is open once more |
| D5 | The one compile among the probes, the side DLL of M1 | Allow it when M1 is reached, by the archived line. It is 41 lines and a 4-line `.def`, already written, and its output goes nowhere but the probe folder |
| D6 | The CrossOver source archive (149 MB) for M0 | Fetch it first, independent of route 2. M0 starts nothing, and D9 and D12 wait on it |
| D7 | MoltenVK 1.4.2 (60 MB) for V4 | Fetch it only if V4 is reached |
| D8 | What "works" means for route 2 at V3 | James's word after seeing both legs. No threshold is proposed: nothing is measured yet |
| D9 | C83's wording | After M0 (and M0a): a new register row that keeps C83's measurements and replaces its likely cause with what 1.3 and the archive say; M1 and M2 add to it later if they run. This plan changes no ledger by itself |
| D10 | Is a shared wrapper for both games a goal of its own | Not decided here. Section 2 needs the answer only if route 2 is too slow |
| D11 | The hours in which an unattended probe may run | James names hours in which he will not play on the Studio (before the rework: on either Mac; the MacBook no longer matters once S0b has passed, D18). Outside them nothing runs unattended |
| D12 | #21's public text says "likely a winemac per-window layout mismatch" | Correct it after M0, with a comment that says what was read and from which file. Asked of James before it is posted |
| D13 | If route 2 passes: build it now, or park it until the arm64 plan's P1 | Parked. A pass changes nothing for players before P1 (section 2), today's stack works, and the result is written into #16 as an input to the arm64 plan's D5. Build it now only if leaving Wine 10 is wanted for itself |
| D14 | V1's stock 11.16 DLLs came from a tree that went to the Trash on 2026-12-03: restore it, or rebuild | **Decided 2026-12-05 (James: "No, rebuild"):** `build-1116-unify` is not in the Trash, so the stock tree was rebuilt into `<sm-workspace>/probe-d3d12/build/` the same day (`CS2_BUILD_ONLY=1`, one download of the pinned wine-11.16 tarball, one compile; no wrapper changed). So D1's "no compile" no longer describes route 2's probes, and D5's side DLL is no longer their only compile. The folder goes to the Trash when the investigation ends (exit criterion 9) |
| D15 | **Decided 2026-12-05: both to the Trash (James: "Trash both"); done the same day, `m0/RESULT.md` and `m0/sha256.txt` stay.** M0's leftovers: `probe-d3d12/m0/dl` (the CodeWeavers archive, 142 MB (the same 149 MB file, in MiB)) and `m0/x` (what was unpacked of it, 9.0 MB by `du -sh` on 2026-12-05) are kept with no reason recorded | `m0/dl` to the Trash now, on James's word: M0's result and the archive's SHA-256 are in `m0/RESULT.md` and `m0/sha256.txt`, and the archive can be fetched again from the address in M0. `m0/x` stays until M1 is decided, because M1 may read CrossOver's ntdll export from it (D5), and goes to the Trash then. **Both now is open to James too:** `m0/x`'s reason holds only if M1 goes CrossOver's ntdll way, which D5 as answered (the side DLL) does not take, and the archive it came from can be fetched again |

| D16 | **Decided 2026-12-11 (James: "Yes"), as recommended.** The network box (1.6a) as what keeps a clone off the cloud, with offline mode as what makes Steam usable inside it. James said yes to a rework around offline mode; the box was not put to him in detail | Yes, both. Offline mode alone is a setting of Steam's that would have to be trusted, and one sign-in by mistake would send what the clone kept. The box is the kernel's and was measured on 2026-12-10 for a Wine program. Its costs: every start goes through the probe's scripts, a clone can never be mended by signing it in, and graphics and speed in the box are not measured yet |
| D17 | **Given 2026-12-11 (James: "Yes"), for the next time he is at the Studio**; he says first that the MacBook is shut down and the Trash emptied. His word for S0b (the fold of 2026-12-10 is re-checked since that day) | Asked when he is at the Studio for it. S0b needs the game and Steam quit on the MacBook and that Mac shut down for its length, and him at the screen for four of its steps (1, 5, 6 and 11) |
| D18 | **Decided 2026-12-11 (James: "Yes"), as recommended; it applies only after S0b has passed.** After S0b has passed: the rules that existed only because a clone's Steam was on the network are made lighter | Yes. **What waits for this answer, and holds until S0b has passed:** James's word about the MacBook before a probe (rule 1), and no save, option or new colony in a clone (rule 6). **What the rework dropped already, with or without this answer,** because the box replaces it: the levelling of a clone before a start (rule 4), the wait for a sign-in with its 60 s stop (section 4's opening), and the copy of the MacBook's saves. That copy is not asked for S0b either: a boxed clone cannot reach the MacBook's saves, and if the box failed, the MacBook's Steam would take the cloud's state as the Studio's does, of which the gate's backup holds every file as it was. **Kept in any case:** nothing on a clone's prefix outside the box (rule 5); the other Steams on the Studio down while a clone runs (rule 1, for three reasons that are not the old one); the gate and backup each probe day (rule 4); the three readings after each run (rule 7) |
| D19 | **Done 2026-12-11 on James's word ("Yes"):** both clones ended with `bin/end-clone.sh` (rc 0, logs in `runs/ended-w10-20261211-050541` and `runs/ended-w11-20261211-050542`), so no clone exists until S0b step 2 makes them; James empties the Trash before S0b. S0's two clones and the two moved manifests in `probe-d3d12/`. The Wine 10 clone was started on the network and its Steam synced; the Wine 11 clone was never started; neither was made for the box | Both to the Trash through `bin/end-clone.sh`, at S0b step 1 or before, on his word: neither can be used again (rule 5), and the Wine 10 clone is the one copy on this Mac that would do harm if it were started. The script removes each clone's saved sign-in first and keeps its Steam logs; `runs/` keeps S0's outputs. **And James empties the Trash before S0b step 2:** the clones of 1.1.1 that went there on 2026-12-09 were not ended by this script and still hold a live sign-in, and a session can neither list nor empty the Trash. He was told on 2026-12-10 not to put old copies back |
| D20 | **Decided 2026-12-19 (James: "yes one and 2 and then we take option B and should report the failure to apple's D3D metal team").** After the reading that followed M2 | First a reading, nothing downloaded or posted: (1) whether a newer D3DMetal than 3.0 still calls macOS code from a Windows thread without Wine's gate, and (2) whether WineHQ already has a report or a stated position on D3DMetal and the `%gs` swap of `3a16aabb`. Then option B, an engine for the game built from CrossOver 26.3's Wine (11.0) source, as a probe planned and checked before it runs. And a report of the fault to Apple's D3DMetal team, drafted here and filed by James (Feedback Assistant is his account); before he files it, nothing of it is posted |
| D21 | **Open.** CX1's download: CodeWeavers' `crossover-sources-26.3.0.tar.gz` again (149 MB; it went to the Trash on 2026-12-05, D15), into `probe-d3d12/cx1/dl/`, and how long it is kept. With it goes the widening of CLAUDE.md's line for `probe-d3d12/` (CX1 step 0a) | Fetch it, checked against the SHA-256 M0 kept; only `sources/wine` is unpacked. Keep the archive and the unpacked tree until what follows CX2 is decided (a fault is read in that source), then both to the Trash: the archive can be fetched again |
| D22 | **Open.** CX1's compile: CrossOver 26.3's Wine (11.0) built as it is, with no patch of this project, x86_64 with the 32-bit Windows side, by the configure line of `build-engine-1116.sh`, into `probe-d3d12/`. An estimate: ten to twenty minutes with every core busy, and about 8 GB. The compile runs CodeWeavers' build scripts with the user's rights and the network open, as the 11.16 build did; the archive is pinned to the SHA-256 M0 kept | Yes, with no patch: the project's winemac patches are for DXMT, and CX2 asks about D3DMetal only. The compilers are on the Studio; nothing is installed. If the source does not compile with them, that is put to him before anything is installed or changed |
| D23 | **Open.** CX2's clone. The Wine 11 clone's prefix was updated by 11.16, and CrossOver's engine is 11.0: rule 12 forbids starting it there | End both clones (`bin/end-clone.sh`) and make both again from a new gate (`bin/clone.sh` makes two or none). The new Wine 11 clone goes from Wine 10 up to 11.0; the new Wine 10 clone stays untouched as the control. The other way, using the Wine 10 clone for CX2, spends the control and is not recommended. No change to the scripts either way. **What it gives up:** the Wine 11 clone that 11.16 updated, so the probe that would confirm the reading after M2, and any repeat of M1 or M2 for the report to Apple, would need the clones made again and a new 11.16 update. D27 is answered before the clones end |
| D24 | **Open.** Which engine the clone's Steam runs on in CX2. It cannot be `engine-1116-dxmt`: CrossOver's Wine and 11.16 speak different wineserver protocol numbers (1809 and 961) | The same build without D3DMetal (`engine-cx263`) first, so that D3DMetal stays out of Steam's processes as in M1 and M2; if Steam does not come up there, once on the engine with D3DMetal, with `CX_APPLEGPTK_LIBD3DSHARED_PATH` set for that Steam too, which is the nearer to today's arrangement on Wine 10. **The first choice, Steam without D3DMetal beside a game with it, exists nowhere today;** it is first because it keeps D3DMetal's thread out of Steam, as M1 and M2 did. Which one worked is a result a build plan needs |
| D25 | **Open.** Whether CX2's game is started with `CX_APPLEGPTK_LIBD3DSHARED_PATH` set, which makes CrossOver's ntdll register the game's code with Rosetta through `libd3dshared` | Set, in the first and only planned start: today's Wine 10 engine holds the same hack and opens the library with no variable (**by its strings; not seen in a log**, unless D27's start shows it), so this is the like-for-like start as far as it is known. **A Fail counts as a verdict on option B only if the log shows the hack took effect** (CX2, "Fail"). A second start without it would measure D20's note about thread-record fields; it is not needed for the verdict and is asked for only after a pass |
| D26 | **Open.** His word for CX2, and from where he watches | Asked when CX1 has passed. Screen Sharing is enough, as for S0, S0b and V1: CX2 asks answers, whether a menu is drawn, and a quit. A later probe of the picture or of speed needs him in front of the Studio |
| D27 | **Open (added by the check of 2026-12-19).** One traced start of the game on Wine 10, on the old Wine 10 clone, before D23 ends it (CX2 step 0a). No existing run can show the judge's lines for D3DMetal's window calls a yes, and no log has yet shown the code-region hack on Wine 10 | Yes. It costs one Steam start and one game start in the box with James watching, about a quarter of an hour (an estimate), on a clone that is ended straight afterwards. It gives the judge a real good log before the one attended start that matters, the first log reading of D25's line on today's engine, the time to the menu and the log's growth. It cannot calibrate J5: that engine traces no `client_surface`. Without it, the judge's yes rests on a folder typed by hand (CX1 step 8) |
| D28 | **Decided 2026-12-20 (James: "As recommended, use Adamms, run it now"): the colony `Adamms`.** **At CX3 the game refused it (a save of 1.1.1); both legs loaded `orchestration` instead (James, 2026-12-20: "i had to switch to orchestration, no lanscape rover...").** Which save CX3 loads in both legs | A late colony of James's choosing that he will not mind seeing again, whose sha256 is the same in both clones (step 0 compares it; `thehoarse` differs since CX2). It is paused at once after the load in both legs. If it holds no landscaping project, he places one (RC Dozer: Flatten) in both legs at a spot named by a landmark, and it is never saved (the quit is without saving). Which save holds one is his to say: the files are not read |
| D29 | **Decided 2026-12-20 (James: "Yes", to D29 and D31 as recommended and to running CX3).** **(CX3).** msync in the Wine 11.0 leg. As `bin/env.sh` stands (`:18-19`) the Wine 10 leg runs with `WINEESYNC=1 WINEMSYNC=1` and CrossOver's engines with neither, though their tree has msync | Yes: `bin/env.sh` also sets `WINEMSYNC=1` (not `WINEESYNC`, which this build does not read) for an engine whose `version` names `crossover-sources`, for Steam and game alike. The box's two test scripts are run after the change, which shows only that nothing else broke (none reads `:18-19`); the evidence that msync was on is `bin/boxed.sh ... /usr/bin/env` for both engines, each `game-env.txt`, and 0 msync mismatch lines in the game's log (CX3 step 0). Steam must reach `FINDING: none` with no sign-in window before the game. If Steam or the game faults with it, the whole leg is run once more without it, and the number says so |
| D30 | **Decided 2026-12-20 (James: "Yes", to D29 and D31 as recommended and to running CX3).** **(CX3).** His word for CX3 | Asked with D28, D29 and D31. In front of the Studio |
| D31 | **Decided 2026-12-20 (James: "Yes", to D29 and D31 as recommended and to running CX3).** **(CX3, added by the fitted re-check of 2026-12-20).** The frame limit for CX3's number. Both clones are at the game's defaults (limit 240, Vsync on), which ran capped at 60 here on 2026-12-11 | Yes: after the picture in each leg James sets Vsync off and the frame limit to Unlimited in the game's Options, the same in both legs (the clones' own options, set in the game as the Cities: Skylines II rule asks, never by hand), so the frame rate can differ; else both legs likely read 60 and only the processor share and graphics load compare |
| D32 | **Decided 2026-12-20 (James: "Cut the wait to one minute"), during CX3b.** The wait with a clone's Steam up after its game exits, before `status` and `stop` (rule 7): one minute, not five, for CX3b and every later probe. Asked why Steam takes so long to stop | The box, the watch and the saves reading still run as before |

**Answered 2026-12-19 (James: "Yes, start CX1"): D21, D22, D23, D24, D25 and D27 as recommended. D26 (his word for CX2) is asked after CX1 passes. CX1 started the same evening.** **D26 given 2026-12-19 (James: "Yes, run CX2 now"), James at the Studio; CX2 started the same night, step 0a first.** **CX2 passed on 2026-12-20.**

**Answered 2026-11-30 (James: "They all make sense"): D1 to D13 as recommended. D11's hours are not named yet, so no probe that starts Wine runs unattended; M0a and M0 start nothing.** D14 and D15 were decided on 2026-12-05. **D4 was decided again on 2026-12-10. D16 to D19 were put to James on 2026-12-10 (removing S0's two copies, S0b with the box the next time he is at the screen, the lighter rules after a pass) and he said on 2026-12-11: "Yes".** D20 was decided on 2026-12-19; **D21 to D27 are open** (D27 was added by the check of that day).

## 6. What a build would then be (outline only; its plan comes after the probes and is checked)

**If route 2 is chosen, and D13 says now.**
- An engine for the game: Wine 11 with Wine's own `dxgi.dll` and `d3d12.dll`, and MoltenVK at the version
  the probes chose (both copies, the engine's and the wrapper's `Contents/Frameworks`). Steam needs D3D11 in
  the same wrapper, so either Steam runs on a second engine folder that keeps DXMT, as in the probes, or the
  game's engine gets Wine's own `d3d11.dll` (wined3d) for Steam; the plan measures both.
- Whether to build from 11.16 (the tree the project has, vkd3d 2.0, shader model 6.0) or from 11.23
  (vkd3d 2.2, shader model 6.2, the ARM64 core). The winemac patches would have to be carried to 11.23 for
  Cities: Skylines II in any case (#16).
- The installer: the D3DMetal step and its licence notice go; `fetch-d3dmetal.sh` and `make-engine.sh` are
  retired; the engine pin changes; the prefix of an installed Mac is updated once, and since a prefix is not
  taken back (1.7), the way back is a copy of the wrapper made before the update.
- The launcher: its D3DMetal 3.0 refusal and its `D3DMETAL` variables go (`launch-relaunched.sh:98`,
  `:193-199`).
- The published engine: today's are fetched from Porting Kit's page. An engine this project builds has no
  publisher yet; that is a question of its own.

**If route 1 is chosen** (rewritten 2026-12-19; after M2 route 1 means option B, and only if CX2 passes. The
outline that stood here before, a winemac patch for the 11.16 engine with the side DLL, is this file at
`89acf1b`).
- The engine: Wine 11.0 from CodeWeavers' CrossOver 26.3 archive, compiled with no patch of this project
  (CX1's build made into a step), with D3DMetal 3.0 put in by `tools/make-engine.sh`. That script refuses an
  engine by the export, which this one has; only its comment at `:105-110`, which says a Wine 11 source is
  refused, is reworded.
- The launcher: it sets `CX_APPLEGPTK_LIBD3DSHARED_PATH` if CX2 passed with it; who sets it in CrossOver is
  not known, and the hack asks macOS 14 or later. Its `D3DMETAL` variables stay. msync on or off is measured.
- Steam: on the engine CX2 step 4 found to work.
- The installed Mac: a one-way prefix update, 10.0 to 11.0, with a copy of the wrapper kept first (1.7).
- Who publishes the engine: compiled on the player's Mac, which needs Homebrew's compilers, or published by
  the project; a question of its own.
- No wrapper shared with Cities: Skylines II (section 2).

**Either way:** a test for each launcher change with its mutants, a live step on the Studio and one on the
MacBook, a copy of the wrapper kept from before its prefix is updated, and the saves' gate of rule 4 before
the real wrapper is touched.

## 7. Exit criteria for the investigation

1. M0a and M0 are done: 1.3 is confirmed or corrected against the installed D3DMetal and against
   CodeWeavers' own archive.
2. S0b has passed: the check seen to go red, the box holding on the clone before Steam and through the live
   wineserver with the network up outside, the real save loaded, the positive control, no finding in either
   start, and the cloud's change number unchanged at the real wrapper's next start; or it passed in all but
   the save and James has said that V1 runs; or D4 has been decided another way.
3. Route 2 has a verdict with its evidence: draws correctly or not (V1, V2, and V4 if reached), and two legs
   side by side (V3) if it draws. A finding that V1 calls "not a verdict on route 2" is not counted as one.
4. James has said which line of "What route 1 buys if route 2 works" applies, and has answered D13.
5. If route 1's crash probes ran: M1 or M2 names the faulting frame, or says why it could not. If CX1 and CX2
   ran: CX2 has a verdict of Pass, Fail or Void with its evidence, and an Undecided is resolved or written
   down as left open.
6. One of four outcomes is written at the head of this file: a build plan for route 2 is to be drafted now;
   route 2 passed and is parked until P1; a build plan for route 1 is to be drafted; or neither, with what
   section 2 says that costs. Since D20, "a build plan for route 1" means option B with CX2 passed; option B
   failed, with option A not taken up, is "neither".
7. #21 has a comment with the outcome and the correction of D12, and #16 has a comment that gives the
   arm64 plan's D5 what route 2 showed (each asked of James first). C83's row is dealt with as D9 says.
8. The real wrapper's first start after the last probe of every probe day signed in with no login, reported
   `current`, and `bin/cloud-after.sh` said `CLOUD: UNCHANGED` or the change is put down to the MacBook on
   James's word (rule 7); and the backup of rule 4 is still in place. If a login was asked on any day, it is
   recorded.
9. Both scratch wrappers have been ended by `bin/end-clone.sh`, S0's two as well (D19), and James has emptied
   the Trash after the last of them; **no clone is kept past the investigation, since a clone is safe only in
   the box.** Every probe engine (`engine-cx263` and `engine-cx263-d3dm30` among them), the rebuilt tree
   `probe-d3d12/build/` (D14), `probe-d3d12/cx1/` but for its text (D21, D22), M0's `m0/dl` and `m0/x` (D15, done 2026-12-05), any throwaway prefix, any other
   unpacked archive and the two moved manifests have gone to the Trash, or the keeping of each is recorded with
   its reason. `probe-d3d12/` keeps the outputs, `box/` and `bin/`.
10. Every probe day's record shows that day's gate of rule 4 (the two verdicts, the saves against
    `remotecache.vdf`, no waiting update, the game's build, the change number) and, for every start on a clone,
    `BOX: HOLDS` before it and no finding after it (rule 7). No process ever held a clone's prefix outside the
    box.

## 8. Risks

1. **The saves.** A scratch Steam that uploads the account files or any number of saves, changed or not
   (1.8), or a conflict left for the real wrapper or for the MacBook. It happened once, at S0, with the two
   account files and no harm found. Held now by the box (rule 5), which S0b proves on Steam before any later
   probe, with its check seen red first, its positive control, and the cloud's own change number as a reading
   that does not come from the clone. Rule 4's backup is what is left if all of that fails.
   **A stale clone is no longer a risk of its own while it is boxed; unboxed it is the worst one,** since it
   would send old account files and what it kept. Held by rule 5: the scripts refuse outside the box, nothing
   else can start a clone, and a clone ends only in the Trash.
   **The box fails in a way the measurement did not cover** (Steam does something a Wine test program did not; a
   macOS update changes `sandbox-exec`, which Apple calls deprecated). Held by `box_check` before every start
   and through the live wineserver, by the kernel's answer for every process, by the watch, and by rule 7's
   third reading.
   **The MacBook's saves are outside every gate on the Studio.** In the box nothing a clone does can reach them;
   S0b needs the game and Steam quit there and that Mac shut down only so that its own reading of the cloud
   means something.
   **A way round the box on this Mac:** a proxy or tunnel on localhost, a program that asks macOS to open
   another app, an inbound connection (1.6a). The first two are refused or denied and tested; the third would
   show in `status`.
2. **A second Steam by mistake.** Two Steams on the account swap one session, and the replaced one skips its
   upload. A boxed Steam cannot take a session. What rule 1 still keeps down on the Studio while a clone runs,
   and why, is in that rule. **Copies of one saved sign-in.** The clones hold copies of the sign-in made on
   2026-12-03, and the sign-in of July, shared by three wrappers, was refused in all three, cause not known
   (`wrapper-opened-directly.md`, NL1 to NL1d; 1.10 item 10). A boxed clone never shows its copy to a server, so
   it cannot bring a refusal on; S0's Wine 10 clone did show it, once, on 2026-12-10, and the real wrapper
   signed in afterwards with no login. A refusal costs no save (rule 7). **A clone in the Trash that was not
   ended by `bin/end-clone.sh` still holds its copy** (the clones of 1.1.1, since 2026-12-09) until James
   empties the Trash (D19).
   **A waiting game update** carried into a clone cannot be taken up in the box; rule 4's manifest line keeps it
   out all the same, so that a clone's game is a whole build.
3. **A scratch wrapper taken for the real one, or opened as an app.** Held by its place outside
   `~/Applications`, the marker keys removed, its `wineskinlauncher` and its engine folder renamed (rules 5 and
   12), and rule 3.
4. **A prefix taken back to an older Wine.** Held by rule 12 and the second clone.
5. **A prefix update that hangs.** A `wineboot -u` that never finishes holds `wine.inf` open and blocks
   Steam's start (`cities-skylines-2/GOTCHAS.md:594`, `:1137`). It is in a clone; the clone is ended and
   made again. One in the box is not measured (1.6a).
6. **A wrong verdict on route 2 from something that is not route 2.** Steam on the wrong engine, the prefix
   update, Wine's dxgi factory, or this winemac's untried Vulkan surface. V1 names each as its own branch.
7. **A wrong verdict from old pieces.** vkd3d 2.0 stops at shader model 6.0. A failure for that reason is a
   verdict on 2.0, and only a Wine 11.23 build could differ.
8. **A speed number that misleads.** Vsync, a window in front, a Screen Sharing viewer (C89), a counter
   that does not draw over MoltenVK, or what the box costs. V3 names them.
9. **1.3 rests on a mirror, and on 26.3.0,** until M0. M0a and M0 run before S0, in either order, for that
   reason.
10. **A pass read as more than it is.** Route 2 passing under Rosetta is not an arm64 route yet (section 2).
11. **Disk.** Two clones and four engine clones cost little until they diverge; a prefix update and two
    shader caches do diverge. The rebuilt tree (D14) holds 7.3 GB. 199 GB were free on 2026-11-30, 209 GB on
    2026-12-05.
12. **Time spent on route 1 for a stack that ends with Rosetta.** Held by the order in section 2.
13. **Offline mode does not work from a copy, or the save still does not load.** Then the box has nothing
    usable inside it. S0b's "Decides" names each case; none of them costs a save.
14. **The scripts are tested on fakes, not on Steam.** The rework was checked by three lenses on 2026-12-10,
    the fold re-checked the same day and the re-check's fixes covered by tests and mutants; all of that shows
    the scripts and the box for a Wine program. What an offline Steam does in the box is a hypothesis, marked
    as such, until S0b. The fixes of the fitted re-check were themselves read by their author and
    then by the session that ran the check, which ran the 124 checks again; no fresh agent has read them.

15. **CX1 and CX2 (option B).** The compile may fail on these compilers (CX1 stops and asks). The archive may
    differ from the mirror the probes were planned from (CX1 step 2 stops on the three points that matter).
    Steam on an engine without D3DMetal beside a game with it exists nowhere today (D24's fallback). J5 rests
    on an inference and on a floor nobody measured, and no real log has yet shown the judge's lines a yes (the
    typed folder of CX1 step 8; D27). A stop of Steam typed from habit with an 11.16 engine would be a hard
    stop (rule 8). Ending the clones gives up M1's and M2's clone (D23).

## Review corrections (triple-check 2026-11-30)

Pass 1: three lenses (platform facts; correctness with a probe-builder; safety, architecture and decisions),
each an agent, read against `71fb210`. All three said build-ready-with-fixes. Two blockers were each found by
two lenses, and the coordinator verified both and the points the lenses disputed. Facts marked "the check's
reading" in section 1 come from the lenses and were verified by the coordinator; the fold re-read these in
source: `wined3d_main.c:36` and `:490-504`, `factory.c:593`, `win32u/vulkan.c:3070`, `device.c:3661`,
`load-probe.sh:41`, `:76`, `:167`, `pe_patch.py`'s two commands, the sizes of `libd3dshared.dylib` and
`wined3d.dll`, the four unix halves, the built `macdrv_main.c`, and the mirror's tag. Nothing was rejected.

| # | Finding | Where it landed |
|---|---|---|
| B1 | V3's Wine 10 leg ran on a prefix V1 had updated to 11.16: a downgrade, a void comparison, and not unattended | Words (two clones); 1.7 (a prefix is not taken back); rule 12; section 4's table of pieces; S0 steps 2 to 4 and "Decides"; V3 (two legs, two clones); rule 11 and "Who must be there" (each clone's first start); risk 4 and 11 (disk); exit criterion 9; D2 |
| B2 | V1 replaced only `dxgi.dll`, leaving DXMT's `d3d11.dll` without its `dxgi`, and started Steam on that engine | 1.4 (the `d3d11.dll` row); 1.5; section 4's table of pieces; V1 steps 1, 2, 4, 5 and two new "Decides" branches; V2, V3, V4 steps; M1 step 5 (Steam on `engine-1116-dxmt`); section 6 (Steam's D3D11); risk 6 |
| 1 | `vkd3d` is a Wine debug channel; wined3d sets the vkd3d variables from it | 1.5 ("Logging"); V1 step 5 and "Read"; the unknown about which variable carries the lines is dropped from 1.10 |
| 2 | No device because Wine's dxgi factory, wined3d's adapter or the Vulkan surface failed first | 1.5; V1 "Decides"; exit criterion 3; risk 6 |
| 3 | vkd3d facts: shader model caps, `ID3D12Device9`, no ray tracing or mesh shaders; 11_0 is the ceiling at both MoltenVK versions; the override's second field; two more variables; the Agility SDK sentence replaced | 1.5; 1.10 item 3; V1 "Decides"; V4 ("What it cannot do", "Decides"); section 2, route 2; section 6; risk 7 |
| 4 | (a) "Ours" read from the built tree; (b) the empty record is the likelier; (c) entries 11 to 24 are `WINAPI`; (d) a static probe of `libd3dshared.dylib` | 1.3 (source, table, bullets); M0a, new; section 4's order; "Who must be there"; exit criterion 1; M1's cites |
| 5 | M0 first and independent of route 2; #21's text; the mirror's tag object | M0; section 2's last paragraph; D1, D6, D9, D12; exit criteria 1 and 7; 1.3 (annotated tag `9a84b42` naming commit `40c0950`, resolved through `gh api`) |
| 6 | S0: the launcher's waits and a second sign-in; a positive control; the saves compared with the backup; S0 is itself the exposure; rule 4's `remotecache.vdf` comparison | S0 (its opening paragraph, steps 3 and 6 to 9, "Pass", "Decides"); rule 4; 1.8; exit criterion 2; risk 1 |
| 7 | Autosave | Rule 6; S0 step 5 and "Decides"; V1, V2 and M1 "Read" |
| 8 | D3's fallback needs its own S0, gate, manifests and word | D3; V1 "Decides" |
| 9 | A pass is x86_64 under Rosetta and settles nothing for arm64; "neither" is option (c) of the arm64 plan's D5; a comment on #16; build now or park | Section 2 (route 2, "Neither"); D13; exit criteria 4, 6 and 7; section 6's heading; risk 10 |
| 10 | Route 1's assumption that no arm64 D3DMetal comes | Section 2 (route 1, and "What route 1 buys"); 1.10 item 8 |
| 11 | Rule 1: every prefix under the two roots, James's word for the MacBook, named hours, a watching script | Rule 1; 1.6 (the scripts); D11; "Who must be there" (M1); risk 2 |
| 12 | V3 is not unattended; `MTL_HUD_ENABLED`; `SM_WRAPPER` for `load-probe.sh` | V3 (heading, steps, "Why", "Read"); "Who must be there"; 1.10 item 6; risk 8 |
| 13 | The wrapper's own `libMoltenVK.dylib` wins; `lipo -archs` | 1.4 (row and "Which MoltenVK"); V4 steps 2 and 4, "Needs", "Pass"; section 6 |
| 14 | The start scripts; no probe uses the real launcher; the window-list helper | 1.6; rule 3 (`bin/`) |
| 15 | M1's build line, `pe_patch.py`'s two commands, the unix halves, the D3DMetal variables, `AeDebug`; D5's line count | M1 "Needs" and steps 1, 2, 4, 5, "Pass", "Decides"; D5 |
| 16 | `lldb` is the fallback after winedbg; the password; how to pass Wine's own faults | M2; "Who must be there"; 1.10 (the old `lldb` item is answered and dropped) |
| 17 | The real wrapper's next start: no login asked, `current`, and what to do otherwise | Rule 7; exit criterion 8 |
| 18 | D4's fallback is not used until the switch is located; offline mode is the alternative | D4; 1.8 |
| 19 | The clones keep the bundle identifier | 1.9; rule 3; risk 3 |
| 20 | Why Wine's vkd3d and not vkd3d-proton | 1.5, first bullet |
| 21 | Minors: the launcher logs run to 17:00; six of the eleven patches; the Wine 10 engine's `wined3d.dll` and both engines' Mono; MoltenVK 1.2.10's two missing extensions; V3 in "Who must be there"; the `-privateapi` archive | 1.2; section 2 (route 1); 1.4; "Who must be there" |

### Second-pass re-check (2026-11-30)

Pass 1b: one agent, a fitted re-check of pass 1's fold against `9124ad1`. No blocker: B1 and B2 are
resolved in every probe, every cite it opened holds, and the claims marked "the check's reading" were
measured and hold (`device.c:3692` at wine-11.23 is shader model 6.2; `GetMacDRVFunctions()` has one call
site; developer mode is off and System Integrity Protection on; `cloudenabled` has 0 hits). Verdict
build-ready-with-fixes. The coordinator verified item 1 (`grep -a -c macdrv_functions`: 1 in each of the
five files). The fold measured the stock `d3d11.dll` and `d3d10.dll` sizes and read `load-probe.sh:44` and
`launch-relaunched.sh:394`. Nothing was rejected; one thing was added to item 5 (below).

| # | Finding | Where it landed |
|---|---|---|
| 1 | Five of D3DMetal's files hold `macdrv_functions`, not one | 1.3 ("Where D3DMetal reads the table"); M0a (steps, "Pass", both offset branches); "Who must be there" |
| 2 | `account.dat.bak` changes too; `steam_autocloud.vdf` is Steam's | Rule 6; S0 step 9, "Read" and "Decides" |
| 3 | The positive control expects both account files to differ; the change-an-option exception is dropped | S0 step 6 and a new "Decides" branch; rule 6 is again without exception |
| 4 | The Wine 11 clone's own engine folder is renamed, so no default starts Wine 10 on it; `wineserver -k` from the engine Steam ran on | Rule 12; S0 step 10; the table of pieces; V3 leg 1 (`SM_ENGINE` named); rule 8 |
| 5 | `engine-1116-vkd3d` also gets the stock `d3d11.dll` and `d3d10.dll`; a branch for a DXMT piece seen in the game's processes | V1 step 2, "Read" and "Decides"; the table of pieces; 1.5. Added by the fold: the engine's `d3d10.dll` differs in size from the stock one, its `d3d10core.dll` and `d3d10_1.dll` do not, and which of them is DXMT's was not established |
| 6 | The gate and a new backup at the start of every probe day | Rule 4; rule 7; S0 step 1 |
| 7 | The Wine 11 clone is made in S0 and first started in V1; S0's step 4 no longer speaks of halves; who is needed for S0 | The table of pieces; S0 step 4 and "Needs"; "Who must be there" |
| 8 | No Steam starts on `engine-1116-d3dm30`; who is needed for M1; rule 11 names the one engine Steam runs on | M1 "Needs"; "Who must be there" (M1, V1); rule 11; V1 "Needs" |
| 9 | `IMTLDXGIAdapter` is 4 hits; `Mars.exe` delay-loads `d3d12.dll` (inferred); which variables for which engine | 1.4; 1.5 ("The Agility SDK"); 1.6; M1 step 5 |
| 10 | "D5" was ambiguous | Section 2 ("Neither", route 2); D13 |
| 11 | V4 for speed repeats V3's leg; M0a and M0 before S0; `load-probe.sh`'s output folder; Wine started directly; the redistributables' manifest; three copies of one sign-in | V4 step 3; section 4's order, M0, D1, risk 9; rule 10; 1.6; S0 "Read"; risk 2 |

### Second-pass re-check (2026-12-05, against `1a1a486`): findings of three lenses, folded 2026-12-05

Lens A (are the inputs still there and true) and lens C (builder simulation of S0 and V1), both on Opus 5.5,
read only. The coordinator confirmed the blocker (`build-1116-unify`, `build-1116` and `dxmt-v080` are absent from
the Cities: Skylines II workspace) and the click-helper finding (`launch-relaunched.sh:574-578` runs
`tools/frame-fix.exe --watch` beside the game; this plan did not name it). The third lens (saves and Steam Cloud,
in the light of `docs/plans/long-game-updates.md` 8.3 finding 3: an ordinary start and quit uploaded seven autosaves
whose bytes had not changed) reported the same day, on Fable; its findings are the second table below. **All three
were folded on 2026-12-05 by one agent on Fable, against `7aa8e2f`; a fitted re-check of that fold is pending, and
no verdict is given here.** The list that follows is the record of lenses A and C as they wrote it, before the
fold: a phrase in it may be one the fold replaced. Where each item went is in the first table below the list.

- **[BLOCKER] V1 step 2 has no source for Wine's own `dxgi.dll` and `d3d11.dll`.** They came from
  `<cs2-workspace>/build-1116-unify/wine-1116-build/dlls/…`, in the Trash since 2026-12-03 (`a8549c7`); no other
  stock 11.16 copy is on the Mac. Two ways, James's choice: (a) he restores `build-1116-unify` from the Trash, if it
  has not been emptied (a session cannot list the Trash); (b) a rebuild into the probe folder:
  `CS2_BUILD_ONLY=1 CS2_BUILD_DIR=<sm-workspace>/probe-d3d12/build bash cities-skylines-2/scripts/build-engine-1116.sh`
  (it downloads the sha256-pinned wine-11.16 tarball, about 45 MB; runs `brew install` of six packages, all present,
  so `HOMEBREW_NO_AUTO_UPDATE=1`; compiles for 45 to 60 min by its own estimate; changes no wrapper; needs no Steam
  of the Cities: Skylines II wrapper running). V1's "No download and no compile" then changes, the build folder joins
  the root `CLAUDE.md` line for `probe-d3d12/`, and it goes to the Trash when the investigation ends.
  **James chose (b) on 2026-12-05 ("No, rebuild"): `build-1116-unify` is not in the Trash.** The rebuild was started
  the same day into `<sm-workspace>/probe-d3d12/build/`, and the root `CLAUDE.md` line names the folder.
  **Measured the same day:** the script exited 0 at about 17:14 (configure began 17:04 on this run), every stage of
  its log ran, and its last line says no wrapper was changed. The folder holds 7.3 GB. Wine's own DLLs are in
  `build/wine-1116-build/dlls/<name>/x86_64-windows/`, all four with `IMTLDXGIAdapter` 0 (the installed DXMT ones in
  the game's wrapper [corrected 2026-12-05 by the fitted re-check, B8: the wrapper of Cities: Skylines II is
  meant; in this plan "the game's wrapper" is Surviving Mars's, whose two files are D3DMetal's]: `dxgi.dll` 20,
  `d3d11.dll` 4): `dxgi.dll` 1,868,043 B, `d3d11.dll` 4,597,174, `d3d10.dll`
  1,725,690, `d3d12.dll` 746,624. So the sizes moved as the next item predicts, and so did `d3d12.dll`'s: the
  742,528 below is the installed engine's, not this tree's. V1 takes these four files, judged by origin.
- **[SHOULD-FIX] Check the stock DLLs by origin, not size.** The build path is compiled into the DLLs, so a tree at
  another path gives other sizes than 1,863,947 / 4,593,078 / 1,721,594. Use `strings | grep -c IMTLDXGIAdapter`:
  0 in Wine's own `dxgi.dll` and `d3d11.dll`, against 20 and 4 in DXMT's. `d3d12.dll` = 742,528 still holds.
- **[SHOULD-FIX] The `d3d10.dll` swap is not needed** (lens A): `build-engine-1116.sh:154` copies only `d3d11`,
  `dxgi` and `winemetal` from the DXMT donor, and the engine's `d3d10.dll` holds only Wine source paths, so it is
  Wine's own; 1.5's open question is answered by that reading. Swapping it is harmless and becomes optional.
- **[SHOULD-FIX] Launcher citations moved** (long-game-updates G1 to G3 and #27): `:88`→`:92`, `:91`→`:95`,
  `:92-93`→`:96-97`, `:94`→`:98`, `:95-96`→`:99-100`, `:98-102`→`:102-106`, `:141-150`→`:145-154`,
  `:189-195`→`:193-199`, `:394`→`:398`, `:395`→`:399`, `:520-526`→`:566-572`, `:545-550`→`:591-596`; `:4`, `:35-56`
  hold. `README.md:150` is now `:151`. The header's "hold at `9124ad1`" is re-dated at the fold.
- **[SHOULD-FIX] Evidence in the Trash.** 1.2's C83 logs (`build-1116-unify/probe-logs/`, `ntdll-variants/`,
  `engine-configure.log`) and 1.4's MoltenVK extension list (`steam-A-daily-ntdll.err`) are in the Trash; so are the
  source trees 1.3, 1.4, 1.5 and M1 step 5 cite. Stock-source cites can be re-read at `wine-mirror/wine` tag
  `wine-11.16` through `gh api`, `dxmt-v080` from `hub` or `origin`. V1 should keep the extension list it prints.
  `EXPERIMENTS.md` C83's evidence column cites the same folder (a matter for that file).
- **[SHOULD-FIX] A refused or shared sign-in.** 1.8 and S0 step 4 predate NL1 to NL1d
  (`docs/plans/wrapper-opened-directly.md`): on 2026-12-03 Steam refused the July sign-in shared by three wrappers
  ("Access Denied"), and a `-silent` Steam with a refused sign-in shows a sign-in window (Q6). The clones would be a
  third and fourth holder of the sign-in renewed on 2026-12-03. Add the outcome: a refusal or a sign-in window stops
  the probe (James signs in there only on his word), and rule 7's check of the real wrapper comes first. Whether a
  clone's sign-in can cost the real wrapper its own is for the safety lens.
- **[SHOULD-FIX] S0 step 5 and 1.6: the click helper.** On Wine 10 clicks land sideways until `frame-fix.exe --watch`
  runs beside the game (`launch-relaunched.sh:574-578`); without it James's "load a save" may not land.
- **[SHOULD-FIX] V1 step 3: `wineboot -u` needs its environment and a bounded end** (no sync variables; the clone's
  `Frameworks`, then the engine's `lib`; wait 30 s, then `wineserver -k`, as `build-engine-1116.sh`'s "one-time
  prefix update" does, since `services.exe` never leaves). "How long" is until `wineboot` returns.
- **[SHOULD-FIX] Rule 4 names no anchor for `signin_outcome`**; point at `split-wrapper.sh:64-75` (`rc_entries`,
  `unsynced`) and its way of loading the launcher's functions, so the gate runs the same way each day.
- **[MINOR]** Name the two `bin/` scripts, their outputs, the kept-aside DLLs (e.g. `*.dxmt`) and the manifest
  copies (which hold the account number and are never quoted); give rule 1's command; say when `winlist` is built
  into `probe-d3d12/bin/`; read `cloud_log.previous.txt` if Steam rotated the log; note `wine.d3dm21-BAK` in the
  clones beside rule 12; `build-engine-1116.sh:105` names `scripts/wine-ntdll-unix-call-export.patch`, which is not
  in the repo (re-derive from M0's CrossOver source if D5 takes that route); `probe-d3d12/m0/dl` (142 MB (the same 149 MB file, in MiB)) and `m0/x`
  are kept with no reason recorded: name a reason or offer them for the Trash.
- **Unchanged:** the game's wrapper and engine, game build 25579348, the 11.16 engine in the Cities: Skylines II
  wrapper (`d3d12.dll` 742,528), C89, C92, M0a and M0's results, the 11.23 and vkd3d 2.2 facts; the clone volume
  and 209 GB free; the two wrappers' `libgnutls` and `libfreetype` are byte-identical.

**Where the items of lenses A and C were folded (2026-12-05).** The fold re-read every launcher line it
cites, `split-wrapper.sh:56`, `:64-75`, `:95-96`, `:104-112`, `build-engine-1116.sh:105`, `:153-156`, `:208-222`,
`load-probe.sh:44`, `README.md:151`, and the listing of `probe-d3d12/` and of the game's wrapper's
`Contents/SharedSupport/`. Nothing was rejected. One choice was the fold's: lens A calls the `d3d10.dll` swap
optional and the coordinator's measurement says V1 takes the four files; V1 step 2 replaces all four and says
that only two are needed.

| Item | Where it landed |
|---|---|
| V1 has no source for the stock DLLs; James chose the rebuild; its measurement | "Sources that are gone" under "Words used"; 1.4 (the two new bullets); 1.5; the table of pieces (`build/`); V1 "Needs" and step 2; M1 "Needs"; D14; exit criterion 9; risk 11 |
| The stock DLLs are checked by origin, not size | 1.4 ("A stock DLL is known by its origin"); V1 step 2 (the `IMTLDXGIAdapter` count and `cmp`; the three sizes and the 742,528-byte check are gone from it) |
| The `d3d10.dll` swap is not needed | 1.5 (the open question is answered); the table of pieces; V1 step 2 |
| The launcher's citations moved | 1.1, 1.2, 1.4, 1.6, 1.8, 1.9, rule 12, S0 step 7, section 6; "Words used" and the Review log's key paths (re-dated to `7aa8e2f`); `README.md:151` in 1.1 |
| Evidence and source trees in the Trash | "Sources that are gone"; 1.2; 1.3 ("Ours"); 1.4 (the configure log, the extension list); 1.5 (its first line); V1 "Read" (keeps the extension list); M1 step 5; the Review log's key paths |
| A refused or shared sign-in | Folded as one with the third lens's items 2 and 6, below |
| The click helper | 1.6 (the scripts' new bullet); S0 step 5; V1 "Read"; 1.10 item 11 |
| `wineboot -u`: its environment and a bounded end | V1 step 3 |
| Rule 4's anchor for the two verdicts | Rule 4 (its opening, the cites of `cloud_outcome`, `signin_outcome`, `rc_entries`, `unsynced`); S0 step 3 |
| Minors: the scripts' names and outputs, the kept-aside files, the manifest copies | 1.6; rule 3; V1 step 2 |
| Minors: rule 1's command; when `winlist` is built | Rule 1; 1.6; S0 step 1 |
| Minors: `cloud_log.previous.txt`; `wine.d3dm21-BAK` | Rule 4, rule 7, S0 "Read"; 1.9 and rule 12 |
| Minors: the ntdll export patch that is not in the repository; `m0/dl` and `m0/x` | M1 step 5; D15 (decided and done 2026-12-05) and exit criterion 9 |

#### The third lens: saves and Steam Cloud safety (Fable, reported and folded 2026-12-05)

Its verdict for S0, as it found the plan: build-ready-with-fixes, with one blocker, on S0's "Decides: Pass"
alone. It verified, with no change needed: the launcher's cloud logic that S0 leans on is unchanged since
`9124ad1`; S0 does not use the launcher; rule 4's comparison through `split-wrapper.sh:64-75` is the right
anchor; rule 4's backup is enough for the Studio; and the click-helper item above bears on safety. Nothing
was rejected. Where the lens gave a cite the fold read it again: `signin_outcome` begins at `:367`, not `:365`,
and `cloud_outcome` at `:355`.

| # | Finding | Where it landed |
|---|---|---|
| 1 | **[BLOCKER, on S0's pass clause]** A pass on the day of the clone does not cover a clone that has fallen behind on a later day; GL0's finding 3 shows Steam uploading unchanged files, so a stale clone could send old bytes over newer ones, and rule 7 reads the log afterwards | 1.8 (the bullet on unchanged files); rule 4 (the levelling, its last line); rule 7 ("after the fact"); section 4's opening; S0's opening paragraph, step 3 and "Decides: Pass"; V1 step 0; exit criterion 10; risk 1 |
| 2 | S0's pass could be met by a Steam that was not signed in | 1.8 ("A saved sign-in can be refused"); S0 steps 4, 7 and 8, "Pass" and the new void branch of "Decides"; section 4's opening; V1 step 4 and "Read"; exit criterion 2; "Who must be there" (S0) |
| 3 | S0's worst case was out of date; two files per session before, nine on 2026-12-05; what makes Steam pick a file is not known | S0's opening paragraph; rule 6; 1.8; 1.10 item 9; risk 1 |
| 4 | The positive control holds in one direction only; listings need each file's time | Rule 4 (the listing); rule 6 (the listing, and a changed time with equal bytes); S0 steps 3, 6 and 9 |
| 5 | The MacBook's saves are outside every gate | 1.8 (its bullet); rule 4 (the MacBook's line); S0 "Needs", step 1 and "Decides" (the line for the game); exit criterion 10; risk 1; "Who must be there" (S0) |
| 6 | Rule 7's remedy fitted a conflict, not a refused sign-in; three wrappers sharing one sign-in ended refused | Rule 7 (the two outcomes); 1.8; 1.10 item 10; exit criterion 8; risk 2 (the sentence about copies is replaced by the record) |
| 7 | A waiting update: carried into a clone, or taken up by the real wrapper's Steam; nothing else may start a Steam; the launcher's lock is per prefix | 1.8 (two bullets); rule 1 (the new line); rule 4 (the manifest line, and which fields are read); S0 step 1, "Read" and a new "Decides" branch; risk 2 |
| 8a | A variable is judged by its effect, never by `ps` | 1.6; rule 9; V1 step 5 |
| 8b | Between a stop and the next start, wait until no process holds the prefix | Rule 8; S0 step 7; 1.8 |
| 8c | S0 step 7's cite; rule 4's two verdicts named | S0 step 7 (`:591-596`); rule 4 |
| 8d | Whether the scratch Steam updated its own client | S0 "Read"; rule 1 |

**Put to James by this fold:** D15 (M0's leftovers). D14 records his choice of 2026-12-05.

### Fitted re-check of the fold (2026-12-05)

Two agents on Fable re-checked the fold of 2026-12-05 against `7aa8e2f`: a reader (the plan against the code and
against itself) and a builder (S0 and V1 on paper). Neither found a blocker; both said S0 and V1 are
build-ready-with-fixes. The coordinator checked three points in the code: `signin_outcome` skips every later line
after a conflict; `sed -n '56,75p'` of `split-wrapper.sh` takes `held_by`, `rc_entries` and `unsynced` whole; and
`stop_steam` is `launch-relaunched.sh:379-391`. The fold of these fixes, by one agent on Fable the same day, read
again every line it cites (the launcher's `:98`, `:144-154`, `:194`, `:371`, `:379-391`, `:394`, `:417`, `:420`,
`:580`, `:585-589`, `:603`; `split-wrapper.sh:23`, `:44`, `:56-75`, `:97-99`, `:123`; `build-engine-1116.sh:96`,
`:103`, `:115`, `:123`, `:153-156`; `wrapper-opened-directly.md:302`, `:307-308`), ran the line-range `eval` under
bash (`type -t` says `function` for all four), made one test copy to see that `cp -Rc` keeps a file's time, and
listed `probe-d3d12/build/` and measured `m0/x`. Nothing was rejected. **No verdict is written here; the
coordinator writes it.**

**The reader's findings**

| # | Finding | Where it landed |
|---|---|---|
| R1 | The guard against a stale clone was keyed on the day, so play on the same day slipped through | Rule 4 (its opening, the backup's line count, the levelling); section 4's opening; S0's opening paragraph and "Decides: Pass"; V1 step 0; exit criterion 10; risk 1 |
| R2 | The levelling did not check that file times survived the copy | S0 step 3 (times equal, or the clone is not started); rule 4's levelling (rule 2's same-volume check). 1.7 already says `cp -Rc` keeps a file's time; a test copy on 2026-12-05 kept it |
| R3 | The 60 s sign-in stop ignored the launcher's waits | Section 4's opening (counted from the later of Steam's first process and James's answer; at most ten minutes for a first process, the launcher's whole wait, `:154`; a Steam that left at the open question is started once more); S0 step 4 and V1 step 4 |
| R4 | Rule 7 named two outcomes for checking the real wrapper first | Rule 7 (three: refused, a sign-in window, or no sign-in within the 60 s) |
| R5 | V1's "does not sign in" branch took a refusal for the prefix update | V1 "Decides" (a branch for a refusal or a sign-in window before it; the old branch now asks for neither in `connection_log.txt`) |
| R6 | That `d3d10core.dll` and `d3d10_1.dll` are Wine's own was inferred, not measured; "of one build" overstated the swap | 1.5; V1 step 2 (the count on both files; what the swap leaves as the engine's; the i386 pair). The same three words in 1.5's sentence on C83's two engines now read "of the same Wine build" |
| Ra | What `build/` holds, and that `build/engine-1116/` is never V1's source | "Sources that are gone" (a new paragraph); 1.4's rebuild bullet; the table of pieces (`build/`); V1 step 2 |
| Rb | The kept-aside file's name | Rule 3 (`<file name>.engine-own`) |
| Rc | NL1's wineserver left by itself | Rule 8 |
| Rd | 1.4's cell for the 11.16 engine's `d3d12.dll` | 1.4's table |
| Re | List a clone's two folders before they go to the Trash | Rule 4's levelling (the listing into the run folder; a changed `remotecache.vdf` is a finding) |
| also | A game update taken between probe days leaves a clone's game files a build behind | Rule 4 (a new line, "the game's build"); S0 steps 1 and 2; exit criterion 10 |
| also | D15 lacked `m0/x`'s size, and its reason holds only on a way D5 does not take | D15 (9.0 MB; "both now" open to James) |

**The builder's findings**

| # | Finding | Where it landed |
|---|---|---|
| B1 | The two verdicts had no windows | Rule 4's first line of the gate (the windows, and why they matter: `:371`) |
| B2 | How the script's functions are fetched without running it | Rule 4's opening (the line-range `eval`, `type -t`; `acf` by `sed -n '44p'`) |
| B3 | No text gave the strings that mark a sign-in, a refusal or a replaced session | 1.6 (a new bullet). **The choice on a logoff:** no pattern is known and none was invented; "logoff" is dropped from S0 step 7, "Pass" and the void branch of "Decides", and what stands in for it is measurable: the last of the three kinds of line after the noted count is an OK sign-in, and a `steam.exe` holds the clone's prefix at the reading |
| B4 | Rule 8's stop was two commands, not the launcher's `stop_steam` | Rule 8; 1.6 (`bin/steam.sh stop`); rule 3 |
| B5 | V1 had no end | V1 step 7, new; 1.6 (the helper's clean-up, `:585-589`) |
| B6 | V1 wanted 1.10 item 11 answered while `bin/game.sh` always started the helper | 1.6 (`--no-helper`); V1 step 5 and "Read"; S0 step 5 (S0 keeps the helper) |
| B7 | `bin/game.sh`'s variables and how it tells an engine | 1.6 (a new bullet; "three arguments" reworded). Added by the fold: `MTL_HUD_ENABLED` is passed on too, since V3 starts the game with it |
| B8 | "The game's wrapper" for the DXMT counts | 1.4's rebuild bullet; a bracketed note in the record of lenses A and C above |
| B9 | The update gate's fields | Rule 4 ("no game update is waiting") |
| B10 | V1 step 3 is typed by hand | V1 step 3 |
| B11 | The log's size | V1 step 5 |
| B12 | The backup's command, and what the listing is taken of | Rule 4 (the backup's line); S0 steps 1 and 3 |
| B13 | What holds on any stop of S0 | S0 "Decides" (a last line). D4 is the decision the stops name |


### Rework of 2026-12-10 (after S0's failure; checked the same day, below)

One agent on Fable, on James's "Yes, rework it" of that day, against `21620cd`. It read `probe-d3d12/box/`
(`RESULT.md`, `net.sb`, `nettest.c`), the five scripts in `probe-d3d12/bin/`, C95, the launcher's `:90-106`,
`:344` and `:355-377`, `load-probe.sh:36-60`, `:125` and `:153-158`, and `common/wrappers.sh:95-112`. It started
no Wine, Steam, game or clone. It measured four things natively, which 1.6a records: the connect refused in the
box and made outside it, the kernel's answer per process, `pgrep`, `lsof` and a localhost listener in the box,
and the script that runs itself again through `sandbox-exec`. From the real wrapper it read the key names of
`loginusers.vdf` and the `ChangeNumber` line of `remotecache.vdf`, ids masked. **Everything about Steam in the
box and in offline mode is a hypothesis here.** Its own additions to the brief it was given: the kernel's answer
per process, `box_check` through the live wineserver, the renamed `wineskinlauncher` and engine folder in both
clones, `bin/end-clone.sh`, and M2 never launching the game under `lldb`.

| What changed | Where |
|---|---|
| The manifest stays in a clone; the box and offline mode replace its removal | The banner and status; "Words used"; section 0 row 5; 1.6 and the new 1.6a; 1.8; 1.9; 1.10 items 5 and 12 to 14; rules 3 and 5; the table of pieces; D4; risk 1 |
| S0 is a record; S0b replaces it | Section 4's order and opening; S0 (shortened; its full text is this file at `21620cd`); S0b; "Who must be there"; exit criteria 2 and 10 |
| A clone never leaves the box, and how the scripts hold that | 1.6a (its numbered items became a table in the fold of 2026-12-10); rules 1, 5 and 12; V1 steps 3 and 4; M1 steps 3 to 5; M2; V3 (`--attach` only); exit criterion 9; risks 1 and 3 |
| Rules that existed only for a clone on the network: lighter after S0b, on James's word | Rule 1 (the MacBook), rule 4 (no levelling), rule 6 (saves in a clone), rule 7 (three readings), section 4's opening (no sign-in wait); D11, D18; risk 2 |
| `status` refuses without `RUN`; the gate's third test does not see a conflict; the change number | 1.6; 1.6a; 1.8; rule 4; rule 7 |
| Open for James | none of D16 to D19 (decided 2026-12-11); the MacBook shut down and the Trash emptied before S0b |

## Review corrections (check of 2026-12-10)

Three lenses on Fable read the rework at `180bb7e`: a builder, which typed 1.6a's scripts in and ran them, a
safety lens and a consistency lens. All three said build-ready-with-fixes for S0b. One agent on Fable then built
the scripts for real, tested them on fakes on both engines (1.6a), and folded the findings below. The fold was
re-checked the same day ("Fitted re-check of the fold (2026-12-10)", below). Where a finding was met another way than it asked, the row says so.

| Finding | Where it landed, or why not |
|---|---|
| B1 `watch` ended at once beside `start` | `bin/steam.sh watch` waits up to ten minutes for Steam (exit 3 if none), tests twice before believing Steam left, and says how it ended; since the fitted re-check it waits for `start`'s notes too and ends only when nothing holds the prefix. 1.6a's table; S0b step 5; mutants |
| B2 `cloud-after.sh` said UNCHANGED on two empty numbers | It refuses an empty change number, line count or checksum, and `gate.sh` fails without a change number. 1.6a; rule 4; two mutants |
| B3 `THROWAWAY` outside `/tmp` skipped `BOXED-ONLY` | **Met another way:** `THROWAWAY` is gone. No script takes a prefix other than a clone's; the tests run copies of the scripts in a test tree under `/tmp`, on fake clones made by `clone.sh`. 1.6a, "A test tree" |
| B4 `clone.sh` could leave a full, live `new-w11.app` | It refuses when a `scratch-*.app` or `new-*.app` exists, marks and renames each copy right after `cp -Rc`, and at any later failure ends the new copies through `end-clone.sh`, which also takes `new-w10` and `new-w11`. 1.6a; rule 5; a mutant |
| B5 the hand-typed unboxed `wineserver` of step 4 | Gone from the plan. The red cases are `bin/test-box.sh`'s, on its own prefixes. S0b step 4 |
| B6 a rotated log that had regrown past the noted count | The first line's checksum is noted at the start and at the gate, and read with the count. 1.6a; rule 4; a mutant |
| B7 full paths; `clone.sh` by any path and executable; `wait`; `[::ffff:127.0.0.1]`; who makes the throwaway prefix; bounds; the shared port; a VPN; who writes `gate.txt` | A clone and an engine are named from the probe folder or by a full path (1.6, 1.6a, V1 steps 3 and 4). The rest is in the scripts and in 1.6a's table and bullets. **One differs:** the bound is the scripts' own (`bounded`, a plain kill of the one process), not `/usr/bin/timeout`, since a program of macOS's on the way strips the `DYLD_*` variables (1.6). Two checks at once: the second says VOID. A VPN: 1.6a's last bullet, S0b's "Decides" |
| A1 step 12 could not tell CHANGED from too early | `cloud-after.sh` reads a download or another change number as CHANGED, the gate's own number as UNCHANGED, neither as NOT YET (exit 3), through a rotation. 1.6a; rule 7; S0b step 11 ("once the game's menu is up"); a mutant |
| A3 the native macOS Steam | Rule 1; S0b step 1; `steam.sh start` refuses beside `steam_osx` and beside any `steam.exe` not the clone's. Two mutants |
| A4 "MacBook closed" failed once | Rule 1, S0b step 1, D17, "Who must be there", risk 1: the game and Steam quit there and that Mac shut down. CHANGED with every other reading clean is "not attributable", still a stop: rule 7, S0b's "Decides" |
| A5 an exported `SM_WRAPPER` | `gate.sh`, `clone.sh` and `cloud-after.sh` unset it and refuse a wrapper that holds `BOXED-ONLY` or is outside `~/Applications` (rule 5 (c2); a mutant). **The launcher is not changed** (a shipped file, for a probe). **`load-probe.sh` is not changed either:** without `--attach` the launcher it starts stops at its engine check in a clone, before any Wine. V3's need is written in rule 5 (c2) |
| A6 clones in the Trash keep a live sign-in | `end-clone.sh` removes the four places a saved sign-in can be in, found by name, and renames `wineskinlauncher` too (1.6a; rule 5; a mutant). The clones already in the Trash: D19 asks James to empty it before S0b step 2; exit criterion 9; risk 2 |
| A7 proxies; localhost listeners | `enter.sh` refuses at a `*_proxy` variable or a proxy switched on in macOS (a mutant); `start` writes `listeners.txt`. 1.6a, "Not covered: localhost"; S0b's "Read" |
| A8 inbound is open | Stated as not covered: 1.6a; risk 1. Not measured again here |
| A9 the kernel's answer is "any sandbox" | Stated, and narrowed: `sandboxed` also asks whether `lsopen` is denied, which tells this profile from none and from an allow-all one; the network half is nettest's. 1.6a, "What the kernel's answer says"; a mutant |
| A10 the prefix's Documents, Desktop and Downloads are links to the real home | `clone.sh` replaces every link under the prefix's user folder by a plain folder, the targets untouched (seven links at the top of the user folder; the fitted re-check found an eighth, deeper, and `clone.sh` now takes every one). The `Z:` drive remains, and is stated. Rule 6; 1.6a; a mutant |
| A12 what James is told at the screen | S0b, "What James is told before step 5". The button's name is Steam's usual wording and was not seen here |
| C1 "step 0", "step 11" | S0b is renumbered after two steps were dropped (the old 5, and the hand check of the old 7): the cloud's reading is step 11, the red check step 4. Every cite was read again |
| C3 `sandbox_check` says 1 for a pid that is gone | Measured and written down (1.6a); `sandboxed` skips a pid that has left and tests for 1 |
| C4 any BLOCKED counted; one network reading | `box_check` wants four lines with 10013. `enter.sh` reads the network outside the box before and after each script (`net-outside.txt`); S0b's pass and rule 7 ask for it |
| C6 a prefix still held after a check | **Met by measurement:** after a check `wineserver -w` returned within 45 s on both engines, and `start` runs its own check and then asks only that every process is boxed. After a prefix update: rule 8's last lines and V1 step 3, through `bin/boxed.sh --timeout` |
| C7 the worst case was understated | S0b, "What S0b risks" |
| C8 a log pattern alone called "the box did not hold"; the logs lost with the clone | `stop` keeps both logs' lines since the start, `end-clone.sh` keeps the whole logs; a finding from logs alone is read first, and step 11 decides. 1.6; rule 7; S0b's "Decides" |
| C9 V1 without a save | S0b's "Decides"; V1's "Needs"; exit criterion 2 |
| C10 D18 mixed what was dropped with what waits | D18 rewritten in three parts. The MacBook's saves copy is not asked for S0b; D18 says why |
| C11 "until D4 is decided" | "S0's result", last item: never started again, ended at S0b step 1 (D19) |
| C12 "that brings Steam's sync in" | 1.8: measured and inferred set apart. C95's title carries the same inference ("once the game is started with `steam_appid.txt`"); C95's title was reworded in the same commit (`58efe00`) |
| C13 IPv6 | 1.6a: natively, TCP, and the unboxed control had no route |
| C16, C17 | "Who must be there"; S0b's "Decides", a login asked at step 11 |
| Gaps: the box or offline mode; a Wine process seen as boxed before step 6; steps that repeat the scripts; "34 s" | S0b's "Read" says whether Steam tried to connect; `test-box.sh` shows the kernel's yes for Wine's own processes on both engines; the old steps 5 and 7's hand check are gone; "S0's result" and 1.8 give the two times that are in the run folder |
| Launch Services (the safety lens, measured by the coordinator) | `(deny lsopen)` in `net.sb`; `winebrowser.exe` switched off in `env.sh` as a second lock; shown by `test-box.sh` natively and on both engines, with the control. 1.6a; a mutant |

**Rejected:** nothing outright. Three findings were met another way (B3, B7's bound, C6), and two requests of A5
were declined (the launcher, `load-probe.sh`), each with its reason above.

**Also changed by the fold, beyond the findings:** `enter.sh` and `lib.sh` are new files; a script runs itself
in the box as a child, not in its own place, so that the outside reading can be made after it; "What came before
it" is shortened to a summary that points at `180bb7e`.

### Fitted re-check of the fold (2026-12-10)

One fresh agent on Fable read the fold at `58efe00` against the scripts, ran the suite (95 of 95, the checksums
as written) and ran the scripts on fakes of its own. Verdict: build-ready-with-fixes for S0b and for V1, no
blocker. Its twelve findings were fixed the same day by one agent on Fable, none rejected; each fix in a script
has a test and at least one mutant seen red (1.6a). The fixes themselves were read by their author and by the
session that ran the check, which ran the 124 checks again; no fresh agent has read them.

| Finding | Where it landed |
|---|---|
| 1 `clone.sh`, `end-clone.sh`, `cloud-after.sh` not executable | made executable; `test-box.sh` checks the real `bin/`, not its copy |
| 2 `watch` before `start`'s notes left with exit 2 | it waits for the notes within its ten minutes (exit 3 if none). 1.6a's table; S0b step 5; test and mutant |
| 3 `watch` ended when `steam.exe` was gone 2 s | it ends only when nothing holds the prefix, read twice 5 s apart; after a finding, `stop` and then `wineserver -k`; with only leftovers it ends after ten readings with exit 3 and says so. 1.6a; S0b "Decides"; three tests, two mutants |
| 4 a relative `RUN` broke `game.sh` | `lib.sh` makes `RUN` a full path for every script; S0b step 5 says a full path. Test and mutant on both engines |
| 5 `end-clone.sh` followed a link | it refuses a link, a real place outside the probe folder, and a bundle with `L1Role`. Measured first: the real wrapper carries the marker, S0's two clones do not, `clone.sh` removes it. Three tests, three mutants |
| 6 one link to the home stayed | every link under `drive_c/users` with a full path leaving the prefix: eight in the real wrapper (seven at the top, one in `AppData`); the two relative links to the user folder stay; a link into the real wrapper fails the clone. Rule 6; 1.6a; four tests, four mutants |
| 7 step 7's control asked the wrong thing | a file differs from the gate's listing; `unsynced` counted beside it. S0b step 7 |
| 8 no script for the listings | `bin/saves.sh`, run in the box. S0b steps 7 and 10; 1.6a's table; four tests, two mutants |
| 9 `NOT YET` when James quits | no reading; a stop, put to James. S0b "Decides" |
| 10 five mutants survived; the macOS proxy refusal untested | tests for the gate's two verdicts and its `unsynced`, and for `clone.sh`'s three; a stand-in for `scutil` in a test tree only. Seven mutants, all red |
| 11 `game.sh` ended with 0 | it ends with the code of the check after the game. Test and mutant on both engines |
| 12 row C12 | says that C95's title was reworded in `58efe00` |

### Review corrections (check of 2026-12-19, CX1 and CX2)

Four lenses on Fable read CX1, CX2, the status line, D20 to D26 and the CX rows of "Who must be there" at
`89acf1b`: correctness and platform facts, a builder, safety (cloud, saves, box), and test plan with
architecture. All four said build-ready-with-fixes; the last called two findings blockers. One agent folded them
the same day and read these points again in the files first: `box-check.txt` and `box-after.txt` of M1's second
start, `bin/env.sh:73-79`, `bin/game.sh`, `bin/steam.sh`'s `start` and `stop`, the form of M1's `Loaded module`
lines and its counts for J6, `watch.txt`'s line in S0b's folder, `nm -n` and `strings` of the Wine 10 engine's
`winemac.so`, and `tools/make-engine.sh:84-120`. **Not read again by the fold:** anything in the mirror or the
archive (nothing was fetched); those cites are the lenses' and are marked so where they were added. The fold
itself was new text with no reader but its author until the same day's fitted re-check, which is the last
block of this section.

**Accepted (the lens, the finding, where it went).**

| # | Lens | Finding | Where it landed |
|---|---|---|---|
| X1 | all four (a blocker for one) | J1 asked `box-check.txt` for words it never holds | J1 counts nettest's lines per dated block and reads the words in `box-after.txt` and `game.out`; CX1 step 8's mutant |
| X2 | correctness, builder, safety, tests | `game.out` is judged but no step writes it; its line is `game exited rc=0;` | CX2 step 5's redirection; J1, J6 |
| X3 | builder | the judge was called with one argument | CX2 step 8 |
| X4 | builder, tests, correctness | the judge's outputs and CX2's verdicts were not exhaustive and had no order | "What the judge says" (four words, in order) and the verdict table; Pass, Fail, Void, Undecided; CX1 step 8. Folded with a different correction than either lens gave (R5) |
| X5 | tests (a blocker) | no test shows J4 or J5 a yes before the one attended run | CX1 step 8: a typed folder that must give `LOG-PASS`, and eleven mutants (twelve since the fitted re-check, S1); and D27 with CX2 step 0a for a real good log |
| X6 | correctness, builder | `nm -n` has no next symbol after `_macdrv_functions` on the Wine 10 engine | CX1 step 5: the size is proven by the source's own assertion; the distance is a record |
| X7 | correctness | "today's Wine 10 engine does the same" was strings, not a log | CX1 "Measured on the Wine 10 engine"; CX2 item 3; D25; D27 |
| X8 | correctness | a line reference named the wrong file | CX1, the hack's bullet; step 2 reads it |
| X9 | correctness (against tests, R1) | J4 asked for an order nobody had read | J4: one line of each, the order printed |
| X10 | correctness, builder | J2's path does not match the log's doubled backslashes; the export test was a string search | J2's pattern; CX1 step 5 adds `objdump -p` |
| X11 | builder | J6's "winedbg report" had no text to count | J6: 0 `Starting debugger` |
| X12 | builder | "two test runs"; the `AeDebug` call named no engine; the archive's size in two units | CX2 "Decides" (Undecided); step 3; 149 MB throughout CX1 and CX2 |
| X13 | builder | a `configure` in the archive, the top folder, the logs' names, the empty folder and the download command were assumed or unnamed | CX1 "Where it goes", "Not known", steps 1 and 2 |
| X14 | builder, safety | a second `steam.sh start` writes over the first one's notes | CX2 step 4 (`steam-first/`) |
| X15 | builder | the log-size watcher is not a script; the library path puts Wine 10's libraries first | CX2 step 5; CX1 "Not known" |
| X16 | correctness, builder, tests | which Wine Mono this Wine asks for was not read; the answer in the box must be Cancel | CX1 step 2; CX2 "Needs" and step 2 |
| X17 | correctness | the session's `grep` is a wrapper that miscounts; step 2's list lacked two files; the configure line's fit is not known | CX1 "Steps" opening; step 2; "Not known" |
| X18 | safety, tests | rules 8 and 11 and the pieces table said Steam runs only on `engine-1116-dxmt` | rules 8, 11 and 12; the table and the line under it; section 4's "Order" |
| X19 | safety | CLAUDE.md's line was a sentence, not a step, and named no engine | CX1 step 0a; D21; exit criterion 9; "Who must be there" |
| X20 | safety | CX1 had no clean-up of its own | CX1 "Clean-up if CX1 ends without a pass" |
| X21 | safety, tests | `wine64 --version` ran outside the box with no rule for a prefix that is not empty; "unattended" against D11 | CX1 "Needs", steps 5 and 6 |
| X22 | safety | the fallback collided with the microphone rule; no autosave reading before a load; step 9 named one reading of three; the variable's value is a home path | CX2 steps 4, 6, 9 and 0; step 5 and the clean-up |
| X23 | safety | the CX build's first box reading came after the update and the `AeDebug` call; a `BOX: VOID` with the variable set; an exported variable; a build script copied from one that installs; an old backup and the Trash unnamed | CX2 step 2; "Void"; item 3; CX1 step 3; CX2 clean-up |
| X24 | tests | Steam leaving by itself was filed as a Fail | J7; "Void" |
| X25 | tests | no end for a game that neither faults nor shows a menu | CX2 step 6; "Void" |
| X26 | tests | J5 could fail on a good run quit early; its number is unmeasured | CX2 step 6 (a full minute); J5's text |
| X27 | tests | the engine was proven by its folder's name only | CX1 steps 5 and 7 (sums files); J2; "false pass" |
| X28 | tests | a Fail without D25's effect is not the start D25 decides | "Fail"; "Void"; D25 |
| X29 | tests | the fallback Steam is less like today's than said | CX2 item 1 and step 4; D24 |
| X30 | tests | minors: `+loaddll`'s line read as a condition; two compile times; the status line; remote watching; `frame-fix.log` | J2; CX1 "Estimates"; line 6; the paragraph under "Who must be there"; the judge's printed lines |
| X31 | tests | stale text outside CX: route 1's "What it is", option B's porting note, D20's reading, section 6's route-1 outline, sections 7 and 8; what D23 gives up | section 2; "The reading after M2"; D20's reading; section 6; criteria 5, 6 and 9; risk 15; CX2 item 2 and D23 |

**Rejected, or not taken as given.**

| # | Lens | Finding | Why |
|---|---|---|---|
| R1 | tests | J4's order can stand, since a comment in CodeWeavers' source names it | the comment is the mirror's and was read by one lens only; another lens found the order unread. A rule that can void a good run on an order nobody measured is not kept. The order is printed (X9) |
| R2 | safety (optional) | run configure and the compile under the box's profile | the compile touches no clone, and the archive is pinned; a profile around a compile was never measured and would add a way to fail that says nothing about the question. D22 now says what the compile does |
| R3 | safety | a `--timeout` on step 2's `wineboot` | no change: James is there, and the lens called it acceptable |
| R4 | tests | J1 reads "the first line of `game.out`" | M1's `game.out` holds a shell's own line between the two; J1 asks for a line that is `BOX: HOLDS` alone before the `game exited` line |
| R5 | builder | `FAIL` when J6 holds and J4 has 0 lines | the judge cannot tell a game that left at a dialog from one that drew by other means; it says `UNDECIDED`, and the table decides with James's sentence (X4) |
| R6 | correctness (its second choice) | drop the table's size check | kept as a record beside the source's assertion (X6) |
| R7 | tests | reword lines 3 and 5 of this file's head too | only line 6 was in the check's scope; it now says that M1 and M2 ran and D20 is decided |

#### Fitted re-check of the fold (2026-12-19)

One fresh agent on Fable read the fold at `9a71ca9` against the run folders in `probe-d3d12/runs/` and the plan
itself, and called CX1 and CX2 build-ready-with-fixes with no blocker. Its nine findings were folded the same
day by one agent on Fable, none rejected; that agent read S1 and S2 again in the files first: `watch.txt` of
M1's first start, S0b and M2 (35 to 51 s between lines, a time of day and no date), `game-env.txt` of M1's
second start (20:02:04 to 20:02:17), `nm -u` of `engine-1116-d3dm30`'s `ntdll.so` (1), where `wine.w10` is, and
`strings` of the Wine 10 engine's `winemac.so`. Nothing was started. The judge is not written yet, so each
fix is a rule or a test of CX1 step 8, to be seen red there.

| # | Weight | Finding | Where it landed |
|---|---|---|---|
| S1 | should-fix | J7 asked for a reading of `watch.txt` inside the run; a fault within 36 s of the start would be `VOID`, not `FAIL` | J7: no `no` between, a `yes` before and a `yes` after; times of day, a run across midnight `VOID`; CX1 step 8's twelfth mutant and the fixture's `watch.txt` |
| S2 | should-fix | J2's hashing and `nm -u` count would void M1's second start (its engine counts 1) and could not find `wine.w10` | J2: both only where `cx1/sums-<the name>.txt` exists, else "sums and nm not read"; CX1 step 8's three folders |
| M1 | minor | which engine the fixture names was not said | CX1 step 8: `engine engine-cx263-d3dm30`, and why step 8 follows step 7 |
| M2 | minor | J4's pattern could be typed as `trace:macdrv_d3dmtl:<text>`; CX1's measured list named three of the four texts | J4; CX1 "Measured on the Wine 10 engine" |
| M3 | minor | CX1 step 6 named `box/net.sb` and `make-engine.sh` by relative paths | CX1 step 6: full paths |
| M4 | minor | the verdict table and the Void list could be read in either order; one cell left out a game ended by us | the line under the table; the cell |
| M5 | minor | the pieces table's row for `scratch-w10.app` did not name CX2 | the row |
| M6 | minor | CX1 step 8 said the three folders leave J7 out; two of them hold a `watch.txt` | CX1 step 8 |
| M7 | minor | 142 MB at D15 and in the second-pass re-check, 149 MB elsewhere | both places say it is the same file, in MiB |

**On the commit `9a71ca9`:** the fold it holds was written by an agent on Fable and committed by the coordinator,
which ran on Opus 5.5; that is why that commit's trailer names Opus. The Review log's row for the fold says Fable,
and is right.

### Review corrections (check of 2026-12-20, CX3)

Two lenses on Fable read CX3, its row in "Who must be there" and D28 to D30 at `3dd9bfb`: a builder with
correctness, and saves and cloud safety with the test plan. Both said build-ready-with-fixes; the builder called
one finding a blocker, which the coordinator read again in `bin/env.sh:7-9` and confirmed. Folded the same day
into CX3, D28 and D29:

| # | Lens | Finding | Where folded |
|---|---|---|---|
| Y1 | builder, **blocker** | a bare `wine.w10` resolves to the probe folder, where there is none: every command of the Wine 10 leg refused | CX3 fact 2, `<w10e>` in steps 0 and 1 |
| Y2 | builder | the Wine 10 run folder did not exist at its first saves reading | step 0's `mkdir` |
| Y3 | builder | `saves.sh` compares with the gate only, so it cannot say a leg wrote a save; its verdict is normal at `NOT HELD` | fact 5; Read's before/after comparison |
| Y4 | builder | D29's evidence: the box's tests never read `env.sh:18-19`, and nothing showed msync on; Steam's configuration changes | fact 3, step 0, step 2, D29 |
| Y5 | builder | `load-probe.sh --attach` never run on a clone; it runs outside the box and may trip the watch; a 0 processor share passes silently | fact 6, the number's last place and its 0 check |
| Y6 | builder | where each command runs; `SM_WRAPPER` a full path; the clone's first Steam start may bring macOS's question | "Where each command runs"; step 1 |
| Y7 | safety and tests | "the same save" not checked by bytes | step 0's sha256 comparison; Void; D28 |
| Y8 | safety and tests | the game's state not fixed between legs; no matched captures | step 1's pause and captures 1 to 3, the landmark; Pass on pairs side by side |
| Y9 | safety and tests | a frame limit can empty the number | the `saved before this run:` lines; a capped rate |
| Y10 | safety and tests | the order effect not named | the Wine 10 leg is the cold one, said in the record |
| Y11 | safety and tests | an `Unhandled` or a crash was none of Pass, Fail or Void | Fail |
| Y12 | safety and tests | the backup offered too early; the copy `LocalStorage.lua.before`; no capture over a Steam window | Clean-up; step 1 |

**Fitted re-check of the fold (2026-12-20, one Fable agent, at `13ac4e1`):** build-ready-with-fixes, no blocker;
every Y landed in the normative text, every command and cite verified. Its findings, folded the same day by the
coordinator, who read S2's six keys in both clones (the same: fact 7) and `msync.c:598-603` first:

| # | Finding | Where folded |
|---|---|---|
| Z1 | `/usr/bin/env` would print the whole environment | step 0: counts only |
| Z2 | the clones' display options compared too late, and only for the number | fact 7 (read: the same); step 0 compares them again; D31 for the frame limit |
| Z3 | a `watch` finding ends the game too, not only Steam | fact 6; the number's paragraph |
| Z4 | the cost understated | "Its cost" |
| Z5 | the sha256 comparison's files not named | step 0 |
| Z6 | Clean-up against the fallback; the fallback's tests | step 2; Clean-up |
| Z7 | an msync mismatch exits, not only logs | fact 3 |
| Z8 | the clone table did not name CX3 | section 4's table |

## Review log
Key paths: `surviving-mars-relaunched/launch-relaunched.sh`, `surviving-mars-relaunched/tools/split-wrapper.sh`,
`surviving-mars-relaunched/tools/load-probe.sh`, `surviving-mars-relaunched/tools/make-engine.sh`,
`surviving-mars-relaunched/tools/fetch-d3dmetal.sh`, `surviving-mars-relaunched/tools/archive/wine11/`,
`surviving-mars-relaunched/README.md`, `surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md`,
`cities-skylines-2/scripts/wineandaqua-dxmt.patch` and the five `winemac-*.patch` beside it,
`cities-skylines-2/scripts/build-engine-1116.sh`, `cities-skylines-2/scripts/winlist.swift`,
`cities-skylines-2/EXPERIMENTS.md` (C82, C83, C89), `cities-skylines-2/docs/plans/arm64-migration.md`,
`common/wrappers.sh`, `docs/plans/workers-and-resources.md`, `docs/plans/surviving-the-aftermath.md`,
`docs/plans/wrapper-opened-directly.md`. Outside the repo: `<cs2-workspace>/build-1116/wine-11.16-dxmt/`
(the source the installed engine was built from), `<cs2-workspace>/build-1116-unify/` (the stock Wine 11.16
source, its build tree and `probe-logs/`), `<cs2-workspace>/dxmt-v080/`, `<sm-state>/runs/`, and the three
wrappers' engines. Since 2026-12-03 the three `<cs2-workspace>` trees are in the Trash; the stock source and
its build tree are in `<sm-workspace>/probe-d3d12/build/` since 2026-12-05. Added by pass 2:
`docs/plans/long-game-updates.md` (8.3). Repo line numbers were read at `00b289d`, held at `9124ad1`, and were
read again at `7aa8e2f`. Added by the rework of 2026-12-10: `<sm-workspace>/probe-d3d12/box/` and `bin/` (outside
the repo), and `cities-skylines-2/EXPERIMENTS.md` C95; the lines it cites were read at `21620cd`. The fold of
2026-12-10 read `launch-relaunched.sh:192` and `tools/load-probe.sh:125` at `180bb7e`. Added by CX1 and CX2:
`<sm-workspace>/probe-d3d12/cx1/` (not made yet) and the third party's mirror `rolling7ho/winecx` at
`winecx-26.3.0`; the check of 2026-12-19 read the repository's lines at `89acf1b`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-30 | 1 | platform facts; correctness with probe-builder; safety, architecture and decisions | three agents; the coordinator verified both blockers and the disputed points | Fable | `71fb210` | build-ready-with-fixes; folded the same day |
| 2026-11-30 | 1b, a fitted re-check of the fold | the fold's edits against the code and this Mac | one agent; the coordinator verified item 1 | Fable | `9124ad1` | build-ready-with-fixes; folded the same day |
| 2026-12-05 | 2, a fitted re-check before S0 (started) | inputs still there; builder simulation of S0 and V1; saves and Steam Cloud safety | the first two on Opus 5.5, because the account's Fable limit was reached the same day (it was to reset 2026-12-09); the safety lens and the fold were left for Fable (James, 2026-12-05: "Opus now, split"), and both ran on Fable the same day | Opus 5.5, then Fable | `1a1a486` | lenses A and C: S0 build-ready-with-fixes, V1 needs-rework; the safety lens, on Fable the same day: S0 build-ready-with-fixes, one blocker on its pass clause; all recorded in "Second-pass re-check" |
| 2026-12-05 | 2, fold | the three lenses' findings into sections 1, 3, 4, 5, 7 and 8 | one Fable agent; every cite it wrote read again, and a two-sided audit of the fold | Fable | `7aa8e2f` | folded; its fitted re-check is the next row |
| 2026-12-05 | 2, fitted re-check of the fold | the fold's edits against the code and the plan itself; S0 and V1 built on paper | reader + builder (Fable); the coordinator checked three points in the code | Fable | `7aa8e2f` | S0 and V1 build-ready-with-fixes, fixes folded |
| 2026-12-10 | rework after S0's failure (C95); **not a check** | none | one agent rewrote rules 1, 4 to 8, 11 and 12, 1.6, 1.6a, 1.8 to 1.10, S0b, V1 to V4, M1, M2, D3, D4, D11, D16 to D19, sections 7 and 8; four native measurements for the scripts, no Wine started; a two-sided audit of its own edits | Fable | `21620cd` | **unchecked: no verdict.** A check of the rework comes before S0b |
| 2026-12-10 | check of the rework, and its fold | builder (typed the scripts in and ran them); safety; consistency | three agents; then one agent built the scripts for real, ran `bin/test-box.sh` and `bin/test-mutants.sh` on fakes on both engines, and folded; a two-sided audit of the fold | Fable | `180bb7e` | build-ready-with-fixes for S0b; folded the same day; its fitted re-check is the next row |
| 2026-12-10 | fitted re-check of the fold, and its fixes | the fold's edits against the scripts, the tests and the plan itself | one fresh agent; then one agent fixed its twelve findings, added tests, and ran `bin/test-box.sh` (124 checks) and `bin/test-mutants.sh` (43 red of 43) on the final files | Fable | `58efe00` | build-ready-with-fixes for S0b and V1; fixes folded and covered by the tests |
| 2026-12-19 | check it, CX1 and CX2, pass 1 | correctness and platform facts; builder simulation; safety (cloud, saves, box); test plan and architecture | four agents, workflow; fold by an agent; spot-checks by the coordinator | Fable | `89acf1b` | build-ready-with-fixes for CX1 and CX2; folded the same day (X1 to X31, R1 to R7); D27 added; its fitted re-check is the next row |
| 2026-12-19 | fitted re-check of the CX fold | the fold's edits against the run folders in `probe-d3d12/runs/` and the plan itself | one agent; then one agent folded its nine findings (S1, S2, M1 to M7) after reading S1 and S2 again in the files; a two-sided audit of the fold | Fable | `9a71ca9` | build-ready-with-fixes for CX1 and CX2; folded the same day |
| 2026-12-20 | check it, CX3, pass 1, and its fold | builder with correctness; saves and cloud safety with the test plan | two agents; the blocker read again by the coordinator; fold by the coordinator (Opus 5.5) | Fable | `3dd9bfb` | build-ready-with-fixes, folded (Y1 to Y12) |
| 2026-12-20 | fitted re-check of the CX3 fold, and its fold | the fold's edits against the scripts, the source and the plan itself | one agent; S2's options and `msync.c` read by the coordinator; fold by the coordinator (Opus 5.5) | Fable | `13ac4e1` | build-ready-with-fixes, folded (Z1 to Z8); D31 added |
