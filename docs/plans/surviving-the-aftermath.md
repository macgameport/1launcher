# Surviving the Aftermath, the next game: what it will need

**Status: investigation, drafted 2026-11-29 on James's word ("we should add this too ... since i already own
it"; then "investigate STA here"). Not checked, and not a plan to build from. The first probes ran the same evening, on James's
"Go ahead", unattended and with the Studio's screen locked (section 4a). What followed it: the plan
`docs/plans/surviving-the-aftermath-install.md`, built on `main` by 2026-12-23 (tracking issue #36); the game is
not released, and no live step of that plan has been run.** It gathers what is known and
what must be measured first. **Sections 1 to 4 were written before anything of the game was started, downloaded or installed:** every line
in them was read from Steam's store, from Steam's own cache on this Mac, from a public list of file names, from
this repository, or from other people's reports, and says which. The plan to build comes after the probes in
section 4, and it is checked before any code. **Order: this game is next** (James, 2026-12-22, asked what comes next:
"Surviving the aftermath"), before Workers & Resources: Soviet Republic (`docs/plans/workers-and-resources.md`), which
the order of 2026-11-25 and 2026-11-29 had first. Most of the probes ran that evening (section 4d).

## 1. What is known

**From the store (official), read 2026-11-29 through the Steam store API
(`https://store.steampowered.com/api/appdetails?appids=684450`):**
- Steam app ID **684450**. Developer Iceflake Studios, publisher Paradox Interactive, the publisher of both
  games already here. Released on Steam 2021-11-16.
- Windows only: no macOS build, no Linux build.
- 64-bit Windows 10. DirectX 11, minimum and recommended alike. Storage 4 GB. RAM 4 GB minimum, 8 GB
  recommended.
- Single-player, Steam Achievements, Steam Cloud, partial controller support. The record carries no notice of
  third-party DRM and none of an outside account.
- Five DLC on sale: Ultimate Colony (1766280), New Alliances (1803780), Forgotten Tracks (1803781), Rebirth
  (1803782) and Shattered Hope (2146190).

**From this Mac, read 2026-11-29 from Steam's own cache in the wrappers** (`appcache/appinfo.vdf` and
`appcache/packageinfo.vdf` under each wrapper's Steam; nothing was started):
- **The account owns it.** `launcher-window --owned 684450 <packageinfo.vdf>` answers `owned` for all three
  wrappers in `~/Applications` and for both probe wrappers of Workers & Resources.
- **It is installed nowhere:** no wrapper's `steamapps` holds a manifest of 684450.
- **The install folder is `Surviving the Aftermath`.**
- **Steam knows one way to start it, and it is the Paradox launcher.** The record's only launch entry is
  `launcher/Paradox Launcher.exe`, described "with Launcher". Cities: Skylines II's record names `Cities2.exe`
  ("No launcher") as well, and Surviving Mars's names `Mars.exe` alone.
- **One depot of the game, 684451:** 3.56 GB on disk, 1.87 GB to download. Two more come from Steam's common
  redistributables (app 228980, depots 228988 and 228990, which this cache does not name).
- **The public build is 20299819, built 2025-10-08.**
- **Steam Cloud keeps `*.save` files** from `Documents/Paradox Interactive/Surviving the Aftermath/SaveGames`,
  up to 1,000 files and 100 MB.
- **Valve's test for the Steam Deck (2022-05-25, build 7702590) says "playable", not "verified".** The two
  marks against it are "launcher interaction issues" and a text field that does not bring up the keyboard. Its
  marks for the controller, the legibility of the text and the frame rate are good.
- The record marks a Steam Workshop for the app.

**From the public list of file names of the GOG build** (GOG's depot manifest of build 59221489557525327,
published 2025-12-05, version "1.25.0.2775 gog unity hotfix"; 338 files, 3.48 GB; read 2026-11-29 at
`https://gog-cdn-fastly.gog.com/content-system/v2/meta/e0/bf/e0bf62613b9815e527abd25813017446`, names only, no
file fetched). **It is the GOG build's list, not the Steam build's**, which was not read; the two are close in
size and the list holds Steam's files too.
- **The engine is Unity, with Mono.** `UnityPlayer.dll`, `MonoBleedingEdge/`, and
  `Aftermath64_Data/Managed/` with `mscorlib.dll`; no `GameAssembly.dll`, so not IL2CPP. The Unity version is
  not known.
- **The game's own program is `Aftermath64.exe`**, in the root of the folder, beside `dowser.exe`,
  `launcher-settings.json`, `launcher-assets/` and a `steam_appid.txt`.
- **The launcher is Paradox's second launcher, the same kind Cities: Skylines II ships:**
  `launcher/Paradox Launcher.exe` (Electron, 226 MB) with `cpatch.exe`.
- **The game's code** is `GameMain.dll`, `GameShared.dll` and twenty-four `IceEngine.*.dll`. Beside them:
  `Paradox.dll`, `Steamworks.NET.dll`, `Epic.dll`, `Jint.dll` (a JavaScript interpreter), `Newtonsoft.Json.dll`,
  and fifteen `TwitchLib.*.dll`.
- **None of the libraries Cities: Skylines II is patched in is there:** no `PDX.SDK.dll`, no `Colossal.*.dll`,
  no cohtml. The interface is Unity's own (`UnityEngine.UI.dll`).
- **Native libraries:** `steam_api64.dll`, `EOSSDK-Win64-Shipping.dll` (Epic Online Services), `Galaxy64.dll`,
  `fmodstudio.dll` (sound is FMOD Studio, with `.bank` files), `resonanceaudio.dll`, `gvraudio.dll` and
  `Rewired_DirectInput.dll` (input is Rewired).
- **Three videos play at the menu:** `StreamingAssets/Videos/Menu_Intro.mp4`, `Menu_Entry.mp4` and
  `Menu_Background.mp4`, with `UnityEngine.VideoModule.dll` in the build. Their codec is not known.

**Steam's news for the app** (`https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=684450`, read
2026-11-29): the last update is "Unity engine update!" of 2025-10-13, a hotfix for a security fault in Unity.
The last content before it is the Rebirth DLC, 2023-03-16. **So the game has had no content update since
March 2023**, and no end of development was announced where this was read.

**Community, unverified.** Gathered 2026-11-29 by a research agent of this session, which read each page
named; only the ProtonDB summary was read a second time here.
- **ProtonDB rates it gold** (63 reports, best report platinum;
  `https://www.protondb.com/api/v1/reports/summaries/684450.json`). Under Proton:
  - **The launcher is the fault most reports name.** Many of four to six years ago say the game installs and
    does not open, and one says "The problem is Paradox's launcher".
  - **The fix named is to start `Aftermath64.exe` in the launcher's place**, by a launch option or a batch
    file (ProtonDB; gamepretty.com, 2021-02-02, which adds that Steam's overlay then does not work). Others
    named: an empty `paradoxplaza.txt` in the game folder, and `dotnet40`.
  - **The menu's video:** "color bars instead of expected background" and a missing codec, about five years
    ago.
  - One report of crackling sound (Proton 9.0-4). Several complaints of slowness, laid at the game.
  - Reports on Proton 8 to 10 mostly say it works as installed.
- **PCGamingWiki** (wikitext through the wiki's API; the page itself refused automated reading): Unity; FMOD;
  the game "can be launched directly from the Aftermath64.exe" (said of the Epic copy, 2023-11-16); Steam, GOG
  and Epic copies all listed as DRM-free. Its table of Direct3D versions is empty.
- **Mods:** a Steam Workshop exists for the game. An older route (Steam guide, 2020-10-24) puts `.mod` files
  from Paradox Mods into `Documents\Paradox Interactive\Surviving the Aftermath\Mods`, switched on in the game.
  An argument `-noWorkshop` is named in the 2021 guide.
- **Mac reports: one.** Whisky on an M1 MacBook Air, 2024-01-05: "Seems to work fine on macOS via Whisky"
  (Steam forum). CodeWeavers has a page for the game, which refused automated reading. AppleGamingWiki has no
  page. Nothing is reported for DXMT, for D3DMetal 3.0 or for plain Wine.
- **No native macOS or Linux build** is known, on any store, at any time.
- **Not found:** whether a Paradox account is needed to play; whether the Steam build is wrapped with Steam's
  DRM; whether the build holds a D3D12 or Vulkan path beside D3D11; the Unity version.
- SteamDB, CodeWeavers, Nexus and PCGamingWiki's page refused automated reading. CodeWeavers' page is worth
  opening in a browser before the probes.

## 2. What the repo asks of a new game

The same as of Workers & Resources: section 2 of `docs/plans/workers-and-resources.md` holds for this game
word for word, and the shared code it was measured against has not changed since (no commit in `common/` or
in either game's `scripts/` after `d2bbf84`). With this game's values:

- **The folder:** a plain name, for example `surviving-the-aftermath/`.
- **The installer's settings:** `GAME_APPID=684450`; `GAME_DIR="Surviving the Aftermath"` (from Steam's
  cache); `GAME_EXE="Aftermath64.exe"` (from the GOG list: to be confirmed on the Steam build). `NEED_GB` is
  small: the game is 3.6 GB.
- **`common/games.tsv`**, **`common/wrappers.sh`** (`l1w_row`, `l1w_games`) and **`common/paths.sh`**: one
  entry each, and the row goes on `main` only when the installer works.
- **The window needs nothing new.** By its rule for a game that is not set up (`initials` in
  `common/launcher-window.swift`, read, not run) the grey tile would say "ST". Surviving Mars's says "SM".

## 3. The shape most likely, to be confirmed by the probes

**It sits between the two games already here.**
- **Like Cities: Skylines II in how it starts.** Steam's own entry is the Paradox launcher, and on this
  project's engines that launcher starts and then cannot start a game (`cities-skylines-2/GOTCHAS.md`, "Steam
  Play button / Paradox Launcher", 2026-08-24). Cities: Skylines II's launcher goes round it: Steam up and
  signed in, then the game's own program started directly, with `steam_appid.txt` and `SteamAppId` set. Every
  outside report of this game points the same way.
- **Like Surviving Mars in weight, if no patch is needed.** Cities: Skylines II carries ten patch scripts,
  and every one is for a library this game does not have, or for `mscorlib.dll` on a path those libraries
  take. This game has its own file code (`IceEngine.Storage.*.dll`) on the same Mono. Whether Wine's faults
  that those patches answer show here is not known, and only a start will say.

**The engine is open.** The game asks for DirectX 11, so both of the project's engines are candidates: Wine 11
with DXMT (Cities: Skylines II's) and Wine 10 with D3DMetal 3.0 (Surviving Mars's). The first probe starts
it on both, as Workers & Resources's did.

**An old, finished game is a good third or fourth.** One depot, 3.6 GB, and no content update since 2023:
what is measured once is likely to stay true.

## 4. Probes before a plan (each on James's word, on the Studio)

Each runs in a scratch wrapper in the game's workspace, with nothing of the three real wrappers touched, as
Workers & Resources's did. One Steam on the account at a time. The two probe wrappers of Workers & Resources
could serve: by that document both hold one engine each and the same signed-in Steam. A workspace folder for this game needs James's
say-so and a line in `CLAUDE.md` first.

- **AP1. Start on each engine, past the launcher.** Install the game in the scratch wrapper's Steam (1.9 GB),
  then start `Aftermath64.exe` directly on Wine 11 + DXMT and on Wine 10 + D3DMetal 3.0, with that wrapper's
  Steam running and `SteamAppId=684450`. Pass: the main menu is reached and a new colony starts. Record:
  - the files in the game folder, against the GOG list of section 1;
  - the Unity version (the head of `Player.log`);
  - which Direct3D the game's log names;
  - the Wine and engine log lines on a failure;
  - the seconds to the menu.
- **AP2. The menu's videos.** Do the intro and the menu's background play, show colour bars, or stop the
  start? If they fail, try the game with the videos moved aside, and record what Wine's log says of the codec.
- **AP3. The launcher itself, once.** Start `launcher/Paradox Launcher.exe` on each engine and press Play.
  This says whether the guide can offer Steam's own Play button at all. Expected from Cities: Skylines II: no.
- **AP4. Steam and accounts.** Does the game start with Steam not running? Does it ask for a Paradox account,
  and does it play without one? Does a save reach Steam Cloud on exit? This says which waits the launcher needs
  (Cities: Skylines II and Surviving Mars both wait 15 s after a fresh sign-in).
- **AP5. Saving and settings.** Save, quit, start, load; change a setting and see that it is kept. This is
  where Cities: Skylines II's faults showed (an error box at each start, settings back at their defaults).
- **AP6. Sound.** Music and effects at the menu and in a colony, heard at the Studio itself: Screen Sharing
  carries no sound.
- **AP7. A first number.** The frame rate in a grown colony at the Studio's resolution, as a reference only.

## 4a. What the first probes found (2026-11-29, the Studio, on James's "Go ahead"; outputs in `sta-ap/` of Workers & Resources's workspace)

**Run unattended.** The Studio's screen was locked, so no window could be captured or clicked: everything
below is read from logs, processes and Windows window lists (`win-resize-driver.exe list`), and nothing was
seen. **So AP1 has not passed:** that needs a person to see the menu and start a colony.

**Where.** The two probe wrappers of Workers & Resources (section 4): the game was installed in
`probe-wr-d3dm30.app` and given to `probe-wr-dxmt.app` as an APFS clone. Nothing of the three real wrappers
was touched. One Steam at a time; each was stopped with `steam.exe -shutdown`, which this time worked in both.

**The install (AP1).** Queued by writing an `appmanifest_684450.acf` with `StateFlags` 1026, which the
probe's Steam took up at its start with no click: 1.87 GB in about 80 s, build **20299819**, version
**1.25.0.2775** (`version.txt`, the same as the GOG list), 340 files, 3.3 GB on disk. Depots 684451 and
1436890; a folder `DLC/dlc01_founders_pack`. `GAME_DIR` "Surviving the Aftermath" and `GAME_EXE`
`Aftermath64.exe` are confirmed on the Steam build. **Unity 2020.3.14f1** (`Player.log`, and the strings of
`UnityPlayer.dll`), with Mono.

**Both probe Steams showed "Sign in to Steam".** WP1's saved sign-in is no longer taken in either. Steam
still gave the game what it needed to say "Starting the game on platform Steam". Signing in again is James's
step, and AP4's cloud check needs it.

**The starts.** `Aftermath64.exe` directly, that wrapper's Steam running, `SteamAppId=684450`
(`bin/sta-boot.sh`). Each was ended by a `WM_CLOSE` to its window, and each exited within 2 s.

| Engine | The game's log | The menu's videos | Load at the menu |
|---|---|---|---|
| Wine 10 + D3DMetal 3.0 | Direct3D 11.0 [level 11.1], renderer "AMD Compatibility Mode"; Steam, FMOD, Rewired and telemetry come up; an `ArgumentNullException` in `IceEngine.ScreenManager.ProcessShowPopup` (a popup that could not be shown), each with "Uploading Crash Report" | **fail.** `WindowsVideoMedia error 0x80004002` / `0xc00d36bb` for all three, and Unity tries again without end: **64,414 error lines and 17.6 MB of `Player.log` in about 2.5 minutes** | 185 % CPU, 3.3 GB |
| Wine 11 + DXMT v0.80 | Direct3D 11.0 [level 11.1], renderer "Apple M5 Max"; the same systems come up; **no exception, no crash report** | **no error from Unity**; Wine's GStreamer decodes (two `gst_video_info_from_caps` assertions in Wine's log). Whether the picture plays was not seen | 162 % CPU, 1.8 GB; `Player.log` 76 KB after a minute |

**AP2, the videos moved aside (D3DMetal).** No cure: Unity then retries the missing `Menu_Background.mp4`
about 12,700 times a minute ("received empty file") and the log grows 5.7 MB a minute. **On D3DMetal the menu
fills the disk with log**, at 5 to 7 MB a minute, for as long as it is open. Wine 10 there has no GStreamer
(WP1 saw the same as "GStreamer doesn't support WMA decoding"). A fix on that engine would mean videos Wine
can decode, or none Unity looks for; neither was tried.

**AP4 in part: no Steam running (DXMT).** The game starts, and does not start Steam: `SteamAPI_Init() failed.
Not running in Steam.`, then "Starting the game on platform None", and **"Unhandled platform None!" from its
`ExternalContentManager`, which finds no DLC**. So the launcher must start Steam first and wait, as both games'
launchers here do. Whether a Paradox account is asked for, and whether a save reaches Steam Cloud, is not
answered.

**AP3 in part: the Paradox launcher (DXMT, no Steam).** It starts (four processes) and opens a window,
"Surviving the Aftermath", 1280×670. Its log says DLC verification failed ("SteamDlcAdapter: Cannot load
Dlc"), which is expected with no Steam. Play was not pressed. It closed on `WM_CLOSE`.

**So far the engine leans to DXMT,** on the video loop alone. It is a log reading, not a judgement of the
picture.

**Steam is signed in, in both probe wrappers (2026-12-03).** James signed in once in each, with "Remember
me". Each Steam was then stopped with `steam.exe -shutdown` and started again: each signed in by itself, with
no prompt (the D3DMetal one after about 10 s), and each stopped again in 2 to 3 s with no crash marker. So
AP3 and AP4 can now run with Steam up, without a person to sign in.

**Still to do, with a person at the Studio:**
- AP1's pass: the menu seen on each engine, and a new colony started;
- AP2: whether the videos play on DXMT;
- AP3: Play pressed in the launcher, with Steam signed in;
- AP4: a Paradox account, and a save in Steam Cloud;
- AP5, AP6 (sound, heard in the room), AP7.

## 4b. Read from the installed files (2026-12-22; nothing was started)

- **The saves would go into iCloud as well as Steam Cloud.** The game writes to
  `Documents/Paradox Interactive/Surviving the Aftermath`, and in both probe wrappers `Documents` is a link to the
  Mac's own Documents folder. On the Studio that folder is kept in iCloud Drive, and the first probes' `settings.ini`, `SaveGames` and
  `launcher-v2.sqlite` are there now. So two services would carry the same saves between two Macs, and iCloud is known
  here to leave an older copy with a " 2" in its name after a quick rewrite. The two games already here keep their
  saves elsewhere, so neither has answered this. The likely answer is a `Documents` folder inside the game's own
  wrapper; the plan decides it.
- **The DLC:** the account owns the game and the Founder's Pack (1436890), and none of the five on sale
  (`launcher-window --owned`, on two wrappers' caches, the newer of 2026-12-19). The install takes the Founder's Pack.
- **The menu's three videos are H.264, 1920 x 1080**, 38, 6 and 15 s long (`avmediainfo`). That is a common codec, so
  the failure on D3DMetal is Wine's missing decoder there (4a), not an odd file.
- **A Paradox account:** the game's code has windows to log in, create and link one (`ParadoxWindow`,
  `LoginParadoxAccountWindow` in `GameMain.dll`), and the logs of the first starts name no account. Whether it insists
  is still to be seen.
- **CodeWeavers' page** refuses automated reading (HTTP 403, tried again this day).

## 4c. The next probes, in one sitting at the Studio (proposed 2026-12-22, each on James's word)

On Wine 11 + DXMT only, in `probe-wr-dxmt.app`. D3DMetal is tried again only if DXMT fails, because of its video loop
(4a). Steam is closed on the MacBook first: one Steam on the account at a time. The session starts Steam and the game
and reads the logs; James looks, listens and plays.

| Step | James | The session | Answers |
|---|---|---|---|
| 1 | says whether the intro and the menu's background play, and whether there is sound | starts Steam, then `Aftermath64.exe`; times the menu | AP1, AP2, AP6 |
| 2 | says whether a Paradox account is asked for, and declines | reads `Player.log` | AP4 |
| 3 | starts a new colony, plays a few minutes, changes one setting, saves, quits | reads the frame rate, the save on disk and Steam's cloud log | AP1's pass, AP4, AP7 in part |
| 4 | loads the save, checks the setting is kept | compares the files | AP5 |
| 5 | presses Play in the Paradox launcher | starts the launcher | AP3 |

Stop at a crash, a save that does not load, or a wrong picture: that is then the finding. AP7's grown colony waits for
a save that is large enough. Afterwards the session closes the game and Steam and says what stays in Documents.

## 4d. What the sitting found (2026-12-22, the Studio, James at it; outputs in `sta-ap/sitting-20261222/`)

Wine 11.0 + DXMT v0.80, `probe-wr-dxmt.app`, that wrapper's Steam signed in by itself in 29 s. Five starts.

| Probe | Result | From |
|---|---|---|
| AP1, start | **passed on DXMT:** the menu about a minute after the start, the intro included; a new colony played for about ten minutes | James; the log, with no exception |
| AP2, videos | black on the stock engine; **they play with one byte of Wine changed** (below) | James: "still no intro video", then "video is workgin" (sic) |
| AP3, the launcher | **Play works, against what section 4 expected:** `launcher/Paradox Launcher.exe` draws its window, finds the Founder's Pack with Steam up, starts `Aftermath64.exe` and closes itself; the game came up on platform Steam, with no video error. It was started directly, not by Steam's own Play button | James: "Game started"; the processes, the log |
| AP4, account | none asked for: "Paradox Account" is an entry in the menu, and `settings.ini` says `IsAccountLinked=False` | captures, the file |
| AP4, Steam Cloud | both saves uploaded within 12 s of the game's end ("Upload complete, result OK"), and the changed one again after the second start | Steam's `cloud_log.txt` |
| AP5 | **passed:** the colony loaded, and the setting James changed was kept (he did not say which) | James: "Both back" |
| AP6 | sound works; it follows the Mac's default output, here the Mac Studio's own speaker | James; the Mac's sound settings |
| AP7 | not measured | |

**Why the videos were black: Wine's source reader, not DXMT and not the game.** The game's log said "Got null handle
from IDXGIResource::GetSharedHandle." about 30 times a second.
- *Measured* (trace of `mfplat`, third start): Unity asks for shareable textures (`MF_SA_D3D11_SHARED_WITHOUT_MUTEX`)
  on the output of the video processor, and those textures are made so. Wine's source reader then copies every frame
  into textures of an allocator of its own and hands those to Unity.
- *Read* (`dlls/mfreadwrite/reader.c`): that allocator takes the flag only from the reader's own attributes
  (`source_reader_create_sample_allocator_attributes`), where Unity had not set it. DXMT v0.80
  (`d3d11_texture_device.cpp:264`) answers a request for the handle of an unshared texture with success and no handle.
  The code is the same in Wine 11.0, 11.16, 11.23 and `master` of this day.
- *The test* (fourth start): in the probe wrapper's `mfreadwrite.dll` one byte was changed, at file offset `0x2c48`,
  `00` to `01`, so that the flag starts as set. The intro and the menu's background play, in the right colours, and
  the log holds no such line. The original is beside it as `mfreadwrite.dll.stock-sta` (sha256 `7a12ec06…54f20e4`).
- *Not known:* whether Windows copies there at all, and so what the right fix in Wine is; whether the change harms
  another game's videos (it is only in the probe wrapper).
- *Read 2027-01-01, for the report to Wine (the install plan's HD8):* Wine's tracker has the fault as bug 59432
  (a Unity game on macOS with DXMT, opened 2026-02-20). A commit in Valve's Wine tree, `164af86dd770` of
  2024-03-04 ("mfreadwrite/reader: Rely on the video processor sample allocator"), removes the reader's own
  allocator and the copy; Wine's `master` of 2027-01-01 (`4b6832c74120`) still has both. So one answer to "what
  is the right fix" exists outside Wine, written by a CodeWeavers developer. What Windows does is still not
  known. The comment, posted on bug 59432 the same day: `surviving-the-aftermath/docs/wine-bug-59432-comment.md`.

**For the plan:** the engine is DXMT. The game needs no change to its own files so far, and one change to a file of
Wine in its wrapper. How an installer carries that is a decision for the plan; issue #30's `ntdll.dll` change is the
nearest precedent.

**Left:** AP7 (a number), Steam's own Play button, a mod (James asked which to add; Mega Maintenance Depot, 3727107418,
was suggested, and none has been tried), and a long session.

## 5. Open risks, most serious first

1. **Saving, loading and settings under Wine.** *Passed 2026-12-22 on a small colony (4d).* Mono's file code met real faults in Cities: Skylines II. If
   they show here, the answer is a patch to the game's files, which is this project's heaviest kind of work.
2. **The menu's videos.** *On DXMT the cause is found and a one-byte change to Wine cures it (4d).* Three MP4 files at the first screen, and old reports of colour bars under Proton.
   Measured 2026-11-29 (4a): on Wine 10 + D3DMetal they fail and Unity retries them without end, writing 5 to 7 MB
   of log a minute; on Wine 11 + DXMT, Unity reports no error.
3. **The launcher cannot be used.** *It can (4d): Play in it starts the game.* Not serious if the direct start works, which every report says. It does
   mean Steam's own Play button would not start the game, and the guide must say so.
4. **A Paradox account.** *Not asked for (4d).* If the game insists on a sign-in, that goes through code that has not been seen
   under Wine here (`Paradox.dll`).
5. **Rosetta.** The game is a 64-bit Intel program, as both games here are.
6. **Two services carry the saves** where Documents is kept in iCloud Drive (4b).
7. **Updates are not a risk:** one hotfix since March 2023.

## 6. Questions for James

- **One wrapper per engine, not per game** (James, 2026-11-30: fold it into this game's plan). A game on the
  same Wine and engine as a game already here might live in that game's wrapper and use its Steam, so the
  Mac runs fewer Steams. The plan weighs it and says yes or no. Against it, already on record: a Steam left
  running for one game updated Cities: Skylines II in the same prefix and overwrote its patched files
  (`cities-skylines-2/GOTCHAS.md`, 2026-11-02), and a prefix's settings are shared by every game in it. Games
  on different engines cannot share one (`cities-skylines-2/EXPERIMENTS.md` C83, and
  `surviving-mars-relaunched/docs/plans/one-wrapper-per-game.md`). Nothing about it is measured.

- **When.** Answered 2026-12-22: next. Section 4c's sitting ran the same evening (4d).
- **The folder's name.** `surviving-the-aftermath` is suggested. The name is a label: the published address is
  the Steam ID.
- **The DLC.** Answered 2026-12-22 (4b): the account owns none of the five.
- **CodeWeavers' page** for the game, opened in a browser: what it says of CrossOver on a Mac.
