# install-core.sh -- the shared installer (docs/plans/shared-installer.md, 2.1): read with `.` by a game's
# scripts/install.sh after its settings are set, never run by itself. It parses the options, defines the
# stages a game calls in order (core_begin, core_mac, core_tools, core_space, core_wine, core_lock,
# core_steam, core_game, and core_after_setup on the line after the game's setup), and holds the copies of the
# launcher's lock and Steam helpers. It reads common/wrappers.sh, the rule for finding a wrapper. At an end that
# worked it opens 14unch3r, the signed copy or else the one built on this Mac
# (docs/plans/update-ends-in-window.md, 3.1). A game puts its own
# stages between these and after them, and gives every stage its number. No line here names a game, a size
# or a step: each comes from a setting.
# Settings the game sets first: GAME_TITLE GAME_APPID GAME_DIR GAME_EXE WRAPPER_VAR STEPS NEED_GB
# ENGINE_URL ENGINE_BYTES ENGINE_SHA WORDS_NEED WORDS_SPACE WORDS_WINE WORDS_DOWNLOAD WORDS_DONE TOOLS_PART
# STEAM_ARGS SETUP, and TAKES_DESKTOP=1 if its setup takes --desktop, and WORDS_NOFIX if its setup can exit 5
# (finished, but a fix is not out yet for this build of the game): the closing line for 5. And these functions:
#   game_wrapper   sets W, the wrapper to use or to make
#   game_env       exports its launcher's Wine environment for the wrapper at $APP (SS is its SharedSupport)
#   game_running   0 while the game runs in this prefix (its launcher's own test)
#   tools_ok       0 when Apple's Command Line Tools do what this game needs of them
#   words_play     <the step after the game's>: what to do at Steam's green Play button
# And, if the game has temporary files of its own, game_cleanup: called last at every exit, after the lock
# is released and the closing line printed. It prints nothing, never calls exit, sets neither rc nor END,
# and is safe when its stage never ran. It touches only this run's own temporary files: 14unch3r's window may
# be open by then.
# Terminal questions: 1
# (What this file itself asks the player, each only at a terminal and each answered by --yes: the contract a
# game meets, docs/plans/launcher-first-install.md, 3.6, row 7. common/test-game-contract.sh counts them.)
for _v in GAME_TITLE GAME_APPID GAME_DIR GAME_EXE WRAPPER_VAR STEPS NEED_GB ENGINE_URL ENGINE_BYTES ENGINE_SHA \
          WORDS_NEED WORDS_SPACE WORDS_WINE WORDS_DOWNLOAD WORDS_DONE TOOLS_PART STEAM_ARGS SETUP; do
  [ -n "${!_v:-}" ] || { echo "install-core.sh: the game's installer did not set $_v"; exit 1; }
done
for _f in game_wrapper game_env game_running tools_ok words_play; do
  declare -F "$_f" > /dev/null || { echo "install-core.sh: the game's installer did not define $_f"; exit 1; }
done
CORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAKE_WRAPPER="$CORE_DIR/make-wrapper.sh"
[ -f "$CORE_DIR/wrappers.sh" ] || { echo "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
. "$CORE_DIR/wrappers.sh"
# the ask and the wait for Apple's Command Line Tools, shared with the launcher's installer
# (docs/plans/launcher-first-install.md, 3.2): tools_ask and tools_wait, which core_tools calls
[ -f "$CORE_DIR/tools.sh" ] || { echo "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
. "$CORE_DIR/tools.sh"
# the install's lock (docs/plans/launcher-first-install.md, 3.8): its rule is common/updates.sh's, and the record's
# folder, where the lock lies, is the one folder common/paths.sh names. Only that folder is taken from paths.sh,
# and it is not exported: each setup this runs reads paths.sh for itself.
# 14unch3r (docs/plans/launcher-in-applications.md, 3.4; docs/plans/update-ends-in-window.md, 3.1): signed-app.sh
# finds the signed copy, and signed-get.sh tells a copy built on this Mac; both are read for on_exit's rule, and
# nothing is fetched here (the setup's builder does that).
for _f in paths.sh updates.sh signed-app.sh signed-get.sh; do
  [ -f "$CORE_DIR/$_f" ] || { echo "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
done
L1_UPDATE_DIR="$( . "$CORE_DIR/paths.sh" 2>/dev/null; printf '%s' "$L1_UPDATE_DIR" )"
. "$CORE_DIR/updates.sh"
. "$CORE_DIR/signed-app.sh"
. "$CORE_DIR/signed-get.sh"
STEAM_URLS="https://cdn.fastly.steamstatic.com/client/installer/SteamSetup.exe https://cdn.akamai.steamstatic.com/client/installer/SteamSetup.exe"
STEAM_TESTED_SHA=7d3654531c32d941b8cae81c4137fc542172bfa9635f169cb392f245a0a12bcb
POLL=5            # seconds between looks at Steam and the download
TOOLS_POLLS=720   # 60 minutes for Apple's Command Line Tools
TOOLS_PART_POLLS=24   # and two more for the part a game needs of them: Apple's package may still be writing its files
STUCK_POLLS=12    # a Steam with no client for 60 s is stuck at its box
GONE_POLLS=3      # Steam gone for this many polls in a row is gone (its updater replaces itself)
START_POLLS=120   # ten minutes for one start of Steam to bring its client up
MAX_STARTS=5
FATAL='Error: (Failed to determine download location|Steam needs to be online)'
FATAL_ONLINE='Error: Steam needs to be online'   # of the two, the one a cut path gives (docs/plans/first-run-findings.md, 2.1)
PROBE_SECS=20          # the longest the installer's own transfer from Valve's server may take
PROBE_BYTES=20000000   # that transfer counts as working from this many bytes: cuts were seen after 1.1 and 12.9 million
KILL_CMD="${L1_KILL:-kill}"   # the tests record the stray sweep's kill instead of sending it

CHECK=0; YES=0; DESKTOP=0; NO_SETUP=0; END=""
while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK=1; shift ;;
    --yes) YES=1; shift ;;
    --desktop) [ "${TAKES_DESKTOP:-0}" = 1 ] || { echo "unknown option: $1 (try --help)"; exit 2; }
               DESKTOP=1; shift ;;
    --no-setup) NO_SETUP=1; shift ;;
    -h|--help) sed -n '2,/^set -u$/p' "$0" | sed '$d'; exit 0 ;;
    *) echo "unknown option: $1 (try --help)"; exit 2 ;;
  esac
done

RHOME="$(cd "$HOME" 2>/dev/null && pwd -P)"   # the home folder as a resolved path is printed as ~ too
tilde() {
  case "$1" in
    "$HOME"|"$RHOME") printf '~' ;;
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    "$RHOME"/*) printf '~%s' "${1#"$RHOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}
stage() { echo; echo "Step $1 of $STEPS: $2"; }
say() { echo "  $*"; }
step() { :; }                           # acquire_lock's progress line: this script says its own
die() { echo "  !! $1"; exit 3; }       # acquire_lock's: the game started meanwhile
on_exit() {
  local rc=$?
  [ -n "${LOCK:-}" ] && release_lock
  [ "${INSTALL_LOCK:-0}" = 1 ] && l1u_lock_release installing   # the install's lock, under a mark of its own
  case "$END" in
    quiet) ;;
    signal) echo; echo "Stopped. Open the installer again: it carries on from here." ;;
    *) echo
       case "$rc:${WORDS_NOFIX:+set}" in
         0:*) echo "Done. Start the game from Applications: $WORDS_DONE." ;;
         4:*) echo "Open the installer again: it carries on from here." ;;
         5:set) echo "$WORDS_NOFIX" ;;
         *) echo "The install stopped. The lines above say why. Open the installer again to carry on from that step." ;;
       esac ;;
  esac
  open_window "$rc"
  declare -F game_cleanup > /dev/null && game_cleanup
}
# 14unch3r is opened once at an end that worked, so that an install ends in the window that lists the games
# (docs/plans/update-ends-in-window.md, 3.1): exit 0 with the closing line, or 5 where the game has its words
# for it. The signed copy where one is found, else the copy built on this Mac, else nothing. When the signed copy
# was not there when the install began (SIGNED_AT_START, noted by install_lock), the sentence says where it is.
# Never at a quiet end, which says no closing line: --check, --no-setup, a wrapper that is a test. Never under an
# update, whose driver opens it. It is called after the install's lock is let go: a window that opened under a
# live lock would answer every click on a game with "An install is running".
open_window() {   # <the exit code>
  local app
  [ "$END" != quiet ] || return 0
  [ "${L1_UPDATE:-}" != 1 ] || return 0
  { [ "$1" = 0 ] || { [ "$1" = 5 ] && [ -n "${WORDS_NOFIX:-}" ]; }; } || return 0
  if app="$(l1s_find)"; then
    echo
    if [ -z "${SIGNED_AT_START:-}" ]; then
      if [ "$app" = "$HOME/Applications/14unch3r.app" ]; then
        echo "14unch3r is now at ~/Applications/14unch3r.app, the Applications folder in your home folder, because this account may not change the Mac's own, and opens now. In the Finder: Go, Home, Applications."
      else
        echo "14unch3r is now at $app, the Mac's Applications folder, and opens now. If it asks about an older copy, that is the one in your home folder's Applications folder: Move to Trash leaves one 14unch3r."
      fi
    else
      echo "14unch3r opens now: it is the window that lists every game."
    fi
  elif l1s_compiled; then
    app="$HOME/Applications/14unch3r.app"   # the path l1s_compiled tests: it prints none
    echo
    echo "14unch3r opens now: it is the window that lists every game."
  else
    return 0
  fi
  open "$app"
  return 0
}
trap on_exit EXIT
# Control-C, a closed window, a kill: without these the EXIT trap saw exit code 0 and said "Done." (measured
# at the plan's NL1, 2026-11-11). Steam is not reached by any of them: it has its own process group.
on_signal() { END=signal; exit "$1"; }
trap 'on_signal 130' INT
trap 'on_signal 143' TERM
trap 'on_signal 129' HUP
[ "$CHECK" = 1 ] && END=quiet
[ "$(id -u)" = 0 ] && { echo "Do not run the installer as root (with sudo): it would leave files only root can change in your home folder."; exit 1; }

# --- copies of the launcher's own functions (cities-skylines-2/launchers/launch-cs2-dxmt11.sh);
# --- cities-skylines-2/scripts/test-install.sh holds them identical to it, and common/test-launch-lock.sh holds
# --- the lock code identical. The wrapper search, game_running and the Wine environment are the game's own.
_owns() { lsof -p "$1" 2>/dev/null | grep -q "$WINEPREFIX"; }
webhelper_up() {   # any CEF helper of THIS prefix up? (readiness signal after a fresh start)
  for _p in $(pgrep -f "steamwebhelper.exe" 2>/dev/null); do _owns "$_p" && return 0; done
  return 1
}
steam_family() {   # every steam-ish pid THIS prefix still owns (shutdown sweep)
  for _p in $(pgrep -f "steam" 2>/dev/null); do _owns "$_p" && echo "$_p"; done
}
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
acf_field() {   # first "<key>" "<value>" pair, if its value is a number of at most 18 digits; otherwise nothing
  local v
  v=$(sed -n "s/^[[:space:]]*\"$1\"[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$MANIFEST" 2>/dev/null | head -1)
  case "$v" in *[!0-9]*|???????????????????*) v= ;; esac
  echo "$v"
}

# --- this script's own
prefix_known() { [ -n "${WINEPREFIX:-}" ]; }   # an empty pattern would make _owns match every process
steam_proc_up() {   # steam.exe proper, either case (Valve's installer writes Steam.exe), holding this prefix
  local p
  for p in $(pgrep -f '[Ss]team\.exe' 2>/dev/null); do
    case "$(ps -o command= -p "$p" 2>/dev/null)" in *steamwebhelper*) continue ;; esac
    _owns "$p" && return 0
  done
  return 1
}
wsrv() { WINEPREFIX="${WINEPREFIX:?}" "$SS/wine/bin/wineserver" "$@"; }
trace() {   # steam= counts by the launcher's lower-case rule; proc= is this script's own test, which also sees Steam.exe
  [ -n "${L1_TRACE:-}" ] || return 0
  echo "$(date '+%H:%M:%S') steam=$(steam_family | wc -l | tr -d ' ') proc=$(steam_proc_up && echo yes || echo no) client=$1" >> "$L1_TRACE"
}
probe_trace() {   # <what was seen>: the one transfer's result, which no line on screen shows when Steam then comes up
  [ -n "${L1_TRACE:-}" ] || return 0
  echo "$(date '+%H:%M:%S') transfer=$PROBE $1" >> "$L1_TRACE"
}
use_wrapper() {   # <path>: the wrapper, and the game's launcher's exports for it (game_env)
  APP="$1"
  SS="$APP/Contents/SharedSupport"
  game_env
  STEAMDIR="$WINEPREFIX/drive_c/Program Files (x86)/Steam"
  BOOTLOG="$STEAMDIR/logs/bootstrap_log.txt"
  GDIR="$STEAMDIR/steamapps/common/$GAME_DIR"
  MANIFEST="$WINEPREFIX/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_$GAME_APPID.acf"
  export "$WRAPPER_VAR=$APP"
}
steam_exe() { if [ -f "$STEAMDIR/steam.exe" ]; then echo "$STEAMDIR/steam.exe"; else echo "$STEAMDIR/Steam.exe"; fi; }
start_steam() {   # its own process group, hang-up ignored: Control-C or a closed window does not reach it
  # The braces send error output away: with job control on, the forked child now and then prints bash's own
  # "child setpgid (...): Operation not permitted" before its redirections take effect (4 of 3,200 starts
  # with no terminal; 0 of 6,400 with this: docs/plans/first-run-findings.md, 2.9).
  { set -m
    ( trap '' HUP; exec "$WINE" "$(steam_exe)" $STEAM_ARGS ) < /dev/null > /dev/null 2>&1 & disown
    set +m; } 2> /dev/null
}
end_steam() {   # wineserver -k for this prefix, then up to 10 s until nothing holds it
  local i=0
  wsrv -k > /dev/null 2>&1
  while [ "$i" -lt 10 ] && [ -n "$(steam_family)" ]; do sleep 1; i=$((i + 1)); done
}
game_state() {   # installed | update | absent | partial
  local f
  [ -f "$GDIR/$GAME_EXE" ] || { echo absent; return; }
  [ -f "$MANIFEST" ] || { echo partial; return; }
  f="$(acf_field StateFlags)"
  case "$f" in ''|*[!0-9]*) echo partial; return ;; esac
  if [ "$f" = 4 ]; then echo installed
  elif [ $((f & 4)) -ne 0 ]; then echo update
  else echo partial; fi
}

STARTS=0; PROBED=0   # the starts of Steam in this run, and whether its one transfer was made: both outlive a call
start_until_up() {   # 0 = the client is up; 1 = five starts in this run and no client; 2 = "needs to be online"
  # before the transfer was made: that Steam is ended and none is started. LOG_FROM is the number of the log's
  # last line before the last start.
  local i gone
  while [ "$STARTS" -lt "$MAX_STARTS" ]; do
    STARTS=$((STARTS + 1))
    rm -f "$STEAMDIR/.crash"
    LOG_FROM=0; [ -f "$BOOTLOG" ] && LOG_FROM="$(wc -l < "$BOOTLOG" | tr -d ' ')"   # no log before Steam's first start
    start_steam
    i=0; gone=0
    while [ "$i" -lt "$START_POLLS" ]; do
      sleep "$POLL"; i=$((i + 1))
      if webhelper_up; then trace up; return 0; fi
      trace no
      if tail -n +"$((LOG_FROM + 1))" "$BOOTLOG" 2>/dev/null | grep -Eq "$FATAL"; then
        end_steam
        [ "$PROBED" = 0 ] && tail -n +"$((LOG_FROM + 1))" "$BOOTLOG" 2>/dev/null | grep -q "$FATAL_ONLINE" && return 2
        continue 2
      fi
      if steam_proc_up; then gone=0
      else gone=$((gone + 1)); [ "$gone" -ge "$GONE_POLLS" ] && continue 2
      fi
    done
    end_steam
  done
  return 1
}
# Both fatal lines are cured by another start now and then, so neither says the path to Valve is cut. One
# transfer of the installer's own says it, once in a run, after the first "needs to be online".
update_probe() {   # sets PROBE: cut | none (no network) | working | unknown
  local url size rc
  PROBED=1; PROBE=unknown
  # the largest file Steam asked for since its last start: a small one passes whole on a path that cuts.
  # Steam's log ends every line in a carriage return, and curl refuses an address that carries one.
  url="$(tail -n +"$((LOG_FROM + 1))" "$BOOTLOG" 2>/dev/null | tr -d '\r' | sed -n 's/.*Add pending download: //p' \
    | grep -E '^https://[A-Za-z0-9.-]+\.steamstatic\.com/(client/)?[A-Za-z0-9._-]+_[0-9]+$' \
    | awk -F_ '$NF + 0 > max { max = $NF + 0; u = $0 } END { if (u != "") print u }')"
  [ -n "$url" ] || { probe_trace "no address"; return 0; }
  # -q: the player's own curl settings are not read. -f: an error page is not a transfer that worked.
  size="$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 --globoff -fsSL --max-time "$PROBE_SECS" \
    -o /dev/null -w '%{size_download}' -- "$url" 2> /dev/null)"; rc=$?
  case "$size" in ''|*[!0-9]*) size=0 ;; esac
  case "$rc" in
    18|56|92) PROBE=cut ;;
    6|7) PROBE=none ;;
    0|28) [ "$size" -ge "$PROBE_BYTES" ] && PROBE=working ;;
  esac
  probe_trace "exit=$rc bytes=$size"
}
on_tunnel() { route -n get default 2>/dev/null | awk '$1 == "interface:" { print $2 }' | grep -q '^utun'; }
update_words() {   # <update_probe's result>: Steam's own update did not arrive. No line of Steam's log is shown
  local later="   Open the installer again in a few minutes. It carries on from this step."
  case "$1" in
    cut) say "!! Steam could not download its own update: the connection to Valve's server keeps being cut."
         if on_tunnel; then
           say "   This Mac is using a VPN, which may be the cause. Change the VPN's server or pause it,"
           say "   then open the installer again. It carries on from this step."
         else say "$later"
         fi ;;
    none) say "!! Steam could not download its own update: this Mac cannot reach Valve's server."
          say "   Check the network, then open the installer again. It carries on from this step." ;;
    working) say "!! Steam could not download its own update, although this Mac reaches Valve's server."
             say "$later" ;;
    *) say "!! Steam could not download its own update."
       say "$later" ;;
  esac
  say "   Steam's own log, if you ask for help: $(tilde "$BOOTLOG")"
  END=quiet   # the closing line for 4 would say "open the installer again" a second time
}
other_steam() {   # a Steam for Windows that is not this prefix's: its wrapper's name, or "another Wine prefix"
  local p o f
  for p in $(pgrep -f '[Ss]team\.exe' 2>/dev/null); do
    case "$(ps -o command= -p "$p" 2>/dev/null)" in *steamwebhelper*) continue ;; esac
    _owns "$p" && continue
    o="$(lsof -p "$p" 2>/dev/null)"
    case "$o" in *drive_c*) ;; *) continue ;; esac   # not a Wine program: a line that only names steam.exe
    f="$(printf '%s\n' "$o" | sed -n 's#.* \(/.*\.app\)/Contents/SharedSupport/prefix.*#\1#p' | head -n 1)"
    if [ -n "$f" ]; then basename "$f"; else echo "another Wine prefix"; fi
    return 0
  done
}

# --- the stages, in the order a game calls them; each takes its step number
# One install at a time, whatever the game (docs/plans/launcher-first-install.md, 3.8): each install starts a
# Steam, and one Steam at a time can use an account. The lock is the link `installing` in the record's folder,
# taken here and let go by on_exit at every exit; a pasted line and an install started from 14unch3r both come
# through here. Under an update the driver holds `updating` for the whole run and has already looked, so no
# lock is taken: but L1_UPDATE=1 is believed only while an update's lock is live. An install and an update keep
# out of each other's way: each takes its own lock first and then looks at the other's, so of two that start
# together at least one stops. The record's folders are made here when they are not there (a game's line
# pasted on a Mac with nothing has none yet), by the setups' own rule; one that is not the player's own stops
# the install here, before anything is downloaded.
install_lock() {
  local d who=""
  SIGNED_AT_START="$(l1s_find)" || SIGNED_AT_START=""   # for open_window: before anything of this run could bring one
  if [ "${L1_UPDATE:-}" = 1 ] && l1u_lock_live updating; then return 0; fi
  for d in "$(dirname "$L1_UPDATE_DIR")" "$L1_UPDATE_DIR" "$L1_UPDATE_DIR/installed"; do
    if [ -e "$d" ] || [ -L "$d" ]; then
      _l1u_own1 "$d" || { say "!! $d is not a folder of your own that only you can write to. In Terminal: chmod go-w \"$d\", then try again."; exit 1; }
    fi
  done
  for d in "$(dirname "$L1_UPDATE_DIR")" "$L1_UPDATE_DIR" "$L1_UPDATE_DIR/installed"; do
    [ -d "$d" ] || { mkdir -p "$d" && chmod go-w "$d"; } || { say "!! $d could not be made."; exit 1; }
  done
  if ! l1u_lock_take installing; then
    l1u_lock_live installing && who=" (process $L1U_HOLDER)"
    say "!! Another install is running in another Terminal window$who. Wait for it to finish, then open the installer again."
    exit 3
  fi
  INSTALL_LOCK=1
  if l1u_lock_live updating; then   # looked at only now, after the take; on_exit lets `installing` go
    say "!! An update of 1launcher is running in another Terminal window (process $L1U_HOLDER). Wait for it to finish, then open the installer again."
    exit 3
  fi
  # which game: written beside its place and renamed over it, so that no reader meets half a line
  printf '%s\n' "$GAME_APPID" > "$L1_UPDATE_DIR/.installing-game.$$" 2>/dev/null \
    && mv -f "$L1_UPDATE_DIR/.installing-game.$$" "$L1_UPDATE_DIR/installing-game" 2>/dev/null
  return 0
}
core_begin() {   # the opening lines, the wrapper chosen, the running-game refusal, the install's lock, caffeinate
echo "$GAME_TITLE for Apple Silicon Macs: the installer"
echo "You need a Steam account that owns the game, $WORDS_NEED."
echo "You can open the installer again at any point: it carries on from where it stopped."
if [ -n "${!WRAPPER_VAR:-}" ]; then
  case "${!WRAPPER_VAR}" in /*) ;; *) END=quiet; echo "$WRAPPER_VAR must be an absolute path: ${!WRAPPER_VAR}"; exit 2 ;; esac
fi
# Who gave the variable (docs/plans/wrapper-names.md, 3.2): use_wrapper exports it below whatever the player did,
# so each setup this runs reads this to tell a wrapper the player named from one the installer chose.
if [ -n "${!WRAPPER_VAR:-}" ]; then L1_WRAPPER_GIVEN=1; else L1_WRAPPER_GIVEN=0; fi
export L1_WRAPPER_GIVEN
unset WINEPREFIX LOCK
game_wrapper
if [ -d "$W" ]; then
  W="$(cd "$W" && pwd -P)"
  if [ ! -x "$W/Contents/SharedSupport/wine/bin/wine64" ] || [ ! -x "$W/Contents/SharedSupport/wine/bin/wineserver" ] \
     || [ ! -d "$W/Contents/SharedSupport/prefix" ]; then
    say "!! $(tilde "$W") looks incomplete: it has no Wine or no prefix. Move it to the Trash, then open the installer again."
    exit 1
  fi
  use_wrapper "$W"
  LOCK="$WINEPREFIX/.launcher.lock"
  h="$(lock_holder)"
  if [ -n "$h" ] && [ "$h" != "$$" ] && kill -0 "$h" 2>/dev/null; then
    say "!! Another launch or install is using this wrapper (process $h). Wait for it to finish, then try again."
    exit 3
  fi
  unset LOCK
fi
if prefix_known && game_running; then say "!! The game is running. Quit it, then open the installer again."; exit 3; fi
[ "$CHECK" = 0 ] && install_lock   # after the refusals above, before anything is downloaded; --check changes nothing
[ "$CHECK" = 0 ] && { caffeinate -i -w $$ > /dev/null 2>&1 & }
[ "$CHECK" = 0 ] && say "The Mac is kept awake while this runs."
}
core_mac() {
stage "$1" "This Mac"
args="--mac-only"; [ "$YES" = 1 ] && args="$args --yes"; [ "$CHECK" = 1 ] && args="$args --check"
bash "$SETUP" $args; rc=$?
if [ "$rc" = 1 ]; then
  echo
  say "Rosetta 2 is Apple's translator for Intel programs. The game cannot run without it, and this Mac does not have it."
  say "Installing it accepts Apple's licence for it."
  if [ "$CHECK" = 1 ]; then say "The installer would offer to install it."
  else
    ans=n
    if [ "$YES" = 1 ]; then ans=y
    elif [ -t 0 ]; then printf '  To install it now, type y and press Return. Anything else stops here. '; read -r ans || ans=n
    fi
    case "$ans" in
      y|Y) softwareupdate --install-rosetta --agree-to-license || { say "!! Rosetta could not be installed."; exit 1; }
           bash "$SETUP" --mac-only --yes > /dev/null 2>&1 || { say "!! Rosetta is still missing."; exit 1; }
           say "Rosetta 2: OK" ;;
      *) say "To install it later, run this in Terminal:  softwareupdate --install-rosetta --agree-to-license"; exit 3 ;;
    esac
  fi
elif [ "$rc" != 0 ]; then
  [ "$rc" = 3 ] && END=quiet   # a Mac the game cannot run on: setup has said why, and opening the installer again cannot help
  say "!! the check of this Mac failed (exit $rc)"; exit 1
fi
}
core_tools() {
stage "$1" "Apple's Command Line Tools"
if xcode-select -p > /dev/null 2>&1; then   # first: without the tools, running one of them opens Apple's window itself
  tools_ok || { say "!! Apple's Command Line Tools are installed, but their $TOOLS_PART does not run. Reinstall them, then open the installer again."; exit 1; }
  say "OK"
elif [ "$CHECK" = 1 ]; then say "missing: the installer would ask Apple for them"
else
  tools_ask   # common/tools.sh: the request, and what it says when Apple took it and when not
  _tw=0; tools_wait tools_ok || _tw=$?
  [ "$_tw" = 1 ] && { say "Apple's Command Line Tools are not installed yet."; exit 4; }
  [ "$_tw" = 0 ] || { say "!! Apple's Command Line Tools are installed, but their $TOOLS_PART does not run. Reinstall them, then open the installer again."; exit 1; }
  say "OK"
fi
}
core_space() {
# A finished install needs no room for a new one: nothing is said when a wrapper exists and the game is in it
# (installed, or waiting for a game update). prefix_known is asked first: without a wrapper use_wrapper has
# not run, and what game_state reads is unset.
if prefix_known; then case "$(game_state)" in installed|update) return 0 ;; esac; fi
FREE_KB="$(df -k "$HOME" 2>/dev/null | awk 'NR == 2 { print $4 }')"
case "$FREE_KB" in ''|*[!0-9]*) ;; *)
  if [ "$((FREE_KB / 1024 / 1024))" -lt "$NEED_GB" ]; then
    echo; say "CAUTION: $((FREE_KB / 1024 / 1024)) GB free. $WORDS_SPACE"
  fi ;;
esac
}
core_wine() {
stage "$1" "Wine, which runs Windows programs ($WORDS_WINE)"
if [ -d "$W" ]; then say "OK: $(tilde "$W")"
  # closed to the Mac's other accounts before anything of Wine or Steam runs in it (docs/plans/wrapper-modes.md, 3.3);
  # make-wrapper.sh closes a new one. Only an entry that is not the player's stops the installer
  _cl_rc=0
  if [ "$CHECK" = 1 ]; then _cl="$(l1w_close_say "$W" --check)" || _cl_rc=$?; else _cl="$(l1w_close_say "$W")" || _cl_rc=$?; fi
  [ "$_cl_rc" != 1 ] || { say "!! $_cl The installer stops here."; exit 1; }
  [ -z "$_cl" ] || printf '%s\n' "$_cl" | sed 's/^/  /'
elif [ "$CHECK" = 1 ]; then bash "$MAKE_WRAPPER" $(engine_opts) --wrapper "$W" --mark game "$GAME_APPID" --check; rc=$?; [ "$rc" = 3 ] && exit 3
else
  bash "$MAKE_WRAPPER" $(engine_opts) --wrapper "$W" --mark game "$GAME_APPID"; rc=$?
  [ "$rc" = 3 ] && exit 3
  [ "$rc" = 0 ] || exit 1
  W="$(cd "$W" && pwd -P)"
  use_wrapper "$W"
fi
}
core_after_setup() {   # <setup's exit code>: returns it, with APP, WINEPREFIX and LOCK naming the wrapper where setup left it
  # Setup may have renamed the wrapper (common/move-wrappers.sh); the exit trap's release_lock must find the
  # installer's own link in it. Asked with the game's variable unset, which the installer exported itself.
  local w
  if [ "${L1_WRAPPER_GIVEN:-1}" = 0 ] && [ -n "${LOCK:-}" ]; then
    w="$(unset "$WRAPPER_VAR"; l1w_find game "$GAME_APPID" 2> /dev/null)"
    if [ -n "$w" ] && [ -d "$w/Contents/SharedSupport/prefix" ]; then
      APP="$w"; SS="$APP/Contents/SharedSupport"; WINEPREFIX="$SS/prefix"; LOCK="$WINEPREFIX/.launcher.lock"
    fi
  fi
  return "$1"
}
engine_opts() { printf '%s\n' --engine-url "$ENGINE_URL" --engine-bytes "$ENGINE_BYTES" --engine-sha "$ENGINE_SHA"; }   # no space in any pin
core_lock() {
if [ "$CHECK" = 0 ]; then
LOCK="$WINEPREFIX/.launcher.lock"
  acquire_lock 1 || { say "!! Another launch or install is using this wrapper (process $(lock_holder)). Wait for it to finish, then try again."; exit 3; }
fi
}
core_steam() {
stage "$1" "Steam for Windows"
if [ -f "$STEAMDIR/steam.exe" ] || [ -f "$STEAMDIR/Steam.exe" ]; then say "OK"
elif [ "$CHECK" = 1 ]; then say "would be downloaded from Valve and installed in the wrapper"
else
  D="$(mktemp -d "${TMPDIR:-/tmp}/1launcher-steam.XXXXXX")" || { say "!! a temporary folder could not be made"; exit 1; }
  got=0; try=0
  for u in $STEAM_URLS; do   # curl's own words go to a file: for an address that failed before one that worked they say nothing true
    try=$((try + 1))
    curl --proto '=https' --tlsv1.2 -fsSL --retry 2 -o "$D/SteamSetup.exe" "$u" 2> "$D/curl-$try.err" && { got=1; break; }
  done
  if [ "$got" = 0 ]; then
    say "!! Steam's installer could not be downloaded from Valve. Check the network, then open the installer again."
    cat "$D"/curl-*.err 2>/dev/null | sed 's/^/     /'
    rm -rf "$D"; exit 1
  fi
  sz="$(stat -f %z "$D/SteamSetup.exe")"
  if [ "$sz" -le 1048576 ] || [ "$(head -c 2 "$D/SteamSetup.exe")" != MZ ] || ! grep -q -a 'Valve Corp' "$D/SteamSetup.exe"; then
    rm -rf "$D"; say "!! the file downloaded from Valve is not Steam's installer (a cut download, or an error page)"; exit 1
  fi
  s="$(shasum -a 256 "$D/SteamSetup.exe" | awk '{ print $1 }')"
  say "Steam's installer: $sz bytes, sha256 $s"
  [ "$s" = "$STEAM_TESTED_SHA" ] || say "CAUTION: this is a newer installer from Valve than the one this was tested with."
  "$WINE" "$D/SteamSetup.exe" /S > /dev/null 2>&1; rc=$?
  wsrv -w > /dev/null 2>&1
  rm -rf "$D"
  [ "$rc" = 0 ] || { say "!! Steam's installer exited $rc"; exit 1; }
  if [ -f "$STEAMDIR/steam.exe" ] || [ -f "$STEAMDIR/Steam.exe" ]; then say "OK"
  else say "!! Steam's installer left no steam.exe"; exit 1; fi
fi
}
core_game() {
stage "$1" "The game"
STATE="$(game_state)"
case "$STATE" in
  installed) say "OK" ;;
  update) say "Steam has a game update waiting. The game's app offers it at the next start." ;;
  *)
    # One Steam at a time may use a Steam account: a second one pushes the first out, and the one pushed out
    # skips its cloud upload. This sees a Steam for Windows of another prefix on this Mac, and nothing else.
    other="$(other_steam)"
    if [ -n "$other" ] && [ "$CHECK" = 1 ]; then say "Steam is open in $other: the installer would stop here until it is quit."
    elif [ -n "$other" ]; then
      say "!! Steam is open in $other. Quit it, then open the installer again."
      say "   Only one Steam at a time can use a Steam account, and the one that is pushed out skips its cloud upload."
      exit 3
    fi
    if [ "$CHECK" = 1 ]; then say "not installed: would start Steam and wait for you to sign in and press Install"; else
    up=0
    if webhelper_up; then up=1; say "Steam for Windows is open."
    else
      say "Steam for Windows is starting. The first time, a small window that says \"Updating Steam...\" shows"
      say "Steam downloading its own update: leave it, and do not press its Cancel. A box headed"
      say "\"Steam - Fatal Error\" can also appear once or twice and close again: click nothing in it."
    fi
    if [ "$up" = 1 ]; then :
    elif steam_proc_up; then   # a Steam already there: up, or stuck at its box
      i=0
      while [ "$i" -lt "$STUCK_POLLS" ]; do
        sleep "$POLL"; i=$((i + 1))
        webhelper_up && { up=1; break; }
      done
      [ "$up" = 1 ] || end_steam
    fi
    if [ "$up" = 0 ]; then
      start_until_up; rc=$?
      if [ "$rc" = 2 ]; then
        update_probe
        case "$PROBE" in cut|none) update_words "$PROBE"; exit 4 ;; esac
        start_until_up || { end_steam; update_words "$PROBE"; exit 4; }
      elif [ "$rc" != 0 ]; then
        end_steam
        say "!! Steam did not start after $MAX_STARTS tries. The last lines of its log:"
        tail -n 20 "$BOOTLOG" 2>/dev/null | sed 's/^/     /'
        exit 1
      fi
    fi
    cat << WORDS
  When Steam's sign-in window appears:
    1. Sign in with the Steam account that owns $GAME_TITLE. Tick "Remember me".
       Steam may ask for a code from your email or the Steam app on your phone.
    2. Click Library, then $GAME_TITLE, then the blue Install button, then Install.
       $WORDS_DOWNLOAD
WORDS
    words_play "$(( $1 + 1 ))"
    echo "  Leave this window open. The Mac is kept awake while it runs."
    gone=0; last=""; said_wait=""; said_ready=""
    while :; do
      [ "$(game_state)" = installed ] && break
      if [ ! -f "$MANIFEST" ]; then
        [ -n "$said_wait" ] || { say "Waiting for you to choose Install in Steam"; said_wait=1; }
      else
        to="$(acf_field BytesToDownload)"; done_b="$(acf_field BytesDownloaded)"
        case "$to" in ''|*[!0-9]*) to=0 ;; esac
        case "$done_b" in ''|*[!0-9]*) done_b=0 ;; esac
        if [ "$to" = 0 ]; then
          [ -n "$said_ready" ] || { say "Steam is getting the download ready"; said_ready=1; }
        else
          pct="$(awk -v d="$done_b" -v t="$to" 'BEGIN { printf "%d", d * 100 / t }')"
          if [ "$pct" != "$last" ]; then
            say "$(awk -v d="$done_b" -v t="$to" 'BEGIN { printf "%.1f of %.1f GB (%d%%)", d / 1e9, t / 1e9, d * 100 / t }')"
            last="$pct"
          fi
        fi
      fi
      if steam_proc_up || webhelper_up; then gone=0
      else
        gone=$((gone + 1))
        [ "$gone" -ge "$GONE_POLLS" ] && { say "Steam closed before the game finished downloading."; exit 4; }
      fi
      sleep "$POLL"
      trace download
    done
    say "The game is installed. Closing Steam."
    "$WINE" "$(steam_exe)" -shutdown > /dev/null 2>&1
    i=0; while [ "$i" -lt 20 ] && steam_proc_up; do sleep 1; i=$((i + 1)); done
    if steam_proc_up; then
      wsrv -k > /dev/null 2>&1
      i=0; while [ "$i" -lt 10 ] && steam_proc_up; do sleep 1; i=$((i + 1)); done
    fi
    strays="$(steam_family)"
    if [ -n "$strays" ]; then
      wsrv -k > /dev/null 2>&1
      sleep 2
      strays="$(steam_family)"
      [ -n "$strays" ] && $KILL_CMD $strays 2>/dev/null   # plain TERM, never -9: a 0-byte .crash stops the next start
    fi
    wsrv -w > /dev/null 2>&1 &
    w=$!; i=0; while kill -0 "$w" 2>/dev/null && [ "$i" -lt 15 ]; do sleep 1; i=$((i + 1)); done
    say "OK"
    fi ;;
esac
}
