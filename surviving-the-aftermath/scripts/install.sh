#!/bin/bash
# install.sh -- Surviving the Aftermath from nothing to playable, in seven steps, each skipped when it is
# already done (docs/plans/surviving-the-aftermath-install.md, 3.2): this Mac, Apple's Command Line Tools,
# Wine (common/make-wrapper.sh), this game's place in the wrapper (tools/fit-wrapper.sh: a Documents folder
# of the wrapper's own, and the video fix), Steam for Windows, the game (the player signs in and presses
# Install; this waits for the download), and setup.sh. Open it again after any stop and it carries on from
# there; on a finished install it is the way to update (setup runs every time). No other game's wrapper is
# needed.
#
#   bash scripts/install.sh              # the whole install
#   bash scripts/install.sh --check      # say what each step would do; start, download and change nothing
#   bash scripts/install.sh --yes        # install Rosetta without asking, and pass --yes to setup
#   bash scripts/install.sh --no-setup   # stop before step 7
#
#   exit 0 = done; 1 = a step failed, said why; 2 = a wrong option; 3 = stopped at a question (answered no,
#   or nobody to ask) or because the game, another install, this wrapper's Steam or another wrapper's Steam
#   is running; 4 = it cannot go on by itself: open the installer again to carry on. --check exits 0 after
#   its report, or 1 or 3 for the refusals that come before it.
# Terminal questions: 0
# (What this file itself asks the player, each only at a terminal and each answered by --yes: the contract a
# game meets, docs/plans/launcher-first-install.md, 3.6, row 7. common/test-game-contract.sh counts them.)
# STA_WRAPPER=<absolute path> names another wrapper, made in step 3 if absent. That is a test: the game's
# app starts the default wrapper, so the installer then stops before step 7 and makes no app.
# L1_TRACE=<file> gets one line per poll while Steam starts and downloads, and one for the installer's own
# transfer.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
GAME_ROOT="$(cd "$HERE/.." && pwd)"
SETUP="$HERE/setup.sh"
FIT="$GAME_ROOT/tools/fit-wrapper.sh"
# --- this game's settings (docs/plans/shared-installer.md, 2.1). The engine's pin is this game's own, though
# --- equal to Cities: Skylines II's today: tools/fit-wrapper.sh's video fix is made for the file this pin holds
GAME_TITLE="Surviving the Aftermath"
GAME_APPID=684450
GAME_DIR="Surviving the Aftermath"
GAME_EXE="Aftermath64.exe"
WRAPPER_VAR=STA_WRAPPER
STEPS=7
NEED_GB=10
ENGINE_URL="https://github.com/vitor251093/porting-kit-engines/releases/download/wineskin/WS12Wine11.0_DXMT-v0.80.tar.7z"
ENGINE_BYTES=180784324
ENGINE_SHA=afdaab97e84ec7064b8fddf47192c95b18b8bbb9cc3aa4d81060a57d7b4dced0
WORDS_NEED="about 10 GB free, and time for a download of about 2 GB"
WORDS_SPACE="The game takes about 3.5 GB, and Wine and Steam about 3 GB more."
WORDS_WINE="about 235 MB"
WORDS_DOWNLOAD="The download is about 2 GB."
WORDS_DONE="Surviving the Aftermath, or 14unch3r"
TOOLS_PART=swiftc           # what this game needs of Apple's Command Line Tools: the compiler, for the app's window and 14unch3r
STEAM_ARGS="-no-cef-sandbox"
# The core exports STA_WRAPPER itself once it has chosen a wrapper (install-core.sh, use_wrapper), so what
# the caller gave is read here, before the core is: whether one was given decides the stop before step 7.
GIVEN_WRAPPER="${STA_WRAPPER:-}"

# --- copies of the launcher's own lines (launch-aftermath.sh); scripts/test-install.sh holds them identical
game_running() { local p; for p in $(pgrep -f 'Aftermath64\.exe' 2>/dev/null); do lsof -p "$p" 2>/dev/null | grep -qF "$WINEPREFIX/" && return 0; done; return 1; }
game_env() {   # the launcher's exports for the wrapper at $APP: its ENGINE, always the wrapper's own Wine
  ENGINE="$SS/wine"
export WINEPREFIX="$SS/prefix"
export PATH="$ENGINE/bin:$PATH"
export DYLD_FALLBACK_LIBRARY_PATH="$APP/Contents/Frameworks:$ENGINE/lib:/usr/lib:/usr/local/lib"
export WINEDEBUG=fixme-all
export WINEDLLOVERRIDES="gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d"
export SteamAppId=684450 SteamGameId=684450 SteamOverlayGameId=684450
WINE="$ENGINE/bin/wine64"
}

# --- this script's own
tools_ok() { xcrun -f swiftc > /dev/null 2>&1; }
words_play() {   # <the step after the game's>
cat << WORDS
    3. When it finishes Steam shows a green Play button. Do not press it: this window sees the
       download finish, closes Steam, and goes on to step $1. The game starts from its own app.
WORDS
}
game_wrapper() {   # sets W: the resolver's choice when it is marked as this game's or was named by STA_WRAPPER,
# else the path of a wrapper to be made. The resolver's last step finds an app in ~/Applications that holds the
# game's program and carries no marker: a wrapper someone made with other tools. It is not taken: the installer
# makes its own beside it, and from then on the marked one is what the resolver finds.
local rc
W="$(l1w_find game "$GAME_APPID")"; rc=$?
[ "$rc" = 2 ] && exit 1   # two wrappers carry the game's marker: the resolver has named both
if [ "$rc" = 0 ]; then
  W="${W%/}"
  if [ -n "$GIVEN_WRAPPER" ] || l1w_marked "$W" game "$GAME_APPID"; then return 0; fi
  say "$(tilde "$W") holds the game, but this installer did not make it. It is left as it is."
fi
W="$(l1w_incomplete game "$GAME_APPID")" || W="$HOME/Applications/$(l1w_name game "$GAME_APPID")"
}

. "$GAME_ROOT/../common/install-core.sh"

core_begin
core_mac 1
core_tools 2
core_space
core_wine 3
if [ "$CHECK" = 1 ] && [ ! -d "$W" ]; then
  stage 4 "This game's place in the wrapper"; say "would give the new wrapper a Documents folder of its own, and apply the video fix"
  stage 5 "Steam for Windows"; say "would be downloaded from Valve and installed in the new wrapper"
  stage 6 "The game"; say "would wait for you to sign in to Steam and press Install"
  stage 7 "The game's app"; say "would run setup.sh"
  exit 0
fi
core_lock

# --- step 4: this game's place in the wrapper, with the lock held and before Steam's first start: Steam writes
#     the cloud's saves into Documents, so the folder is the wrapper's own before anything can be written
#     through Wine's link to this Mac's Documents folder
stage 4 "This game's place in the wrapper"
[ -e "$FIT" ] || { say "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
if [ "$CHECK" = 1 ]; then bash "$FIT" "$W" --check   # its lines are the report; --check exits 0 whatever it found
else
  bash "$FIT" "$W"; rc=$?
  case "$rc" in
    0|5) ;;   # 5: the video fix does not fit this wrapper's Wine. Its line is above, and setup says it again, last
    3) exit 3 ;;
    2) say "!! $(tilde "$W") is not a wrapper this installer made, so nothing in it was changed. Move it out of the way, then open the installer again."; exit 1 ;;
    *) say "!! This game's place in the wrapper could not be made (exit $rc). The lines above say why."; exit 1 ;;
  esac
fi

core_steam 5
core_game 6

# --- step 7: setup
stage 7 "The game's app"
if [ "$CHECK" = 1 ]; then say "would run setup.sh"; exit 0; fi
if [ "$NO_SETUP" = 1 ]; then END=quiet; say "Stopped before step 7, as asked."; exit 0; fi
if [ -n "$GIVEN_WRAPPER" ]; then   # the game's app starts what the resolver finds: a wrapper given is that one, or a test
  _app_w="$(unset STA_WRAPPER; l1w_find game "$GAME_APPID" 2> /dev/null)"
  [ -d "$_app_w" ] && _app_w="$(cd "$_app_w" && pwd -P)"
  if [ "$_app_w" != "$W" ]; then
    END=quiet
    say "Stopped before step 7: STA_WRAPPER names another wrapper than the one the game's app starts."
    say "So an install into $(tilde "$W") is a test, and gets no app."
    exit 0
  fi
fi
if prefix_known && game_running; then say "!! The game is running. Quit it, then open the installer again."; exit 3; fi
for f in "$SETUP" "$GAME_ROOT/launch-aftermath.sh" "$GAME_ROOT/make-app.sh" "$FIT" \
         "$GAME_ROOT/../common/make-launcher-app.sh" "$GAME_ROOT/../common/wrappers.sh"; do
  [ -e "$f" ] || { say "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
done
for f in "$GAME_ROOT/../common/paths.sh" "$GAME_ROOT/../common/updates.sh" "$GAME_ROOT/../common/games.tsv" "$GAME_ROOT/../common/signed-app.sh" "$GAME_ROOT/../common/signed-get.sh"; do   # setup's record of versions (docs/plans/built-in-update.md, 3.3)
  [ -e "$f" ] || { say "The installer's own files are gone (macOS clears old temporary files)."; exit 4; }
done
set --
[ "$YES" = 1 ] && set -- "$@" --yes
STA_VIA_INSTALLER=1 bash "$SETUP" "$@"
core_after_setup $?
exit $?
