#!/bin/bash
# test-launcher-replace.sh: a signed 14unch3r that updates itself (docs/plans/signed-app.md, 3.5; ST17 and ST18).
# What it offers and in which words, and the replacement: the download, the image, the copy, the checks, the exchange.
# And the question about an older copy built on this Mac (3.6; ST19): which copy counts, the one button that moves
# it, the no kept for the version, and the order of the yes, with a folder of the test's in place of the Trash.
#
#   bash common/test-launcher-replace.sh     exit 0 = every case passed; exit 2 = not a pass (swiftc is missing, or a
#                                            mutant did not apply)
#
# The program is compiled here as a probe build, put in bundles signed ad hoc (no certificate), and installed in the
# Applications folder of a scratch home. Its disk images are made here and served by a python server on 127.0.0.1
# that answers with a redirect first, as GitHub does. No window opens, no other host is reached, nothing goes to the
# Trash. The probe build finds 127.0.0.1 by itself; what else is changed in the source before the compile: where curl
# and hdiutil are (a stub that records the call, then runs the real one unless a case says otherwise); the patience of
# 120 seconds; the temporary folder, so that what is left in it can be looked at (macOS takes no notice of TMPDIR
# there); and two answers no test can make true otherwise (the app is another account's; the check at the final path
# fails, and the exchange back with it). A gate below holds the two programs' real paths and the patience.
#
#   MUTANT=1 ...   curl without -L: no redirect is followed; must exit 1
#   MUTANT=2 ...   no time limit for hdiutil; must exit 1
#   MUTANT=3 ...   the macOS a copy needs not looked at; must exit 1
#   MUTANT=4 ...   the answer's code not read; must exit 1
#   MUTANT=5 ...   the image's signature not checked before it is attached; must exit 1
#   MUTANT=6 ...   the copy's requirement compared as text, not evaluated; must exit 1
#   MUTANT=7 ...   an older version taken; must exit 1
#   MUTANT=8 ...   the exchange back dropped; must exit 1
#   MUTANT=9 ...   the detach dropped; must exit 1
#   MUTANT=10 ...  a version that is not the one offered taken; must exit 1
#   MUTANT=11 ...  a link taken for the app; must exit 1
#   MUTANT=12 ...  the hidden folder left behind; must exit 1
#   MUTANT=13 ...  the lock not let go; must exit 1
#   MUTANT=14 ...  the lock's refusal not heeded; must exit 1
#   MUTANT=15 ...  stopping does not end a child; must exit 1
#   MUTANT=16 ...  a failure not remembered (ST17); must exit 1
#   MUTANT=17 ...  the update of 14unch3r alone opens Terminal; must exit 1
#   MUTANT=18 ...  the app's owner not looked at; must exit 1
#   MUTANT=19 ...  whether its folder can be written to not looked at; must exit 1
#   MUTANT=20 ...  the games offered before 14unch3r; must exit 1
#   MUTANT=21 ...  the menu item answers for the games alone; must exit 1
#   MUTANT=22 ...  the foot line for the games alone; must exit 1
#   MUTANT=23 ...  the download's size not limited; must exit 1
#   MUTANT=24 ...  a plain open of the new copy, which only brings the old one forward; must exit 1
#   MUTANT=25 ...  quitting does not stop an update that runs; must exit 1
#   MUTANT=26 ...  a folder an earlier update left behind not removed; must exit 1
#   MUTANT=27 ...  the window does not remember a failure; must exit 1
#   MUTANT=28 ...  the commit of the copy not looked at; must exit 1
#   MUTANT=29 ...  the old copy deleted when it cannot be put back; must exit 1
#   MUTANT=30 ...  the version fetched not the one the sheet spoke of; must exit 1
#   MUTANT=31 ...  a copy that was refused recommended for dragging in by hand; must exit 1
#   MUTANT=32 ...  the games offered while the copy's own standing is not known; must exit 1
#   MUTANT=33 ...  Escape moves the older copy; must exit 1
#   MUTANT=34 ...  the no not stored; must exit 1
#   MUTANT=35 ...  the alias judged by its name; must exit 1
#   MUTANT=36 ...  the alias read after the move; must exit 1
#   MUTANT=37 ...  the older copy not looked at again at the yes; must exit 1
#   MUTANT=38 ...  the requirement not evaluated: a second signed copy taken for an older one; must exit 1
#   MUTANT=39 ...  SharedSupport not looked at; must exit 1
#   MUTANT=40 ...  a failed move goes on to the alias; must exit 1
#   MUTANT=41 ...  the Desktop looked at before the yes; must exit 1
#   MUTANT=42 ...  a Desktop that cannot be read is not said; must exit 1
#   MUTANT=43 ...  a Desktop that is not there is taken for one that cannot be read; must exit 1
#   MUTANT=44 ...  another folder than the Desktop listed; must exit 1
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/launcher-window.swift"
xcrun -f swiftc > /dev/null 2>&1 || { echo "REFUSED: swiftc is missing (install the Xcode Command Line Tools); nothing was tested"; exit 2; }
T="$(mktemp -d /tmp/launcher-replace-test.XXXX)"; T="$(cd "$T" && pwd -P)"
SERVER=""
cleanup() {
  local m
  [ -n "$SERVER" ] && { kill "$SERVER"; wait "$SERVER"; } 2> /dev/null
  mount | sed -n 's/^.* on \(.*\) (.*$/\1/p' | grep "^$T/" | while IFS= read -r m; do /usr/bin/hdiutil detach "$m" -force -quiet; done
  rm -rf "${T:?}"
}
trap cleanup EXIT
mkdir -p "$T/bin" "$T/ctl" "$T/tmp" "$T/img"
cp "$SRC" "$T/w.swift"; WS="$T/w.swift"
mutated() { echo "REFUSED: mutant did not apply"; exit 2; }
sub() {   # <fixed text> <new text>: in the one source line that holds the text
  [ "$(grep -cF -- "$1" "$WS")" = 1 ] || { echo "not on one line: $1"; mutated; }
  OLD="$1" NEW="$2" python3 -I -c 'import os,sys; p=sys.argv[1]; s=open(p).read(); open(p,"w").write(s.replace(os.environ["OLD"], os.environ["NEW"], 1))' "$WS"
}
case "${MUTANT:-0}" in
  0) ;;
  1) sub '"--tlsv1.2", "-sSL",' '"--tlsv1.2", "-sS",' ;;
  2) sub '"-plist", image], limit: Fetch.patience)' '"-plist", image], limit: 86_400)' ;;
  3) sub 'patchVersion: n.count > 2 ? n[2] : 0)) else { return "macos" }' 'patchVersion: n.count > 2 ? n[2] : 0)) || true else { return "macos" }' ;;
  4) sub 'guard answer == "200" else {' 'guard answer == "200" || answer == "404" else {' ;;
  5) sub 'guard fresh(image, satisfies: wantImage) else' 'guard fresh(image, satisfies: wantImage) || true else' ;;
  6) sub 'guard fresh(app, satisfies: requirement) else { return "signature" }' 'guard ownPlist(app).flatMap({ text($0["L1Requirement"]) }) == requirement else { return "signature" }'
     sub 'guard fresh(installed, satisfies: requirement) else {' 'guard ownPlist(installed) != nil else {' ;;
  7) sub 'parts(String(own.version.dropFirst())).lexicographicallyPrecedes(parts(v)) else' 'true else' ;;
  8) sub 'let back = renamex_np(copy, installed, UInt32(RENAME_SWAP)) == 0' 'let back = true || renamex_np("", "", 0) == 0' ;;
  9) sub 'for m in (try? fm.contentsOfDirectory(atPath: mounts)) ?? [] {' 'for m in [String]() {' ;;
  10) sub 'if let o = offer, o != "v" + v { return "offer" }' '' ;;
  11) sub 'guard isRealFolder(new) else { return .refused(Look.replaceNoApp) }' 'guard fm.fileExists(atPath: new) else { return .refused(Look.replaceNoApp) }' ;;
  12) python3 -I - "$WS" <<'PY' || mutated
import sys
p = sys.argv[1]; s = open(p).read(); a = "defer { if !keep { try? fm.removeItem(atPath: hidden) } }"
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, "defer { if !keep, hidden.isEmpty { try? fm.removeItem(atPath: hidden) } }"))
PY
      ;;
  13) sub 'defer { _ = askUpdate(tool, ["--signed-unlock", me], limit: 5) }' '' ;;
  14) sub 'guard said == "locked" else {' 'guard said == "locked" || !said.isEmpty else {' ;;
  15) sub '&& Date() < deadline && !(stop?() ?? false) {' '&& Date() < deadline {' ;;
  16) sub 'let can = past == nil && canReplace()   // as showUpdate has it' 'let can = canReplace()' ;;
  17) sub 'case (.own, .alertSecondButtonReturn): return "replace"' 'case (.own, .alertSecondButtonReturn): return "open"' ;;
  18) sub 'guard lstat(own.app, &st) == 0, st.st_uid == getuid() else { return false }' 'guard lstat(own.app, &st) == 0 else { return false }' ;;
  19) sub 'return access((own.app as NSString).deletingLastPathComponent, W_OK) == 0' 'return true' ;;
  20) sub 'guard s?.mine?.word == "behind" else { return ready ? .games : .none }' 'guard s?.mine?.word == "behind", !ready else { return ready ? .games : .none }' ;;
  21) sub 'if let m = s.mine {   // a signed copy: itself first' 'if let m = s.mine, false {   // a signed copy: itself first' ;;
  22) sub 'if let m = s?.mine, m.word == "behind" { return Look.foot(m.offered) }' '' ;;
  23) sub '"--max-filesize", String(Fetch.most), ' ''
      sub 'st.st_size > 0, st.st_size <= off_t(Fetch.most) else' 'st.st_size > 0 else' ;;
  24) sub 'let why = start(app, new: true)' 'let why = start(app, new: false)' ;;
  25) python3 -I - "$WS" <<'PY' || mutated
import sys
p = sys.argv[1]; s = open(p).read(); a = "guard let work = replacement else { return .terminateNow }\n        work.stop()\n"
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, "guard replacement != nil else { return .terminateNow }\n"))
PY
      ;;
  26) sub 'where left.hasPrefix(hiddenPrefix) { try? fm.removeItem(atPath: beside + "/" + left) }' 'where left.hasPrefix(hiddenPrefix) { _ = left }' ;;
  27) sub '        past = p' '        _ = p' ;;
  28) sub 'guard let commit = text(d["L1Commit"]), commit.utf8.count == 40,' 'guard let commit = Optional(String(repeating: "0", count: 40)),' ;;
  29) sub 'keep = renamex_np(copy, aside, UInt32(RENAME_EXCL)) != 0' 'keep = false; _ = aside' ;;
  30) sub 'let mine = held?.mine   // what the sheet speaks of' 'let mine: OwnState? = nil   // what the sheet speaks of' ;;
  31) sub '(past?.drag ?? true ? ' '(true ? ' ;;
  32) sub 'flatMap(ownState) else { return (nil, nil) }' 'flatMap(ownState) else { return (state, nil) }' ;;
  33) sub 'button == .alertSecondButtonReturn ? "move" : "keep"' 'button != .alertThirdButtonReturn ? "move" : "keep"' ;;
  34) sub 'UserDefaults.standard.set(own.version, forKey: "keptOldCopy")' '_ = own.version' ;;
  35) sub 'let ours = aliasState(old, alias) == "have"' 'let ours = FileManager.default.fileExists(atPath: alias)' ;;
  36) python3 -I - "$WS" <<'PY' || mutated
import sys
p = sys.argv[1]; s = open(p).read(); a = '    let ours = aliasState(old, alias) == "have"\n    let unseen = !ours && desktopUnseen(home)\n    if let why = trash(old) { return .failed(why) }\n'
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, '    if let why = trash(old) { return .failed(why) }\n    let ours = aliasState(old, alias) == "have"\n    let unseen = !ours && desktopUnseen(home)\n'))
PY
      ;;
  37) sub 'guard oldCopy(home: home, own: own, requirement: requirement) == old else { return .gone }' '' ;;
  38) sub 'return fresh(path, satisfies: requirement) ? nil : path' 'return path' ;;
  39) sub 'lstat(path + "/Contents/SharedSupport", &st) != 0 else { return nil }' 'true else { return nil }' ;;
  40) sub 'if let why = trash(old) { return .failed(why) }' '_ = trash(old)' ;;
  41) sub 'guard !home.isEmpty else { return nil }' 'guard !home.isEmpty, aliasState(home, home + "/Desktop/14unch3r") != "x" else { return nil }' ;;
  42) sub 'guard ours else { return unseen ? .unseen : .moved }' 'guard ours else { return .moved }' ;;
  43) sub 'guard lstat(home + "/Desktop", &st) == 0 else { return false }' 'guard lstat(home + "/Desktop", &st) == 0 else { return true }' ;;
  44) sub 'let unseen = !ours && desktopUnseen(home)' 'let unseen = !ours && desktopUnseen(home + "/x")' ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
fails=0
check() { if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi; }
TAB="$(printf '\t')"
check "the two programs and the patience are what the source says" \
  "$(grep -c 'static let curl = "/usr/bin/curl", hdiutil = "/usr/bin/hdiutil"' "$WS"):$(grep -c 'static let patience = 120.0' "$WS")" "1:1"

# the source as compiled: see the head. The line of the owner is left alone when a mutant took it away.
cp "$WS" "$T/d.swift"
python3 -I - "$T/d.swift" "$T" <<'PY' || { echo "REFUSED: the source has moved from under this suite"; exit 2; }
import sys
p, t = sys.argv[1:]; s = open(p).read()
for a, b, must in (
    ('curl = "/usr/bin/curl", hdiutil = "/usr/bin/hdiutil"', f'curl = "{t}/bin/curl", hdiutil = "{t}/bin/hdiutil"', True),
    ('(NSTemporaryDirectory() as NSString)', f'("{t}/tmp" as NSString)', True),
    ('static let patience = 120.0', 'static let patience = 15.0', True),
    ('st.st_uid == getuid() else', f'st.st_uid == getuid(), !fm.fileExists(atPath: "{t}/ctl/other-owner") else', False),
    ('satisfies: requirement) else {\n        let back', f'satisfies: requirement), !fm.fileExists(atPath: "{t}/ctl/final-fails") else {{\n        let back', False),
    ('let back = renamex_np(', f'let back = !fm.fileExists(atPath: "{t}/ctl/back-fails") && renamex_np(', False)):
    if s.count(a) != 1:
        if must: sys.exit(1)
        continue
    s = s.replace(a, b)
open(p, "w").write(s)
PY
P="$T/launcher-window"
if ! xcrun swiftc -D L1_PROBE -o "$P" "$T/d.swift" > "$T/swiftc.out" 2>&1; then
  [ "${MUTANT:-0}" = 0 ] || { echo "REFUSED: mutant ${MUTANT} does not compile"; sed 's/^/    /' "$T/swiftc.out"; exit 2; }
  echo "FAIL  the window does not compile:"; sed 's/^/    /' "$T/swiftc.out"; exit 1
fi
LOG="$T/ran.log"; : > "$LOG"
for x in curl hdiutil; do
  cat > "$T/bin/$x" <<STUB
#!/bin/bash
printf '$x %s\\n' "\$*" >> "$LOG"
[ -e "$T/ctl/hang" ] && [ "\$1" = attach ] && exec /bin/sleep 45
exec /usr/bin/$x "\$@"
STUB
  chmod 755 "$T/bin/$x"
done

# --- the server: /14unch3r.dmg is a redirect to /x/14unch3r.dmg, which is the file ctl/serve names
cat > "$T/server.py" <<'PY'
import http.server, os, sys, time
t = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        mode = open(t + "/ctl/mode").read().strip()
        if self.path == "/14unch3r.dmg":
            self.send_response(302); self.send_header("Location", "/x/14unch3r.dmg"); self.send_header("Content-Length", "0"); self.end_headers(); return
        if mode == "404":
            body = open(open(t + "/ctl/serve").read().strip(), "rb").read()
            self.send_response(404); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body); return
        size = 60 << 20 if mode == "huge" else 0
        body = b"" if size else open(open(t + "/ctl/serve").read().strip(), "rb").read()
        self.send_response(200)
        if not size: self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            if size:
                for _ in range(60): self.wfile.write(bytes(1 << 20))
            elif mode == "cut": self.wfile.write(body[:len(body) // 2])
            elif mode == "slow":
                for i in range(0, 60): self.wfile.write(body[i * 64:i * 64 + 64]); self.wfile.flush(); time.sleep(0.5)
            else: self.wfile.write(body)
        except OSError: pass
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
with open(t + "/port.new", "w") as f: f.write(str(s.server_address[1]))
os.rename(t + "/port.new", t + "/port")
s.serve_forever()
PY
echo ok > "$T/ctl/mode"
python3 -I "$T/server.py" "$T" & SERVER=$!
for _ in $(seq 1 50); do [ -f "$T/port" ] && break; sleep 0.1; done
[ -f "$T/port" ] || { echo "REFUSED: the local server did not start"; exit 2; }
PORT="$(cat "$T/port")"

# --- bundles and images
HEX40=0123456789abcdef0123456789abcdef01234567
RA='identifier "local.1launcher.window"'; RI='identifier "local.1launcher.image"'
bundle() {   # <app> <version> [<tool>] [KEY=value ...]: that app, signed ad hoc; SIGN_AS another identifier, an empty value leaves the key out
  local app="$1" v="$2" tool="${3:-$HERE/updates.sh}" id=local.1launcher.window x key val pl; shift 2; [ $# -gt 0 ] && shift
  rm -rf "${app:?}"; mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"; pl="$app/Contents/Info.plist"
  cp "$P" "$app/Contents/MacOS/launcher-window"; cp "$tool" "$app/Contents/Resources/updates.sh"
  printf '949230\tcities-skylines-2\tCities: Skylines II\thttps://github.com/macgameport/1launcher\n' > "$app/Contents/Resources/games.tsv"
  plutil -create xml1 "$pl"
  for x in CFBundleIdentifier=local.1launcher.window CFBundleExecutable=launcher-window CFBundlePackageType=APPL "CFBundleShortVersionString=$v" \
           "L1Commit=$HEX40" LSMinimumSystemVersion=14.0 "L1Requirement=$RA" "L1ImageRequirement=$RI" "L1ProbePort=$PORT" "$@"; do
    key="${x%%=*}"; val="${x#*=}"
    if [ "$key" = SIGN_AS ]; then id="$val"
    elif [ -z "$val" ]; then plutil -remove "$key" "$pl" > /dev/null
    else plutil -replace "$key" -string "$val" "$pl"; fi
  done
  codesign --force -s - -i "$id" -r="designated => $RA" "$app" 2> /dev/null || { echo "REFUSED: codesign could not sign a bundle ad hoc"; exit 2; }
}
image() {    # <name> [<identifier>]: an image of the folder src/<name>, signed ad hoc
  hdiutil create -quiet -fs HFS+ -format UDZO -volname 14unch3r -srcfolder "$T/src/$1" "$T/img/$1.dmg" || { echo "REFUSED: no disk image could be made"; exit 2; }
  xattr -c "$T/img/$1.dmg"
  codesign --force -s - -i "${2:-local.1launcher.image}" "$T/img/$1.dmg" 2> /dev/null || { echo "REFUSED: codesign could not sign an image ad hoc"; exit 2; }
}
cand() { local name="$1" v="$2"; shift 2; bundle "$T/src/$name/14unch3r.app" "$v" "$HERE/updates.sh" "$@"; image "$name"; }
cand new 0.5.1; cand older 0.4.9; cand other 0.5.2; cand macos 0.5.1 LSMinimumSystemVersion=99.0; cand commit 0.5.1 L1Commit=main
cand forged 0.5.1 SIGN_AS=local.another
cp -R "$T/src/new" "$T/src/badimage"; image badimage local.another
mkdir -p "$T/src/noapp"; echo hello > "$T/src/noapp/readme"; image noapp
mkdir -p "$T/src/linkapp"; cp -R "$T/src/new/14unch3r.app" "$T/src/linkapp/.real.app"; ln -s .real.app "$T/src/linkapp/14unch3r.app"; image linkapp

H="$T/home"; A="$H/Applications/14unch3r.app"; REC="$H/Library/Application Support/1launcher/_update"
mkdir -p "$H/Applications"
seal() { (cd "$1" && find . -exec stat -f '%N %Sp' {} + | LC_ALL=C sort; cd "$1" && find . -type f -exec shasum {} + | LC_ALL=C sort) | shasum | cut -c1-12; codesign --verify --strict "$1" 2> /dev/null && echo strict; }
w() { env HOME="$HM" "$AP/Contents/MacOS/launcher-window" "$@" 2>&1; }
at() { HM="$1"; AP="$1/Applications/14unch3r.app"; REC="$1/Library/Application Support/1launcher/_update"; }
at "$H"
fresh() { bundle "$AP" 0.5.0; w --own-ready > /dev/null; rm -f "$T"/ctl/*; echo ok > "$T/ctl/mode"; echo "$T/img/${1:-new}.dmg" > "$T/ctl/serve"; : > "$LOG"; WAS="$(seal "$AP")"; }
left() {   # what is left behind, by name; nothing when all is clean
  [ "$(ls -A "$HM/Applications" | tr '\n' ' ')" = "14unch3r.app " ] || printf 'hidden '
  { [ -e "$REC/updating" ] || [ -L "$REC/updating" ]; } && printf 'lock '
  { mount; /usr/bin/hdiutil info; } | grep -qF "$T/tmp/" && printf 'mounted '
  [ -z "$(ls -A "$T/tmp")" ] || printf 'folder '
  return 0
}
state() { if [ "$(seal "$AP")" = "$WAS" ]; then printf 'the same'; elif [ "$(seal "$AP")" = "$(seal "$T/src/new/14unch3r.app")" ]; then printf 'the new one'; else printf 'neither'; fi; }
up() { w --probe-update "$@"; }
GONE="https://github.com/macgameport/1launcher/releases/tag/v0.5.1"

# --- ST18: the replacement
fresh; mkdir "$H/Applications/.14unch3r-update.LEFT"
check "ST18 a redirect is followed, the new copy is in place whole, and nothing is left: no hidden folder (an older one's neither), no lock, no mount" "$(up v0.5.1)|$(state)|$(left)" "done|the new one|"
check "ST18 ...by curl with the options of the plan, over http to this Mac alone, and an image attached where only the account can look" \
  "$(grep -c "^curl -q --proto =http --tlsv1.2 -sSL --max-redirs 5 --connect-timeout 10 --max-time 600 --max-filesize 52428800 -o $T/tmp/.*/14unch3r.dmg -w %{http_code} http://127.0.0.1:$PORT/14unch3r.dmg\$" "$LOG"):$(grep -c "^hdiutil attach -nobrowse -readonly -noautoopen -mountrandom $T/tmp/.*/mnt -plist " "$LOG"):$(grep -c '^hdiutil detach' "$LOG")" "1:1:1"
check "ST18 ...and the new one says its own version" "$(w --own | cut -f3)" v0.5.1
check "ST18 a release asks GitHub over https, at the version's own address" \
  "$(grep -c '"https://github.com/macgameport/1launcher/releases/download/\\(version)/14unch3r.dmg", "=https")' "$WS")" 1

bad() {   # <what> <image> <offer> <sentence> [<seconds>]: the update fails, with that sentence, and all is as it was
  fresh "$2"; [ -n "${CTL:-}" ] && touch "$T/ctl/$CTL"; [ -n "${MODE:-}" ] && echo "$MODE" > "$T/ctl/mode"
  check "ST18 $1" "$(up "$3" ${5:-})|$(state)|$(left)" "$4|the same|"
}
NODL="failure${TAB}The download from GitHub did not work. Check the network, and that the disk has room."
SIGN="refused${TAB}What was downloaded is not signed as this copy is, so it was not used. The release page is $GONE"
fresh; bundle "$AP" 0.5.0 "$HERE/updates.sh" L1ProbePort=1; WAS="$(seal "$AP")"
check "ST18 no network" "$(up v0.5.1)|$(state)|$(left)" "$NODL|the same|"
MODE=404 bad "a page that is not there, though it holds the image" new v0.5.1 "refused${TAB}GitHub has no 14unch3r.dmg for v0.5.1 yet. Open 14unch3r again later to try once more."
MODE=cut bad "an image cut off" new v0.5.1 "$NODL"
MODE=huge bad "a download of more than 50 MB" new v0.5.1 "$NODL"
bad "an image signed by another" badimage v0.5.1 "$SIGN"
check "ST18 ...is never attached" "$(grep -c '^hdiutil' "$LOG")" 0
bad "an image with no app in it" noapp v0.5.1 "refused${TAB}The downloaded disk image does not hold 14unch3r."
bad "an image with a link where the app should be" linkapp v0.5.1 "refused${TAB}The downloaded disk image does not hold 14unch3r."
bad "an app signed by another that carries this one's requirement as text, in its keys and in its signature" forged v0.5.1 "$SIGN"
bad "an app older than the running one" older v0.4.9 "refused${TAB}What was downloaded is not v0.4.9, so it was not used."
bad "an app that is not the one offered" other v0.5.1 "refused${TAB}What was downloaded is not v0.5.1, so it was not used."
bad "an app with no commit" commit v0.5.1 "refused${TAB}What was downloaded is not v0.5.1, so it was not used."
bad "an app that needs a newer macOS: the sentence names it, and the release page" macos v0.5.1 "refused${TAB}14unch3r v0.5.1 needs macOS 99.0 or later. This copy goes on working. More is at $GONE"
CTL=final-fails bad "the check at the final path fails: the old one is put back, whole" new v0.5.1 "refused${TAB}The new copy did not pass its check once it was in place, so this one was put back."
fresh; touch "$T/ctl/final-fails" "$T/ctl/back-fails"; got="$(up v0.5.1)"; ASIDE="$H/Applications/14unch3r before the update.app"
check "ST18 ...and when it cannot be put back, the old one is kept, whole, out of the hidden folder, and the sentence says where" \
  "$got|$([ "$(seal "$ASIDE")" = "$WAS" ] && echo kept)|$(ls -A "$H/Applications" | grep -c 14unch3r-update)" \
  "refused${TAB}The new copy did not pass its check, and macOS did not let the old one be put back. Do not use the one in place. The old one is kept at $ASIDE|kept|0"
fresh; touch "$T/ctl/final-fails" "$T/ctl/back-fails"; got="$(up v0.5.1)"
check "ST18 ...with something of that name there already: that is not written over, and the hidden folder stays with the old one in it" \
  "$([ "$(seal "$ASIDE")" = "$WAS" ] && echo kept):$([ "$(seal "$(printf '%s' "$got" | sed 's/^.* kept at //')")" = "$WAS" ] && echo kept)" "kept:kept"
rm -rf "${H:?}/Applications/14unch3r before the update.app" "${H:?}"/Applications/.14unch3r-update.*
s0=$SECONDS; CTL=hang bad "an hdiutil that hangs" new v0.5.1 "failure${TAB}The downloaded disk image could not be opened."
check "ST18 ...is ended at its limit" "$([ $((SECONDS - s0)) -lt 40 ] && echo soon || echo late)" soon
s0=$SECONDS; MODE=slow bad "stopped during the download, as by the button and by quitting" new v0.5.1 stopped 1.5
check "ST18 ...and curl ends with it" "$([ $((SECONDS - s0)) -lt 15 ] && echo soon || echo late):$(pgrep -f "$T/tmp/.*14unch3r.dmg" | wc -l | tr -d ' ')" "soon:0"
fresh; ln -s $$ "$REC/installing"
check "ST18 an install is running: nothing is fetched, and the update's lock is free" "$(up v0.5.1)|$(state)|$(left)|$(wc -c < "$LOG" | tr -d ' ')" "busy${TAB}An install is running in Terminal. Wait for it to finish, then update.|the same||0"
rm -f "$REC/installing"; ln -s $$ "$REC/updating"
check "ST18 another update is running: nothing is fetched, and its lock stays" "$(up v0.5.1)|$(state)|$(readlink "$REC/updating")|$(wc -c < "$LOG" | tr -d ' ')" "busy${TAB}An update is running. Wait for it to finish, then try again.|the same|$$|0"
rm -f "$REC/updating"

# homes on small volumes of their own: one with no room, and one whose file system has no exchange
vol() { hdiutil create -quiet -size "$2" -fs "$3" -volname v "$T/$1.dmg" && mkdir -p "$T/$1" && hdiutil attach -quiet -nobrowse -mountpoint "$T/$1" "$T/$1.dmg" && mkdir -p "$T/$1/Applications"; }
vol flat 40m HFS+ && vol full 40m APFS || { echo "REFUSED: no scratch volume could be made"; exit 2; }
at "$T/flat"; fresh
check "ST18 an exchange that macOS refuses" "$(up v0.5.1)|$(state)|$(ls -A "$AP/.." | grep -c 14unch3r-update)|$([ -L "$REC/updating" ] && echo lock)" "failure${TAB}macOS did not let this copy be replaced. It is as it was.|the same|0|"
at "$T/full"; fresh; dd if=/dev/zero of="$T/full/spare" bs=64k count=8 2> /dev/null
for b in 1m 64k 4k; do dd if=/dev/zero of="$T/full/fill$b" bs=$b 2> /dev/null; done; sync
check "ST18 a disk so full that not even the lock can be written: it says so, and not that an update runs" "$(up v0.5.1)|$(state)" "busy${TAB}The update could not be noted in this Mac's record of versions. Check that the disk has room.|the same"
rm -f "$T/full/spare"; sync
check "ST18 a full disk: room for the lock, none for the copy" "$(up v0.5.1)|$(state)|$(ls -A "$AP/.." | grep -c 14unch3r-update)" "failure${TAB}The new copy could not be put beside this one. Check that the disk has room.|the same|0"
hdiutil detach "$T/flat" -force -quiet; hdiutil detach "$T/full" -force -quiet; at "$H"

# --- ST17: what is offered. The tool is a stub here: the state line and a signed copy's own line come from two files.
cat > "$T/stub.sh" <<STUB
#!/bin/bash
echo "\$*" >> "$T/asked"
case "\${1:-}" in
  '') cat "$T/ctl/games" ;;
  --signed-state) cat "$T/ctl/mine" ;;
  --notes) echo "notes\${2:+ of 14unch3r since \$3}" ;;
  --signed-ready) echo ready ;;
esac
STUB
say() { printf '%s\tv0.4.0\tv0.5.1\t-\n' "$1" > "$T/ctl/games"; printf '%s\tv0.5.0\t%s\n' "$2" "${3:-v0.5.1}" > "$T/ctl/mine"; }
bundle "$A" 0.5.0 "$T/stub.sh"; mkdir -p "$T/none" "$REC"; rm -f "$T"/ctl/*; : > "$T/asked"
sheet() { w --update-sheet --update-dir "$REC" "$@" "$T/none"; }
brief() { sheet "$@" | awk -F'\t' '$1 == "offer" { o = $2 } $1 == "button" { b = b "[" $2 "]" } $1 == "note" { n = $2 } $1 == "none" { o = "none" } END { print o b n }'; }
foot() { w --grid --games "$A/Contents/Resources/games.tsv" --update-dir "$REC" - "$T/none" | awk -F'\t' '$1 == "foot" { print $6 }'; }
menu() { w --update-menu --update-dir "$REC" "${1:-fetched}" | tr '\t' '|'; }
LINE="1launcher v0.5.1 is out. Click to see what changed."
OWN="own[Not Now][Update]notes of 14unch3r since v0.5.0"
BOTH="both[Not Now][Open the Release Page][Update the Games]notes"; PAGE="page[Not Now][Open the Release Page]notes of 14unch3r since v0.5.0"
say current current
check "ST17 14unch3r and the games current: nothing is offered" "$(brief)|$(foot)" "none|"
say ready current
check "ST17 the games alone behind: today's sheet, which leaves 14unch3r out" "$(brief)|$(foot)|$(sheet | grep -c '^text.*again for each game set up here')" "games[Not Now][Update]notes|$LINE|1"
for g in current none manual ready; do
  say "$g" behind
  check "ST17 14unch3r behind, the games $g: its own update" "$(brief)|$(foot)|$(sheet | sed -n 's/^message.//p')|$(sheet | grep -c '^text.*It then offers the update of your games')|$(menu)" \
    "$OWN|$LINE|A newer 14unch3r is out.|$([ "$g" = ready ] && echo 1 || echo 0)|sheet"
done
say current behind; touch "$T/ctl/other-owner"
check "ST17 the app is another account's: the release page alone" "$(brief)" "$PAGE"
say ready behind
check "ST17 ...and with the games behind, both" "$(brief)|$(sheet | grep -c '^text.*drag the new one over the old one')" "$BOTH|1"
rm -f "$T/ctl/other-owner"; chmod 555 "$H/Applications"
check "ST17 its folder cannot be written to: both too" "$(brief)" "$BOTH"
chmod 755 "$H/Applications"
check "ST17 after a replacement that failed, with the games behind: the games' update is there" "$(brief failed)" "$BOTH"
check "ST17 ...the sheet says why, and how to do it by hand; after one that was refused it says why, and tells nobody to drag that in" \
  "$(sheet failed | grep -c '^text.*did not work\..*drag the new one over')$(sheet failed | grep -c 'cannot replace itself')|$(sheet refused | grep -c '^text.*is not signed as this copy is')$(sheet refused | grep -c 'drag the new one')|$(brief refused)" "10|10|$BOTH"
say ready none
check "ST17 14unch3r's own standing not read: nothing is offered, and Check for Updates does not say that this is the newest" "$(brief)|$(menu | cut -c1-5)|$(menu | grep -ci newest)" "none|alert|0"
say ready behind
mkdir -p "$T/busy" "$T/pre/drive_c"; check "ST17 the conditions hold again: its own" "$(brief)" "$OWN"
bundle "$A" 0.5.0 "$T/stub.sh" L1ImageRequirement=
check "ST17 a copy with no requirement sealed in it (no team was set) never replaces itself" "$(brief)" "$BOTH"
bundle "$A" 0.5.0 "$T/stub.sh"
check "ST17 what each button does, by what was offered; Not Now and Escape do nothing in each" \
  "$(for o in games own page both; do for b in first second third escape; do printf '%s ' "$("$P" --update-answer "$b" "$o")"; done; printf '/ '; done)" \
  "nothing open nothing nothing / nothing replace nothing nothing / nothing page nothing nothing / nothing page open nothing / "
say none current
check "ST17 Check for Updates with no game set up: this version is the newest, by the copy's own number; not when the fetch failed" "$(menu)|$(menu failed | cut -c1-5)" "alert|$(w --update-menu --update-dir "$REC" fetched | cut -f2)|-|alert"
check "ST17 ...and the number is the copy's" "$(menu | grep -c 'v0\.5\.0')" 1
say off unknown -
check "ST17 the daily check switched off: said as today, and nothing offered" "$(menu | grep -c 'switched off')|$(brief)" "1|none"
check "ST17 no case asked the tool to open anything" "$(grep -c -- '--open' "$T/asked")" 0

# --- ST19: an older copy built on this Mac. The signed copy lies in a folder of its own, as /Applications would be.
S="$T/sys/Applications/14unch3r.app"; bundle "$S" 0.5.0
H3="$T/h19"; OLDC="$H3/Applications/14unch3r.app"; AL="$H3/Desktop/14unch3r"; BIN="$T/bin19"
compiled() {   # <app>: as make-launcher-app.sh leaves one: the program with the linker's own signature, a plist, no seal
  local pl="$1/Contents/Info.plist"
  rm -rf "${1:?}"; mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"; cp "$P" "$1/Contents/MacOS/launcher-window"
  plutil -create xml1 "$pl"; plutil -replace CFBundleIdentifier -string local.1launcher.window "$pl"; plutil -replace CFBundleExecutable -string launcher-window "$pl"
}
o() { env HOME="$H3" "$S/Contents/MacOS/launcher-window" "$@" 2>&1; }
again() { rm -rf "${H3:?}" "${BIN:?}"; mkdir -p "$H3/Applications" "$H3/Desktop" "$BIN"; compiled "$OLDC"; }
bytes() { if [ -e "$1" ] || [ -L "$1" ]; then shasum < "$1" | cut -c1-12; else echo none; fi; }
again
check "ST19 found: a copy built on this Mac, and the version a no is kept for" "$(o --old-copy)" "found${TAB}$OLDC${TAB}v0.5.0"
notfound=""
rm -rf "$OLDC"; notfound="$notfound$(o --old-copy) "
bundle "$OLDC" 0.4.0; notfound="$notfound$(o --old-copy) "
compiled "$OLDC"; mkdir "$OLDC/Contents/SharedSupport"; notfound="$notfound$(o --old-copy) "
compiled "$OLDC"; plutil -replace CFBundleIdentifier -string local.another "$OLDC/Contents/Info.plist"; notfound="$notfound$(o --old-copy) "
rm -rf "$OLDC"; compiled "$T/elsewhere/14unch3r.app"; ln -s "$T/elsewhere/14unch3r.app" "$OLDC"; notfound="$notfound$(o --old-copy) "
check "ST19 not found: none there, a second signed copy, a wrapper's SharedSupport, another identifier, a link" "$notfound" "none none none none none "
check "ST19 the question, and its two buttons, the one that keeps it first" \
  "$(o --old-copy-sheet | grep -c '^message.An older 14unch3r, built on this Mac, is in the Applications folder of your home folder. Move it to the Trash?$'):$(o --old-copy-sheet | awk -F'\t' '$1 == "button" { printf "[%s]", $2 }')" "1:[Keep It][Move to Trash]"
check "ST19 only the button that says so moves it: not the first, not Escape" "$(for b in first second escape; do printf '%s ' "$(o --old-copy-answer "$b")"; done)" "keep move keep "

again; got="$(o --old-copy-move "$BIN" "$OLDC")"
check "ST19 a yes with no alias: the older copy moved, and no alias made" "$got|$([ -e "$OLDC" ] && echo there)|$(ls -A "$BIN" | wc -l | tr -d ' ')|$(ls -A "$H3/Desktop")" "moved||1|"
again; "$P" --alias "$OLDC" "$AL" make > /dev/null; INO="$(stat -f %i "$AL")"; got="$(o --old-copy-move "$BIN" "$OLDC")"
check "ST19 an alias that opened the older copy: written over in place, the same file, to open this copy" \
  "$got|$([ -e "$OLDC" ] && echo there)|$(ls -A "$BIN" | wc -l | tr -d ' ')|$(o --alias "$S" "$AL")|$([ "$(stat -f %i "$AL")" = "$INO" ] && echo same)" "alias||1|have|same"
for kind in signed file other; do
  again
  case $kind in
    signed) "$P" --alias "$S" "$AL" make > /dev/null ;;
    file) echo hello > "$AL" ;;
    other) compiled "$T/elsewhere/14unch3r.app"; "$P" --alias "$T/elsewhere/14unch3r.app" "$AL" make > /dev/null ;;
  esac
  was="$(bytes "$AL")"; got="$(o --old-copy-move "$BIN" "$OLDC")"
  check "ST19 anything else by that name ($kind) is left byte for byte as it was" "$got|$(bytes "$AL")|$(ls -A "$BIN" | wc -l | tr -d ' ')" "moved|$was|1"
done
again; "$P" --alias "$OLDC" "$AL" make > /dev/null; was="$(bytes "$AL")"; got="$(o --old-copy-move "$T/no/such/folder" "$OLDC")"
check "ST19 a move that fails: said, and nothing changes, the alias neither" \
  "$(printf '%s' "$got" | cut -f1)|$(printf '%s' "$got" | cut -f2 | grep -c .)|$([ -d "$OLDC" ] && echo there)|$(bytes "$AL")|$("$P" --alias "$OLDC" "$AL")" "failed|1|there|$was|have"
again; "$P" --alias "$OLDC" "$AL" make > /dev/null; was="$(bytes "$AL")"; chmod 000 "$H3/Desktop"; got="$(o --old-copy-move "$BIN" "$OLDC")"; chmod 755 "$H3/Desktop"
check "ST19 a Desktop that cannot be read (Don't Allow): the copy moved, the alias left as it was, and that said" \
  "$(printf '%s' "$got" | cut -f1)|$(printf '%s' "$got" | grep -c 'may open nothing now')|$([ -e "$OLDC" ] && echo there)|$(ls -A "$BIN" | wc -l | tr -d ' ')|$(bytes "$AL")" "unseen|1||1|$was"
again; rmdir "$H3/Desktop"; got="$(o --old-copy-move "$BIN" "$OLDC")"
check "ST19 no Desktop folder at all: the copy moved, nothing else said" "$got|$([ -e "$OLDC" ] && echo there)|$(ls -A "$BIN" | wc -l | tr -d ' ')" "moved||1"
again; bundle "$OLDC" 0.4.0; got="$(o --old-copy-move "$BIN" "$OLDC")"
check "ST19 the test again at the yes: what is there now is not an older copy, and nothing moves" "$got|$([ -d "$OLDC" ] && echo there)|$(ls -A "$BIN" | wc -l | tr -d ' ')" "gone|there|0"
rm -rf "${H3:?}" "${BIN:?}" "$T/elsewhere" "$T/sys"

# source gates: the window's side, which no text mode opens
below() { awk '/- the window$/ { p = 1 } p' "$WS" | sed -E 's,(^|[[:space:]])//.*$,,'; }
fn() { below | awk -v f="$1" 'index($0, "func " f "(") { p = 1 } p { print } p && /^    }/ { exit }'; }
check "ST17 gate: the window asks what it can do at each sheet, and never again its own update after one that failed" \
  "$(fn showUpdate | grep -c 'past == nil && canReplace()'):$(fn replaced | grep -cE 'case \.(failure|refused)\(let why\): remember\(Past\(why: why, drag: (true|false)\)\)'):$(fn remember | grep -c 'past = p$'):$(below | grep -cE '(^|[^a-z])past = ')" "1:2:1:1"
check "ST18 gate: the replacement runs off the main thread, and only under the answer replace" \
  "$(fn replace | awk '/DispatchQueue\.global/ { g = 1 } /work\.run\(\)/ { print g + 0 }'):$(below | grep -c ' replace(tool'):$(fn answered | grep -c 'if does == "replace", let m = mine { replace(tool, m.offered) }')" "1:1:1"
check "ST17 gate: the version that is fetched is the one its sheet spoke of, read before the sheet is made" \
  "$(fn showUpdate | awk '/let mine = held\?\.mine/ { m = NR } /updateSheet\(/ { print (m && m < NR) ? "before" : "after" }'):$(fn showUpdate | grep -c 'self.answered(answer, tool, what, mine)'):$(fn answered | grep -c held)" "before:1:0"
check "ST18 gate: the new copy is opened beside this one (open -n), and only then does this one quit" \
  "$(fn replaced | grep -c 'start(app, new: true)'):$(fn replaced | awk '/start\(app/ { s = NR } /terminate\(nil\)/ { print (s && s < NR) ? "after" : "before" }')" "1:after"
check "ST18 gate: quitting stops an update that runs and waits for it" "$(fn applicationShouldTerminate | tr -d '\n' | grep -c 'work\.stop().*return \.terminateLater'):$(fn replaced | grep -c 'if quitting .*reply(toApplicationShouldTerminate: true); return')" "1:1"

top() { sed -E 's,(^|[[:space:]])//.*$,,' "$WS" | awk -v f="$1" 'index($0, "func " f "(") { p = 1 } p { print } p && /^}/ { exit }'; }
check "ST19 gate: asked at open, after the update parts, by a signed copy installed and whole; a no is kept for this version, and read before asking" \
  "$(fn applicationDidFinishLaunching | tr -d '\n' | grep -c 'askUpdates() *askAboutOldCopy()'):$(fn askAboutOldCopy | grep -c 'guard notice == nil, let own = Own.copy'):$(fn askAboutOldCopy | grep -c 'askOldCopy(kept: text(UserDefaults.standard.object(forKey: "keptOldCopy")), version: own.version)'):$(fn showOldCopy | grep -c 'UserDefaults.standard.set(own.version, forKey: "keptOldCopy")'):$(top askOldCopy | grep -c '{ kept != version }')" "1:1:1:1:1"
check "ST19 gate: the Desktop is not looked at before the yes, and the yes runs off the main thread with the Trash Finder uses" \
  "$(top oldCopy | grep -c Desktop)$(fn askAboutOldCopy | grep -c Desktop)$(fn showOldCopy | grep -c Desktop):$(fn showOldCopy | awk '/DispatchQueue\.global/ { g = 1 } /retire\(/ { print g + 0 }'):$(fn showOldCopy | grep -c 'trash: recycle)'):$(top recycle | grep -c 'NSWorkspace.shared.recycle(')" "000:1:1:1"
echo "$fails failure(s)"
[ "$fails" = 0 ]
