#!/bin/bash
# CS2 launcher — Wine 11 + DXMT wrapper. The recipe, in order:
#   patches -> Steam up + logged in -> licence sync -> update check -> Cities2.exe DIRECTLY -> shutdown.
#
# Steam's "Play" button does NOT deliver a game on this stack: the Paradox Launcher now boots
# fully (re-tested 2026-08-24) but its cpatch/socket IPC times out under stock Wine — see
# GOTCHAS § Steam Play button. Launching the exe directly is still the whole trick.
#
# Install it with `bash scripts/setup.sh` (copies this, repatch.sh and patches/ into the runtime folder,
# because macOS TCC blocks .app bundles from executing scripts inside ~/Documents).
#
# Overrides, all optional:
#   CS2_WRAPPER=/path/to/Wrapper.app   the Wineskin/Porting Kit bundle (auto-detected otherwise)
#   CS2_PATCH_DIR=<folder>             where repatch.sh + patches/ live (default: beside this file)
#   CS2_QUIET=1                        no terminal expected: start-up steps go to the app's
#                                      progress window (or become notifications where the app
#                                      has none), failures become alert dialogs
#   CS2_PANEL=1                        set by the app's shim when its progress window is up, so
#                                      that a step is not posted as a notification as well
#   CS2_LICENCE_WAIT=<seconds>         the wait after a fresh sign-in, 0 to 999 (default 15).
#                                      scripts/licence-wait-probe.sh measures shorter ones
#   L1_SIGNIN_SECS=<seconds>           how long to wait for Steam's sign-in, 0 to 999 (default 600: a
#                                      question from macOS can hold it; within that time a Steam that
#                                      leaves is started again, at most twice). scripts/boot-verify.sh sets 120
#   WINEDEBUG=...                      respected if set (scripts/diag-launch-dxmt11.sh uses it)
#   CS2_ARGS="..."                     extra Cities2.exe arguments (e.g. -benchmark for the
#                                      perf-pass measurement cells; unquoted expansion, so
#                                      multiple space-separated args work)
#   CS2_UPDATE=ask|apply|skip          what to do when Steam has a game update waiting (step 2b).
#                                      ask (default) offers it; with no one to answer — no
#                                      terminal, or no reply within 2 minutes — the installed
#                                      build launches with a warning. apply takes it unasked.
#   CS2_UPDATE_POLL, CS2_UPDATE_TICK, CS2_UPDATE_STALL, CS2_UPDATE_TIMEOUT, CS2_UPDATE_ASK_SECS
#                                      the update's wait, in seconds (default 10, 60, 3600, 86400 and
#                                      120): between reads, between "so far" lines, with nothing moving
#                                      before it stops, in all (0 = no limit), and for an answer to the
#                                      question. A value that is not a plain number of at most 9
#                                      digits, or is 0 where 0 has no meaning, gives the
#                                      default (docs/plans/long-game-updates.md, 4.0)
set -u

# ---------------------------------------------------------------- locate the wrapper
WRAPPER_APPID=949230; WRAPPER_VAR=CS2_WRAPPER; WRAPPER_GAMEDIR=..   # this launcher's own: its game, and in the repo, its game's folder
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
QUIET="${CS2_QUIET:-0}"
# >>> launch-feedback-config (this launcher's own values)
STEPS=5
TITLE="Cities: Skylines II"
PANEL="${CS2_PANEL:-0}"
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

die() {   # fatal: alert dialog when quiet, pause-on-keypress otherwise
  echo "ERROR: $1"
  if [ "$QUIET" = "1" ]; then
    _alert "$1"
  else
    echo "(press any key to close)"; read -n1 -r
  fi
  exit 1
}

case "$WRAPPER_RC" in
  3) die "wrappers.sh is not beside the launcher, so the game's wrapper cannot be found. Run the game's setup again." ;;
  2) die "Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in $WRAPPER_VAR." ;;
esac
[ -n "$APP" ] || die "No Wine wrapper found. Install the Porting Kit Wine 11 + DXMT wrapper (see INSTALL.md), or set CS2_WRAPPER=/path/to/Wrapper.app"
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

SS="$APP/Contents/SharedSupport"
APPTAG="$(basename "$APP")"          # the wrapper's file name, whatever it is — used to scope pgrep to THIS wrapper
export WINE="$SS/wine/bin/wine64"
export WINEPREFIX="$SS/prefix"
export PATH="$SS/wine/bin:$PATH"
export DYLD_FALLBACK_LIBRARY_PATH="$APP/Contents/Frameworks:$SS/wine/lib:/usr/lib:/usr/local/lib"
# (WINEESYNC/WINEMSYNC removed 2026-08-23: stock winehq wine has never shipped esync/msync —
#  whole-source-tree grep, zero hits. They were Porting-Kit habit and did nothing here.)
export WINEDEBUG="${WINEDEBUG:--all}"
PATCH_DIR="${CS2_PATCH_DIR:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"

# >>> rosetta-preflight
# Rosetta preflight (2026-10-11, docs/plans/arm64-migration.md P0). This engine is x86_64, and a
# macOS update can remove Rosetta silently: 27.0.1 did (C69), and every launch then died with
# "Bad CPU type" where nobody saw it. Ask the engine itself first, so a future arm64 build passes
# untouched; only when it cannot run, tell a missing Rosetta apart from any other failure.
if ! wine_out="$("$WINE" --version 2>&1)"; then
  arch -x86_64 /usr/bin/true 2>/dev/null \
    || die "Rosetta 2 is not installed (a macOS update can remove it). In Terminal run: softwareupdate --install-rosetta --agree-to-license, then launch again."
  die "Wine cannot start ($WINE): ${wine_out:-no output}"
fi
# <<< rosetta-preflight

# >>> compat-note
# Outside the macOS releases this has been run on (the README's "Compatibility"), say so once per release.
# Never fatal: setup.sh already asked. The marker sits in patches/, so that it travels with that folder; where
# it cannot be written the note simply repeats.
_osv="$(sw_vers -productVersion 2>/dev/null)"; _osmaj="${_osv%%.*}"
case "$_osmaj" in
  26|27|''|*[!0-9]*) ;;
  *) if [ ! -e "$PATCH_DIR/patches/.compat-noted-$_osmaj" ]; then
       note "This Mac runs macOS $_osv, which this has not been tested on. See the README's Compatibility section."
       touch "$PATCH_DIR/patches/.compat-noted-$_osmaj" 2>/dev/null || true
     fi ;;
esac
# <<< compat-note

# Display profile (home/external vs mobile/built-in) — docs/plans/launcher-display-profiles.md
# CS2_PROFILE=home|mobile|off overrides auto-detect. Never blocks a launch: missing/failing
# helper = one warning line, boot continues untouched.
if [ -f "$PATCH_DIR/cs2-display-profile.sh" ]; then
  bash "$PATCH_DIR/cs2-display-profile.sh" || echo "WARNING: display-profile step failed — continuing with saved settings"
else
  echo "NOTE: no cs2-display-profile.sh in $PATCH_DIR — display profiles inactive."
fi

# CS2_HUD=1 — Metal's performance HUD (FPS, frame time, GPU time), plus DXMT's own stat lines
# (commit/sync/encode/render breakdown), since DXMT publishes into the same _CADeveloperHUDProperties
# overlay. This is the way to get a comparable frame-rate number on this stack; the game has no
# usable built-in counter.
[ "${CS2_HUD:-0}" = "1" ] && export MTL_HUD_ENABLED=1 && echo "Metal HUD: on"
# CS2_METALFX=1 — EXPERIMENTAL. Renders through a MetalFX spatially-upscaled swapchain; the factor
# comes from d3d11.metalSpatialUpscaleFactor (default 2). It does NOT lower the render resolution:
# it upscales the game's output toward the panel's native size. Measured on an M4 Pro (cs2 #15):
# a net LOSS at the game's own 2560x1440 (14.72 -> 14.31 FPS; 2560x1440 -> 5120x2880 upscale),
# and only worth it combined with a lowered in-game resolution (1080p: no measurable cost, cleaner
# than letting the panel stretch). Expect softer output; turn it off if anything looks wrong.
if [ "${CS2_METALFX:-0}" = "1" ]; then
  export DXMT_METALFX_SPATIAL_SWAPCHAIN=1
  echo "MetalFX spatial upscaling: on (experimental)"
fi
export SteamAppId=949230 SteamGameId=949230 SteamOverlayGameId=949230
export WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"

STEAM="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steam.exe"
GDIR="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steamapps/common/Cities Skylines II"
CL="$WINEPREFIX/drive_c/Program Files (x86)/Steam/logs/connection_log.txt"

# ---- process attribution (2026-08-24): a steam.exe re-exec'd by its own updater carries a
# Windows-style argv (C:\...\steam.exe) that no .app-path pgrep can match, and webhelper
# children always do — command lines cannot attribute a wine process to its wrapper. Open
# files can: lsof against THIS prefix is the truthful test (~30 ms per pid).
_owns() { lsof -p "$1" 2>/dev/null | grep -q "$WINEPREFIX"; }
steam_exe_up() {   # steam.exe proper (any argv style) alive in THIS prefix?
  for _p in $(pgrep -f "steam.exe" 2>/dev/null); do
    case "$(ps -o command= -p "$_p" 2>/dev/null)" in *steamwebhelper*) continue ;; esac
    _owns "$_p" && return 0
  done
  return 1
}
webhelper_up() {   # any CEF helper of THIS prefix up? (readiness signal after a fresh start)
  for _p in $(pgrep -f "steamwebhelper.exe" 2>/dev/null); do _owns "$_p" && return 0; done
  return 1
}
steam_family() {   # every steam-ish pid THIS prefix still owns (shutdown sweep)
  for _p in $(pgrep -f "steam" 2>/dev/null); do _owns "$_p" && echo "$_p"; done
}

[ -x "$WINE" ]            || die "Wine not found inside $APPTAG (expected $WINE). Is this the DXMT wrapper?"
[ -f "$STEAM" ]           || die "Steam is not installed inside $APPTAG. See INSTALL.md step 2."
[ -f "$GDIR/Cities2.exe" ] || die "Cities: Skylines II is not installed inside $APPTAG. Install it via Steam in the wrapper (INSTALL.md step 3)."

echo "Wrapper: $APPTAG"
echo "949230" > "$GDIR/steam_appid.txt"
echo "Engine: $("$WINE" --version 2>/dev/null)"

# Cities2.exe running in THIS prefix? Attributed by open files, never by command line (GOTCHAS 2026-08-24).
game_running() { local p; for p in $(pgrep -f 'Cities2\.exe' 2>/dev/null); do lsof -p "$p" 2>/dev/null | grep -q "$WINEPREFIX" && return 0; done; return 1; }
# One launcher per Wine prefix, for its whole run: every launcher that uses this prefix's Steam takes
# the same lock (until 2026-11-07 S734M's prefix was shared with sm-patch's launch-relaunched.sh; Surviving Mars
# now has its own wrapper, so the lock serialises this prefix's own launches).
# A launch while the previous launcher was still closing Steam found Steam "already running", reused
# it, and the game died as that shutdown finished: `CClientPipe::BWriteAndReadResult: BReadResult
# failed ... Fatal assert` (sm-patch, 2026-11-07). The lock is a symlink whose target is the holder's
# PID: creating one is atomic, and a launcher that died leaves a link to a dead PID, which the next
# launch clears. The functions are identical in this launcher and Surviving Mars's (the original);
# common/test-launch-lock.sh runs them and checks that the two copies still match.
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

# 0) Ensure the binary patches are applied — a game update reverts them. All are idempotent and
#    refuse to write if the pattern moved, so re-running is always safe. Step 2b calls this again
#    after it updates the game. Returns what repatch.sh returned: 3 when a fix is not out yet for this
#    build of the game (docs/plans/patch-outcomes.md, 2.3), other non-zero for any other problem.
ensure_patches() {
  local rc=0
  if [ -x "$PATCH_DIR/repatch.sh" ]; then
    RP_OUT=$(CS2_GAME_DIR="$GDIR" bash "$PATCH_DIR/repatch.sh" dxmt11 2>&1); rc=$?
    if [ "$rc" = 0 ]; then
      echo "Patches ensured (10, dxmt11 target)."
    else
      echo "WARNING: repatch reported an issue — continuing (patches are idempotent). $(printf '%s\n' "$RP_OUT" | grep -E '^(NO FIX YET FOR THIS BUILD|FAILED):' || printf '%s\n' "$RP_OUT" | tail -1)"
    fi
  else
    echo "NOTE: no repatch.sh in $PATCH_DIR — skipping the patch check. Run scripts/setup.sh to install it."
  fi
  # 0b) Badge patch (Game.dll): re-ensure after game updates — Steam replaces Game.dll and
  #     repatch.sh does not cover it (see patch-modconflict-badge.py; fail-open by design).
  if [ -f "$PATCH_DIR/patch-modconflict-badge.py" ]; then   # installed only where the player asked: setup.sh --hide-mod-badges
    BP_OUT=$(CS2_GAME_DIR="$GDIR" python3 "$PATCH_DIR/patch-modconflict-badge.py" apply 2>&1) \
      && echo "Badge patch: $(printf '%s' "$BP_OUT" | tail -1)" \
      || echo "WARNING: badge-patch check failed — continuing (cosmetic). $(printf '%s' "$BP_OUT" | head -1)"
  fi
  return $rc
}
patches_note() {   # <ensure_patches's code> <start|update>: what the player is told (docs/plans/patch-outcomes.md, 2.6)
  local s
  case "$1:$2" in
    3:start) note "Not every Mac fix is out yet for this build of the game. It may still run. See INSTALL.md, After a game update."; return 0 ;;
    *:start) note "Some patches could not be applied. Update and run setup: INSTALL.md, After a game update."; return 0 ;;
    3:update) s="The game is updated. Not every Mac fix is out yet for the new build; it may still run. See INSTALL.md, After a game update." ;;
    *) s="WARNING: some fixes did not apply to the new game build — see INSTALL.md 'After a game update'." ;;
  esac
  # after an update, from the app: an alert that waits (PD6). On 2026-11-10 this was a notification, and nobody read it
  echo "$s"
  [ "$QUIET" = 1 ] && _alert "$s" warning
  return 0
}
step 1 "Checking the Mac fixes for the game…"
ensure_patches || patches_note $? start

# 1) Steam up + FRESHLY logged in — scoped to THIS wrapper. Two wrappers can each have a Steam
#    resident, and `pgrep steamwebhelper` cannot tell them apart: webhelper children carry
#    Windows-style command lines. The PARENT steam.exe carries the unix path of its wrapper, so
#    scope on that. The fresh-login check reads THIS prefix's connection log.
fresh_login() { tail -n +$((BEFORE+1)) "$CL" 2>/dev/null | grep -qE "LogOnResponse.*'OK'|\[Logged On.*\[U:1:[1-9]"; }
signed_in() { fresh_login && webhelper_up; }
start_steam() {   # start this prefix's Steam in the background: the first start, and the sign-in wait's restarts
  BEFORE=$(wc -l < "$CL" 2>/dev/null || echo 0)
  # a stale 0-byte .crash marker makes steam.exe exit 1 and never start — clear it first
  rm -f "$WINEPREFIX/drive_c/Program Files (x86)/Steam/.crash" 2>/dev/null
  # ⚠ NEVER `nohup` here (nor `env`, `setsid`, `bash -c`). macOS PURGES DYLD_* when exec'ing a
  # SIP-protected system binary, and this engine's win32u.so has only an `@loader_path/` rpath,
  # so stripping DYLD_FALLBACK_LIBRARY_PATH leaves wine unable to load its own
  # libfreetype.dylib and Steam renders with NO TEXT. Measured 2026-08-30 — it is why Steam had
  # no glyphs for a week while the game (launched directly) was fine.
  # `disown` is a shell builtin: no exec, nothing to strip.
  "$WINE" "$STEAM" -silent -no-cef-sandbox >/dev/null 2>&1 & disown
}
BEFORE=$(wc -l < "$CL" 2>/dev/null || echo 0)
STARTED_STEAM=0
if steam_exe_up; then
  step 2 "Steam is already running…"
  tail -20 "$CL" 2>/dev/null | grep -qE "\[Logged On.*\[U:1:[1-9]|LogOnResponse.*'OK'" \
    || die "Steam is running but not logged in. Sign in in the Steam window, then relaunch."
else
  step 2 "Starting Steam and signing in…"
  start_steam
  STARTED_STEAM=1
  signin_wait 2 signed_in steam_exe_up start_steam || die "Steam did not auto-login (token expired, or it crashed). If macOS asked a question (whether wine64 may use the microphone, for one), answer it and relaunch. Otherwise sign in in Steam's own sign-in window, with \"Remember me\" ticked, then relaunch; if that window is not open, relaunch and sign in when it opens. If Steam won't start at all, reboot — a kill -9 can wedge it."
fi

# 2) Licence sync — ONLY needed when we just started Steam. Launching Cities2.exe too soon after a
#    fresh login means SteamAPI cannot verify ownership -> platform-service failure -> NRE flood
#    -> no main menu. If Steam was already up, licences are long since synced, so skip the wait.
#    45 s until 2026-11-10, a margin with no run count. That day, on the Studio, six boots with no wait at
#    all reached the menu with no such failure, and five at 15 s on the MacBook as well
#    (scripts/licence-wait-probe.sh; docs/plans/launch-experience.md, 3.6). 15 keeps a margin, and leaves
#    Steam time to refresh the game's manifest before the update check below reads it (0 or 1 s measured).
if [ "$STARTED_STEAM" = 1 ]; then
  licence_wait 3 "${CS2_LICENCE_WAIT:-}" 15
else
  echo "Steam already warm — skipping the licence wait."
fi

# 2b) Is a game update waiting? (#17) This launcher runs Steam -silent and shuts it down the moment
#     the game exits, so Steam's scheduled auto-update window never arrives: the game sat on the
#     2026-07-05 build for three months while Paradox Mods updated mods to the current one, until a
#     mod needed a type the old Game.dll lacked (GOTCHAS 2026-10-10, ledger C70). Checked after the
#     licence wait so a freshly started Steam has had time to refresh the app's manifest.
MANIFEST="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_949230.acf"
# >>> update-check — scripts/test-update-check.sh sources everything between these markers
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
UPD_DL="${MANIFEST%/*}/downloading/949230"    # where Steam stages the files of an update of this game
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
  # Forwarded to the running Steam. It validates the installed build first — our patched DLLs
  # count as mismatches, which is expected — then runs the real update. 1.6.0f1 -> 1.6.2f1 was
  # 5.1 GB and ~6.5 min (ledger 2026-10-10). No `timeout` wrapper: macOS has none, and
  # `timeout … wine` exits 127 having done nothing.
  "$WINE" "$STEAM" "steam://validate/949230" >/dev/null 2>&1 & disown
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
      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "The app has seen no progress in the game update for $(upd_mins $UPDATE_STALL), so it has stopped waiting and Cities: Skylines II will not start this time. Steam is still open. Look at the Downloads page in Steam's window: the update may be paused, waiting behind another download, or stopped because the disk is full or the internet connection is gone. Once it runs again, leave Steam open and keep the Mac awake. When Cities: Skylines II shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app."
      if [ $((waited - moved)) -ge "$UPDATE_QUIET" ]; then size=", no progress for $(upd_mins $((waited - moved)))"
      else size=$(update_size "$kb" "$top"); fi
      step 4 "Updating the game: $(upd_mins $waited) so far${size}…"
    fi
  done
  # The limit in all (24 hours of awake time unless set): Steam may still be moving, or failing in a loop, so it is
  # left to it, and the player is told how to see which.
  die "The game update is not finished after $(upd_mins $UPDATE_TIMEOUT), so Cities: Skylines II will not start this time. Steam is still open and may still be updating it: leave Steam open and keep the Mac awake. When Cities: Skylines II shows a Play button in Steam's library, do not press it: quit Steam (in Steam's menu, Steam > Exit), then start the game again from its app. If no Play button comes, look at the Downloads page in Steam's window for what holds the update up."
}
check_game_update() {
  local rc ans=play msg
  update_pending; rc=$?
  if [ "$rc" = 2 ]; then echo "NOTE: cannot read the game's Steam manifest — update check skipped."; return 0; fi
  if [ "$rc" = 1 ]; then echo "Game build $UPD_FROM is current."; return 0; fi
  msg="Steam has a game update waiting ($(upd_desc)). Mods follow the newest game version, so the installed build can break them."
  case "${CS2_UPDATE:-ask}" in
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
    note "WARNING: game update waiting ($(upd_desc)) — launching the installed build. CS2_UPDATE=apply takes it."
    return 0
  fi
  apply_game_update
  ensure_patches || patches_note $? update
}
# <<< update-check
step 4 "Checking for a game update…"
check_game_update

# 3) Launch the game DIRECTLY — NOT via `explorer /desktop` (that eats WSAD: the keyboard goes to
#    the virtual-desktop container).
#    ⚠ In the game's Options, set Display Mode = FULLSCREEN WINDOW. It is immune to the alt-tab
#    presentation freeze (dxmt#206); exclusive Fullscreen presents into a hidden swapchain after
#    you switch away, and the screen then only updates once per alt-tab.
step 5 "Starting Cities: Skylines II. The menu takes about a minute…"
"$WINE" "$GDIR/Cities2.exe" ${CS2_ARGS:-}
GAME_RC=$?

# 4) Graceful shutdown, scoped to THIS wrapper. NEVER kill -9 — that leaves a 0-byte .crash marker
#    which makes the NEXT launch exit 1. `steam -shutdown` can itself die with a floating point
#    exception, so it is not sufficient on its own.
echo "Game exited (rc=$GAME_RC). Shutting down Steam cleanly…"
# >>> stop-steam
_sd=""
if steam_exe_up || { sleep 1; steam_exe_up; }; then   # with no Steam of this prefix up, the call itself becomes a Steam client (issue #32)
  "$WINE" "$STEAM" -shutdown >/dev/null 2>&1 & _sd=$!; disown
  # the call's own process is given 60 s; only once it has gone, up to 20 looks for Steam to go
  for i in $(seq 1 60); do
    kill -0 "$_sd" 2>/dev/null || { _sd=""; break; }
    sleep 1
  done
  if [ -z "$_sd" ]; then
    for i in $(seq 1 20); do
      steam_exe_up || break
      sleep 1
    done
  fi
else
  echo "  Steam is not running: nothing to shut down."
fi
# Fallback: end the wine session for THIS prefix only. WINEPREFIX must be exported or wineserver
# targets the default prefix and silently does nothing. Also when the call is still there after its 60 s.
if steam_exe_up || [ -n "$_sd" ]; then
  echo "  Steam still resident — ending the wine session for this prefix."
  WINEPREFIX="$WINEPREFIX" "$SS/wine/bin/wineserver" -k >/dev/null 2>&1
  for i in $(seq 1 10); do
    steam_exe_up || break
    sleep 1
  done
fi
# Webhelpers can outlive steam.exe: they reparent to launchd and their Windows-style argv hides
# them from every cmdline check (6 of them survived a shutdown unseen, 2026-08-24). Sweep the
# whole family by prefix attribution.
[ -n "$_sd" ] && kill -0 "$_sd" 2>/dev/null && kill "$_sd" 2>/dev/null   # the call still there: plain TERM — NEVER kill -9
_strays="$(steam_family)"
if [ -n "$_strays" ]; then
  WINEPREFIX="$WINEPREFIX" "$SS/wine/bin/wineserver" -k >/dev/null 2>&1
  sleep 2
  _strays="$(steam_family)"
  [ -n "$_strays" ] && kill $_strays 2>/dev/null   # plain TERM — NEVER kill -9 steam
fi
# wineserver exits on its own once its clients are gone; nudge it only if it lingers
if pgrep -f "$APPTAG.*wineserver" >/dev/null 2>&1; then
  sleep 2
  WINEPREFIX="$WINEPREFIX" "$SS/wine/bin/wineserver" -k >/dev/null 2>&1
fi
_left=$(steam_family | wc -l | tr -d ' ')
echo "  Residual Steam-family processes in this prefix: ${_left:-0}"
# <<< stop-steam
note "Cities: Skylines II closed."
exit 0
