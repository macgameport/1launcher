# Surviving Mars on Wine 11: two routes for DirectX 12, and the probes that choose

**Status: investigation, drafted 2026-11-30, not checked.** Written by an agent on James's question of
2026-11-30, from the repo, the two workspaces and the three wrappers of the Studio, read only: nothing was
opened, no Wine, Steam or game was started, nothing was built, and nothing was fetched but pages and source
files read through `gh api`. It is not a plan to build from. It gathers what is known, names the probes that
must run first, and outlines what a build would be; that build gets its own checked plan. No probe has run.
Each probe runs on James's word. refs #21. Commits go to `main` (CLAUDE.md, "Branches: only when required").

Words used below. **The Wine 10 engine** is the Sikarugir Wine 10 with D3DMetal 3.0 in the game's wrapper.
**The 11.16 engine** is the self-built Wine 11.16 with DXMT in the wrapper of Cities: Skylines II. **The
table** is `macdrv_functions`, the list of function pointers winemac exports for DXMT and D3DMetal. **The
record** is what the table's `get_win_data` returns for a window. **A scratch wrapper** is an APFS clone of a
wrapper, kept in the Surviving Mars workspace and never in `~/Applications`. `<cs2-workspace>` and
`<sm-workspace>` are the two workspaces (`bash common/paths.sh` prints them as `CS2_WORK` and `SM_WORK`);
`<sm-state>` is the game's state folder (`SM_STATE`). Line numbers were read at `00b289d`.

## 0. Decided already

| # | Decision | Source |
|---|---|---|
| 1 | Probes first, then a plan to build, and that plan is checked before any code | James, 2026-11-30; `.claude/rules/shared.md`, "Checked-plan gate" |
| 2 | Each probe runs in a scratch wrapper outside `~/Applications`, on James's word | James, 2026-11-30; the precedent is `docs/plans/workers-and-resources.md` 4a |
| 3 | One Steam on the account at a time, across all wrappers and Macs | `surviving-mars-relaunched/README.md:63-65` |
| 4 | No file of Apple's or CodeWeavers' goes into this repository | `surviving-mars-relaunched/README.md:70-73` |

## 1. What is known

### 1.1 Today's stack

- The game is DirectX 12 only: `Mars.exe` loads `d3d12.dll` and has no D3D11 or Vulkan path
  (`README.md:109-110`; `launch-relaunched.sh:4`). DXMT is D3D11 only.
- It runs in its own wrapper on the Wine 10 engine. The engine's `version` file reads `wine sikarugir 10.0
  (revision 2 D3DMetal-v2.1)`, and its `D3DMetal.framework` says 3.0 (read 2026-11-30, `plutil`). D3DMetal 2.1
  blacks out the map when a landscaping project exists, and the launcher refuses to start on it
  (`README.md:111-113`; `launch-relaunched.sh:189-195`).
- Cities: Skylines II runs on the 11.16 engine (`version`: `wine stock 11.16 + DXMT (self-built)`).
- The game folder, read 2026-11-30: `Mars.exe`, its own `D3D12Core.dll` and `d3d12SDKLayers.dll` (the
  DirectX Agility SDK; the launcher's header says the program exports `D3D12SDKVersion 618`,
  `launch-relaunched.sh:4`), `dxcompiler.dll`, `dxil.dll`, `libxess.dll`, `nvngx_dlss.dll`. 10 GB, build
  25579348.
- D3DMetal is x86_64 only, and the README says macOS 28 will not run it (`README.md:54-55`, `:150`; #21). The
  arm64 plan for Cities: Skylines II has no place for this game (#21).

### 1.2 The attempt of 2026-11-07 (C83), read again with its logs

Source: `cities-skylines-2/EXPERIMENTS.md:1051` (C83), `tools/archive/wine11/README.md`, and the logs C83
names. The probe logs are now in `<cs2-workspace>/build-1116-unify/probe-logs/` (seven launcher logs and three
Steam error logs, 2026-11-07 16:23 to 16:57). The game's own run logs are in `<sm-state>/runs/`,
`launch-20261107-*.log`.

| Step | What was measured | Where |
|---|---|---|
| 1 | D3DMetal's four DLLs import `ntdll.__wine_unix_call`. On the 11.16 engine the game aborts: `Call ... to unimplemented function ntdll.dll.__wine_unix_call`, then `"dxgi.dll" failed to initialize` | `runs/launch-20261107-162229.log`; still true of the installed pieces: `strings` on the wrapper's `d3d12.dll`, `dxgi.dll`, `d3d11.dll` and `atidxx64.dll` shows `__wine_unix_call` and `ntdll.dll` in each (read 2026-11-30) |
| 2 | With that export put back into a rebuilt ntdll, Steam crashed at start. Same tree rebuilt without the patch: Steam signed in | C83 (2); `probe-logs/steam-A-daily-ntdll.err`, `steam-B.err`, `steam-C.err`; the two ntdll builds and the patch are in `<cs2-workspace>/build-1116-unify/ntdll-variants/` |
| 3 | A side DLL, `d3dmu.dll`, supplies the function, and the four DLLs' import is renamed to it. Without a prefix update the game could not find it (`Library d3dmu.dll ... not found`); after one controlled `wineboot -u` D3DMetal loaded | `runs/launch-20261107-165250.log`; `tools/archive/wine11/d3dmu.c`, `d3dmu.def`, `pe_patch.py` |
| 4 | Steam crashed whenever D3DMetal ran inside its processes. With Steam on the DXMT engine and the game on the D3DMetal one, Steam signed in | C83 (3); `launch-relaunched.sh:98-102` (`SM_STEAM_ENGINE`) |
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
`dxmt_macdrv_win_data`". Both sides were read for this draft.

**Ours.** `cities-skylines-2/scripts/wineandaqua-dxmt.patch`, the hunk for `macdrv_main.c` (patch lines
276-440). It is the base winemac patch of the 11.16 engine (`cities-skylines-2/docs/plans/arm64-migration.md:65`).

**CrossOver's.** `dlls/winemac.drv/d3dmetal.c` of CrossOver 26.3.0's Wine (11.0), read through `gh api` from
`rolling7ho/winecx` at the tag `winecx-26.3.0`, commit `40c0950`. That is a third party's mirror; its commit
message says it was imported from `crossover-sources-26.3.0.tar.gz`. **Not verified against CodeWeavers' own
archive**, and it is 26.3.0, not the 26.2 that C83 used. No copy of CrossOver's source is on this Mac (the
two workspaces searched by name to depth 4; `<cs2-workspace>/build-1116/win-cw/` holds two winemac builds of
another person's DXMT work, not CrossOver's source). The official place is
`https://www.codeweavers.com/crossover/source`, which today links one archive,
`https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz` (149,054,023 bytes by its
HTTP header; `crossover-sources-26.2.0.tar.gz` answers too, 149,047,436 bytes).

| | Ours (the DXMT patch) | CrossOver 26.3.0 (the mirror) |
|---|---|---|
| The record's layout | `struct dxmt_macdrv_win_data`, asserted at 120 bytes (patch lines 300-321) | `struct d3dmetal_macdrv_win_data`, asserted at 120 bytes, **the same fields in the same order** (`d3dmetal.c:69-90`) |
| What `get_win_data` fills in | `client_cocoa_view` and `padding[0]` only; every other field is zero from `calloc` (patch lines 358-361) | `hwnd`, `cocoa_window`, `client_cocoa_view`, the three rectangles, `pixel_format`, `drag_event`, the six flags, `padding[0]` (`d3dmetal.c:131-151`) |
| The table | 10 entries, asserted at 80 bytes (patch lines 285-298). Measured on the installed engine: the symbol after `_macdrv_functions` in `winemac.so` is 0x50 bytes on (`nm -n`, 2026-11-30) | 24 entries, asserted at 192 bytes: the same ten, then five registry calls, two monitor calls and seven window calls (`d3dmetal.c:39-66`) |
| The tenth entry, `on_main_thread` | `NULL` (patch line 424) | a real function (`d3dmetal.c:203-207`, `:408`) |

So, as read:
- **The record's layout is not the difference.** The two structs are the same 120 bytes.
- **Three other differences are.** The record arrives mostly empty (a null `cocoa_window` and a null `hwnd`
  among them). The table is 112 bytes shorter than D3DMetal may read, and what lies past its end in our
  `winemac.so` is another variable (`__wine_dbch_cursor`). Its tenth entry is null.
- Which of the three the game hit is not known. A null `cocoa_window` handed to macOS code fits a read of
  address 0 inside a system library, and `00007FF8...` is where an x86_64 process has the system's shared
  libraries; both halves of that sentence are inference, not measurement.
- CrossOver's comment says D3DMetal and DXMT use the same call order through the table (`d3dmetal.c:107-111`),
  and DXMT v0.80 reads only entries of the first ten and `client_cocoa_view`
  (`<cs2-workspace>/dxmt-v080/src/winemetal/unix/winemetal_unix.c:1563-1638`). So a table that is CrossOver's
  24 entries would still serve DXMT, on this reading.
- The 14 extra entries are not all plain: the five registry ones call back into the Windows side
  (`KeUserDispatchCallback`, `d3dmetal.c:210-308`), so they need their counterparts in winemac's Windows half.
- Steam's crash of step 4 may be the same fault, since D3DMetal in Steam's processes goes through the same
  table. Not measured.
- `libd3dshared.dylib` in the wrapper holds the string `macdrv_functions` (`strings`, 2026-11-30). The
  Wine 10 engine's `winemac.so` exports `_macdrv_functions`; its size there was not measured.

### 1.4 What the engines on this Mac carry (read 2026-11-30)

| | The Wine 10 engine (game's wrapper) | The 11.16 engine (Cities: Skylines II's wrapper) | Porting Kit's Wine 11.0 (the Windows Steam's wrapper; the engine the installer of Cities: Skylines II pins, `cities-skylines-2/scripts/install.sh:36-38`) |
|---|---|---|---|
| `lib/libMoltenVK.dylib` | yes, x86_64, 8,096,560 bytes, 1.2.10 | the same size and version | the same size and version |
| `winevulkan.so`, `winevulkan.dll`, `vulkan-1.dll` | yes | yes | yes |
| `d3d12.dll` | D3DMetal's (114,688 bytes) | Wine's own, 742,528 bytes, the size of the build tree's; it holds vkd3d strings | 90,112 bytes; what it is was not established |
| `dxgi.dll`, `d3d11.dll` | D3DMetal's | DXMT's | DXMT's |
| `wined3d.dll` | not checked | yes, with vkd3d-shader in it | yes |
| vkd3d | none seen | 2.0, bundled (`<cs2-workspace>/build-1116-unify/wine-11.16/libs/vkd3d/config.h:3`) | not established |

- MoltenVK was found at configure time of the 11.16 build (`<cs2-workspace>/build-1116-unify/engine-configure.log:283`).
- **Wine's own `dxgi.dll` for 11.16 exists, built and unused:**
  `<cs2-workspace>/build-1116-unify/wine-1116-build/dlls/dxgi/x86_64-windows/dxgi.dll` (1,863,947 bytes). The
  engine carries DXMT's in its place.
- MoltenVK 1.2.10 on this Mac lists 110 extensions and Vulkan 1.2.290, on "Apple M5 Max"
  (`probe-logs/steam-A-daily-ntdll.err`, lines 1-112). The newest release is 1.4.2 of 2026-07-24;
  `MoltenVK-macos.tar` is 59,563,008 bytes (`gh api repos/KhronosGroup/MoltenVK/releases/latest`). Whether
  that archive's library has an x86_64 half was not checked.
- wine-11.23 bundles vkd3d 2.2 (`libs/vkd3d/config.h` at the tag, `wine-mirror/wine`) and carries the macOS
  ARM64 core (#16, comment of 2026-12-01 UTC).

### 1.5 Wine's own D3D12 against MoltenVK, from source (vkd3d 2.0, the 11.16 tree)

Paths are under `<cs2-workspace>/build-1116-unify/wine-11.16/`.

- Wine's `d3d12.dll` makes its device through Wine's own `dxgi.dll`: it asks the adapter for
  `IWineDXGIAdapter` (`dlls/d3d12/d3d12_main.c:113-148`, `:284-371`). DXMT v0.80's source has no such
  interface (`grep` of `<cs2-workspace>/dxmt-v080/src`). **So route 2 cannot run on the 11.16 engine as it
  is: it needs Wine's own `dxgi.dll` in place of DXMT's.**
- Wine looks for a builtin DLL in the engine's own folder before any folder named in `WINEDLLPATH`
  (`dlls/ntdll/unix/loader.c:296-304`). So the stock `dxgi.dll` cannot be put in front from outside: the
  probe's engine must be a copy with the file replaced.
- vkd3d requires three device extensions: `VK_KHR_maintenance1`, `VK_KHR_maintenance2`,
  `VK_KHR_shader_draw_parameters` (`libs/vkd3d/libs/vkd3d/device.c:73-78`). MoltenVK 1.2.10 lists all three.
- vkd3d always offers feature level 11_0 (`device.c:1463`). It offers 11_1 and above only when a list of
  Vulkan features is all there, `geometryShader` among them (`device.c:1425-1470`). MoltenVK's source sets
  no `geometryShader`, `pipelineStatisticsQuery` or `shaderCullDistance`, at 1.2.10 and at 1.4.2
  (`MoltenVK/MoltenVK/GPUObjects/MVKDevice.mm`, read at both tags). **So on MoltenVK vkd3d offers 11_0 and no
  more**, and `D3D12CreateDevice` fails with `E_INVALIDARG` if the game asks for more (`device.c:1908-1914`).
- Which level `Mars.exe` asks for is not known. `VKD3D_CAPS_OVERRIDE=feature_level=12.0` makes vkd3d claim
  a level it has not checked (`device.c:1632-1669`); what the game then does with the missing features is
  the question, not the claim.
- MoltenVK 1.4.2 has no `VK_EXT_transform_feedback` and no `VK_EXT_depth_clip_enable` (its
  `MVKExtensions.def`); vkd3d treats both as optional and warns (`device.c:1446-1449`).
- What vkd3d does with the game's own `D3D12Core.dll` (the Agility SDK), and whether the game's shaders
  (DXIL) compile and draw correctly through vkd3d-shader and MoltenVK, is not known. vkd3d 2.2 against 2.0
  was not compared.

### 1.6 How a launcher picks an engine

- `launch-relaunched.sh:88`: `ENGINE="${SM_ENGINE:-$SS/wine}"`. `:102`: Steam runs on `SM_STEAM_ENGINE` when
  set, sharing the prefix's wineserver with the game. `SM_WRAPPER` names another wrapper and is taken as it is
  (`common/wrappers.sh:101-109`).
- The launcher refuses any engine without D3DMetal 3.0 (`:189-195`) and sets `D3DMETAL=1 D3DMETAL_FORCE=1`
  (`:94`). **So route 2's probes cannot use the launcher.** They use a small start script kept in the probe
  folder, after `bin/boot.sh` and `bin/steam.sh` of the Workers & Resources workspace.
- Cities: Skylines II's launcher takes `CS2_ENGINE` the same way (`cities-skylines-2/EXPERIMENTS.md`, C82).

### 1.7 What an engine switch costs a prefix

- Wine keeps the modification time of the engine's `share/wine/wine.inf` in the prefix's `.update-timestamp`
  and runs a prefix update when they differ (`programs/wineboot/wineboot.c:120-129`, `:1675` on). Read
  2026-11-30: the game's prefix holds 1761608694, the time of the Wine 10 engine's `wine.inf` (2025-10-27);
  the 11.16 engine's `wine.inf` is of 2026-08-23.
- So the first start of a Wine 11 engine on a clone of the game's prefix runs `wineboot -u`, with the Wine
  Mono question (C83, "Also learned"). Two engines on one prefix need identical `wine.inf` times, or every
  switch runs it again.
- A new builtin DLL needs that update before Wine finds it (C83 (3): `d3dmu.dll`).
- Whether a prefix made by Wine 10 and updated to 11.16 runs Steam and the game well is not known. C83 went
  the other way: a clone of the Cities: Skylines II wrapper, whose prefix was already 11.16's.

### 1.8 The saves

- Steam's Auto-Cloud carries the saves and `account.dat`, and uploads when the game exits
  (`launch-relaunched.sh:35-38`).
- Steam pulls a game's cloud saves at sign-in only when the game is installed in that Steam: with the game
  not installed, nothing came in 2.5 minutes (`launch-relaunched.sh:42-46`, MacBook, 2026-11-02).
- A conflict blocks every upload without a word when the game is started outside Steam (`:39-41`).
- A clone of the wrapper carries the Steam sign-in, the live `remotecache.vdf` and the saves, and signs in
  with no login (`docs/plans/one-wrapper-per-game.md:24`, `:133`).
- `steam.exe -shutdown` cancels an upload in flight (`launch-relaunched.sh:55-56`).
- **Not measured: whether a Steam that does not hold the game as installed uploads anything when the game
  exits.** Probe S0 measures it before any engine is changed.

### 1.9 How probe wrappers were made before

- C83: an APFS clone of the Cities: Skylines II wrapper, with the game run from the store wrapper's folder.
- `tools/split-wrapper.sh:127-132`: `cp -Rc`, a check that the clone is on the same volume, the copied lock
  and `.crash` marker removed, and its gate A0 (`:77-123`): no Wine process on the donor, the last exit upload
  `ok`, a backup of the saves and of `userdata/<id>/3215050`.
- Workers & Resources, WP1: two fresh wrappers in that game's workspace, never in `~/Applications`
  (`docs/plans/workers-and-resources.md:117-124`). The scripts that find a wrapper by its marker look in
  `~/Applications` only (`common/wrappers.sh:81-89`), so a clone elsewhere is not found by them.
- WP4 ran unattended with the screen locked and could capture nothing; a window's title and size were still
  read (`workers-and-resources.md:144-153`). There, `wineserver -k` needed the wrapper's library path set.
- After a wrapper is renamed or copied, macOS asks again whether Wine may use the microphone, and Steam's
  first start waits for the answer (CLAUDE.md, the wrapper-names paragraph; `launch-relaunched.sh:141-150`).

### 1.10 Not known

1. Which of the three differences of 1.3 the game hit, or whether it was something else.
2. Whether Apple's D3DMetal 3.0 reads all 24 entries, and whether CodeWeavers' own archive agrees with the
   mirror.
3. Whether `Mars.exe` accepts a feature level 11_0 device.
4. Whether the game draws correctly through vkd3d and MoltenVK, landscaping included, and at what speed.
5. Whether a Steam without the game installed uploads at the game's exit.
6. Whether `lldb` may attach to a Wine process on this Mac without a question from macOS.
7. Whether the game starts with no Steam running. (Workers & Resources does not: `workers-and-resources.md:144-153`.)

## 2. The two routes

### Route 1: D3DMetal 3.0 on a Wine 11 engine

**What it is.** A winemac for the 11.16 engine whose table and record are CrossOver's (1.3), the side DLL for
`__wine_unix_call`, and D3DMetal's pieces beside DXMT's.

**What it buys.** The game leaves Wine 10. It could then live in the wrapper of Cities: Skylines II and use
its Steam: the "one wrapper per engine" question of `docs/plans/workers-and-resources.md` and
`docs/plans/surviving-the-aftermath.md`, section 6 in each. One Wine source tree instead of two engines from
two makers.

**What it does not buy.** D3DMetal is x86_64. Route 1 ends when Rosetta does (#21), like today's stack.

**What is against it.** `dxgi.dll` is one file per engine, and DXMT's and D3DMetal's cannot both be it. So
even on one prefix the two games need two engine folders that differ in the D3DMetal pieces, with identical
`wine.inf` times (1.7), as C83's run had. The work goes into winemac, which the project already patches
(five of the eleven `.patch` files in `cities-skylines-2/scripts/` are winemac's). Sharing a prefix has costs on record that are not about the engine
(`workers-and-resources.md`, section 6).

### Route 2: Wine's own D3D12 (vkd3d) over winevulkan and MoltenVK, no D3DMetal

**What it is.** A Wine 11 engine with Wine's own `d3d12.dll` and `dxgi.dll`, vkd3d inside them, and MoltenVK
underneath. Nothing of Apple's or CodeWeavers' is fetched.

**What it buys.** The only route in sight that is not tied to Rosetta: every piece has source, and
wine-11.23 carries the macOS ARM64 core (#16). The installer loses its D3DMetal step and its licence notice.
The same engine-sharing as route 1, with the same one-file limit: Wine's `dxgi.dll` and DXMT's cannot both
be the engine's.

**What it does not settle.** After Rosetta the game's own x86_64 code still needs an emulator inside Wine,
as Cities: Skylines II does (`cities-skylines-2/docs/plans/arm64-migration.md`, section 3). Route 2 only
removes the piece that has no arm64 form at all.

**What is against it.** MoltenVK offers vkd3d feature level 11_0 only (1.5). Nobody is known to have run
this game this way. Speed is unknown; D3DMetal is Apple's own translation and may be much faster.

### Neither

The game stays as it is: Wine 10 from Sikarugir, D3DMetal 3.0, its own wrapper and its own Steam. That costs
nothing now and works. What it costs later:
- **The game stops with Rosetta.** macOS 28 is expected to end it; the betas are expected about June 2027,
  and the arm64 plan's decision D5 is due 2027-05-01 (`arm64-migration.md:32`, `:253`). The Studio is held
  on macOS 27 until then anyway.
- Two engines stay pinned in two installers, from two makers, and the Wine 10 one is not built here, so a
  fix to Wine's own code reaches it only as a changed file put into the wrapper.
- The engine question for the next games stays as open as it is today.

### What route 1 buys if route 2 works

- If route 2 draws correctly at a speed James accepts: **nothing.** Route 1 is then dropped, and its probes
  are not run.
- If route 2 draws correctly but too slowly: route 1 buys speed on Wine 11 until Rosetta ends, and "neither"
  buys the same speed on Wine 10 for no work. Route 1 is then worth its work only if the shared wrapper is
  wanted for itself.
- If route 2 does not work: route 1 is the only way off Wine 10, with no future past Rosetta, and "neither"
  is the honest comparison.

So route 2 is probed first.

## 3. Rules for every probe

1. **On James's word, one probe at a time, on the Studio.** Every Steam on the account is down first, on
   both Macs: the game's, the Windows Steam's, Cities: Skylines II's, and the two Workers & Resources probe
   wrappers'. Checked by open files against each prefix, never by command line (`agent-brief.md:31-33`).
2. **The real wrappers are read, never written, and nothing is written to `~/Applications`.** A clone is
   made with `cp -Rc`, and the same-volume check of `split-wrapper.sh:129` follows.
3. **Scratch lives in `<sm-workspace>/probe-d3d12/`**: the scratch wrapper, the probe engines, the start
   scripts and the outputs. CLAUDE.md gets its line for that folder before it is made (decision D2).
4. **The saves, before the first clone.** `split-wrapper.sh`'s gate, by hand: the game's last exit upload
   was `ok` and the last sign-in `current` (the launcher's two verdicts over `cloud_log.txt`), then a copy of
   the saves folder and of `userdata/<id>/3215050` into `<sm-state>/backup/d3d12-probe-<stamp>/`.
5. **The scratch wrapper's Steam does not hold the game as installed.** Its
   `steamapps/appmanifest_3215050.acf` is moved into the probe folder, so that Steam does not pull at sign-in
   (1.8). The game is started by its path with `steam_appid.txt`, as the launcher does (`:520-526`). S0
   measures that this also stops the upload. If it does not, the probes stop and D4 is put to James again.
6. **No save is made, loaded-and-saved, or deleted in a probe.** A save is loaded to look at it, and the game
   is quit from its menu.
7. **After each run** the scratch Steam's `logs/cloud_log.txt` is read from the line count taken before the
   run: any line for this game is a finding and stops the series. After the last probe of a day, the real
   wrapper's next start must report `current` at sign-in; that start is James's.
8. **Steam is stopped with `steam.exe -shutdown`, then `wineserver -k` for that prefix** with the wrapper's
   library path set. Never `kill -9` (`agent-brief.md:38-39`).
9. **A run is judged only by logs written after its start** (the time is written down first).
10. **Nothing with an account identifier is copied into the repository.** Outputs stay in the probe folder.
    A capture is of the game's window only, and none is committed.
11. **A locked screen prevents captures**, and the microphone question from macOS can hold an unattended
    Steam start (1.9). So the first Steam start of each scratch wrapper is made with James at the Studio.

## 4. Probes

Order: S0, then route 2 (V1 to V4), then route 1 (M0 to M2) only as section 2 says. Each row of "decides"
is what the outcome is used for.

### S0. The scratch wrapper, and the proof that it leaves the cloud alone

- **Needs:** no download. James at the Studio for the first Steam start. About 16 GB nominal for the clone,
  near nothing on disk.
- **Steps:**
  1. Rule 4's gate and backup.
  2. `cp -Rc` the game's wrapper to `<sm-workspace>/probe-d3d12/scratch.app`; same-volume check; remove the
     copied `.launcher.lock` and Steam's `.crash`; remove the marker keys `L1Role` and `L1SteamAppID` from
     the clone's `Info.plist`.
  3. Move the clone's `appmanifest_3215050.acf` into the probe folder (rule 5).
  4. Note the line count of the clone's `cloud_log.txt` and `connection_log.txt`. Start the clone's Steam on
     its own Wine 10 engine with the probe's `steam.sh`. James answers the microphone question if it comes.
     Wait for a fresh sign-in line.
  5. Start `Mars.exe` with the probe's `boot.sh` (the launcher's environment, `:94-96`). At the menu, James
     loads a save, looks, and quits from the menu.
  6. Wait 60 s. Read `cloud_log.txt` from the noted line. Stop Steam (rule 8).
- **Read:** `cloud_log.txt`, `connection_log.txt`, the game's log, the process list by prefix.
- **Pass:** the game reaches the menu and loads the save as in the real wrapper, and `cloud_log.txt` holds
  no sync and no upload line for this game.
- **Decides:** pass: the scratch wrapper is safe for V1 to M2. Upload seen: stop; D4. Game does not start
  without the manifest: stop; D4.
- **Also answers:** 1.10 item 5.

### V1. Route 2: does a device exist, and does a frame appear (11.16, vkd3d 2.0, MoltenVK 1.2.10)

- **Needs:** no download and no compile. James at the Studio, since the first start of Wine 11 on the clone
  asks the Wine Mono question and what appears is judged by looking.
- **Steps:**
  1. Make the probe engine: `cp -Rc` the 11.16 engine from the wrapper of Cities: Skylines II to
     `probe-d3d12/engine-1116-vkd3d`. In the copy, replace `lib/wine/x86_64-windows/dxgi.dll` with the stock
     one of 1.4, keeping DXMT's beside it under another name. Check that the copy's `d3d12.dll` is the
     742,528-byte one.
  2. One controlled `wineboot -u` of the scratch prefix on that engine, with James answering Wine Mono's
     question as he chooses. Write down what it asked and how long it took.
  3. Start the scratch Steam on the same engine. Wait for a fresh sign-in.
  4. Start `Mars.exe` on it with no `D3DMETAL` variables, and with `WINEDEBUG=+d3d12,+dxgi,+vkd3d,err+all`
     and `VKD3D_DEBUG=warn`. Which of the two carries vkd3d's lines is read from the log (not verified here).
  5. Three minutes, or until the menu. James says what he sees. Quit from the menu, or close the window.
- **Read:** the Wine log for `D3D12CreateDevice`'s `minimum_feature_level` (`d3d12_main.c:316-317`), vkd3d's
  `Feature level ... is not supported` and its `is not supported` warnings (`device.c:1408`, `:1910`),
  MoltenVK's lines, the game's own log, the window list (title and size), `cloud_log.txt`.
- **Pass:** a device is made, the game's window appears, and the main menu is drawn.
- **Decides:**
  - Pass: go to V2.
  - `E_INVALIDARG` on the feature level: run once more with `VKD3D_CAPS_OVERRIDE=feature_level=12.0`
    (or the level the log shows it asked for). Menu then drawn: go to V2, with the override recorded as part
    of the route. Still no device: route 2 fails at V1 on this vkd3d; V4 says whether a newer one differs.
  - Steam does not sign in on the updated prefix: not a verdict on route 2. Make the scratch wrapper the
    other way (D3) and repeat.
  - A crash after the device: the log's last vkd3d and MoltenVK lines are the finding; V4.

### V2. Route 2: is the picture right (James at the Studio, looking)

- **Needs:** V1 passed. No download.
- **Steps:** load a save that holds a landscaping project (the case D3DMetal 2.1 failed), and a late colony.
  For each: look at the map, the domes, the user interface, the overview map and a dust storm if one comes;
  move the camera for two minutes; open the build menu. Capture the game's window only. Quit from the menu
  without saving.
- **Read:** James's word per item; the captures; new warnings in the log; `cloud_log.txt`.
- **Pass:** nothing black, missing, or flickering that the real wrapper does not show, in both saves.
- **Decides:** pass: V3. A fault: it is written down with its capture and its log lines, and V4 is run
  before route 2 is judged.

### V3. Route 2: a first number (can run with James away once V2 passed, screen unlocked)

- **Needs:** V2 passed. No download. `tools/load-probe.sh` reads the game's processor share and the graphics
  card's load (`README.md:145-147`).
- **Steps:** the late colony of V2, camera still, five minutes, on the scratch wrapper with the vkd3d engine;
  then the same save, the same view, five minutes on the scratch wrapper's own Wine 10 engine with D3DMetal
  3.0. `load-probe.sh --attach` for each. The frame rate is read from the game's own counter if it has one
  that a log or a capture shows; if not, James reads it.
- **Pass:** not a gate. The two numbers side by side, and James's word on whether route 2's is playable.
- **Decides:** which line of "What route 1 buys if route 2 works" applies.
- **Note:** compare only runs of the same session, with nothing in front of the window and no Screen Sharing
  viewer (C89's caveat).

### V4. Route 2 on newer pieces (only if V1 or V2 failed, or V3 is too slow)

- **Needs James's word for each download:**
  - `MoltenVK-macos.tar`, 59,563,008 bytes, release v1.4.2,
    `https://github.com/KhronosGroup/MoltenVK/releases`. Its x86_64 half must be checked (`file`) before use.
  - Nothing else can be fetched ready-made that this plan knows of: vkd3d 2.2 comes only inside a Wine
    11.23 build, which is a build and belongs to section 6.
- **Steps:** in a second copy of the probe engine, replace `lib/libMoltenVK.dylib` with 1.4.2's. Repeat V1's
  steps 3 to 5 and, if it passes, V2.
- **Pass:** as V1 and V2.
- **Decides:** whether MoltenVK's version is the lever. A fault that stays on 1.4.2 is recorded as open for
  the build plan, which would try vkd3d 2.2.

### M0. Route 1: the table, from CodeWeavers' own archive (reading only)

- **Needs James's word for the download:** `crossover-sources-26.3.0.tar.gz`, 149,054,023 bytes,
  `https://media.codeweavers.com/pub/crossover/source/` (linked from
  `https://www.codeweavers.com/crossover/source`). Unpacked in its own empty folder under `probe-d3d12/`;
  nothing in it is run.
- **Steps:** compare `sources/wine/dlls/winemac.drv/d3dmetal.c`, `d3dmetal_objc.m`, `macdrv.h` and the
  callbacks in `dllmain.c` with 1.3's table. Read how CrossOver's ntdll supplies `__wine_unix_call`. List
  every winemac file CrossOver changed for D3DMetal.
- **Pass:** not a gate. 1.3 confirmed or corrected, line by line.
- **Decides:** the size of route 1's build, and whether the side DLL is still the right answer for the
  ntdll import. Unattended.

### M1. Route 1: C83's crash again, with a trace that names the last call

- **Needs:** V-probes done or route 2 judged, per section 2. One compile, the only one in these probes: the
  archived side DLL, by the line in `tools/archive/wine11/d3dmu.c:13-14` (Homebrew's `mingw-w64` is on the
  Studio). It is a small build and it needs James's word as such (D5). No download: the D3DMetal pieces are
  the scratch wrapper's own.
- **Steps:**
  1. Make `probe-d3d12/engine-1116-d3dm30`: `cp -Rc` of the 11.16 engine; D3DMetal's four DLLs, its
     `lib/external/` folder and its unix libraries copied in from the scratch wrapper's Wine 10 engine;
     `pe_patch.py` over the four DLLs; `d3dmu.dll` beside them. Make its `wine.inf` time equal to the vkd3d
     probe engine's, so that Steam on one and the game on the other do not each update the prefix (1.7).
  2. One controlled `wineboot -u` (C83 (3)).
  3. Steam on the vkd3d or DXMT probe engine (`SM_STEAM_ENGINE`'s arrangement), the game on this one, with
     `WINEDEBUG=+macdrv,+seh,+module,err+all`. The patch's wrappers each print a line when called
     (`wineandaqua-dxmt.patch`, lines 332, 368, 379 to 409).
- **Read:** the last `get_win_data`, `macdrv_get_cocoa_window`, `macdrv_view_create_metal_view` and
  `release_win_data` lines before the fault; the fault's address and registers from `+seh`.
- **Pass:** the crash of C83 (5) happens again and the log shows which table entries were called before it.
- **Decides:** no table call before the fault: the cause is earlier than the record, and M2 is needed.
  Calls seen, then the fault: the record or the table's tail, and M2 says which. No crash at all: C83 does
  not repeat with Gcenx's pieces, and the game's picture is judged as in V2.
- Unattended after Steam's first start, if nothing must be looked at.

### M2. Route 1: a debugger on the fault (James at the Studio)

- **Needs:** M1. `lldb` is on the Studio. Whether macOS lets it attach to a Wine process without a question,
  and whether it reads an x86_64 process's frames usefully, is not known (1.10 item 6): hence James present.
- **Steps:** start the game as in M1 with `lldb` attached to its process before the device is made (the
  start script waits for a key). At the fault: the backtrace, the library that holds the address
  (`image lookup -a`), the registers, and the instruction. If `lldb` cannot attach: `vmmap` of the live
  process just before, to name the library at the fault's address.
- **Pass:** the faulting frame is named: a library and a function, and above it a D3DMetal or winemac frame.
- **Decides:** which of 1.3's three differences is the cause, or that it is another one. This is what C83
  asks for before its likely cause may be called proven.

### Who must be there

| Probe | James at the Studio | Why |
|---|---|---|
| S0 | yes | first Steam start of a new wrapper (the microphone question); a save is looked at |
| V1 | yes | Wine Mono's question; the picture |
| V2 | yes | judged by looking |
| V3 | no, once V2 passed; the screen unlocked | numbers from tools; his word on "playable" comes after |
| V4 | yes | as V1 and V2 |
| M0 | no | reading |
| M1 | for Steam's first start on a new engine only | logs |
| M2 | yes | a debugger that may ask, and a crash to watch |

## 5. Decisions for James

| # | Question | Recommendation |
|---|---|---|
| D1 | Which route is probed first | Route 2: it needs no download and no compile, and its answer decides whether route 1 is worth probing at all |
| D2 | A probe folder with a scratch wrapper in the Surviving Mars workspace, `<sm-workspace>/probe-d3d12/`, and its line in CLAUDE.md | Yes. The workspace already holds `probe-*` folders; a wrapper there is new for this game, as Workers & Resources' is for its own |
| D3 | The scratch wrapper: a clone of the game's wrapper with its prefix updated to Wine 11, or a clone of the wrapper of Cities: Skylines II with the game's folder cloned in (C83's way) | The game's wrapper first: its saves, cloud cache and settings come along whole, and the prefix update is itself a question a move would have to answer. The other way is the fallback V1 names |
| D4 | How the scratch wrapper is kept away from Steam Cloud | Rule 5 (the manifest moved out), proven by S0. If S0 shows an upload: James turns Steam Cloud off for the game in the scratch Steam's own window, once, and S0 is repeated. Where Steam keeps that switch was not verified |
| D5 | The one compile among the probes, the side DLL of M1 | Allow it when M1 is reached, by the archived line. It is 60 lines, already written, and it goes nowhere but the probe engine |
| D6 | The CrossOver source archive (149 MB) for M0 | Fetch it only if route 1 is probed. Until then the mirror's reading in 1.3 stands, marked as unverified |
| D7 | MoltenVK 1.4.2 (60 MB) for V4 | Fetch it only if V4 is reached |
| D8 | What "works" means for route 2 at V3 | James's word after seeing both numbers. No threshold is proposed: nothing is measured yet |
| D9 | C83's wording | After M2, or after M0 if route 1 is not probed: a new register row that keeps C83's measurements and replaces its likely cause with 1.3's reading. Not before; this draft changes no ledger |
| D10 | Is a shared wrapper for both games a goal of its own | Not decided here. Section 2 needs the answer only if route 2 is too slow |

## 6. What a build would then be (outline only; its plan comes after the probes and is checked)

**If route 2 is chosen.**
- An engine for the game: Wine 11 with Wine's own `dxgi.dll` and `d3d12.dll`, and MoltenVK at the version
  the probes chose. Either a second engine folder beside Cities: Skylines II's that differs in `dxgi.dll`
  alone, or the same build with the choice made per game some other way; the plan weighs both.
- Whether to build from 11.16 (the tree the project has) or from 11.23 (vkd3d 2.2, the ARM64 core). The
  winemac patches would have to be carried to 11.23 for Cities: Skylines II in any case (#16).
- The installer: the D3DMetal step and its licence notice go; `fetch-d3dmetal.sh` and `make-engine.sh` are
  retired; the engine pin changes; the prefix of an installed Mac is updated once, with a way back.
- The launcher: its D3DMetal 3.0 refusal and its `D3DMETAL` variables go (`launch-relaunched.sh:94`,
  `:189-195`).
- The published engine: today's are fetched from Porting Kit's page. An engine this project builds has no
  publisher yet; that is a question of its own.

**If route 1 is chosen.**
- A winemac patch that makes the table CrossOver's 24 entries and fills the record as CrossOver does, with
  the Windows-side callbacks, written from CrossOver's LGPL source and kept as a `.patch` like the others in
  `cities-skylines-2/scripts/`. Its first step is C83's own test: that winemac running the game.
- The side DLL and the import rename, from the archive, back into `make-engine.sh`.
- Two engine folders on one prefix with equal `wine.inf` times, if the wrapper is shared.
- Steam: on which engine it runs, decided by whether the table's fix also ends Steam's crash.

**Either way:** a test for each launcher change with its mutants, a live step on the Studio and one on the
MacBook, a rollback to the Wine 10 engine kept beside the new one, and the saves' gate of rule 4 before the
real wrapper is touched.

## 7. Exit criteria for the investigation

1. S0 has passed, or D4 has been decided another way.
2. Route 2 has a verdict with its evidence: draws correctly or not (V1, V2, and V4 if reached), and two
   numbers side by side (V3) if it draws.
3. James has said which line of "What route 1 buys if route 2 works" applies.
4. If route 1 was probed: M2 names the faulting frame, or says why it could not, and 1.3 is confirmed or
   corrected against CodeWeavers' own archive (M0).
5. One of three outcomes is written at the head of this file: a build plan for route 2 is to be drafted; a
   build plan for route 1 is to be drafted; or neither, with what section 2 says that costs.
6. #21 has a comment with the outcome (asked of James first), and C83's row is dealt with as D9 says.
7. The real wrapper's first start after the last probe reported `current` at sign-in, and the backup of
   rule 4 is still in place.
8. The scratch wrapper and the probe engines are removed, or their keeping is recorded with its reason.

## 8. Risks

1. **The saves.** A scratch Steam that uploads a changed `account.dat`, or a conflict left for the real
   wrapper. Held by rules 4 to 7 and by S0 running before anything else.
2. **A second Steam by mistake.** Two Steams on the account swap one session, and the replaced one skips its
   upload. Held by rule 1; the MacBook counts.
3. **A scratch wrapper taken for the real one.** Held by its place outside `~/Applications`, and by the
   marker keys removed in S0.
4. **A prefix update that hangs.** A `wineboot -u` that never finishes holds `wine.inf` open and blocks
   Steam's sign-in (`cities-skylines-2/GOTCHAS.md:594`, `:1137`). It is in a clone; the clone is deleted and
   made again.
5. **A wrong verdict on route 2 from the wrong pieces.** vkd3d 2.0 and MoltenVK 1.2.10 are both old. A
   failure at V1 or V2 is a verdict on those versions; V4 and section 6 say so.
6. **A speed number that misleads.** Vsync, a window in front, or a Screen Sharing viewer (C89). V3 names
   them.
7. **1.3 rests on a mirror, and on 26.3.0.** Until M0 it is a reading, not a fact about what Apple's
   D3DMetal 3.0 reads.
8. **Disk.** Clones cost little until they diverge; a prefix update and a shader cache do diverge. 199 GB
   were free on 2026-11-30.
9. **Time spent on route 1 for a stack that ends with Rosetta.** Held by the order in section 2.

## Review log

Key paths: `surviving-mars-relaunched/launch-relaunched.sh`, `surviving-mars-relaunched/tools/split-wrapper.sh`,
`surviving-mars-relaunched/tools/make-engine.sh`, `surviving-mars-relaunched/tools/fetch-d3dmetal.sh`,
`surviving-mars-relaunched/tools/archive/wine11/`, `surviving-mars-relaunched/README.md`,
`surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md`, `cities-skylines-2/scripts/wineandaqua-dxmt.patch`,
`cities-skylines-2/scripts/build-engine-1116.sh`, `cities-skylines-2/EXPERIMENTS.md` (C82, C83, C89),
`cities-skylines-2/docs/plans/arm64-migration.md`, `common/wrappers.sh`, `docs/plans/workers-and-resources.md`,
`docs/plans/surviving-the-aftermath.md`. Outside the repo: `<cs2-workspace>/build-1116-unify/` (the Wine
11.16 source, its build tree and `probe-logs/`), `<cs2-workspace>/dxmt-v080/`, `<sm-state>/runs/`. Line
numbers were read at `00b289d`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
