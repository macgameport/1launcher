#!/bin/bash
# setup.sh -- the last step of an install of Surviving the Aftermath, and the way to update one
# (docs/plans/surviving-the-aftermath-install.md, 3.5). It fits the game's wrapper (tools/fit-wrapper.sh), puts
# the launcher where the game's app keeps it, builds the app, and builds 14unch3r, the window that lists every game.
#
#   bash scripts/setup.sh              # fit the wrapper, copy the launcher, build the app and 14unch3r
#   bash scripts/setup.sh --check      # say what it would do, change nothing
#   bash scripts/setup.sh --yes        # do not stop to ask when this Mac is outside what has been tested
#   bash scripts/setup.sh --mac-only   # check this Mac only (Apple Silicon, macOS, Rosetta), then stop
#
#   exit 0 = done (or, with --mac-only, this Mac is ready); 1 = something failed or is missing, said which
#   (with --mac-only: only Rosetta 2 is missing); 2 = a wrong option; 3 = it will not go on: an Intel Mac, the
#   game running, a launch or an install using the wrapper, or something of Wine holding a wrapper that must
#   be changed.
#
# It is Surviving Mars's setup (surviving-mars-relaunched/scripts/setup.sh) with this game's names and these
# differences: a macOS below 14 is a caution and the question, not a stop; the running game is found as the
# launcher finds it, by the program's name among the processes whose open files are in the wrapper's prefix,
# and is asked for only when a wrapper was found; no wrapper is renamed (the game never had an old name); and
# tools/fit-wrapper.sh is run on the wrapper found, after it has been closed to the Mac's other accounts and
# before anything is copied. Its exit 5 (the video fix does not fit this wrapper's Wine) does not stop setup:
# everything else is done, and its line is said once more, last.
#
# The app runs a copy. The launcher, common/wrappers.sh and tools/fit-wrapper.sh are copied into the game's
# state folder, ~/Library/Application Support/1launcher/surviving-the-aftermath/, and the app is built to run
# that copy. So an app made by the installer does not need the folder it was installed from. After `git pull`,
# a maintainer runs setup again. A copy is never written over a file in place: it is written beside it and
# renamed over it, because a launcher goes on reading its own file after the game exits. Nothing runs the
# copy of fit-wrapper.sh by itself: it is there for the player who wants the video fix off or on again.
#
# Setup also keeps the record of which version this was (docs/plans/built-in-update.md, 3.1 and 3.3):
# common/updates.sh is copied into the folder `bash common/paths.sh` prints as L1_UPDATE_DIR, a file update-dir
# beside the launcher names that folder, and before the closing words one line is written to its
# installed/684450. A run with --check or --mac-only touches nothing of that folder. After a build of 14unch3r
# that worked, the window's own version is recorded there too, in the file `launcher`
# (docs/plans/launcher-first-install.md, 3.5); not with STA_APP set, where the window is built in another folder.
#
# The wrapper is found by common/wrappers.sh, by the marker in its Info.plist.
#
# Read from the environment: STA_VIA_INSTALLER=1, set by scripts/install.sh, which holds the wrapper's lock
# while it runs setup and has already asked the question about this Mac, and L1_WRAPPER_GIVEN, which says
# whether the player named the wrapper; STA_STATE, STA_APP and STA_WRAPPER, which name another state folder, app
# and wrapper (tests). With STA_APP set, 14unch3r is built in that app's folder.
# Terminal questions: 1
# (What this file itself asks the player, each only at a terminal and each answered by --yes: the contract a
# game meets, docs/plans/launcher-first-install.md, 3.6, row 7. common/test-game-contract.sh counts them.)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
GAME_ROOT="$(cd "$HERE/.." && pwd)"
REPO="$(cd "$GAME_ROOT/.." && pwd)"
TESTED=27   # the macOS this has been run on (README.md, "What it assumes")

MAC_ONLY=0; YES=0; CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --mac-only) MAC_ONLY=1; shift ;;
    --yes) YES=1; shift ;;
    --check) CHECK=1; shift ;;
    -h|--help) sed -n '2,/^set -u$/p' "$0" | sed '$d'; exit 0 ;;
    *) echo "unknown option: $1 (try --help)"; exit 2 ;;
  esac
done
[ "$(id -u)" = 0 ] && { echo "  !! Do not run setup as root (with sudo): it would leave files only root can change in your home folder."; exit 1; }

say() { printf "  %-28s %s\n" "$1" "$2"; }
# a path as printed: the home folder as ~, so that output pasted into an issue does not carry the user's name
tilde() { case "$1" in "$HOME") printf '~' ;; "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;; *) printf '%s' "$1" ;; esac; }

# --- this Mac
[ "$(uname -s)" = Darwin ] || { echo "  !! This only runs on macOS."; exit 3; }
cautions=0
# sysctl, not uname -m: in a shell that itself runs under Rosetta, uname says x86_64 on Apple Silicon
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" != 1 ]; then
  echo "  !! This Mac has an Intel processor. Wine for this game needs an Apple Silicon Mac (M1 or later)."
  exit 3
fi
say "Apple Silicon" "OK"
OSV="$(sw_vers -productVersion 2>/dev/null)"; OSMAJ="${OSV%%.*}"
case "$OSMAJ" in
  ''|*[!0-9]*) say "macOS version" "CAUTION"; echo "      -> it could not be read, so this Mac cannot be compared with what has been tested."; cautions=1 ;;
  *) if [ "$OSMAJ" = "$TESTED" ]; then say "macOS $OSV" "OK (tested)"
     elif [ "$OSMAJ" -gt "$TESTED" ]; then
       say "macOS $OSV" "CAUTION"; cautions=1
       echo "      -> newer than anything this has been run on. Apple has said macOS $TESTED is the last release with general Rosetta support."
     elif [ "$OSMAJ" -ge 14 ]; then
       say "macOS $OSV" "CAUTION"; cautions=1
       echo "      -> older than anything this has been run on (macOS $TESTED). It may work: the minimum of DXMT, the graphics layer, is macOS 14."
     else
       say "macOS $OSV" "CAUTION"; cautions=1
       echo "      -> below the minimum of DXMT, the graphics layer (macOS 14)."
     fi ;;
esac
ROSETTA=1; arch -x86_64 /usr/bin/true 2>/dev/null || ROSETTA=0
if [ "$ROSETTA" = 1 ]; then say "Rosetta 2" "OK"; else say "Rosetta 2" "MISSING"; fi
if [ "$cautions" -gt 0 ]; then
  echo "  This Mac is outside what this project has been tested on. Setup can go on; the game may still not start."
  if [ "$YES" = 0 ] && [ "$CHECK" = 0 ] && [ "${STA_VIA_INSTALLER:-0}" != 1 ] && [ -t 0 ]; then
    printf '  Press Return to continue, or Control-C to stop. (--yes skips this question.) '
    read -r _ || true
  fi
fi
if [ "$MAC_ONLY" = 1 ]; then   # scripts/install.sh, step 1: this Mac alone
  [ "$ROSETTA" = 1 ] || exit 1
  exit 0
fi
[ "$ROSETTA" = 1 ] || { echo "      -> the game cannot run without it. Install it:  softwareupdate --install-rosetta --agree-to-license"; exit 1; }

# --- the wrapper, found by common/wrappers.sh. Its file is looked for first, in the own-files words: without
#     it the first call would fail as a shell error. Under the installer, which exports STA_WRAPPER itself, the
#     variable says nothing about the player: L1_WRAPPER_GIVEN does, and when it is 0 the variable is dropped.
for f in "$REPO/common/wrappers.sh"; do
  [ -f "$f" ] || { echo "  !! setup's own files are missing ($(tilde "$f")). Open the installer again, or run setup from a whole checkout."; exit 1; }
done
# the record's files (docs/plans/built-in-update.md, 3.3), in a loop of their own: the one above is as older tests know it
for f in "$REPO/common/paths.sh" "$REPO/common/updates.sh" "$REPO/common/games.tsv"; do
  [ -f "$f" ] || { echo "  !! setup's own files are missing ($(tilde "$f")). Open the installer again, or run setup from a whole checkout."; exit 1; }
done
. "$REPO/common/wrappers.sh"
[ "${STA_VIA_INSTALLER:-0}" = 1 ] && [ "${L1_WRAPPER_GIVEN:-}" = 0 ] && unset STA_WRAPPER
find_wrapper() {   # sets WRAPPER and GAME; exits 1 when two wrappers carry the game's marker, before anything is changed
  local rc=0
  WRAPPER="$(l1w_find game 684450)" || rc=$?
  if [ "$rc" = 2 ]; then echo "  !! Setup stops here, before it changes anything: two wrappers carry the game's marker (the lines above)."; exit 1; fi
  [ "$rc" = 0 ] || WRAPPER=""
  GAME="$WRAPPER/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath"
}
find_wrapper

# --- what must not be happening: the game running, or a launch or an install using the wrapper
# --- the launcher's own function (launch-aftermath.sh); scripts/test-setup.sh holds it identical. It reads
#     WINEPREFIX: with none it would take the game in any wrapper for this one's, so it is asked for only when a
#     wrapper was found, with that wrapper's prefix.
game_running() { local p; for p in $(pgrep -f 'Aftermath64\.exe' 2>/dev/null); do lsof -p "$p" 2>/dev/null | grep -qF "$WINEPREFIX/" && return 0; done; return 1; }
[ -z "$WRAPPER" ] || WINEPREFIX="$WRAPPER/Contents/SharedSupport/prefix"
if [ -n "$WRAPPER" ] && game_running; then echo "  !! The game is running. Quit it, then run setup again."; exit 3; fi
h="$(readlink "$WRAPPER/Contents/SharedSupport/prefix/.launcher.lock" 2>/dev/null)"
if [ -n "$h" ] && kill -0 "$h" 2>/dev/null; then
  # the installer holds the lock while it runs setup: its lock, and no other, is passed
  if [ "${STA_VIA_INSTALLER:-0}" != 1 ] || [ "$h" != "$PPID" ]; then
    echo "  !! A launch or an install is using the game's wrapper (process $h). Wait for it to finish, then run setup again."
    exit 3
  fi
fi
# --- the wrapper, closed to the Mac's other accounts (docs/plans/wrapper-modes.md, 3.3): looked at here, and closed
# below, after --check has stopped. An entry in it that is not the player's stops setup.
CL_RC=0; CL_OUT=""
closing_said() {   # says what l1w_close_say said, and stops on its 1
  [ "$CL_RC" != 1 ] || { echo "  !! $CL_OUT"; echo "     Setup stops here, before it moves or copies anything."; exit 1; }
  [ -z "$CL_OUT" ] || printf '%s\n' "$CL_OUT" | sed 's/^/  /'
}
CL_OUT="$(l1w_close_say "$WRAPPER" --check)" || CL_RC=$?; closing_said

# --- the state folder: the user's own, and nobody else may write to it
STATE="${STA_STATE:-$HOME/Library/Application Support/1launcher/surviving-the-aftermath}"
APP="${STA_APP:-$HOME/Applications/Surviving the Aftermath.app}"
# the record's folder (docs/plans/built-in-update.md, 3.1): common/paths.sh says where, and only that is taken from
# it: the state folder stays as the line above gives it
L1_UPDATE_DIR="$( . "$REPO/common/paths.sh" 2>/dev/null; printf '%s' "$L1_UPDATE_DIR" )"
own_folder() {   # <folder>: 0 when it is a real folder of this user's that group and others cannot write to
  [ -d "$1" ] && [ ! -L "$1" ] || return 1
  [ "$(stat -f %u "$1")" = "$(id -u)" ] || return 1
  case "$(stat -f %Lp "$1")" in *[2367]?|*[2367]) return 1 ;; esac
  return 0
}
for d in "$STATE" "$STATE/tools"; do
  if [ -e "$d" ] || [ -L "$d" ]; then
    own_folder "$d" || { echo "  !! $(tilde "$d") is not a folder of your own that only you can write to; setup will not put the launcher there."; exit 1; }
  fi
done
for f in "$GAME_ROOT/launch-aftermath.sh" "$GAME_ROOT/tools/fit-wrapper.sh" "$GAME_ROOT/make-app.sh" "$REPO/common/make-launcher-app.sh" "$REPO/common/signed-app.sh"; do
  [ -f "$f" ] || { echo "  !! setup's own files are missing ($(tilde "$f")). Open the installer again, or run setup from a whole checkout."; exit 1; }
done
# --- the wrapper's fitting (tools/fit-wrapper.sh): a Documents folder of its own and the video fix. Only for a
#     wrapper that was found; with --check it changes nothing. Its lines are said as it gives them.
FIT="$GAME_ROOT/tools/fit-wrapper.sh"; FIT_RC=0; FIT_OUT=""; FIT_NOTE=""
fit() {   # [--check]: runs it on the wrapper found; FIT_RC and FIT_OUT hold what it said
  FIT_RC=0; FIT_OUT="$(bash "$FIT" "$WRAPPER" "$@" 2>&1)" || FIT_RC=$?
  [ -z "$FIT_OUT" ] || printf '%s\n' "$FIT_OUT"
}
if [ "$CHECK" = 1 ]; then
  [ -z "$WRAPPER" ] || fit --check
  echo "  would copy the launcher and the wrapper's fitting tool into $(tilde "$STATE")"
  echo "  would build $(tilde "$APP") and 14unch3r beside it"
  echo "(--check: stopping before making changes)"
  exit 0
fi
CL_RC=0; CL_OUT="$(l1w_close_say "$WRAPPER")" || CL_RC=$?; closing_said
# after the closing, so that fit never works in a wrapper that is open to other accounts or holds an entry of
# another's; and before the record's folders and every copy, so that a stop leaves nothing half done
if [ -n "$WRAPPER" ]; then
  fit
  case "$FIT_RC" in
    0) ;;
    5) FIT_NOTE="$(printf '%s\n' "$FIT_OUT" | grep '^ *>> ')" ;;
    3) echo "  !! Setup stops here, before it copies anything. Quit what the line above names, then run setup again."; exit 3 ;;
    *) echo "  !! The game's wrapper could not be fitted (exit $FIT_RC). Setup stops here, before it copies anything."; exit 1 ;;
  esac
fi
# the record: its tool is read (the l1u_* functions), and its folder, the one that holds it, and installed/ in it
# are each the user's own too, tested before anything is copied (docs/plans/built-in-update.md, 3.3 items 1 and 2)
. "$REPO/common/updates.sh"
stamp_step() {
  l1u_stamp 684450 "$REPO" && return 0
  echo "  !! This version could not be recorded ($(tilde "$L1_UPDATE_DIR/installed/684450")). 14unch3r will not offer updates for this game."
  return 0
}
# 14unch3r's own stamp (docs/plans/launcher-first-install.md, 3.5): written on the line after a build of the window
# that worked into ~/Applications, and by nothing else: that window is then this tree's. Never counted as a problem.
launcher_stamp() {
  [ -z "${STA_APP:-}" ] || return 0
  l1u_stamp_launcher "$REPO" && return 0
  echo "  !! 14unch3r's version could not be recorded ($(tilde "$L1_UPDATE_DIR/launcher")). It may go on offering an update it already has."
  return 0
}
# after the "not built" lines: an older stamp of 14unch3r is left as it is, and when it holds an older version than
# this tree's, that is said: the window there is the old one, and the state goes on counting it
launcher_stays() {
  local old tree
  [ -z "${STA_APP:-}" ] || return 0
  old="$(l1u_stamp_of_launcher)" || return 0
  old="${old#*$'\t'}"; tree="$(l1u_version_of "$REPO/CHANGELOG.md")" || tree=-
  [ "$old" != - ] && l1u_newer "$tree" "$old" || return 0
  echo "      14unch3r stays at $old. It will go on offering this update until it can be built: the line above says why."
  return 0
}
# the signed 14unch3r is on this Mac (docs/plans/signed-app.md, 3.6): the builder built nothing, and no stamp is
# written. One left by a copy built here is removed, or it would go on offering an update that nothing clears.
# A copy that was not there before the builder ran came with this run, fetched from the release page
# (docs/plans/launcher-in-applications.md, 3.3). Nothing is opened here: the installer or the update does that.
signed_window() {   # <its path> <1 when it came with this run>
  local ready
  if [ "$2" = 1 ]; then say "14unch3r" "installed at $(tilde "$1"), the signed copy from the release page"
  else say "14unch3r" "the signed copy at $(tilde "$1") is used"; fi
  [ -z "${STA_APP:-}" ] || return 0
  ready="$(l1u_signed_ready)"
  [ "$ready" = ready ] || echo "  !! ${ready#*$'\t'}"
  return 0
}
for d in "$(dirname "$L1_UPDATE_DIR")" "$L1_UPDATE_DIR" "$L1_UPDATE_DIR/installed"; do
  if [ -e "$d" ] || [ -L "$d" ]; then
    own_folder "$d" || { echo "  !! $(tilde "$d") is not a folder of your own that only you can write to; setup will not keep its record of versions there."; exit 1; }
  fi
done

# --- the copies: each written beside the old one and renamed over it, never written in place
for d in "$STATE" "$STATE/tools" "$(dirname "$L1_UPDATE_DIR")" "$L1_UPDATE_DIR" "$L1_UPDATE_DIR/installed"; do
  [ -d "$d" ] || { mkdir -p "$d" && chmod go-w "$d"; } || { echo "  !! $(tilde "$d") could not be made."; exit 1; }
done
put() {   # <from> <to>
  local tmp="$2.new.$$"
  if cp "$1" "$tmp" && chmod 755 "$tmp" && mv -f "$tmp" "$2"; then return 0; fi
  rm -f "$tmp"; echo "  !! $(tilde "$2") could not be written."; exit 1
}
put "$GAME_ROOT/launch-aftermath.sh" "$STATE/launch-aftermath.sh"
put "$GAME_ROOT/tools/fit-wrapper.sh" "$STATE/tools/fit-wrapper.sh"
put "$REPO/common/wrappers.sh" "$STATE/wrappers.sh"
# the record's tool, and beside the launcher the line that names its folder: before 14unch3r is built, so that a
# first setup already gives a window that finds the tool (docs/plans/built-in-update.md, 3.3 items 3 and 4)
put_line() {   # <one line> <to>
  local tmp="$2.new.$$"
  if printf '%s\n' "$1" > "$tmp" && chmod 644 "$tmp" && mv -f "$tmp" "$2"; then return 0; fi
  rm -f "$tmp"; echo "  !! $(tilde "$2") could not be written."; exit 1
}
put "$REPO/common/updates.sh" "$L1_UPDATE_DIR/updates.sh"
put_line "$L1_UPDATE_DIR" "$STATE/update-dir"
say "the launcher and its tools" "in $(tilde "$STATE")"

# --- the game's app, built to run that copy
echo
OUT="$(mktemp /tmp/sta-setup.XXXXXX)" || { echo "  !! no temporary file could be made."; exit 1; }
GEXE="${STA_GAME_EXE:-}"; [ -n "$WRAPPER" ] && GEXE="$GAME/Aftermath64.exe"   # the game in the wrapper found
if ! STA_SCRIPT="$STATE/launch-aftermath.sh" STA_GAME_EXE="$GEXE" bash "$GAME_ROOT/make-app.sh" > "$OUT" 2>&1; then
  sed 's/^/  /' "$OUT"; rm -f "$OUT"
  echo "  !! The game's app was not built. The lines above say why."
  exit 1
fi
grep -v '^14unch3r: ' "$OUT" | sed "s#$HOME#~#g; s/^/  /"

# --- 14unch3r, beside the game's app. Not building it is not a problem: the game's own app does not need it
SIGNED_BEFORE="$( . "$REPO/common/signed-app.sh"; l1s_find )" || SIGNED_BEFORE=""   # looked for before the builder runs
if [ -n "${STA_APP:-}" ]; then bash "$REPO/common/make-launcher-app.sh" --dest "$(dirname "$APP")" > "$OUT" 2>&1; rc=$?
else bash "$REPO/common/make-launcher-app.sh" > "$OUT" 2>&1; rc=$?; fi
SIGNED_APP=""; SIGNED_CAME=0
if [ "$rc" = 4 ]; then
  if SIGNED_APP="$( . "$REPO/common/signed-app.sh"; l1s_find )"; then [ -n "$SIGNED_BEFORE" ] || SIGNED_CAME=1
  else SIGNED_APP="$(dirname "$APP")/14unch3r.app"; fi
fi
# what the builder said of the signed copy's fetch: also when the fetch failed and the build then worked
case "$rc" in 0|4) grep '^14unch3r (signed): ' "$OUT" | sed "s#$HOME#~#g; s/^/  /" ;; esac
case "$rc" in
  0) say "14unch3r" "built: one window that lists every game"; launcher_stamp ;;
  4) signed_window "$SIGNED_APP" "$SIGNED_CAME" ;;
  *) say "14unch3r" "not built (the game's own app does not need it):"; sed "s#$HOME#~#g; s/^/      /" "$OUT"; launcher_stays ;;
esac
rm -f "$OUT"

# --- the record of this version (docs/plans/built-in-update.md, 3.3 item 5): written when the work is done
stamp_step
# every other game that is set up on this Mac (a wrapper with the game's program in it, looked for with the game's
# wrapper variable unset: one left in the environment must not decide what is set up) and has no stamp (item 6)
unrecorded_games() {
  local id w title
  for id in $(l1w_games); do
    [ "$id" = 684450 ] && continue
    l1w_row game "$id" || continue
    w="$( [ -z "$L1W_VAR" ] || unset "$L1W_VAR"; l1w_find game "$id" 2>/dev/null )" || continue
    l1w_program "$w" "$L1W_PROGRAM" || continue
    l1u_stamp_of "$id" > /dev/null && continue
    title="$(awk -F'\t' -v id="$id" '$1 == id { print $3; exit }' "$REPO/common/games.tsv" 2>/dev/null)"
    [ -n "$title" ] || continue
    echo "$title was set up by an older version. Paste its installer line once, so that it gets updates too."
  done
  return 0
}

if [ "${STA_VIA_INSTALLER:-0}" = 1 ]; then UPDATE="open the installer again."
else UPDATE="after  git pull , run  bash surviving-the-aftermath/scripts/setup.sh  again."; fi
in_spotlight() {   # <app>: Spotlight and Launchpad list an app in one of these two folders only
  case "$(dirname "$1")" in "$HOME/Applications"|/Applications) return 0 ;; esac
  return 1
}
if in_spotlight "$APP"; then ALSO=", also in Spotlight and Launchpad"; else ALSO=""; fi
cat << DONE

=== setup complete ===
The game:   $(tilde "$APP")$ALSO
To update:  $UPDATE
Your saves: in the game's wrapper. Steam Cloud carries them to your other computers; a wrapper that is removed
            takes its own copy with it.
DONE
unrecorded_games
[ -z "$FIT_NOTE" ] || printf '%s\n' "$FIT_NOTE"
exit 0
