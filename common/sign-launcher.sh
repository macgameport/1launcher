#!/bin/bash
# sign-launcher.sh -- make the 14unch3r that players download: build it from a commit, sign it, have Apple notarize it,
# and put it in a signed disk image (docs/plans/signed-app.md, 3.7). Run by hand, on the Studio, each time on James's
# yes: it signs in the organisation's name and sends two files to Apple. It uploads nothing and publishes nothing.
#
#   bash common/sign-launcher.sh <tag>                          a release, from its published tag
#   bash common/sign-launcher.sh --probe <commit> <version>     a trial; the version is v0.0.<n>, each used once
#
# Given in the environment, and never printed:
#   L1_SIGN_IDENTITY    the SHA-1 hash of the "Developer ID Application" certificate in the keychain
#   L1_NOTARY_PROFILE   the name of the keychain profile notarytool signs in with
# The team comes from the certificate. A release needs it to be the one common/signed-app.sh of that tag names. What
# Apple's programs print is kept to itself: the lines here are this tool's own, with the name, the team, the hash, the
# profile and the home folder taken out of anything quoted.
#
# A release: its tag names the same commit here and on origin, that commit is on origin/main, and the first version
# heading of its CHANGELOG.md is the tag. A trial build is notarized like any other and stays valid for ever, so its
# version is below every release and its image is named 14unch3r-probe.dmg. Never upload one.
#
# The image is left in <workspace>/signed/<version>/ (common/paths.sh), and everything else is removed, also after
# Control-C. Any step that fails stops the rest.
#   exit 0 = the image is there and passed every check; 1 = refused or failed, and said; 2 = a wrong call
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
unset L1_CODESIGN L1_APPLICATIONS L1_WINDOW_SRC L1_UPDATE_DIR
usage() { echo "usage: sign-launcher.sh <tag> | sign-launcher.sh --probe <commit> <version>"; exit 2; }
PROBE=0
case "$#:${1:-}" in
  3:--probe) PROBE=1; REV="$2"; VER="$3" ;;
  1:v*) REV="$1"; VER="$1" ;;
  *) usage ;;
esac
for f in paths.sh updates.sh signed-app.sh check-identifiers.sh; do
  [ -f "$HERE/$f" ] || { echo "common/$f is missing from this checkout"; exit 1; }
done
WORKSPACE="$( . "$HERE/paths.sh"; printf '%s' "$CS2_WORK" )"
. "$HERE/updates.sh"; . "$HERE/signed-app.sh"

W=""; MNT=""; NAME=""; TEAM=""; IDENTITY="${L1_SIGN_IDENTITY:-}"; PROFILE="${L1_NOTARY_PROFILE:-}"
clean() {
  [ -z "$MNT" ] || hdiutil detach "$MNT" -quiet 2> /dev/null || hdiutil detach "$MNT" -force -quiet 2> /dev/null
  [ -z "$W" ] || rm -rf "${W:?}"
}
trap clean EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; trap 'exit 129' HUP
tidy() {   # standard input with what names anyone taken out
  V1="$NAME" V2="$TEAM" V3="$IDENTITY" V4="$PROFILE" V5="$W" V6="$HOME" perl -pe '
    BEGIN { @v = (["V5", "<work>"], ["V6", "~"], ["V1", "<organisation>"], ["V2", "<team>"], ["V3", "<identity>"], ["V4", "<profile>"]) }
    for my $v (@v) { my $t = $ENV{$v->[0]}; s/\Q$t\E/$v->[1]/gi if length $t }'
}
stop() {   # <sentence> [a file whose last lines say more]
  echo "STOPPED  $1" | tidy
  [ -z "${2:-}" ] || [ ! -s "$2" ] || tail -n 12 "$2" | tidy | sed 's/^/         /'
  exit 1
}
ok() { echo "ok       $1" | tidy; }

# --- 1. what is asked for
{ [ -z "${L1_TEST_REQUIREMENT:-}" ] && [ -z "${L1_TEST_IMAGE_REQUIREMENT:-}" ]; } || stop "L1_TEST_REQUIREMENT or L1_TEST_IMAGE_REQUIREMENT is set: they are for tests alone"
[[ "$VER" =~ $_L1U_VER ]] || stop "$VER is not a version like v0.5.0"
cd "$HERE/.." && git rev-parse --git-dir > /dev/null 2>&1 || stop "this is not a git checkout"
if [ "$PROBE" = 1 ]; then
  [[ "$VER" =~ ^v0\.0\.[1-9][0-9]*$ ]] || stop "a trial's version is v0.0.<n>, below every release: $VER is not"
  C="$(git rev-parse --verify -q "$REV^{commit}")" || stop "$REV is not a commit here"
  DMG=14unch3r-probe.dmg
else
  case "$VER" in v0.0.*) stop "$VER is a trial's version: use --probe" ;; esac
  C="$(git rev-parse --verify -q "refs/tags/$VER^{commit}")" || stop "there is no tag $VER here"
  REMOTE="$(git ls-remote origin "refs/tags/$VER" "refs/tags/$VER^{}" 2> /dev/null)" || stop "origin did not answer"
  REMOTE="$(printf '%s\n' "$REMOTE" | awk '/\^\{\}$/ { p = $1 } !/\^\{\}$/ && NF { q = $1 } END { print (p == "" ? q : p) }')"
  [ -n "$REMOTE" ] || stop "origin has no tag $VER"
  [ "$REMOTE" = "$C" ] || stop "the tag $VER names one commit here and another on origin"
  git fetch -q origin main 2> /dev/null || stop "main could not be fetched from origin"
  git merge-base --is-ancestor "$C" FETCH_HEAD || stop "the commit of $VER is not on origin/main"
  DMG=14unch3r.dmg
fi
OUT="$WORKSPACE/signed/$VER"
{ [ ! -e "$OUT" ] && [ ! -L "$OUT" ]; } || stop "$OUT is there already: a version is signed once"
[ -d "$WORKSPACE" ] || stop "the workspace $WORKSPACE is not there"
W="$(mktemp -d "${TMPDIR:-/tmp}/sign-launcher.XXXXXX")" || stop "no temporary folder could be made"
W="$(cd "$W" && pwd -P)"; mkdir "$W/src" "$W/app" "$W/image"
if [ "$PROBE" = 0 ]; then
  git show "$C:CHANGELOG.md" > "$W/changelog" 2> /dev/null
  [ "$(l1u_version_of "$W/changelog")" = "$VER" ] || stop "the first version heading of CHANGELOG.md at $VER is not $VER"
fi

# --- 2. who signs
[[ "$IDENTITY" =~ ^[0-9A-Fa-f]{40}$ ]] || stop "L1_SIGN_IDENTITY must be the certificate's SHA-1 hash, 40 digits"
[ -n "$PROFILE" ] || stop "L1_NOTARY_PROFILE is not set"
IDENTITY="$(printf '%s' "$IDENTITY" | tr a-f A-F)"
security find-identity -v -p codesigning 2> /dev/null | grep -q -- " $IDENTITY " || stop "the keychain has no valid identity with that hash"
security find-certificate -a -Z -p 2> /dev/null | awk -v h="$IDENTITY" '
  /^SHA-1 hash: / { mine = ($3 == h) } /BEGIN CERTIFICATE/ { on = mine } on { print } /END CERTIFICATE/ { if (on) exit }' > "$W/cert"
openssl x509 -in "$W/cert" -noout -subject -nameopt multiline,utf8,-esc_msb > "$W/subject" 2> /dev/null || stop "the certificate could not be read"
field() { sed -nE "s/^ *$1 *= //p" "$W/subject" | head -n 1; }
NAME="$(field organizationName)"; TEAM="$(field organizationalUnitName)"
case "$(field commonName)" in "Developer ID Application: "*) ;; *) stop "that certificate is not a Developer ID Application certificate" ;; esac
KEYS="$(l1s_keys "$TEAM")" || stop "the certificate names no team"
xcrun notarytool history --keychain-profile "$PROFILE" > /dev/null 2> "$W/log" || stop "notarytool could not sign in with the profile. The keychain may keep it back while the screen is locked" "$W/log"
git archive "$C" | tar -x -C "$W/src" || stop "the commit could not be copied out"
OURS="$( . "$W/src/common/signed-app.sh"; printf '%s' "$L1S_TEAM" )"
if [ "$PROBE" = 0 ]; then [ "$OURS" = "$TEAM" ] || stop "the team in common/signed-app.sh at $VER does not match the certificate's"; fi
ok "$VER at ${C:0:7}, and the certificate is a Developer ID of a team${OURS:+ that matches common/signed-app.sh}"

# --- 3. the app, from that commit and nothing else
if ! env -u L1_TEST_REQUIREMENT -u L1_TEST_IMAGE_REQUIREMENT L1_SIGN_TEAM="$TEAM" bash "$W/src/common/make-launcher-app.sh" --release "$VER" "$C" --dest "$W/app" > "$W/log" 2>&1; then
  stop "the app was not built" "$W/log"
fi
APP="$W/app/14unch3r.app"
ok "built"
bash "$HERE/check-identifiers.sh" --dir "$W/app" --binaries > "$W/log" 2>&1 || stop "the app holds something that names this Mac or its user, or the check did not run" "$W/log"
ok "nothing in it names this Mac, its user or the organisation"
# The picture behind the icons in the image's window, drawn by that app, with the measures it was drawn by. It comes
# here, so that a failure stops the run before anything is signed.
mkdir "$W/image/.background" "$W/mnt"
LAYOUT="$("$APP/Contents/MacOS/launcher-window" --image-background "$W/image/.background/background.tiff" 2> "$W/log")" || stop "the picture for the image's window was not drawn" "$W/log"
[[ "$LAYOUT" =~ ^[0-9]+(\ [0-9]+){5}$ ]] || stop "the measures of the image's window are not six numbers"

# --- 4. signed, notarized, and its ticket put into it
echo "         Signing. macOS may ask for the key twice, for the app and later for the image: Always Allow answers both."
codesign --force --options runtime --timestamp --sign "$IDENTITY" "$APP" > "$W/log" 2>&1 || stop "the app was not signed" "$W/log"
codesign -dvv "$APP" > "$W/log" 2>&1
grep -q '^CodeDirectory .*flags=0x[0-9a-f]*([^)]*runtime' "$W/log" || stop "the signature lacks the hardened runtime"
grep -q '^Timestamp=' "$W/log" || stop "the signature has no secure timestamp"
[ -z "$(codesign -d --entitlements - --xml "$APP" 2> /dev/null)" ] || stop "the signature carries an entitlement"
l1s_check "$APP" "$TEAM" --strict || stop "the signed app does not pass the project's own test"
ok "signed, with the hardened runtime and a timestamp, and no entitlement"
notarize() {   # <file> <what it is>: accepted by Apple, with nothing in its log; or the end
  local rc=0 id status n
  xcrun notarytool submit "$1" --keychain-profile "$PROFILE" --wait --timeout 45m --output-format json > "$W/answer" 2> "$W/log" || rc=$?
  id="$(plutil -extract id raw "$W/answer" 2> /dev/null)" || stop "Apple took no submission of the $2 (notarytool's exit code: $rc)" "$W/log"
  [[ "$id" =~ ^[0-9a-fA-F-]{36}$ ]] || stop "Apple's answer about the $2 could not be read"
  status="$(plutil -extract status raw "$W/answer" 2> /dev/null)"
  xcrun notarytool log "$id" --keychain-profile "$PROFILE" "$W/notes" > "$W/log" 2>&1
  n="$(python3 -I -c '
import json, sys
d = json.load(open(sys.argv[1])); i = d.get("issues") or []
print(len(i) if d.get("status") == "Accepted" else "status " + str(d.get("status")))
for x in i: sys.stderr.write("%s: %s\n" % (x.get("path"), x.get("message")))' "$W/notes" 2> "$W/issues")" || n="unread"
  [ "$status" = Accepted ] || stop "Apple did not accept the $2: ${status:-no status} (notarytool's exit code: $rc, submission $id)" "$W/issues"
  [ "$n" = 0 ] || stop "Apple's log about the $2 is not clean: $n (submission $id)" "$W/issues"
  ok "Apple accepted the $2, with no issue in its log (notarytool's exit code: $rc)"
}
echo "         Sending the app to Apple. This can take some minutes."
ditto -c -k --keepParent "$APP" "$W/app.zip" || stop "the app could not be packed"
notarize "$W/app.zip" app
xcrun stapler staple "$APP" > "$W/log" 2>&1 || stop "the ticket could not be put into the app" "$W/log"

# --- 5. the image, signed, notarized, and its ticket put into it
ditto "$APP" "$W/image/14unch3r.app" && ln -s /Applications "$W/image/Applications" || stop "the image's folder could not be made"
IMG="$W/$DMG"
attach() {   # <image> <option>...: sets MNT to its volume, mounted where nothing else looks
  local img="$1"; shift
  hdiutil attach -nobrowse -noautoopen -mountrandom "$W/mnt" -plist "$@" "$img" > "$W/attached" 2> "$W/log" || stop "the image does not open" "$W/log"
  MNT="$(python3 -I -c '
import plistlib, sys
print(next(e["mount-point"] for e in plistlib.load(open(sys.argv[1], "rb"))["system-entities"] if "mount-point" in e))' "$W/attached" 2> /dev/null)"
  [ -n "$MNT" ] || stop "the image has no volume"
}
letgo() {   # a volume that was just written to can be in use for a moment
  local i
  for i in 1 2 3 4 5; do hdiutil detach "$MNT" -quiet 2> /dev/null && { MNT=""; return 0; }; sleep 1; done
  stop "the image could not be let go"
}
# Made so that it can be written to, laid out (common/image-window.py says how and why there), then made the real one.
hdiutil create -volname 14unch3r -srcfolder "$W/image" -fs HFS+ -format UDRW "$W/open.dmg" > "$W/log" 2>&1 || stop "the image was not made" "$W/log"
attach "$W/open.dmg"
python3 -I "$W/src/common/image-window.py" "$MNT" $LAYOUT 2> "$W/log" || stop "the image's window was not laid out" "$W/log"
rm -rf "${MNT:?}/.fseventsd"
letgo
hdiutil convert "$W/open.dmg" -format UDZO -o "$IMG" > "$W/log" 2>&1 || stop "the image was not made" "$W/log"
codesign --force --timestamp --identifier "$L1S_ID.dmg" --sign "$IDENTITY" "$IMG" > "$W/log" 2>&1 || stop "the image was not signed" "$W/log"
echo "         Sending the image to Apple."
notarize "$IMG" image
xcrun stapler staple "$IMG" > "$W/log" 2>&1 || stop "the ticket could not be put into the image" "$W/log"

# --- 6. the finished image, as a player gets it
attach "$IMG" -readonly
[ "$(LC_ALL=C ls -A "$MNT" | tr '\n' ' ')" = ".DS_Store .background 14unch3r.app Applications " ] && [ "$(readlink "$MNT/Applications")" = /Applications ] \
  && [ "$(ls -A "$MNT/.background")" = background.tiff ] || stop "the image does not hold the app, the Applications link and the look of its window alone"
mkdir "$W/look" && cp "$MNT/.DS_Store" "$MNT/.background/background.tiff" "$W/look/" || stop "the look of the image's window could not be read"
bash "$HERE/check-identifiers.sh" --dir "$W/look" --binaries > "$W/log" 2>&1 || stop "the look of the image's window names this Mac or its user, or the check did not run" "$W/log"
IN="$MNT/14unch3r.app"
[ "$(l1s_version "$IN")" = "$VER"$'\t'"$C" ] || stop "the app in the image has another version or commit"
[ "$(plutil -extract L1Requirement raw "$IN/Contents/Info.plist" 2> /dev/null)
$(plutil -extract L1ImageRequirement raw "$IN/Contents/Info.plist" 2> /dev/null)" = "$KEYS" ] || stop "the app in the image carries other requirements than the project's"
l1s_notarized "$IN" "$TEAM" || stop "the app in the image does not pass the project's test with notarization"
xcrun stapler validate "$IN" > "$W/log" 2>&1 || stop "the app in the image carries no ticket" "$W/log"
spctl -a -t exec -vv "$IN" > "$W/log" 2>&1 || stop "macOS would not open the app in the image" "$W/log"
syspolicy_check distribution "$IN" > "$W/log" 2>&1 || stop "syspolicy_check found a fault in the app" "$W/log"
ok "the app in the image: its version, commit and requirements, its notarization, its ticket, and macOS would open it"
letgo
l1s_check_image "$IMG" "$TEAM" || stop "the image does not pass the project's test"
xcrun stapler validate "$IMG" > "$W/log" 2>&1 || stop "the image carries no ticket" "$W/log"
spctl -a -t open --context context:primary-signature -vv "$IMG" > "$W/log" 2>&1 || stop "macOS would not open the image" "$W/log"
SIZE="$(stat -f %z "$IMG")"
[ "$SIZE" -lt 52428800 ] || stop "the image is $SIZE bytes: installed copies take nothing over 50 MB"
ok "the image: its signature and its ticket, and macOS would open it"

# --- 7. left for James
mkdir -p "$OUT" && mv "$IMG" "$OUT/$DMG" || stop "the image could not be put into $OUT"
echo
echo "$OUT/$DMG" | tidy
echo "$SIZE bytes, sha256 $(shasum -a 256 < "$OUT/$DMG" | cut -d' ' -f1)"
[ "$PROBE" = 0 ] || echo "This is a trial. It is never to be uploaded."
