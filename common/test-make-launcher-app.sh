#!/bin/bash
# test-make-launcher-app.sh -- common/make-launcher-app.sh builds 14unch3r.app (docs/plans/launcher-window.md,
# 2.3 and 2.6; W6; docs/plans/launcher-window-look.md, W13). Every build goes into a scratch folder, from a scratch copy of common/ that a mutant may
# edit, with HOME at a scratch folder. The built program is only asked for --folders, --list, --icon and
# --update-tool: the window itself is never opened. No game, no Steam, no Wine. The key L1UpdateDir
# (docs/plans/built-in-update.md, 3.3 and 3.5; UT8) is built from a fourth scratch common/, the only one that holds
# paths.sh, with L1_UPDATE_DIR at scratch folders: the builder writes it only when the update tool is deployed
# there, and the window's --update-tool reads what the builder wrote.
#   bash common/test-make-launcher-app.sh            exit 0 = every case passed; exit 2 = swiftc is missing,
#                                                    which is not a pass: nothing was tested
#   MUTANT=1 ...   the app is built straight into the target, not in a build folder; must exit 1
#   MUTANT=2 ...   the new app is moved onto the old one (mv nests it); must exit 1
#   MUTANT=3 ...   a skipped build exits 0; must exit 1
#   MUTANT=4 ...   the own-app test is dropped (a wrapper at the target is replaced); must exit 1
#   MUTANT=5 ...   the window's own folder is not among the folders it reads; must exit 1
#   MUTANT=6 ...   the name check is dropped (a name starting with - builds); must exit 1
#   MUTANT=7 ...   CFBundleIconFile is written when the icon failed; must exit 1
#   MUTANT=8 ...   the small drawing used for no size; must exit 1
#   MUTANT=9 ...   the key L1UpdateDir written when the tool is absent; must exit 1
#   MUTANT=10 ...  the window reading another key than the builder writes; must exit 1
# The real parts joined (docs/plans/launcher-first-install.md, 3.4; LFT12): the tree's real
# common/install-launcher.sh runs the real builder in a scratch home, with stubs only for xcode-select, sw_vers
# and open, and the window it built is asked where its tool is.
#   MUTANT=11 ...  the launcher's installer makes the tool's copy after the build (no L1UpdateDir in the first
#                  window); must exit 1
#   MUTANT=12 ...  the minimum macOS in the Info.plist left at 13.0; must exit 1
#   MUTANT=13 ...  the table of games not copied into the bundle (LFT12's listing case, with LF5a); must exit 1
# The app that is then signed (docs/plans/signed-app.md, 3.1; ST10 and ST5):
#   MUTANT=14 ...  the probe's code in every version; must exit 1
#   MUTANT=15 ...  the processor and the oldest macOS not given to the compiler; must exit 1
#   MUTANT=16 ...  L1UpdateDir written into it too; must exit 1
#   MUTANT=17 ...  its version not looked at; must exit 1
#   MUTANT=18 ...  built into an Applications folder; must exit 1
#   MUTANT=19 ...  built without its icon; must exit 1
#   MUTANT=20 ...  the update tool not copied in; must exit 1
#   MUTANT=21 ...  a failed compile skipped, exit 3; must exit 1
#   MUTANT=22 ...  the program taken from another file; must exit 1
#   MUTANT=23 ...  the swap: the new copy's signature not checked; must exit 1
#   MUTANT=24 ...  the swap: an older version taken; must exit 1
# A signed 14unch3r on this Mac (docs/plans/signed-app.md, 3.6; ST11):
#   MUTANT=25 ...  it stops every build, also the next release's; must exit 1
#   MUTANT=26 ...  exit 3, a skip, for exit 4; must exit 1
#   MUTANT=27 ...  a signed copy at another --dest built over; must exit 1
#   MUTANT=28 ...  the usual place known by its spelling alone; must exit 1
# The signed copy of a release, fetched (docs/plans/launcher-in-applications.md, 3.2 and section 9; QT1b to QT21):
# the real builder in a tree of its own, where common/signed-get.sh asks a server on 127.0.0.1 for real disk
# images, codesign (L1_CODESIGN) takes an app for signed when the suite put a seal in it, and xcrun is a stand-in
# that counts and writes a program of two lines. No host is reached. A mutant of this part runs this part alone,
# and so does PART=fetch.
#   MUTANT=29 ...  the fetch never called (QT1b); must exit 1
#   MUTANT=30 ...  the fetch put before the look for a signed copy (QT1b's second run, QT1c); must exit 1
#   MUTANT=31 ...  the first place not tested: neither "a folder" nor "this account can change it" (QT6)
#   MUTANT=32 ...  only "a folder" tested (QT6: the line about the home's folder then comes after the fetch line)
#   MUTANT=33 ...  ~/Applications not made (QT6)
#   MUTANT=34 ...  a copy built on this Mac in ~/Applications not looked for (QT6b, QT6e)
#   MUTANT=35 ...  no second call when the first place took nothing (QT6d)
#   MUTANT=36 ...  the place made the builder's own target (QT6c)
#   MUTANT=37, 38, 39 ...  l1s_from_release's three tests, one at a time: the commit, the tree's version, the ref (QT7)
#   MUTANT=40 ...  the fetch tried with --dest and --name too (QT7b)
#   MUTANT=41 ...  a failed fetch ends the run (QT8b)
#   MUTANT=42 ...  the fetch's way out does not detach the image (QT9)
#   MUTANT=43 ...  --fetch let through to the compile (QT20)
#   MUTANT=44 ...  the three files not looked for before they are read (QT21)
#   MUTANT=45 ...  --fetch taken with another option (QT20)
#   MUTANT=46 ...  a copy that came is exit 3, a skip (QT1b)
# The launcher's real installer with the real builder, from a release (the same plan, 3.4; QT11, QT11e); must exit 1:
#   MUTANT=47 ...  the installer's trap does not let the install's lock go (QT11e)
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
for f in make-launcher-app.sh launcher-window.swift games.tsv paths.sh install-launcher.sh updates.sh tools.sh signed-app.sh signed-get.sh; do
  [ -f "$HERE/$f" ] || { echo "REFUSED: common/$f not found"; exit 2; }
done
xcrun -f swiftc >/dev/null 2>&1 || { echo "REFUSED: swiftc is missing (install the Xcode Command Line Tools); nothing was tested"; exit 2; }
[ "$(id -u)" != 0 ] || { echo "REFUSED: this suite is not run as root (a folder it cannot write to is one of its cases)"; exit 2; }
T="$(mktemp -d /tmp/make-launcher-app-test.XXXX)"
QSERVER=""; QPIDS=""
finish() {   # the local server and a held run stopped, by their numbers; what is still attached under the scratch folder detached
  { [ -n "$QSERVER" ] && kill "$QSERVER"; for p in $QPIDS; do kill -TERM -- "-$p"; done; touch "$T/qctl/release"; wait; } 2> /dev/null
  mount | sed -n "s|^/dev/[^ ]* on \\(/private$T/.*\\) (.*\$|\\1|p" | while IFS= read -r m; do /usr/bin/hdiutil detach "$m" -force -quiet > /dev/null 2>&1; done
  chmod -R u+rwx "$T" 2> /dev/null; rm -rf "$T"
}
trap finish EXIT
export TMPDIR="$T/tmpdir"; mkdir -p "$TMPDIR"   # its own temporary folder: the fetch of the signed 14unch3r sweeps it (docs/plans/launcher-in-applications.md, section 8)
mkdir -p "$T/repo/common" "$T/home/Applications"
cp "$HERE/make-launcher-app.sh" "$HERE/launcher-window.swift" "$HERE/games.tsv" "$T/repo/common/"
BUILDER="$T/repo/common/make-launcher-app.sh"; SRC="$T/repo/common/launcher-window.swift"
INSTALLER="$T/installer.sh"; cp "$HERE/install-launcher.sh" "$INSTALLER"   # LFT12's copy, which mutant 11 edits
GETSRC="$T/get.sh"; cp "$HERE/signed-get.sh" "$GETSRC"   # the fetch, before its address is rewritten; mutants 37 to 39 and 42 edit it

mutated() { echo "REFUSED: mutant did not apply"; exit 2; }
drop() {   # <file> <fixed text>: delete the one line that holds it
  [ "$(grep -cF -- "$2" "$1")" = 1 ] || mutated
  grep -vF -- "$2" "$1" > "$1.new" && mv "$1.new" "$1"
}
case "${MUTANT:-0}" in
  0) ;;
  1) sed -i '' 's|^NEW="\$B/\$NAME.app"$|NEW="$APP"|' "$BUILDER"; grep -q '^NEW="\$APP"$' "$BUILDER" || mutated ;;
  2) sed -i '' 's|^if \[ -e "\$APP" \]; then$|if false; then|' "$BUILDER"; grep -q '^if false; then$' "$BUILDER" || mutated ;;
  3) sed -i '' 's|; exit 3; }$|; exit 0; }|' "$BUILDER"; grep -q '^skip() { .*; exit 0; }$' "$BUILDER" || mutated ;;
  4) sed -i '' 's|^if ! own_app "\$APP"; then$|if false; then|' "$BUILDER"; grep -q '^if false; then$' "$BUILDER" || mutated ;;
  5) sed -i '' 's|^    if !Own.signed, let b = ownBundle() {|    if false, let b = ownBundle() {|' "$SRC"; grep -q '^    if false, let b = ownBundle() {' "$SRC" || mutated ;;
  6) drop "$BUILDER" 'echo "--name must not be empty' ;;
  7) sed -i '' 's|^if \[ "\$ICON_OK" = 1 \]; then plutil -replace CFBundleIconFile|if true; then plutil -replace CFBundleIconFile|' "$BUILDER"
     grep -q '^if true; then plutil -replace CFBundleIconFile' "$BUILDER" || mutated ;;
  8) drop "$BUILDER" '"$EXE" --icon "$B/icon-small.png" small' ;;
  9) sed -i '' 's|^  if \[ -n "\$UPDATE_DIR" \] && \[ -f "\$UPDATE_DIR/updates.sh" \] && \[ ! -L "\$UPDATE_DIR/updates.sh" \]; then$|  if [ -n "$UPDATE_DIR" ]; then|' "$BUILDER"
     grep -q '^  if \[ -n "\$UPDATE_DIR" \]; then$' "$BUILDER" || mutated ;;
  10) sed -i '' 's|text(\$0\["L1UpdateDir"\])|text($0["L1UpdateFolder"])|' "$SRC"; grep -q 'text(\$0\["L1UpdateFolder"\])' "$SRC" || mutated ;;
  11) python3 -I - "$INSTALLER" << 'PY' || mutated
import sys
p = sys.argv[1]; s = open(p).read()
i = s.index('  TOOL="$L1_UPDATE_DIR/updates.sh"\n'); j = s.index("\n}\n", i) + 1
blk = s[i:j]; s = s[:i] + s[j:]
c = "# --- 7. the launcher's own stamp"
assert s.count(c) == 1 and blk.count("\n") == 4
open(p, "w").write(s.replace(c, blk + c))
PY
      bash -n "$INSTALLER" || mutated ;;
  12) sed -i '' 's|<string>14.0</string>$|<string>13.0</string>|' "$BUILDER"; grep -q '<key>LSMinimumSystemVersion</key>  <string>13.0</string>$' "$BUILDER" || mutated ;;
  13) drop "$BUILDER" 'cp "$GAMES" "$NEW/Contents/Resources/games.tsv"' ;;
  14) sed -i '' 's|v0.0.\*) set -- "\$@" -D L1_PROBE|*) set -- "$@" -D L1_PROBE|' "$BUILDER"; grep -q ' \*) set -- "\$@" -D L1_PROBE' "$BUILDER" || mutated ;;
  15) drop "$BUILDER" 'set -- -O -target arm64-apple-macos14.0' ;;
  16) sed -i '' 's|^elif \[ -f "\$HERE/paths.sh" \]; then$|fi; if [ -f "$HERE/paths.sh" ]; then|' "$BUILDER"; grep -q '^fi; if \[ -f "\$HERE/paths.sh" \]; then$' "$BUILDER" || mutated ;;
  17) drop "$BUILDER" '[[ "$RELEASE" =~ $_L1U_VER ]]' ;;
  18) drop "$BUILDER" 'echo "--release does not build into $f' ; sed -i '' 's|^    if \[ "\$DEST" = "\$f" \].*|    if false; then :|' "$BUILDER"; bash -n "$BUILDER" || mutated ;;
  19) drop "$BUILDER" 'failed "the icon was not drawn"' ;;
  20) drop "$BUILDER" 'failed "the update tool was not copied in"' ;;
  21) sed -i '' 's/^skip() { \[ -z "\$RELEASE" \] || failed "\$1"; /skip() { /' "$BUILDER"; grep -q '^skip() { echo' "$BUILDER" || mutated ;;
  22) drop "$BUILDER" '  SRC="$HERE/launcher-window.swift"' ;;
  23) drop "$SRC" 'guard fresh(app, satisfies: requirement) else { return "signature" }' ;;
  24) sed -i '' 's|          parts(String(own.version.dropFirst())).lexicographicallyPrecedes(parts(v)) else|          !parts(v).isEmpty else|' "$SRC"; grep -q '          !parts(v).isEmpty else' "$SRC" || mutated ;;
  25) sed -i '' 's/^  if \[ "\$DEST" = "\$HOME\/Applications" \] || .*/  if true; then/' "$BUILDER"; grep -q '^  if true; then$' "$BUILDER" || mutated ;;
  26) sed -i '' 's|nothing was built"; exit 4; }$|nothing was built"; exit 3; }|' "$BUILDER"; grep -q 'nothing was built"; exit 3; }$' "$BUILDER" || mutated ;;
  27) drop "$BUILDER" '! l1s_check "$APP" "$L1S_TEAM" || signed "$APP"' ;;
  28) sed -i '' 's/^  if \[ "\$DEST" = "\$HOME\/Applications" \] || .*/  if [ "$DEST" = "$HOME\/Applications" ]; then/' "$BUILDER"; grep -q '^  if \[ "\$DEST" = "\$HOME/Applications" \]; then$' "$BUILDER" || mutated ;;
  29) drop "$BUILDER" '[ "$PLAIN" = 0 ] || fetch_signed' ;;
  30) python3 -I - "$BUILDER" << 'PY' || mutated
import sys
p = sys.argv[1]; s = open(p).read()
a = 'if [ -f "$HERE/signed-app.sh" ]; then\n'; c = '[ "$PLAIN" = 0 ] || fetch_signed\n'
assert s.count(a) == 1 and s.count(c) == 1
i = s.index(a); j = s.index("\nfi\n", i) + 4; blk = s[i:j]; s = s[:i] + s[j:]
k = s.index(c) + len(c); s = s[:k] + blk + s[k:]
open(p, "w").write(s)
PY
      bash -n "$BUILDER" || mutated ;;
  31) drop "$BUILDER" '{ [ -d "$sys" ] && [ -w "$sys" ]; } || place="$home"' ;;
  32) sed -i '' 's/^  { \[ -d "\$sys" \] && \[ -w "\$sys" \]; } || place=/  [ -d "$sys" ] || place=/' "$BUILDER"; grep -q '^  \[ -d "\$sys" \] || place="\$home"' "$BUILDER" || mutated ;;
  33) drop "$BUILDER" '      mkdir -p "$home" 2> /dev/null' ;;
  34) sed -i '' 's/^      if l1s_compiled; then /      if false; then /' "$BUILDER"; grep -q '^      if false; then ' "$BUILDER" || mutated ;;
  35) sed -i '' 's/^  for try in 1 2; do$/  for try in 1; do/' "$BUILDER"; grep -q '^  for try in 1; do$' "$BUILDER" || mutated ;;
  36) sed -i '' 's/^  place="\$sys"$/  place="$DEST"/' "$BUILDER"; grep -q '^  place="\$DEST"$' "$BUILDER" || mutated ;;
  37) drop "$GETSRC" '  [[ "$commit" =~ $_L1U_COMMIT ]] || return 1' ;;
  38) sed -i '' 's|/CHANGELOG.md")" \|\| return 1|/CHANGELOG.md")" \|\| v=v0.9.0|' "$GETSRC"; grep -q '/CHANGELOG.md")" || v=v0.9.0' "$GETSRC" || mutated ;;
  39) drop "$GETSRC" '  { [ "$ref" = release ] || [ "$ref" = "$v" ]; } || return 1' ;;
  40) sed -i '' 's/^\[ "\$PLAIN" = 0 \] || fetch_signed$/fetch_signed/' "$BUILDER"; grep -q '^fetch_signed$' "$BUILDER" || mutated ;;
  41) sed -i '' 's/SAID=1; FELL=1; return 0$/SAID=1; FELL=1; exit 1/' "$BUILDER"; grep -q 'SAID=1; FELL=1; exit 1$' "$BUILDER" || mutated ;;
  42) drop "$GETSRC" '    [ -n "$DL" ] && [ -d "$DL/mnt" ] && /usr/bin/hdiutil detach' ;;
  43) drop "$BUILDER" 'if [ "$FETCH" = 1 ]; then [ "$SAID" = 1 ] ||' ;;
  44) drop "$BUILDER" '    [ -f "$HERE/$f" ] || { WHY="common/$f is not in this tree' ;;
  45) drop "$BUILDER" '[ "$FETCH" = 0 ] || [ "$PLAIN" = 1 ] ||' ;;
  46) sed -i '' 's|; nothing was built"; exit 4; fi$|; nothing was built"; exit 3; fi|' "$BUILDER"; grep -q '; nothing was built"; exit 3; fi$' "$BUILDER" || mutated ;;
  47) drop "$INSTALLER" "l1u_lock_release installing' EXIT" ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac

fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}
mk() {   # <dest> [builder arguments]: output in $T/out; echoes the exit code. XPATH goes first on PATH
  local d="$1"; shift
  HOME="$T/home" PATH="${XPATH:+$XPATH:}$PATH" /bin/bash "$BUILDER" --dest "$d" "$@" > "$T/out" 2>&1
  echo $?
}
said() { grep -c -- "$1" "$T/out"; }
px() { plutil -extract "$1" raw "$2/Contents/Info.plist" 2>/dev/null; }
snap() { (cd "$1" && { find . -type f -exec shasum {} + | sort; find . | sort; }) | shasum | cut -c1-12; }
leftover() { ls -a "$1" | grep -c '^\.14unch3r-build\.'; }
fake() {   # <bundle> <identifier> [wrapper]: an app of someone else's shape at the target
  mkdir -p "$1/Contents/MacOS"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>%s</string></dict></plist>\n' "$2" > "$1/Contents/Info.plist"
  echo keep > "$1/Contents/MacOS/keep"
  [ "${3:-}" = wrapper ] && mkdir -p "$1/Contents/SharedSupport/prefix"
  return 0
}

# --- The signed copy of a release, fetched (docs/plans/launcher-in-applications.md, 3.2; QT1b to QT21). The tree
# $QT holds the builder (the copy a mutant may edit), the fetch with its address rewritten to the local server's,
# and a changelog that says v0.9.0. Each case has a home and a system Applications folder of its own.
QT="$T/qt"; QC=0123456789abcdef0123456789abcdef01234567
mkdir -p "$QT/common" "$T/qbin" "$T/qpath" "$T/qctl" "$T/qsrv" "$T/qimg"
QTEAM="$(sed -n 's/^L1S_TEAM="\([A-Z0-9]\{10\}\)"$/\1/p' "$HERE/signed-app.sh")"
[ -n "$QTEAM" ] || { echo "REFUSED: no team is set in common/signed-app.sh"; exit 2; }
qcounted() { [ "$(grep -cF -- "$1" "$HERE/signed-get.sh")" = "$2" ] || { echo "REFUSED: signed-get.sh has moved from under this suite ($1)"; exit 2; }; }
qcounted 'IMAGES="https://github.com/macgameport/1launcher/releases/download" PROTO="=https"' 1
qcounted '/usr/bin/mktemp -d "$F/' 1; qcounted '/usr/bin/ditto ' 1
cat > "$T/qbin/codesign" <<STUB
#!/bin/bash
text="" path=""
for a in "\$@"; do case "\$a" in -R=*) text="\${a#-R=}" ;; -*) ;; *) path="\$a" ;; esac; done
case "\$text" in *'subject.OU] = "$QTEAM"'*) ;; *) exit 3 ;; esac
case "\$path" in *.dmg) case "\$text" in *'"local.1launcher.window.dmg"'*) exit 0 ;; esac; exit 3 ;; esac
[ -f "\$path/Contents/_CodeSignature/CodeResources" ]
STUB
cat > "$T/qbin/mktemp" <<STUB
#!/bin/bash
if [ -f "$T/qctl/mktemp-fail" ]; then case "\${2:-}" in "\$(cat "$T/qctl/mktemp-fail")"/.14unch3r-get.*) exit 1 ;; esac; fi
exec /usr/bin/mktemp "\$@"
STUB
cat > "$T/qbin/ditto" <<STUB
#!/bin/bash
if [ -e "$T/qctl/hold" ] && [ ! -e "$T/qctl/held" ]; then
  : > "$T/qctl/held.new"; /bin/mv "$T/qctl/held.new" "$T/qctl/held"
  while [ ! -e "$T/qctl/release" ]; do sleep 0.1; done
fi
exec /usr/bin/ditto "\$@"
STUB
cat > "$T/qpath/xcrun" <<STUB
#!/bin/bash
# the compiler, counted: it writes a program of two lines, which draws no icon
echo "\$*" >> "$T/qcalls"
[ -e "$T/qctl/no-compiler" ] && exit 1
if [ "\${1:-}" = swiftc ]; then
  out=""; while [ \$# -gt 0 ]; do [ "\$1" = -o ] && out="\${2:-}"; shift; done
  [ -n "\$out" ] || exit 1
  printf '#!/bin/sh\nexit 1\n' > "\$out"; chmod 755 "\$out"
fi
exit 0
STUB
chmod 755 "$T/qbin/"* "$T/qpath/xcrun"
cat > "$T/qserver.py" <<'PY'
import http.server, os, sys
t = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        with open(t + "/qreq", "a") as f: f.write(self.path + "\n")
        p = t + "/qsrv" + self.path
        if os.path.exists(t + "/qctl/404") or ".." in self.path or not os.path.isfile(p):
            b = b"Not Found"; self.send_response(404); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b); return
        b = open(p, "rb").read(); self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
open(t + "/qport.new", "w").write(str(s.server_address[1])); os.rename(t + "/qport.new", t + "/qport")
s.serve_forever()
PY
python3 -I "$T/qserver.py" "$T" & QSERVER=$!
for _ in $(seq 1 50); do [ -f "$T/qport" ] && break; sleep 0.1; done
[ -f "$T/qport" ] || { echo "REFUSED: the local server did not start"; exit 2; }
qtree() {   # <tree>: the builder and what it reads, the fetch asking the local server and using the stand-ins by name
  mkdir -p "$1/common"
  cp "$BUILDER" "$HERE/games.tsv" "$HERE/updates.sh" "$HERE/signed-app.sh" "$1/common/"
  echo '// the stand-in compiler reads no source' > "$1/common/launcher-window.swift"
  sed -e "s|IMAGES=\"https://github.com/macgameport/1launcher/releases/download\" PROTO=\"=https\"|IMAGES=\"http://127.0.0.1:$(cat "$T/qport")\" PROTO=\"=http\"|" \
    -e "s|/usr/bin/mktemp -d \"\$F/|$T/qbin/mktemp -d \"\$F/|" -e "s|/usr/bin/ditto |$T/qbin/ditto |" "$GETSRC" > "$1/common/signed-get.sh"
  grep -qF "IMAGES=\"http://127.0.0.1:$(cat "$T/qport")\" PROTO=\"=http\"" "$1/common/signed-get.sh" || { echo "REFUSED: the address was not rewritten"; exit 2; }
  if grep -q 'github\.com.*releases/download' "$1/common/signed-get.sh"; then echo "REFUSED: the fetch under test still names the release pages"; exit 2; fi
  printf '%s\n' '# Changelog' '' '## Unreleased' '' '## v0.9.0 (2026-12-30)' '' 'Words.' > "$1/CHANGELOG.md"
}
qtree "$QT"
qapp() {   # <folder> <version without v>: a 14unch3r.app the stand-in codesign takes for signed
  local a="$1/14unch3r.app" pl
  mkdir -p "$a/Contents/MacOS" "$a/Contents/Resources" "$a/Contents/_CodeSignature"
  pl="$a/Contents/Info.plist"; plutil -create xml1 "$pl"
  plutil -replace CFBundleIdentifier -string local.1launcher.window "$pl"
  plutil -replace CFBundleShortVersionString -string "$2" "$pl"; plutil -replace L1Commit -string "$QC" "$pl"
  plutil -replace LSMinimumSystemVersion -string 14.0 "$pl"
  printf '#!/bin/sh\n' > "$a/Contents/MacOS/launcher-window"; chmod 755 "$a/Contents/MacOS/launcher-window"
  echo seal > "$a/Contents/_CodeSignature/CodeResources"
}
qapp "$T/qimg" 0.9.0; mkdir -p "$T/qsrv/v0.9.0"
hdiutil create -quiet -fs HFS+ -format UDZO -volname 14unch3r -srcfolder "$T/qimg" "$T/qsrv/v0.9.0/14unch3r.dmg" || { echo "REFUSED: no disk image could be made"; exit 2; }
qn=0; QV=(); QTREE="$QT"
qnew() {   # a new case: its home, QH, and its system Applications folder, QS; the run is from a release unless a case says otherwise
  qn=$((qn + 1)); QH="$T/q$qn/home"; QS="$T/q$qn/sys"; mkdir -p "$QH" "$QS"
  QV=(L1_FETCHED_REF=release L1_FETCHED_COMMIT=$QC); QTREE="$QT"; rm -f "$T/qctl/"*
}
qrun() {   # [builder arguments]: one run of the tree's builder; sets rc, its output is in $T/out, and the requests and the compiler's calls are counted anew
  : > "$T/qreq"; : > "$T/qcalls"
  rc=$(env -u L1_FETCHED_REF -u L1_FETCHED_COMMIT -u L1_UPDATE_DIR HOME="$QH" L1_APPLICATIONS="$QS" L1_CODESIGN="$T/qbin/codesign" PATH="$T/qpath:$PATH" \
    "${QV[@]}" /bin/bash "$QTREE/common/make-launcher-app.sh" "$@" > "$T/out" 2>&1; echo $?)
}
qasked() { tr '\n' ' ' < "$T/qreq" | sed 's/ $//'; }
qcompiles() { grep -c '^swiftc ' "$T/qcalls"; }
qlines() { grep '^14unch3r (signed): ' "$T/out" | sed "s|$T/q$qn/||g" | tr '\n' '|'; }   # the step's own lines, in order
qleft() { { ls -d "$QS"/.14unch3r-* "$QH/Applications"/.14unch3r-* "$TMPDIR"/14unch3r-dl.* 2> /dev/null; mount | grep -F "$T/"; } | sed "s|$T/||g"; }
qis() { if [ ! -e "$1" ]; then echo absent; elif [ -f "$1/Contents/_CodeSignature/CodeResources" ]; then echo signed; elif [ -x "$1/Contents/MacOS/launcher-window" ]; then echo built; else echo other; fi; }
qsame() { diff -r "$T/qimg/14unch3r.app" "$1" > /dev/null 2>&1 && echo same; }
FETCHING='14unch3r (signed): fetching the copy of v0.9.0 from the release page'
HOMELINE='14unch3r (signed): this account cannot change sys, so the copy goes to the Applications folder in your home folder'
QD8LINE='14unch3r (signed): this account cannot change sys and has a 14unch3r built on this Mac in its own Applications folder: that one stays, and no copy is fetched'
AS_TODAY='0|built|||0'   # a run that fetched nothing and said nothing of it: built in ~/Applications, no request, no line of the step, no noise

# QT1b: from a release, nothing on the Mac
qnew; qrun
check "QT1b from a release, nothing on this Mac: exit 4, the app is the image's, in the Mac's Applications folder" "$rc:$(qsame "$QS/14unch3r.app")" "4:same"
check "QT1b ...the compiler never ran, nothing is in ~/Applications, one request, nothing left" "$(qcompiles)|$(ls -A "$QH")|$(qasked)|$(qleft)" "0||/v0.9.0/14unch3r.dmg|"
check "QT1b ...its two lines, and no other" "$(qlines)|$(grep -vc '^14unch3r (signed): ' "$T/out")" "$FETCHING|14unch3r (signed): the copy of v0.9.0 is at sys/14unch3r.app; nothing was built||0"
was="$(snap "$QS")"; qrun
check "QT1b a second run: exit 4, no request, no line of the fetch, not a byte changed" "$rc|$(qasked)|$(qlines)|$(said "^The signed 14unch3r is at $QS/14unch3r.app; nothing was built\$")|$(snap "$QS")" "4|||1|$was"

# QT1c: a signed copy is there already
qnew; qapp "$QS" 0.8.0; was="$(snap "$QS")"; qrun
check "QT1c a signed copy in the Mac's Applications folder: exit 4, no request, no line of the fetch, not a byte changed" "$rc|$(qasked)|$(qlines)|$(snap "$QS")|$(ls -A "$QH")" "4|||$was|"
qnew; mkdir -p "$QH/Applications"; qapp "$QH/Applications" 0.8.0; was="$(snap "$QH/Applications")"; qrun
check "QT1c ...in ~/Applications: the same, and nothing is put into the Mac's own" "$rc|$(qasked)|$(qlines)|$(snap "$QH/Applications")|$(ls -A "$QS")" "4|||$was|"
qnew; mkdir -p "$QH/Applications"; qapp "$QH/Applications" 0.8.0; qapp "$QS" 0.8.0; was="$(snap "$QH/Applications")$(snap "$QS")"; qrun
check "QT1c ...in both: the same" "$rc|$(qasked)|$(qlines)|$(snap "$QH/Applications")$(snap "$QS")" "4|||$was"

# QT6: the Mac's Applications folder cannot be changed by this account, or is not there
qnew; chmod 555 "$QS"; qrun
check "QT6 the Mac's Applications folder cannot be written to: exit 4, the copy in ~/Applications, which was made" "$rc:$(qsame "$QH/Applications/14unch3r.app"):$(ls -A "$QS")" "4:same:"
check "QT6 ...the line that says why comes first, then the fetch; one request, the compiler never ran" "$(qlines)|$(qasked)|$(qcompiles)" \
  "$HOMELINE|$FETCHING|14unch3r (signed): the copy of v0.9.0 is at home/Applications/14unch3r.app; nothing was built||/v0.9.0/14unch3r.dmg|0"
chmod 755 "$QS"
qnew; rmdir "$QS"; qrun
check "QT6 ...it is absent, and so is ~/Applications: the same" "$rc:$(qsame "$QH/Applications/14unch3r.app"):$(qlines | cut -d'|' -f1,2):$([ -e "$QS" ] && echo made)" "4:same:$HOMELINE|$FETCHING:"

# QT6b: it cannot be written to, and a copy built on this Mac is in ~/Applications (QD8)
qnew; chmod 555 "$QS"; fake "$QH/Applications/14unch3r.app" local.1launcher.window; qrun
check "QT6b it cannot be written to and a built copy is in ~/Applications: no request, that copy is built again, exit 0" "$rc|$(qasked)|$(qcompiles)|$(qis "$QH/Applications/14unch3r.app")|$(ls -A "$QS")" "0||1|built|"
check "QT6b ...one line says why, and nothing tells the player to move the copy to the Trash" "$(qlines)|$(said 'Move it to the Trash')" "$QD8LINE||0"
chmod 755 "$QS"

# QT6d: its mode says yes, and the hidden folder cannot be made in it
qnew; echo "$QS" > "$T/qctl/mktemp-fail"; qrun
check "QT6d the folder takes nothing, whatever its mode says: exit 4, the copy in ~/Applications, one request" "$rc:$(qsame "$QH/Applications/14unch3r.app"):$(ls -A "$QS"):$(qasked)" "4:same::/v0.9.0/14unch3r.dmg"
check "QT6d ...the fetch line once, then the line that says why" "$(qlines)" "$FETCHING|$HOMELINE|14unch3r (signed): the copy of v0.9.0 is at home/Applications/14unch3r.app; nothing was built|"

# QT6e: the same, and a copy built on this Mac is in ~/Applications
qnew; echo "$QS" > "$T/qctl/mktemp-fail"; fake "$QH/Applications/14unch3r.app" local.1launcher.window; qrun
check "QT6e the folder takes nothing and a built copy is in ~/Applications: no request, that copy is built again, exit 0" "$rc|$(qasked)|$(qcompiles)|$(qis "$QH/Applications/14unch3r.app")|$(ls -A "$QS")" "0||1|built|"
check "QT6e ...the line that says why, and nothing about the Trash" "$(qlines)|$(said 'Move it to the Trash')" "$FETCHING|$QD8LINE||0"

# QT6c: it can be written to, and a copy built on this Mac is in ~/Applications (the first update of such a Mac)
qnew; fake "$QH/Applications/14unch3r.app" local.1launcher.window; was="$(snap "$QH/Applications")"; qrun
check "QT6c a built copy in ~/Applications and a folder that can be written to: exit 4, the signed copy there, the built one as it was, the compiler never ran" \
  "$rc:$(qsame "$QS/14unch3r.app"):$([ "$(snap "$QH/Applications")" = "$was" ] && echo untouched):$(qcompiles)" "4:same:untouched:0"

# QT7: what is no release is built as before, with no request and no line of this step
qtoday() { echo "$rc|$(qis "$QH/Applications/14unch3r.app")|$(qasked)|$(qlines)|$(grep -c 'No such file\|unbound variable\|command not found' "$T/out")"; }
qnew; QV=(A=1); qrun
check "QT7 a checkout: built as before, no request" "$(qtoday)" "$AS_TODAY"
qnew; QV=(L1_FETCHED_REF=main L1_FETCHED_COMMIT=$QC); qrun
check "QT7 the ref main: the same" "$(qtoday)" "$AS_TODAY"
qnew; QV=(L1_FETCHED_REF=release); qrun
check "QT7 release with no commit: the same" "$(qtoday)" "$AS_TODAY"
qnew; QV=(L1_FETCHED_REF=v0.8.0 L1_FETCHED_COMMIT=$QC); qrun
check "QT7 a tag whose tree holds another version: the same" "$(qtoday)" "$AS_TODAY"
qtree "$T/qt2"; rm "$T/qt2/CHANGELOG.md"
qnew; QTREE="$T/qt2"; qrun
check "QT7 a tree with no changelog: the same" "$(qtoday)" "$AS_TODAY"
qnew; QV=(L1_FETCHED_REF=v0.9.0 L1_FETCHED_COMMIT=$QC); qrun
check "QT7 ...and the tag the tree is, with its commit, is a release: exit 4, the copy fetched" "$rc:$(qsame "$QS/14unch3r.app")" "4:same"

# QT7b: an option names another place or another name
qnew; mkdir -p "$QH/Applications"; qrun --dest "$QH/Applications"
check "QT7b --dest, though it names the usual place: built as before, no request" "$(qtoday)|$(ls -A "$QS")" "$AS_TODAY|"
qnew; qrun --name other
check "QT7b --name: the same" "$rc|$(qis "$QH/Applications/other.app")|$(qasked)|$(qlines)|$(ls -A "$QS")" "0|built|||"

# QT8b: the release has no image
qnew; touch "$T/qctl/404"; qrun
check "QT8b the server answers 404: its two lines, then the build: exit 0 and a built copy" "$rc|$(qis "$QH/Applications/14unch3r.app")|$(qlines)" \
  "0|built|$FETCHING|14unch3r (signed): The release v0.9.0 has no 14unch3r.dmg (GitHub answered 404).|14unch3r (signed): building one on this Mac instead, as before|"
check "QT8b ...one request, one compile, nothing in the Mac's own folder, nothing left" "$(qasked)|$(qcompiles)|$(ls -A "$QS")|$(qleft)" "/v0.9.0/14unch3r.dmg|1||"
qnew; touch "$T/qctl/404" "$T/qctl/no-compiler"; qrun
check "QT8b ...and with no compiler: exit 3, as before" "$rc:$(said 'window: skipped (swiftc is missing'):$(qis "$QH/Applications/14unch3r.app")" "3:1:absent"

# QT9: the builder's whole process group is ended while the image is attached
qnew; touch "$T/qctl/hold"; : > "$T/qreq"
env -u L1_FETCHED_REF -u L1_FETCHED_COMMIT -u L1_UPDATE_DIR HOME="$QH" L1_APPLICATIONS="$QS" L1_CODESIGN="$T/qbin/codesign" PATH="$T/qpath:$PATH" "${QV[@]}" \
  python3 -I -c 'import os, sys; os.setpgrp(); os.execv("/bin/bash", ["/bin/bash"] + sys.argv[1:])' "$QT/common/make-launcher-app.sh" > "$T/out" 2>&1 &
qp=$!; QPIDS="$qp"
for _ in $(seq 1 150); do [ -e "$T/qctl/held" ] && break; sleep 0.1; done
check "QT9 a run held at its copy: the image is attached, and its two folders are there" "$([ -e "$T/qctl/held" ] && echo held):$(mount | grep -c "$T/tmpdir/14unch3r-dl\..*/mnt "):$(ls -d "$QS"/.14unch3r-get.* 2> /dev/null | wc -l | tr -d ' ')" "held:1:1"
kill -TERM -- "-$qp" 2> /dev/null; wait "$qp" 2> /dev/null; QPIDS=""
for _ in $(seq 1 100); do [ -z "$(qleft)" ] && break; sleep 0.1; done
check "QT9 TERM to the whole group: nothing attached, no hidden folder, no download folder, nothing at the name" "$(qleft)|$(ls -A "$QS")" "|"

# QT20: --fetch, the first half alone
qnew; qrun --fetch
check "QT20 --fetch from a release: exit 4 and the copy" "$rc:$(qsame "$QS/14unch3r.app"):$(wc -c < "$T/qcalls" | tr -d ' ')" "4:same:0"
qnew; touch "$T/qctl/404"; qrun --fetch
check "QT20 ...the server answers 404: exit 5, its sentence, nothing built, xcrun never run" "$rc|$(qlines)|$(ls -A "$QH")$(ls -A "$QS")|$(wc -c < "$T/qcalls" | tr -d ' ')|$(grep -vc '^14unch3r (signed): ' "$T/out")" \
  "5|$FETCHING|14unch3r (signed): The release v0.9.0 has no 14unch3r.dmg (GitHub answered 404).|||0|0"
qnew; QV=(A=1); qrun --fetch
check "QT20 ...from a checkout: exit 5, its sentence, no request" "$rc|$(qlines)|$(qasked)|$(wc -c < "$T/qcalls" | tr -d ' ')" "5|14unch3r (signed): this tree was not fetched from a release, so no signed copy is fetched|||0"
qnew; chmod 555 "$QS"; fake "$QH/Applications/14unch3r.app" local.1launcher.window; was="$(snap "$QH/Applications")"; qrun --fetch
check "QT20 ...a built copy in ~/Applications and a folder that cannot be written to: exit 5, that line once, no request, the copy as it was" \
  "$rc|$(qlines)|$(qasked)|$(wc -c < "$T/qcalls" | tr -d ' ')|$([ "$(snap "$QH/Applications")" = "$was" ] && echo untouched)" "5|$QD8LINE|||0|untouched"
chmod 755 "$QS"
qnew; qrun --fetch --dest "$T/q$qn/other"
check "QT20 ...with --dest beside it: exit 2, nothing made, no request" "$rc|$(said '^--fetch goes with no other option$')|$([ -e "$T/q$qn/other" ] && echo made)|$(qasked)|$(wc -c < "$T/qcalls" | tr -d ' ')" "2|1|||0"
qnew; qapp "$QS" 0.8.0; qrun --fetch
check "QT20 ...a signed copy is there already: exit 4, no request" "$rc|$(qasked)|$(wc -c < "$T/qcalls" | tr -d ' ')" "4||0"

# QT21: a tree without the fetch, or without the update's rules
qtree "$T/qt3"; rm "$T/qt3/common/signed-get.sh"; qtree "$T/qt4"; rm "$T/qt4/common/updates.sh"
qnew; QTREE="$T/qt3"; qrun
check "QT21 common/signed-get.sh is not in the tree: built as before, and nothing of a missing file is printed" "$(qtoday)" "$AS_TODAY"
qnew; QTREE="$T/qt4"; qrun
check "QT21 common/updates.sh is not: the same" "$(qtoday)" "$AS_TODAY"
qnew; QTREE="$T/qt3"; qrun --fetch
check "QT21 ...and --fetch says which file" "$rc|$(qlines)" "5|14unch3r (signed): common/signed-get.sh is not in this tree, so no signed copy is fetched|"

case "${MUTANT:-0}:${PART:-}" in 29:*|3[0-9]:*|4[0-6]:*|*:fetch) echo "$fails failure(s)"; [ "$fails" = 0 ]; exit ;; esac   # a mutant of this part, and PART=fetch, end here

# --- built from nothing
D="$T/apps"; mkdir -p "$D"; A="$D/14unch3r.app"
rc=$(mk "$D")
check "the app is built" "$rc:$([ -x "$A/Contents/MacOS/launcher-window" ] && echo program)" "0:program"
check "  ...its identifier, program, name and display name" "$(px CFBundleIdentifier "$A"):$(px CFBundleExecutable "$A"):$(px CFBundleName "$A"):$(px CFBundleDisplayName "$A")" \
  "local.1launcher.window:launcher-window:14unch3r:14unch3r"
check "  ...its three other names for Spotlight, and no fourth" "$(px CFBundleAlternateNames.0 "$A")|$(px CFBundleAlternateNames.1 "$A")|$(px CFBundleAlternateNames.2 "$A")|$(px CFBundleAlternateNames.3 "$A")" \
  "1launcher|launcher|game launcher|"
check "  ...its plist lints, and its table of games is the repo's" "$(plutil -lint "$A/Contents/Info.plist" >/dev/null 2>&1 && echo lint):$(cmp -s "$A/Contents/Resources/games.tsv" "$T/repo/common/games.tsv" && echo same)" "lint:same"
check "  ...and no build folder is left beside it" "$(leftover "$D")" 0

# --- the program inside the app: where it looks, and what it finds there
check "--folders from inside the app: that HOME's Applications, then the app's own folder" \
  "$(HOME="$T/home" "$A/Contents/MacOS/launcher-window" --folders | tr '\n' '|')" "$T/home/Applications|$(cd "$D" && pwd -P)|"
mkdir -p "$T/home2/Applications"; rc=$(HOME="$T/home2" mk "$T/home2/Applications")
check "--folders when the app is in that HOME's Applications: one line" \
  "$rc:$(HOME="$T/home2" "$T/home2/Applications/14unch3r.app/Contents/MacOS/launcher-window" --folders | tr '\n' '|')" "0:$T/home2/Applications|"
mkdir -p "$D/Fixture.app/Contents"
printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>L1Role</key><string>game</string><key>L1SteamAppID</key><integer>3215050</integer><key>CFBundleDisplayName</key><string>Fixture Game</string></dict></plist>\n' > "$D/Fixture.app/Contents/Info.plist"
check "--list given the app's folder: the fixture game beside it, and not the app itself" \
  "$("$A/Contents/MacOS/launcher-window" --list "$D" | tr '\t' '|')" "game|3215050|unknown|Fixture Game|$D/Fixture.app"

# --- built again over its own older app
echo old > "$A/Contents/Resources/old-file"
rc=$(mk "$D")
check "built again over its own app: exit 0, the old app's extra file gone" "$rc:$([ -e "$A/Contents/Resources/old-file" ] && echo old)" "0:"
check "  ...no app inside the app, and no build folder left" "$([ -e "$A/14unch3r.app" ] && echo nested):$(leftover "$D")" ":0"

# --- skipped: nothing is changed and nothing is left, exit 3
before=$(snap "$D")
mkdir -p "$T/noswift"; printf '#!/bin/bash\nexit 1\n' > "$T/noswift/xcrun"; chmod +x "$T/noswift/xcrun"
check "no swiftc: exit 3, the reason said, the older app and its folder as they were" \
  "$(XPATH="$T/noswift" mk "$D"):$(said 'window: skipped (swiftc is missing'):$(snap "$D")" "3:1:$before"
check "no source: the same" "$(L1_WINDOW_SRC="$T/absent.swift" mk "$D"):$(said 'window: skipped (common/launcher-window.swift is missing'):$(snap "$D")" "3:1:$before"
echo 'this is not Swift' > "$T/bad.swift"
check "a source that does not compile: the same" "$(L1_WINDOW_SRC="$T/bad.swift" mk "$D"):$(said 'window: skipped (the compile failed'):$(snap "$D")" "3:1:$before"

# --- refused: exit 1, both lines said, the bundle untouched
refused() {   # <case> <dest>
  local b="$2/14unch3r.app" s rc
  s=$(snap "$b"); rc=$(mk "$2")
  check "$1: refused with exit 1, both lines said, untouched" \
    "$rc:$(said "^ERROR: $b exists and was not built by this script; nothing removed$")$(said '^If it is a leftover of this script, move it to the Trash and run this again.$'):$(snap "$b")" "1:11:$s"
}
fake "$T/r1/14unch3r.app" local.1launcher.window wrapper; refused "a wrapper-shaped bundle with this app's identifier" "$T/r1"
fake "$T/r2/14unch3r.app" local.someone.else;            refused "a bundle with another identifier" "$T/r2"
mkdir -p "$T/r3"; ln -s "$A" "$T/r3/14unch3r.app";       refused "a symlink to an app of this builder's" "$T/r3"
check "  ...it is still a symlink" "$([ -L "$T/r3/14unch3r.app" ] && echo link)" link

# --- names, checked before anything is touched: exit 2, nothing written
mkdir -p "$T/names"
for n in 'a/b' '-x' '.x'; do
  check "--name '$n': exit 2, nothing written" "$(mk "$T/names" --name "$n"):$(ls -A "$T/names" | wc -l | tr -d ' ')" "2:0"
done
check "--name with no value: exit 2" "$(mk "$T/names" --name ''):$(said '^--name needs a value$')" "2:1"

# --- no table of games in the checkout: built, and said
mkdir -p "$T/nogames/common"; cp "$BUILDER" "$SRC" "$T/nogames/common/"
rc=$(HOME="$T/home" /bin/bash "$T/nogames/common/make-launcher-app.sh" --dest "$T/ng" > "$T/out" 2>&1; echo $?)
check "no common/games.tsv: built, said, and the app holds no table" "$rc:$(said 'common/games.tsv is missing'):$([ -e "$T/ng/14unch3r.app/Contents/Resources/games.tsv" ] && echo table)" "0:1:"

# --- the icon (B6)
check "the icon is in the app, and its plist names it" "$([ -s "$A/Contents/Resources/14unch3r.icns" ] && echo icns):$(px CFBundleIconFile "$A")" "icns:14unch3r.icns"
"$A/Contents/MacOS/launcher-window" --icon "$T/icon.png"
check "  ...drawn at exactly 1024 by 1024 pixels" "$(sips -g pixelWidth -g pixelHeight "$T/icon.png" 2>/dev/null | awk '/pixel/ { printf "%s ", $2 }')" "1024 1024 "
mkdir -p "$T/noicon"; printf '#!/bin/bash\nexit 1\n' > "$T/noicon/iconutil"; chmod +x "$T/noicon/iconutil"
rc=$(XPATH="$T/noicon" mk "$T/ni")
check "iconutil fails: the app is built, its plist names no icon, and it says so" "$rc:$(px CFBundleIconFile "$T/ni/14unch3r.app"):$(said '^    icon:     skipped')" "0::1"

# --- the small form (docs/plans/launcher-window-look.md, 2.6, W13): the three files of 16 and 32 pixels from it,
# the other seven from the full drawing; and all ten from the full one when the small one cannot be drawn
mkdir -p "$T/rec"
printf '#!/bin/bash\nprintf "%%s\\n" "$*" >> "%s"\nexec /usr/bin/sips "$@"\n' "$T/sips.log" > "$T/rec/sips"; chmod +x "$T/rec/sips"
sources() {   # each iconset file and the drawing it was scaled from, sorted: icon_16x16.png<icon-small.png ...
  awk '/\.iconset\// { n = split($4, a, "/"); m = split($6, b, "/"); print b[m] "<" a[n] }' "$T/sips.log" | sort | tr '\n' ' '
}
: > "$T/sips.log"; rc=$(XPATH="$T/rec" mk "$T/sm")
check "the files of 16 and 32 pixels come from the small form, the other seven from the full one" "$rc:$(sources)" \
  "0:icon_128x128.png<icon.png icon_128x128@2x.png<icon.png icon_16x16.png<icon-small.png icon_16x16@2x.png<icon-small.png icon_256x256.png<icon.png icon_256x256@2x.png<icon.png icon_32x32.png<icon-small.png icon_32x32@2x.png<icon.png icon_512x512.png<icon.png icon_512x512@2x.png<icon.png "
mkdir -p "$T/nosmall/common"; cp "$BUILDER" "$T/repo/common/games.tsv" "$T/nosmall/common/"
sed 's|if !drawIcon(to: absolute(rest\[0\]), small: rest.count == 2) {|if rest.count == 2 \|\| !drawIcon(to: absolute(rest[0]), small: false) {|' "$SRC" > "$T/nosmall/common/launcher-window.swift"
grep -q 'if rest.count == 2 || !drawIcon' "$T/nosmall/common/launcher-window.swift" || { echo "REFUSED: the program that cannot draw the small form was not made"; exit 2; }
: > "$T/sips.log"; rc=$(HOME="$T/home" PATH="$T/rec:$PATH" /bin/bash "$T/nosmall/common/make-launcher-app.sh" --dest "$T/ns" > "$T/out" 2>&1; echo $?)
check "the small form cannot be drawn: all ten from the full one, and the icon is still packed" \
  "$rc:$(sources | tr ' ' '\n' | grep -c '<icon.png$'):$(px CFBundleIconFile "$T/ns/14unch3r.app")" "0:10:14unch3r.icns"

# --- the update tool's folder (docs/plans/built-in-update.md, 3.3 and 3.5; UT8). The builder reads the folder from
# common/paths.sh beside it, so these builds come from a scratch common/ that holds it; the tool is an empty stub,
# and nothing calls it: --update-tool only says where the window would look.
# where paths.sh puts the folder under a home with nothing set: taken from paths.sh, never spelled here
# (common/test-paths.sh, LT14, lists the files that may spell a root)
UPD3="$(env -u L1_DATA_ROOT -u L1_WORK_ROOT -u L1_UPDATE_DIR HOME="$T/home3" bash "$HERE/paths.sh" 2>/dev/null | sed -n 's/^L1_UPDATE_DIR=//p')"
case "$UPD3" in "$T/home3/"*/_update) ;; *) echo "REFUSED: paths.sh gave no update folder under the scratch home"; exit 2 ;; esac
mkdir -p "$T/upd/common" "$T/u1" "$T/u2" "$T/u3" "$T/u4" "$UPD3"
cp "$BUILDER" "$SRC" "$T/repo/common/games.tsv" "$HERE/paths.sh" "$T/upd/common/"
printf '#!/bin/bash\nexit 0\n' > "$T/u1/updates.sh"
cp "$T/u1/updates.sh" "$T/u4/updates.sh"; cp "$T/u1/updates.sh" "$UPD3/updates.sh"
ln -s "$T/u1/updates.sh" "$T/u3/updates.sh"
mku() {   # <update folder or -> <dest> [<home>]: a build with L1_UPDATE_DIR at the folder (-: not set); echoes the exit code
  if [ "$1" = - ]; then
    env -u L1_UPDATE_DIR HOME="${3:-$T/home}" /bin/bash "$T/upd/common/make-launcher-app.sh" --dest "$2" > "$T/out" 2>&1
  else
    HOME="${3:-$T/home}" L1_UPDATE_DIR="$1" /bin/bash "$T/upd/common/make-launcher-app.sh" --dest "$2" > "$T/out" 2>&1
  fi
  echo $?
}
ut() { local a="$1"; shift; "$a/14unch3r.app/Contents/MacOS/launcher-window" --update-tool ${1+"$@"} 2>&1; }
rc=$(mku "$T/u1" "$T/k1")
check "the update tool is deployed: L1UpdateDir holds its folder, the plist lints, and --update-tool from inside the app prints the tool" \
  "$rc:$(px L1UpdateDir "$T/k1/14unch3r.app"):$(plutil -lint "$T/k1/14unch3r.app/Contents/Info.plist" >/dev/null 2>&1 && echo lint):$(ut "$T/k1")" "0:$T/u1:lint:$T/u1/updates.sh"
rc=$(mku "$T/u2" "$T/k2")
check "the tool is absent at the build: built, no key, and --update-tool prints -" "$rc:$(px L1UpdateDir "$T/k2/14unch3r.app"):$(ut "$T/k2")" "0::-"
cp "$T/u1/updates.sh" "$T/u2/updates.sh"
check "  ...deployed after that build: still -, until the window is built again" "$(ut "$T/k2")" "-"
rc=$(mku "$T/u3" "$T/k3")
check "the tool is a link: no key, and -" "$rc:$(px L1UpdateDir "$T/k3/14unch3r.app"):$(ut "$T/k3")" "0::-"
rc=$(mku - "$T/k4" "$T/home3")
check "L1_UPDATE_DIR not set: the folder is the one paths.sh gives, under that HOME, and its space survives" \
  "$rc:$(px L1UpdateDir "$T/k4/14unch3r.app"):$(ut "$T/k4")" \
  "0:$UPD3:$UPD3/updates.sh"
check "--update-dir wins over the key; a relative one, and one that holds a link, give -" \
  "$(ut "$T/k1" --update-dir "$T/u4")|$(cd "$T" && ut "$T/k1" --update-dir u4)|$(ut "$T/k1" --update-dir "$T/u3")" "$T/u4/updates.sh|-|-"
mv "$T/u1/updates.sh" "$T/u1/gone.sh"
check "the key names a folder whose tool is gone: -" "$(px L1UpdateDir "$T/k1/14unch3r.app"):$(ut "$T/k1")" "$T/u1:-"
check "no paths.sh beside the builder, as in every build further up: no key, and -" "$(px L1UpdateDir "$A"):$(ut "$D")" ":-"

# --- LFT12 (docs/plans/launcher-first-install.md, 3.4): the real parts joined. The launcher's real installer, the
# real builder and the window it builds, in a scratch home. Only xcode-select, sw_vers and open are stubs: the
# compiler is this Mac's. Run with L1_FETCHED_REF=release, so that the Mac is not manual. Without this case a
# window that was installed from nothing and cannot find its tool would pass every other test.
J="$T/join"; JH="$T/jhome"; mkdir -p "$J/common" "$JH" "$T/jbin"
cp "$BUILDER" "$SRC" "$HERE/games.tsv" "$HERE/paths.sh" "$HERE/updates.sh" "$HERE/tools.sh" "$HERE/signed-app.sh" "$HERE/signed-get.sh" "$J/common/"
cp "$INSTALLER" "$J/common/install-launcher.sh"
printf '%s\n' '# Changelog' '' '## Unreleased' '' '## v0.4.2 (2026-11-24)' '' 'Words.' > "$J/CHANGELOG.md"
printf '#!/bin/bash\ncase "$1" in -p) echo /Library/Developer/CommandLineTools ;; *) echo "XS $*" >> "%s/jcalls"; exit 1 ;; esac\n' "$T" > "$T/jbin/xcode-select"
printf '#!/bin/bash\necho 27.2.1\n' > "$T/jbin/sw_vers"
printf '#!/bin/bash\necho "OPEN $*" >> "%s/jcalls"\n' "$T" > "$T/jbin/open"
chmod +x "$T/jbin"/*; : > "$T/jcalls"
JU="$(env -u L1_DATA_ROOT -u L1_WORK_ROOT -u L1_UPDATE_DIR HOME="$JH" bash "$HERE/paths.sh" 2>/dev/null | sed -n 's/^L1_UPDATE_DIR=//p')"; JA="$JH/Applications/14unch3r.app"
rc=$(env -u L1_UPDATE_DIR -u L1_UPDATE -u L1_DATA_ROOT -u L1_FETCHED_COMMIT HOME="$JH" PATH="$T/jbin:$PATH" L1_FETCHED_REF=release /bin/bash "$J/common/install-launcher.sh" > "$T/jout" 2>&1; echo $?)
check "LFT12 the launcher's installer with the real builder: exit 0, the app built in the scratch home, open called once with it, Apple not asked" \
  "$rc:$([ -x "$JA/Contents/MacOS/launcher-window" ] && echo built):$(grep -c "^OPEN $JA\$" "$T/jcalls"):$(grep -c '^XS ' "$T/jcalls")" "0:built:1:0"
check "LFT12 ...the built app's L1UpdateDir is the scratch record's folder, and --update-tool from inside it prints the deployed tool" \
  "$(px L1UpdateDir "$JA"):$(HOME="$JH" "$JA/Contents/MacOS/launcher-window" --update-tool 2>&1)" "$JU:$JU/updates.sh"
check "LFT12 ...its Info.plist gives the minimum macOS as 14.0, and lints" "$(px LSMinimumSystemVersion "$JA"):$(plutil -lint "$JA/Contents/Info.plist" >/dev/null 2>&1 && echo lint)" "14.0:lint"
check "LFT12 ...the launcher's stamp follows release, and the deployed tool says unknown: the Mac is not manual" \
  "$(cut -f1,2 "$JU/launcher" 2>/dev/null):$(HOME="$JH" bash "$JU/updates.sh" | cut -f1,2)" "release	v0.4.2:unknown	v0.4.2"
# LFT12's listing case (LF5a): the window that was installed from nothing lists the games of its own bundle's table
JT="$JA/Contents/Resources/games.tsv"; JW="$JA/Contents/MacOS/launcher-window"
check "LFT12 the built window, asked with its bundle's table and the scratch Applications: one offer row for each row of the tree's table, each not-set-up" \
  "$(HOME="$JH" "$JW" --list --games "$JT" "$JH/Applications" 2>&1 | awk -F'\t' '$1 == "offer" && $3 == "not-set-up" { n++ } END { print n + 0 }'):$(HOME="$JH" "$JW" --list --games "$JT" "$JH/Applications" 2>&1 | grep -c .)" \
  "$(grep -vc '^#' "$HERE/games.tsv"):$(grep -vc '^#' "$HERE/games.tsv")"
check "LFT12 ...and --grid gives each of those tiles a line that ends with its letters" \
  "$(HOME="$JH" "$JW" --grid --games "$JT" - "$JH/Applications" 2>&1 | awk -F'\t' '$1 == "tile" { printf "%s ", $15 }')" "icon=initials:CS icon=initials:SM icon=initials:ST "
# LFT12's last case (LF5b): the window that was installed from nothing can install. Its own tool, at the record's
# folder its builder wrote into it, says unknown, so a click on a game asks.
check "LFT12 the built window, with its own table and its own record's folder: a click on the first tile gives ask-install, and its words say that a click installs" \
  "$(HOME="$JH" "$JW" --act start --games "$JT" --update-dir "$JU" - "$JH/Applications" 2>&1 | cut -f2):$(HOME="$JH" "$JW" --grid --games "$JT" --update-dir "$JU" - "$JH/Applications" 2>&1 | awk -F'\t' '$1 == "tile" { print $14 }' | sort -u)" \
  "ask-install:Not set up. Click to install."

# --- QT11 and QT11e (docs/plans/launcher-in-applications.md, 3.4): the real parts joined, from a release, on a Mac
# without Apple's tools (xcode-select answers no). The launcher's real installer runs the real builder, whose fetch
# asks the local server: the signed copy comes into $L1_APPLICATIONS, and neither Apple's box nor a compiler is run.
QJ="$T/qj"; qtree "$QJ"; cp "$INSTALLER" "$QJ/common/install-launcher.sh"; cp "$HERE/paths.sh" "$HERE/tools.sh" "$QJ/common/"
mkdir -p "$T/qjbin"
printf '#!/bin/bash\necho "XS $*" >> "%s/qjcalls"\nexit 1\n' "$T" > "$T/qjbin/xcode-select"
printf '#!/bin/bash\necho 27.2.1\n' > "$T/qjbin/sw_vers"
printf '#!/bin/bash\necho "OPEN $*" >> "%s/qjcalls"\n' "$T" > "$T/qjbin/open"
chmod +x "$T/qjbin"/*
[ "$(PATH="$T/qjbin:$PATH" command -v open)" = "$T/qjbin/open" ] || { echo "REFUSED: this part runs only with its stand-in for open first on PATH"; exit 2; }
qjlock() {   # held or none: the install's lock in the case's record folder, which common/paths.sh names
  local ud; ud="$(env -u L1_DATA_ROOT -u L1_WORK_ROOT -u L1_UPDATE_DIR HOME="$QH" bash "$HERE/paths.sh" 2>/dev/null | sed -n 's/^L1_UPDATE_DIR=//p')"
  [ -n "$ud" ] || { echo unknown; return; }
  if [ -e "$ud/installing" ] || [ -L "$ud/installing" ]; then echo held; else echo none; fi
}
qjenv() { env -u L1_UPDATE_DIR -u L1_UPDATE -u L1_DATA_ROOT -u L1_WORK_ROOT HOME="$QH" L1_APPLICATIONS="$QS" L1_CODESIGN="$T/qbin/codesign" PATH="$T/qjbin:$T/qpath:$PATH" "${QV[@]}" "$@"; }
qnew; : > "$T/qjcalls"; : > "$T/qreq"; : > "$T/qcalls"
rc=$(qjenv /bin/bash "$QJ/common/install-launcher.sh" > "$T/out" 2>&1; echo $?)
check "QT11 the launcher's real installer with the real builder, from a release, without Apple's tools: exit 0, the signed copy is in \$L1_APPLICATIONS and is opened once" \
  "$rc:$(qsame "$QS/14unch3r.app"):$(grep -c "^OPEN $QS/14unch3r.app\$" "$T/qjcalls"):$(grep -c '^OPEN ' "$T/qjcalls")" "0:same:1:1"
check "QT11 ...Apple's tools were never asked about, no compiler ran, nothing was built in the home's folder, and the install's lock is gone" \
  "$(grep -c '^XS ' "$T/qjcalls"):$(wc -c < "$T/qcalls" | tr -d ' '):$(qis "$QH/Applications/14unch3r.app"):$(qjlock)" "0:0:absent:none"
check "QT11 ...its last line says where the signed copy is" "$(tail -n 1 "$T/out")" "Done. The signed 14unch3r is at $QS/14unch3r.app: choose a game in it. You can close this window."
# QT11e: the installer's whole process group is ended while its builder holds the image attached
qnew; touch "$T/qctl/hold"; : > "$T/qjcalls"; : > "$T/qreq"
# started by env itself, not through qjenv: a function in the background runs in a subshell, and $! would be that
# subshell's number, not the number of the group the signal is for
env -u L1_UPDATE_DIR -u L1_UPDATE -u L1_DATA_ROOT -u L1_WORK_ROOT HOME="$QH" L1_APPLICATIONS="$QS" L1_CODESIGN="$T/qbin/codesign" PATH="$T/qjbin:$T/qpath:$PATH" "${QV[@]}" \
  python3 -I -c 'import os, sys; os.setpgrp(); os.execv("/bin/bash", ["/bin/bash"] + sys.argv[1:])' "$QJ/common/install-launcher.sh" > "$T/out" 2>&1 &
qp=$!; QPIDS="$qp"
for _ in $(seq 1 150); do [ -e "$T/qctl/held" ] && break; sleep 0.1; done
check "QT11e the installer held at its fetch's copy: the image is attached, and the install's lock is held" \
  "$([ -e "$T/qctl/held" ] && echo held):$(mount | grep -c "$T/tmpdir/14unch3r-dl\..*/mnt "):$(qjlock)" "held:1:held"
kill -TERM -- "-$qp" 2> /dev/null; wait "$qp" 2> /dev/null; qrc=$?; QPIDS=""
for _ in $(seq 1 100); do [ -z "$(qleft)" ] && break; sleep 0.1; done
check "QT11e TERM to the installer's whole group: exit 143, the lock gone, nothing attached, nothing at the name, nothing opened" \
  "$qrc:$(qjlock):$(qleft)|$(ls -A "$QS"):$(grep -c '^OPEN ' "$T/qjcalls")" "143:none:|:0"

# --- ST10 (docs/plans/signed-app.md, 3.1): the app that is then signed, from a scratch common/ of its own. Nothing
# here is signed with a certificate: an ad hoc signature needs none.
R="$T/rel"; RB="$R/common/make-launcher-app.sh"; mkdir -p "$R/common" "$T/rhome/Applications" "$T/sysapps"; C40=0123456789abcdef0123456789abcdef01234567
for f in games.tsv paths.sh updates.sh signed-app.sh; do cp "$HERE/$f" "$R/common/"; done; cp "$BUILDER" "$SRC" "$R/common/"
mkr() { env -u L1_SIGN_TEAM -u L1_UPDATE_DIR HOME="$T/rhome" L1_APPLICATIONS="$T/sysapps" PATH="${XPATH:+$XPATH:}$PATH" "${RV[@]}" /bin/bash "$RB" "$@" > "$T/out" 2>&1; echo $?; }
RV=(L1_PROBE_PORT=8123)
UPR="$(env -u L1_DATA_ROOT -u L1_WORK_ROOT -u L1_UPDATE_DIR HOME="$T/rhome" bash "$HERE/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"
case "$UPR" in "$T/rhome/"*) mkdir -p "$UPR"; cp "$HERE/updates.sh" "$UPR/" ;; *) echo "REFUSED: paths.sh gave no update folder under the scratch home"; exit 2 ;; esac
rc=$(mkr --release v0.5.0 $C40 --dest "$T/rel5"); RA="$T/rel5/14unch3r.app"; RX="$RA/Contents/MacOS/launcher-window"
check "ST10 --release: built, for Apple silicon alone and macOS 14.0" "$rc:$(lipo -archs "$RX"):$(vtool -show-build "$RX" | awk '$1 == "minos" { print $2 }')" "0:arm64:14.0"
check "ST10 ...its version, without a v, its commit, and why it may ask about the Desktop" \
  "$(px CFBundleShortVersionString "$RA"):$(px CFBundleVersion "$RA"):$(px L1Commit "$RA"):$(px NSDesktopFolderUsageDescription "$RA" | grep -c shortcut):$(px LSMinimumSystemVersion "$RA")" "0.5.0:0.5.0:$C40:1:14.0"
check "ST10 ...the table, the icon and the update tool are in it, and nothing else" \
  "$(cmp -s "$RA/Contents/Resources/games.tsv" "$HERE/games.tsv" && echo same):$(cmp -s "$RA/Contents/Resources/updates.sh" "$HERE/updates.sh" && echo same):$(ls -A "$RA/Contents/Resources" | tr '\n' ' ')" "same:same:14unch3r.icns games.tsv updates.sh "
keys() { ( . "$R/common/signed-app.sh"; l1s_keys "$L1S_TEAM" | sed -n "$1p" ); }   # the file's team, never printed
check "ST10 ...no L1UpdateDir, though the tool is deployed on this Mac; the two texts of the file's team; a release has no probe's port" \
  "$(mkr --release v0.5.0 $C40 --dest "$T/rel5"):$(px L1UpdateDir "$RA"):$([ -n "$(keys 1)" ] && [ "$(px L1Requirement "$RA")" = "$(keys 1)" ] && echo app):$([ -n "$(keys 2)" ] && [ "$(px L1ImageRequirement "$RA")" = "$(keys 2)" ] && echo image):$(px L1ProbePort "$RA")" "0::app:image:"
cp "$R/common/signed-app.sh" "$T/signed-app.sh.kept"; sed -i '' 's/^L1S_TEAM=.*/L1S_TEAM=""/' "$R/common/signed-app.sh"
check "ST10 ...with the team taken out of the file, and none given, no requirement is written" \
  "$(mkr --release v0.5.0 $C40 --dest "$T/rel5u"):$(px L1Requirement "$T/rel5u/14unch3r.app"):$(px L1ImageRequirement "$T/rel5u/14unch3r.app")" "0::"
mv "$T/signed-app.sh.kept" "$R/common/signed-app.sh"
check "ST10 ...a release's program has nothing of a probe: no local address, and --probe-swap and --probe-update are no modes of it" \
  "$(grep -ac '127\.0\.0\.1' "$RX"):$("$RX" --probe-swap /a /b > /dev/null 2>&1; echo $?):$("$RX" --probe-update v0.5.1 > /dev/null 2>&1; echo $?)" "0:2:2"
RV=(L1_SIGN_TEAM=ABCDE12345); mkr --release v0.5.0 $C40 --dest "$T/relt" > /dev/null
check "ST10 the team the signing tool names is in both requirements, the app's with notarized" \
  "$(px L1Requirement "$T/relt/14unch3r.app" | grep -c 'identifier "local.1launcher.window" .*"ABCDE12345" and notarized$'):$(px L1ImageRequirement "$T/relt/14unch3r.app" | grep -c 'identifier "local.1launcher.window.dmg" .*"ABCDE12345"$')" "1:1"
RV=(L1_SIGN_TEAM=no)
check "ST10 a team that is none: exit 1" "$(mkr --release v0.5.0 $C40 --dest "$T/relx"):$([ -e "$T/relx" ] && echo made)" "1:"
RV=(A=1); before="$(ls -A "$T/rhome/Applications" "$T/sysapps")"; ln -s "$T/rhome/Applications" "$T/rlink"
for a in "0.5.0 $C40 --dest $T/relx" "v0.5 $C40 --dest $T/relx" "v0.5.0 abc --dest $T/relx" "v0.5.0 $C40" "v0.5.0" "v0.5.0 $C40 --dest $T/relx --name other" \
         "v0.5.0 $C40 --dest $T/rhome/Applications" "v0.5.0 $C40 --dest $T/rlink" "v0.5.0 $C40 --dest $T/sysapps" "v0.5.0 $C40 --dest $T/sysapps/"; do
  check "ST10 refused, exit 2, nothing written: --release ${a//$T/}" "$(mkr --release $a):$([ -e "$T/relx" ] && echo made)" "2:"
done
check "ST10 ...no Applications folder was touched" "$(ls -A "$T/rhome/Applications" "$T/sysapps")" "$before"
check "ST10 no icon: exit 1, nothing left" "$(XPATH="$T/noicon" mkr --release v0.5.0 $C40 --dest "$T/reli"):$(said 'icon was not drawn'):$(ls -A "$T/reli")" "1:1:"
echo 'this is not Swift' > "$R/common/launcher-window.swift"
check "ST10 a compile that fails: exit 1, not a skip" "$(mkr --release v0.5.0 $C40 --dest "$T/reli"):$(said '^ERROR: the compile failed')" "1:1"
cp "$SRC" "$R/common/"; RV=(L1_WINDOW_SRC="$T/bad.swift")
check "ST10 the program comes from the same commit's file, whatever L1_WINDOW_SRC says" "$(mkr --release v0.5.0 $C40 --dest "$T/rel5")" 0

# --- ST5: such an app, really signed ad hoc, in a home with nothing in it. Its own update tool stands behind a
# recorder, which the bundle is signed again with: the tool's open is then a recorder too, and no Terminal opens.
SH="$(cd "$T" && pwd -P)/shome"; SA="$SH/Applications/14unch3r.app"; SX="$SA/Contents/MacOS/launcher-window"; mkdir -p "$SH/Applications"; cp -R "$RA" "$SA"
codesign --force --options runtime -s - "$SA" 2> /dev/null || { [ "$fails" = 0 ] || exit 1; echo "REFUSED: codesign could not sign a bundle ad hoc"; exit 2; }
sx() { env HOME="$SH" "$SX" "$@" 2>&1; }
SU="$(env -u L1_DATA_ROOT -u L1_WORK_ROOT -u L1_UPDATE_DIR HOME="$SH" bash "$HERE/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"
check "ST5 the signed app, with the hardened runtime: its version, no notice, the fixed folder, its own tool" \
  "$(codesign -dv "$SA" 2>&1 | grep -c 'flags=.*runtime'):$(sx --own)" "1:copy	signed	v0.5.0	-	$SU	$SA/Contents/Resources/updates.sh"
[ -f "$SA/Contents/Resources/updates.sh" ] || { check "ST5 the tool is there to be put behind the recorder" absent there; }
mv "$SA/Contents/Resources/updates.sh" "$SA/Contents/Resources/updates-real.sh" 2> /dev/null
printf '#!/bin/bash\ncp "${@: -1}" "%s/opened.command" 2>/dev/null; echo "OPEN $*" >> "%s/opened"\n' "$T" "$T" > "$T/openrec"
printf '#!/bin/bash\necho curl >> "%s/curled"; exit 7\n' "$T" > "$T/curlrec"; chmod +x "$T/openrec" "$T/curlrec"
printf '#!/bin/bash\nexport L1_OPEN="%s/openrec" L1_CURL="%s/curlrec" TMPDIR="%s"\nexec /bin/bash -p "${0%%/*}/updates-real.sh" "$@"\n' "$T" "$T" "$T" > "$SA/Contents/Resources/updates.sh"
codesign --force --options runtime -s - "$SA" 2> /dev/null
check "ST5 the record is made ready" "$(sx --own-ready):$([ -d "$SU/installed" ] && echo there)" "ready:there"
check "ST5 ...then a click on the first tile asks to install" "$(sx --act start --games "$SA/Contents/Resources/games.tsv" --update-dir "$SU" - "$SH/Applications" | cut -f2)" "ask-install"
check "ST5 ...and a yes opens one thing, a file for Terminal that names that game" \
  "$(sx --install-open --update-dir "$SU" 949230):$(wc -l < "$T/opened" | tr -d ' '):$(grep -q 949230 "$T/opened.command" && echo named)" "quit:1:named"
check "ST5 ...and the bundle is as it was signed" "$(codesign --verify --strict "$SA" 2>&1; echo $?)" 0

# --- the probe's own mode (3.5, steps 5 to 7), on ad hoc bundles and a text that names the identifier alone. The old
# copy goes away with the hidden folder: nothing of this test reaches the Trash.
RV=(L1_TEST_REQUIREMENT='identifier "local.1launcher.window"' L1_PROBE_PORT=8123); rc=$(mkr --release v0.0.2 $C40 --dest "$T/probe"); PA="$T/probe/14unch3r.app"
check "ST10 a probe's version: built, with its port, the text it was given, and the mode" "$rc:$(px L1ProbePort "$PA"):$(px L1Requirement "$PA"):$("$PA/Contents/MacOS/launcher-window" --probe-swap /absent /absent 2>&1 | tr '\t' ' ')" '0:8123:identifier "local.1launcher.window":failed requirement'
mkp() {   # <folder> <version>: that probe, as another version, signed ad hoc
  rm -rf "${1:?}"; mkdir -p "$1"; cp -R "$PA" "$1/"; plutil -replace CFBundleShortVersionString -string "$2" "$1/14unch3r.app/Contents/Info.plist"; codesign --force -s - "$1/14unch3r.app" 2> /dev/null
}
swapit() { "$T/inst/14unch3r.app/Contents/MacOS/launcher-window" --probe-swap "$1/14unch3r.app" "$T/inst/14unch3r.app" 2>&1 | tr '\t' ' '; }
ver() { px CFBundleShortVersionString "$T/inst/14unch3r.app"; }
mkp "$T/inst" 0.0.2; mkp "$T/new" 0.0.3
check "ST10 --probe-swap puts a newer copy in place of the running one, and leaves nothing beside it" "$(swapit "$T/new"):$(ver):$(ls -A "$T/inst" | tr '\n' ' ')" "swapped:0.0.3:14unch3r.app "
mkp "$T/new" 0.0.3; same="$(swapit "$T/new")"; mkp "$T/new" 0.0.2
check "ST10 ...the same version and an older one are refused" "$same:$(swapit "$T/new"):$(ver)" "failed version:failed version:0.0.3"
mkp "$T/new" 0.0.10; echo >> "$T/new/14unch3r.app/Contents/Resources/games.tsv"
check "ST10 ...so is one that was changed after it was signed" "$(swapit "$T/new"):$(ver):$(ls -A "$T/inst" | tr '\n' ' ')" "failed signature:0.0.3:14unch3r.app "
mkp "$T/new" 0.0.10; plutil -replace LSMinimumSystemVersion -string 99.0 "$T/new/14unch3r.app/Contents/Info.plist"; codesign --force -s - "$T/new/14unch3r.app" 2> /dev/null
check "ST10 ...and one for a macOS that is not out" "$(swapit "$T/new")" "failed macos"
mkp "$T/new" 0.0.10; plutil -replace L1Commit -string no "$T/new/14unch3r.app/Contents/Info.plist"; codesign --force -s - "$T/new/14unch3r.app" 2> /dev/null
check "ST10 ...and one with no commit" "$(swapit "$T/new")" "failed commit"
rm -rf "$T/new"; mkdir -p "$T/new"; ln -s "$PA" "$T/new/14unch3r.app"
check "ST10 ...and a link; 0.0.10 is newer than 0.0.3" "$(swapit "$T/new"):$(mkp "$T/new" 0.0.10; swapit "$T/new"):$(ver)" "failed new:swapped:0.0.10"

# --- ST11 (docs/plans/signed-app.md, 3.6): this Mac has the signed 14unch3r. The tree names a made-up team, and codesign
# is a stub that says yes to a bundle with a signature folder; common/test-signed-app.sh has the real program
sed 's/^L1S_TEAM=.*/L1S_TEAM="ABCDE12345"/' "$HERE/signed-app.sh" > "$R/common/signed-app.sh"; mkdir -p "$T/csbin"
printf '#!/bin/bash\nfor l; do :; done\n[ -d "$l/Contents/_CodeSignature" ]\n' > "$T/csbin/codesign"; chmod +x "$T/csbin/codesign"
RV=(L1_CODESIGN="$T/csbin/codesign")
mksigned() {   # <folder> <version without v>: a signed 14unch3r.app in it
  local c="$1/14unch3r.app/Contents"
  mkdir -p "$c/_CodeSignature" "$c/MacOS"
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' "<plist version=\"1.0\"><dict><key>CFBundleIdentifier</key><string>local.1launcher.window</string><key>CFBundleShortVersionString</key><string>$2</string><key>L1Commit</key><string>0123456789abcdef0123456789abcdef01234567</string></dict></plist>" > "$c/Info.plist"
}

rm -rf "$T/rhome/Applications"; mksigned "$T/sysapps" 0.5.0; was="$(snap "$T/sysapps")"
check "ST11 the signed copy in /Applications, no ~/Applications: exit 4, its place said, nothing made" \
  "$(mkr):$(said "^The signed 14unch3r is at $T/sysapps/14unch3r.app; nothing was built\$"):$([ -e "$T/rhome/Applications" ] && echo made):$(snap "$T/sysapps")" "4:1::$was"
mkdir -p "$T/rhome/Applications"
check "ST11 ...the usual place named by --dest, by its path, with a slash and through a link: the same, nothing made" \
  "$(mkr --dest "$T/rhome/Applications"):$(mkr --dest "$T/rhome/Applications/"):$(mkr --dest "$T/rlink"):$(ls -A "$T/rhome/Applications")" "4:4:4:"
check "ST11 ...another folder is built into, and so is a release: the next one can be made on a Mac that has one" \
  "$(mkr --dest "$T/d6"):$([ -x "$T/d6/14unch3r.app/Contents/MacOS/launcher-window" ] && echo built):$(mkr --release v0.5.1 $C40 --dest "$T/rel6"):$(px CFBundleShortVersionString "$T/rel6/14unch3r.app")" "0:built:0:0.5.1"
mksigned "$T/d7" 0.5.0; was="$(snap "$T/d7")"
check "ST11 ...but never over a signed copy, also not a release: exit 4, its place said, not a byte of it changed" \
  "$(mkr --dest "$T/d7"):$(said "^The signed 14unch3r is at $T/d7/14unch3r.app; nothing was built\$"):$(mkr --release v0.5.1 $C40 --dest "$T/d7"):$(snap "$T/d7")" "4:1:4:$was"
rm -rf "$T/sysapps/14unch3r.app"; mksigned "$T/rhome/Applications" 0.5.0; was="$(snap "$T/rhome/Applications")"
check "ST11 the signed copy in ~/Applications: exit 4, its place said, not a byte of it changed" \
  "$(mkr):$(said "^The signed 14unch3r is at $T/rhome/Applications/14unch3r.app; nothing was built\$"):$(snap "$T/rhome/Applications")" "4:1:$was"
rm -rf "$T/rhome/Applications/14unch3r.app/Contents/_CodeSignature"
check "ST11 one there that does not pass the test: built, as today" "$(mkr):$([ -x "$T/rhome/Applications/14unch3r.app/Contents/MacOS/launcher-window" ] && echo built)" "0:built"

echo "$fails failure(s)"
[ "$fails" = 0 ]
