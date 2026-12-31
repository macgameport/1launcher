#!/bin/bash
# test-setup.sh -- scripts/setup.sh (docs/plans/surviving-the-aftermath-install.md, 3.5, HT5). It is Surviving
# Mars's test of its setup with this game's names, and this game's own cases. A copy of the game's folder runs
# in a scratch tree with HOME, the state folder and the app in a scratch folder. sysctl, sw_vers, arch, pgrep,
# lsof, ps, xcrun and osascript are stubs first on PATH, so this Mac's own processor, macOS and processes are
# not what is tested, no Swift is compiled and no game is looked for. make-app.sh is the real one (its progress
# window is skipped: the xcrun stub says there is no swiftc); common/make-launcher-app.sh is a stub that records
# how it was called, and so is tools/fit-wrapper.sh, which also records the wrapper's mode and whether the
# launcher was copied when it was called, says the lines of STUB_FIT_SAY and exits STUB_FIT_RC. Once, near the end, the
# real fit-wrapper.sh runs on a fixture wrapper. Nothing is written outside the scratch folder.
#   bash scripts/test-setup.sh            exit 0 = every case passed
#   MUTANT=<n> bash scripts/test-setup.sh   each must exit 1; 2 = the mutant did not apply
#     1 the app is pointed at the checkout's launcher     2 fit-wrapper.sh is not copied
#     3 a copy is made only when none is there            4 a copy is written in place
#     5 a file in runs/ is removed                        6 the lock test is removed
#     7 the installer's own lock is refused               8 any live holder is passed
#     9 14unch3r is built in the real folder with STA_APP set
#    10 the test of who may write to the state folder is removed
#    11 the running-game test is removed                 12 --mac-only goes on to copy
#    13 "also in Spotlight and Launchpad" for an app in any folder
#    14 the closing lines about the saves are removed
#    15 the copy of wrappers.sh removed                  16 fit run before the wrapper is closed
#    17 the early test of wrappers.sh removed            18 the resolver's exit 2 treated as none
#    docs/plans/built-in-update.md, 3.3 (UT5 and "UT5, also"):
#    19 the stamp written before the app is built           20 the stamp written when the app's builder fails
#    21 the stamp written in place, not beside its place and renamed (common/updates.sh)
#    22 updates.sh not deployed                              23 update-dir not written
#    24 the record's folders not tested for being the user's own
#    25 the own-files loop for paths.sh, updates.sh and games.tsv dropped
#    26 updates.sh deployed after 14unch3r is built          27 the closing words about a game set up by an older version dropped
#    docs/plans/launcher-first-install.md, 3.5 (LFT5):
#    28 the launcher's stamp written when the window's builder skipped the build
#    29 the launcher's stamp written for another destination (STA_APP set)
#    30 the "14unch3r stays at" line said with no older stamp
#    31 the "14unch3r stays at" line said for a stamp at this tree's own version
# A signed 14unch3r on this Mac (docs/plans/signed-app.md, 3.6; ST13):
#    32 the launcher's stamp written for it
#    33 it is taken for a window that was not built
#    34 an old stamp of 14unch3r's left beside it
#    35 the record touched with STA_APP set
# The wrapper closed to the Mac's other accounts (docs/plans/wrapper-modes.md, KB4; KT7):
#    36 the closing removed                              37 its stop made a go-on
#    38 --check dropped from the look (it closes under --check)
# The wrapper's fitting (HT5):
#    39 fit run under --check without --check             40 fit's 5 made an exit before the app is built
#    41 fit's 1 passed                                    42 game_running asked with no wrapper
#    43 fit's 3 passed                                    44 the >> line not said last
#    45 fit run after the copies                          46 the running game looked for with no prefix set
# The signed copy a setup's builder fetched (docs/plans/launcher-in-applications.md, 3.3; QT10 and QT10b):
#    47 the look for a signed copy before the builder runs dropped
#    48 a copy that came with the run said as one that was there
#    49 the builder's lines about the fetch not printed
set -u
umask 022
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
unset L1_UPDATE_DIR L1_UPDATE_NOW L1_FETCHED_REF L1_FETCHED_COMMIT L1_DATA_ROOT CS2_WRAPPER   # the record's variables are the cases' own
HERE="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
T="$(mktemp -d /tmp/sta-setup-test.XXXX)"
OTHER=""
trap '[ -n "$OTHER" ] && kill "$OTHER" 2>/dev/null; chflags -R nouchg "$T"; rm -rf "$T"' EXIT
export TMPDIR="$T/tmpdir"; mkdir -p "$TMPDIR"   # its own temporary folder: the fetch of the signed 14unch3r sweeps it (docs/plans/launcher-in-applications.md, section 8)
M="${MUTANT:-0}"
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}

# --- the scratch tree: the game's folder as it is, and a recording stand-in for the 14unch3r builder
G="$T/repo/surviving-the-aftermath"
mkdir -p "$G/scripts" "$G/tools" "$T/repo/common" "$T/bin" "$T/home/Applications"
cp "$HERE/scripts/setup.sh" "$G/scripts/"; cp "$HERE/launch-aftermath.sh" "$HERE/make-app.sh" "$G/"
# the stand-in for tools/fit-wrapper.sh: what it was called with, the wrapper's mode then, and whether the launcher was copied then
FITSTUB="$T/fit-stub.sh"
cat > "$FITSTUB" <<EOF
#!/bin/bash
w="\$1"; shift
echo "fit[\$*] mode=\$(stat -f %Lp "\$w") copied=\$([ -e "\$STA_STATE/launch-aftermath.sh" ] && echo yes || echo no)" >> "$T/fitcalls"
[ -z "\${STUB_FIT_SAY:-}" ] || printf '%s\n' "\$STUB_FIT_SAY"
exit "\${STUB_FIT_RC:-0}"
EOF
cp "$FITSTUB" "$G/tools/fit-wrapper.sh"
cp "$REPO/common/wrappers.sh" "$T/repo/common/"
# setup renames no wrapper: a wrapper mover in the tree records every call, and the last check wants none
printf '#!/bin/bash\necho "move-wrappers $*" >> "%s/mover.calls"\nexit 0\n' "$T" > "$T/repo/common/move-wrappers.sh"; : > "$T/mover.calls"
# the record of versions (docs/plans/built-in-update.md, 3.3): where it is, its tool and the table of games are
# setup's own files too, and the scratch tree has a changelog whose first version heading is the tree's version
cp "$REPO/common/paths.sh" "$REPO/common/updates.sh" "$REPO/common/games.tsv" "$T/repo/common/"
# a signed 14unch3r (docs/plans/signed-app.md, 3.6): the tree's signed-app.sh names a made-up team, and codesign is a stub
# that says yes to a bundle with a signature folder. Whether a real signature is told from a false one is
# common/test-signed-app.sh's
sed 's/^L1S_TEAM=.*/L1S_TEAM="ABCDE12345"/' "$REPO/common/signed-app.sh" > "$T/repo/common/signed-app.sh"
printf '#!/bin/bash\nfor l; do :; done\n[ -d "$l/Contents/_CodeSignature" ]\n' > "$T/bin/l1codesign"; chmod +x "$T/bin/l1codesign"
export L1_CODESIGN="$T/bin/l1codesign"
mksigned() {   # <folder> <version without v>: a signed 14unch3r.app in it
  local c="$1/14unch3r.app/Contents"
  mkdir -p "$c/_CodeSignature" "$c/MacOS"
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' "<plist version=\"1.0\"><dict><key>CFBundleIdentifier</key><string>local.1launcher.window</string><key>CFBundleShortVersionString</key><string>$2</string><key>L1Commit</key><string>0123456789abcdef0123456789abcdef01234567</string></dict></plist>" > "$c/Info.plist"
}
printf '%s\n' '# Changelog' '' '## Unreleased' '' '## v0.4.2 (2026-11-24)' '' 'Words.' '' '## v0.4.1 (2026-11-20)' > "$T/repo/CHANGELOG.md"
# the stand-in for the 14unch3r builder also records whether the record's tool was deployed when it was called; it
# prints WINDOW_SAYS, and with WINDOW_PLANT it puts a signed 14unch3r into that folder, as a fetch does
cat > "$T/repo/common/make-launcher-app.sh" << STUB
#!/bin/bash
echo "make-launcher-app \$*" >> "$T/calls"
( . "\$(dirname "\$0")/paths.sh"; [ -f "\$L1_UPDATE_DIR/updates.sh" ] && echo there || echo missing ) > "$T/calls.tool"
[ -z "\${WINDOW_SAYS:-}" ] || printf '%s\n' "\$WINDOW_SAYS"
[ -z "\${WINDOW_PLANT:-}" ] || { mkdir -p "\$WINDOW_PLANT" && cp -R "$T/plant/14unch3r.app" "\$WINDOW_PLANT/"; }
exit "\${WINDOW_RC:-0}"
STUB
S="$G/scripts/setup.sh"
py() { python3 -I - "$@"; }
case "$M" in
  0) ;;
  1) sed -i '' 's|^if ! STA_SCRIPT="\$STATE/launch-aftermath.sh" STA_GAME_EXE=|if ! STA_SCRIPT="$GAME_ROOT/launch-aftermath.sh" STA_GAME_EXE=|' "$S" ;;
  2) sed -i '' '/^put "\$GAME_ROOT\/tools\/fit-wrapper.sh" /d' "$S" ;;
  3) sed -i '' 's|^  local tmp="\$2.new.\$\$"$|  local tmp="$2.new.$$"; [ -e "$2" ] \&\& return 0|' "$S" ;;
  4) sed -i '' 's|^  if cp "\$1" "\$tmp" \&\& chmod 755 "\$tmp" \&\& mv -f "\$tmp" "\$2"; then return 0; fi$|  if cp "$1" "$2" \&\& chmod 755 "$2"; then return 0; fi|' "$S" ;;
  5) sed -i '' 's|^put "\$GAME_ROOT/launch-aftermath.sh" |rm -f "$STATE/runs/kept.log"; put "$GAME_ROOT/launch-aftermath.sh" |' "$S" ;;
  6) sed -i '' 's|^if \[ -n "\$h" \] \&\& kill -0 "\$h" 2>/dev/null; then$|if false; then|' "$S" ;;
  7) sed -i '' 's/^  if \[ "\${STA_VIA_INSTALLER:-0}" != 1 \] || \[ "\$h" != "\$PPID" \]; then$/  if true; then/' "$S" ;;
  8) sed -i '' 's/^  if \[ "\${STA_VIA_INSTALLER:-0}" != 1 \] || \[ "\$h" != "\$PPID" \]; then$/  if [ "${STA_VIA_INSTALLER:-0}" != 1 ]; then/' "$S" ;;
  9) sed -i '' 's|^if \[ -n "\${STA_APP:-}" \]; then bash "\$REPO/common/make-launcher-app.sh" --dest "\$(dirname "\$APP")" |if [ -n "${STA_APP:-}" ]; then bash "$REPO/common/make-launcher-app.sh" |' "$S" ;;
  10) sed -i '' 's/^    own_folder "\$d" || /    true || /' "$S" ;;
  11) sed -i '' '/^if \[ -n "\$WRAPPER" \] && game_running; then /d' "$S" ;;
  12) sed -i '' '/^  \[ "\$ROSETTA" = 1 \] || exit 1$/{N;s/.*/  :/;}' "$S" ;;
  13) sed -i '' 's/^  case "\$(dirname "\$1")" in "\$HOME\/Applications"|\/Applications) return 0 ;; esac$/  return 0/' "$S" ;;
  14) sed -i '' '/^Your saves: /{N;d;}' "$S" ;;
  15) sed -i '' '/^put "\$REPO\/common\/wrappers.sh" "\$STATE\/wrappers.sh"$/d' "$S" ;;
  16) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
i = s.index('if [ -n "$WRAPPER" ]; then\n  fit\n'); j = s.index("\nfi\n", i) + 4
blk = s[i:j]; s = s[:i] + s[j:]
a = 'CL_RC=0; CL_OUT="$(l1w_close_say "$WRAPPER")" || CL_RC=$?; closing_said\n'
assert s.count(a) == 1
s = s.replace(a, blk + a)
open(p, "w").write(s)
PY
     ;;
  17) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = 'for f in "$REPO/common/wrappers.sh"; do\n'
i = s.index(a); j = s.index("done\n", i) + 5
s = s[:i] + s[j:]
open(p, "w").write(s)
PY
     ;;
  18) sed -i '' 's/^  if \[ "\$rc" = 2 \]; then echo "  !! Setup stops here/  if false; then echo "  !! Setup stops here/' "$S" ;;
  19) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = "# --- the game's app, built to run that copy\n"
assert s.count("\nstamp_step\n") == 1 and s.count(a) == 1
s = s.replace("\nstamp_step\n", "\n").replace(a, "stamp_step\n" + a)
open(p, "w").write(s)
PY
     ;;
  20) sed -i '' 's|^  echo "  !! The game.s app was not built\. The lines above say why\."$|  stamp_step; echo "  !! The app was not built."|' "$S" ;;
  21) perl -pi -e 's/^  if printf \x27%s\\n\x27 "\$2" > "\$t" 2>\/dev\/null && mv -f "\$t" "\$1" 2>\/dev\/null; then return 0; fi$/  if printf \x27%s\\n\x27 "\$2" > "\$1" 2>\/dev\/null; then : > "\$t"; return 0; fi/' "$T/repo/common/updates.sh" ;;
  22) sed -i '' '/^put "\$REPO\/common\/updates.sh" "\$L1_UPDATE_DIR\/updates.sh"$/d' "$S" ;;
  23) sed -i '' '/^put_line "\$L1_UPDATE_DIR" "\$STATE\/update-dir"$/d' "$S" ;;
  24) sed -i '' 's/^    own_folder "\$d" || { echo "  !! \$(tilde "\$d") is not a folder of your own that only you can write to; setup will not keep its record /    true || { echo "  !! $(tilde "$d") is not a folder of your own that only you can write to; setup will not keep its record /' "$S" ;;
  25) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = 'for f in "$REPO/common/paths.sh" "$REPO/common/updates.sh" "$REPO/common/games.tsv"; do\n'
i = s.index(a); j = s.index("done\n", i) + 5
s = s[:i] + s[j:]
open(p, "w").write(s)
PY
     ;;
  26) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = 'put "$REPO/common/updates.sh" "$L1_UPDATE_DIR/updates.sh"\n'; b = '\nrm -f "$OUT"\n'
assert s.count(a) == 1 and s.count(b) == 1
s = s.replace(a, "").replace(b, b + a)
open(p, "w").write(s)
PY
     ;;
  27) sed -i '' '/^unrecorded_games$/d' "$S" ;;
  28) sed -i '' 's|^\(  \*) say "14unch3r" "not built .*\); launcher_stays ;;$|\1; launcher_stamp; launcher_stays ;;|' "$S" ;;
  29) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = 'launcher_stamp() {\n  [ -z "${STA_APP:-}" ] || return 0\n'
assert s.count(a) == 1
s = s.replace(a, 'launcher_stamp() {\n')
open(p, "w").write(s)
PY
     ;;
  30) sed -i '' 's|^  old="\$(l1u_stamp_of_launcher)" \|\| return 0$|  old="$(l1u_stamp_of_launcher)" \|\| old=v0.0.0|' "$S" ;;
  31) sed -i '' 's|^  \[ "\$old" != - \] \&\& l1u_newer "\$tree" "\$old" \|\| return 0$|  [ "$old" != - ] \|\| return 0|' "$S" ;;
  32) sed -i '' 's|^  4) signed_window "\$SIGNED_APP" "\$SIGNED_CAME" ;;$|  4) signed_window "$SIGNED_APP" "$SIGNED_CAME"; launcher_stamp ;;|' "$S" ;;
  33) sed -i '' '/^  4) signed_window /d' "$S" ;;
  34) sed -i '' 's|^  ready="\$(l1u_signed_ready)"$|  ready=ready|' "$S" ;;
  35) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = ' is used"; fi\n  [ -z "${STA_APP:-}" ] || return 0\n'
assert s.count(a) == 1
s = s.replace(a, ' is used"; fi\n')
open(p, "w").write(s)
PY
     ;;
  36) sed -i '' 's#^CL_RC=0; CL_OUT="\$(l1w_close_say "\$WRAPPER")" || CL_RC=\$?; closing_said$#: not closed#' "$S" ;;
  37) sed -i '' 's#^\(  \[ "\$CL_RC" != 1 \] || { .*copies anything\."\); exit 1; }$#\1; }#' "$S" ;;
  38) sed -i '' 's#^CL_OUT="\$(l1w_close_say "\$WRAPPER" --check)"#CL_OUT="$(l1w_close_say "$WRAPPER")"#' "$S" ;;
  39) sed -i '' 's/^  \[ -z "\$WRAPPER" \] || fit --check$/  [ -z "$WRAPPER" ] || fit/' "$S" ;;
  40) sed -i '' 's/^    5) FIT_NOTE=\(.*\) ;;$/    5) FIT_NOTE=\1; printf "%s\\n" "$FIT_NOTE"; exit 0 ;;/' "$S" ;;
  41) sed -i '' 's/^    \*) echo "  !! The game.s wrapper could not be fitted .*; exit 1 ;;$/    *) ;;/' "$S" ;;
  42) sed -i '' 's/^if \[ -n "\$WRAPPER" \] && game_running; then /if game_running; then /' "$S" ;;
  43) sed -i '' 's/^    3) echo "  !! Setup stops here, before it copies anything\. .*; exit 3 ;;$/    3) ;;/' "$S" ;;
  44) sed -i '' '/^\[ -z "\$FIT_NOTE" \] || printf /d' "$S" ;;
  45) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
i = s.index('if [ -n "$WRAPPER" ]; then\n  fit\n'); j = s.index("\nfi\n", i) + 4
blk = s[i:j]; s = s[:i] + s[j:]
a = 'put_line "$L1_UPDATE_DIR" "$STATE/update-dir"\n'
assert s.count(a) == 1
s = s.replace(a, a + blk)
open(p, "w").write(s)
PY
     ;;
  46) sed -i '' 's/^\[ -z "\$WRAPPER" \] || WINEPREFIX=.*$/WINEPREFIX=""/' "$S" ;;
  47) sed -i '' 's|^SIGNED_BEFORE="\$( \. .*|SIGNED_BEFORE=""|' "$S" ;;
  48) sed -i '' 's/^  if SIGNED_APP=\(.*\); then \[ -n "\$SIGNED_BEFORE" \] || SIGNED_CAME=1$/  if SIGNED_APP=\1; then :/' "$S" ;;
  49) sed -i '' "/^case \"\$rc\" in 0|4) grep '^14unch3r (signed): ' /d" "$S" ;;
  *) echo "REFUSED: no mutant $M"; exit 2 ;;
esac
if [ "$M" != 0 ]; then
  case "$M" in
    21) cmp -s "$REPO/common/updates.sh" "$T/repo/common/updates.sh" && { echo "REFUSED: mutant $M did not apply"; exit 2; }
        bash -n "$T/repo/common/updates.sh" || { echo "REFUSED: mutant $M does not parse"; exit 2; } ;;
    *) cmp -s "$HERE/scripts/setup.sh" "$S" && { echo "REFUSED: mutant $M did not apply"; exit 2; } ;;
  esac
  bash -n "$S" || { echo "REFUSED: mutant $M does not parse"; exit 2; }
fi

# --- the stubs
stub() { printf '#!/bin/bash\n%s\n' "$2" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
stub sysctl '[ "$*" = "-n hw.optional.arm64" ] && { echo "${STUB_ARM:-1}"; exit 0; }; exec /usr/sbin/sysctl "$@"'
stub sw_vers 'echo "${STUB_OS:-27.2.1}"'
stub arch 'exit "${STUB_ROSETTA_RC:-0}"'
# the game is process 4242 when STUB_GAME=1, and STUB_GAME_FILE is the one file it holds open; ps records every call
stub pgrep 'case "$*" in "-f Aftermath64\\.exe") [ "${STUB_GAME:-0}" = 1 ] && { echo 4242; exit 0; } ;; esac; exit 1'
stub lsof '[ "$1" = -p ] && [ "$2" = 4242 ] && echo "wine64 4242 player cwd REG 1,2 3 4 ${STUB_GAME_FILE:-}"; exit 0'
stub ps "echo \"\$*\" >> \"$T/ps.calls\"; echo 'Aftermath64.exe --made-up'"; : > "$T/ps.calls"
stub xcrun 'exit 1'
stub osascript 'exit 0'
stub open "echo \"\$*\" >> \"$T/open.calls\""; : > "$T/open.calls"   # a setup opens nothing (QT10)

H="$T/home"; STATE="$T/state"; APP="$T/apps/Surviving the Aftermath.app"
W="$H/Applications/wrapper-684450.app"; PFX="$W/Contents/SharedSupport/prefix"
GAMEDIR="$PFX/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath"
mkdir -p "$GAMEDIR" "$T/apps" "$W/Contents/SharedSupport/wine/bin"
printf '#!/bin/sh\nexit 0\n' > "$W/Contents/SharedSupport/wine/bin/wine64"; chmod 755 "$W/Contents/SharedSupport/wine/bin/wine64"
# the game's marker (docs/plans/wrapper-names.md, 3.1): a case about something else meets a wrapper setup leaves under its name
printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string><key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>684450</integer></dict></plist>' > "$W/Contents/Info.plist"
run() {   # <args...>: setup's exit code; its output in $T/out. The caller sets STUB_* and STA_VIA_INSTALLER
  : > "$T/calls"; : > "$T/fitcalls"
  (cd "$T" && PATH="$T/bin:$PATH" HOME="$H" STA_STATE="$STATE" STA_APP="$APP" STA_GAME_EXE="${GEXE_GIVEN-$GAMEDIR/Aftermath64.exe}" /bin/bash "$S" "$@") > "$T/out" 2>&1 < /dev/null
  echo $?
}
fitcalls() { cat "$T/fitcalls"; }
nfit() { wc -l < "$T/fitcalls" | tr -d ' '; }
SYS="drive_c/windows/system32/ntdll.dll"   # a file of the prefix a running game holds open
copies() { ls -A "$STATE" 2>/dev/null | grep -c -E '^launch-aftermath\.sh$|^tools$'; }
ino() { stat -f %i "$1" 2>/dev/null; }

# --- this Mac alone
check "--mac-only on a ready Mac: exit 0" "$(run --mac-only):$(grep -c 'OK (tested)' "$T/out")" "0:1"
check "  ...--yes and --check are taken" "$(run --mac-only --yes --check)" 0
check "  ...without Rosetta: exit 1" "$(STUB_ROSETTA_RC=1 run --mac-only):$(grep -c 'Rosetta 2  *MISSING' "$T/out")" "1:1"
check "  ...on an Intel Mac: exit 3, its own words, and none about D3DMetal" "$(STUB_ARM=0 run --mac-only):$(grep -c 'Intel processor' "$T/out"):$(grep -c 'D3DMetal' "$T/out")" "3:1:0"
check "  ...below macOS 14: a caution in DXMT's words, and exit 0" "$(STUB_OS=13.6.1 run --mac-only):$(grep -c 'below the minimum of DXMT, the graphics layer (macOS 14)' "$T/out"):$(grep -c 'CAUTION' "$T/out")" "0:1:1"
check "  ...on a macOS not tested: a caution, and exit 0" "$(STUB_OS=15.2 run --mac-only):$(grep -c 'CAUTION' "$T/out")" "0:1"
check "  ...and nothing was copied or built by any of them, and fit was not run" "$(copies):$([ -e "$APP" ] && echo app || echo none):$(wc -l < "$T/calls" | tr -d ' '):$(nfit)" "0:none:0:0"
check "an unknown option is exit 2" "$(run --desktop)" 2
check "--check says what it would do and changes nothing" "$(run --check):$(grep -c 'would copy the launcher' "$T/out"):$(copies):$([ -e "$APP" ] && echo app || echo none)" "0:1:0:none"
check "  ...fit was run once, with --check, on a wrapper not closed yet" "$(fitcalls)" "fit[--check] mode=755 copied=no"

# --- the whole of it
mkdir -p "$STATE/runs" "$STATE/backup"; echo "a run" > "$STATE/runs/kept.log"; echo "a save" > "$STATE/backup/kept.sav"
before="$(cd "$STATE" && find runs backup -type f -exec shasum {} + | shasum | cut -c1-12)"
rc=$(run)
check "setup on a ready Mac: exit 0" "$rc:$(grep -c '^=== setup complete ===$' "$T/out")" "0:1"
check "  ...the launcher is in the state folder, the same bytes" "$(cmp -s "$HERE/launch-aftermath.sh" "$STATE/launch-aftermath.sh" && echo same)" same
check "  ...and so is fit-wrapper.sh, under tools/" "$(cmp -s "$G/tools/fit-wrapper.sh" "$STATE/tools/fit-wrapper.sh" && echo same)" same
check "  ...fit was run once, with no option, on a wrapper already closed to other accounts, before anything was copied" "$(fitcalls)" "fit[] mode=700 copied=no"
check "  ...the app's program names that copy" "$(grep -c "^SCRIPT=\"$STATE/launch-aftermath.sh\"\$" "$APP/Contents/MacOS/launch" 2>/dev/null)" 1
check "  ...and no line of it names the folder setup ran from" "$(grep -c "$T/repo" "$APP/Contents/MacOS/launch" 2>/dev/null)" 0
check "  ...runs/ and backup/ are untouched, their files included" "$(cd "$STATE" && find runs backup -type f -exec shasum {} + | shasum | cut -c1-12)" "$before"
check "  ...the 14unch3r builder was called, to build beside the app" "$(cat "$T/calls")" "make-launcher-app --dest $T/apps"
check "  ...and nothing was built in the real place" "$(ls -A "$H/Applications" | tr '\n' ' ')" "wrapper-684450.app "
check "  ...no temporary copy is left in the state folder" "$(find "$STATE" -name '*.new.*' | wc -l | tr -d ' ')" 0
check "  ...the closing line names the app, and for an app in a scratch folder says no more" "$(grep -c "^The game:   $APP\$" "$T/out"):$(grep -c 'Spotlight' "$T/out")" "1:0"
check "  ...the lines about the saves close the block" "$(grep -c "^Your saves: in the game's wrapper\. Steam Cloud carries them to your other computers; a wrapper that is removed\$" "$T/out"):$(tail -n 1 "$T/out")" "1:            takes its own copy with it."
check "a macOS below 14 does not stop a whole run: the caution, and exit 0" "$(STUB_OS=13.6.1 run):$(grep -c 'below the minimum of DXMT' "$T/out"):$(grep -c '^=== setup complete ===$' "$T/out")" "0:1:1"
check "  ...the lines that say how to update speak of a checkout" "$(grep -c '^To update:  after  git pull , run  bash surviving-the-aftermath/scripts/setup.sh  again\.$' "$T/out")" 1

# --- an older copy is replaced, by a rename and not in place
echo "an older launcher" > "$STATE/launch-aftermath.sh"; echo "an older tool" > "$STATE/tools/fit-wrapper.sh"
i1="$(ino "$STATE/launch-aftermath.sh")"; i2="$(ino "$STATE/tools/fit-wrapper.sh")"
rc=$(run)
check "an older copy of each is replaced" "$rc:$(cmp -s "$HERE/launch-aftermath.sh" "$STATE/launch-aftermath.sh" && echo same):$(cmp -s "$G/tools/fit-wrapper.sh" "$STATE/tools/fit-wrapper.sh" && echo same)" "0:same:same"
check "  ...by a rename: neither file is the one that was there" "$([ "$(ino "$STATE/launch-aftermath.sh")" != "$i1" ] && echo new):$([ "$(ino "$STATE/tools/fit-wrapper.sh")" != "$i2" ] && echo new)" "new:new"
check "14unch3r not built is not a problem" "$(WINDOW_RC=3 run):$(grep -c '14unch3r  *not built' "$T/out")" "0:1"

# --- what stops it, with nothing copied
refused() {   # <name> <want rc> <words>: after a run the caller made, the copies are still the older ones
  check "$1" "$rc:$(grep -c -- "$3" "$T/out"):$(cat "$STATE/launch-aftermath.sh")" "$2:1:an older launcher"
}
echo "an older launcher" > "$STATE/launch-aftermath.sh"
rc=$(STUB_GAME=1 STUB_GAME_FILE="$PFX/$SYS" run); refused "the game running in this wrapper stops it with exit 3" 3 "The game is running"
check "  ...before fit was run" "$(nfit)" 0
rc=$(STUB_GAME=1 STUB_GAME_FILE="/dev/null" run)
check "  ...a process that only names Aftermath64.exe does not" "$rc" 0
rc=$(STUB_GAME=1 STUB_GAME_FILE="$T/other/wrapper-684450.app/Contents/SharedSupport/prefix/$SYS" run)
check "  ...nor does the game in another wrapper" "$rc" 0
rc=$(STUB_GAME=1 STUB_GAME_FILE="$PFX-old/$SYS" run)
check "  ...nor the game in a prefix whose path only begins like this one's" "$rc" 0
check "  ...and setup read no command line" "$(wc -l < "$T/ps.calls" | tr -d ' ')" 0
echo "an older launcher" > "$STATE/launch-aftermath.sh"
sleep 300 & OTHER=$!
ln -s "$OTHER" "$PFX/.launcher.lock"
rc=$(run); refused "a lock held by a live process stops it with exit 3" 3 "is using the game's wrapper (process $OTHER)"
rc=$(STA_VIA_INSTALLER=1 run); refused "  ...and so does that lock with STA_VIA_INSTALLER=1: it is not the parent's" 3 "is using the game's wrapper"
rm -f "$PFX/.launcher.lock"
# the installer's own lock: a parent process that holds the lock and runs setup as its child
parent() {   # <STA_VIA_INSTALLER value or "">: setup run by a shell whose own process number is in the lock
  : > "$T/calls"
  (cd "$T" && PATH="$T/bin:$PATH" HOME="$H" STA_STATE="$STATE" STA_APP="$APP" STA_GAME_EXE="$GAMEDIR/Aftermath64.exe" VIA="$1" LOCKF="$PFX/.launcher.lock" S="$S" \
     /bin/bash -c 'ln -s "$$" "$LOCKF"; if [ -n "$VIA" ]; then STA_VIA_INSTALLER="$VIA" /bin/bash "$S"; else /bin/bash "$S"; fi; rc=$?; rm -f "$LOCKF"; exit $rc') > "$T/out" 2>&1 < /dev/null
  echo $?
}
rc=$(parent ""); refused "the parent's lock without STA_VIA_INSTALLER stops it with exit 3" 3 "is using the game's wrapper"
rc=$(parent 1)
check "run by the installer, its parent holding the lock: it goes on" "$rc:$(cmp -s "$HERE/launch-aftermath.sh" "$STATE/launch-aftermath.sh" && echo same)" "0:same"
check "  ...and the lines that say how to update speak of the installer" "$(grep -c '^To update:  open the installer again\.$' "$T/out")" 1
( : ) & dead=$!; wait "$dead" 2>/dev/null
ln -s "$dead" "$PFX/.launcher.lock"
check "a lock left by a process that is gone does not stop it" "$(run)" 0
rm -f "$PFX/.launcher.lock"; kill "$OTHER" 2>/dev/null; wait "$OTHER" 2>/dev/null; OTHER=""

echo "an older launcher" > "$STATE/launch-aftermath.sh"
chmod 777 "$STATE"
rc=$(run); refused "a state folder others can write to is refused" 1 "is not a folder of your own that only you can write to"
chmod 755 "$STATE"; chmod 775 "$STATE/tools"
rc=$(run); refused "  ...and so is a tools folder the group can write to" 1 "is not a folder of your own that only you can write to"
chmod 755 "$STATE/tools"
mkdir -p "$T/rootbin"; printf '#!/bin/sh\n[ "$1" = -u ] && { echo 0; exit 0; }\nexec /usr/bin/id "$@"\n' > "$T/rootbin/id"; chmod +x "$T/rootbin/id"
(cd "$T" && PATH="$T/rootbin:$T/bin:$PATH" HOME="$H" STA_STATE="$STATE" STA_APP="$APP" /bin/bash "$S") > "$T/out" 2>&1 < /dev/null; rc=$?
refused "root is refused" 1 "as root"
rm -f "$G/tools/fit-wrapper.sh"
rc=$(run); refused "with fit-wrapper.sh gone from setup's own files it stops, and copies nothing" 1 "setup's own files are missing"
cp "$FITSTUB" "$G/tools/fit-wrapper.sh"

# --- a state folder that is not there yet is made, for this user alone to write to
rm -rf "$STATE"
rc=$(run)
check "a state folder that is not there is made, and only its owner can write to it" "$rc:$(stat -f %Lp "$STATE"):$(stat -f %Lp "$STATE/tools")" "0:755:755"

# --- "also in Spotlight and Launchpad" only where that is true (docs/plans/first-run-findings.md, 2.8)
rc=$( : > "$T/calls"; (cd "$T" && PATH="$T/bin:$PATH" HOME="$H" STA_STATE="$STATE" STA_APP="$H/Applications/Surviving the Aftermath.app" STA_GAME_EXE="$GAMEDIR/Aftermath64.exe" /bin/bash "$S") > "$T/out" 2>&1 < /dev/null; echo $?)
check "an app in ~/Applications: the closing line says it is also in Spotlight and Launchpad" "$rc:$(grep -c '^The game:   ~/Applications/Surviving the Aftermath\.app, also in Spotlight and Launchpad$' "$T/out")" "0:1"
rm -rf "$H/Applications/Surviving the Aftermath.app"
spot() { ( HOME="$H"; eval "$(awk '/^in_spotlight\(\) \{/ { p = 1 } p { print } p && /^\}$/ { exit }' "$S")"; in_spotlight "$1" && echo yes || echo no ); }
check "  ...the function that decides it: /Applications yes, ~/Applications yes" "$(spot "/Applications/A Game.app"):$(spot "$H/Applications/A Game.app")" "yes:yes"
check "  ...a folder inside one of them, a scratch folder, the home folder: no" "$(spot "/Applications/Games/A Game.app"):$(spot "$T/apps/A Game.app"):$(spot "$H/A Game.app")" "no:no:no"

# --- game_running is the launcher's own, word for word: one line in each
check "game_running equals the launcher's" "$(grep -c '^game_running() ' "$S"):$(grep '^game_running() ' "$S")" "1:$(grep '^game_running() ' "$HERE/launch-aftermath.sh")"

# --- no wrapper on this Mac, a wrapper that is not marked, and two marked alike (the plan's 3.5; WT4b, WT15)
H1="$H"; A1="$APP"
H="$T/home2"
mkw2() {   # <name> [unmarked]: in $H, a wrapper with the game in it; W2 is its path
  W2="$H/Applications/$1"; local g="$W2/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath" mark=""
  mkdir -p "$W2/Contents/SharedSupport/wine/bin" "$g"; : > "$g/Aftermath64.exe"
  printf '#!/bin/sh\nexit 0\n' > "$W2/Contents/SharedSupport/wine/bin/wine64"; chmod 755 "$W2/Contents/SharedSupport/wine/bin/wine64"
  [ "${2:-}" = unmarked ] || mark='<key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>684450</integer>'
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' "<plist version=\"1.0\"><dict><key>CFBundleName</key><string>Steambuild Metal</string>$mark</dict></plist>" > "$W2/Contents/Info.plist"
}
home2() { rm -rf "$H" "$STATE" "$APP"; mkdir -p "$H/Applications"; }
home2
rc=$(GEXE_GIVEN="$T/absent/Aftermath64.exe" STUB_GAME=1 STUB_GAME_FILE="$PFX/$SYS" run)
check "no wrapper: setup goes on, fit is not run, and the game running in some wrapper does not stop it" "$rc:$(nfit):$(grep -c '^=== setup complete ===$' "$T/out"):$(grep -c 'unbound variable' "$T/out")" "0:0:1:0"
rc=$(GEXE_GIVEN="$T/absent/Aftermath64.exe" STUB_GAME=1 STUB_GAME_FILE="$PFX/$SYS" WINEPREFIX="$PFX" run)
check "  ...nor when the caller's own WINEPREFIX names the prefix that game runs in: with no wrapper the game is not asked for" "$rc:$(grep -c 'The game is running' "$T/out")" "0:0"
check "  ...the app is built with no prefix, so the test for a running game is left to the launcher" \
  "$(plutil -extract L1Prefix raw -o - "$APP/Contents/Info.plist" 2>/dev/null || echo none):$(grep -c '^PREFIX=""$' "$APP/Contents/MacOS/launch")" "none:1"
check "WT15 the deployed wrappers.sh is there, the same bytes as the repo's" "$(cmp -s "$REPO/common/wrappers.sh" "$STATE/wrappers.sh" && echo same)" same
home2; mkw2 wrapper-684450.app
check "  ...and with it the launcher's folder finds a marked wrapper" "$(run):$(HOME="$H" bash "$STATE/wrappers.sh" find game 684450)" "0:$W2"
home2; mkw2 "Some Wrapper.app" unmarked
check "(a wrapper with the game in it and no marker is the one the resolver finds)" "$(HOME="$H" bash "$T/repo/common/wrappers.sh" find game 684450)" "$W2"
rc=$(STUB_FIT_RC=2 STUB_FIT_SAY="  !! This is not the wrapper of Surviving the Aftermath." run)
check "a wrapper found that is not marked: fit's 2, its line said, and setup stops with 1 before any copy" \
  "$rc:$(grep -c '^  !! This is not the wrapper of Surviving the Aftermath\.$' "$T/out"):$(grep -c 'could not be fitted (exit 2)\. Setup stops here, before it copies anything\.$' "$T/out"):$(copies):$([ -e "$APP" ] && echo app || echo none)" "1:1:1:0:none"
home2; mkw2 wrapper-684450.app; mv "$T/repo/common/wrappers.sh" "$T/wr.aside"
check "wrappers.sh missing: exit 1 in the own-files words, before any call of the resolver" \
  "$(run):$(grep -c "^  !! setup's own files are missing (.*common/wrappers.sh)" "$T/out"):$(grep -c 'command not found' "$T/out")" "1:1:0"
mv "$T/wr.aside" "$T/repo/common/wrappers.sh"
home2; mkw2 wrapper-684450.app; APP="$T/apps/Foreign.app"; mkdir -p "$APP/Contents/SharedSupport"
rc=$(run)
check "the app builder failing: exit 1, the launcher and wrappers.sh deployed, and it finds the wrapper" \
  "$rc:$([ -f "$STATE/launch-aftermath.sh" ] && [ -f "$STATE/wrappers.sh" ] && echo deployed):$(HOME="$H" bash "$STATE/wrappers.sh" find game 684450 2>/dev/null)" "1:deployed:$W2"
rm -rf "$T/apps/Foreign.app"; APP="$A1"
home2; mkw2 wrapper-684450.app; mkw2 twin.app
check "WT4b two wrappers marked alike: exit 1, setup's line, nothing copied, fit not run" \
  "$(run):$(grep -c "^  !! Setup stops here, before it changes anything: two wrappers carry the game's marker" "$T/out"):$(copies):$(nfit)" "1:1:0:0"
H="$H1"

# --- the record of which version this game was set up from (docs/plans/built-in-update.md, 3.1 and 3.3; UT5 and
# "UT5, also"). The clock is L1_UPDATE_NOW; the tree's version is the first version heading of its CHANGELOG.md.
# Each case has a home, a state folder and an app folder of its own.
TAB="$(printf '\t')"
NOW=1800000000; NOW2=1800000777; VER=v0.4.2; HEX=0123456789abcdef0123456789abcdef01234567
PLIST1='<?xml version="1.0" encoding="UTF-8"?>'
mk3() {   # <name>: sets H, STATE, APP, UPD and UPDT; the home holds a marked wrapper with the game in it
  H="$T/home-$1"; STATE="$T/state-$1"; APP="$T/apps-$1/Surviving the Aftermath.app"; mkdir -p "$T/apps-$1"
  local w="$H/Applications/wrapper-684450.app"
  mkdir -p "$w/Contents/SharedSupport/wine/bin" "$w/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath"
  printf '#!/bin/sh\nexit 0\n' > "$w/Contents/SharedSupport/wine/bin/wine64"; chmod 755 "$w/Contents/SharedSupport/wine/bin/wine64"
  : > "$w/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath/Aftermath64.exe"
  printf '%s\n' "$PLIST1" '<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string><key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>684450</integer></dict></plist>' > "$w/Contents/Info.plist"
  UPD="$(HOME="$H" bash "$T/repo/common/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"
  UPDT="~${UPD#"$H"}"   # as setup prints it
}
other() {   # [noprogram]: in $H, a Cities: Skylines II wrapper under its new name, marked, with the game's program in it
  local a="$H/Applications/wrapper-949230.app"; local g="$a/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Cities Skylines II"
  mkdir -p "$a/Contents/SharedSupport/wine/bin" "$g"
  printf '#!/bin/sh\nexit 0\n' > "$a/Contents/SharedSupport/wine/bin/wine64"; chmod 755 "$a/Contents/SharedSupport/wine/bin/wine64"
  [ "${1:-}" = noprogram ] || : > "$g/Cities2.exe"
  printf '%s\n' "$PLIST1" '<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string><key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>949230</integer></dict></plist>' > "$a/Contents/Info.plist"
}
stampof() { cat "$UPD/installed/684450" 2>/dev/null; }
stateof() { HOME="$H" bash "$UPD/updates.sh"; }   # the deployed tool, asked as a launcher or the window asks it
snapu() { if [ -d "$UPD" ]; then (cd "$UPD" && { find . | LC_ALL=C sort; find . -type f -exec shasum {} +; } | shasum | cut -c1-12); else echo none; fi; }
has() { if [ -e "$1" ]; then echo yes; else echo no; fi; }
o() { grep -c -- "$1" "$T/out"; }
mk3 u1; : > "$T/calls.tool"
check "UT5 a setup that finishes: exit 0, and the stamp holds checkout, the tree's version, no commit and the time" \
  "$(L1_UPDATE_NOW=$NOW run):$(stampof)" "0:checkout${TAB}$VER${TAB}-${TAB}$NOW"
check "UT5 ...the deployed updates.sh is byte for byte the tree's, and nothing written beside a place is left" \
  "$(cmp -s "$T/repo/common/updates.sh" "$UPD/updates.sh" && echo same):$(find "$UPD" "$STATE" -name '*.new.*' -o -name '.put.*' | wc -l | tr -d ' ')" "same:0"
check "UT5 ...update-dir beside the launcher holds the folder's path, one line" "$(cat "$STATE/update-dir"):$(wc -l < "$STATE/update-dir" | tr -d ' ')" "$UPD:1"
check "UT5 ...the folders setup made are the user's own: no group or other may write" "$(stat -f %Lp "$UPD"):$(stat -f %Lp "$UPD/installed")" "755:755"
check "UT5, also: updates.sh was there when the 14unch3r builder was called" "$(cat "$T/calls.tool")" there
check "UT5 ...a checkout's state is manual, with checkout as its detail" "$(stateof)" "manual${TAB}$VER${TAB}-${TAB}checkout"
check "UT5 ...nothing is said of another game, none being set up here, and the lines about the saves still close the block" \
  "$(o 'was set up by an older version'):$(tail -n 1 "$T/out")" "0:            takes its own copy with it."
ln "$UPD/installed/684450" "$T/keep.stamp"
check "UT5 with L1_FETCHED_REF=release and L1_FETCHED_COMMIT: the stamp holds release and that commit" \
  "$(L1_FETCHED_REF=release L1_FETCHED_COMMIT=$HEX L1_UPDATE_NOW=$NOW2 run):$(stampof)" "0:release${TAB}$VER${TAB}$HEX${TAB}$NOW2"
check "UT5 ...written beside its place and renamed: a second name of the old stamp still holds the old line" "$(cat "$T/keep.stamp")" "checkout${TAB}$VER${TAB}-${TAB}$NOW"
check "UT5 ...with no offer fetched yet the state is unknown" "$(stateof)" "unknown${TAB}$VER${TAB}-${TAB}-"
check "UT5 with L1_FETCHED_REF=v0.2.0: that line in the stamp, and the state is manual with it as the detail" \
  "$(L1_FETCHED_REF=v0.2.0 L1_UPDATE_NOW=$NOW run):$(stampof | cut -f1,4):$(stateof)" "0:v0.2.0${TAB}$NOW:manual${TAB}$VER${TAB}-${TAB}v0.2.0"
# a setup that fails or stops writes no stamp, and leaves an older one as it was
old="$(stampof)"; keep="$APP"; APP="$T/apps-u1/Foreign.app"; mkdir -p "$APP/Contents/SharedSupport"
check "UT5 the app's builder failing: exit 1, the older stamp as it was" "$(L1_UPDATE_NOW=$NOW2 run):$(stampof)" "1:$old"
APP="$keep"
check "UT5 the game running (exit 3): the older stamp as it was" "$(L1_UPDATE_NOW=$NOW2 STUB_GAME=1 STUB_GAME_FILE="$H/Applications/wrapper-684450.app/Contents/SharedSupport/prefix/$SYS" run):$(stampof)" "3:$old"
before="$(snapu)"
check "UT5 --check and --mac-only on a home that has a record: every file of it as it was" \
  "$(L1_UPDATE_NOW=$NOW2 run --check):$(L1_UPDATE_NOW=$NOW2 run --mac-only):$(snapu)" "0:0:$before"
mk3 u2; APP="$T/apps-u2/Foreign.app"; mkdir -p "$APP/Contents/SharedSupport"
check "UT5 the app's builder failing on a new install: exit 1, no stamp" "$(run):$(has "$UPD/installed/684450")" "1:no"
mk3 u3
check "UT5 the game running on a new install (exit 3): nothing of the record is made" \
  "$(STUB_GAME=1 STUB_GAME_FILE="$H/Applications/wrapper-684450.app/Contents/SharedSupport/prefix/$SYS" run):$(has "$UPD"):$(has "$STATE/update-dir")" "3:no:no"
check "UT5 --check on a new install: no record folder, no update-dir, nothing copied" "$(run --check):$(has "$UPD"):$(has "$STATE/update-dir"):$(copies)" "0:no:no:0"
check "UT5 --mac-only: the same" "$(run --mac-only):$(has "$UPD"):$(has "$STATE")" "0:no:no"
# the record's folders are the user's own, or setup stops before it copies anything
NOTOWN='is not a folder of your own that only you can write to; setup will not keep its record of versions there\.$'
mk3 u4; mkdir -p "$UPD"; chmod g+w "$UPD"
check "UT5 a record folder the group can write to: exit 1, said, nothing copied and nothing made in it" \
  "$(run):$(o "^  !! $UPDT $NOTOWN"):$(copies):$(ls -A "$UPD" | wc -l | tr -d ' ')" "1:1:0:0"
mk3 u5; mkdir -p "$UPD/installed"; chmod o+w "$UPD/installed"
check "UT5 ...installed/ in it writable by others: the same" "$(run):$(o "^  !! $UPDT/installed $NOTOWN"):$(copies):$(has "$UPD/updates.sh")" "1:1:0:no"
mk3 u6; mkdir -p "$T/rec-u6"; chmod 777 "$T/rec-u6"
check "UT5 ...L1_UPDATE_DIR naming a folder inside one that others can write to: the same, and that folder stays empty" \
  "$(L1_UPDATE_DIR="$T/rec-u6/_update" run):$(o "^  !! $T/rec-u6 $NOTOWN"):$(copies):$(ls -A "$T/rec-u6" | wc -l | tr -d ' ')" "1:1:0:0"
chmod 755 "$T/rec-u6"
check "UT5 ...made the user's own, the record goes there, and update-dir names it" \
  "$(L1_UPDATE_DIR="$T/rec-u6/_update" run):$(has "$T/rec-u6/_update/installed/684450"):$(cat "$STATE/update-dir"):$(has "$UPD")" "0:yes:$T/rec-u6/_update:no"
# a stamp that cannot be written is said, and changes no exit code
mk3 u10; mkdir -p "$UPD/installed"; chmod 555 "$UPD/installed"
check "UT5 installed/ cannot be written to: the sentence, with the home folder as ~, no stamp, and setup's exit code is kept" \
  "$(run):$(o "^  !! This version could not be recorded ($UPDT/installed/684450)\. 14unch3r will not offer updates for this game\.\$"):$(has "$UPD/installed/684450"):$(o '^=== setup complete ===$')" "0:1:no:1"
chmod 755 "$UPD/installed"
# setup's own files: where the record is, its tool and the table of games
mk3 u7
for gone in paths.sh updates.sh games.tsv signed-app.sh; do
  mv "$T/repo/common/$gone" "$T/$gone.aside"
  check "UT5 common/$gone missing from the tree: exit 1 in the own-files words, and nothing copied" \
    "$(run):$(o "^  !! setup's own files are missing (.*common/$gone). Open the installer again, or run setup from a whole checkout\.\$"):$(grep -cE 'command not found|No such file' "$T/out"):$(copies):$(has "$UPD")" "1:1:0:0:no"
  check "UT5 ...with --mac-only that run is outside the check: exit 0" "$(run --mac-only):$(o "setup's own files")" "0:0"
  mv "$T/$gone.aside" "$T/repo/common/$gone"
done
# the closing words name every other game that is set up on this Mac and has no stamp
OLDER='was set up by an older version\. Paste its installer line once, so that it gets updates too\.$'
mk3 u8; other
check "UT5 another game set up with no stamp: named in the closing words, by its title in the tree's table, last" \
  "$(run):$(o "^Cities: Skylines II $OLDER"):$(o "$OLDER"):$(tail -n 1 "$T/out" | cut -c1-19)" "0:1:1:Cities: Skylines II"
check "UT5, also: its wrapper variable naming a path that does not exist: still named" "$(CS2_WRAPPER="$T/no-such.app" run):$(o "^Cities: Skylines II $OLDER")" "0:1"
sed -i '' "s/${TAB}Cities: Skylines II${TAB}/${TAB}A Title From The Table${TAB}/" "$T/repo/common/games.tsv"
check "UT5 ...the title is the third field of that ID's row" "$(run):$(o "^A Title From The Table $OLDER")" "0:1"
cp "$REPO/common/games.tsv" "$T/repo/common/games.tsv"
printf 'release\t%s\t-\t100\n' "$VER" > "$UPD/installed/949230"
check "UT5 ...a game that has a stamp is not named" "$(run):$(o "$OLDER")" "0:0"
mk3 u9; other noprogram
check "UT5 ...a wrapper without the game's program is not a game set up: not named" "$(run):$(o "$OLDER")" "0:0"
H="$H1"; APP="$A1"; STATE="$T/state"

# --- 14unch3r's own stamp (docs/plans/launcher-first-install.md, 3.5; LFT5): the file `launcher` of the record's
# folder, written on the line after a build of the window that worked into ~/Applications, and by nothing else.
# Every run above names the app's place with STA_APP, where the window is built beside it and no stamp is written:
# runh names none, so the app and the window go to the scratch home's Applications.
runh() {   # <args...>: setup with no STA_APP; its exit code, its output in $T/out
  : > "$T/calls"
  (cd "$T" && PATH="$T/bin:$PATH" HOME="$H" STA_STATE="$STATE" /bin/bash "$S" "$@") > "$T/out" 2>&1 < /dev/null
  echo $?
}
lstampof() { cat "$UPD/launcher" 2>/dev/null; }
lsum() { if [ -e "$UPD/launcher" ]; then shasum < "$UPD/launcher" | cut -c1-12; else echo none; fi; }
older() { mkdir -p "$UPD/installed"; printf 'release\t%s\t%s\t100\n' "$1" "$HEX" > "$UPD/launcher"; }   # <version>
STAYS='^      14unch3r stays at v0\.0\.9\. It will go on offering this update until it can be built: the line above says why\.$'
mk3 l1
check "LFT5 a setup whose window builder exits 0, the app in ~/Applications: the launcher's stamp holds checkout, the tree's version, no commit and the time" \
  "$(L1_UPDATE_NOW=$NOW runh):$(lstampof):$(cat "$T/calls")" "0:checkout${TAB}$VER${TAB}-${TAB}$NOW:make-launcher-app "
check "LFT5 ...nothing is said of a version that stays or of a stamp not written, and nothing written beside a place is left" \
  "$(o '14unch3r stays at'):$(o 'could not be recorded'):$(find "$UPD" -name '.put.*' | wc -l | tr -d ' ')" "0:0:0"
check "LFT5 with L1_FETCHED_REF=release and L1_FETCHED_COMMIT: it holds release and that commit, and the state is unknown at the tree's version" \
  "$(L1_FETCHED_REF=release L1_FETCHED_COMMIT=$HEX L1_UPDATE_NOW=$NOW2 runh):$(lstampof):$(stateof)" "0:release${TAB}$VER${TAB}$HEX${TAB}$NOW2:unknown${TAB}$VER${TAB}-${TAB}-"
# with STA_APP the window is built in another folder: nothing of the launcher's stamp is written; nor by --check or --mac-only
keep="$(lsum)"
check "LFT5 with STA_APP set, the builder exiting 0 with --dest: the launcher's stamp as it was" \
  "$(L1_UPDATE_NOW=$NOW run):$(cut -d' ' -f1,2 "$T/calls"):$([ "$(lsum)" = "$keep" ] && echo same):$(lstampof | cut -f4)" "0:make-launcher-app --dest:same:$NOW2"
before="$(snapu)"
check "LFT5 --check and --mac-only, with no STA_APP: every file of the record as it was" \
  "$(L1_UPDATE_NOW=$NOW runh --check):$(L1_UPDATE_NOW=$NOW runh --mac-only):$(snapu)" "0:0:$before"
mk3 l1b
check "LFT5 with STA_APP set on a new install: the game's stamp is written and no launcher's stamp" "$(run):$(has "$UPD/installed/684450"):$(has "$UPD/launcher"):$(o 'could not be recorded')" "0:yes:no:0"
# a build that failed leaves an older stamp as it is, and says so; the setup's exit code and the game's own stamp are as ever
for wrc in 3 1; do
  mk3 "l2-$wrc"; older v0.0.9; old="$(lsum)"
  check "LFT5 the window builder exits $wrc with an older launcher stamp there: exit 0, that stamp byte for byte, the game's own stamp written" \
    "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW WINDOW_RC=$wrc runh):$([ "$(lsum)" = "$old" ] && echo same):$(stampof | cut -f1,2,4)" "0:same:release${TAB}$VER${TAB}$NOW"
  check "LFT5 ...the line that 14unch3r stays at its version is said once, right after the not-built line, and setup completes" \
    "$(o "$STAYS"):$(grep -A1 '14unch3r  *not built' "$T/out" | tail -n 1 | grep -c "$STAYS"):$(o '^=== setup complete ===$')" "1:1:1"
  check "LFT5 ...and the installed version stays the launcher's older one" "$(stateof)" "unknown${TAB}v0.0.9${TAB}-${TAB}-"
done
mk3 l3
check "LFT5 the same with no older stamp: no launcher's stamp, no such line, the game's own stamp written" \
  "$(L1_UPDATE_NOW=$NOW WINDOW_RC=3 runh):$(has "$UPD/launcher"):$(o '14unch3r stays at'):$(stampof | cut -f2,4)" "0:no:0:$VER${TAB}$NOW"
mk3 l4; older "$VER"; old="$(lsum)"
check "LFT5 a stamp at this tree's own version and a build that failed: the stamp as it was, and no such line (no update is held back)" \
  "$(WINDOW_RC=3 runh):$([ "$(lsum)" = "$old" ] && echo same):$(o '14unch3r stays at')" "0:same:0"
mk3 l5; older v0.0.9; old="$(lsum)"
check "LFT5 with STA_APP set, a build that failed and an older stamp: the stamp as it was, and no such line (that window is not the one in ~/Applications)" \
  "$(WINDOW_RC=3 run):$([ "$(lsum)" = "$old" ] && echo same):$(o '14unch3r stays at')" "0:same:0"
mk3 l6; older v0.0.9
check "LFT5 a build that worked replaces an older stamp, and says nothing of staying" \
  "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW runh):$(lstampof | cut -f1,2,4):$(o '14unch3r stays at')" "0:release${TAB}$VER${TAB}$NOW:0"
mk3 l7
check "LFT5 a launcher's stamp that cannot be written (a fetched ref that is no line): said once, no stamp, and setup's exit code is kept" \
  "$(L1_FETCHED_REF='a b' runh):$(o "^  !! 14unch3r's version could not be recorded ($UPDT/launcher)\. It may go on offering an update it already has\.\$"):$(has "$UPD/launcher"):$(o '^=== setup complete ===$')" "0:1:no:1"

# --- ST13 (docs/plans/signed-app.md, 3.6): the signed 14unch3r is on this Mac, so the window's builder answers 4
mk3 s1; mkdir -p "$H/sys"; mksigned "$H/sys" 0.5.0; older v0.0.9
check "ST13 the builder exits 4: exit 0, its one line, the old stamp of 14unch3r's gone and none written, the game's own stamp written" \
  "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW WINDOW_RC=4 L1_APPLICATIONS="$H/sys" runh):$(o '14unch3r  *the signed copy at ~/sys/14unch3r.app is used$'):$(has "$UPD/launcher"):$(stampof | cut -f1,2,4)" "0:1:no:release${TAB}$VER${TAB}$NOW"
check "ST13 ...nothing is said of a window not built or of one that stays, and setup completes" \
  "$(o '14unch3r  *not built'):$(o 'stays at'):$(o '^=== setup complete ===$')" "0:0:1"
mk3 s2; mkdir -p "$H/sys"; mksigned "$H/sys" 0.5.0; older v0.0.9; old="$(lsum)"
check "ST13 with STA_APP set: the same line, and 14unch3r's old stamp is not touched" \
  "$(WINDOW_RC=4 L1_APPLICATIONS="$H/sys" run):$(o '14unch3r  *the signed copy at ~/sys/14unch3r.app is used$'):$([ "$(lsum)" = "$old" ] && echo same)" "0:1:same"

# --- QT10 and QT10b (docs/plans/launcher-in-applications.md, 3.3): the builder fetched the signed copy in this run, or
# tried to. The stand-in builder puts a signed 14unch3r where a fetch would, and says what the real one says.
mksigned "$T/plant" 0.5.0
FETCHED='14unch3r (signed): fetching the copy of v0.4.2 from the release page'
mk3 q1; mkdir -p "$H/sys"; older v0.0.9
check "QT10 the builder exits 4 and a signed copy is there that was not before: said as installed from the release page, with the builder's line about the fetch" \
  "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW WINDOW_RC=4 WINDOW_SAYS="$FETCHED" WINDOW_PLANT="$H/sys" L1_APPLICATIONS="$H/sys" runh):$(o '14unch3r  *installed at ~/sys/14unch3r.app, the signed copy from the release page$'):$(o 'is used$'):$(o "^  $FETCHED\$")" "0:1:0:1"
check "QT10 ...no stamp of 14unch3r's is left, the game's own is written, setup completes, and nothing was opened" \
  "$(has "$UPD/launcher"):$(stampof | cut -f1,2,4):$(o '^=== setup complete ===$'):$(wc -l < "$T/open.calls" | tr -d ' ')" "no:release${TAB}$VER${TAB}$NOW:1:0"
mk3 q2; mkdir -p "$H/sys"; mksigned "$H/sys" 0.5.0; older v0.0.9
check "QT10 ...and one that was there before is said as used: no stamp left, exit 0, nothing opened" \
  "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW WINDOW_RC=4 L1_APPLICATIONS="$H/sys" runh):$(o 'installed at'):$(o '14unch3r  *the signed copy at ~/sys/14unch3r.app is used$'):$(has "$UPD/launcher"):$(wc -l < "$T/open.calls" | tr -d ' ')" "0:0:1:no:0"
mk3 q3; older v0.0.9
check "QT10b the builder exits 0 after a fetch that failed: its lines about the fetch are printed and no other of its lines, the window is built, its stamp written" \
  "$(L1_FETCHED_REF=release L1_UPDATE_NOW=$NOW WINDOW_SAYS="$FETCHED
14unch3r (signed): The release v0.4.2 has no 14unch3r.dmg (GitHub answered 404).
=== building it ===" runh):$(o '^  14unch3r (signed): '):$(o 'has no 14unch3r\.dmg (GitHub answered 404)\.$'):$(o '=== building'):$(o '14unch3r  *built: one window'):$(lstampof | cut -f1,2)" "0:2:1:0:1:release${TAB}$VER"

# --- KT7 (docs/plans/wrapper-modes.md, KB4): the wrapper closed to the Mac's other accounts
S1='^  Closed to the other accounts of this Mac: ~/Applications/'
kfix() { KW="$H/Applications/wrapper-684450.app"; KE="$KW/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath/Aftermath64.exe"; chmod 666 "$KE"; }
kmodes() { stat -f %Lp "$KW" "$KE" | tr '\n' ' '; }
mk3 k1; kfix
check "KT7 --check: says it would close the wrapper, exit 0, and changes no mode" \
  "$(run --check):$(o '^  Would close ~/Applications/wrapper-684450\.app to the other accounts of this Mac: they can read what is in it and write to 1 files and folders in it\.$'):$(o "$S1"):$(kmodes)" "0:1:0:755 666 "
check "KT7 --mac-only closes nothing and says nothing of it" "$(run --mac-only):$(o 'other accounts of this Mac'):$(kmodes)" "0:0:755 666 "
check "KT7 a run closes it, and says so once, the count with it" \
  "$(run):$(o "${S1}wrapper-684450\.app\. Until now they could read what is in it and write to 1 files and folders in it\.$"):$(o "$S1"):$(kmodes)" "0:1:1:700 600 "
check "  ...a second run says nothing of it" "$(run):$(o 'other accounts of this Mac')" "0:0"
mk3 k2; kfix; chflags uchg "$KE"
check "KT7 a file that cannot be closed: said, and setup completes" \
  "$(run):$(o 'could not be closed to the other accounts of this Mac: 1 files and folders stay open'):$(o '^=== setup complete ===$')" "0:1:1"
chflags nouchg "$KE"
# the same tree with a wrappers.sh that asks for another account's number: every entry is then somebody else's
cp "$T/repo/common/wrappers.sh" "$T/w.keep"
sed 's|_l1w_close "\$1" "\$(/usr/bin/id -u)"|_l1w_close "$1" '"$(( $(/usr/bin/id -u) + 1 ))"'|' "$T/w.keep" > "$T/repo/common/wrappers.sh"
cmp -s "$T/w.keep" "$T/repo/common/wrappers.sh" && { echo "REFUSED: the wrappers.sh for another account was not made"; exit 2; }
for a in "" --check; do
  mk3 "k3$a"
  check "KT7 something in the wrapper that is not the player's${a:+, $a}: exit 1, both sentences, and nothing copied" \
    "$(run $a):$(o '^  !! Something in ~/Applications/wrapper-684450\.app does not belong to your account: '):$(o '^     Setup stops here, before it moves or copies anything\.$'):$(has "$STATE")" "1:1:1:no"
  check "  ...and fit was not run in it" "$(nfit)" 0
done
cp "$T/w.keep" "$T/repo/common/wrappers.sh"

# --- HT5: the wrapper's fitting. The stand-in answers what STUB_FIT_RC says; setup's part is what it does with the answer.
NOFIT="  >> This wrapper's Wine is not the one the video fix was made for. The intro and the menu's background stay black; the game plays."
mk3 f1
rc=$(STUB_FIT_RC=5 STUB_FIT_SAY="  Documents: the wrapper's own folder
$NOFIT" L1_UPDATE_NOW=$NOW run)
check "HT5 fit's 5: exit 0, setup complete, the app built to run the state folder's launcher, the stamp written" \
  "$rc:$(o '^=== setup complete ===$'):$(grep -c "^SCRIPT=\"$STATE/launch-aftermath.sh\"\$" "$APP/Contents/MacOS/launch" 2>/dev/null):$(stampof | cut -f1,2,4)" "0:1:1:checkout${TAB}$VER${TAB}$NOW"
check "  ...its >> line is said twice: where fit said it, and as the last line of all" "$(grep -c -F -x -e "$NOFIT" "$T/out"):$(tail -n 1 "$T/out")" "2:$NOFIT"
check "  ...and the line it said before it was said too" "$(o "^  Documents: the wrapper's own folder\$")" 1
mk3 f1b; other
rc=$(STUB_FIT_RC=5 STUB_FIT_SAY="$NOFIT" run)
check "  ...with another game to name in the closing words, the >> line is still the last" "$rc:$(o "^Cities: Skylines II $OLDER"):$(tail -n 1 "$T/out")" "0:1:$NOFIT"
mk3 f2
rc=$(STUB_FIT_RC=3 STUB_FIT_SAY="  !! Something of Wine or Steam is open in this wrapper. Quit the game and Steam, then try again. Nothing was changed." run)
check "HT5 fit's 3: its line, and setup stops with 3 before it copies anything: no state folder, no record, no app" \
  "$rc:$(o '^  !! Something of Wine or Steam is open in this wrapper\.'):$(o '^  !! Setup stops here, before it copies anything\.'):$(has "$STATE"):$(has "$UPD"):$(has "$APP")" "3:1:1:no:no:no"
for c in 1 2 9; do
  mk3 "f3-$c"
  check "HT5 fit's $c: setup stops with 1 before it copies anything" \
    "$(STUB_FIT_RC=$c run):$(o "could not be fitted (exit $c)\. Setup stops here, before it copies anything\.\$"):$(has "$STATE"):$(has "$UPD"):$(has "$APP")" "1:1:no:no:no"
done
mk3 f4
for c in 0 2 3 5; do
  check "HT5 --check with fit answering $c: fit run once with --check, its line said, setup ends 0, nothing made" \
    "$(STUB_FIT_RC=$c STUB_FIT_SAY="  fit says $c" run --check):$(fitcalls):$(o "^  fit says $c\$"):$(has "$STATE"):$(has "$UPD")" "0:fit[--check] mode=755 copied=no:1:no:no"
done
mk3 f5
check "HT5 a run: fit once, with no option, after the wrapper was closed and before any copy; then everything else" \
  "$(run):$(fitcalls):$(copies):$(has "$UPD/installed/684450")" "0:fit[] mode=700 copied=no:2:yes"
check "  ...a second run finds the copies there, and runs fit the same way" "$(run):$(fitcalls)" "0:fit[] mode=700 copied=yes"

# --- with the real fit once, on a fixture wrapper whose Documents is a link to the home folder's, as Wine makes it,
#     and which has not had the game yet (one that has had it keeps its saves where they are: tools/test-fit-wrapper.sh)
mk3 real; cp "$HERE/tools/fit-wrapper.sh" "$G/tools/fit-wrapper.sh"
RW="$H/Applications/wrapper-684450.app"; RP="$RW/Contents/SharedSupport/prefix/drive_c/users/Wineskin"
rm -f "$RW/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath/Aftermath64.exe"
mkdir -p "$RP" "$H/Documents" "$RW/Contents/SharedSupport/wine/lib/wine/x86_64-windows"; echo "the player's own file" > "$H/Documents/keep.txt"
ln -s "$H/Documents" "$RP/Documents"
plutil -replace 'Symlinks In User Folder' -integer 1 "$RW/Contents/Info.plist"
head -c 4096 /dev/zero > "$RW/Contents/SharedSupport/wine/lib/wine/x86_64-windows/mfreadwrite.dll"   # not the pinned engine's file
rc=$(run)
check "the real fit: exit 0, the wrapper has a Documents folder of its own, its link setting is off, the player's own file is where it was" \
  "$rc:$([ -d "$RP/Documents" ] && [ ! -L "$RP/Documents" ] && echo folder):$(plutil -extract 'Symlinks In User Folder' raw -o - "$RW/Contents/Info.plist"):$(cat "$H/Documents/keep.txt")" "0:folder:0:the player's own file"
check "  ...this fixture's Wine is not the pinned one: setup completed, and fit's own >> line is the last" "$(o '^=== setup complete ===$'):$(tail -n 1 "$T/out")" "1:$NOFIT"
check "  ...the deployed fit-wrapper.sh is the real one, byte for byte" "$(cmp -s "$HERE/tools/fit-wrapper.sh" "$STATE/tools/fit-wrapper.sh" && echo same)" same
check "  ...and nothing in the wrapper is open to the Mac's other accounts: a look finds nothing to close" \
  "$( ( HOME="$H"; . "$T/repo/common/wrappers.sh"; l1w_close_say "$RW" --check ) 2>&1 | wc -l | tr -d ' ')" 0
check "  ...a second run changes nothing in the wrapper and ends the same way" "$(run):$(tail -n 1 "$T/out"):$(cat "$H/Documents/keep.txt")" "0:$NOFIT:the player's own file"
mk3 realun; RW="$H/Applications/wrapper-684450.app"
printf '%s\n' "$PLIST1" '<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string></dict></plist>' > "$RW/Contents/Info.plist"
check "the real fit on a wrapper that is not marked: it refuses, and setup stops with 1 before any copy" \
  "$(run):$(o 'could not be fitted (exit 2)'):$(has "$STATE"):$(has "$UPD")" "1:1:no:no"
cp "$FITSTUB" "$G/tools/fit-wrapper.sh"
H="$H1"; APP="$A1"; STATE="$T/state"

check "the wrapper mover was never called, and setup does not name it" "$(wc -l < "$T/mover.calls" | tr -d ' '):$(grep -c 'move-wrappers' "$S")" "0:0"

echo "$fails failure(s)"
[ "$fails" = 0 ]
