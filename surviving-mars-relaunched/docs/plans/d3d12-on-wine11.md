# Surviving Mars on Wine 11: two routes for DirectX 12, and the probes that choose

**Status: Triple-checked 2026-11-30 — build-ready-with-fixes (pass 1b), folded.** **Re-checked 2026-12-05 in part (pass 2, two of three lenses; not folded): S0 build-ready-with-fixes, V1 needs-rework** (its stock 11.16 DLLs came from a tree that went to the Trash on 2026-12-03). The findings are recorded, unfolded, in "Second-pass re-check" at the foot; the safety lens and the fold wait for Fable (from 2026-12-09). Do not run S0 or V1 before the fold. Pass 1 was folded the
same day, and the fitted re-check of that fold (pass 1b) found no blocker; its fixes are folded too.
Here "build" means running the probes of section 4: this is an investigation, not a plan to build code from.
Drafted 2026-11-30 by an agent on James's question of that day, from the repo, the two workspaces and the
three wrappers of the Studio, read only: nothing was opened, no Wine, Steam or game was started, nothing was
built, and nothing was fetched but pages and source files read through `gh api`. It gathers what is known,
names the probes that must run first, and outlines what a build would be; that build gets its own checked
plan. No probe has run. Each probe runs on James's word. refs #21. Commits go to `main` (CLAUDE.md,
"Branches: only when required"). What the check found and where each finding went is at the foot ("Review
corrections").

Words used below. **The Wine 10 engine** is the Sikarugir Wine 10 with D3DMetal 3.0 in the game's wrapper.
**The 11.16 engine** is the self-built Wine 11.16 with DXMT in the wrapper of Cities: Skylines II. **The
table** is `macdrv_functions`, the list of function pointers winemac exports for DXMT and D3DMetal. **The
record** is what the table's `get_win_data` returns for a window. **A scratch wrapper** is an APFS clone of a
wrapper, kept in the Surviving Mars workspace and never in `~/Applications`; there are two, **the Wine 11
clone** (`scratch-w11.app`) and **the Wine 10 clone** (`scratch-w10.app`). **A probe engine** is an APFS clone
of an engine folder, kept beside them. `<cs2-workspace>` and `<sm-workspace>` are the two workspaces
(`bash common/paths.sh` prints them as `CS2_WORK` and `SM_WORK`); `<sm-state>` is the game's state folder
(`SM_STATE`). Line numbers in the repo were read at `00b289d` and hold at `9124ad1`.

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
names. The probe logs are now in `<cs2-workspace>/build-1116-unify/probe-logs/`: seven launcher logs
(2026-11-07 16:23 to 17:00, the last being `probe-7`) and three Steam error logs. The game's own run logs
are in `<sm-state>/runs/`, `launch-20261107-*.log`.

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
`dxmt_macdrv_win_data`". Both sides were read.

**Ours.** The source the installed 11.16 engine was built from:
`<cs2-workspace>/build-1116/wine-11.16-dxmt/dlls/winemac.drv/macdrv_main.c`. It is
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
| `d3d12.dll` | D3DMetal's (114,688 bytes) | Wine's own, 742,528 bytes, the size of the build tree's; it holds vkd3d strings | 90,112 bytes; what it is was not established |
| `dxgi.dll` | D3DMetal's | DXMT's | DXMT's |
| `d3d11.dll` | D3DMetal's | DXMT's, 5,304,320 bytes; it needs DXMT's own adapter interface (`IMTLDXGIAdapter`: 4 hits in `strings`, and 0 in the stock `dxgi.dll`), which Wine's `dxgi.dll` does not have | DXMT's |
| `wined3d.dll` | yes, 2,846,720 bytes | yes, with vkd3d-shader in it | yes |
| `share/wine/mono` | yes | yes | not checked |
| vkd3d | none seen | 2.0, bundled (`<cs2-workspace>/build-1116-unify/wine-11.16/libs/vkd3d/config.h:3`) | not established |

- MoltenVK was found at configure time of the 11.16 build (`<cs2-workspace>/build-1116-unify/engine-configure.log:283`).
- **Wine's own `dxgi.dll` for 11.16 exists, built and unused:**
  `<cs2-workspace>/build-1116-unify/wine-1116-build/dlls/dxgi/x86_64-windows/dxgi.dll` (1,863,947 bytes). The
  engine carries DXMT's in its place.
- **Which MoltenVK a process loads.** Wine opens `libMoltenVK.dylib` by its leaf name
  (`dlls/win32u/vulkan.c:3070`), and the launcher's library path puts the wrapper's `Contents/Frameworks`
  before the engine's `lib` (`launch-relaunched.sh:91`). So the wrapper's copy wins over the engine's.
- MoltenVK 1.2.10 on this Mac lists 110 extensions and Vulkan 1.2.290, on "Apple M5 Max"
  (`probe-logs/steam-A-daily-ntdll.err`, lines 1-112). The list has no `VK_EXT_transform_feedback` and no
  `VK_EXT_depth_clip_enable`. The newest release is 1.4.2 of 2026-07-24: `MoltenVK-macos.tar` is 59,563,008
  bytes, and a `MoltenVK-macos-privateapi.tar` (59,573,760 bytes) turns on `logicOp`, which does not matter
  while `geometryShader` is absent (1.5) (`gh api repos/KhronosGroup/MoltenVK/releases/latest`). Whether the
  archive's library has an x86_64 half was not checked.
- wine-11.23 bundles vkd3d 2.2 (`libs/vkd3d/config.h` at the tag, `wine-mirror/wine`) and carries the macOS
  ARM64 core (#16, comment of 2026-12-01 UTC).

### 1.5 Wine's own D3D12 against MoltenVK, from source (vkd3d 2.0, the 11.16 tree)

Paths are under `<cs2-workspace>/build-1116-unify/wine-11.16/`.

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
  only, and Steam runs on an unchanged copy**, as C83 (3) ran Steam and the game on two engines of one build.
  And since the game's own DLLs may load `d3d11` (V1), the changed engine gets Wine's own `d3d11.dll` and
  `d3d10.dll` too, both built and unused in the same build tree. The engine's `d3d10core.dll` and
  `d3d10_1.dll` have the stock ones' sizes (201,394 and 238,397 bytes). Whether the engine's `d3d10.dll` is
  DXMT's or only another build of Wine's was not established.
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

- `launch-relaunched.sh:88`: `ENGINE="${SM_ENGINE:-$SS/wine}"`. `:102`: Steam runs on `SM_STEAM_ENGINE` when
  set, sharing the prefix's wineserver with the game. `SM_WRAPPER` names another wrapper and is taken as it is
  (`common/wrappers.sh:101-109`).
- Cities: Skylines II's launcher takes `CS2_ENGINE` the same way (`cities-skylines-2/EXPERIMENTS.md`, C82).
- **No probe uses the real launcher.** It refuses any engine without D3DMetal 3.0 (`:189-195`), sets
  `WINEDEBUG` and the `D3DMETAL` variables itself (`:94`), and runs the update check and the cloud waits.
- **The probe's own start scripts**, kept in `probe-d3d12/bin/`, are written for it. Workers & Resources'
  `bin/boot.sh` and `bin/steam.sh` are the model but cannot be used as they are: they take the wrapper's own
  engine, app 784150 and that game's folder. The probe's two scripts:
  - take three arguments: the wrapper, the game's engine, Steam's engine;
  - build `DYLD_FALLBACK_LIBRARY_PATH` from the clone's `Contents/Frameworks`, then the chosen engine's `lib`,
    then `/usr/lib:/usr/local/lib` (`launch-relaunched.sh:91`);
  - set `D3DMETAL=1 D3DMETAL_FORCE=1` for any engine that holds D3DMetal (the Wine 10 engine, and M1's), and
    `WINEESYNC=1 WINEMSYNC=1` for a Wine 10 engine only. Cities: Skylines II's launcher dropped the sync
    variables for the stock 11.16 build on 2026-08-23, and every Wine process on one prefix must agree with
    its wineserver (`launch-relaunched.sh:92-93`);
  - start Wine directly, never through `nohup`, `env` or `setsid`: macOS strips the `DYLD_*` variables on
    the way (`launch-relaunched.sh:394`);
  - start Steam with `-silent -no-cef-sandbox`, as the launcher does (`:395`);
  - set `SteamAppId`, `SteamGameId` and `SteamOverlayGameId` to 3215050 and the launcher's DLL overrides
    (`:95-96`), write `steam_appid.txt`, and start `Mars.exe` by its path (`:520-526`);
  - when run unattended, watch for another Steam (rule 1).
- **The window list** is `cities-skylines-2/scripts/winlist.swift` (window id, owner, size, title). A built
  copy in `/tmp` vanishes at a restart, so the probe folder keeps its own built copy.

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
  upload has started (`:545-550`).
- Steam pulls a game's cloud saves at sign-in only when the game is installed in that Steam: with the game
  not installed, nothing came in 2.5 minutes (`launch-relaunched.sh:42-46`, MacBook, 2026-11-02).
- A conflict blocks every upload without a word when the game is started outside Steam (`:39-41`). The way
  to clear one is in the launcher's header (`:47-54`).
- A clone of the wrapper carries the Steam sign-in, the live `remotecache.vdf` and the saves, and signs in
  with no login (`docs/plans/one-wrapper-per-game.md:24`, `:133`).
- `remotecache.vdf` holds the SHA-1 of every file as Steam last synced it; `split-wrapper.sh` uses it to
  find saves the cloud does not have (`tools/split-wrapper.sh:104-112`).
- `steam.exe -shutdown` cancels an upload in flight (`launch-relaunched.sh:55-56`).
- **Not measured: whether a Steam that does not hold the game as installed uploads anything when the game
  exits.** Probe S0 measures it before any engine is changed.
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
  first start waits for the answer (CLAUDE.md, the wrapper-names paragraph; `launch-relaunched.sh:141-150`).
- A clone keeps the real wrapper's bundle identifier. Opened as an app it would run Wineskin's own program
  and could be confused with the real one by macOS (`docs/plans/wrapper-opened-directly.md`, 1.1).

### 1.10 Not known

1. Which of the three differences of 1.3 the game hit, or whether it was something else.
2. Whether Apple's D3DMetal 3.0 reads past the tenth entry (M0a), and whether CodeWeavers' own archive
   agrees with the mirror (M0).
3. Whether `Mars.exe` accepts a feature level 11_0 device, and whether it needs more than vkd3d 2.0 has.
4. Whether the game draws correctly through vkd3d and MoltenVK, landscaping included, and at what speed.
5. Whether a Steam without the game installed uploads at the game's exit.
6. Whether Metal's HUD draws its counter over MoltenVK's layer.
7. Whether the game starts with no Steam running. (Workers & Resources does not: `workers-and-resources.md:144-153`.)
8. Whether an arm64 D3DMetal will come (#21's first watch item).

## 2. The two routes

### Route 1: D3DMetal 3.0 on a Wine 11 engine

**What it is.** A winemac for the 11.16 engine whose table and record are CrossOver's (1.3), the side DLL for
`__wine_unix_call`, and D3DMetal's pieces beside DXMT's.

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

1. **On James's word, one probe at a time, on the Studio, with no other Steam of the account alive.**
   - Before every start: every prefix under the two `1launcher` roots (`~/Library/Developer/1launcher` and
     `~/Library/Application Support/1launcher`) and the three real wrappers in `~/Applications` is checked
     for a Wine process, by open files against the prefix and never by command line (`agent-brief.md:31-33`).
     Not a named list: whatever holds a prefix there is checked.
   - The MacBook cannot be checked from the Studio. James's word that its Steams are down is asked each day.
   - Between the two scratch wrappers too: one Steam at a time.
   - **An unattended probe runs only in hours James has named as hours he will not play (D11).** Its start
     script checks every 30 s for a Wine process on any other prefix, and on finding one sends the scratch
     Steam `-shutdown` and ends the run.
2. **The real wrappers are read, never written, and nothing is written to `~/Applications`.** A clone is
   made with `cp -Rc`, and the same-volume check of `split-wrapper.sh:129` follows.
3. **Scratch lives in `<sm-workspace>/probe-d3d12/`**: the two scratch wrappers, the probe engines, `bin/`
   and the outputs. CLAUDE.md gets its line for that folder before it is made (D2). **The clones are never
   opened as apps** (no double-click, no `open`): they keep the real wrapper's bundle identifier (1.9).
   Everything in them is started by the probe's scripts.
4. **The saves, before the first clone and again at the start of every probe day** (James plays between
   probe days, so each day's gate and backup are new). `split-wrapper.sh`'s gate, by hand:
   - the game's last exit upload was `ok` and the last sign-in `current` (the launcher's two verdicts over
     `cloud_log.txt`);
   - every file under the saves folder matches its entry in `remotecache.vdf`, as `split-wrapper.sh:104-112`
     compares them;
   - then a copy of the saves folder and of `userdata/<id>/3215050` into
     `<sm-state>/backup/d3d12-probe-<stamp>/`, with a listing (name, size, SHA-256) beside it.
5. **Neither scratch wrapper's Steam holds the game as installed.** Each clone's
   `steamapps/appmanifest_3215050.acf` is moved into the probe folder, so that Steam does not pull at sign-in
   (1.8). The game is started by its path with `steam_appid.txt`. S0 measures that this also stops the
   upload. If it does not, the probes stop and D4 is put to James again.
6. **No save is made, and no option is changed.**
   - Before the first load of a day James reads the game's autosave option aloud, and it is written down.
   - A save is loaded to look at it, sessions are kept short, and the game is quit from its menu.
   - Before and after every run the clone's saves folder is listed (name, size, SHA-256). **A new or changed
     save is a finding and stops the series.** `account.dat` and `account.dat.bak` may change (the real
     wrapper's run of 2026-11-27 rewrote both, and its `cloud_log.txt` shows both uploaded); that is noted.
     `steam_autocloud.vdf` in that folder is Steam's own file, not the game's: its time is noted and a change
     to it is not a finding.
7. **After each run** the scratch Steam's `logs/cloud_log.txt` is read from the line count taken before the
   run: any line with `[AppID 3215050]` is a finding and stops the series. **After the last probe of a day,
   the real wrapper's next start, which is James's, must sign in with no login asked and report `current`.**
   If it does anything else: stop, do not play, and clear it by the launcher's header (`:47-54`) from that
   day's backup of rule 4.
8. **Steam is stopped with `steam.exe -shutdown`, then `wineserver -k` for that prefix**, run from the
   engine that prefix's Steam ran on (`engine-1116-dxmt` for the Wine 11 clone, its own engine for the Wine
   10 clone), with the wrapper's library path set. Never `kill -9` (`agent-brief.md:38-39`).
9. **A run is judged only by logs written after its start** (the time is written down first).
10. **Nothing with an account identifier is copied into the repository.** Outputs stay in the probe folder;
    `load-probe.sh` writes its own to `<sm-state>/runs/`, which is outside the repository too. A capture is
    of the game's window only, and none is committed.
11. **A locked screen prevents captures**, and the microphone question from macOS can hold an unattended
    Steam start (1.9). So **each clone's first Steam start is made with James at the Studio**, and so is the
    first Steam start on `engine-1116-dxmt`, the only probe engine Steam runs on.
12. **No engine older than the one that last updated a prefix is ever started on that prefix** (1.7). The
    Wine 10 clone is started on its own Wine 10 engine only. The Wine 11 clone, once updated, is never
    started on Wine 10 again. **To make that hold against a script's default, the Wine 11 clone's own
    `Contents/SharedSupport/wine` is renamed `wine.w10-unused` at the end of S0:** `load-probe.sh:44` and the
    launcher's `:88` both fall back to `$SS/wine`, and with the folder renamed they find no engine there.
    So every start on the Wine 11 clone names its engine (`SM_ENGINE` for `load-probe.sh`).

## 4. Probes

Order: M0a and M0 (reading, before S0, in either order), S0, then route 2 (V1 to V4), then route 1's crash probes (M1, M2) only as
section 2 says. Each "decides" is what the outcome is used for.

**The pieces S0 and V1 make, used by every later probe:**

| Name in `probe-d3d12/` | What it is | Used for |
|---|---|---|
| `scratch-w11.app` | a clone of the game's wrapper, manifest moved out, its own engine folder renamed after S0 | made in S0; first started in V1; V2, V3's vkd3d leg, V4, M1, M2 |
| `scratch-w10.app` | a second clone of the game's wrapper, manifest moved out; only its own Wine 10 engine ever starts on it | S0, V3's D3DMetal leg |
| `engine-1116-dxmt` | a `cp -Rc` clone of the 11.16 engine, unchanged | Steam, on the Wine 11 clone |
| `engine-1116-vkd3d` | a `cp -Rc` clone of the 11.16 engine with Wine's own `dxgi.dll`, `d3d11.dll` and `d3d10.dll` in place of the engine's | `Mars.exe` only, in V1 to V3 |
| `engine-1116-vkd3d-mvk142` | a clone of the last, for V4 | `Mars.exe` only, in V4 |
| `engine-1116-d3dm30` | a clone of the 11.16 engine with D3DMetal 3.0 and the side DLL | `Mars.exe` only, in M1 and M2 |

The four engine clones come from one engine by `cp -Rc`, so their `wine.inf` times are equal and a switch
between them runs no second prefix update (1.7). Each engine clone is checked for that before use.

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

### S0. The two scratch wrappers, and the proof that they leave the cloud alone

**S0 is itself the exposure it measures.** If the manifest's absence does not stop the upload, the worst
case is that a changed `account.dat` or an autosave reaches the cloud, as a session on a second Mac would
send it: no conflict, and rule 4's backup holds what was there before.

- **Needs:** no download. James at the Studio for the Wine 10 clone's first Steam start and for the load.
  About 16 GB nominal for each clone, near nothing on disk at first.
- **Steps:**
  1. Rule 1's check. Rule 4's gate and that day's backup.
  2. `cp -Rc` the game's wrapper to `probe-d3d12/scratch-w11.app` and again to `probe-d3d12/scratch-w10.app`;
     the same-volume check for each; in each, remove the copied `.launcher.lock` and Steam's `.crash`, remove
     the marker keys `L1Role` and `L1SteamAppID` from `Info.plist`, and move `appmanifest_3215050.acf` into
     the probe folder under a name that says which clone it came from (rule 5).
  3. Compare each clone's saves folder with rule 4's listing: every name, size and SHA-256 equal.
  4. **On `scratch-w10.app`** (the Wine 11 clone is not started in S0, so that V1's prefix update is its
     first start). Note the line counts of its `cloud_log.txt` and `connection_log.txt`. Start its
     Steam on its own Wine 10 engine with the probe's script. James answers the microphone question if it
     comes. Wait for a fresh sign-in line. Wait 60 s and read `cloud_log.txt`.
  5. James reads the autosave option aloud (rule 6). Start `Mars.exe` with the probe's script (Wine 10, the
     D3DMetal variables). At the menu James loads a save, looks, and quits from the menu.
  6. **The positive control.** At the game's exit, list the saves folder again. At least one file must
     differ from its `remotecache.vdf` entry: `account.dat` and `account.dat.bak` are expected to, after an
     ordinary start. **If none differs, S0 has shown nothing, and that is put to James.** No option is
     changed to force a difference: the options `load-probe.sh` knows are kept in `LocalStorage.lua`, outside
     the cloud folder, so changing one may show nothing either.
  7. Wait for Steam's answer as the launcher does: up to 30 s for an upload line, up to 5 min if one starts
     (`launch-relaunched.sh:545-550`). Read `cloud_log.txt` from the noted line. Stop Steam (rule 8).
  8. **Second reading.** Start the same clone's Steam once more, wait for the sign-in, wait 60 s, read
     `cloud_log.txt` again, stop Steam.
  9. Compare the clone's saves with rule 4's listing: only `account.dat` and `account.dat.bak` may differ,
     and `steam_autocloud.vdf`'s time is noted (rule 6).
  10. Rename the Wine 11 clone's own engine folder, `scratch-w11.app/Contents/SharedSupport/wine`, to
      `wine.w10-unused` (rule 12).
- **Read:** `cloud_log.txt`, `connection_log.txt`, the game's log, the saves listings, the process list by
  prefix; whether the scratch Steam rewrote `steam_autocloud.vdf` at sign-in; and whether it fetched anything
  for the redistributables (the clones keep `appmanifest_228980.acf`, so a scratch Steam may fetch a small
  update for them; that is noted, not a finding).
- **Pass:** the game reaches the menu and loads the save; the positive control held; and no line with
  `[AppID 3215050]` appears after the noted line in either reading.
- **Decides:**
  - Pass: both scratch wrappers are taken as safe for the later probes (they are clones of one state, made
    the same way). The Wine 11 clone's own `cloud_log.txt` is still read after every run (rule 7).
  - A line for the game in either reading: stop; D4.
  - A file other than `account.dat`, `account.dat.bak` and Steam's `steam_autocloud.vdf` changed: stop; the
    autosave option and rule 6 are looked at with James.
  - The positive control did not hold: S0 has shown nothing; put to James, and nothing later runs.
  - The game does not start without the manifest: stop; D4.
- **Also answers:** 1.10 item 5.

### V1. Route 2: does a device exist, and does a frame appear (11.16, vkd3d 2.0, MoltenVK 1.2.10)

- **Needs:** S0 passed. No download and no compile. James at the Studio: the first start of Wine 11 on the
  clone asks the Wine Mono question, Steam's first start on `engine-1116-dxmt` may ask about the microphone, and
  what appears is judged by looking.
- **Steps:**
  1. Make `engine-1116-dxmt`: `cp -Rc` of the 11.16 engine from the wrapper of Cities: Skylines II, unchanged.
  2. Make `engine-1116-vkd3d`: a second `cp -Rc` of the same engine. In its `lib/wine/x86_64-windows/`,
     replace three files with the stock ones of the same build tree
     (`<cs2-workspace>/build-1116-unify/wine-1116-build/dlls/<name>/x86_64-windows/`), keeping each replaced
     file beside it under another name: `dxgi.dll` (1.4), `d3d11.dll` (stock: 4,593,078 bytes) and
     `d3d10.dll` (stock: 1,721,594 bytes; the engine's is 1,729,786). `Mars.exe` reaches `libxess.dll`,
     `nvngx.dll`, `PDXSDK.dll` and `steam_api64.dll` by name, and any of them, or a child process, may load
     `d3d11`; DXMT's would then meet Wine's `dxgi.dll` (1.5). Check that the copy's `d3d12.dll` is the
     742,528-byte one and that both clones' `wine.inf` times are equal.
  3. One controlled `wineboot -u` of `scratch-w11.app`'s prefix on `engine-1116-dxmt`, with James answering
     Wine Mono's question as he chooses. Write down what it asked and how long it took.
  4. Start the clone's Steam **on `engine-1116-dxmt`**. Wait for a fresh sign-in.
  5. Start `Mars.exe` **on `engine-1116-vkd3d`**, with no `D3DMETAL` and no sync variables, with
     `WINEDEBUG=+d3d12,+dxgi,+vkd3d,+loaddll,err+d3d,err+all`, and with `VKD3D_DEBUG` not set (1.5).
  6. Three minutes, or until the menu. James says what he sees. Quit from the menu, or close the window.
- **Read:**
  - `+loaddll`: that `dxgi.dll`, `d3d12.dll` and `wined3d.dll` are the engine's builtin ones, and whether
    `d3d11.dll`, `d3d10.dll` or `winemetal.dll` is loaded by any of the game's processes;
  - `D3D12CreateDevice`'s `minimum_feature_level` (`d3d12_main.c:316-317`);
  - vkd3d's lines for the feature level, the shader model and the resource binding tier, its
    `Feature level ... is not supported` and its `is not supported` warnings (`device.c:1408`, `:1910`);
  - the `[mvk-info] MoltenVK version` line;
  - the game's own log, the window list (title and size), `cloud_log.txt`, the saves listing.
- **Pass:** a device is made, the game's window appears, and the main menu is drawn.
- **Decides:**
  - Pass: go to V2.
  - **Steam on `engine-1116-dxmt` does not sign in:** the prefix update is the suspect, since this engine
    runs Steam daily on its own prefix. Not a verdict on route 2. Make the scratch wrapper the other way
    (D3, with its own conditions) and repeat.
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

### V2. Route 2: is the picture right (James at the Studio, looking)

- **Needs:** V1 passed. No download.
- **Steps:** Steam on `engine-1116-dxmt`, the game on `engine-1116-vkd3d`, as V1. Load a save that holds a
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
     minutes. `SM_WRAPPER=<probe-d3d12>/scratch-w11.app SM_ENGINE=<probe-d3d12>/engine-1116-vkd3d bash
     tools/load-probe.sh --attach vkd3d`. Quit from
     the menu; stop Steam.
  2. **The D3DMetal leg, on `scratch-w10.app`:** its Steam and the game on its own Wine 10 engine (rule 12),
     the game started with `MTL_HUD_ENABLED=1`. The same save, the same view, five minutes.
     `SM_WRAPPER=<probe-d3d12>/scratch-w10.app bash tools/load-probe.sh --attach d3dmetal`. Quit; stop Steam.
- **Why `SM_WRAPPER`:** `load-probe.sh` finds the wrapper through `wrappers.sh find` (`:41`), which takes
  `SM_WRAPPER` as it is, and matches the game's process by that wrapper's `Mars.exe` path (`:76`). The
  counter is on screen only when the game was started with `MTL_HUD_ENABLED` (`:167`).
- **Read:** the two summaries (the game's processor share, the graphics card's load); the counter's frame
  rate off the window captures. Whether Metal's HUD draws over MoltenVK's layer is not known (1.10 item 6):
  if the vkd3d leg shows no counter, James reads the game's own, or the leg has no frame rate and says so.
- **Pass:** not a gate. The two legs side by side, and James's word on whether route 2's is playable (D8).
- **Decides:** which line of "What route 1 buys if route 2 works" applies.
- **Note:** compare only the two legs of one session, with nothing in front of the window and no Screen
  Sharing viewer (C89's caveat).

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
  3. Repeat V1's steps 4 to 6 with the game on the new engine and, if it passes, V2. When V4 was reached
     for speed, run V3's vkd3d leg again on the new engine, in one session with a fresh D3DMetal leg.
  4. Put the clone's `Contents/Frameworks` copy back afterwards, so that later probes run on 1.2.10 unless
     V4 chose otherwise.
- **Pass:** as V1 and V2, **and it counts only if the log reads `MoltenVK version 1.4.2`.**
- **Decides:** whether MoltenVK's version changes a drawing fault or the speed. A fault that stays on 1.4.2
  is recorded as open for the build plan, which would try vkd3d 2.2.

### M1. Route 1: C83's crash again, with a trace that names the last call

- **Needs:** route 2 judged, per section 2. One compile, the only one in these probes: the archived side
  DLL (`d3dmu.c`, 41 lines, and a 4-line `.def`; Homebrew's `mingw-w64` is on the Studio). It is a small
  build and needs James's word as such (D5). No download: the D3DMetal pieces are the Wine 10 clone's own.
  No Steam starts on `engine-1116-d3dm30`. James for the `wineboot -u` of step 3; the run itself in hours
  named under D11, ended by the script after a fixed time if nothing faults.
- **Steps:**
  1. Build the side DLL with the line of `tools/archive/wine11/d3dmu.c:13-14`, the sources read from
     `tools/archive/wine11/`, the output written into `probe-d3d12/` and **never into the repository**. Then
     `pe_patch.py stamp-builtin d3dmu.dll`.
  2. Make `engine-1116-d3dm30`: `cp -Rc` of the 11.16 engine. From `scratch-w10.app`'s engine copy in
     D3DMetal's four DLLs (`atidxx64.dll`, `d3d11.dll`, `d3d12.dll`, `dxgi.dll`), their unix halves
     (`atidxx64.so`, `d3d11.so`, `d3d12.so`, `dxgi.so`) and `lib/external/`. For each of the four DLLs:
     `pe_patch.py rename-import <dll> ntdll.dll d3dmu.dll`. Put `d3dmu.dll` beside them. Check that its
     `wine.inf` time equals `engine-1116-dxmt`'s.
  3. One controlled `wineboot -u` of `scratch-w11.app`'s prefix on `engine-1116-d3dm30`, so that Wine finds
     the new builtin DLL (C83 (3)).
  4. In that prefix, set `AeDebug`'s `Debugger` value to `winedbg --auto %ld %ld` (it is `false`, per C83's
     log), so that the fault prints registers, a backtrace and the module map, with no permission asked of
     macOS.
  5. Steam on `engine-1116-dxmt`; the game on `engine-1116-d3dm30` with `D3DMETAL=1 D3DMETAL_FORCE=1`, no
     sync variables (it is an 11.16 engine), and
     `WINEDEBUG=+macdrv,+seh,+module,err+all`. The table's wrappers each print a line when called
     (the built `macdrv_main.c`, `:690`, `:726`, `:737` to `:767`).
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

### M2. Route 1: `lldb` on the fault, if winedbg did not name it (James at the Studio)

- **Needs:** M1, and M1's winedbg output not being enough. `lldb` is on the Studio. Developer mode is off
  there (`DevToolsSecurity -status`, 2026-11-30) and System Integrity Protection is on: **the first attach
  asks for an administrator's password at the screen, which James gives.**
- **Steps:** start the game as in M1, either launched under `lldb` or caught with
  `process attach --waitfor`. Wine raises faults of its own in normal work; those first-chance faults are
  passed on, and the wanted one is the read of address 0. At it: the backtrace, the library that holds the
  address (`image lookup -a`), the registers, the instruction.
  `settings set platform.plugin.darwin.ignored-exceptions EXC_BAD_ACCESS` may be the way to pass Wine's own
  faults on; that it works here is not verified. If `lldb` cannot attach: `vmmap` of the live process just
  before the fault, to name the library at the fault's address.
- **Pass:** the faulting frame is named: a library and a function, and above it a D3DMetal or winemac frame.
- **Decides:** which of 1.3's three differences is the cause, or that it is another one. This is what C83
  asks for before its likely cause may be called proven.

### Who must be there

| Probe | James at the Studio | Why |
|---|---|---|
| M0a | no | reading five files |
| M0 | no; his word for the download | reading |
| S0 | yes | the Wine 10 clone's first Steam start (the microphone question); the autosave option; a save is looked at |
| V1 | yes | Wine Mono's question; Steam's first start on `engine-1116-dxmt`; the picture |
| V2 | yes | judged by looking |
| V3 | yes, for each first start and each load | he loads the colony and sets the view for both legs; the five minutes between need nobody |
| V4 | yes | as V1 and V2 |
| M1 | for the `wineboot -u` of step 3; the run itself in hours named under D11 | Wine may ask a question at the update; the rest is logs, and the script ends the run after a fixed time if nothing faults |
| M2 | yes | an administrator's password at the screen, and a crash to watch |

## 5. Decisions for James

| # | Question | Recommendation |
|---|---|---|
| D1 | Which route is probed first | Route 2, after the two reading probes M0a and M0 and after S0: it needs no compile, and its answer decides whether route 1's crash probes are worth running |
| D2 | A probe folder with two scratch wrappers in the Surviving Mars workspace, `<sm-workspace>/probe-d3d12/`, and its line in CLAUDE.md | Yes. The workspace already holds `probe-*` folders; a wrapper there is new for this game, as Workers & Resources' is for its own |
| D3 | The Wine 11 clone: a clone of the game's wrapper with its prefix updated to Wine 11, or, as the fallback V1 names, a clone of the wrapper of Cities: Skylines II with the game's folder cloned in (C83's way) | The game's wrapper first. **The fallback needs James's word of its own and its own conditions:** rule 4's gate and backup for 949230 as well, `appmanifest_949230.acf` moved out as well as 3215050's (otherwise that Steam pulls that game's cloud and may start an update of about 100 GB), both apps read in `cloud_log.txt`, and its own S0 before anything else runs in it |
| D4 | How the scratch wrappers are kept away from Steam Cloud | Rule 5 (the manifest moved out), proven by S0. If S0 shows an upload, the next thing to measure is the scratch Steam in offline mode. Switching Steam Cloud off for the game in the scratch Steam is **not used** until it is shown where Steam keeps that switch and that it does not roam with the account (1.8) |
| D5 | The one compile among the probes, the side DLL of M1 | Allow it when M1 is reached, by the archived line. It is 41 lines and a 4-line `.def`, already written, and its output goes nowhere but the probe folder |
| D6 | The CrossOver source archive (149 MB) for M0 | Fetch it first, independent of route 2. M0 starts nothing, and D9 and D12 wait on it |
| D7 | MoltenVK 1.4.2 (60 MB) for V4 | Fetch it only if V4 is reached |
| D8 | What "works" means for route 2 at V3 | James's word after seeing both legs. No threshold is proposed: nothing is measured yet |
| D9 | C83's wording | After M0 (and M0a): a new register row that keeps C83's measurements and replaces its likely cause with what 1.3 and the archive say; M1 and M2 add to it later if they run. This plan changes no ledger by itself |
| D10 | Is a shared wrapper for both games a goal of its own | Not decided here. Section 2 needs the answer only if route 2 is too slow |
| D11 | The hours in which an unattended probe may run | James names hours in which he will not play on either Mac. Outside them nothing runs unattended |
| D12 | #21's public text says "likely a winemac per-window layout mismatch" | Correct it after M0, with a comment that says what was read and from which file. Asked of James before it is posted |
| D13 | If route 2 passes: build it now, or park it until the arm64 plan's P1 | Parked. A pass changes nothing for players before P1 (section 2), today's stack works, and the result is written into #16 as an input to the arm64 plan's D5. Build it now only if leaving Wine 10 is wanted for itself |

**Answered 2026-11-30 (James: "They all make sense"): D1 to D13 as recommended. D11's hours are not named yet, so no probe that starts Wine runs unattended; M0a and M0 start nothing.**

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
MacBook, a copy of the wrapper kept from before its prefix is updated, and the saves' gate of rule 4 before
the real wrapper is touched.

## 7. Exit criteria for the investigation

1. M0a and M0 are done: 1.3 is confirmed or corrected against the installed D3DMetal and against
   CodeWeavers' own archive.
2. S0 has passed, positive control included, or D4 has been decided another way.
3. Route 2 has a verdict with its evidence: draws correctly or not (V1, V2, and V4 if reached), and two legs
   side by side (V3) if it draws. A finding that V1 calls "not a verdict on route 2" is not counted as one.
4. James has said which line of "What route 1 buys if route 2 works" applies, and has answered D13.
5. If route 1's crash probes ran: M1 or M2 names the faulting frame, or says why it could not.
6. One of four outcomes is written at the head of this file: a build plan for route 2 is to be drafted now;
   route 2 passed and is parked until P1; a build plan for route 1 is to be drafted; or neither, with what
   section 2 says that costs.
7. #21 has a comment with the outcome and the correction of D12, and #16 has a comment that gives the
   arm64 plan's D5 what route 2 showed (each asked of James first). C83's row is dealt with as D9 says.
8. The real wrapper's first start after the last probe signed in with no login and reported `current`, and
   the backup of rule 4 is still in place.
9. Both scratch wrappers, every probe engine, the unpacked archives and the two moved manifests are
   removed, or the keeping of each is recorded with its reason. `probe-d3d12/` keeps the outputs.

## 8. Risks

1. **The saves.** A scratch Steam that uploads a changed `account.dat` or an autosave, or a conflict left
   for the real wrapper. Held by rules 4 to 7, by S0 running before any game start, and by S0's positive
   control. S0 itself carries the exposure it measures, and says so.
2. **A second Steam by mistake.** Two Steams on the account swap one session, and the replaced one skips its
   upload. Held by rule 1: every prefix checked, James's word for the MacBook, named hours and a watching
   script for unattended runs. Three copies of one saved Steam sign-in on one Mac (the real wrapper and the
   two clones) are nothing new: the Studio's wrappers already share one. Whether Steam ever answers copies
   by asking for a new login is not known, and rule 7's "no login asked" is the only thing that would show
   it.
3. **A scratch wrapper taken for the real one, or opened as an app.** Held by its place outside
   `~/Applications`, the marker keys removed in S0, and rule 3.
4. **A prefix taken back to an older Wine.** Held by rule 12 and the second clone.
5. **A prefix update that hangs.** A `wineboot -u` that never finishes holds `wine.inf` open and blocks
   Steam's sign-in (`cities-skylines-2/GOTCHAS.md:594`, `:1137`). It is in a clone; the clone is deleted and
   made again.
6. **A wrong verdict on route 2 from something that is not route 2.** Steam on the wrong engine, the prefix
   update, Wine's dxgi factory, or this winemac's untried Vulkan surface. V1 names each as its own branch.
7. **A wrong verdict from old pieces.** vkd3d 2.0 stops at shader model 6.0. A failure for that reason is a
   verdict on 2.0, and only a Wine 11.23 build could differ.
8. **A speed number that misleads.** Vsync, a window in front, a Screen Sharing viewer (C89), or a counter
   that does not draw over MoltenVK. V3 names them.
9. **1.3 rests on a mirror, and on 26.3.0,** until M0. M0a and M0 run before S0, in either order, for that
   reason.
10. **A pass read as more than it is.** Route 2 passing under Rosetta is not an arm64 route yet (section 2).
11. **Disk.** Two clones and four engine clones cost little until they diverge; a prefix update and two
    shader caches do diverge. 199 GB were free on 2026-11-30.
12. **Time spent on route 1 for a stack that ends with Rosetta.** Held by the order in section 2.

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

### Second-pass re-check (2026-12-05, against `1a1a486`): findings of two lenses, not folded yet

Lens A (are the inputs still there and true) and lens C (builder simulation of S0 and V1), both on Opus 5.5,
read only. The coordinator confirmed the blocker (`build-1116-unify`, `build-1116` and `dxmt-v080` are absent from
the Cities: Skylines II workspace) and the click-helper finding (`launch-relaunched.sh:574-578` runs
`tools/frame-fix.exe --watch` beside the game; this plan does not name it). The third lens (saves and Steam Cloud,
in the light of `docs/plans/long-game-updates.md` 8.3 finding 3: an ordinary start and quit uploaded seven autosaves
whose bytes had not changed) and the fold wait for Fable. Until the fold, the text above is as of pass 1b.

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
  the game's wrapper: `dxgi.dll` 20, `d3d11.dll` 4): `dxgi.dll` 1,868,043 B, `d3d11.dll` 4,597,174, `d3d10.dll`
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
  in the repo (re-derive from M0's CrossOver source if D5 takes that route); `probe-d3d12/m0/dl` (142 MB) and `m0/x`
  are kept with no reason recorded: name a reason or offer them for the Trash.
- **Unchanged:** the game's wrapper and engine, game build 25579348, the 11.16 engine in the Cities: Skylines II
  wrapper (`d3d12.dll` 742,528), C89, C92, M0a and M0's results, the 11.23 and vkd3d 2.2 facts; the clone volume
  and 209 GB free; the two wrappers' `libgnutls` and `libfreetype` are byte-identical.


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
wrappers' engines. Repo line numbers were read at `00b289d` and hold at `9124ad1`.

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-30 | 1 | platform facts; correctness with probe-builder; safety, architecture and decisions | three agents; the coordinator verified both blockers and the disputed points | Fable | `71fb210` | build-ready-with-fixes; folded the same day |
| 2026-11-30 | 1b, a fitted re-check of the fold | the fold's edits against the code and this Mac | one agent; the coordinator verified item 1 | Fable | `9124ad1` | build-ready-with-fixes; folded the same day |
| 2026-12-05 | 2, a fitted re-check before S0 (started) | inputs still there; builder simulation of S0 and V1; saves and Steam Cloud safety | the first two on Opus 5.5, because the account's Fable limit was reached the same day (it resets 2026-12-09); the safety lens and the fold wait for Fable (James, 2026-12-05: "Opus now, split") | Opus 5.5, then Fable | `1a1a486` | lenses A and C: S0 build-ready-with-fixes, V1 needs-rework; recorded in "Second-pass re-check", not folded; the safety lens and the fold pending |
