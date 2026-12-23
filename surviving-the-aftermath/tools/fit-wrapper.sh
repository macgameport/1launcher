#!/bin/bash
# fit-wrapper.sh -- the two things Surviving the Aftermath needs of its Wine wrapper
# (docs/plans/surviving-the-aftermath-install.md, 3.3):
#   A. a Documents folder of the wrapper's own, so that the game's saves and settings are not written into
#      this Mac's Documents folder. Wine links the two; the wrapper's own program (Wineskin) does too, and with
#      its key "Symlinks In User Folder" at 1 it REMOVES a real folder in that place with everything in it
#      (measured, the plan's HP4). So the key is made 0 first, and only then is the folder made.
#   B. one changed byte in Wine's mfreadwrite.dll, which makes the game's videos play. The change is made only
#      to the one file the pinned engine holds, known by its sha256, and ends as one known file. Its meaning is
#      in tools/mfreadwrite-shared.patch.
#
#   bash tools/fit-wrapper.sh <wrapper.app>                  each part, skipped when it is in place
#   bash tools/fit-wrapper.sh <wrapper.app> --check          says what a run would do; changes nothing
#   bash tools/fit-wrapper.sh <wrapper.app> --video-fix-off  puts Wine's own byte back, and leaves a note so that later runs leave it
#   bash tools/fit-wrapper.sh <wrapper.app> --video-fix-on   takes the note away and applies the fix
#
#   exit 0 = everything in place; 1 = failed, said why, each part whole or untouched; 2 = a wrong option, or not
#   this game's wrapper: nothing changed; 3 = a change is needed and something of Wine holds the wrapper: nothing
#   changed; 5 = everything else in place, and the video fix does not fit this wrapper's Wine (one line that
#   starts ">> "). With --check the exit code is the one a run would end with.
#
# It reads no other file of the repo (setup deploys it alone), starts nothing of Wine, and prints no path under
# Steam's userdata. It is run by the installer and by setup, never by the launcher. By hand, on an installed
# wrapper, only the file of part B changes: a rename, which a running Wine does not notice.
# The path "$D" below is a link to the player's own Documents folder on a new wrapper. One line removes it,
# and that line is the only rm that names it: no slash after the name, no -r, the test of the link on the same
# line. Nothing here is moved or copied onto "$D", and its mkdir has no -p (tools/test-fit-wrapper.sh holds all
# of that by reading this file).
set -u
umask 077

# --- the constants, each assigned once. ENGINE_SHA is the pin of scripts/install.sh: a new pin there fails the
# --- tests until the four values below it are read again from the new engine's file
APPID=684450
ENGINE_SHA=afdaab97e84ec7064b8fddf47192c95b18b8bbb9cc3aa4d81060a57d7b4dced0
DLL_BYTES=139264
DLL_STOCK=7a12ec06d72cb923e0c22dc24baa4d187a030302f61515988b2682beb54f20e4
DLL_FIXED=bd82419404e9c9334b642ad5ccf3d2f42c8fda568ad3d0544119cb24c598298f
DLL_OFFSET=11336
BYTE_STOCK=00
BYTE_FIXED=01
LINK_KEY="Symlinks In User Folder"

say() { echo "  $*"; }
usage() { echo "usage: fit-wrapper.sh <wrapper.app> [--check | --video-fix-off | --video-fix-on]"; exit 2; }

W="${1:-}"; MODE=run
case "${2:-}" in
  "") ;;
  --check) MODE=check ;;
  --video-fix-off) MODE=off ;;
  --video-fix-on) MODE=on ;;
  *) usage ;;
esac
[ $# -le 2 ] || usage
case "$W" in ""|-*) usage ;; esac
while [ "${W%/}" != "$W" ]; do W="${W%/}"; done   # a slash after a link's name would make it its target
[ -n "$W" ] || usage

# --- only this game's wrapper is ever changed
PL="$W/Contents/Info.plist"; SS="$W/Contents/SharedSupport"
key() { plutil -extract "$1" raw -o - "$PL" 2>/dev/null; }
if [ -L "$W" ] || [ ! -d "$W" ] || [ ! -d "$SS/prefix" ] \
   || [ "$(key L1Role)" != game-wrapper ] || [ "$(key L1SteamAppID)" != "$APPID" ]; then
  say "!! This is not a wrapper this game's installer made, so it is left as it is. Run the installer: it makes one."
  exit 2
fi
ME="$(id -u)"
P="$SS/prefix/drive_c/users/Wineskin"; D="$P/Documents"
F="$SS/wine/lib/wine/x86_64-windows/mfreadwrite.dll"
NOTE="$SS/l1-video-fix-off"
STEAMDIR="$SS/prefix/drive_c/Program Files (x86)/Steam"
TMP=""
trap '[ -n "$TMP" ] && rm -f -- "$TMP"' EXIT
fail() { say "!! $*"; exit 1; }
sha() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }

if [ ! -d "$P" ] || [ -L "$P" ] || [ "$(stat -f %u "$P" 2>/dev/null)" != "$ME" ]; then
  fail "The wrapper's user folder is not a folder of your own: nothing was changed."
fi

# --- what part A needs
had_game() {   # 0 when this wrapper has had the game: Steam then has a record of saves in the place Documents points at
  local ud="$STEAMDIR/userdata" f
  if [ -e "$ud" ] && { [ ! -r "$ud" ] || [ ! -x "$ud" ]; }; then return 0; fi
  for f in "$ud"/*/"$APPID"/remotecache.vdf; do
    if [ -e "$f" ] || [ -L "$f" ]; then return 0; fi
  done
  for f in "$STEAMDIR/steamapps/appmanifest_$APPID.acf" "$STEAMDIR/steamapps/common/Surviving the Aftermath/Aftermath64.exe"; do
    if [ -e "$f" ] || [ -L "$f" ]; then return 0; fi
  done
  return 1
}
KEYNOW="$(key "$LINK_KEY")"
if [ -L "$D" ]; then
  if had_game; then A=keep; else A=replace; fi
elif [ -d "$D" ]; then
  if [ "$KEYNOW" = 0 ]; then A=none; else A=key; fi
elif [ -e "$D" ]; then
  fail "There is a file where the wrapper's Documents folder belongs: nothing was changed."
else A=make
fi

# --- what part B needs
NOTE_RM=0; HAVE_NOTE=0
if [ "$MODE" = on ]; then { [ -e "$NOTE" ] || [ -L "$NOTE" ]; } && NOTE_RM=1
elif [ -e "$NOTE" ] || [ "$MODE" = off ]; then HAVE_NOTE=1
fi
if [ ! -f "$F" ] || [ -L "$F" ] || [ "$(stat -f %u "$F" 2>/dev/null)" != "$ME" ]; then FSTATE=other
else
  case "$(sha "$F")" in
    "$DLL_FIXED") FSTATE=fixed ;;
    "$DLL_STOCK") FSTATE=stock ;;
    *) FSTATE=other ;;
  esac
fi
B=none; BRC=0
if [ "$MODE" = off ]; then
  case "$FSTATE" in
    fixed) B=unfix ;;
    stock) [ -e "$NOTE" ] || B=note ;;
    *) BRC=5 ;;
  esac
elif [ "$HAVE_NOTE" = 1 ]; then B=none
else
  case "$FSTATE" in
    fixed) ;;
    stock) B=fix ;;
    *) BRC=5 ;;
  esac
fi

# --- nothing of Wine may hold the wrapper while it is changed: looked at once a second, for up to 10 s (a
# --- wineserver outlives its last program by a few seconds)
held_wait() {
  local i=0 p held ssr
  ssr="$(cd "$SS" 2>/dev/null && pwd -P)" || return 0
  while :; do
    held=""
    for p in $(pgrep -f -i 'wine|steam|\.exe' 2>/dev/null); do
      lsof -p "$p" 2>/dev/null | grep -qF "$ssr/" && { held="$p"; break; }
    done
    [ -z "$held" ] && return 0
    i=$((i + 1)); [ "$i" -gt 10 ] && return 1
    sleep 1
  done
}
CHANGE=0
case "$A" in key|make|replace) CHANGE=1 ;; esac
[ "$B" = none ] || CHANGE=1
[ "$NOTE_RM" = 0 ] || CHANGE=1
if [ "$CHANGE" = 1 ] && ! held_wait; then
  say "!! Something of Wine or Steam is open in this wrapper. Quit the game and Steam, then try again. Nothing was changed."
  exit 3
fi

NOFIT=">> This wrapper's Wine is not the one the video fix was made for. The intro and the menu's background stay black; the game plays."
if [ "$MODE" = check ]; then
  case "$A" in
    none) say "Documents: the wrapper's own folder" ;;
    key) say "Documents: the wrapper's own folder; its link setting would be switched off" ;;
    make) say "Documents: a folder of the wrapper's own would be made" ;;
    replace) say "Documents: the link to this Mac's Documents folder would be replaced by a folder of the wrapper's own" ;;
    keep) say "Documents: this wrapper has had the game, so its saves stay in this Mac's Documents folder, where it has kept them" ;;
  esac
  if [ "$HAVE_NOTE" = 1 ]; then say "Video fix: left off, as asked (--video-fix-on puts it back)"
  elif [ "$BRC" = 5 ]; then say "$NOFIT"
  elif [ "$B" = fix ]; then say "Video fix: would be applied (one byte of Wine's mfreadwrite.dll)"
  else say "Video fix: in place"
  fi
  exit "$BRC"
fi

# --- what an ended run left: a plain file of ours in the two folders written to below. A link is not followed
for f in "$SS"/l1-fit.* "$W/Contents"/.l1-fit-plist.*; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then rm -f -- "$f"; fi
done

# --- part A
key_off() {   # the key made 0, written as common/wrappers.sh writes this file: a copy beside it, linted, its mode, renamed
  [ "$KEYNOW" = 0 ] && return 0
  TMP="$(mktemp "$W/Contents/.l1-fit-plist.XXXXXX")" || return 1
  cp "$PL" "$TMP" && plutil -replace "$LINK_KEY" -integer 0 "$TMP" && plutil -lint -s "$TMP" > /dev/null 2>&1 \
    && chmod "$(stat -f %Lp "$PL")" "$TMP" && mv -f "$TMP" "$PL" || return 1
  TMP=""
  [ "$(key "$LINK_KEY")" = 0 ]
}
case "$A" in
  none) say "Documents: the wrapper's own folder" ;;
  key)
    key_off || fail "The wrapper's Info.plist could not be written: nothing else was changed."
    say "Documents: the wrapper's own folder (its link setting switched off)" ;;
  make|replace)
    key_off || fail "The wrapper's Info.plist could not be written: nothing else was changed."
    [ -L "$D" ] && rm -f -- "$D"
    mkdir -m 700 "$D" 2> /dev/null || fail "The wrapper's Documents folder could not be made."
    if [ ! -d "$D" ] || [ -L "$D" ]; then fail "The wrapper's Documents folder is not a folder after it was made."; fi
    if [ "$A" = make ]; then say "Documents: made the wrapper's own folder"
    else say "Documents: the link to this Mac's Documents folder replaced by a folder of the wrapper's own"; fi ;;
  keep) say "Documents: this wrapper has had the game, so its saves stay in this Mac's Documents folder, where it has kept them" ;;
esac

# --- part B
swap() {   # <the byte there now> <the byte wanted> <the sha256 wanted>: F is the old file or the new one at every moment
  local b
  [ "$(stat -f %z "$F" 2>/dev/null)" = "$DLL_BYTES" ] || return 1
  TMP="$(mktemp "$SS/l1-fit.XXXXXX")" || return 1
  cp -p "$F" "$TMP" || return 1
  [ "$(stat -f %d "$TMP")" = "$(stat -f %d "$F")" ] || return 1
  b="$(od -An -tx1 -j "$DLL_OFFSET" -N 1 "$TMP" 2> /dev/null | tr -d ' \n')"
  [ "$b" = "$1" ] || return 1
  printf "\\0$2" | dd of="$TMP" bs=1 seek="$DLL_OFFSET" count=1 conv=notrunc 2> /dev/null || return 1
  [ "$(sha "$TMP")" = "$3" ] || return 1
  mv -f "$TMP" "$F" || return 1
  TMP=""
}
if [ "$NOTE_RM" = 1 ]; then rm -f -- "$NOTE" || fail "The note that keeps the video fix off could not be removed."; fi
case "$B" in
  fix)
    swap "$BYTE_STOCK" "$BYTE_FIXED" "$DLL_FIXED" || fail "The video fix could not be applied: Wine's file is as it was."
    say "Video fix: applied (one byte of Wine's mfreadwrite.dll)" ;;
  unfix)
    swap "$BYTE_FIXED" "$BYTE_STOCK" "$DLL_STOCK" || fail "Wine's own byte could not be put back: its file is as it was."
    : > "$NOTE" || fail "The note that keeps the video fix off could not be written."
    say "Video fix: switched off; Wine's own file is back (--video-fix-on applies it again)" ;;
  note)
    : > "$NOTE" || fail "The note that keeps the video fix off could not be written."
    say "Video fix: left off, as asked (--video-fix-on puts it back)" ;;
  none)
    if [ "$BRC" = 5 ]; then say "$NOFIT"
    elif [ "$HAVE_NOTE" = 1 ]; then say "Video fix: left off, as asked (--video-fix-on puts it back)"
    else say "Video fix: in place"; fi ;;
esac
exit "$BRC"
