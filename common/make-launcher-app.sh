#!/bin/bash
# make-launcher-app.sh -- build 14unch3r.app, one window that lists every game set up on this Mac and starts
# the one chosen (docs/plans/launcher-window.md, 2.3). It compiles common/launcher-window.swift into the app,
# copies common/games.tsv beside it, draws the app's icon with the program it just built, and writes the
# Info.plist, with the key L1UpdateDir when the update tool is deployed (docs/plans/built-in-update.md, 3.3).
# Each game's scripts/setup.sh runs it after building that game's app, and common/install-launcher.sh runs it for
# a Mac with no game (docs/plans/launcher-first-install.md, 3.4).
# From a tree that was fetched from a release it builds nothing when it can help it: it fetches that release's
# signed 14unch3r and puts it into the Mac's Applications folder (docs/plans/launcher-in-applications.md, 3.2).
#
#   bash common/make-launcher-app.sh                    # the signed copy of a release, or ~/Applications/14unch3r.app
#   bash common/make-launcher-app.sh --fetch            # the signed copy or nothing: it never compiles
#   bash common/make-launcher-app.sh --dest <folder>    # build somewhere else (testing)
#   bash common/make-launcher-app.sh --name <name>      # another file and display name
#   bash common/make-launcher-app.sh --release <version> <commit> --dest <folder>
#                                                       # the app that is then signed (docs/plans/signed-app.md, 3.1)
#
# --release builds for every Mac and not for this one: for Apple silicon and macOS 14, with the update tool inside,
# the version and the commit in its Info.plist, and no L1UpdateDir. It signs nothing. The two texts by which such a
# copy knows a newer one come from common/signed-app.sh, with the team from L1_SIGN_TEAM or else the file's own;
# with no team they are not written. L1_TEST_REQUIREMENT and L1_TEST_IMAGE_REQUIREMENT give other texts, for a suite.
# A version v0.0.<n> is a probe: only its program has the text modes --probe-swap and --probe-update, and
# L1_PROBE_PORT is written as the key L1ProbePort. In this form every failure is exit 1.
#
#   exit 0 = built; 1 = refused or not built, and said; 2 = a wrong option; 3 = skipped, and said: swiftc or
#   the source is missing, or the compile failed; 4 = a signed 14unch3r is on this Mac, and nothing was built
#   (docs/plans/signed-app.md, 3.6): asked for the usual place, ~/Applications, however it is named. Another --dest
#   is built, so that the next release can be, but a signed copy is never replaced. setup.sh counts none of these as a
#   problem: the games' own apps do not need the window. 5 = --fetch alone: no signed copy is on this Mac and none
#   was fetched, and said. (A game's installer has a 5 of its own, "no fix yet": another program's code.)
#
# The fetch (common/signed-get.sh) is tried only with no --dest, --name or --release, when the tree was fetched
# from a release (l1s_from_release, the one test) and no signed copy was found. The copy goes to /Applications
# (L1_APPLICATIONS), or to ~/Applications when this account cannot change that folder; an account that cannot and
# has a copy built on this Mac in ~/Applications keeps that one, and nothing is fetched. Exit 4 when the copy
# came. When it did not, the reason is said and the build goes on as from any other tree, with the codes above.
# Every line of this step starts with "14unch3r (signed): ". --fetch stops after it, exit 4 or 5, and runs no
# xcrun, so it is safe on a Mac without Apple's tools; with another option it is a wrong option.
#
# It replaces only its own app. The target must be absent, or a folder that is not a symlink, has no
# Contents/SharedSupport (every Wine wrapper has one) and carries this app's identifier. It builds in a
# hidden folder inside --dest, removed when it exits, and swaps the finished app in, so a build that fails
# leaves an older app as it was. A bundle is never moved onto a bundle: mv then puts it inside (X.app/X.app)
# and exits 0. L1_WINDOW_SRC names another source file, for common/test-make-launcher-app.sh.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="${L1_WINDOW_SRC:-$HERE/launcher-window.swift}"
GAMES="$HERE/games.tsv"
DEST="$HOME/Applications"
NAME="14unch3r"
ID="local.1launcher.window"
RELEASE=""; COMMIT=""; NAMED=0; FETCH=0; PLAIN=1   # PLAIN: no --dest, --name or --release was given

need_value() {   # <option> [<value> ...]: an option that takes a value must be given a non-empty one
  if [ $# -lt 2 ] || [ -z "$2" ]; then echo "$1 needs a value"; exit 2; fi
}
DEST_GIVEN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dest) need_value "$@"; DEST="$2"; DEST_GIVEN=1; PLAIN=0; shift 2 ;;
    --name) need_value "$@"; NAME="$2"; NAMED=1; PLAIN=0; shift 2 ;;
    --release) [ $# -ge 3 ] || { echo "--release needs a version and a commit"; exit 2; }; RELEASE="$2"; COMMIT="$3"; PLAIN=0; shift 3 ;;
    --fetch) FETCH=1; shift ;;
    -h|--help) sed -n '2,/^set -u$/p' "$0" | sed '$d'; exit 0 ;;
    *) echo "unknown option: $1 (try --help)"; exit 2 ;;
  esac
done
[ "$FETCH" = 0 ] || [ "$PLAIN" = 1 ] || { echo "--fetch goes with no other option"; exit 2; }
case "$NAME" in   # it becomes a file name in --dest and the app's name, so it is checked before anything is removed
  ''|*/*|.*|-*|*[[:cntrl:]]*) echo "--name must not be empty, hold / or a control character, or start with . or -"; exit 2 ;;
esac
DEST="${DEST%/}"
if [ -n "$RELEASE$COMMIT" ]; then
  for f in updates.sh signed-app.sh games.tsv launcher-window.swift; do
    [ -f "$HERE/$f" ] || { echo "ERROR: common/$f is missing from this checkout"; exit 1; }
  done
  . "$HERE/updates.sh"; . "$HERE/signed-app.sh"
  { [[ "$RELEASE" =~ $_L1U_VER ]] && [[ "$COMMIT" =~ $_L1U_COMMIT ]]; } || { echo "--release needs a version like v0.5.0 and a commit of 40 digits"; exit 2; }
  [ "$NAMED" = 0 ] || { echo "--release builds 14unch3r.app: --name does not go with it"; exit 2; }
  [ "$DEST_GIVEN" = 1 ] || { echo "--release needs --dest: what it builds is to be signed, not used here"; exit 2; }
  real="$(cd "$DEST" 2>/dev/null && pwd -P)"
  for f in "$HOME/Applications" /Applications "${L1_APPLICATIONS:-/Applications}"; do
    if [ "$DEST" = "$f" ] || { [ -n "$real" ] && [ "$real" = "$(cd "$f" 2>/dev/null && pwd -P)" ]; }; then
      echo "--release does not build into $f: what it builds is to be signed, not used here"; exit 2
    fi
  done
  SRC="$HERE/launcher-window.swift"
  TEAM="${L1_SIGN_TEAM:-$L1S_TEAM}"; KEYS=""
  if [ -n "$TEAM" ]; then KEYS="$(l1s_keys "$TEAM")" || { echo "ERROR: L1_SIGN_TEAM is not a team's identifier"; exit 1; }; fi
  KEY_APP="${L1_TEST_REQUIREMENT:-$(printf '%s\n' "$KEYS" | sed -n 1p)}"
  KEY_IMAGE="${L1_TEST_IMAGE_REQUIREMENT:-$(printf '%s\n' "$KEYS" | sed -n 2p)}"
fi
APP="$DEST/$NAME.app"

own_app() {   # <target>: 0 when it is absent or this builder's own app
  local t="$1" id
  [ -e "$t" ] || [ -L "$t" ] || return 0
  { [ -d "$t" ] && [ ! -L "$t" ]; } || return 1
  { [ ! -e "$t/Contents/SharedSupport" ] && [ ! -L "$t/Contents/SharedSupport" ]; } || return 1
  id=$(plutil -extract CFBundleIdentifier raw "$t/Contents/Info.plist" 2>/dev/null) || return 1
  [ "$id" = "$ID" ]
}

signed() { echo "The signed 14unch3r is at $1; nothing was built"; exit 4; }
if [ -f "$HERE/signed-app.sh" ]; then
  . "$HERE/signed-app.sh"
  [ -z "$L1S_TEAM" ] || ! l1s_check "$APP" "$L1S_TEAM" || signed "$APP"
  if [ "$DEST" = "$HOME/Applications" ] || { [ -d "$DEST" ] && [ "$(cd "$DEST" && pwd -P)" = "$(cd "$HOME/Applications" 2>/dev/null && pwd -P)" ]; }; then
    THERE="$(l1s_find)" && signed "$THERE"
  fi
fi

# The signed copy of a release, fetched (docs/plans/launcher-in-applications.md, 3.2): after the look above, which
# found none. It ends the run with exit 4 when the copy came. Otherwise it returns, with WHY set to the reason,
# SAID=1 when it printed that reason itself, and FELL=1 when a fetch was tried and failed.
SAY="14unch3r (signed):"; WHY=""; SAID=0; FELL=0
fetch_signed() {
  local f rel tag commit sys="${L1_APPLICATIONS:-/Applications}" home="$HOME/Applications" place out rc try
  for f in signed-app.sh signed-get.sh updates.sh; do
    [ -f "$HERE/$f" ] || { WHY="common/$f is not in this tree, so no signed copy is fetched"; return 0; }
  done
  . "$HERE/updates.sh"; . "$HERE/signed-app.sh"; . "$HERE/signed-get.sh"
  rel="$(l1s_from_release "$HERE/..")" || { WHY="this tree was not fetched from a release, so no signed copy is fetched"; return 0; }
  tag="${rel%%$'\t'*}"; commit="${rel#*$'\t'}"
  place="$sys"
  { [ -d "$sys" ] && [ -w "$sys" ]; } || place="$home"   # an absent folder counts as one this account cannot change
  for try in 1 2; do
    if [ "$place" = "$home" ]; then
      if l1s_compiled; then   # QD8: the copy this account built stays its own; the build below makes it this tree's
        WHY="this account cannot change $sys and has a 14unch3r built on this Mac in its own Applications folder: that one stays, and no copy is fetched"
        echo "$SAY $WHY"; SAID=1; return 0
      fi
      echo "$SAY this account cannot change $sys, so the copy goes to the Applications folder in your home folder"
      mkdir -p "$home" 2> /dev/null
    fi
    [ "$try" = 2 ] || echo "$SAY fetching the copy of $tag from the release page"
    out="$(l1s_get "$tag" "$commit" "$place")"; rc=$?
    { [ "$rc" = 2 ] && [ "$place" != "$home" ]; } || break
    place="$home"   # the first place took nothing, whatever its mode said, and nothing was fetched: the home's folder
  done
  if [ "$rc" = 0 ]; then echo "$SAY the copy of $tag is at $out; nothing was built"; exit 4; fi
  WHY="$out"; echo "$SAY $WHY"; SAID=1; FELL=1; return 0
}
[ "$PLAIN" = 0 ] || fetch_signed
if [ "$FETCH" = 1 ]; then [ "$SAID" = 1 ] || echo "$SAY $WHY"; exit 5; fi
[ "$FELL" = 0 ] || echo "$SAY building one on this Mac instead, as before"

echo "=== building $APP ==="
if ! own_app "$APP"; then
  echo "ERROR: $APP exists and was not built by this script; nothing removed"
  echo "If it is a leftover of this script, move it to the Trash and run this again."
  exit 1
fi
failed() { echo "ERROR: $1; nothing was changed"; exit 1; }
skip() { [ -z "$RELEASE" ] || failed "$1"; echo "    window: skipped ($1); nothing was changed"; exit 3; }
xcrun -f swiftc >/dev/null 2>&1 || skip "swiftc is missing: install the Xcode Command Line Tools"
[ -f "$SRC" ] || skip "common/launcher-window.swift is missing from this checkout"

mkdir -p "$DEST" || { echo "ERROR: cannot make $DEST"; exit 1; }
B="$(mktemp -d "$DEST/.14unch3r-build.XXXXXX")" || { echo "ERROR: cannot make a build folder in $DEST"; exit 1; }
trap 'rm -rf "$B"' EXIT
NEW="$B/$NAME.app"
mkdir -p "$NEW/Contents/MacOS" "$NEW/Contents/Resources"
EXE="$NEW/Contents/MacOS/launcher-window"
set -- -O
if [ -n "$RELEASE" ]; then
  set -- -O -target arm64-apple-macos14.0
  case "$RELEASE" in v0.0.*) set -- "$@" -D L1_PROBE ;; esac
fi
if ! xcrun swiftc "$@" -o "$EXE" "$SRC" > "$B/compile.log" 2>&1; then
  skip "the compile failed: $(grep -m1 'error:' "$B/compile.log" | sed 's/^.*error: //')"
fi
echo "    program:  compiled"

if [ -f "$GAMES" ]; then
  cp "$GAMES" "$NEW/Contents/Resources/games.tsv"
  echo "    games:    the table of ported games copied in"
else
  echo "    games:    common/games.tsv is missing, so the window will offer no games to set up"
fi

# The icon: the program draws it (launcher-window --icon, docs/plans/launcher-window-look.md, 2.6), sips scales
# it and iconutil packs it, as the game builders do with a game's own icon. The three files of 16 and 32 pixels
# come from its small form, whose heavier stroke reads at that size; if that cannot be drawn, from the full one.
# No image file is in the repository.
ICON_OK=0
if "$EXE" --icon "$B/icon.png" > /dev/null 2>&1 && [ -f "$B/icon.png" ]; then
  SMALL="$B/icon.png"
  "$EXE" --icon "$B/icon-small.png" small > /dev/null 2>&1 && [ -f "$B/icon-small.png" ] && SMALL="$B/icon-small.png"
  ISET="$B/14unch3r.iconset"; mkdir -p "$ISET"
  for sz in 16 32 128 256 512; do
    ONE="$B/icon.png"; TWO="$B/icon.png"
    [ "$sz" -le 32 ] && ONE="$SMALL"
    [ "$sz" = 16 ] && TWO="$SMALL"
    sips -z $sz $sz "$ONE" --out "$ISET/icon_${sz}x${sz}.png" > /dev/null 2>&1
    sips -z $((sz * 2)) $((sz * 2)) "$TWO" --out "$ISET/icon_${sz}x${sz}@2x.png" > /dev/null 2>&1
  done
  iconutil -c icns "$ISET" -o "$NEW/Contents/Resources/14unch3r.icns" > /dev/null 2>&1 && ICON_OK=1
fi
if [ "$ICON_OK" = 1 ]; then echo "    icon:     drawn"; else echo "    icon:     skipped (drawing or packing it failed); the app keeps the generic icon"; fi

[ "$ICON_OK" = 1 ] || [ -z "$RELEASE" ] || failed "the icon was not drawn"

# The heredoc holds constants only; the name comes from --name, so plutil writes it and escapes it.
PL="$NEW/Contents/Info.plist"
not_built() { echo "ERROR: $PL is not a valid property list; the app was not built"; exit 1; }
cat > "$PL" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>      <string>local.1launcher.window</string>
    <key>CFBundleExecutable</key>      <string>launcher-window</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>CFBundleVersion</key>         <string>1.0</string>
    <key>LSMinimumSystemVersion</key>  <string>14.0</string>
    <key>NSHighResolutionCapable</key> <true/>
    <key>CFBundleAlternateNames</key>
    <array>
        <string>1launcher</string>
        <string>launcher</string>
        <string>game launcher</string>
    </array>
</dict>
</plist>
PLIST
plutil -replace CFBundleName -string "$NAME" "$PL" > /dev/null 2>&1 || not_built
plutil -replace CFBundleDisplayName -string "$NAME" "$PL" > /dev/null 2>&1 || not_built
if [ "$ICON_OK" = 1 ]; then plutil -replace CFBundleIconFile -string 14unch3r.icns "$PL" > /dev/null 2>&1 || not_built; fi
# Where the update tool is (docs/plans/built-in-update.md, 3.3): common/paths.sh beside this script says which
# folder (it keeps an L1_UPDATE_DIR already set), and the window is told only when updates.sh is a regular file
# in it. With no such file, or no paths.sh here, the key is not written and the window has no update parts.
if [ -n "$RELEASE" ]; then
  cp "$HERE/updates.sh" "$NEW/Contents/Resources/updates.sh" || failed "the update tool was not copied in"
  set_key() { plutil -replace "$1" -string "$2" "$PL" > /dev/null 2>&1 || not_built; }
  set_key CFBundleShortVersionString "${RELEASE#v}"
  set_key CFBundleVersion "${RELEASE#v}"
  set_key L1Commit "$COMMIT"
  set_key NSDesktopFolderUsageDescription "14unch3r looks for its own shortcut on your Desktop, to make it open this copy."
  [ -z "$KEY_APP" ] || set_key L1Requirement "$KEY_APP"
  [ -z "$KEY_IMAGE" ] || set_key L1ImageRequirement "$KEY_IMAGE"
  case "$RELEASE:${L1_PROBE_PORT:-}" in v0.0.*:[1-9]*) set_key L1ProbePort "$L1_PROBE_PORT" ;; esac
  echo "    release:  $RELEASE, not signed"
elif [ -f "$HERE/paths.sh" ]; then
  UPDATE_DIR="$( . "$HERE/paths.sh" 2>/dev/null; printf '%s' "$L1_UPDATE_DIR" )"
  if [ -n "$UPDATE_DIR" ] && [ -f "$UPDATE_DIR/updates.sh" ] && [ ! -L "$UPDATE_DIR/updates.sh" ]; then
    plutil -replace L1UpdateDir -string "$UPDATE_DIR" "$PL" > /dev/null 2>&1 || not_built
  fi
fi
plutil -lint "$PL" > /dev/null 2>&1 || not_built

# The swap: the old app into the build folder, the new one into its place, the old one back if that fails.
if [ -e "$APP" ]; then
  mv "$APP" "$B/old.app" || { echo "ERROR: could not move the old app aside; nothing was changed"; exit 1; }
  if ! mv "$NEW" "$APP"; then
    mv "$B/old.app" "$APP"
    echo "ERROR: could not move the new app into place; the old one is back"
    exit 1
  fi
else
  mv "$NEW" "$APP" || { echo "ERROR: could not move the new app into place"; exit 1; }
fi
touch "$APP"
echo "=== done ==="
if [ -n "$RELEASE" ]; then echo "Built: $APP"; else echo "Open: $APP"; fi
