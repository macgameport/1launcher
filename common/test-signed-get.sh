#!/bin/bash
# test-signed-get.sh -- common/signed-get.sh (docs/plans/launcher-in-applications.md, 3.1 and section 9): the fetch
# of the signed 14unch3r, against a server on 127.0.0.1 standing in for the release pages, real disk images, and a
# codesign (L1_CODESIGN) that takes an app for signed when the suite put a seal in it and answers by path where a
# case says so. Nothing outside the scratch folder is read or written but the tag v0.5.0 of this checkout (QT25):
# HOME and TMPDIR are folders in it, the file under test is a copy whose address and protocol are rewritten to
# the local server's, and whose mv, ditto, mktemp, id and sw_vers are stand-ins that do the real thing unless a
# case says otherwise. No host is reached.
#   bash common/test-signed-get.sh          exit 0 = every case passed
#   ROWS="QT1 QT19" bash ...                only those rows
#   MUTANT=<n> bash ...                     one change to the copy, and the rows it is aimed at; must exit 1
# QT1   1 the mv dropped   2 step 11's emptying made the removal of the app alone   3 step 11's detach dropped
# QT2   4 the image's signature not checked
# QT3   5 the version not compared   6 the commit not compared
# QT4   7 the mounted app not tested   8 the copy tested with l1s_check, not l1s_notarized
# QT5   9 step 2's look at the name dropped   10 its -L half dropped
# QT5b  11 the l1s_check of a taken name dropped
# QT5c  12 the inode test dropped
# QT5d  13 the test at the final path dropped
# QT8   14 the 200 test dropped   15 the test of curl's exit dropped
# QT14  16 the comparison of macOS versions dropped   17 made a comparison of text
# QT15  18 the real-folder test of the item dropped
# QT16  19 the sweep dropped   20 its link part dropped   21 the download folders' half dropped
#       22 its detach dropped   23 "all digits and above 1" dropped
# QT16b 24 the fourth part (a going run's mark) dropped, also QT19c   25 the owner part dropped
#       26 the test of mnt dropped
# QT17  27 the refusal of root dropped   28 the refusal of L1_CODESIGN alone dropped
#       29 the form of the tag and the commit not tested
# QT18  30 the address changed   31 the protocol changed   32 --proto dropped   33 --tlsv1.2 dropped
#       34 --max-redirs changed   35 --max-filesize changed
# QT19c 36 the mark taken through $( )   37 the mark made $$   38 the download folder not marked
# QT19b 39 step 10's look at the name dropped
# QT26  40 the folder not tested   41 "cannot be made" made return 1   42 "cannot be entered" made return 1
#       43 the mark's write not tested   48 "named by its full path" not tested
# QT27  44 the l1s_check half of l1s_compiled dropped
# QT7a  45 the commit not tested   46 the tree's version not asked for
#       47 the ref not tested: neither "release" nor the tag the tree is
# QT19 and QT25 have none: each holds a claim (two runs at once end well; v0.5.0's builder finds a placed copy).
# QT7a is this suite's own row for l1s_from_release; the plan's QT7 holds it through the builder.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/.." && pwd)"
for f in signed-get.sh signed-app.sh updates.sh check-release-move.sh; do
  [ -f "$HERE/$f" ] || { echo "REFUSED: common/$f not found"; exit 2; }
done
[ "$(id -u)" != 0 ] || { echo "REFUSED: this suite is not run as root"; exit 2; }
T="$(mktemp -d /tmp/signed-get-test.XXXX)"; T="$(cd "$T" && pwd -P)"
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
SERVER=""; PIDS=""
detach_all() { mount | sed -n "s|^/dev/[^ ]* on \\($T/.*\\) (.*\$|\\1|p" | while IFS= read -r m; do /usr/bin/hdiutil detach "$m" -force -quiet > /dev/null 2>&1; done; }
finish() {
  { [ -n "$SERVER" ] && kill "$SERVER"; for p in $PIDS; do kill "$p"; done; touch "$T/ctl/release"; wait; } 2> /dev/null
  detach_all; chmod -R u+rwx "$T" 2> /dev/null; rm -rf "$T"
}
trap finish EXIT
mkdir -p "$T/home" "$T/tmp" "$T/tree" "$T/bin" "$T/ctl" "$T/calls" "$T/srv" "$T/img" "$T/apps"
export HOME="$T/home" TMPDIR="$T/tmp" L1_CODESIGN="$T/bin/codesign"
unset L1_FETCHED_REF L1_FETCHED_COMMIT
cp "$HERE/signed-get.sh" "$T/get.sh"; cp "$HERE/updates.sh" "$HERE/signed-app.sh" "$T/tree/"
TEAM="$(sed -n 's/^L1S_TEAM="\([A-Z0-9]\{10\}\)"$/\1/p' "$HERE/signed-app.sh")"
[ -n "$TEAM" ] || { echo "REFUSED: no team is set in common/signed-app.sh"; exit 2; }
# the stand-ins are written into the copy by name, so each name is counted in the file as it is in the tree
counted() { [ "$(grep -cF -- "$1" "$HERE/signed-get.sh")" = "$2" ] || { echo "REFUSED: signed-get.sh has moved from under this suite ($1)"; exit 2; }; }
counted '/usr/bin/id -u' 1; counted '/usr/bin/sw_vers ' 1; counted '/usr/bin/mktemp -d "$F/' 1; counted '/bin/mv ' 3; counted '/usr/bin/ditto ' 1

mut() {   # <how> <text> ...: one edit of the copy, refused unless it applies to exactly one line
  python3 -I -c '
import sys
p, how, a = sys.argv[1], sys.argv[2], sys.argv[3:]
L = open(p).read().split("\n")
if how == "nth":       # <exact line> <which, from 1> <how many there are>: that one dropped
    i = [k for k, l in enumerate(L) if l == a[0]]; assert len(i) == int(a[2]); del L[i[int(a[1]) - 1]]
elif how == "drop":    # <start of the line>: that line dropped
    i = [k for k, l in enumerate(L) if l.startswith(a[0])]; assert len(i) == 1; del L[i[0]]
elif how == "set":     # <start of the line> <new line>
    i = [k for k, l in enumerate(L) if l.startswith(a[0])]; assert len(i) == 1; L[i[0]] = a[1]
elif how == "swap":    # <text> <new text>, in the one line that holds it, once
    i = [k for k, l in enumerate(L) if a[0] in l]; assert len(i) == 1 and L[i[0]].count(a[0]) == 1; L[i[0]] = L[i[0]].replace(a[0], a[1])
else: raise SystemExit(1)
open(p, "w").write("\n".join(L))
' "$T/get.sh" "$@" 2> /dev/null || { echo "REFUSED: mutant did not apply"; exit 2; }
}
ALL="QT18 QT1 QT2 QT3 QT4 QT5 QT5b QT5c QT5d QT8 QT14 QT15 QT16 QT16b QT17 QT19 QT19c QT19b QT26 QT27 QT7a QT25"
AIM=""
case "${MUTANT:-0}" in
  0) ;;
  1) AIM=QT1; mut drop '  /bin/mv ./14unch3r.app "$t" 2> /dev/null' ;;
  2) AIM=QT1; mut set '      /usr/bin/find -x . -mindepth 1 -delete' '      /bin/rm -rf ./14unch3r.app 2> /dev/null' ;;
  3) AIM=QT1; mut drop '    [ -n "$DL" ] && [ -d "$DL/mnt" ] && /usr/bin/hdiutil detach' ;;
  4) AIM=QT2; mut swap 'l1s_check_image "$DL/14unch3r.dmg" "$L1S_TEAM" ||' 'true ||' ;;
  5) AIM=QT3; mut swap '= "$tag" ] ||' '= "${v%%$'"'"'\t'"'"'*}" ] ||' ;;
  6) AIM=QT3; mut swap '= "$commit" ] ||' '= "${v#*$'"'"'\t'"'"'}" ] ||' ;;
  7) AIM=QT4; mut swap 'l1s_notarized "$DL/mnt/14unch3r.app" "$L1S_TEAM" ||' 'true ||' ;;
  8) AIM=QT4; mut swap 'l1s_notarized ./14unch3r.app "$L1S_TEAM" ||' 'l1s_check ./14unch3r.app "$L1S_TEAM" ||' ;;
  9) AIM=QT5; mut nth '  look' 1 2 ;;
  10) AIM=QT5; mut swap 'if [ -e "$t" ] || [ -L "$t" ]; then' 'if [ -e "$t" ]; then' ;;
  11) AIM=QT5b; mut drop '      if l1s_check "$t" "$L1S_TEAM"; then printf' ;;
  12) AIM=QT5c; mut swap ' && [ "$(/usr/bin/stat -f %i "$t" 2> /dev/null)" = "$INO" ]; then' '; then' ;;
  13) AIM=QT5d; mut set '    if l1s_check "$t" "$L1S_TEAM"; then printf' '    printf "%s\n" "$t"; exit 0' ;;
  14) AIM=QT8; mut swap '    0:200) ;;' '    0:200|0:404) ;;' ;;
  15) AIM=QT8; mut swap '  case "$rc:$code" in' '  case "0:$code" in' ;;
  16) AIM=QT14; mut swap '_l1s_num_le "$min" "$here" ||' 'true ||' ;;
  17) AIM=QT14; mut swap '_l1s_num_le "$min" "$here" ||' '[[ ! "$min" > "$here" ]] ||' ;;
  18) AIM=QT15; mut swap '{ [ -d "$DL/mnt/14unch3r.app" ] && [ ! -L "$DL/mnt/14unch3r.app" ]; } ||' 'true ||' ;;
  19) AIM=QT16; mut drop '  for d in "$F"/.14unch3r-get.*; do sweep'; mut drop '  for d in "$tmp"/14unch3r-dl.*; do sweep' ;;
  20) AIM=QT16; mut set '    { [ -d "$1" ] && [ ! -L "$1" ]; } || return 0' '    [ -d "$1" ] || return 0' ;;
  21) AIM=QT16; mut drop '  for d in "$tmp"/14unch3r-dl.*; do sweep' ;;
  22) AIM=QT16; mut drop '    if [ -d "$1/mnt" ] && [ ! -L "$1/mnt" ]; then /usr/bin/hdiutil detach' ;;
  23) AIM=QT16; mut drop '    { [[ "$n" =~ ^[0-9]{1,9}$ ]] && [ "$((10#$n))" -gt 1 ]; } || return 1'
      mut swap 'kill -0 "$((10#$n))"' 'kill -0 "$n"' ;;
  24) AIM="QT16b QT19c"; mut drop '    held "$1" && return 0' ;;
  25) AIM=QT16b; mut drop '    [ "$(/usr/bin/stat -f %u "$1" 2> /dev/null)" = "$me" ] || return 0' ;;
  26) AIM=QT16b; mut swap 'if [ -d "$1/mnt" ] && [ ! -L "$1/mnt" ]; then' 'if [ -e "$1/mnt" ]; then' ;;
  27) AIM=QT17; mut drop '  [ "$me" != 0 ] ||' ;;
  28) AIM=QT17; mut drop '  if [ -n "${L1_CODESIGN:-}" ] && [ -z "${L1_APPLICATIONS:-}" ]; then' ;;
  29) AIM=QT17; mut drop '  { [[ "$tag" =~ $_L1U_VER ]] && [[ "$commit" =~ $_L1U_COMMIT ]]; } ||' ;;
  30) AIM=QT18; mut swap 'IMAGES="https://github.com/macgameport/1launcher/releases/download"' 'IMAGES="https://github.com/macgameport/1launcher/releases/downloads"' ;;
  31) AIM=QT18; mut swap 'PROTO="=https"' 'PROTO="=http,https"' ;;
  32) AIM=QT18; mut swap ' --proto "$PROTO"' '' ;;
  33) AIM=QT18; mut swap ' --tlsv1.2' '' ;;
  34) AIM=QT18; mut swap '--max-redirs 5' '--max-redirs 50' ;;
  35) AIM=QT18; mut swap '--max-filesize 52428800' '--max-filesize 524288000' ;;
  36) AIM=QT19c; mut set '  { /bin/sh -c '"'"'echo $PPID'"'"' > ./pid; }' '  n="$(/bin/sh -c '"'"'echo $PPID'"'"')"; echo "$n" > ./pid' ;;
  37) AIM=QT19c; mut set '  { /bin/sh -c '"'"'echo $PPID'"'"' > ./pid; }' '  echo $$ > ./pid' ;;
  38) AIM=QT19c; mut drop '  /bin/cp ./pid "$DL/pid"' ;;
  39) AIM=QT19b; mut nth '  look' 2 2 ;;
  40) AIM=QT26; mut drop '  { [ -d "$F" ] && [ ! -L "$F" ]; } ||' ;;
  41) AIM=QT26; mut swap '2> /dev/null)" || { echo "$F cannot be written to."; exit 2; }' '2> /dev/null)" || { echo "$F cannot be written to."; exit 1; }' ;;
  42) AIM=QT26; mut swap '/bin/rmdir "$H" 2> /dev/null; echo "$F cannot be written to."; exit 2; }' '/bin/rmdir "$H" 2> /dev/null; echo "$F cannot be written to."; exit 1; }' ;;
  43) AIM=QT26; mut set '  { /bin/sh -c '"'"'echo $PPID'"'"' > ./pid; }' '  { /bin/sh -c '"'"'echo $PPID'"'"' > ./pid; } 2> /dev/null' ;;
  44) AIM=QT27; mut set '  ! l1s_check "$app" "$L1S_TEAM"' '  return 0' ;;
  45) AIM=QT7a; mut drop '  [[ "$commit" =~ $_L1U_COMMIT ]] || return 1' ;;
  46) AIM=QT7a; mut swap '/CHANGELOG.md")" || return 1' '/CHANGELOG.md")" || v=v0.9.0' ;;
  47) AIM=QT7a; mut drop '  { [ "$ref" = release ] || [ "$ref" = "$v" ]; } || return 1' ;;
  48) AIM=QT26; mut drop '  [ "${F#/}" != "$F" ] ||' ;;
  *) echo "REFUSED: no mutant $MUTANT"; exit 2 ;;
esac
ROWS="${ROWS:-${AIM:-$ALL}}"
fails=0
check() {   # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1"; printf '        got:  %s\n        want: %s\n' "$2" "$3"; fails=$((fails + 1)); fi
}
holds() {   # <name> <text> <part>: the text holds the part
  if printf '%s' "$2" | grep -qF -- "$3"; then echo "PASS  $1"; else echo "FAIL  $1"; printf '        got:  %s\n        want: ...%s...\n' "$2" "$3"; fails=$((fails + 1)); fi
}

# --- QT18: the pin, on the file itself before any rewrite; a suite that rewrites what it has not pinned tests nothing
QT18() {
  local g="$T/get.sh" k="$HERE/check-release-move.sh" line='IMAGES="https://github.com/macgameport/1launcher/releases/download" PROTO="=https"' fetch gate w o
  check "QT18 the address is the published one and the protocol https, on one line" "$(grep -cF -- "$line" "$g")" 1
  check "QT18 ...each assigned once" "$(grep -c 'IMAGES=' "$g") $(grep -c 'PROTO=' "$g") $(grep -c 'releases/download' "$g")" "1 1 1"
  fetch="$(grep -F '/usr/bin/curl ' "$g")"; check "QT18 one line fetches" "$(printf '%s\n' "$fetch" | grep -c .)" 1
  for w in '/usr/bin/curl -q -sS -L --proto "$PROTO" ' ' --tlsv1.2 ' ' --max-redirs 5 ' ' --max-filesize 52428800 '; do holds "QT18 the fetch line holds$w" "$fetch" "$w"; done
  check "QT18 ...and asks for the image of the tag at that address" "$(grep -cF -- '"$IMAGES/$tag/14unch3r.dmg"' "$g")" 1
  gate="$(grep -F '/usr/bin/curl ' "$k")"
  check "QT18 the gate holds the same address and protocol" "$(grep -cF -- "$line" "$k")" 1
  for w in '/usr/bin/curl -q -sS -L --proto "$PROTO" ' ' --max-redirs 5 ' ' --max-filesize 52428800 '; do holds "QT18 the gate's fetch line holds$w" "$gate" "$w"; done
  order() { local f="$1" n last=0 r=ok; shift; for w in "$@"; do n="$(grep -nF -- "$w" "$f" | head -1 | cut -d: -f1)"; { [ -n "$n" ] && [ "$n" -gt "$last" ]; } || r="out of order at: $w"; last="${n:-0}"; done; echo "$r"; }
  o="$(order "$g" 'l1s_check_image "$DL/14unch3r.dmg"' '/usr/bin/hdiutil attach ' 'l1s_notarized "$DL/mnt/14unch3r.app"' '= "$tag" ] ||' '= "$commit" ] ||')"
  check "QT18 the order: image's signature, attach, notarized, version, commit" "$o" ok
  o="$(order "$k" 'l1s_check_image "$DIR/14unch3r.dmg"' '/usr/bin/hdiutil attach ' 'l1s_notarized "$DIR/mnt/14unch3r.app"' '= "$TAG" ] ||' '= "$C" ] ||')"
  check "QT18 ...and the gate's is the same" "$o" ok
}
case " $ROWS " in *" QT18 "*) QT18; [ "$fails" = 0 ] || { echo; echo "$fails failure(s): the pin does not hold, nothing else was run"; exit 1; } ;; esac

# --- the stand-ins
cat > "$T/bin/codesign" <<STUB
#!/bin/bash
text="" path="" notary=0
for a in "\$@"; do case "\$a" in -R=*) text="\${a#-R=}" ;; --check-notarization) notary=1 ;; -*) ;; *) path="\$a" ;; esac; done
case "\$text" in *'subject.OU] = "$TEAM"'*) ;; *) exit 3 ;; esac
case "\$path" in
  *.dmg) [ -e "$T/ctl/image-bad" ] && exit 3; case "\$text" in *'"local.1launcher.window.dmg"'*) exit 0 ;; esac; exit 3 ;;
esac
[ -f "\$path/Contents/_CodeSignature/CodeResources" ] || exit 3
if [ "\$notary" = 1 ]; then
  case "\$text" in *' and notarized') ;; *) exit 3 ;; esac
  case "\$path" in
    */mnt/14unch3r.app) [ -e "$T/ctl/mounted-not-notarized" ] && exit 3 ;;
    ./14unch3r.app) [ -e "$T/ctl/copy-not-notarized" ] && exit 3 ;;
  esac
fi
[ -f "$T/ctl/final-bad" ] && [ "\$path" = "\$(cat "$T/ctl/final-bad")" ] && exit 3
exit 0
STUB
cat > "$T/bin/id" <<STUB
#!/bin/bash
if [ "\${1:-}" = -u ] && [ -f "$T/ctl/id" ]; then cat "$T/ctl/id"; exit 0; fi
exec /usr/bin/id "\$@"
STUB
cat > "$T/bin/sw_vers" <<STUB
#!/bin/bash
if [ -f "$T/ctl/macos" ]; then cat "$T/ctl/macos"; exit 0; fi
exec /usr/bin/sw_vers "\$@"
STUB
cat > "$T/bin/mktemp" <<STUB
#!/bin/bash
case "\${2:-}" in */.14unch3r-get.*)
  [ -e "$T/ctl/mktemp-fail" ] && exit 1
  if [ -f "$T/ctl/mktemp-mode" ]; then d="\$(/usr/bin/mktemp "\$@")" || exit 1; chmod "\$(cat "$T/ctl/mktemp-mode")" "\$d"; printf '%s\n' "\$d"; exit 0; fi ;;
esac
exec /usr/bin/mktemp "\$@"
STUB
cat > "$T/bin/mv" <<STUB
#!/bin/bash
echo "\$*" >> "$T/calls/mv"
if [ -f "$T/ctl/plant-at-mv" ]; then /bin/mv "$T/ctl/plant-at-mv" "$T/ctl/plant-run"; /bin/bash "$T/ctl/plant-run"; fi
exec /bin/mv "\$@"
STUB
cat > "$T/bin/ditto" <<STUB
#!/bin/bash
echo "\$PPID" >> "$T/calls/ditto"
if [ -f "$T/ctl/plant-at-ditto" ]; then /bin/mv "$T/ctl/plant-at-ditto" "$T/ctl/plant-run"; /bin/bash "$T/ctl/plant-run"; fi
if [ -e "$T/ctl/hold" ] && [ ! -e "$T/ctl/held" ]; then
  echo "\$PPID" > "$T/ctl/held.new"; /bin/mv "$T/ctl/held.new" "$T/ctl/held"
  while [ ! -e "$T/ctl/release" ]; do sleep 0.1; done
fi
exec /usr/bin/ditto "\$@"
STUB
chmod 755 "$T/bin/"*
cat > "$T/server.py" <<'PY'
import http.server, os, sys
t = sys.argv[1]
BIG = 60 * 1024 * 1024
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def on(self, name): return os.path.exists(t + "/ctl/" + name)
    def do_GET(self):
        with open(t + "/requests", "a") as f: f.write(self.path + "\n")
        if self.on("drop"): self.close_connection = True; return
        if not self.path.startswith("/x/"):
            self.send_response(302); self.send_header("Location", "/x" + self.path); self.send_header("Content-Length", "0"); self.end_headers(); return
        try:
            if self.on("big-len") or self.on("big-nolen"):
                self.send_response(200)
                if self.on("big-len"): self.send_header("Content-Length", str(BIG))
                self.end_headers(); self.close_connection = True
                for _ in range(60): self.wfile.write(b"\0" * (1024 * 1024))
                return
            p = t + "/srv" + self.path[2:]
            if not os.path.isfile(p):
                b = b"Not Found"; self.send_response(404); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b); return
            b = open(p, "rb").read(); self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers()
            if self.on("cut"): self.wfile.write(b[:len(b) // 2]); self.close_connection = True; return
            self.wfile.write(b)
        except (BrokenPipeError, ConnectionResetError):
            self.close_connection = True
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
open(t + "/port.new", "w").write(str(s.server_address[1])); os.rename(t + "/port.new", t + "/port")
s.serve_forever()
PY
python3 -I "$T/server.py" "$T" & SERVER=$!
for _ in $(seq 1 50); do [ -f "$T/port" ] && break; sleep 0.1; done
[ -f "$T/port" ] || { echo "REFUSED: the local server did not start"; exit 2; }
# the copy under test: the local server for the release pages, and the stand-ins by name
sed -e "s|IMAGES=\"https://github.com/macgameport/1launcher/releases/download\" PROTO=\"=https\"|IMAGES=\"http://127.0.0.1:$(cat "$T/port")\" PROTO=\"=http\"|" \
  -e "s|/usr/bin/id -u|$T/bin/id -u|" -e "s|/usr/bin/sw_vers |$T/bin/sw_vers |" -e "s|/usr/bin/mktemp -d \"\$F/|$T/bin/mktemp -d \"\$F/|" \
  -e "s|/bin/mv |$T/bin/mv |g" -e "s|/usr/bin/ditto |$T/bin/ditto |" "$T/get.sh" > "$T/tree/signed-get.sh"
grep -qF "IMAGES=\"http://127.0.0.1:$(cat "$T/port")\" PROTO=\"=http\"" "$T/tree/signed-get.sh" || { echo "REFUSED: the address was not rewritten"; exit 2; }
if grep -q 'github\.com.*releases/download' "$T/tree/signed-get.sh"; then echo "REFUSED: the copy under test still names the release pages"; exit 2; fi
cat > "$T/run.sh" <<RUN
#!/bin/bash
# the caller, as the builder is one: it reads the three files, has a trap of its own, and calls inside \$( )
set -u
. "$T/tree/updates.sh"; . "$T/tree/signed-app.sh"; . "$T/tree/signed-get.sh"
case "\$1" in
  get) shift; trap 'echo exit >> "$T/calls/trap"' EXIT; out="\$(l1s_get "\$@")"; rc=\$?; printf '%s\n' "\$out"; exit \$rc ;;
  compiled) l1s_compiled ;;
  release) l1s_from_release "\$2" ;;
esac
RUN

COMMIT=0123456789abcdef0123456789abcdef01234567; OTHER=89abcdef0123456789abcdef0123456789abcdef
n=0
newf() { n=$((n + 1)); mkdir -p "$T/apps/$n"; F="$T/apps/$n"; }
app() {   # <folder> <version> <commit> <lowest macOS, or -> [<a word>]: a 14unch3r.app the stand-in codesign takes for signed
  local a="$1/14unch3r.app" pl
  mkdir -p "$a/Contents/MacOS" "$a/Contents/Resources" "$a/Contents/_CodeSignature"
  pl="$a/Contents/Info.plist"; plutil -create xml1 "$pl"
  plutil -replace CFBundleIdentifier -string local.1launcher.window "$pl"
  plutil -replace CFBundleShortVersionString -string "$2" "$pl"; plutil -replace L1Commit -string "$3" "$pl"
  [ "$4" = - ] || plutil -replace LSMinimumSystemVersion -string "$4" "$pl"
  printf '#!/bin/sh\n' > "$a/Contents/MacOS/14unch3r"; chmod 755 "$a/Contents/MacOS/14unch3r"
  echo seal > "$a/Contents/_CodeSignature/CodeResources"; echo "${5:-$2}" > "$a/Contents/Resources/mark.txt"
}
image() {   # <tag> <kind> [<version> [<commit>]]: what the release page serves for that tag, made once
  [ -e "$T/srv/$1" ] && return 0
  local s="$T/img/$1"; mkdir -p "$s" "$T/srv/$1"
  case "$2" in
    good) app "$s" "${3:-${1#v}}" "${4:-$COMMIT}" 14.0 ;;
    nomin) app "$s" "${1#v}" "$COMMIT" - ;;
    min9) app "$s" "${1#v}" "$COMMIT" 9.0 ;;
    noapp) echo words > "$s/README.txt" ;;
    linkapp) mkdir -p "$T/linktarget"; app "$T/linktarget" "${1#v}" "$COMMIT" 14.0; ln -s "$T/linktarget/14unch3r.app" "$s/14unch3r.app" ;;
    fileapp) echo words > "$s/14unch3r.app" ;;
    garbage) head -c 40000 /dev/urandom > "$T/srv/$1/14unch3r.dmg"; return 0 ;;
  esac
  hdiutil create -quiet -fs HFS+ -format UDZO -volname 14unch3r -srcfolder "$s" "$T/srv/$1/14unch3r.dmg" || { echo "REFUSED: no disk image could be made"; exit 2; }
}
attach() { /usr/bin/hdiutil attach -quiet -nobrowse -readonly -noautoopen -mountpoint "$2" "$1" < /dev/null > /dev/null 2>&1 || { echo "REFUSED: the suite could not attach an image"; exit 2; }; }
attached() { mount | grep -cF " on $1 ("; }
get() {   # <tag> <commit> <folder>: one run, as the builder calls it; sets out and rc, and counts the requests anew
  : > "$T/requests"; : > "$T/calls/mv"; : > "$T/calls/ditto"; : > "$T/calls/trap"
  out="$(/bin/bash "$T/run.sh" get "$@" 2> "$T/err")"; rc=$?
}
asked() { grep -v '^/x/' "$T/requests" | tr '\n' ' ' | sed 's/ $//'; }
left() { { ls -d "$1"/.14unch3r-get.* "$TMPDIR"/14unch3r-dl.* 2> /dev/null; mount | grep -F " on $T/"; } | sed "s|$T/||g"; }
snap() { ( cd "$1" 2> /dev/null && find . ! -path './mnt/*' -print0 | xargs -0 stat -f '%N %Sp %i %Y' | sort ); }
there() { if [ -e "$1" ] || [ -L "$1" ]; then echo there; else echo absent; fi; }
refused() {   # <name> <folder> <part of the sentence> <requests>: nothing new at the name, nothing left, return 1
  check "$1: return 1" "$rc" 1
  holds "$1: its sentence" "$out" "$3"
  check "$1: one sentence, and nothing on stderr" "$(printf '%s\n' "$out" | grep -c .) $(wc -c < "$T/err" | tr -d ' ')" "1 0"
  check "$1: nothing at the name" "$(there "$2/14unch3r.app")" absent
  check "$1: no hidden folder, no download folder, nothing attached" "$(left "$2")" ""
  check "$1: what the server saw" "$(asked)" "$4"
}
dead() { ( exit 0 ) & DEAD=$!; wait "$DEAD" 2> /dev/null; }   # the number of a process that has ended

QT1() {
  image v0.9.0 good; newf; get v0.9.0 "$COMMIT" "$F"
  check "QT1 a good image: return 0" "$rc" 0
  check "QT1 ...the path is printed, and nothing else, on either stream" "$out|$(wc -c < "$T/err" | tr -d ' ')" "$F/14unch3r.app|0"
  check "QT1 ...the app is the image's, byte for byte" "$(diff -r "$T/img/v0.9.0/14unch3r.app" "$F/14unch3r.app" 2>&1)" ""
  check "QT1 ...with the modes it has in the image" "$(cd "$F/14unch3r.app" 2> /dev/null && find . -exec stat -f '%N %Sp' {} + | sort)" "$(cd "$T/img/v0.9.0/14unch3r.app" && find . -exec stat -f '%N %Sp' {} + | sort)"
  check "QT1 ...and no quarantine mark" "$(xattr -lr "$F/14unch3r.app" 2> /dev/null | grep -c quarantine)" 0
  check "QT1 ...one request, for the tag's image" "$(asked)" "/v0.9.0/14unch3r.dmg"
  check "QT1 ...nothing else is in the folder" "$(ls -A "$F")" "14unch3r.app"
  check "QT1 ...no download folder, nothing attached" "$(left "$F")" ""
  check "QT1 ...the caller's own trap ran, once, at the caller's exit" "$(cat "$T/calls/trap")" exit
}
QT2() {
  image v0.9.0 good; newf; touch "$T/ctl/image-bad"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/image-bad"
  refused "QT2 the image is not signed for the team" "$F" "The image of v0.9.0 is not signed as 14unch3r's images are." "/v0.9.0/14unch3r.dmg"
}
QT3() {
  image v0.9.1 good 0.9.2; newf; get v0.9.1 "$COMMIT" "$F"
  refused "QT3 the app's version is another" "$F" "The image of v0.9.1 holds 14unch3r v0.9.2." "/v0.9.1/14unch3r.dmg"
  image v0.9.3 good 0.9.3 "$OTHER"; newf; get v0.9.3 "$COMMIT" "$F"
  refused "QT3 the app's commit is another" "$F" "The 14unch3r in the image of v0.9.3 was built from another commit." "/v0.9.3/14unch3r.dmg"
}
QT4() {
  image v0.9.0 good; newf; touch "$T/ctl/mounted-not-notarized"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/mounted-not-notarized"
  refused "QT4 the mounted app is not notarized" "$F" "The 14unch3r in the image of v0.9.0 is not the signed, notarized one." "/v0.9.0/14unch3r.dmg"
  check "QT4 ...and no copy was ever made in the folder" "$(wc -l < "$T/calls/ditto" | tr -d ' ')" 0
  newf; touch "$T/ctl/copy-not-notarized"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/copy-not-notarized"
  refused "QT4 the copy is not notarized" "$F" "The copy of 14unch3r from the image of v0.9.0 did not pass its test." "/v0.9.0/14unch3r.dmg"
}
QT5() {
  local kind before; image v0.9.0 good
  for kind in "an unsigned folder" "a file" "a dangling link" "a link to a folder"; do
    newf; mkdir "$F.behind"
    case "$kind" in
      "an unsigned folder") mkdir -p "$F/14unch3r.app/Contents"; echo mine > "$F/14unch3r.app/Contents/x" ;;
      "a file") echo mine > "$F/14unch3r.app" ;;
      "a dangling link") ln -s "$F.nowhere" "$F/14unch3r.app" ;;
      "a link to a folder") ln -s "$F.behind" "$F/14unch3r.app" ;;
    esac
    before="$(snap "$F")"; get v0.9.0 "$COMMIT" "$F"
    check "QT5 the name is taken by $kind: return 1" "$rc" 1
    holds "QT5 ...the sentence" "$out" "Something named 14unch3r is in $F and is not the signed one; it was left as it is. Move it to the Trash, then run this again."
    check "QT5 ...it is as it was, and nothing else is in the folder" "$(snap "$F")" "$before"
    check "QT5 ...nothing lies behind it, nothing is left, no request" "$(ls -A "$F.behind")|$(left "$F")|$(asked)" "||"
  done
}
QT5b() {
  local before; image v0.9.0 good; newf; app "$F" 0.7.0 "$OTHER" 14.0 "there before"
  before="$(snap "$F")"; get v0.9.0 "$COMMIT" "$F"
  check "QT5b the name is taken by a signed copy: its path, return 0" "$rc|$out" "0|$F/14unch3r.app"
  check "QT5b ...nothing changed, no request" "$(snap "$F")|$(asked)" "$before|"
  check "QT5b ...and it is still the copy that was there" "$(cat "$F/14unch3r.app/Contents/Resources/mark.txt")" "there before"
}
QT5c() {
  image v0.9.0 good; newf
  echo "mkdir '$F/14unch3r.app'; echo mine > '$F/14unch3r.app/planted'" > "$T/ctl/plant-at-mv"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/plant-at-mv"
  check "QT5c a folder planted between the look and the mv: return 1" "$rc" 1
  holds "QT5c ...the sentence" "$out" "Something named 14unch3r is in $F and is not the signed one"
  check "QT5c ...the planted folder is as planted, and the copy is not inside it" "$(ls -A "$F/14unch3r.app" 2>&1)|$(cat "$F/14unch3r.app/planted" 2>&1)" "planted|mine"
  check "QT5c ...nothing else in the folder, nothing left" "$(ls -A "$F")|$(left "$F")" "14unch3r.app|"
}
QT5d() {
  image v0.9.0 good; newf; echo "$F/14unch3r.app" > "$T/ctl/final-bad"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/final-bad"
  refused "QT5d the copy fails its test at the final path" "$F" "The copy of 14unch3r did not pass its test in $F; nothing was left there." "/v0.9.0/14unch3r.dmg"
}
QT8() {
  newf; get v0.8.0 "$COMMIT" "$F"
  refused "QT8 the server answers 404" "$F" "The release v0.8.0 has no 14unch3r.dmg (GitHub answered 404)." "/v0.8.0/14unch3r.dmg"
  newf; touch "$T/ctl/drop"; get v0.8.0 "$COMMIT" "$F"; rm -f "$T/ctl/drop"
  refused "QT8 the server does not answer" "$F" "The signed 14unch3r of v0.8.0 could not be fetched (curl 52)." "/v0.8.0/14unch3r.dmg"
  image v0.9.9 garbage; newf; get v0.9.9 "$COMMIT" "$F"
  refused "QT8 the server answers 200 with a file that is no image" "$F" "The image of v0.9.9 could not be opened." "/v0.9.9/14unch3r.dmg"
  newf; touch "$T/ctl/big-len"; get v0.8.0 "$COMMIT" "$F"; rm -f "$T/ctl/big-len"
  refused "QT8 the server sends 60 MB with its length" "$F" "The 14unch3r.dmg of the release v0.8.0 is over 50 MB and was not fetched (curl 63)." "/v0.8.0/14unch3r.dmg"
  newf; touch "$T/ctl/big-nolen"; get v0.8.0 "$COMMIT" "$F"; rm -f "$T/ctl/big-nolen"
  refused "QT8 the server sends 60 MB without a length" "$F" "The 14unch3r.dmg of the release v0.8.0 is over 50 MB and was not fetched (curl 63)." "/v0.8.0/14unch3r.dmg"
  image v0.9.0 good; newf; touch "$T/ctl/cut"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/cut"
  refused "QT8 the server cuts the body short of the length it sent" "$F" "The signed 14unch3r of v0.9.0 could not be fetched (curl 18)." "/v0.9.0/14unch3r.dmg"
}
QT14() {
  image v0.9.0 good; newf; echo 13.6.1 > "$T/ctl/macos"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/macos"
  refused "QT14 the app needs a later macOS than this Mac's" "$F" "14unch3r v0.9.0 needs macOS 14.0 or later and this Mac has 13.6.1: see https://github.com/macgameport/1launcher/releases" "/v0.9.0/14unch3r.dmg"
  image v0.9.4 nomin; newf; get v0.9.4 "$COMMIT" "$F"
  refused "QT14 the app names no lowest macOS" "$F" "The 14unch3r of v0.9.4 does not say which macOS it needs." "/v0.9.4/14unch3r.dmg"
  image v0.9.5 min9; newf; echo 27.0 > "$T/ctl/macos"; get v0.9.5 "$COMMIT" "$F"; rm -f "$T/ctl/macos"
  check "QT14 macOS 9.0 asked for on macOS 27.0: accepted (27.0 is above 9.0)" "$rc|$out" "0|$F/14unch3r.app"
}
QT15() {
  local before
  image v0.9.6 noapp; newf; get v0.9.6 "$COMMIT" "$F"
  refused "QT15 the image holds no 14unch3r.app" "$F" "The image of v0.9.6 holds no 14unch3r.app that is a folder." "/v0.9.6/14unch3r.dmg"
  image v0.9.7 linkapp; before="$(snap "$T/linktarget")"; newf; get v0.9.7 "$COMMIT" "$F"
  refused "QT15 the image holds one that is a link" "$F" "The image of v0.9.7 holds no 14unch3r.app that is a folder." "/v0.9.7/14unch3r.dmg"
  check "QT15 ...and the link's target is untouched" "$(snap "$T/linktarget")" "$before"
  image v0.9.8 fileapp; newf; get v0.9.8 "$COMMIT" "$F"
  refused "QT15 the image holds one that is a file" "$F" "The image of v0.9.8 holds no 14unch3r.app that is a folder." "/v0.9.8/14unch3r.dmg"
}
leftover() {   # <folder> [<what its pid holds>]: a folder as a killed run leaves one
  mkdir -p "$1"; chmod 700 "$1"; [ $# -lt 2 ] || printf '%s\n' "$2" > "$1/pid"
}
QT16() {
  local d gone="" k1 k2
  image v0.9.0 good; image v0.9.4 nomin; newf; dead
  leftover "$F/.14unch3r-get.aaaaaa" "$DEAD"; mkdir -p "$F/.14unch3r-get.aaaaaa/14unch3r.app/Contents"; echo half > "$F/.14unch3r-get.aaaaaa/14unch3r.app/Contents/x"
  leftover "$TMPDIR/14unch3r-dl.bbbbbb" "$DEAD"; cp "$T/srv/v0.9.4/14unch3r.dmg" "$TMPDIR/14unch3r-dl.bbbbbb/"; mkdir "$TMPDIR/14unch3r-dl.bbbbbb/mnt"
  attach "$TMPDIR/14unch3r-dl.bbbbbb/14unch3r.dmg" "$TMPDIR/14unch3r-dl.bbbbbb/mnt"
  leftover "$TMPDIR/14unch3r-dl.cccccc"; cp "$T/srv/v0.9.4/14unch3r.dmg" "$TMPDIR/14unch3r-dl.cccccc/"
  leftover "$TMPDIR/14unch3r-dl.dddddd" "$DEAD"; mkdir "$TMPDIR/14unch3r-dl.dddddd/mnt"
  leftover "$TMPDIR/14unch3r-dl.with space" "$DEAD"; leftover "$TMPDIR/14unch3r-dl.-dash" "$DEAD"
  leftover "$TMPDIR/14unch3r-dl.empty" ""; : > "$TMPDIR/14unch3r-dl.empty/pid"
  leftover "$TMPDIR/14unch3r-dl.text" "not a number"; leftover "$TMPDIR/14unch3r-dl.zero" 0; leftover "$TMPDIR/14unch3r-dl.minus" -1
  leftover "$F/.14unch3r-get.zero" 0; leftover "$F/.14unch3r-get.minus" -1
  mkdir "$T/keep1" "$T/keep2"; echo kept > "$T/keep1/file"; echo kept > "$T/keep2/file"
  ln -s "$T/keep1" "$F/.14unch3r-get.link"; ln -s "$T/keep2" "$TMPDIR/14unch3r-dl.link"
  k1="$(snap "$T/keep1")"; k2="$(snap "$T/keep2")"
  get v0.9.0 "$COMMIT" "$F"
  check "QT16 leftovers of killed runs: the run succeeds" "$rc|$out" "0|$F/14unch3r.app"
  for d in "$F/.14unch3r-get.aaaaaa" "$F/.14unch3r-get.zero" "$F/.14unch3r-get.minus" "$TMPDIR"/14unch3r-dl.bbbbbb "$TMPDIR"/14unch3r-dl.cccccc "$TMPDIR"/14unch3r-dl.dddddd \
      "$TMPDIR/14unch3r-dl.with space" "$TMPDIR"/14unch3r-dl.-dash "$TMPDIR"/14unch3r-dl.empty "$TMPDIR"/14unch3r-dl.text "$TMPDIR"/14unch3r-dl.zero "$TMPDIR"/14unch3r-dl.minus; do
    [ ! -e "$d" ] || gone="$gone ${d##*/}"
  done
  check "QT16 ...every leftover is gone (hidden; attached; no mnt; empty mnt; a space; a dash; pid empty, text, 0, -1)" "$gone" ""
  check "QT16 ...and nothing of theirs is attached" "$(mount | grep -cF " on $T/")" 0
  check "QT16 ...a link of each name pattern is as it was" "$(readlink "$F/.14unch3r-get.link")|$(readlink "$TMPDIR/14unch3r-dl.link")" "$T/keep1|$T/keep2"
  check "QT16 ...and so is each link's target" "$(snap "$T/keep1")|$(snap "$T/keep2")|$(cat "$T/keep1/file" "$T/keep2/file" 2>&1 | tr '\n' ' ')" "$k1|$k2|kept kept "
  detach_all; rm -rf "$T/keep1" "$T/keep2" "$F/.14unch3r-get.link" "$TMPDIR"/14unch3r-dl.*
}
QT16b() {
  local live before h d
  image v0.9.0 good; image v0.9.4 nomin
  # (a) the two folders of a run that is still going
  newf; sleep 600 & live=$!; PIDS="$PIDS $live"
  h="$F/.14unch3r-get.live"; d="$TMPDIR/14unch3r-dl.live"
  leftover "$h" "$live"; echo half > "$h/x"; leftover "$d" "$live"; cp "$T/srv/v0.9.4/14unch3r.dmg" "$d/"; mkdir "$d/mnt"; attach "$d/14unch3r.dmg" "$d/mnt"
  before="$(snap "$h"; snap "$d")"; get v0.9.0 "$COMMIT" "$F"
  check "QT16b a going run's two folders: this run succeeds beside them" "$rc|$out" "0|$F/14unch3r.app"
  check "QT16b ...they are as they were" "$(snap "$h"; snap "$d")" "$before"
  check "QT16b ...and its image is attached" "$(attached "$d/mnt")" 1
  { kill "$live"; wait "$live"; } 2> /dev/null; detach_all; rm -rf "$h" "$d"
  # (b) another owner's, as a stand-in id answers
  newf; dead; h="$F/.14unch3r-get.other"; d="$TMPDIR/14unch3r-dl.other"
  leftover "$h" "$DEAD"; echo half > "$h/x"; leftover "$d" "$DEAD"; echo half > "$d/x"
  before="$(snap "$h"; snap "$d")"; echo 4242 > "$T/ctl/id"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/id"
  check "QT16b leftovers of another owner (a stand-in id): this run succeeds" "$rc|$out" "0|$F/14unch3r.app"
  check "QT16b ...and both are as they were" "$(snap "$h"; snap "$d")" "$before"
  rm -rf "$h" "$d"
  # (c) a download folder whose mnt is a link to another image's mount point
  newf; dead; d="$TMPDIR/14unch3r-dl.lnk"; mkdir "$T/second"; attach "$T/srv/v0.9.4/14unch3r.dmg" "$T/second"
  leftover "$d" "$DEAD"; ln -s "$T/second" "$d/mnt"; get v0.9.0 "$COMMIT" "$F"
  check "QT16b a leftover whose mnt is a link to another image's mount point: this run succeeds" "$rc|$out" "0|$F/14unch3r.app"
  check "QT16b ...the other image is still attached, and the folder that held the link is gone" "$(attached "$T/second")|$(there "$d")" "1|absent"
  detach_all; rm -rf "$d" "$T/second"
}
QT17() {
  image v0.9.0 good
  newf; echo 0 > "$T/ctl/id"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/id"
  refused "QT17 run as root (a stand-in id)" "$F" "The signed 14unch3r is not fetched as root." ""
  newf; : > "$T/requests"; out="$(env -u L1_APPLICATIONS /bin/bash "$T/run.sh" get v0.9.0 "$COMMIT" "$F" 2> "$T/err")"; rc=$?
  refused "QT17 L1_CODESIGN set and L1_APPLICATIONS not" "$F" "A stand-in for codesign is set (L1_CODESIGN) and L1_APPLICATIONS is not: nothing is fetched." ""
  newf; get "v0.9.0/../v0.9.0" "$COMMIT" "$F"
  refused "QT17 a tag that is no version" "$F" "The signed 14unch3r is fetched for a version like v0.5.0 and a commit of 40 digits." ""
  newf; get v0.9.0 0123abc "$F"
  refused "QT17 a commit that is not 40 digits" "$F" "The signed 14unch3r is fetched for a version like v0.5.0 and a commit of 40 digits." ""
}
QT19() {
  local a b; image v0.9.0 good; newf
  ( /bin/bash "$T/run.sh" get v0.9.0 "$COMMIT" "$F" > "$T/o1" 2> /dev/null; echo $? > "$T/r1" ) & a=$!
  ( /bin/bash "$T/run.sh" get v0.9.0 "$COMMIT" "$F" > "$T/o2" 2> /dev/null; echo $? > "$T/r2" ) & b=$!
  wait "$a" "$b"
  check "QT19 two runs at once into one folder: both return 0 with the path" "$(cat "$T/r1" "$T/o1" "$T/r2" "$T/o2" | tr '\n' ' ')" "0 $F/14unch3r.app 0 $F/14unch3r.app "
  check "QT19 ...one app, whole" "$(ls -A "$F")|$(diff -r "$T/img/v0.9.0/14unch3r.app" "$F/14unch3r.app" 2>&1)" "14unch3r.app|"
  check "QT19 ...nothing left" "$(left "$F")" ""
}
QT19c() {
  local bg P h d before i
  image v0.9.0 good; newf; rm -f "$T/ctl/held" "$T/ctl/release"; touch "$T/ctl/hold"; : > "$T/calls/ditto"
  ( /bin/bash "$T/run.sh" get v0.9.0 "$COMMIT" "$F" > "$T/o1" 2> /dev/null; echo $? > "$T/r1" ) & bg=$!
  for i in $(seq 1 300); do [ -e "$T/ctl/held" ] && break; sleep 0.1; done
  [ -e "$T/ctl/held" ] || { echo "FAIL  QT19c the first run never reached its copy"; fails=$((fails + 1)); touch "$T/ctl/release"; wait "$bg"; rm -f "$T/ctl/hold" "$T/ctl/release"; return; }
  P="$(cat "$T/ctl/held")"; h="$(ls -d "$F"/.14unch3r-get.* 2> /dev/null)"; d="$(ls -d "$TMPDIR"/14unch3r-dl.* 2> /dev/null)"
  check "QT19c the first run, held at its copy and called inside \$( ): the mark of each folder is the number of the body" "$(cat "$h/pid" 2>&1)|$(cat "$d/pid" 2>&1)" "$P|$P"
  check "QT19c ...and that process is going" "$(kill -0 "$P" 2> /dev/null; echo $?)" 0
  before="$(snap "$h"; snap "$d")"
  get v0.9.0 "$COMMIT" "$F"
  check "QT19c a second run meanwhile: return 0 with the app placed" "$rc|$out|$(there "$F/14unch3r.app")" "0|$F/14unch3r.app|there"
  check "QT19c ...the first run's two folders are as they were" "$(snap "$h"; snap "$d")" "$before"
  check "QT19c ...and its image is attached" "$(attached "$d/mnt")" 1
  touch "$T/ctl/release"; wait "$bg"
  check "QT19c the first, let go: return 0 with the same path" "$(cat "$T/r1" "$T/o1" | tr '\n' ' ')" "0 $F/14unch3r.app "
  check "QT19c ...nothing is left of either" "$(ls -A "$F")|$(left "$F")" "14unch3r.app|"
  rm -f "$T/ctl/hold" "$T/ctl/held" "$T/ctl/release"; detach_all; rm -rf "$F"/.14unch3r-get.* "$TMPDIR"/14unch3r-dl.*
}
QT19b() {
  image v0.9.0 good; newf; mkdir "$T/planted"; app "$T/planted" 0.9.0 "$COMMIT" 14.0 "planted meanwhile"
  echo "cp -R '$T/planted/14unch3r.app' '$F/14unch3r.app'" > "$T/ctl/plant-at-ditto"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/plant-at-ditto"
  check "QT19b a signed copy planted after the first look: its path, return 0" "$rc|$out" "0|$F/14unch3r.app"
  check "QT19b ...the planted copy byte for byte" "$(diff -r "$T/planted/14unch3r.app" "$F/14unch3r.app" 2>&1)" ""
  check "QT19b ...mv never ran, and nothing is left" "$(wc -l < "$T/calls/mv" | tr -d ' ')|$(ls -A "$F")|$(left "$F")" "0|14unch3r.app|"
  rm -rf "$T/planted"
}
QT26() {
  image v0.9.0 good
  newf; mkdir "$F.real"; ln -s "$F.real" "$F.link"; get v0.9.0 "$COMMIT" "$F.link"
  check "QT26 the folder is a link to a folder: return 1, no request, nothing behind it" "$rc|$out|$(asked)|$(ls -A "$F.real")" "1|$F.link is not a folder.||"
  echo words > "$F.file"; get v0.9.0 "$COMMIT" "$F.file"
  check "QT26 the folder is a file: return 1, no request" "$rc|$out|$(asked)" "1|$F.file is not a folder.|"
  newf; : > "$T/requests"; out="$(cd "$T" && /bin/bash "$T/run.sh" get v0.9.0 "$COMMIT" "apps/${F##*/}" 2> "$T/err")"; rc=$?
  check "QT26 the folder is named by a relative path: return 1, no request, nothing in it" "$rc|$out|$(asked)|$(ls -A "$F")" "1|The folder for 14unch3r is named by its full path, from /.||"
  newf; touch "$T/ctl/mktemp-fail"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/mktemp-fail"
  check "QT26 the hidden folder cannot be made: return 2, no request, nothing left" "$rc|$out|$(asked)|$(ls -A "$F")" "2|$F cannot be written to.||"
  newf; echo 000 > "$T/ctl/mktemp-mode"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/mktemp-mode"
  check "QT26 the hidden folder cannot be entered: return 2, no request, nothing left" "$rc|$out|$(asked)|$(ls -A "$F")" "2|$F cannot be written to.||"
  newf; echo 500 > "$T/ctl/mktemp-mode"; get v0.9.0 "$COMMIT" "$F"; rm -f "$T/ctl/mktemp-mode"
  check "QT26 the mark cannot be written: return 1 with the mark's sentence, no request, nothing left" "$rc|$out|$(asked)|$(ls -A "$F")" "1|The fetch of the signed 14unch3r could not mark its folder in $F.||"
  check "QT26 ...and nothing in the temporary folder" "$(left "$F")" ""
}
QT27() {
  local a="$HOME/Applications/14unch3r.app" r
  compiled() { /bin/bash "$T/run.sh" compiled > /dev/null 2>&1; echo $?; }
  rm -rf "$HOME/Applications"; mkdir -p "$HOME/Applications"
  check "QT27 nothing by the name: not a compiled copy" "$(compiled)" 1
  app "$HOME/Applications" 0.9.0 "$COMMIT" 14.0; rm -rf "$a/Contents/_CodeSignature"
  check "QT27 a copy built on this Mac" "$(compiled)" 0
  mkdir "$a/Contents/SharedSupport"
  check "QT27 a Wine wrapper by that name" "$(compiled)" 1
  rmdir "$a/Contents/SharedSupport"; plutil -replace CFBundleIdentifier -string com.example.other "$a/Contents/Info.plist"
  check "QT27 another app by that name" "$(compiled)" 1
  mv "$a" "$T/compiled.app"; plutil -replace CFBundleIdentifier -string local.1launcher.window "$T/compiled.app/Contents/Info.plist"; ln -s "$T/compiled.app" "$a"
  check "QT27 a link to a compiled copy" "$(compiled)" 1
  rm -f "$a"; app "$HOME/Applications" 0.9.0 "$COMMIT" 14.0
  check "QT27 a signed copy there" "$(compiled)" 1
  rm -rf "$HOME/Applications" "$T/compiled.app"
}
QT7a() {
  local tree="$T/rel" r
  from() { r="$(L1_FETCHED_REF="$1" L1_FETCHED_COMMIT="$2" /bin/bash "$T/run.sh" release "$3" 2>&1)"; echo "$?|$r"; }
  mkdir -p "$tree" "$T/rel-none"; printf '# Changelog\n\n## Unreleased\n\n## v0.9.0 (2026-12-30)\n\n- a change\n\n## v0.8.0 (2026-12-01)\n' > "$tree/CHANGELOG.md"
  check "QT7a fetched from release, with its commit" "$(from release "$COMMIT" "$tree")" "0|v0.9.0	$COMMIT"
  check "QT7a fetched by the tag the tree is" "$(from v0.9.0 "$COMMIT" "$tree")" "0|v0.9.0	$COMMIT"
  check "QT7a a checkout: neither is set" "$(/bin/bash "$T/run.sh" release "$tree" 2>&1; echo $?)" 1
  check "QT7a the ref main" "$(from main "$COMMIT" "$tree")" "1|"
  check "QT7a release with no commit" "$(from release "" "$tree")" "1|"
  check "QT7a a commit that is not 40 digits" "$(from release 0123abc "$tree")" "1|"
  check "QT7a a tag whose tree holds another version" "$(from v0.8.0 "$COMMIT" "$tree")" "1|"
  check "QT7a a tree with no changelog" "$(from release "$COMMIT" "$T/rel-none")" "1|"
}
QT25() {
  local before rc25 out25 old="$T/old/common"
  git -C "$REPO" rev-parse -q --verify 'refs/tags/v0.5.0^{commit}' > /dev/null 2>&1 || { echo "REFUSED: QT25 needs the tag v0.5.0 in this checkout"; exit 2; }
  mkdir -p "$old"
  for f in make-launcher-app.sh signed-app.sh; do git -C "$REPO" show "v0.5.0:common/$f" > "$old/$f" || { echo "REFUSED: v0.5.0 has no common/$f"; exit 2; }; done
  image v0.9.0 good; newf; get v0.9.0 "$COMMIT" "$F"
  check "QT25 the copy is placed" "$rc|$out" "0|$F/14unch3r.app"
  before="$(snap "$F"; find "$F" -type f -exec cksum {} + | sort)"
  rm -rf "$HOME/Applications"
  out25="$(L1_APPLICATIONS="$F" /bin/bash "$old/make-launcher-app.sh" 2>&1)"; rc25=$?
  check "QT25 the way back: v0.5.0's own builder finds it and builds nothing" "$rc25|$out25" "4|The signed 14unch3r is at $F/14unch3r.app; nothing was built"
  check "QT25 ...not a byte changed, and nothing in the home's Applications" "$(snap "$F"; find "$F" -type f -exec cksum {} + | sort)|$(there "$HOME/Applications/14unch3r.app")" "$before|absent"
}

for row in $ROWS; do
  case " $ALL " in *" $row "*) ;; *) echo "REFUSED: no row $row"; exit 2 ;; esac
  [ "$row" = QT18 ] || "$row"
done
echo
echo "$fails failure(s)"
[ "$fails" = 0 ]
