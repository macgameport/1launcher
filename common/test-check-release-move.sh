#!/bin/bash
# test-check-release-move.sh -- runs common/check-release-move.sh (LT21) in a scratch repo whose `origin` is a
# scratch bare repo, never the published one. Nothing outside the scratch folder is read or written: the gate
# and common/updates.sh, whose version rule its fifth question reads, are copied into it, and HOME and TMPDIR
# are folders in it.
#   bash common/test-check-release-move.sh     exit 0 = every case passed
#   MUTANT=1 ...    the tag test is dropped; must exit 1
#   MUTANT=2 ...    the main test is dropped; must exit 1
#   MUTANT=3 ...    the fourth question's tag changed to v0.2.0 (WT13, docs/plans/wrapper-names.md); must exit 1
# The fifth question (UT10, docs/plans/built-in-update.md, 3.7); each must exit 1:
#   MUTANT=4 ...    "a v tag names the commit" is dropped
#   MUTANT=5 ...    "the changelog's first version heading is that tag's name" is dropped
#   MUTANT=6 ...    "that version is newer than origin/release's" is dropped
#   MUTANT=7 ...    "origin has no tag named release" is dropped
#   MUTANT=8 ...    a tag is compared by its object, not by the commit it names
#   MUTANT=9 ...    the question is asked only when the commit holds common/updates.sh, not when release does
#   MUTANT=10 ...   with no common/updates.sh beside the gate, the question passes
#   MUTANT=11 ...   the gate does not remove its temporary file (not in the plan's table)
# The sixth question (ST20, docs/plans/signed-app.md, 3.8), against a server on 127.0.0.1 standing in for the release
# pages, real disk images, and a codesign that answers by the team in the requirement and by files of the test's;
# each must exit 1:
#   MUTANT=12 ...   the trigger reads the checkout's common/signed-app.sh, not the commit's
#   MUTANT=13 ...   the trigger does not read origin/release's
#   MUTANT=14 ...   the image's signature not checked
#   MUTANT=15 ...   the app's signature and notarization not checked
#   MUTANT=16 ...   the app's version not compared with the tag
#   MUTANT=17 ...   the app's commit not compared with the commit
#   MUTANT=18 ...   no answer read as no image
#   MUTANT=19 ...   the answer's code not read: a page that is not there taken for the image
#   MUTANT=20 ...   the image left attached
# The seventh question (HT8, docs/plans/surviving-the-aftermath-install.md, 3.7); each must exit 1:
#   MUTANT=21 ...   the question is not asked
#   MUTANT=22 ...   a guide that opens with the mark passes
#   MUTANT=23 ...   a row whose guide is no file of the commit passes
#   MUTANT=24 ...   the guide read from the checkout, not from the commit
#   MUTANT=25 ...   only the table's first row asked
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/check-release-move.sh" ] || { echo "REFUSED: check-release-move.sh not found"; exit 2; }
[ -f "$HERE/updates.sh" ] || { echo "REFUSED: updates.sh not found"; exit 2; }
T="$(mktemp -d /tmp/check-release-move-test.XXXX)"; T="$(cd "$T" && pwd -P)"
# whatever a run leaves attached under the scratch folder is detached before the folder goes: mutants 11 and 20
# make the gate leave its images attached, and a folder with an attached image in it cannot be removed
detach_all() { mount | sed -n "s|^/dev/[^ ]* on \\($T/.*\\) (.*\$|\\1|p" | while IFS= read -r m; do /usr/bin/hdiutil detach "$m" -force -quiet 2> /dev/null; done; }
trap 'detach_all; rm -rf "$T"' EXIT
cp "$HERE/check-release-move.sh" "$T/gate.sh"
cp "$HERE/updates.sh" "$T/updates.sh"
drop() {   # <fixed text>: delete the one line of the copy that holds it
  [ "$(grep -cF -- "$1" "$T/gate.sh")" = 1 ] || { echo "REFUSED: mutant did not apply"; exit 2; }
  grep -vF -- "$1" "$T/gate.sh" > "$T/gate.new" && mv "$T/gate.new" "$T/gate.sh"
}
swap() {   # <fixed text> <new text>: in the one line of the copy that holds it
  [ "$(grep -cF -- "$1" "$T/gate.sh")" = 1 ] || { echo "REFUSED: mutant did not apply"; exit 2; }
  OLD="$1" NEW="$2" python3 -I -c 'import os,sys; p=sys.argv[1]; s=open(p).read(); open(p,"w").write(s.replace(os.environ["OLD"], os.environ["NEW"], 1))' "$T/gate.sh"
}
case "${MUTANT:-0}" in
  0) ;;
  1) drop '    if [ -z "$T" ]; then'
     sed -i '' 's/^    elif git merge-base --is-ancestor "\$T" "\$C"; then/    if [ -z "$T" ] || git merge-base --is-ancestor "$T" "$C"; then/' "$T/gate.sh" ;;
  2) drop 'if git merge-base --is-ancestor "$C" origin/main; then'
     drop 'else echo "FAIL  ${C:0:7} is not on origin/main"; bad=1; fi' ;;
  3) sed -i '' 's/^released common\/wrappers.sh v0.3.0$/released common\/wrappers.sh v0.2.0/' "$T/gate.sh"; grep -q 'wrappers.sh v0.2.0' "$T/gate.sh" || { echo "REFUSED: mutant did not apply"; exit 2; } ;;
  4) drop '  [ -n "$tags" ] || { echo "FAIL  no v tag names' ;;
  5) drop '  [ -z "$tags" ] || [ "$named" = 1 ] || { echo "FAIL' ;;
  6) drop '  [ -z "$H" ] || l1u_newer "$H" "$R" || { echo "FAIL' ;;
  7) drop '  [ -z "$remote" ] || { echo "FAIL  origin has a tag named release' ;;
  8) sed -i '' 's|git rev-parse --verify -q "refs/tags/\$t^{commit}"|git rev-parse --verify -q "refs/tags/$t"|' "$T/gate.sh"
     grep -qF 'git rev-parse --verify -q "refs/tags/$t")" = "$C"' "$T/gate.sh" || { echo "REFUSED: mutant did not apply"; exit 2; } ;;
  9) drop '  git cat-file -e "origin/release:common/updates.sh" 2>/dev/null && asked=1' ;;
  10) sed -i '' 's|{ echo "FAIL  the version rule (common/updates.sh) is not in this checkout"; bad=1; return; }|{ echo "ok    the version rule (common/updates.sh) is not in this checkout"; return; }|' "$T/gate.sh"
     grep -qF 'echo "ok    the version rule' "$T/gate.sh" || { echo "REFUSED: mutant did not apply"; exit 2; } ;;
  11) drop "trap cleanup EXIT" ;;
  12) swap 'team="$(team_of "$C")";' 'team="$(sed -n "s/^L1S_TEAM=\"\\(.*\\)\"$/\\1/p" "$(dirname "$0")/signed-app.sh")";' ;;
  13) swap '[ -n "$team" ] || team="$(team_of origin/release)"' 'true' ;;
  14) swap 'l1s_check_image "$DIR/14unch3r.dmg" "$team" ||' 'true ||' ;;
  15) swap 'l1s_notarized "$DIR/mnt/14unch3r.app" "$team"' 'true' ;;
  16) swap '[ "${v%%	*}" = "$TAG" ] ||' 'true ||' ;;
  17) swap '[ "${v#*	}" = "$C" ] ||' 'true ||' ;;
  18) swap '""|000) echo' '"") echo' ;;
  19) swap '    200) ;;' '    *) ;;' ;;
  20) drop '/usr/bin/hdiutil detach "$DIR/mnt" -force -quiet' ;;
  21) sed -i '' '/^guides$/d' "$T/gate.sh"; grep -qx guides "$T/gate.sh" && { echo "REFUSED: mutant did not apply"; exit 2; } ;;
  22) swap "      '> **Not released.**'*) echo" "      '> **Never.**'*) echo" ;;
  23) swap 'if [ "$g" = "$guide" ] || [ -z "$g" ] || ! git cat-file -e "$C:$g" 2>/dev/null; then' 'if false; then' ;;
  24) swap 'case "$(git show "$C:$g" 2>/dev/null | head -n 1)" in' 'case "$(head -n 1 "$g" 2>/dev/null)" in' ;;
  25) swap 'done < <(git show "$C:common/games.tsv" 2>/dev/null)' 'done < <(git show "$C:common/games.tsv" 2>/dev/null | head -n 1)' ;;
  *) echo "REFUSED: no mutant $MUTANT"; exit 2 ;;
esac
grep -qF 'IMAGES="https://github.com/macgameport/1launcher/releases/download" PROTO="=https"' "$T/gate.sh" \
  && grep -qF '/usr/bin/curl -q -sS -L --proto "$PROTO"' "$T/gate.sh" && grep -qF 'unset L1_APPLICATIONS L1_CODESIGN' "$T/gate.sh" \
  || { echo "FAIL  the gate fetches the image over https from the release pages, with curl -L, and clears the test variables"; exit 1; }
mkdir -p "$T/home" "$T/tmp" "$T/alone/common" "$T/bin" "$T/ctl" "$T/srv"
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
cp "$T/gate.sh" "$T/alone/common/check-release-move.sh"   # the gate alone: no updates.sh or signed-app.sh beside it
# the sixth question's stand-ins: the release pages on 127.0.0.1, and codesign (signed-app.sh beside the gate calls it)
sed "s|/usr/bin/codesign|$T/bin/codesign|" "$HERE/signed-app.sh" > "$T/signed-app.sh"
grep -qF "$T/bin/codesign" "$T/signed-app.sh" || { echo "REFUSED: signed-app.sh has moved from under this suite"; exit 2; }
cat > "$T/bin/codesign" <<STUB
#!/bin/bash
text="" path="" notary=0
for a in "\$@"; do case "\$a" in -R=*) text="\${a#-R=}" ;; --check-notarization) notary=1 ;; -*) ;; *) path="\$a" ;; esac; done
case "\$text" in *'subject.OU] = "ABCDE12345"'*) ;; *) exit 3 ;; esac
case "\$path" in
  *.dmg) [ -e "$T/ctl/image-bad" ] && exit 3; case "\$text" in *'"local.1launcher.window.dmg"'*) exit 0 ;; esac; exit 3 ;;
  *) [ -e "$T/ctl/app-bad" ] && exit 3; [ "\$notary" = 1 ] && [ -e "$T/ctl/not-notarized" ] && exit 3; exit 0 ;;
esac
STUB
chmod 755 "$T/bin/codesign"
cat > "$T/server.py" <<'PY'
import http.server, os, sys
t = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if os.path.exists(t + "/ctl/drop"): self.close_connection = True; return
        p = t + "/srv" + self.path.replace("/x", "", 1)
        if not self.path.startswith("/x/"):
            self.send_response(302); self.send_header("Location", "/x" + self.path); self.send_header("Content-Length", "0"); self.end_headers(); return
        if not os.path.isfile(p):
            b = b"Not Found"; self.send_response(404); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b); return
        b = open(p, "rb").read(); self.send_response(200); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
open(t + "/port.new", "w").write(str(s.server_address[1])); os.rename(t + "/port.new", t + "/port")
s.serve_forever()
PY
python3 -I "$T/server.py" "$T" & SERVER=$!
trap 'kill $SERVER 2> /dev/null; wait $SERVER 2> /dev/null; detach_all; rm -rf "$T"' EXIT
for _ in $(seq 1 50); do [ -f "$T/port" ] && break; sleep 0.1; done
[ -f "$T/port" ] || { echo "REFUSED: the local server did not start"; exit 2; }
sed -i '' "s|^IMAGES=\"https://github.com/macgameport/1launcher/releases/download\" PROTO=\"=https\"|IMAGES=\"http://127.0.0.1:$(cat "$T/port")\" PROTO=\"=http\"|" "$T/gate.sh"
export HOME="$T/home" TMPDIR="$T/tmp" L1_UPDATE_DIR="$T/home/_update"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
git init -q --bare "$T/origin.git"
git init -q -b main "$T/w"
cd "$T/w" || exit 2
git remote add origin "$T/origin.git"
commit() { mkdir -p "$(dirname "$1")"; echo "$2" > "$1"; git add "$1"; git commit -q -m "$2"; git rev-parse HEAD; }
A="$(commit README.md a)"
git push -q origin main && git push -q origin main:release
B="$(commit README.md b)"                 # documents only, on main
C="$(commit common/paths.sh paths)"       # holds the file, no tag yet
git push -q origin main
git checkout -q -b side "$A"
S="$(commit side.txt s)"                  # on no main
git checkout -q main
fails=0
expect() {   # <want rc> <commit> <name> [<text the output must hold>]; GATE names another copy of the gate
  out="$(bash "${GATE:-$T/gate.sh}" "$2" 2>&1)"; rc=$?
  if [ "$rc" = "$1" ] && { [ -z "${4:-}" ] || printf '%s' "$out" | grep -qF -- "$4"; }; then echo "PASS  $3"
  else echo "FAIL  $3 (rc $rc, want $1)"; printf '%s\n' "$out" | sed 's/^/        /'; fails=$((fails + 1)); fi
}
expect 0 "$B" "a commit of main without common/paths.sh"
expect 1 "$C" "common/paths.sh with no tag" "v0.2.0 does not exist"
expect 1 "$S" "a commit on no main" "is not on origin/main"
git tag -a v0.2.0 -m v0.2.0 "$C" && git push -q origin v0.2.0
expect 0 "$C" "the commit v0.2.0 names"
D="$(commit README.md d)"; git push -q origin main
expect 0 "$D" "a later commit of main"
git tag -d v0.2.0 >/dev/null && git push -q origin :refs/tags/v0.2.0
git tag -a v0.2.0 -m v0.2.0 "$D" && git push -q origin v0.2.0
expect 1 "$C" "v0.2.0 names a later commit" "is not it or an ancestor"
# HT8 (docs/plans/surviving-the-aftermath-install.md, 3.7): the seventh question. Every row of the commit's
# common/games.tsv names a guide, a file of the commit, whose first line does not say the game is not released.
# The commits after this block keep a table of three released guides, so every later case asks it too.
BASE=https://github.com/macgameport/1launcher/blob/main
table() {   # <id> <folder> <guide's path> ...: common/games.tsv of those rows, staged
  : > common/games.tsv
  while [ $# -ge 3 ]; do printf '%s\t%s\tGame %s\t%s/%s\n' "$1" "$2" "$1" "$BASE" "$3" >> common/games.tsv; shift 3; done
  git add common/games.tsv
}
guide() {   # <path> <line> ...: a guide of those lines, staged
  local p="$1"; shift; mkdir -p "$(dirname "$p")"; printf '%s\n' "$@" > "$p"; git add "$p"
}
expect 0 "$D" "HT8 a commit with no common/games.tsv is not asked" "holds no common/games.tsv: no guide is asked for"
table 111 one one/README.md 222 two two/GUIDE.md
guide one/README.md '# One' '' 'Words.'
guide two/GUIDE.md '> **Not released.** The installer has not been run whole yet.' '' '# Two'
H1="$(commit README.md h1)"; git push -q origin main
expect 1 "$H1" "HT8 the second row's guide opens with the mark" "FAIL  222 is in the common/games.tsv of ${H1:0:7} and its guide, two/GUIDE.md, opens with \"Not released.\""
out="$(bash "$T/gate.sh" "$H1" 2>&1)"
if [ "$(printf '%s\n' "$out" | grep -c '^FAIL')" = 1 ]; then echo "PASS  HT8 ...one line, for that row alone"
else echo "FAIL  HT8 ...one line, for that row alone"; printf '%s\n' "$out" | sed 's/^/        /'; fails=$((fails + 1)); fi
guide two/GUIDE.md '# Two' '' 'This guide used to open with:' '> **Not released.**'
H2="$(commit README.md h2)"; git push -q origin main
expect 0 "$H2" "HT8 the mark gone from the first line: it holds, though the words stand lower down" "ok    none of the 2 guides the common/games.tsv of ${H2:0:7} names opens with \"Not released.\""
expect 1 "$H1" "HT8 the earlier commit is still refused: the commit's guide is read, not the checkout's" "its guide, two/GUIDE.md, opens with"
table 111 one one/README.md 222 two two/GUIDE.md 333 three three/README.md
H3="$(commit README.md h3)"; git push -q origin main
expect 1 "$H3" "HT8 a row whose guide is no file of the commit" "FAIL  the guide of 333 in the common/games.tsv of ${H3:0:7} names no file of that commit"
guide three/README.md '# Three'
printf '444\tfour\tGame 444\thttps://example.invalid/blob/main/one/README.md\n' >> common/games.tsv; git add common/games.tsv
H4="$(commit README.md h4)"; git push -q origin main
expect 1 "$H4" "HT8 a row whose guide's address is not this repository's" "FAIL  the guide of 444 in the common/games.tsv of ${H4:0:7} names no file of that commit"
table 111 one one/README.md 222 two two/GUIDE.md 333 three three/README.md
H5="$(commit README.md h5)"; git push -q origin main
expect 0 "$H5" "HT8 three rows, each guide a file of the commit and released" "ok    none of the 3 guides the common/games.tsv of ${H5:0:7} names opens with \"Not released.\""
# WT13: a commit that holds common/wrappers.sh moves only with v0.3.0 as it or an ancestor
W="$(commit common/wrappers.sh wrappers)"; git push -q origin main
expect 1 "$W" "WT13 common/wrappers.sh with no v0.3.0" "v0.3.0 does not exist"
git tag -a v0.3.0 -m v0.3.0 "$W" && git push -q origin v0.3.0
expect 0 "$W" "WT13 the commit v0.3.0 names, v0.2.0 an ancestor"
# UT10 (docs/plans/built-in-update.md, 3.7): with common/updates.sh on the commit or on origin/release, the
# commit must be a tagged release: a v tag names it, its changelog's first version heading is that tag's name
# and newer than origin/release's, and origin has no tag named release
ALONE="$T/alone/common/check-release-move.sh"
changelog() {   # <version>...: CHANGELOG.md with a section for each, staged for the next commit
  { echo "# Changelog"; echo; echo "## Unreleased"; for v in "$@"; do echo; echo "## $v (2026-11-24)"; echo; echo "- a change"; done; } > CHANGELOG.md
  git add CHANGELOG.md
}
expect 0 "$W" "UT10 no common/updates.sh on the commit or on release: not asked" "nor origin/release holds common/updates.sh"
GATE="$ALONE" expect 0 "$W" "UT10 not asked: the gate alone, with no common/updates.sh beside it, still passes" "nor origin/release holds common/updates.sh"
changelog v0.4.1 v0.3.0
U="$(commit common/updates.sh updates)"; git push -q origin main
expect 1 "$U" "UT10 common/updates.sh on an untagged commit" "no v tag names ${U:0:7}"
git tag -a installer-1 -m installer-1 "$U" && git push -q origin installer-1
expect 1 "$U" "UT10 an installer-1 tag alone" "no v tag names ${U:0:7}"
git tag -a v0.4.0 -m v0.4.0 "$U" && git push -q origin v0.4.0
expect 1 "$U" "UT10 tagged v0.4.0 with the heading v0.4.1" "is tagged v0.4.0 and the first version heading of its CHANGELOG.md is v0.4.1"
git tag -d v0.4.0 >/dev/null && git push -q origin :refs/tags/v0.4.0
git tag -a v0.4.1 -m v0.4.1 "$U" && git push -q origin v0.4.1
expect 0 "$U" "UT10 tagged v0.4.1, heading v0.4.1; release has no changelog, which counts as -" "is the tagged release v0.4.1, newer than origin/release's (-)"
git push -q origin "$A:refs/tags/release"
expect 1 "$U" "UT10 a tag named release on the remote" "origin has a tag named release"
git push -q origin :refs/tags/release
git push -q origin "$U:release"     # release now holds common/updates.sh and a changelog at v0.4.1
expect 1 "$U" "UT10 tagged, heading equal, not newer than release's" "v0.4.1, the first version heading of ${U:0:7}'s CHANGELOG.md, is not newer than origin/release's (v0.4.1)"
changelog v0.4.2 v0.4.1 v0.3.0
V="$(commit README.md v)"; git push -q origin main
git tag -a v0.4.2 -m v0.4.2 "$V" && git push -q origin v0.4.2
expect 0 "$V" "UT10 all right: tagged v0.4.2, heading v0.4.2, release at v0.4.1" "is the tagged release v0.4.2, newer than origin/release's (v0.4.1)"
expect 0 "$V" "ST20 before the first image: no team set, no image asked for" "no team is set in the common/signed-app.sh of ${V:0:7} or of origin/release"
GATE="$ALONE" expect 1 "$V" "UT10 the gate alone in a scratch common/, on a release that holds the file" "FAIL  the version rule (common/updates.sh) is not in this checkout"
git rm -q common/updates.sh
G="$(commit README.md g)"; git push -q origin main   # the file removed; release still holds it
if git cat-file -e "$G:common/updates.sh" 2>/dev/null; then echo "REFUSED: the fixture's last commit still holds common/updates.sh"; exit 2; fi
expect 1 "$G" "UT10 a commit without the file on a release that has it is asked" "no v tag names ${G:0:7}"
if [ -z "$(ls -A "$T/tmp")" ]; then echo "PASS  UT10 the gate left no file in the temporary folder"
else echo "FAIL  UT10 the gate left a file in the temporary folder"; ls -A "$T/tmp" | sed 's/^/        /'; fails=$((fails + 1)); fi
# ST20: the sixth question. A commit that sets the team asks for the tag's image.
image() {   # <tag> <version> <commit> [garbage]: what the release page serves for that tag
  rm -rf "$T/src" "$T/srv/$1"; mkdir -p "$T/src/14unch3r.app/Contents/MacOS" "$T/srv/$1"
  if [ -n "${4:-}" ]; then head -c 40000 /dev/urandom > "$T/srv/$1/14unch3r.dmg"; return; fi
  pl="$T/src/14unch3r.app/Contents/Info.plist"; plutil -create xml1 "$pl"
  plutil -replace CFBundleIdentifier -string local.1launcher.window "$pl"; plutil -replace CFBundleShortVersionString -string "$2" "$pl"
  plutil -replace L1Commit -string "$3" "$pl"
  hdiutil create -quiet -fs HFS+ -format UDZO -volname 14unch3r -srcfolder "$T/src" "$T/srv/$1/14unch3r.dmg" || { echo "REFUSED: no disk image could be made"; exit 2; }
}
git checkout -q "$U" -- common/updates.sh
printf '#!/bin/bash\nL1S_TEAM="ABCDE12345"\n' > common/signed-app.sh; git add common/signed-app.sh
changelog v0.4.3 v0.4.2 v0.4.1 v0.3.0
X="$(commit README.md x)"; git push -q origin main
git tag -a v0.4.3 -m v0.4.3 "$X" && git push -q origin v0.4.3
image v0.4.3 0.4.3 "$X"
expect 0 "$X" "ST20 the first image: asked, and it holds" "ok    the image of v0.4.3 is signed and notarized for the team, and holds v0.4.3 built from ${X:0:7}"
out="$(bash "$T/gate.sh" "$X" 2>&1)"
if printf '%s' "$out" | grep -q ABCDE12345; then echo "FAIL  ST20 the team is never printed"; fails=$((fails + 1)); else echo "PASS  ST20 the team is never printed"; fi
touch "$T/ctl/image-bad"
expect 1 "$X" "ST20 an image not signed for the team" "FAIL  the image of v0.4.3 is not signed for the team"
rm -f "$T/ctl/image-bad"; touch "$T/ctl/app-bad"
expect 1 "$X" "ST20 an app not signed for the team" "FAIL  the app in the image of v0.4.3 is not a 14unch3r signed for the team and notarized"
rm -f "$T/ctl/app-bad"; touch "$T/ctl/not-notarized"
expect 1 "$X" "ST20 an app not notarized" "FAIL  the app in the image of v0.4.3 is not a 14unch3r signed for the team and notarized"
rm -f "$T/ctl/not-notarized"
image v0.4.3 0.4.2 "$X"
expect 1 "$X" "ST20 an app of another version" "FAIL  the app in the image of v0.4.3 is v0.4.2"
image v0.4.3 0.4.3 "$S"
expect 1 "$X" "ST20 an app of another commit" "FAIL  the app in the image of v0.4.3 was built from another commit than ${X:0:7}"
image v0.4.3 0.4.3 "$X" garbage
expect 1 "$X" "ST20 an image that cannot be opened" "FAIL  the image of v0.4.3 could not be opened"
rm -rf "$T/srv/v0.4.3"
expect 1 "$X" "ST20 no image on the release page" "FAIL  the release v0.4.3 has no 14unch3r.dmg (GitHub answered 404)"
touch "$T/ctl/drop"
expect 1 "$X" "ST20 no answer" "FAIL  no answer from GitHub for the image of v0.4.3"
rm -f "$T/ctl/drop"
GATE="$ALONE" expect 1 "$X" "ST20 the gate alone, with no common/signed-app.sh beside it" "FAIL  the test of a signed copy (common/signed-app.sh) is not in this checkout"
image v0.4.3 0.4.3 "$X"; git push -q origin "$X:release"
printf '#!/bin/bash\nL1S_TEAM=""\n' > common/signed-app.sh; git add common/signed-app.sh
changelog v0.4.4 v0.4.3 v0.4.2 v0.4.1 v0.3.0
Y="$(commit README.md y)"; git push -q origin main
git tag -a v0.4.4 -m v0.4.4 "$Y" && git push -q origin v0.4.4
expect 1 "$Y" "ST20 a commit that unsets the team is still asked, since release has it set" "FAIL  the release v0.4.4 has no 14unch3r.dmg"
if [ -z "$(ls -A "$T/tmp")" ] && ! { mount; hdiutil info; } | grep -qF "$T/"; then echo "PASS  ST20 nothing left in the temporary folder and nothing attached"
else echo "FAIL  ST20 nothing left in the temporary folder and nothing attached"; ls -A "$T/tmp" | sed 's/^/        /'; fails=$((fails + 1)); fi
git push -q -f origin "$S:release"
expect 1 "$D" "release is not an ancestor" "would not be a fast-forward"
bash "$T/gate.sh" >/dev/null 2>&1; rc=$?
if [ "$rc" = 64 ]; then echo "PASS  no commit given"; else echo "FAIL  no commit given (rc $rc, want 64)"; fails=$((fails + 1)); fi
echo
echo "$fails failure(s)"
[ "$fails" = 0 ]
