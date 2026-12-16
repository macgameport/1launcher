#!/bin/bash
# test-check-identifiers.sh -- the two classes common/check-identifiers.sh reads from the certificate that signs
# 14unch3r (docs/plans/signed-app.md, 3.8; ST22): the organisation's name, allowed nowhere, and its team, allowed on
# one line of common/signed-app.sh and in two strings of an Info.plist. A made-up certificate, made here, comes from a
# stub `security`; the repo is a scratch one and the home is empty. Neither value may be in the check's output.
#   bash common/test-check-identifiers.sh            exit 0 = every case passed
#   MUTANT=<n> bash common/test-check-identifiers.sh   must exit 1:
#     1 the whole of common/signed-app.sh allowed       2 the key before the string not compared
#     3 the certificate not read                        4 the name without its company form not looked for
#     5 the file on disk read for the staged one        6 no allowance at all
#     7 --binaries not heard
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d /tmp/check-identifiers-test.XXXX)"; trap 'rm -rf "$T"' EXIT
R="$T/repo"; mkdir -p "$R/common" "$T/home" "$T/bin"; S="$R/common/check-identifiers.sh"
cp "$HERE/check-identifiers.sh" "$S"
case "${MUTANT:-0}" in
  0) ;;
  1) sed -i '' 's|grep -c -x -F "L1S_TEAM=\\"\$team\\""|grep -c -F "$team"|' "$S" ;;
  2) sed -i '' 's|^               { key = .*|               { key = /<key>/ }|' "$S" ;;
  3) sed -i '' 's|^\$(security find-certificate |$(true |' "$S" ;;
  4) sed -i '' '/^       add signing-name "\$(printf/s|.*|       : ;;|' "$S" ;;
  5) sed -i '' 's|git -C "\$REPO" show :common/signed-app.sh 2>/dev/null|cat "$REPO/common/signed-app.sh"|' "$S" ;;
  6) sed -i '' 's|^  echo "\${n:-0}"$|  echo 0|' "$S" ;;
  7) sed -i '' 's|--binaries) KINDS=-a; shift ;;|--binaries) shift ;;|' "$S" ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
if [ "${MUTANT:-0}" != 0 ]; then
  cmp -s "$HERE/check-identifiers.sh" "$S" && { echo "REFUSED: mutant did not apply"; exit 2; }
  bash -n "$S" || { echo "REFUSED: the mutant does not parse"; exit 2; }
fi
NAME='Quillfeather Works, LLC'; SHORT='Quillfeather Works'; TEAM=QW7Z1X2Y3V
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -keyout "$T/key" -out "$T/cert" \
  -subj "/CN=Developer ID Application: $NAME ($TEAM)/OU=$TEAM/O=$NAME/C=US" 2>/dev/null || { echo "REFUSED: openssl made no certificate"; exit 2; }
printf '#!/bin/bash\n[ "$1" = find-certificate ] && [ -f "%s/cert" ] && cat "%s/cert"\nexit 0\n' "$T" "$T" > "$T/bin/security"; chmod +x "$T/bin/security"
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}
g() { HOME="$T/home" git -C "$R" "$@"; }
run() {   # [arguments]: <hits of the name>:<hits of the team>, - for a class that is not listed
  HOME="$T/home" PATH="$T/bin:$PATH" bash "$S" "$@" > "$T/out" 2>&1
  cat "$T/out" >> "$T/all"
  for c in signing-name signing-team; do awk -v c="$c" '$2 == c { n = $1 } END { printf "%s:", (n == "" ? "-" : n) }' "$T/out"; done
}
put() { printf '%s\n' "$2" > "$R/$1"; g add -A; }
g init -q; put a.txt 'nothing'; put common/signed-app.sh 'L1S_TEAM=""'
check "a tree with neither: both classes are listed at 0" "$(run)" "0:0:"
put a.txt "made by $NAME"
check "the name in a file is found, whole and without its company form" "$(run)" "2:0:"
put a.txt "made by the people of $SHORT"
check "the name without its company form is found" "$(run)" "1:0:"
put a.txt nothing; put "$SHORT.txt" nothing
check "...and in a file's name" "$(run)" "1:0:"
g rm -q -f "$SHORT.txt"; put a.txt "team $TEAM"
check "the team in another file is found" "$(run)" "0:1:"
put a.txt "L1S_TEAM=\"$TEAM\""
check "...also on a line of the allowed form" "$(run)" "0:1:"
put a.txt nothing; put common/signed-app.sh "L1S_TEAM=\"$TEAM\""
check "the one line of common/signed-app.sh is allowed, on disk and staged" "$(run)$(run --cached)" "0:0:0:0:"
put common/signed-app.sh "L1S_TEAM=\"$TEAM\"
# $TEAM is ours"
check "...a second line of that file is not" "$(run)$(run --cached)" "0:1:0:1:"
put common/signed-app.sh "# team $TEAM"; printf 'L1S_TEAM="%s"\n' "$TEAM" > "$R/common/signed-app.sh"
check "--cached looks at the staged file: the line there is not the allowed one" "$(run --cached)" "0:1:"
check "a commit message has no allowance" "$(printf 'L1S_TEAM="%s"\n' "$TEAM" > "$T/msg"; put common/signed-app.sh 'L1S_TEAM=""'; run --message "$T/msg")" "0:1:"
D="$T/dir/14unch3r.app/Contents"; mkdir -p "$D"
cat > "$D/Info.plist" << XML
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict><key>CFBundleName</key><string>x</string></dict></plist>
XML
plutil -insert L1Requirement -string "subject.OU = \"$TEAM\" and notarized" "$D/Info.plist"
plutil -insert L1ImageRequirement -string "subject.OU = \"$TEAM\"" "$D/Info.plist"
check "a bundle's two requirements may hold the team" "$(run --dir "$T/dir")" "0:0:"
plutil -insert L1Other -string "$TEAM" "$D/Info.plist"
check "...another key of it may not" "$(run --dir "$T/dir")" "0:1:"
printf 'a\0b%s\0' "$SHORT" > "$T/dir/program"
check "a program in the folder is looked into with --binaries, and not without" "$(run --dir "$T/dir")$(run --dir "$T/dir" --binaries)" "0:1:1:1:"
check "the name and the team are never printed" "$(grep -c -i -e "$TEAM" -e "$SHORT" "$T/all")" 0
mv "$T/cert" "$T/cert.away"
check "a Mac without the certificate: neither class is listed" "$(run)" "-:-:"
echo "$fails failure(s)"
[ "$fails" = 0 ]
