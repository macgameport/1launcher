#!/bin/bash
# launch-aftermath.sh -- Surviving the Aftermath (Windows, Steam app 684450) on macOS.
#
# The game is a Unity game on Direct3D 11, so it runs on Wine 11 with DXMT (measured on the Studio,
# 2026-12-22: docs/plans/surviving-the-aftermath.md, 4d). It has its own wrapper in ~/Applications, found by
# common/wrappers.sh whatever its name; the installer makes it, and tools/fit-wrapper.sh gives it the two
# things this game needs of it: a Documents folder of the wrapper's own, where the game keeps its saves and
# settings, and one changed byte in Wine's mfreadwrite.dll, without which the intro and the menu's background
# stay black. This launcher makes neither and changes no file of Wine: a wrapper whose Documents is still a
# link to this Mac's is played as it is. STA_WRAPPER=<.app> picks another wrapper. Buying and DLC browsing:
# S734M.app, the Windows Steam (licences are account-level). Never run two Steams on this account at once:
# the second replaces the first's session, and the replaced Steam skips the cloud upload at exit. The lock
# below covers launches in this wrapper only.
#
# This file is Surviving Mars's launcher (surviving-mars-relaunched/launch-relaunched.sh) with what is that
# game's own taken out, and nothing new but names (docs/plans/surviving-the-aftermath-install.md, 3.4);
# common/test-launcher-parity.sh holds the shared parts equal. The recipe: Steam up and freshly signed in IN
# THIS PREFIX -> licence wait -> cloud sign-in sync -> game-update check -> Aftermath64.exe directly (the
# game ships its own steam_appid.txt) -> on exit, wait for the cloud upload, steam.exe -shutdown.
# NEVER kill -9 Steam (0-byte .crash marker breaks the next start).
#
# Steam Cloud, measured on the Studio 2026-12-22 from Steam's logs/cloud_log.txt (that plan's HP1):
#   - Steam's Auto-Cloud carries the game's saves, which the game keeps under Documents/Paradox Interactive/
#     Surviving the Aftermath, and syncs them when the game exits.
#   - Steam asks "keep local or cloud?" only when IT launches the game. This launcher starts the game itself,
#     so a conflict would block every upload without a word. The launcher waits for the result and alerts.
#   - Pull before play. Steam syncs a game's cloud saves at sign-in when the game is installed in it, as it
#     is in this wrapper's Steam; the launcher waits for that sync and refuses on a conflict.
#   - To clear a conflict, with the game and this wrapper's Steam closed: back up the saves' folder (in the
#     wrapper's own Documents; on a wrapper that kept its link, in this Mac's) and Steam's
#     userdata/<id>/684450/, delete the files Steam named as conflicting and
#     userdata/<id>/684450/remotecache.vdf, then launch: Steam pulls the cloud's copy at sign-in. These are
#     Surviving Mars's steps, measured there (2026-11-07) and not on this game.
#   - Steam's -shutdown cancels an exit upload still in flight ("Upload Timeout", "Job Canceled"; Surviving
#     Mars, 2026-11-01). Hence the wait below.
#
# STA_QUIET=1 -> alert dialogs, and the app's progress window or notifications, instead of terminal output.
# STA_PANEL=1 -> set by the app's shim when its progress window is up: a start-up step then posts no notification.
# STA_LICENCE_WAIT=<s> -> seconds to wait after sign-in (default 15). Measured 2026-12-22 (that plan's HP2):
#   3 of 3 starts 15 s after sign-in found Steam and the game's content unlocked.
# STA_UPDATE=ask|apply|skip -> what to do when Steam has a game update waiting (default ask; see 2b).
# STA_UPDATE_POLL, STA_UPDATE_TICK, STA_UPDATE_STALL, STA_UPDATE_TIMEOUT, STA_UPDATE_ASK_SECS -> the update's wait, in
#   seconds (default 10, 60, 3600, 86400 and 120): between reads, between "so far" lines, with nothing moving before
#   it stops, in all (0 = no limit), and for an answer to the question. A value that is not a plain number of at
#   most 9 digits, or is 0 where 0 has no meaning, gives the default (docs/plans/long-game-updates.md, 4.0).
# L1_SIGNIN_SECS=<s> -> how long to wait for Steam's sign-in, 0 to 999 (default 600: a question from macOS can
#   hold it; within that time a Steam that leaves is started again, at most twice).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
STA_STATE="${STA_STATE:-$HOME/Library/Application Support/1launcher/surviving-the-aftermath}"
# APP is the wrapper whose prefix, Steam and game this is.
WRAPPER_APPID=684450; WRAPPER_VAR=STA_WRAPPER; WRAPPER_GAMEDIR=.   # this launcher's own: its game, and in the repo, its game's folder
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
GAME="$SS/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath"
RUNS="$STA_STATE/runs"
ENGINE="$SS/wine"
export WINEPREFIX="$SS/prefix"
export PATH="$ENGINE/bin:$PATH"
export DYLD_FALLBACK_LIBRARY_PATH="$APP/Contents/Frameworks:$ENGINE/lib:/usr/lib:/usr/local/lib"
export WINEDEBUG=fixme-all
export WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"
export SteamAppId=684450 SteamGameId=684450 SteamOverlayGameId=684450
WINE="$ENGINE/bin/wine64"
STEAM_WINE="$ENGINE/bin/wine64"
STEAM="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steam.exe"
CL="$WINEPREFIX/drive_c/Program Files (x86)/Steam/logs/connection_log.txt"
CLOUD="$WINEPREFIX/drive_c/Program Files (x86)/Steam/logs/cloud_log.txt"
SAPPS="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steamapps"
MANIFEST="$SAPPS/appmanifest_684450.acf"
QUIET="${STA_QUIET:-0}"
# >>> launch-feedback-config (this launcher's own values)
STEPS=5
TITLE="Surviving the Aftermath"
PANEL="${STA_PANEL:-0}"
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
[ -d "$WINEPREFIX" ] || die "The game's wrapper is missing: $APP. Open the installer again: it makes one."
[ -x "$WINE" ] || die "The game's Wine engine is missing: $ENGINE."
[ -f "$GAME/Aftermath64.exe" ] || die "Aftermath64.exe not found in $(basename "$APP" .app). Open the installer again: it opens Steam in this wrapper and waits while you install the game."
# The game is found by its program's name among the processes whose open files are in THIS prefix. A command
# line alone also matches a shell or an editor that merely mentions the file, and the game in another wrapper.
# The same function is in the installer and in setup; the app's shim makes the same test.
game_running() { local p; for p in $(pgrep -f 'Aftermath64\.exe' 2>/dev/null); do lsof -p "$p" 2>/dev/null | grep -qF "$WINEPREFIX/" && return 0; done; return 1; }
game_running && die "The game is already running."

# One launcher per Wine prefix, for its whole run: every launcher that uses this prefix's Steam takes
# the same lock. A launch while the previous launcher was still closing Steam found Steam "already
# running", reused it, and the game died as that shutdown finished (Surviving Mars, 2026-11-07). The lock
# is a symlink whose target is the holder's PID: creating one is atomic, and a launcher that died leaves a
# link to a dead PID, which the next launch clears. The functions are the other launchers' (original:
# Surviving Mars's); common/test-launch-lock.sh runs them and checks the copies still match.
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
# This game's sign-in cloud sync in cloud_log lines on stdin (the head of this file: pull before play):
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
  licence_wait 2 "${STA_LICENCE_WAIT:-}" 15
fi

# Steam pulls this game's cloud saves right after sign-in (the head of this file: pull before play). Starting the game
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
    die "Steam Cloud has a conflict${_files:+ on$_files}: this Mac's copy and the cloud's both changed, and saves made now could not upload. Clear it first: see \"A Steam Cloud conflict\" in the guide, https://github.com/macgameport/1launcher/blob/main/surviving-the-aftermath/README.md" ;;
  busy) [ "$STARTED" = 1 ] && stop_steam
    die "Steam Cloud was still syncing saves after 5 minutes. Launch again in a few minutes." ;;
  failed) note "Steam Cloud could not sync at sign-in (Steam's logs/cloud_log.txt says why); playing with this Mac's saves." ;;
  *) note "Steam Cloud: no sign-in sync logged; playing with this Mac's saves." ;;
esac

# 2b) Is a game update waiting? Surviving Mars's block (its launch-relaunched.sh), which is Cities: Skylines II's
#     (its #17). Steam runs -silent, is shut down when the game exits, and reads AutoUpdateBehavior 1: it marks a
#     waiting update (StateFlags 6) and fetches nothing until this check forwards the validation, but an update
#     started and then paused it takes up again by itself at its next start (measured 2026-12-05 on Surviving
#     Mars, docs/plans/long-game-updates.md 8.3; not measured on this game). After the cloud sync.
# >>> update-check — Surviving Mars's block with this game's names; surviving-mars-relaunched/tools/test-update-check.sh tests it there
upd_num() {   # <value> <default> <least> -> the value as a plain number of at most 9 digits, or the default
  case "$1" in ''|*[!0-9]*|??????????*) echo "$2"; return 0 ;; esac
  local n=$((10#$1))
  if [ "$n" -ge "$3" ]; then echo "$n"; else echo "$2"; fi
}
UPDATE_POLL=$(upd_num "${STA_UPDATE_POLL:-}" 10 1)            # seconds between manifest reads while updating
UPDATE_TICK=$(upd_num "${STA_UPDATE_TICK:-}" 60 1)            # seconds between "so far" lines while updating
UPDATE_STALL=$(upd_num "${STA_UPDATE_STALL:-}" 3600 1)        # give up when nothing has moved for this long
UPDATE_TIMEOUT=$(upd_num "${STA_UPDATE_TIMEOUT:-}" 86400 0)   # give up after this long in all; 0 = no such limit
UPDATE_ASK_SECS=$(upd_num "${STA_UPDATE_ASK_SECS:-}" 120 1)   # unanswered question -> launch the installed build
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
UPD_DL="${MANIFEST%/*}/downloading/684450"    # where Steam stages the files of an update of this game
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
  "$STEAM_WINE" "$STEAM" "steam://validate/684450" >/dev/null 2>&1 & disown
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
      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "The app has seen no progress in the game update for $(upd_mins $UPDATE_STALL), so it has stopped waiting and Surviving the Aftermath will not start this time. Steam is still open. Look at the Downloads page in Steam's window: the update may be paused, waiting behind another download, or stopped because the disk is full or the internet connection is gone. Once it runs again, leave Steam open and keep the Mac awake. When Surviving the Aftermath shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app."
      if [ $((waited - moved)) -ge "$UPDATE_QUIET" ]; then size=", no progress for $(upd_mins $((waited - moved)))"
      else size=$(update_size "$kb" "$top"); fi
      step 4 "Updating the game: $(upd_mins $waited) so far${size}…"
    fi
  done
  # The limit in all (24 hours of awake time unless set): Steam may still be moving, or failing in a loop, so it is
  # left to it, and the player is told how to see which.
  die "The game update is not finished after $(upd_mins $UPDATE_TIMEOUT), so Surviving the Aftermath will not start this time. Steam is still open and may still be updating it: leave Steam open and keep the Mac awake. When Surviving the Aftermath shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app. If no Play button comes, look at the Downloads page in Steam's window for what holds the update up."
}
check_game_update() {
  local rc ans=play msg
  update_pending; rc=$?
  if [ "$rc" = 2 ]; then echo "NOTE: cannot read the game's Steam manifest — update check skipped."; return 0; fi
  if [ "$rc" = 1 ]; then echo "Game build $UPD_FROM is current."; return 0; fi
  msg="Steam has a game update waiting ($(upd_desc))."
  case "${STA_UPDATE:-ask}" in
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
    note "WARNING: game update waiting ($(upd_desc)) — launching the installed build. STA_UPDATE=apply takes it."
    return 0
  fi
  apply_game_update
}
# <<< update-check
step 4 "Checking for a game update…"
check_game_update

mkdir -p "$RUNS"; LSTAMP="$(date +%Y%m%d-%H%M%S)"; LOG="$RUNS/launch-$LSTAMP.log"
step 5 "Starting Surviving the Aftermath…"
cd "$GAME" || die "cannot enter the game directory"
CBEFORE=$(wc -l < "$CLOUD" 2>/dev/null || echo 0)
CLBEFORE=$(wc -l < "$CL" 2>/dev/null || echo 0)
"$WINE" "$GAME/Aftermath64.exe" >"$LOG" 2>&1 &
GAME_PID=$!
wait "$GAME_PID"
echo "Game exited (rc=$?). Shutting down Steam…"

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
  conflict*) CLOUD_MSG="Steam Cloud refused this session's saves: a conflict on${res#conflict}. They are safe on this Mac but not in the cloud. To clear it, see \"A Steam Cloud conflict\" in the guide, https://github.com/macgameport/1launcher/blob/main/surviving-the-aftermath/README.md" ;;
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
note "Surviving the Aftermath closed."
if [ -n "$CLOUD_MSG" ]; then
  echo "WARNING: $CLOUD_MSG"
  [ "$QUIET" = 1 ] && _alert "$CLOUD_MSG" warning
fi
exit 0
