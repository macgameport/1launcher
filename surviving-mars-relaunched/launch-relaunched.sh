#!/bin/bash
# launch-relaunched.sh -- Surviving Mars: Relaunched (Windows, Steam app 3215050) on macOS.
#
# The game is DirectX 12 only (Mars.exe loads d3d12.dll, exports D3D12SDKVersion 618, no D3D11 or
# Vulkan path), so it needs D3DMetal: DXMT is D3D11-only. It has its own wrapper in ~/Applications, found
# by common/wrappers.sh whatever its name (docs/plans/one-wrapper-per-game.md, built 2026-11-07 by
# tools/split-wrapper.sh): an APFS clone of the Kegworks/Sikarugir "Steambuild Metal" wrapper S734M
# (Wine 10; first menu 2026-10-31) with Cities: Skylines II stripped out, the game in its own Steam
# library, and D3DMetal 3.0 from CrossOver 26 in its wine/ (tools/make-engine.sh --install; the 2.1
# original is wine.d3dm21-BAK). Under 2.1 any landscaping project (RC Dozer: Flatten, Ramp, ...) turned
# the whole map black, and a save holding one stayed black on every load; 3.0 renders it. The launcher
# refuses to start on 2.1. SM_WRAPPER=<.app> picks another wrapper; SM_ENGINE=<wine dir> another engine
# (default: the wrapper's own wine/); SM_STEAM_ENGINE=<wine dir> runs Steam on a different engine of the
# same Wine build. Buying and DLC browsing: the cs2 project's S734M.app, its Windows Steam (licences are
# account-level). Never run two Steams on this account at once: the second replaces the first's
# session, and the replaced Steam skips the cloud upload at exit (MacBook, 2026-11-01). The lock below
# covers launches in this wrapper only.
#
# Recipe (from the Cities: Skylines II launcher): Steam up and freshly logged in IN THIS PREFIX -> licence wait ->
# cloud sign-in sync -> game-update check -> Mars.exe directly with steam_appid.txt, plus
# tools/frame-fix.exe watching its window -> on exit, wait for the cloud upload, steam.exe -shutdown.
# NEVER kill -9 Steam (0-byte .crash marker breaks the next start).
#
# Measured on the MacBook (M3 Max, macOS 27.2), 2026-11-01:
#   - DLC: Interplanetary Codex (thomas.fpk) and Feeding the Future (norman.fpk) load. Prime Mission is
#     the expansion pass, a licence with no depot of its own; its next pack (Machine Utopia) is unreleased.
#   - Mods: the in-game Mod Manager (Paradox Mods) works; installs land in this wrapper's prefix,
#     AppData/Roaming/Surviving Mars Relaunched/PdxMods. Steam Workshop subscriptions are untested here.
#   - Load: the game process uses 2.2-2.7 cores with no frame cap saved; set VSync or a frame limit in
#     Options > Video if the Mac runs hot (not yet re-measured with a cap).
# On another Mac: INSTALL.md beside this file in the repository; the installer does all of it, and puts
# a copy of this file where the game's app keeps it. Mods are per prefix (re-install them in the Mod
# Manager, and open it once after a new install before loading a save); saves travel by Steam Cloud, below.
#
# Steam Cloud, measured on the Studio 2026-11-02 from Steam's logs/cloud_log.txt:
#   - Steam's Auto-Cloud carries Saved Games/Surviving Mars Relaunched/<SteamID64>/* (saves plus
#     account.dat, the game's settings) and uploads it when the game exits. The Paradox account only
#     shows up handling mods.
#   - Steam asks "keep local or cloud?" only when IT launches the game. This launcher starts Mars.exe
#     itself, so a conflict blocks every upload without a word: on 2026-11-01 account.dat differed from
#     the MacBook's copy and six exits uploaded nothing. The launcher waits for the result and alerts.
#   - Pull before play. Steam syncs a game's cloud saves at sign-in only when the game is installed in
#     it (MacBook 2026-11-02: installed, a cloud save missing here arrived within 3 s of sign-in; not
#     installed, nothing in 2.5 min). The game is installed in this wrapper's Steam, so it pulls at
#     sign-in; the launcher waits for that sync and refuses on a conflict. Until 2026-11-07 the game
#     lived in the storefront wrapper and was registered here by a symlink plus a manifest copy.
#   - To clear a conflict, with the game and this wrapper's Steam closed: back up
#     Saved Games/Surviving Mars Relaunched/<SteamID64>/ and Steam's userdata/<id>/3215050/, delete the
#     files Steam named as conflicting and userdata/<id>/3215050/remotecache.vdf, then launch: Steam pulls
#     the cloud's copy at sign-in. Saves only on this Mac stay and upload at the next exit. Measured
#     2026-11-07 (Studio, one save deleted, the rest identical to the cloud's): without the cache Steam
#     counted this Mac as change 0 and downloaded all 10 cloud files in 22 s, no conflict, the deleted
#     save back byte-identical. What it does with a local file that DIFFERS from the cloud's, with no
#     cache, is unmeasured -- hence deleting the conflicting files as well.
#   - Steam's -shutdown cancels an exit upload still in flight ("Upload Timeout", "Job Canceled"): a
#     31.8 MB save lost its upload 24 s in (MacBook, 2026-11-01). Hence the wait below.
#
# SM_QUIET=1 -> alert dialogs, and the app's progress window or notifications, instead of terminal output.
# SM_PANEL=1 -> set by the app's shim when its progress window is up: a start-up step then posts no notification.
# SM_LICENCE_WAIT=<s> -> seconds to wait after sign-in (default 15; Cities: Skylines II's is 15 too since 2026-11-10, measured).
#   Measured 2026-11-08 (tools/licence-wait-probe.sh, 5 runs each at 30 s and 15 s): 10/10 clean, Steam
#   initialised and both DLCs owned every time, so the race cs2 hit does not show here. Menu at sign-in
#   + 39 s (15), + 54 s (30), + 57 or + 68 s (45). The game sometimes stalls a fixed 13.5 s before
#   "Account storage loaded" (10/10 of those runs, 7 of 23 at 45 s); cause not identified, README.
# SM_UPDATE=ask|apply|skip -> what to do when Steam has a game update waiting (default ask; see 2b).
# SM_UPDATE_POLL, SM_UPDATE_TICK, SM_UPDATE_STALL, SM_UPDATE_TIMEOUT, SM_UPDATE_ASK_SECS -> the update's wait, in
#   seconds (default 10, 60, 3600, 86400 and 120): between reads, between "so far" lines, with nothing moving before
#   it stops, in all (0 = no limit), and for an answer to the question. A value that is not a plain number of at
#   most 9 digits, or is 0 where 0 has no meaning, gives the default (docs/plans/long-game-updates.md, 4.0).
# L1_SIGNIN_SECS=<s> -> how long to wait for Steam's sign-in, 0 to 999 (default 600: a question from macOS can
#   hold it; within that time a Steam that leaves is started again, at most twice; tools/licence-wait-probe.sh
#   sets 120).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
SM_STATE="${SM_STATE:-$HOME/Library/Application Support/1launcher/surviving-mars-relaunched}"
# APP is the wrapper whose prefix, Steam and game this is.
WRAPPER_APPID=3215050; WRAPPER_VAR=SM_WRAPPER; WRAPPER_GAMEDIR=.   # this launcher's own: its game, and in the repo, its game's folder
# >>> find-wrapper (the same in both launchers: common/test-launcher-parity.sh compares the copies)
# common/wrappers.sh finds the wrapper by its marker, whatever its name (docs/plans/wrapper-names.md, 3.2).
# A deployed launcher reads the copy setup put beside it, and nothing else; the repo's own copy, whose game
# folder holds scripts/setup.sh, reads the checkout's common/wrappers.sh.
_l1w="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$_l1w/wrappers.sh" ] && [ -f "$_l1w/$WRAPPER_GAMEDIR/scripts/setup.sh" ]; then _l1w="$_l1w/$WRAPPER_GAMEDIR/../common"; fi
APP=""; WRAPPER_RC=3
if [ -f "$_l1w/wrappers.sh" ]; then . "$_l1w/wrappers.sh"; APP="$(l1w_find game "$WRAPPER_APPID")"; WRAPPER_RC=$?; fi
unset _l1w
# <<< find-wrapper
SS="$APP/Contents/SharedSupport"
GAME="$SS/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Project Spark"
HELPER="$HERE/tools/frame-fix.exe"
RUNS="$SM_STATE/runs"
ENGINE="${SM_ENGINE:-$SS/wine}"
export WINEPREFIX="$SS/prefix"
export PATH="$ENGINE/bin:$PATH"
export DYLD_FALLBACK_LIBRARY_PATH="$APP/Contents/Frameworks:$ENGINE/lib:/usr/lib:/usr/local/lib"
# Every wine client must match the wineserver's sync mode: a client started without
# WINEMSYNC/WINEESYNC against an msync wineserver dies with SIGFPE in ntdll.so (2026-11-01).
export WINEESYNC=1 WINEMSYNC=1 D3DMETAL=1 D3DMETAL_FORCE=1 WINEDEBUG=fixme-all
export WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"
export SteamAppId=3215050 SteamGameId=3215050 SteamOverlayGameId=3215050
WINE="$ENGINE/bin/wine64"
# SM_STEAM_ENGINE=<wine dir> runs Steam on another engine of the same Wine build, sharing the prefix's
# wineserver with the game. Unified-stack probe, 2026-11-07: D3DMetal 3.0 loaded inside Steam's own
# processes on Wine 11.16 crashes steam.exe at start, so there Steam runs on the DXMT engine and only
# the game on the D3DMetal one. Default: the game's engine (Wine 10: Steam runs fine on D3DMetal 3.0).
STEAM_WINE="${SM_STEAM_ENGINE:-$ENGINE}/bin/wine64"
STEAM="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steam.exe"
CL="$WINEPREFIX/drive_c/Program Files (x86)/Steam/logs/connection_log.txt"
CLOUD="$WINEPREFIX/drive_c/Program Files (x86)/Steam/logs/cloud_log.txt"
SAPPS="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steamapps"
MANIFEST="$SAPPS/appmanifest_3215050.acf"
QUIET="${SM_QUIET:-0}"
# >>> launch-feedback-config (this launcher's own values)
STEPS=5
TITLE="Surviving Mars: Relaunched"
PANEL="${SM_PANEL:-0}"
# <<< launch-feedback-config
# >>> launch-feedback (the same in both launchers: common/test-launcher-parity.sh compares the copies)
_notify() { osascript -e 'on run a' -e 'display notification (item 1 of a) with title (item 2 of a)' -e 'end run' -- "$1" "$TITLE" >/dev/null 2>&1; }
_alert() {   # <text> [warning]: the text travels as an argument, never as AppleScript source
  if [ "${2:-}" = warning ]; then osascript -e 'on run a' -e 'display alert (item 2 of a) message (item 1 of a) as warning' -e 'end run' -- "$1" "$TITLE" >/dev/null 2>&1
  else osascript -e 'on run a' -e 'display alert (item 2 of a) message (item 1 of a) as critical' -e 'end run' -- "$1" "$TITLE" >/dev/null 2>&1; fi
}
step() {   # <n> <text>: a start-up milestone. The progress window reads these lines from the log.
  echo "[$1/$STEPS] $2"
  [ "$QUIET" = 1 ] && [ "$PANEL" != 1 ] && _notify "$2"
  return 0
}
note() {   # something the player should see even while the progress window is up
  echo "$1"
  [ "$QUIET" = 1 ] && _notify "$1"
  return 0
}
licence_wait() {   # <step> <seconds as set, may be empty> <default>: the wait after a fresh sign-in
  local w
  case "$2" in ''|*[!0-9]*|????*) w=$3 ;; *) w=$((10#$2)) ;; esac
  echo "Licence wait: $w s"
  while [ "$w" -gt 0 ]; do
    step "$1" "Steam is confirming the game licence, about $w seconds left…"
    if [ "$w" -gt 15 ]; then sleep 15; w=$((w - 15)); else sleep "$w"; w=0; fi
  done
}
signin_wait() {   # <step> <test> [<alive> [<start>]]: wait for Steam's sign-in; 0 = signed in, 1 = not
  # After 45 s the step line says what may be holding Steam up: a question from macOS (after a rename it
  # asks again whether wine64 may use the microphone), or its check of a wrapper not opened for a long time.
  # The wait is L1_SIGNIN_SECS (600; a value that is not one to three digits counts as 600, and 090 is 90:
  # read as it stands, a leading zero is an error in the arithmetic below). With <alive>
  # given, a Steam that was seen and has then been gone for 15 s in a row counts as gone. With <start> given
  # too, it is then started again through that word and the wait goes on: Steam gives up by itself about
  # three minutes into a question left open, and an answer brings back only a Steam that is running. That
  # is done at most twice, only for a Steam that had been seen for 60 s since it was last started, and only
  # with 60 s of the wait left; otherwise, and with no <start>, the wait ends early with 1. A Steam not seen
  # yet is waited for: macOS can hold its first process for minutes (docs/plans/signin-restart.md).
  local limit="${L1_SIGNIN_SECS:-600}" t=0 hinted=0 seen=0 gone=0 lived=0 again=0
  case "$limit" in ''|*[!0-9]*|????*) limit=600 ;; esac
  limit=$((10#$limit))
  while [ "$t" -lt "$limit" ]; do
    "$2" && return 0
    if [ "$hinted" = 0 ] && [ "$t" -ge 45 ]; then hinted=1; step "$1" "Still signing in. If macOS asks a question, answer it…"; fi
    if [ -n "${3:-}" ]; then
      if "$3"; then seen=1; gone=0; lived=$((lived + 3))
      elif [ "$seen" = 1 ]; then
        gone=$((gone + 3))
        if [ "$gone" -ge 15 ]; then
          [ -n "${4:-}" ] && [ "$lived" -ge 60 ] && [ "$again" -lt 2 ] && [ $((limit - t)) -ge 60 ] || return 1
          again=$((again + 1)); gone=0; lived=0
          step "$1" "Starting Steam again. If macOS asks a question, answer it…"
          "$4" || return 1
        fi
      fi
    fi
    sleep 3; t=$((t + 3))
  done
  "$2" && return 0
  return 1
}
# <<< launch-feedback

die() {
  echo "ERROR: $1"
  [ "$QUIET" = 1 ] && _alert "$1"
  exit 1
}

case "$WRAPPER_RC" in
  3) die "wrappers.sh is not beside the launcher, so the game's wrapper cannot be found. Run the game's setup again." ;;
  2) die "Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in $WRAPPER_VAR." ;;
esac
[ -n "$APP" ] || die "The game's wrapper is missing. Open the installer again: it makes one."
# >>> close-wrapper (the same in both launchers: common/test-launcher-parity.sh, rule 13)
# The wrapper is closed to the Mac's other accounts (docs/plans/wrapper-modes.md, 3.3), here on purpose: before the
# first Wine process, and before the lock, since two starts that walk one wrapper at once do no harm. Only an entry
# that is not the player's stops the start; an older wrappers.sh has no such function, and the start goes on.
# What is said goes to the log, not to a pop-up.
_cl_rc=0; _cl="$(l1w_close_say "$APP" 2>/dev/null)" || _cl_rc=$?
[ "$_cl_rc" != 1 ] || die "$_cl The game is not started from this folder."
[ -z "$_cl" ] || printf '%s\n' "$_cl"
unset _cl _cl_rc
# <<< close-wrapper
arch -x86_64 /usr/bin/true 2>/dev/null || die "Rosetta is missing (a macOS update removes it). Run: softwareupdate --install-rosetta --agree-to-license"
[ -d "$WINEPREFIX" ] || die "The game's wrapper is missing: $APP. Open the installer again: it makes one. (On a Mac set up from a checkout: bash surviving-mars-relaunched/tools/split-wrapper.sh)"
[ -x "$WINE" ] || die "The game's Wine engine is missing: $ENGINE."
# D3DMetal 2.1 blacks out the map whenever a landscaping project exists (header). Refuse it out loud.
D3DM_VER=$(plutil -extract CFBundleShortVersionString raw "$ENGINE/lib/external/D3DMetal.framework/Versions/A/Resources/Info.plist" 2>/dev/null \
  || plutil -extract CFBundleShortVersionString raw "$ENGINE/lib/external/D3DMetal.framework/Resources/Info.plist" 2>/dev/null || echo none)
case "$D3DM_VER" in
  [3-9].*) ;;
  *) die "This Wine has D3DMetal $D3DM_VER, not 3.0, and landscaping turns the map black on it. Open the installer again: it puts 3.0 in. (From a checkout: bash surviving-mars-relaunched/tools/make-engine.sh --install \"$APP\")" ;;
esac
[ -f "$GAME/Mars.exe" ] || die "Mars.exe not found in $(basename "$APP" .app). Open the installer again: it opens Steam in this wrapper and waits while you install the game."
# The game's command line STARTS with its own path (wine shows the unix path it was given, or a
# C:\ path if Steam started it). Match that start, never a substring: `pgrep -f` alone also matches
# any shell or editor whose command line merely mentions the file, and refused a launch (2026-11-01).
game_running() {
  for _p in $(pgrep -f 'Mars\.exe' 2>/dev/null); do
    case "$(ps -o command= -p "$_p" 2>/dev/null)" in
      "$GAME/Mars.exe"*|'C:\'*'\Project Spark\Mars.exe'*) return 0 ;;
    esac
  done
  return 1
}
game_running && die "The game is already running."

# One launcher per Wine prefix, for its whole run: every launcher that uses this prefix's Steam takes
# the same lock. Until 2026-11-07 S734M's prefix was shared by a Cities: Skylines II launcher and this one;
# now this wrapper is the game's own and the lock serialises launches in it. A launch while the
# previous launcher was still closing Steam found Steam "already running", reused it, and the game
# died as that shutdown finished: `CClientPipe::BWriteAndReadResult: BReadResult failed ... Fatal
# assert` (2026-11-07). The lock is a symlink whose target is the holder's PID: creating one is atomic,
# and a launcher that died leaves a link to a dead PID, which the next launch clears. The functions are
# identical in the Cities: Skylines II launcher and this one (original: this one); common/test-launch-lock.sh
# runs them and checks the copies still match.
LOCK="$WINEPREFIX/.launcher.lock"
lock_holder() { readlink "$LOCK" 2>/dev/null; }
acquire_lock() {   # <tries, 2 s apart> -- 0 = this launcher holds the lock; needs step, die, game_running
  local i h
  for i in $(seq 1 "$1"); do
    ln -s "$$" "$LOCK" 2>/dev/null && return 0
    h=$(lock_holder)
    if [ -n "$h" ] && ! kill -0 "$h" 2>/dev/null; then   # left by a launcher that died
      [ "$(lock_holder)" = "$h" ] && rm -f "$LOCK"
      ln -s "$$" "$LOCK" 2>/dev/null && return 0
    fi
    [ "$i" = 1 ] && step 0 "Waiting for the last session to finish closing…"
    game_running && die "The game is already running."
    sleep 2
  done
  return 1
}
release_lock() { [ "$(lock_holder)" = "$$" ] && rm -f "$LOCK"; return 0; }
acquire_lock 90 || die "Another launch in this wrapper is still running (pid $(lock_holder)). Wait for it to finish, then try again."
trap release_lock EXIT
# >>> update-notice (the same in both launchers: common/test-launcher-parity.sh compares the copies)
# docs/plans/built-in-update.md, 3.6. At most two notices per new version of 1launcher, and a look at GitHub
# in the background at most once a day. The look cannot delay or stop a start: it is never waited for. The
# notice is waited for: it reads small local files and touches no network.
_l1u="$(/bin/cat "$(CDPATH= cd -- "$(/usr/bin/dirname -- "${BASH_SOURCE[0]}")" && pwd)/update-dir" 2>/dev/null)"
case "$_l1u" in /*) ;; *) _l1u="" ;; esac
if [ -n "$_l1u" ] && [ -f "$_l1u/updates.sh" ] && [ ! -L "$_l1u/updates.sh" ]; then
  _l1v="$(/bin/bash "$_l1u/updates.sh" --noted 2>/dev/null)"
  _l1p='^v(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})$'
  [[ "$_l1v" =~ $_l1p ]] && note "1launcher $_l1v is out. Open the 14unch3r app to update."
  ( /bin/bash "$_l1u/updates.sh" --refresh < /dev/null > /dev/null 2>&1 & )
fi
unset _l1u _l1v _l1p
# <<< update-notice

# Mods from Paradox Mods in a new install (docs/plans/first-run-findings.md, 2.6). Which mods are on
# travels with the player's account by Steam Cloud; a new prefix is not logged in to Paradox, so the
# game starts with them off, writes that to the account about 19 s after its start, and says so in a
# box behind its two agreements. A save loaded before the Mod Manager was opened runs, and is saved,
# without its mods. Nothing here can prevent that, and nothing here reads or writes the account's
# file: the launcher says it before the first start, keeps one copy of the saves, and after the game
# has exited repeats what the game's own log says about a save loaded without a mod.
# >>> mod-notes — tools/test-mod-notes.sh sources everything between these markers
GAME_DATA="$WINEPREFIX/drive_c/users/Wineskin/AppData/Roaming/Surviving Mars Relaunched"
SAVES_DIR="$WINEPREFIX/drive_c/users/Wineskin/Saved Games/Surviving Mars Relaunched"
MOD_NOTE="Before you load or continue a save in this new install: if you use mods from Paradox Mods, they start switched off. Accept the game's two agreements (scroll each to its end), log in to your Paradox account when the game offers it, then open Mod Manager from the main menu."
first_start_look() {   # the game writes LocalStorage.lua 1 s after its first start in a prefix
  FIRST_START=0
  [ -e "$GAME_DATA/LocalStorage.lua" ] || FIRST_START=1
}
first_start_note() {   # given as the cloud message is: a line for the log, then an alert that waits.
  # Not a `note`: from the app that is a notification, two lines for a few seconds, and this is the one
  # message that has to be read. Nothing of Steam runs yet while its alert waits.
  [ "$FIRST_START" = 1 ] || return 0
  echo "$MOD_NOTE"
  [ "$QUIET" = 1 ] && _alert "$MOD_NOTE" warning
  return 0
}
home_tilde() { case "$1" in "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;; *) printf '%s' "$1" ;; esac; }
first_start_copy() {   # one copy of the saves as Steam pulled them, before the game can save over one
  # Called after the cloud check has answered. The folder is copied whole and by its own name (it holds
  # the account's file too, which is never opened here), into the state folder's backup/ and nowhere
  # else; nothing ever copies it back. Never a slash after the folder's name: cp follows a link then.
  local dest
  [ "$FIRST_START" = 1 ] || return 0
  [ ! -L "$SAVES_DIR" ] && [ -d "$SAVES_DIR" ] || return 0
  [ -n "$(find "$SAVES_DIR" -type f 2>/dev/null | head -n 1)" ] || return 0   # a new player has no saves
  dest="$SM_STATE/backup/first-start-$(date +%Y%m%d-%H%M%S)"
  # cp copies into a folder that is there and mv moves inside one, so a name in use is left alone.
  if [ -e "$dest" ] || [ -e "$dest.partial" ]; then return 0; fi
  # cp's own words go nowhere: on a full disk they hold the home folder's path and the account's number.
  if mkdir -p "$SM_STATE/backup" 2>/dev/null &&
     cp -Rp -- "$SAVES_DIR" "$dest.partial" >/dev/null 2>&1 && mv -- "$dest.partial" "$dest"; then
    echo "A copy of your saves as they were on this Mac before this install's first start: $(home_tilde "$dest")"
  else
    echo "WARNING: The saves could not be copied before this first start ($(home_tilde "$dest.partial")). The game starts all the same."
  fi
  return 0
}
mods_missed() {   # the game's log on stdin -> the title of each mod a save was loaded without, one a line
  # Only the game's own two lines count, so a mod the player switched off on purpose is never named.
  # A title is the game's text: control characters go, 60 bytes at most are kept, and iconv drops a
  # character cut in half (osascript refuses an argument that is not UTF-8, and no alert would show).
  LC_ALL=C awk '
    { sub(/\r$/, "") }
    /^\[mod\] Savegame references Mod .* \(id .*which is not present/ ||
    /^\[mod\] This savegame tries to load Mod .* \(id .*which is present, but not loaded/ {
      t = $0
      sub(/^\[mod\] (Savegame references|This savegame tries to load) Mod /, "", t)
      sub(/ \(id .*$/, "", t)
      gsub(/[[:cntrl:]]/, "", t)
      t = substr(t, 1, 60)
      if (t != "" && !(t in seen)) { seen[t] = 1; print t }
    }' | iconv -c -f UTF-8 -t UTF-8 2>/dev/null
}
mod_report() {   # <this launch as YYYYMMDD-HHMMSS>: MOD_MSG, from the log the game wrote in this session
  local g f="" stamp names n first3
  MOD_MSG=""
  for g in "$GAME_DATA/logs"/Mars.exe-*.log; do   # the game names its log by its own start, local time
    [ -f "$g" ] || continue
    stamp=$(basename "$g" | sed -n 's/^Mars\.exe-\([0-9]\{8\}\)-\([0-9][0-9]\)\.\([0-9][0-9]\)\.\([0-9][0-9]\)-.*$/\1-\2\3\4/p')
    [ -n "$stamp" ] || continue
    [ "$stamp" \< "$1" ] && continue              # an older session's log
    f="$g"; break
  done
  [ -n "$f" ] || return 0
  names=$(mods_missed < "$f")
  [ -n "$names" ] || return 0
  n=$(printf '%s\n' "$names" | grep -c '')
  first3=$(printf '%s\n' "$names" | head -n 3 | awk 'NR > 1 { printf ", " } { printf "%s", $0 }')
  if [ "$n" = 1 ]; then
    MOD_MSG="This session loaded a save that uses the mod $first3 while it was switched off: it ran without it, and anything saved in it was saved without it. Open Mod Manager from the main menu before you load a save again."
  else
    [ "$n" -gt 3 ] && first3="$first3 and $((n - 3)) more"
    MOD_MSG="This session loaded a save that uses the mods $first3 while they were switched off: it ran without them, and anything saved in it was saved without them. Open Mod Manager from the main menu before you load a save again."
  fi
}
# <<< mod-notes
first_start_look; first_start_note

# Attribute Steam by open files against THIS prefix, never by command line (cs2 GOTCHAS 2026-08-24).
_owns() { lsof -p "$1" 2>/dev/null | grep -q "$WINEPREFIX"; }
steam_exe_up() {
  for _p in $(pgrep -f "steam.exe" 2>/dev/null); do
    case "$(ps -o command= -p "$_p" 2>/dev/null)" in *steamwebhelper*) continue ;; esac
    _owns "$_p" && return 0
  done
  return 1
}
steam_family() { for _p in $(pgrep -f "steam" 2>/dev/null); do _owns "$_p" && echo "$_p"; done; }
# This game's Steam Cloud result in cloud_log lines on stdin; the last one wins:
# ok | conflict <files> | offline | failed | uploading | none. cloud_log.txt is CRLF.
cloud_outcome() {
  awk -v id="[AppID $SteamAppId]" '{ sub(/\r$/, "") } index($0, id) {
    if (/Upload complete, result OK/) r = "ok"
    else if (/Sync conflict for file /) { f = $0; sub(/.*\//, "", f); c = (c == "" ? f : c ", " f) }
    else if (/Upload failed/) { r = (c == "" ? "failed" : "conflict " c); c = "" }
    else if (/Sync Disabled/) r = "offline"
    else if (/Failed sync for |Upload Timeout|Job Canceled/) r = "failed"
    else if (/Upload batch initiated/) r = "uploading"
  } END { print (r == "" ? "none" : r) }'
}
# This game's sign-in cloud sync in cloud_log lines on stdin (header: pull before play):
# current | conflict [<files>] | failed | busy | none.
signin_outcome() {
  awk -v id="[AppID $SteamAppId]" '{ sub(/\r$/, "") } index($0, id) {
    if (/Sync conflict for file /) { f = $0; sub(/.*\//, "", f); c = (c == "" ? f : c ", " f); r = "conflict " c; next }
    if (/conflict/) { if (c == "") r = "conflict"; next }
    if (r ~ /^conflict/) next
    if (/Failed sync for |Upload Timeout|Job Canceled|Download failed|Upload failed/) r = "failed"
    else if (/Need to (download|upload) file|Starting sync \((down|up),|Upload batch initiated/) r = "busy"
    else if (/Successfully synced to ChangeNumber|Upload complete, result OK|Upload complete in build list/) r = "current"
    else if (/Eval complete/ && r == "") r = "current"
  } END { print (r == "" ? "none" : r) }'
}
# >>> stop-steam
stop_steam() {
  _sd=""
  if steam_exe_up || { sleep 1; steam_exe_up; }; then   # with no Steam of this prefix up, the call itself becomes a Steam client (issue #32)
    "$STEAM_WINE" "$STEAM" -shutdown >/dev/null 2>&1 & _sd=$!; disown
    for _ in $(seq 1 60); do kill -0 "$_sd" 2>/dev/null || { _sd=""; break; }; sleep 1; done
    [ -z "$_sd" ] && for _ in $(seq 1 20); do steam_exe_up || break; sleep 1; done
  fi
  { steam_exe_up || [ -n "$_sd" ]; } && "$ENGINE/bin/wineserver" -k >/dev/null 2>&1
  sleep 2
  [ -n "$_sd" ] && kill -0 "$_sd" 2>/dev/null && kill "$_sd" 2>/dev/null   # the call still there: plain TERM, never -9
  _strays="$(steam_family)"
  [ -n "$_strays" ] && kill $_strays 2>/dev/null   # plain TERM, never -9
}
# <<< stop-steam

signed_in() { tail -n +$((BEFORE + 1)) "$CL" 2>/dev/null | grep -qE "LogOnResponse.*'OK'|\[Logged On" && steam_exe_up; }
start_steam() {   # start this prefix's Steam in the background: the first start, and the sign-in wait's restarts
  BEFORE=$(wc -l < "$CL" 2>/dev/null || echo 0)
  rm -f "$WINEPREFIX/drive_c/Program Files (x86)/Steam/.crash" 2>/dev/null
  # never nohup/env/setsid here: macOS strips DYLD_* and wine loses its fonts (cs2, 2026-08-30)
  "$STEAM_WINE" "$STEAM" -silent -no-cef-sandbox >/dev/null 2>&1 & disown
}
STARTED=0
if steam_exe_up; then
  step 1 "Steam is already running…"
else
  step 1 "Starting Steam and signing in…"
  STARTED=1
  start_steam
  # A Steam left up after a failed sign-in would be "reused" by the next launch, skipping this check.
  signin_wait 1 signed_in steam_exe_up start_steam || { stop_steam; die "Steam did not sign in by itself. If macOS asked a question (whether wine64 may use the microphone, for one), answer it and start the game again. Otherwise start the game again and sign in when Steam's own sign-in window opens, with \"Remember me\" ticked."; }
  licence_wait 2 "${SM_LICENCE_WAIT:-}" 15
fi

# Steam pulls this game's cloud saves right after sign-in (header: pull before play). Starting the game
# before that finishes would load stale saves; a conflict means saves made now could not upload. Read
# from this Steam's start (its last "Client version:" line), so a reused Steam is checked too and a
# rotated log does not hide the sync.
CSTART=$(grep -n 'Client version:' "$CLOUD" 2>/dev/null | tail -n 1 | cut -d: -f1)
step 3 "Checking saves with Steam Cloud…"
for _i in $(seq 1 150); do
  SIGNIN=$(tail -n +"${CSTART:-1}" "$CLOUD" 2>/dev/null | signin_outcome)
  [ "$SIGNIN" = busy ] || break
  [ "$_i" = 1 ] && step 3 "Syncing saves with Steam Cloud. This can take a few minutes…"
  sleep 2
done
_files="${SIGNIN#conflict}"
case "$SIGNIN" in
  current) echo "Steam Cloud: saves up to date." ;;
  conflict*) [ "$STARTED" = 1 ] && stop_steam
    die "Steam Cloud has a conflict${_files:+ on$_files}: this Mac's copy and the cloud's both changed, and saves made now could not upload. Clear it first: see \"A Steam Cloud conflict\" in the guide, https://github.com/macgameport/1launcher/blob/main/surviving-mars-relaunched/INSTALL.md" ;;
  busy) [ "$STARTED" = 1 ] && stop_steam
    die "Steam Cloud was still syncing saves after 5 minutes. Launch again in a few minutes." ;;
  failed) note "Steam Cloud could not sync at sign-in (Steam's logs/cloud_log.txt says why); playing with this Mac's saves." ;;
  *) note "Steam Cloud: no sign-in sync logged; playing with this Mac's saves." ;;
esac
first_start_copy

# 2b) Is a game update waiting? Copied from cs2's launch-cs2-dxmt11.sh § 2b (its #17). Steam runs -silent, is shut
#     down when the game exits, and reads AutoUpdateBehavior 1: it marks a waiting update (StateFlags 6) and fetches
#     nothing until this check forwards the validation, but an update started and then paused it takes up again by
#     itself at its next start (measured 2026-12-05, docs/plans/long-game-updates.md 8.3). After the cloud sync.
# >>> update-check — tools/test-update-check.sh sources everything between these markers
upd_num() {   # <value> <default> <least> -> the value as a plain number of at most 9 digits, or the default
  case "$1" in ''|*[!0-9]*|??????????*) echo "$2"; return 0 ;; esac
  local n=$((10#$1))
  if [ "$n" -ge "$3" ]; then echo "$n"; else echo "$2"; fi
}
UPDATE_POLL=$(upd_num "${SM_UPDATE_POLL:-}" 10 1)            # seconds between manifest reads while updating
UPDATE_TICK=$(upd_num "${SM_UPDATE_TICK:-}" 60 1)            # seconds between "so far" lines while updating
UPDATE_STALL=$(upd_num "${SM_UPDATE_STALL:-}" 3600 1)        # give up when nothing has moved for this long
UPDATE_TIMEOUT=$(upd_num "${SM_UPDATE_TIMEOUT:-}" 86400 0)   # give up after this long in all; 0 = no such limit
UPDATE_ASK_SECS=$(upd_num "${SM_UPDATE_ASK_SECS:-}" 120 1)   # unanswered question -> launch the installed build
[ "$UPDATE_TICK" -le "$UPDATE_STALL" ] || UPDATE_TICK=$UPDATE_STALL   # the standing-still check is made at ticks
UPDATE_QUIET=300                                              # the player's line says so when nothing has moved for this long
UPD_ASK_WORDS="Updating can take a few minutes, or more than an hour for a large update. Keep a laptop plugged in and its lid open. To stop waiting, quit Steam."   # said by the question before an update, in both its forms
acf_field() {   # first "<key>" "<value>" pair, if its value is a number of at most 18 digits; otherwise nothing
  local v
  v=$(sed -n "s/^[[:space:]]*\"$1\"[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$MANIFEST" 2>/dev/null | head -1)
  case "$v" in *[!0-9]*|???????????????????*) v= ;; esac
  echo "$v"
}
update_pending() {   # 0 = update waiting, 1 = current, 2 = manifest unreadable. Sets UPD_FROM/UPD_TO.
  local flags target
  flags=$(acf_field StateFlags); UPD_FROM=$(acf_field buildid); target=$(acf_field TargetBuildID)
  UPD_TO="$target"
  [ -n "$flags" ] || return 2
  [ "$flags" != 4 ] && return 0                     # 4 = fully installed, nothing scheduled
  [ -n "$target" ] && [ "$target" != 0 ] && [ "$target" != "$UPD_FROM" ] && return 0
  return 1
}
upd_desc() {   # the update in words. Steam can mark an update as needed before it writes the new build's
  #              number, and writes 0 until then (the MacBook, 2026-12-04): that is said as no number, not as 0
  case "$UPD_TO" in ''|0|"$UPD_FROM") echo "installed build $UPD_FROM" ;; *) echo "build $UPD_FROM -> $UPD_TO" ;; esac
}
UPD_DL="${MANIFEST%/*}/downloading/3215050"    # where Steam stages the files of an update of this game
update_staged_kb() {   # KB on disk in the download folder; 0 when there is none
  local kb
  kb=$(du -skP "$UPD_DL" 2>/dev/null | cut -f1)
  case "$kb" in ''|*[!0-9]*|???????????????*) kb=0 ;; esac
  echo "$kb"
}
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
apply_game_update() {
  local waited=0 last=0 moved=0 top=0 rc kb total size mark seen caf
  # Each message is a line of detail for the log and a short step 4 for the player: an update is the
  # longest wait of a launch, and the progress window shows steps only.
  echo "Updating the game through Steam ($(upd_desc))…"
  step 4 "Updating the game. A large update can take over an hour…"
  caffeinate -i -w $$ >/dev/null 2>&1 & caf=$!; disown   # the Mac does not fall asleep by itself during the wait (GD9)
  seen="$(update_staged_kb) $(acf_field StateFlags) $(acf_field BytesDownloaded) $(acf_field BytesStaged)"
  # Forwarded to the running Steam, which validates the installed build and then runs the update.
  # No `timeout` wrapper: macOS has none, and `timeout … wine` exits 127 having done nothing.
  "$STEAM_WINE" "$STEAM" "steam://validate/3215050" >/dev/null 2>&1 & disown
  while [ "$UPDATE_TIMEOUT" = 0 ] || [ "$waited" -lt "$UPDATE_TIMEOUT" ]; do
    sleep "$UPDATE_POLL"; waited=$((waited + UPDATE_POLL))
    update_pending; rc=$?
    if [ "$rc" = 1 ]; then kill "$caf" 2>/dev/null; echo "Game updated to build $UPD_FROM."; step 4 "The game is updated…"; return 0; fi
    steam_exe_up || die "Steam closed before the game update was finished. To go on with it, start the game again and choose Update first."
    if [ $((waited - last)) -ge "$UPDATE_TICK" ]; then
      last=$waited
      kb=$(update_staged_kb); [ "$kb" -gt "$top" ] && top=$kb
      total=$(acf_field BytesToStage)
      mark="$kb $(acf_field StateFlags) $(acf_field BytesDownloaded) $(acf_field BytesStaged)"
      if [ "$mark" != "$seen" ]; then seen=$mark; moved=$waited; fi
      echo "Still updating the game — $((waited / 60)) min so far (StateFlags $(acf_field StateFlags), $kb KB in the download folder, to stage ${total:-?} bytes, last change at $((moved / 60)) min)."
      # The player is told what to look for and what to do next, in the order they will meet it (James,
      # 2026-12-04). Steam is left running: `die` only releases the lock. The log line above comes first, so
      # that the log's last line shows the state at the stop.
      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "The app has seen no progress in the game update for $(upd_mins $UPDATE_STALL), so it has stopped waiting and Surviving Mars: Relaunched will not start this time. Steam is still open. Look at the Downloads page in Steam's window: the update may be paused, waiting behind another download, or stopped because the disk is full or the internet connection is gone. Once it runs again, leave Steam open and keep the Mac awake. When Surviving Mars: Relaunched shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app."
      if [ $((waited - moved)) -ge "$UPDATE_QUIET" ]; then size=", no progress for $(upd_mins $((waited - moved)))"
      else size=$(update_size "$kb" "$top"); fi
      step 4 "Updating the game: $(upd_mins $waited) so far${size}…"
    fi
  done
  # The limit in all (24 hours of awake time unless set): Steam may still be moving, or failing in a loop, so it is
  # left to it, and the player is told how to see which.
  die "The game update is not finished after $(upd_mins $UPDATE_TIMEOUT), so Surviving Mars: Relaunched will not start this time. Steam is still open and may still be updating it: leave Steam open and keep the Mac awake. When Surviving Mars: Relaunched shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app. If no Play button comes, look at the Downloads page in Steam's window for what holds the update up."
}
check_game_update() {
  local rc ans=play msg
  update_pending; rc=$?
  if [ "$rc" = 2 ]; then echo "NOTE: cannot read the game's Steam manifest — update check skipped."; return 0; fi
  if [ "$rc" = 1 ]; then echo "Game build $UPD_FROM is current."; return 0; fi
  msg="Steam has a game update waiting ($(upd_desc))."
  case "${SM_UPDATE:-ask}" in
    apply) ans=update ;;
    skip)  ;;
    *)
      if [ "$QUIET" = "1" ]; then
        # The text travels as arguments, as _alert's does, and never as AppleScript source, so nothing the
        # manifest holds can be read as AppleScript (docs/plans/long-game-updates.md, 4.6).
        local btn
        btn=$(osascript -e 'on run a' -e 'button returned of (display dialog (item 1 of a) buttons {"Play anyway", "Update first"} default button "Update first" with title (item 2 of a) giving up after ((item 3 of a) as integer))' -e 'end run' -- "$msg $UPD_ASK_WORDS" "$TITLE" "$UPDATE_ASK_SECS" 2>/dev/null)
        [ "$btn" = "Update first" ] && ans=update
      elif [ -t 0 ]; then
        printf '%s %s\nUpdate first? [Y/n] (no answer in %ss = play the installed build) ' "$msg" "$UPD_ASK_WORDS" "$UPDATE_ASK_SECS"
        if read -r -t "$UPDATE_ASK_SECS" ans; then
          case "$ans" in [nN]*) ans=play ;; *) ans=update ;; esac
        else
          echo; ans=play
        fi
      fi
      ;;
  esac
  if [ "$ans" != update ]; then
    note "WARNING: game update waiting ($(upd_desc)) — launching the installed build. SM_UPDATE=apply takes it."
    return 0
  fi
  apply_game_update
}
# <<< update-check
step 4 "Checking for a game update…"
check_game_update

echo 3215050 > "$GAME/steam_appid.txt"
mkdir -p "$RUNS"; LSTAMP="$(date +%Y%m%d-%H%M%S)"; LOG="$RUNS/launch-$LSTAMP.log"
step 5 "Starting Surviving Mars: Relaunched…"
cd "$GAME" || die "cannot enter the game directory"
CBEFORE=$(wc -l < "$CLOUD" 2>/dev/null || echo 0)
CLBEFORE=$(wc -l < "$CL" 2>/dev/null || echo 0)
"$WINE" "$GAME/Mars.exe" >"$LOG" 2>&1 &
GAME_PID=$!
# Clicks land sideways until the window's stale frame is recomputed (tools/frame-fix.c).
FIX_PID=""
if [ -f "$HELPER" ]; then
  "$WINE" "$HELPER" --watch >"$LOG.frame-fix" 2>&1 &
  FIX_PID=$!
else
  note "The click helper (tools/frame-fix.exe) is missing, so this install is damaged: open the installer again. If clicks miss meanwhile, press Option+Return twice."
fi
wait "$GAME_PID"
echo "Game exited (rc=$?). Shutting down Steam…"
mod_report "$LSTAMP"   # the game writes its log out as it exits
# The watcher exits by itself ~5 s after the window is gone (it waits that long for a recreated one).
if [ -n "$FIX_PID" ]; then
  for _ in $(seq 1 8); do kill -0 "$FIX_PID" 2>/dev/null || break; sleep 1; done
  kill "$FIX_PID" 2>/dev/null
fi

# Steam uploads the saves on exit. Wait for its answer before shutting it down: up to 30 s for one
# to appear, up to 5 min once an upload has started (three saves are ~95 MB).
CLOUD_MSG=""
for _i in $(seq 1 150); do
  res=$(tail -n +$((CBEFORE + 1)) "$CLOUD" 2>/dev/null | cloud_outcome)
  case "$res" in ok|conflict*|offline|failed) break ;; uploading) ;; *) [ "$_i" -ge 15 ] && break ;; esac
  sleep 2
done
case "$res" in
  ok)        echo "Steam Cloud: saves uploaded." ;;
  conflict*) CLOUD_MSG="Steam Cloud refused this session's saves: a conflict on${res#conflict}. They are safe on this Mac but not in the cloud. To clear it, see \"A Steam Cloud conflict\" in the guide, https://github.com/macgameport/1launcher/blob/main/surviving-mars-relaunched/INSTALL.md" ;;
  offline)
    if tail -n +$((CLBEFORE + 1)) "$CL" 2>/dev/null | grep -q "Session Replaced"; then
      CLOUD_MSG="Another Steam on this account signed in during play (Session Replaced), so Steam was offline when the game closed and did not upload this session's saves. They are safe on this Mac."
    else
      CLOUD_MSG="Steam was offline when the game closed, so it did not upload this session's saves. They are safe on this Mac."
    fi ;;
  failed)    CLOUD_MSG="Steam Cloud did not upload this session's saves (Steam's logs/cloud_log.txt says why). They are safe on this Mac." ;;
  uploading) CLOUD_MSG="Steam Cloud was still uploading after 5 minutes; Steam was shut down anyway. Launch once more to finish the upload." ;;
  *)         echo "Steam Cloud: nothing uploaded this session." ;;
esac

stop_steam
note "Surviving Mars: Relaunched closed."
if [ -n "$CLOUD_MSG" ]; then
  echo "WARNING: $CLOUD_MSG"
  [ "$QUIET" = 1 ] && _alert "$CLOUD_MSG" warning
fi
if [ -n "$MOD_MSG" ]; then
  echo "WARNING: $MOD_MSG"
  [ "$QUIET" = 1 ] && _alert "$MOD_MSG" warning
fi
exit 0
