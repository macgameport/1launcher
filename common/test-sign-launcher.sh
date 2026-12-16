#!/bin/bash
# test-sign-launcher.sh -- common/sign-launcher.sh (docs/plans/signed-app.md, 3.7; ST16) in a scratch repository with a
# scratch origin. Nothing is signed with a certificate and nothing reaches Apple: `codesign` is a stub that signs ad hoc
# with the real program, `security` gives a made-up certificate, and notarytool, stapler, spctl and syspolicy_check are
# stubs that record their calls. The window's program is compiled once and handed out by the stub compiler. The disk
# image is a real one, attached without a window. The tool's test of a signature is the project's own, which
# common/test-signed-app.sh holds against the real codesign; here its -R text is recorded and the rest is real.
#   bash common/test-sign-launcher.sh            exit 0 = every case passed
#   MUTANT=<n> bash common/test-sign-launcher.sh   must exit 1:
#     1 the tag here not held against origin's      2 a commit that is not on origin/main taken
#     3 the changelog's heading not looked at       4 any version taken for a trial
#     5 the team not held against signed-app.sh     6 a test's requirement taken from the environment
#     7 notarytool's exit code trusted              8 the working tree built in place of the commit
#     9 nothing cleaned up after a signal          10 the issues in Apple's log not looked at
#    11 another kind of certificate taken          12 the hardened runtime not looked for
#    13 a version signed twice                     14 the notarized test of the finished app dropped
#    15 the ticket not put into the app            16 the identifiers not looked for
#    17 what Apple's programs print quoted as it is   18 the app's two requirements not looked at
#    19 the image not looked at by macOS           20 the version in the image not looked at
#    21 a trial's image named like a release's     22 a missing timestamp taken
#    23 the profile not tried before anything is signed
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
unset L1_SIGN_IDENTITY L1_NOTARY_PROFILE L1_SIGN_TEAM L1_PROBE_PORT L1_DATA_ROOT L1_WORK_ROOT CS2_WORK_DIR CS2_PATCH_DIR
HERE="$(cd "$(dirname "$0")" && pwd)"
xcrun -f swiftc > /dev/null 2>&1 || { echo "REFUSED: swiftc is missing; nothing was tested"; exit 2; }
T="$(mktemp -d /tmp/sign-launcher-test.XXXX)"; T="$(cd "$T" && pwd -P)"
trap 'rm -rf "${T:?}"' EXIT
R="$T/repo"; S="$R/common/sign-launcher.sh"; mkdir -p "$R/common" "$T/bin" "$T/home" "$T/tmp"
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}

# --- the certificate, and the stubs
NAME='Quillfeather Works, LLC'; TEAM=QW7Z1X2Y3V; PROFILE=quill-notary-profile
cert() {   # <file> <the common name's kind>: makes it, and prints its hash
  openssl req -x509 -newkey rsa:2048 -nodes -days 2 -keyout "$T/key" -out "$1" -subj "/CN=$2: $NAME ($TEAM)/OU=$TEAM/O=$NAME/C=US" 2> /dev/null
  openssl x509 -in "$1" -noout -fingerprint -sha1 | sed 's/.*=//; s/://g'
}
HASH="$(cert "$T/cert" "Developer ID Application")"; HASH2="$(cert "$T/cert2" "Apple Development")"
[ "${#HASH}:${#HASH2}" = 40:40 ] || { echo "REFUSED: openssl made no certificate"; exit 2; }
stub() { printf '#!/bin/bash\n%s\n' "$2" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
export CALLS="$T/calls" ST="$T/st0"
stub security 'case "$1" in
  find-identity) echo "  1) '"$HASH"' \"one\""; echo "  2) '"$HASH2"' \"two\"" ;;
  find-certificate) case "$*" in *"-c "*) cat "'"$T"'/cert" ;; *)
    echo "SHA-256 hash: 00"; echo "SHA-1 hash: '"$HASH2"'"; cat "'"$T"'/cert2"; echo "SHA-1 hash: '"$HASH"'"; cat "'"$T"'/cert" ;; esac ;;
esac'
stub codesign 'a=(); sign=0; for x; do
  case "$x" in --timestamp) ;; '"$HASH"'|'"$HASH2"') a+=(-) ;; --check-notarization) echo "NOTARIZED-ASKED" >> "$CALLS" ;;
    -R=*) echo "REQUIREMENT ${x#-R=}" >> "$CALLS" ;; runtime) [ -n "${STUB_NO_RUNTIME:-}" ] && a+=(library) || a+=(runtime) ;;
    *) a+=("$x") ;; esac
  [ "$x" = --sign ] && sign=1; done
[ "$sign" = 1 ] && { echo "SIGN" >> "$CALLS"; [ -n "${STUB_SIGN_FAILS:-}" ] && { echo "'"$NAME"' ('"$TEAM"') '"$HASH"' '"$PROFILE"' $HOME/x: errSecInternal" >&2; exit 1; }; }
case "$*" in *--check-notarization*) [ -n "${STUB_NOT_NOTARIZED:-}" ] && exit 3 ;; esac
/usr/bin/codesign "${a[@]}"; rc=$?
case "$1" in -dvv) [ -n "${STUB_NO_TS:-}" ] || echo "Timestamp=16 Dec 2026 at 12:00:00" >&2 ;; esac
exit $rc'
stub xcrun 'case "$1 ${2:-}" in
  "-f swiftc") echo /stub/swiftc ;;
  "swiftc "*) while [ $# -gt 0 ]; do [ "$1" = -o ] && cp "'"$T"'/program" "$2"; shift; done; exit 0 ;;
  "notarytool history") [ -z "${STUB_NO_PROFILE:-}" ] || { echo "Error: No Keychain password item found for profile: '"$PROFILE"'" >&2; exit 69; } ;;
  "notarytool submit") n=$(( $(cat "$ST/n" 2>/dev/null || echo 0) + 1 )); echo $n > "$ST/n"; echo "SUBMIT $(basename "$3")" >> "$CALLS"
     [ "${STUB_HANG:-}" = submit ] && { : > "$ST/hanging"; exec /bin/sleep 60; }
     [ -n "${STUB_NO_ANSWER:-}" ] && { echo "Error: no such profile '"$PROFILE"'" >&2; exit 69; }
     s=Accepted; [ "${STUB_INVALID:-}" = $n ] && s=Invalid
     echo "{\"id\":\"00000000-0000-0000-0000-00000000000$n\",\"status\":\"$s\",\"message\":\"Processing complete\"}" ;;
  "notarytool log") n=${3: -1}; s=Accepted; [ "${STUB_INVALID:-}" = $n ] && s=Invalid; i=null
     [ "${STUB_ISSUE:-}" = $n ] && i="[{\"path\":\"14unch3r.app\",\"message\":\"a warning of Apple\"}]"
     echo "{\"status\":\"$s\",\"issues\":$i}" > "${@: -1}" ;;
  "stapler staple") echo "STAPLE $(basename "$3")" >> "$CALLS"; [ -d "$3" ] && echo ticket > "$3/Contents/CodeResources"; exit 0 ;;
  "stapler validate") echo "VALIDATE $(basename "$3")" >> "$CALLS"; [ ! -d "$3" ] || [ -f "$3/Contents/CodeResources" ] ;;
  *) echo "XCRUN? $*" >> "$CALLS"; exit 1 ;;
esac'
stub spctl 'echo "SPCTL $3" >> "$CALLS"; [ "${STUB_HANG:-}" = mounted ] && { : > "$ST/hanging"; exec /bin/sleep 60; }
[ "${STUB_SPCTL:-}" != "$3" ]'
stub syspolicy_check 'echo "SYSPOLICY $1" >> "$CALLS"; [ -z "${STUB_SYSPOLICY:-}" ]'
stub gh 'echo "GH $*" >> "$CALLS"'

# --- the repository: the real scripts, the test of a signature pointed at the stub
for f in sign-launcher.sh make-launcher-app.sh updates.sh signed-app.sh check-identifiers.sh paths.sh games.tsv; do cp "$HERE/$f" "$R/common/"; done
echo '// handed out by the stub compiler' > "$R/common/launcher-window.swift"
xcrun swiftc -O -target arm64-apple-macos14.0 -o "$T/program" "$HERE/launcher-window.swift" 2> /dev/null || { echo "REFUSED: the window's program does not compile"; exit 2; }
sed -i '' "s|/usr/bin/codesign|$T/bin/codesign|" "$R/common/signed-app.sh"
swap() {   # <fixed text> <new text>: in the tool
  python3 -I - "$S" "$1" "$2" << 'PY' || { echo "REFUSED: mutant did not apply"; exit 2; }
import sys
p, a, b = sys.argv[1:4]; s = open(p).read()
assert s.count(a) == 1
open(p, "w").write(s.replace(a, b))
PY
}
case "${MUTANT:-0}" in
  0) ;;
  1) swap '[ "$REMOTE" = "$C" ] || stop' ': || stop' ;;
  2) swap 'git merge-base --is-ancestor "$C" FETCH_HEAD || stop' ': || stop' ;;
  3) swap '[ "$(l1u_version_of "$W/changelog")" = "$VER" ] || stop' ': || stop' ;;
  4) swap '[[ "$VER" =~ ^v0\.0\.[1-9][0-9]*$ ]] || stop' ': || stop' ;;
  5) swap '[ "$OURS" = "$TEAM" ] || stop' ': || stop' ;;
  6) swap '{ [ -z "${L1_TEST_REQUIREMENT:-}" ] && [ -z "${L1_TEST_IMAGE_REQUIREMENT:-}" ]; } || stop' ': || stop' ;;
  7) swap '[ "$status" = Accepted ] || stop' '[ "$rc" = 0 ] || stop'; swap '[ "$n" = 0 ] || stop' ': || stop' ;;
  8) swap 'git archive "$C" | tar -x -C "$W/src" || stop' 'cp -R "$HERE" "$W/src/" || stop' ;;
  9) swap "trap clean EXIT; trap 'exit 130' INT; trap 'exit 143' TERM;" "trap - EXIT;" ;;
  10) swap '[ "$n" = 0 ] || stop' ': || stop' ;;
  11) swap '"Developer ID Application: "*) ;; *) stop' '*) ;; x) stop' ;;
  12) swap "flags=0x[0-9a-f]*([^)]*runtime' \"\$W/log\" || stop" "flags=' \"\$W/log\" || stop" ;;
  13) swap '{ [ ! -e "$OUT" ] && [ ! -L "$OUT" ]; } || stop' ': || stop' ;;
  14) swap 'l1s_notarized "$IN" "$TEAM" || stop' ': || stop' ;;
  15) swap 'xcrun stapler staple "$APP" > "$W/log" 2>&1 || stop' ': || stop'; swap 'xcrun stapler validate "$IN" > "$W/log" 2>&1 || stop' ': || stop' ;;
  16) swap 'bash "$HERE/check-identifiers.sh" --dir "$W/app" --binaries > "$W/log" 2>&1 || stop' ': || stop' ;;
  17) swap 'for my $v (@v) {' 'for my $v (()) {' ;;
  18) swap '" = "$KEYS" ] || stop' '" != "x" ] || stop' ;;
  19) swap 'spctl -a -t open --context context:primary-signature -vv "$IMG" > "$W/log" 2>&1 || stop' ': || stop' ;;
  20) swap '[ "$(l1s_version "$IN")" = "$VER"$'"'\\t'"'"$C" ] || stop' ': || stop' ;;
  21) swap 'DMG=14unch3r-probe.dmg' 'DMG=14unch3r.dmg' ;;
  22) swap "grep -q '^Timestamp=' \"\$W/log\" || stop" ': || stop' ;;
  23) swap '2> "$W/log" || stop "notarytool could not sign in' '2> "$W/log" || : "notarytool could not sign in' ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
bash -n "$S" || { echo "REFUSED: the mutant does not parse"; exit 2; }
g() { HOME="$T/home" git -C "$R" -c user.name=t -c user.email=t@example.invalid "$@"; }
printf '%s\n' '# Changelog' '' '## Unreleased' '' '## v0.5.0 (2026-12-20)' '' 'Words.' > "$R/CHANGELOG.md"
HOME="$T/home" git init -q --bare "$T/origin.git"
g init -q -b main; g remote add origin "$T/origin.git"; g add -A; g commit -qm one
sed -i '' "s/^L1S_TEAM=.*/L1S_TEAM=\"$TEAM\"/" "$R/common/signed-app.sh"; g commit -qam 'the team'
C="$(g rev-parse HEAD)"; g tag -a v0.5.0 -m v0.5.0; g push -q origin main v0.5.0
WS="$(env HOME="$T/home" bash "$HERE/paths.sh" | sed -n 's/^CS2_WORK=//p')"
case "$WS" in "$T/home/"*) mkdir -p "$WS" ;; *) echo "REFUSED: paths.sh gave no workspace under the scratch home"; exit 2 ;; esac

i=0
fresh() { i=$((i + 1)); ST="$T/st$i"; mkdir "$ST"; : > "$CALLS"; }   # an empty record for each run
run() {   # [VAR=value ...] -- [arguments]: sets rc; the output in $T/out
  local e=(); while [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  fresh
  env HOME="$T/home" TMPDIR="$T/tmp" PATH="$T/bin:$PATH" L1_SIGN_IDENTITY="$HASH" L1_NOTARY_PROFILE="$PROFILE" ${e[@]+"${e[@]}"} bash "$S" "$@" > "$T/out" 2>&1
  rc=$?; cat "$T/out" >> "$T/all"
}
said() { grep -c -- "$1" "$T/out"; }
calls() { grep -c -- "$1" "$CALLS"; }
left() { ls -A "$T/tmp" | wc -l | tr -d ' '; }
held() { mount | grep -c "$T"; }
gone() { [ -e "$WS/signed/$1" ] && echo there || echo none; }
attach() { mkdir -p "$T/mnt"; hdiutil attach -nobrowse -readonly -noautoopen -mountpoint "$T/mnt" "$1" > /dev/null 2>&1; }
A="$T/mnt/14unch3r.app"
px() { plutil -extract "$1" raw "$A/Contents/Info.plist" 2> /dev/null; }

# --- a release
D="$WS/signed/v0.5.0/14unch3r.dmg"
run -- v0.5.0
[ "$rc" = 0 ] || sed 's/^/        /' "$T/out"
check "a release: exit 0, the image in its place, its size and sha256 said, no word of a trial" \
  "$rc:$([ -f "$D" ] && echo there):$(said "^$(stat -f %z "$D" 2>/dev/null) bytes, sha256 $(shasum -a 256 < "$D" 2>/dev/null | cut -d' ' -f1)\$"):$(said 'never to be uploaded')" "0:there:1:0"
check "...the order: the app to Apple, its ticket, the image to Apple, its ticket" "$(grep -E '^(SUBMIT|STAPLE)' "$CALLS" | tr '\n' ' ')" \
  "SUBMIT app.zip STAPLE 14unch3r.app SUBMIT 14unch3r.dmg STAPLE 14unch3r.dmg "
check "...macOS is asked about both, and syspolicy_check about the app" "$(calls '^SPCTL exec'):$(calls '^SPCTL open'):$(calls '^SYSPOLICY distribution')" "1:1:1"
check "...nothing is left in the temporary folder, and nothing attached" "$(left):$(held)" "0:0"
attach "$D"
check "...the image holds the app, with its ticket, and the link" "$(ls "$T/mnt" | tr '\n' ' '):$(readlink "$T/mnt/Applications"):$([ -f "$A/Contents/CodeResources" ] && echo ticket)" "14unch3r.app Applications :/Applications:ticket"
check "...the app carries the version, the commit, the team's two requirements, and a runtime signature that holds strictly" \
  "$(px CFBundleShortVersionString):$(px L1Commit):$(px L1Requirement | grep -c "\"$TEAM\" and notarized\$"):$(px L1ImageRequirement | grep -c "dmg\" .*\"$TEAM\"\$"):$(/usr/bin/codesign -dv "$A" 2>&1 | grep -c 'flags=.*runtime'):$(/usr/bin/codesign --verify --strict "$A" 2>&1)" \
  "0.5.0:$C:1:1:1:"
hdiutil detach "$T/mnt" -quiet
check "...the image is signed with its own identifier" "$(/usr/bin/codesign -dv "$D" 2>&1 | grep -c '^Identifier=local.1launcher.window.dmg$')" 1
was="$(shasum < "$D")"; run -- v0.5.0
check "the same version again: refused, and the image stays" "$rc:$(said 'is there already: a version is signed once'):$(shasum < "$D")" "1:1:$was"
mv "$WS/signed" "$T/signed-one"

# --- what stops it before anything is signed
no() {   # <name> <words> [VAR=value ...] -- <arguments>
  local w="$1" t="$2"; shift 2; run "$@"
  check "$w" "$rc:$(said "$t"):$(calls '^SIGN'):$(calls '^SUBMIT'):$(left)" "1:1:0:0:0"
}
g tag -a v0.6.0 -m v0.6.0
no "a tag that origin does not have" 'origin has no tag v0.6.0' -- v0.6.0
echo x > "$R/x"; g add x; g commit -qm two; g tag -f v0.5.0 > /dev/null 2>&1
no "a tag that names another commit here than on origin" 'names one commit here and another on origin' -- v0.5.0
g tag -d v0.5.0 > /dev/null; g fetch -q origin refs/tags/v0.5.0:refs/tags/v0.5.0
sed -i '' 's/v0\.5\.0/v0.7.0/' "$R/CHANGELOG.md"; g commit -qam three; g tag -a v0.7.0 -m v0.7.0; g push -q origin v0.7.0
no "a commit that is not on origin/main" 'is not on origin/main' -- v0.7.0
g push -q origin main; g tag -a v0.8.0 -m v0.8.0; g push -q origin v0.8.0
no "a tag that is not the changelog's heading" 'CHANGELOG.md at v0.8.0 is not v0.8.0' -- v0.8.0
sed -i '' 's/v0\.7\.0/v0.9.0/' "$R/CHANGELOG.md"; sed -i '' 's/^L1S_TEAM=.*/L1S_TEAM="ABCDE12345"/' "$R/common/signed-app.sh"
g commit -qam four; g tag -a v0.9.0 -m v0.9.0; g push -q origin main v0.9.0
no "a team in signed-app.sh that is not the certificate's" "does not match the certificate's" -- v0.9.0
no "another kind of certificate" 'not a Developer ID Application certificate' L1_SIGN_IDENTITY="$HASH2" -- --probe "$C" v0.0.3
no "a hash the keychain does not have" 'no valid identity' L1_SIGN_IDENTITY=0000000000000000000000000000000000000000 -- --probe "$C" v0.0.3
no "no hash" 'must be the certificate' L1_SIGN_IDENTITY= -- --probe "$C" v0.0.3
no "no profile" 'L1_NOTARY_PROFILE is not set' L1_NOTARY_PROFILE= -- --probe "$C" v0.0.3
no "a profile the keychain does not give" 'while the screen is locked' STUB_NO_PROFILE=1 -- --probe "$C" v0.0.3
no "a requirement meant for tests in the environment" 'are for tests alone' L1_TEST_REQUIREMENT=x -- --probe "$C" v0.0.3
no "...the image's too" 'are for tests alone' L1_TEST_IMAGE_REQUIREMENT=x -- --probe "$C" v0.0.3
for v in v0.5.1 v0.1.0 v0.0.0 v0.0 0.0.3 v0.0.3x v1.0.3; do no "--probe $v: refused" 'STOPPED' -- --probe "$C" "$v"; done
no "a trial's version without --probe" 'use --probe' -- v0.0.3
no "a commit that is none" 'is not a commit here' -- --probe nosuch v0.0.3
for a in "" release "--probe v0.0.3" "v0.5.0 now"; do run -- $a; check "called with '$a': the usage, exit 2" "$rc:$(said '^usage:')" "2:1"; done

# --- a trial, with an edit in the tree that nobody committed
echo '# an edit nobody committed' >> "$R/common/updates.sh"
run -- --probe "$C" v0.0.3; D="$WS/signed/v0.0.3/14unch3r-probe.dmg"
check "a trial: exit 0, its own image's name, and that it is never to be uploaded" "$rc:$(ls "$WS/signed/v0.0.3"):$(said '^This is a trial. It is never to be uploaded.$')" "0:14unch3r-probe.dmg:1"
attach "$WS/signed/v0.0.3/$(ls "$WS/signed/v0.0.3" | head -1)"
check "...the edit is not in it" "$([ -f "$A/Contents/Resources/updates.sh" ] && echo tool):$(grep -c 'nobody committed' "$A/Contents/Resources/updates.sh")" "tool:0"
hdiutil detach "$T/mnt" -quiet 2> /dev/null
printf 'a\t%s\n' "made by $NAME" >> "$R/common/games.tsv"; g commit -qam five
no "a commit whose files name the organisation" 'names this Mac or its user' -- --probe HEAD v0.0.4

# --- what stops it later: nothing is kept, and nothing is left
bad() {   # <name> <words> <submissions> [VAR=value ...]
  local w="$1" t="$2" s="$3"; shift 3; run "$@" -- --probe "$C" v0.0.5
  check "$w" "$rc:$(said "$t"):$(calls '^SUBMIT'):$(gone v0.0.5):$(left):$(held)" "1:1:$s:none:0:0"
  [ "$(gone v0.0.5)" = none ] || mv "$WS/signed/v0.0.5" "$T/wrong$i"
}
bad "a signing that fails" 'the app was not signed' 0 STUB_SIGN_FAILS=1
check "...what codesign printed is shown, with everything that names anyone taken out" "$(said '<organisation> (<team>) <identity> <profile> ~/x: errSecInternal')" 1
bad "a signature without the hardened runtime" 'lacks the hardened runtime' 0 STUB_NO_RUNTIME=1
bad "a signature without a timestamp" 'no secure timestamp' 0 STUB_NO_TS=1
bad "no answer from Apple" 'took no submission of the app' 1 STUB_NO_ANSWER=1
bad "notarytool exits 0 and says Invalid, about the app" 'did not accept the app: Invalid' 1 STUB_INVALID=1
bad "...and about the image" 'did not accept the image: Invalid' 2 STUB_INVALID=2
bad "accepted, with an issue in the log" 'log about the app is not clean: 1' 1 STUB_ISSUE=1
check "...which is shown" "$(said 'a warning of Apple')" 1
bad "the finished app fails the test with notarization" "does not pass the project's test with notarization" 2 STUB_NOT_NOTARIZED=1
bad "macOS would not open the app" 'would not open the app' 2 STUB_SPCTL=exec
bad "macOS would not open the image" 'would not open the image' 2 STUB_SPCTL=open
bad "syspolicy_check finds a fault" 'found a fault' 2 STUB_SYSPOLICY=1

# the finished app looked at again: a builder that writes other things than it was asked for
change() {   # <sed for the builder, committed on a side branch>: sets B to its commit; the tool stays as it was
  cp "$S" "$T/tool"; g checkout -q -f -B side "$C"; sed -i '' "$1" "$R/common/make-launcher-app.sh"; g commit -qam side
  B="$(g rev-parse HEAD)"; g checkout -q -f main; cp "$T/tool" "$S"
}
change 's/^  set_key CFBundleShortVersionString .*/  set_key CFBundleShortVersionString 0.0.9/'; run -- --probe "$B" v0.0.6
check "an app of another version in the image" "$rc:$(said 'another version or commit'):$(gone v0.0.6)" "1:1:none"
change 's/set_key L1ImageRequirement "\$KEY_IMAGE"/set_key L1ImageRequirement "$KEY_APP"/'; run -- --probe "$B" v0.0.8
check "an app with other requirements in the image" "$rc:$(said 'other requirements'):$(gone v0.0.8)" "1:1:none"

# --- stopped by a signal: while Apple is asked, and while the image is attached
halt() {   # <where it hangs> <signal>: sets rc; the tool runs in a group of its own, as in a terminal
  fresh
  rc="$(env HOME="$T/home" TMPDIR="$T/tmp" PATH="$T/bin:$PATH" L1_SIGN_IDENTITY="$HASH" L1_NOTARY_PROFILE="$PROFILE" STUB_HANG="$1" \
    python3 -I - "$S" "$C" "$2" "$ST/hanging" "$T/out" << 'PY'
import os, signal, subprocess, sys, time
tool, commit, sig, flag, out = sys.argv[1:6]
p = subprocess.Popen(["bash", tool, "--probe", commit, "v0.0.7"], stdout=open(out, "w"), stderr=subprocess.STDOUT, start_new_session=True,
                     preexec_fn=lambda: signal.signal(signal.SIGINT, signal.SIG_DFL))
for _ in range(600):
    if os.path.exists(flag) or p.poll() is not None: break
    time.sleep(0.1)
time.sleep(0.3)
os.killpg(p.pid, getattr(signal, sig)); print(p.wait())
PY
)"
}
for w in submit mounted; do
  for s in SIGINT:130 SIGTERM:143; do
    halt $w ${s%:*}
    check "${s%:*} while it is at '$w': exit ${s#*:}, nothing left, nothing attached, no image" "$rc:$([ -e "$ST/hanging" ] && echo reached):$(left):$(held):$(gone v0.0.7)" "${s#*:}:reached:0:0:none"
  done
done
mount | sed -n "s|.* on \($T[^ ]*\) .*|\1|p" | while IFS= read -r m; do hdiutil detach "$m" -force -quiet; done   # a mutant's

check "no output of any run holds the name, the team, the hash, the profile or the home folder" \
  "$(grep -c -i -e "$NAME" -e 'Quillfeather' -e "$TEAM" -e "$HASH" -e "$PROFILE" -e "$T/home" "$T/all")" 0
check "the tool never calls gh" "$(grep -cE '^[^#]*(^|[ (;|&])gh ' "$S")" 0
echo "$fails failure(s)"
[ "$fails" = 0 ]
