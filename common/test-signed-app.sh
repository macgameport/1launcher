#!/bin/bash
# test-signed-app.sh -- common/signed-app.sh, what a signed 14unch3r is (docs/plans/signed-app.md, 3.6; ST12). The
# real codesign judges bundles made here and signed ad hoc, which no certificate is needed for, so every real answer
# is a no; the yes comes from a stub that reads the requirement it was given. Nothing is looked for in the real
# Applications folders, and no name or team of anybody's is in here: ABCDE12345 is made up.
#   bash common/test-signed-app.sh   exit 0 = every case passed
#   MUTANT=1 ...   the requirement not given to codesign; must exit 1
#   MUTANT=2 ...   the team left out of the requirement; must exit 1
#   MUTANT=3 ...   the two places asked in the other order; must exit 1
#   MUTANT=4 ...   a search with no team; must exit 1
#   MUTANT=5 ...   --strict not handed on; must exit 1
#   MUTANT=6 ...   always strict; must exit 1
#   MUTANT=7 ...   a link taken for the app; must exit 1
#   MUTANT=8 ...   a wrapper's shape not refused; must exit 1
#   MUTANT=9 ...   the identifier not looked at; must exit 1
#   MUTANT=10 ...  a version of any form; must exit 1
#   MUTANT=11 ...  a certificate's mark left out; must exit 1
#   MUTANT=12 ...  the notarized test without the word notarized; must exit 1
#   MUTANT=13 ...  Apple not asked about the notarization; must exit 1
#   MUTANT=14 ...  the image held against the app's text; must exit 1
#   MUTANT=15 ...  the notarized test without the rest of the test; must exit 1
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/signed-app.sh" ] || { echo "REFUSED: common/signed-app.sh not found"; exit 2; }
T="$(mktemp -d /tmp/signed-app-test.XXXX)"; trap 'rm -rf "$T"' EXIT
F="$T/signed-app.sh"; cp "$HERE/signed-app.sh" "$F"
mutated() { echo "REFUSED: mutant did not apply"; exit 2; }
sub() {   # <fixed text> <new text>: on the one line that holds it
  [ "$(grep -cF -- "$1" "$F")" = 1 ] || mutated
  OLD="$1" NEW="$2" awk '{ i = index($0, ENVIRON["OLD"]); if (i) $0 = substr($0, 1, i - 1) ENVIRON["NEW"] substr($0, i + length(ENVIRON["OLD"])); print }' "$F" > "$F.new" && mv "$F.new" "$F"
  bash -n "$F" || mutated
}
case "${MUTANT:-0}" in
  0) ;;
  1) sub '--verify $strict -R="$text" ' '--verify $strict ' ;;
  2) sub ' and certificate leaf[subject.OU] = "%s"\n'"'"' "$1" "$2"' '\n'"'"' "$1"' ;;
  3) sub 'for app in "${L1_APPLICATIONS:-/Applications}/14unch3r.app" "$HOME/Applications/14unch3r.app"; do' 'for app in "$HOME/Applications/14unch3r.app" "${L1_APPLICATIONS:-/Applications}/14unch3r.app"; do' ;;
  4) sub '[ -n "$L1S_TEAM" ] || return 1' 'L1S_TEAM="${L1S_TEAM:-ABCDE12345}"' ;;
  5) sub '[ "${3:-}" = --strict ] && strict=--strict' ':' ;;
  6) sub '[ "${3:-}" = --strict ] && strict=--strict' 'strict=--strict' ;;
  7) sub '[ -d "$1" ] && [ ! -L "$1" ]' '[ -d "$1" ]' ;;
  8) sub '{ [ ! -e "$1/Contents/SharedSupport" ] && [ ! -L "$1/Contents/SharedSupport" ]; } || return 1' ':' ;;
  9) sub '" = "$L1S_ID" ] || return 1' '" != "" ] || return 1' ;;
  10) sub '[[ "$v" =~ $_L1S_VER ]] && ' '' ;;
  11) sub 'certificate leaf[field.1.2.840.113635.100.6.1.13] exists and ' '' ;;
  12) sub 'text="$(l1s_keys "$2" | sed -n 1p)"' 'text="$(l1s_requirement "$2")"' ;;
  13) sub ' --check-notarization' '' ;;
  14) sub 'text="$(l1s_keys "${2:-}" | sed -n 2p)"' 'text="$(l1s_keys "${2:-}" | sed -n 1p)"' ;;
  15) sub 'l1s_check "$1" "${2:-}" --strict || return 1' ':' ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}
TEAM=ABCDE12345; C40=0123456789abcdef0123456789abcdef01234567
app() {   # <path> [<identifier> [<requirement text of its own>]]: a small signed bundle
  rm -rf "${1:?}"; mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"; cp /usr/bin/true "$1/Contents/MacOS/launcher-window"; echo data > "$1/Contents/Resources/data"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>%s</string><key>CFBundleExecutable</key><string>launcher-window</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>0.5.0</string><key>L1Commit</key><string>%s</string></dict></plist>\n' "${2:-local.1launcher.window}" "$C40" > "$1/Contents/Info.plist"
  if [ -n "${3:-}" ]; then codesign --force -s - -r="designated => $3" "$1" 2> /dev/null; else codesign --force -s - "$1" 2> /dev/null; fi || { echo "REFUSED: codesign could not sign a bundle ad hoc"; exit 2; }
}
in_file() { ( set -eu; . "$F"; "$@" ); }   # as a script under set -eu has it
yn() { if "$@"; then echo yes; else echo no; fi; }
# a codesign that says yes to anything, and writes down its arguments, one per line
printf '#!/bin/bash\nprintf "%%s\\n" "$@" >> "%s/args"\nexit 0\n' "$T" > "$T/yes"; chmod +x "$T/yes"
YES() { L1_CODESIGN="$T/yes" "$@"; }

REQ="$(in_file l1s_requirement $TEAM)"
check "the requirement compiles, and so do the two texts a signed copy carries" \
  "$(csreq -r="$REQ" -t > /dev/null 2>&1; echo $?):$(in_file l1s_keys $TEAM | while IFS= read -r l; do csreq -r="$l" -t > /dev/null 2>&1; printf '%s' $?; done)" "0:00"
check "those two: the app's with notarized, and the image's with its own identifier" \
  "$([ "$(in_file l1s_keys $TEAM | sed -n 1p)" = "$REQ and notarized" ] && echo app):$(in_file l1s_keys $TEAM | sed -n 2p | grep -c '^identifier "local.1launcher.window.dmg" and '):$(in_file l1s_keys $TEAM | sed -n 2p | grep -c notarized)" "app:1:0"
check "a team that is no team's identifier gives no text" "$(for t in '' abcde12345 ABCDE1234 'ABCDE12345"' ABCDE123456; do in_file l1s_requirement "$t"; printf '%s' $?; done)" 11111

# what the real codesign refuses
app "$T/a/14unch3r.app"
check "an ad hoc bundle with the identifier verifies, strictly, and is refused" "$(codesign --verify --strict "$T/a/14unch3r.app" 2>/dev/null; echo $?):$(yn in_file l1s_check "$T/a/14unch3r.app" $TEAM)" "0:no"
app "$T/b/14unch3r.app" "" "$REQ"
check "one that carries the project's requirement as its own text prints it, and is refused" \
  "$(codesign -d -r- "$T/b/14unch3r.app" 2>/dev/null | grep -c 'subject.OU. = ABCDE12345'):$(yn in_file l1s_check "$T/b/14unch3r.app" $TEAM)" "1:no"
check "an app of Apple's is refused, also when the identifier asked for is its own" \
  "$(yn in_file l1s_check /System/Applications/Calculator.app $TEAM):$( ( . "$F"; L1S_ID=com.apple.calculator; yn l1s_check /System/Applications/Calculator.app $TEAM ) )" "no:no"

# the rest of the test, with a text that an ad hoc bundle can satisfy: the identifier alone
ident() { ( . "$F"; l1s_requirement() { echo 'identifier "local.1launcher.window"'; }; l1s_check "$@" ); }
check "with a text it satisfies, an unchanged bundle passes, strictly too" "$(yn ident "$T/a/14unch3r.app" $TEAM):$(yn ident "$T/a/14unch3r.app" $TEAM --strict)" "yes:yes"
xattr -wx com.apple.FinderInfo 0000000000000000000C00000000000000000000000000000000000000000000 "$T/a/14unch3r.app"
check "with a colour label of Finder's on it: it passes, and fails with --strict" "$(yn ident "$T/a/14unch3r.app" $TEAM):$(yn ident "$T/a/14unch3r.app" $TEAM --strict)" "yes:no"
xattr -c "$T/a/14unch3r.app"; echo more >> "$T/a/14unch3r.app/Contents/Resources/data"
check "a file of it changed after it was signed: refused" "$(yn ident "$T/a/14unch3r.app" $TEAM)" no

# what codesign is given, read by a stub that says yes
app "$T/a/14unch3r.app"; : > "$T/args"
check "a yes of codesign's is a yes" "$(YES yn in_file l1s_check "$T/a/14unch3r.app" $TEAM)" yes
check "...it was given the identifier, the two marks of a Developer ID and the team, with -R, and not --strict" \
  "$(grep -c '^-R=identifier "local.1launcher.window" and anchor apple generic ' "$T/args"):$(grep -c '1\[field.1.2.840.113635.100.6.2.6\] exists .*leaf\[field.1.2.840.113635.100.6.1.13\] exists .*leaf\[subject.OU\] = "ABCDE12345"$' "$T/args"):$(grep -c '^--strict$' "$T/args")" "1:1:0"
: > "$T/args"; YES in_file l1s_check "$T/a/14unch3r.app" $TEAM --strict
check "...and --strict when it is asked for" "$(grep -c '^--strict$' "$T/args")" 1
ln -s "$T/a/14unch3r.app" "$T/link.app"; app "$T/w/14unch3r.app"; mkdir -p "$T/w/14unch3r.app/Contents/SharedSupport"; app "$T/o/14unch3r.app" local.someone.else
check "refused before codesign is asked: a link, a wrapper's shape, another identifier, nothing there" \
  "$(for a in "$T/link.app" "$T/w/14unch3r.app" "$T/o/14unch3r.app" "$T/none.app"; do YES yn in_file l1s_check "$a" $TEAM; done | tr '\n' ' ')" "no no no no "

# notarized, and the image
: > "$T/args"
check "l1s_notarized asks for the project's text with notarized, strictly, and for Apple's word" \
  "$(YES yn in_file l1s_notarized "$T/a/14unch3r.app" $TEAM):$(grep -cxF -- "-R=$REQ and notarized" "$T/args"):$(grep -c '^--check-notarization$' "$T/args"):$(grep -c '^--strict$' "$T/args")" "yes:1:1:2"
check "...and refuses what l1s_check refuses: a wrapper's shape, and an ad hoc bundle by the real codesign" \
  "$(YES yn in_file l1s_notarized "$T/w/14unch3r.app" $TEAM):$(yn in_file l1s_notarized "$T/a/14unch3r.app" $TEAM)" "no:no"
echo image > "$T/i.dmg"; codesign --force -s - --identifier local.1launcher.window.dmg "$T/i.dmg" 2> /dev/null; ln -s "$T/i.dmg" "$T/il.dmg"; : > "$T/args"
check "l1s_check_image asks for the image's own identifier and the team" \
  "$(YES yn in_file l1s_check_image "$T/i.dmg" $TEAM):$(grep -c '^-R=identifier "local.1launcher.window.dmg" .*"ABCDE12345"$' "$T/args")" "yes:1"
check "...and refuses a link, a folder, no team, and one signed ad hoc by the real codesign" \
  "$(YES yn in_file l1s_check_image "$T/il.dmg" $TEAM):$(YES yn in_file l1s_check_image "$T/a" $TEAM):$(YES yn in_file l1s_check_image "$T/i.dmg" ""):$(yn in_file l1s_check_image "$T/i.dmg" $TEAM)" "no:no:no:no"

# the version
check "the version and the commit of a signed copy" "$(in_file l1s_version "$T/a/14unch3r.app")" "v0.5.0	$C40"
plutil -replace CFBundleShortVersionString -string '0.5;x' "$T/o/14unch3r.app/Contents/Info.plist"; plutil -replace L1Commit -string no "$T/w/14unch3r.app/Contents/Info.plist"
check "a version or a commit of another form is none" "$(yn in_file l1s_version "$T/o/14unch3r.app"):$(yn in_file l1s_version "$T/w/14unch3r.app"):$(yn in_file l1s_version "$T/none.app")" "no:no:no"

# the search
find_in() { ( set -eu; HOME="$T/h"; L1_APPLICATIONS="$T/sys"; L1_CODESIGN="$T/yes"; . "$F"; L1S_TEAM="$1"; l1s_find ) | sed "s#$T/##"; }
app "$T/sys/14unch3r.app"; app "$T/h/Applications/14unch3r.app"
check "the system's Applications folder comes first" "$(find_in $TEAM)" "sys/14unch3r.app"
rm -rf "${T:?}/sys"; check "...then the home's" "$(find_in $TEAM)" "h/Applications/14unch3r.app"
# Since v0.5.0 the file names the team (SA8). A caller's own L1S_TEAM never stands: the file's replaces it; and a copy of
# the file with the team taken out finds none, as every copy did before the first signed release.
sed 's/^L1S_TEAM=.*/L1S_TEAM=""/' "$F" > "$T/unset.sh"
check "the file names one team, of a team's form; a caller's set beforehand is replaced by it; with the team unset, it finds none" \
  "$(grep -c '^L1S_TEAM="[A-Z0-9]\{10\}"$' "$HERE/signed-app.sh"):$( (export L1S_TEAM=ZZZZZZZZZZ; . "$F"; [ "$L1S_TEAM" != ZZZZZZZZZZ ] && echo replaced) ):$( (export L1S_TEAM=$TEAM HOME="$T/h" L1_APPLICATIONS="$T/sys" L1_CODESIGN="$T/yes"; . "$T/unset.sh"; l1s_find; echo $?) )" "1:replaced:1"
rm -rf "${T:?}/h"; check "with no app in either place: none" "$(find_in $TEAM; echo end)" end

echo "$fails failure(s)"
[ "$fails" = 0 ]
