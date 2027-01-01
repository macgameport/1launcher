#!/bin/bash
# test-install.sh -- scripts/install.sh on the shared core (docs/plans/surviving-the-aftermath-install.md, 3.2,
# HT4, and HT3's third leg). The installer and common/install-core.sh run from a scratch copy of the repository
# with HOME and TMPDIR at a scratch folder. setup.sh, common/make-wrapper.sh and tools/fit-wrapper.sh are stubs
# there that write to one record of calls; curl, xcode-select, xcrun, caffeinate, softwareupdate, pgrep, ps,
# lsof, sleep, sysctl, sw_vers, df and arch are stubs on PATH; a fixture wrapper's wine64 and wineserver are
# stubs too. Processes are lines in a file the pgrep, ps and lsof stubs read. No network, no Wine, no Steam,
# nothing outside the scratch folder. What the core does for every game (Steam's start, the download, the
# install's lock, the free space) is tested by the other two games' test-install.sh; here are this game's own
# step, its settings and its functions. Once, near the end, the installer runs the real setup.sh, the real
# fit-wrapper.sh and the real make-app.sh in a second scratch copy.
#   bash scripts/test-install.sh            exit 0 = every case passed
#   MUTANT=<n> bash scripts/test-install.sh   each must exit 1; 2 = the mutant did not apply
#     1 step 4 after Steam                       2 fit's 5 made a stop
#     3 fit's 1 made a go-on                     4 fit's 3 made a go-on
#     5 --check running fit without --check      6 WINEMSYNC added to the exports
#     7 the prefix test dropped from game_running   8 STA_VIA_INSTALLER not passed to setup
#     9 the marker test dropped from game_wrapper  10 ENGINE_SHA changed in the installer (HT3)
#    11 the lock taken after step 4              12 the stop before step 7 for a wrapper given removed
#    13 fit's 2 made a go-on                     14 fit-wrapper.sh dropped from the own-files list of step 7
#    15 step 4's own test of fit-wrapper.sh dropped
#    14unch3r opened at an end that worked (docs/plans/launcher-in-applications.md, 3.4, QT23;
#    docs/plans/update-ends-in-window.md, 3.1, ET6 to ET25), in the core:
#    16 the open put before the lock's release      17 "it came with this run" dropped from the rule
#    18 the built copy never opened                 19 anything at the built copy's path opened
#    20 the test of the exit code dropped           21 exit 5 counted without the game's words for it
#    22 the test of the quiet end dropped           23 the L1_UPDATE test dropped
#    24, 25, 26 each of the three sentences dropped   27 the look at the start dropped
#    28 a signed copy that was there opened only beside a built one (the rule before)
#    29 the built copy tried before the signed one  30 a failing open made the install fail
set -u
umask 022
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
LAUNCHER="$HERE/launch-aftermath.sh"
T="$(mktemp -d /tmp/sta-install-test.XXXX)"; T="$(cd "$T" && pwd -P)"   # resolved: the core resolves the wrapper's path
trap 'chflags -R nouchg "$T"; rm -rf "$T"' EXIT
M="${MUTANT:-0}"
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}

R="$T/repo"; G="$R/surviving-the-aftermath"
mkdir -p "$R/common" "$G/scripts" "$G/tools" "$T/bin" "$T/st" "$T/home/Applications" "$T/tmp"
S="$G/scripts/install.sh"; CORE="$R/common/install-core.sh"
cp "$HERE/scripts/install.sh" "$S"; cp "$REPO/common/install-core.sh" "$CORE"
: > "$G/launch-aftermath.sh"; : > "$G/make-app.sh"; : > "$R/common/make-launcher-app.sh"
cp "$REPO/common/wrappers.sh" "$REPO/common/tools.sh" "$REPO/common/paths.sh" "$REPO/common/updates.sh" "$R/common/"   # real: the core reads them
: > "$R/common/games.tsv"
# real, since the core reads them; the team is a made-up one (QT23)
sed 's/^L1S_TEAM=.*/L1S_TEAM="ABCDE12345"/' "$REPO/common/signed-app.sh" > "$R/common/signed-app.sh"; cp "$REPO/common/signed-get.sh" "$R/common/"

py() { python3 -I - "$@"; }
case "$M" in
  0) ;;
  1) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
i = s.index("# --- step 4: this game's place in the wrapper"); j = s.index("\ncore_steam 5\n")
blk = s[i:j]; s = s[:i] + s[j + 1:]
a = "core_steam 5\n"
assert s.count(a) == 1
s = s.replace(a, a + blk)
open(p, "w").write(s)
PY
     ;;
  2) sed -i '' 's/^    0|5) ;;/    0) ;; 5) exit 1 ;;/' "$S" ;;
  3) sed -i '' 's/^    \*) say "!! This game.s place in the wrapper could not be made .*; exit 1 ;;$/    *) ;;/' "$S" ;;
  4) sed -i '' 's/^    3) exit 3 ;;$/    3) ;;/' "$S" ;;
  5) sed -i '' 's/^if \[ "\$CHECK" = 1 \]; then bash "\$FIT" "\$W" --check /if [ "$CHECK" = 1 ]; then bash "$FIT" "$W" /' "$S" ;;
  6) sed -i '' 's/^export WINEDEBUG=fixme-all$/export WINEMSYNC=1 WINEDEBUG=fixme-all/' "$S" ;;
  7) sed -i '' 's/ | grep -qF "\$WINEPREFIX\/" && return 0; done; return 1; }$/ \&\& return 0; done; return 1; }/' "$S" ;;
  8) sed -i '' 's|^STA_VIA_INSTALLER=1 bash "\$SETUP" "\$@"$|bash "$SETUP" "$@"|' "$S" ;;
  9) sed -i '' 's/^  if \[ -n "\$GIVEN_WRAPPER" \] || l1w_marked "\$W" game "\$GAME_APPID"; then return 0; fi$/  return 0/' "$S" ;;
  10) sed -i '' 's/^ENGINE_SHA=afdaab97/ENGINE_SHA=bfdaab97/' "$S" ;;
  11) py "$S" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert s.count("\ncore_lock\n") == 1 and s.count("\ncore_steam 5\n") == 1
s = s.replace("\ncore_lock\n", "\n").replace("\ncore_steam 5\n", "\ncore_lock\ncore_steam 5\n")
open(p, "w").write(s)
PY
     ;;
  12) sed -i '' 's|^  if \[ "\$_app_w" != "\$W" \]; then$|  if false; then|' "$S" ;;
  13) sed -i '' 's/^    2) say "!! .* is not a wrapper this installer made.*; exit 1 ;;$/    2) ;;/' "$S" ;;
  14) sed -i '' 's|^for f in "\$SETUP" "\$GAME_ROOT/launch-aftermath.sh" "\$GAME_ROOT/make-app.sh" "\$FIT" \\$|for f in "$SETUP" "$GAME_ROOT/launch-aftermath.sh" "$GAME_ROOT/make-app.sh" \\|' "$S" ;;
  15) sed -i '' '/^\[ -e "\$FIT" \] || { say "The installer.s own files are gone/d' "$S" ;;
  16) py "$CORE" << 'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = '  open_window "$rc"\n'; b = '  [ "${INSTALL_LOCK:-0}" = 1 ] && l1u_lock_release installing'
assert s.count(a) == 1 and s.count(b) == 1
s = s.replace(a, "").replace(b, a + b)
open(p, "w").write(s)
PY
     ;;
  17) sed -i '' 's/^    if \[ -z "\${SIGNED_AT_START:-}" \]; then$/    if false; then/' "$CORE" ;;
  18) sed -i '' 's/^  elif l1s_compiled; then$/  elif false; then/' "$CORE" ;;
  19) sed -i '' 's|^  elif l1s_compiled; then$|  elif [ -d "$HOME/Applications/14unch3r.app" ]; then|' "$CORE" ;;
  20) sed -i '' '/^  { \[ "\$1" = 0 \] || { \[ "\$1" = 5 \] && \[ -n "\${WORDS_NOFIX:-}" \]; }; } || return 0$/d' "$CORE" ;;
  21) sed -i '' 's/^  { \[ "\$1" = 0 \] || { \[ "\$1" = 5 \] && \[ -n "\${WORDS_NOFIX:-}" \]; }; } || return 0$/  { [ "$1" = 0 ] || [ "$1" = 5 ]; } || return 0/' "$CORE" ;;
  22) sed -i '' '/^  \[ "\$END" != quiet \] || return 0$/d' "$CORE" ;;
  23) sed -i '' '/^  \[ "\${L1_UPDATE:-}" != 1 \] || return 0$/d' "$CORE" ;;
  24) sed -i '' 's/^        echo "14unch3r is now at \$app, the Mac.s Applications folder, .*/        :/' "$CORE" ;;
  25) sed -i '' 's/^        echo "14unch3r is now at ~\/Applications\/14unch3r\.app, .*/        :/' "$CORE" ;;
  26) sed -i '' 's/^ *echo "14unch3r opens now: it is the window that lists every game\."$/    :/' "$CORE" ;;
  27) sed -i '' '/^  SIGNED_AT_START="\$(l1s_find)" || SIGNED_AT_START=""/d' "$CORE" ;;
  28|29) K=$((M - 28)) py "$CORE" << 'PY'
import os, sys
p = sys.argv[1]; s = open(p).read()
a = '  if app="$(l1s_find)"; then\n'
assert s.count(a) == 1
if os.environ["K"] == "0": b = a + '    [ -z "${SIGNED_AT_START:-}" ] || l1s_compiled || return 0\n'
else: b = '  if l1s_compiled; then echo; echo "14unch3r opens now: it is the window that lists every game."; open "$HOME/Applications/14unch3r.app"; return 0; fi\n' + a
open(p, "w").write(s.replace(a, b))
PY
     ;;
  30) sed -i '' 's/^  open "\$app"$/  open "$app" || exit 1/' "$CORE" ;;
  *) echo "REFUSED: no mutant $M"; exit 2 ;;
esac
if [ "$M" != 0 ]; then
  cmp -s "$HERE/scripts/install.sh" "$S" && cmp -s "$REPO/common/install-core.sh" "$CORE" && { echo "REFUSED: mutant $M did not apply"; exit 2; }
  bash -n "$CORE" && bash -n "$S" || { echo "REFUSED: mutant $M does not parse"; exit 2; }
fi

# --- the fixture maker
export ST="$T/st" CALLS="$T/calls" HOME="$T/home" TMPDIR="$T/tmp"
unset L1_UPDATE_DIR L1_UPDATE_NOW L1_FETCHED_REF L1_FETCHED_COMMIT L1_DATA_ROOT STA_WRAPPER STA_STATE STA_APP   # the cases' own
GD="drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath"
mkwrap() {   # <wrapper> [steam] [game] [mark]: mark writes common/wrappers.sh's marker
  local s="$1/Contents/SharedSupport" sd
  mkdir -p "$s/prefix/drive_c/users/Wineskin" "$1/Contents/Frameworks" "$s/wine/bin" "$s/wine/lib/wine/x86_64-windows"
  cat > "$s/wine/bin/wine64" << 'X'
#!/bin/sh
echo "WINE64 $*" >> "$CALLS"
case "$*" in *SteamSetup.exe*) d="$WINEPREFIX/drive_c/Program Files (x86)/Steam"; mkdir -p "$d"; : > "$d/steam.exe" ;; esac
exit 0
X
  printf '#!/bin/sh\necho "WINESERVER $*" >> "$CALLS"\n' > "$s/wine/bin/wineserver"
  chmod +x "$s/wine/bin/wine64" "$s/wine/bin/wineserver"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string></dict></plist>\n' > "$1/Contents/Info.plist"
  case " $* " in *" mark "*) plutil -replace L1Role -string game-wrapper "$1/Contents/Info.plist"; plutil -replace L1SteamAppID -integer 684450 "$1/Contents/Info.plist" ;; esac
  chmod 755 "$1"
  sd="$s/prefix/drive_c/Program Files (x86)/Steam"
  case " $* " in *" steam "*) mkdir -p "$sd"; : > "$sd/steam.exe" ;; esac
  case " $* " in *" game "*) mkdir -p "$s/prefix/$GD"; : > "$s/prefix/$GD/Aftermath64.exe"
    printf '"AppState"\n{\n\t"appid"\t\t"684450"\n\t"StateFlags"\t\t"4"\n}\n' > "$sd/steamapps/appmanifest_684450.acf" ;; esac
}
export GD; export -f mkwrap
lockof() { readlink "$1/Contents/SharedSupport/prefix/.launcher.lock" 2>/dev/null; }

# --- the stubs in the repository copy
cat > "$G/scripts/setup.sh" << 'X'
#!/bin/bash
case " $* " in *" --mac-only "*) exit 0 ;; esac
w="${STA_WRAPPER:-/none}"
echo "SETUP $* via=${STA_VIA_INSTALLER:-} lock=$(readlink "$w/Contents/SharedSupport/prefix/.launcher.lock" 2>/dev/null) ppid=$PPID given=${L1_WRAPPER_GIVEN-unset}" >> "$CALLS"
[ -z "${STUB_SETUP_PLANT:-}" ] || { mkdir -p "$STUB_SETUP_PLANT" && cp -R "$PLANT_SRC" "$STUB_SETUP_PLANT/"; }   # as a setup whose builder fetched the signed copy
exit "${STUB_SETUP_RC:-0}"
X
cat > "$R/common/make-wrapper.sh" << 'X'
#!/bin/bash
echo "MAKE-WRAPPER $*" >> "$CALLS"
case " $* " in *" --check "*) echo "  would make the wrapper (stub)"; exit 0 ;; esac
m=""; case " $* " in *" --mark game 684450 "*) m=mark ;; esac
while [ $# -gt 0 ]; do [ "$1" = --wrapper ] && W="$2"; shift; done
mkwrap "$W" ${STUB_NEW_WRAPPER-steam game} $m
echo "  made the wrapper (stub)"
X
# the stand-in for tools/fit-wrapper.sh: the wrapper it was given, its options, who held the wrapper's lock, the
# wrapper's mode and whether Steam was in it then; it says the lines of STUB_FIT_SAY and exits STUB_FIT_RC
FITSTUB="$T/fit-stub.sh"
cat > "$FITSTUB" << 'X'
#!/bin/bash
w="$1"; shift
echo "FIT w=$w [$*] lock=$(readlink "$w/Contents/SharedSupport/prefix/.launcher.lock" 2>/dev/null) ppid=$PPID mode=$(stat -f %Lp "$w") steam=$([ -e "$w/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steam.exe" ] && echo there || echo none)" >> "$CALLS"
[ -z "${STUB_FIT_SAY:-}" ] || printf '%s\n' "$STUB_FIT_SAY"
exit "${STUB_FIT_RC:-0}"
X
cp "$FITSTUB" "$G/tools/fit-wrapper.sh"
# --- the stubs on PATH
stub() { printf '#!/bin/bash\n%s\n' "$2" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
stub curl 'echo "CURL $*" >> "$CALLS"; [ -n "${STUB_CURL_FILE:-}" ] || exit 7; while [ $# -gt 0 ]; do [ "$1" = -o ] && out="$2"; shift; done; cp "$STUB_CURL_FILE" "$out"'
stub softwareupdate 'echo "SOFTWAREUPDATE $*" >> "$CALLS"'
stub xcode-select 'echo "XCODE-SELECT $*" >> "$CALLS"; exit 0'
stub xcrun 'echo "XCRUN $*" >> "$CALLS"; exit "${STUB_XCRUN_RC:-0}"'
stub caffeinate 'exit 0'
stub osascript 'exit 0'
stub sleep 'n=$(cat "$ST/sleeps" 2>/dev/null || echo 0); n=$((n + 1)); echo "$n" > "$ST/sleeps"; exit 0'
# pgrep -f [-i] <pattern>: the process numbers of the lines the pattern matches, and exit 1 for none, as the real one would
stub pgrep 'i=""; pat=""; for a in "$@"; do [ "$a" = -i ] && i=-i; pat="$a"; done; out="$(grep -E $i -- "$pat" "$ST/procs" 2>/dev/null | cut -d" " -f1)"; [ -n "$out" ] || exit 1; echo "$out"'
stub ps 'echo "PS $*" >> "$CALLS"; p=""; for a in "$@"; do p="$a"; done; sed -n "s/^$p //p" "$ST/procs" 2>/dev/null'
stub lsof 'p=""; for a in "$@"; do p="$a"; done; cat "$ST/lsof.$p" 2>/dev/null'
stub sysctl 'echo 1'
stub sw_vers 'echo 27.2.1'
stub df 'echo "Filesystem 1024-blocks Used Available Capacity Mounted"; echo "/dev/x 999999999 1 ${STUB_DF_KB:-999999999} 1% /"'
stub arch 'exit 0'
# the signed 14unch3r (docs/plans/launcher-in-applications.md, 3.4; QT23): the tree's signed-app.sh names a made-up
# team, and codesign is a stand-in that says yes to a bundle with a signature folder; `open` is a stand-in for the
# whole suite, which records what it was given and whether the install's lock was there at that moment
printf '#!/bin/bash\nfor l; do :; done\n[ -d "$l/Contents/_CodeSignature" ]\n' > "$T/bin/l1codesign"; chmod +x "$T/bin/l1codesign"
export L1_CODESIGN="$T/bin/l1codesign"
export OPEN_UD="$(bash "$REPO/common/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"   # asked of common/paths.sh, never spelled here
stub open 'echo "OPEN $* installing=$( { [ -e "$OPEN_UD/installing" ] || [ -L "$OPEN_UD/installing" ]; } && echo held || echo none)" >> "$CALLS"; exit "${STUB_OPEN_RC:-0}"'
export PATH="$T/bin:$PATH"
[ "$(command -v open)" = "$T/bin/open" ] || { echo "REFUSED: this suite runs only with its stand-in for open first on PATH"; exit 2; }

run() {   # [VAR=value ...] -- <args>: the installer's exit code; its output in $T/out, the record in $CALLS
  local envs=()
  while [ "$1" != -- ]; do envs+=("$1"); shift; done; shift
  : > "$CALLS"; rm -f "$ST/sleeps"
  env ${envs[@]+"${envs[@]}"} /bin/bash "$S" "$@" < /dev/null > "$T/out" 2>&1
  echo $?
}
world() { rm -f "$ST/procs" "$ST"/lsof.*; }   # no process holds anything
hold() { world; echo "4242 $1" > "$ST/procs"; echo "wine64 4242 player cwd REG 1,2 3 4 $2" > "$ST/lsof.4242"; }   # <command line> <a file it holds open>
c() { grep -c -- "$1" "$CALLS"; }
o() { grep -c -- "$1" "$T/out"; }
order() { grep -oE '^(MAKE-WRAPPER|FIT|CURL|WINE64|SETUP)' "$CALLS" | uniq | tr '\n' ' '; }
snap() { (cd "$HOME" && find . | LC_ALL=C sort | shasum | cut -c1-12); }
D="$HOME/Applications/$(bash "$REPO/common/wrappers.sh" name game 684450)"; DS="$D/Contents/SharedSupport"   # the name the installer gives
fresh() { rm -rf "$D"; world; mkwrap "$D" "$@" mark; }   # the installer's own wrapper anew, marked as make-wrapper.sh --mark marks it
NOFIT="  >> This wrapper's Wine is not the one the video fix was made for. The intro and the menu's background stay black; the game plays."
BUSY="  !! Something of Wine or Steam is open in this wrapper. Quit the game and Steam, then try again. Nothing was changed."
{ printf 'MZ'; head -c 1100000 /dev/zero; printf 'Valve Corp'; } > "$T/SteamSetup.exe"

# --- nothing there: --check, then the whole install
check "(the name the installer gives its wrapper)" "$(basename "$D")" "wrapper-684450.app"
before=$(snap); rc=$(run -- --check)
check "--check with no wrapper: exit 0, steps 4 to 7 named, each as what would be done" "$rc:$(grep -c '^Step [4567] of 7' "$T/out"):$(grep -A1 '^Step [4567] of 7' "$T/out" | grep -c '^  would ')" "0:4:4"
check "  ...fit is not run, the wrapper's maker is asked with --check, and nothing is changed" "$(c '^FIT'):$(c '^MAKE-WRAPPER .*--check'):$([ "$(snap)" = "$before" ] && echo same)" "0:1:same"
rc=$(run STUB_FIT_SAY="  Documents: a folder of the wrapper's own was made
  Video fix: applied" --)
check "an install from nothing, nobody to ask: exit 0 (this installer asks nothing of its own)" "$rc" 0
cat > "$T/want" << WANT
Surviving the Aftermath for Apple Silicon Macs: the installer
You need a Steam account that owns the game, about 10 GB free, and time for a download of about 2 GB.
You can open the installer again at any point: it carries on from where it stopped.
  The Mac is kept awake while this runs.

Step 1 of 7: This Mac

Step 2 of 7: Apple's Command Line Tools
  OK

Step 3 of 7: Wine, which runs Windows programs (about 235 MB)
  made the wrapper (stub)

Step 4 of 7: This game's place in the wrapper
  Documents: a folder of the wrapper's own was made
  Video fix: applied

Step 5 of 7: Steam for Windows
  OK

Step 6 of 7: The game
  OK

Step 7 of 7: The game's app

Done. Start the game from Applications: Surviving the Aftermath, or 14unch3r.
WANT
check "  ...the whole of what it said" "$(cat "$T/out")" "$(cat "$T/want")"
cmp -s "$T/out" "$T/want" || diff "$T/out" "$T/want" | cut -c1-200
check "  ...the order: Apple's tools, the wrapper, this game's place in it, setup" "$(grep -oE '^(XCRUN|MAKE-WRAPPER|FIT|SETUP)' "$CALLS" | uniq | tr '\n' ' ')" "XCRUN MAKE-WRAPPER FIT SETUP "
check "  ...what it asks of Apple's tools is the Swift compiler" "$(c '^XCRUN -f swiftc$' | sed 's/^[1-9][0-9]*$/asked/')" asked
check "  ...the wrapper is made with this game's engine pin, under the resolver's name, and marked" \
  "$(c "^MAKE-WRAPPER --engine-url https://github.com/vitor251093/porting-kit-engines/releases/download/wineskin/WS12Wine11.0_DXMT-v0.80.tar.7z --engine-bytes 180784324 --engine-sha afdaab97e84ec7064b8fddf47192c95b18b8bbb9cc3aa4d81060a57d7b4dced0 --wrapper $D --mark game 684450\$")" 1
check "  ...fit is run once, on that wrapper, with no option, the installer holding the wrapper's lock" "$(c '^FIT'):$(grep -c "^FIT w=$D \[\] lock=\([0-9][0-9]*\) ppid=\1 " "$CALLS")" "1:1"
check "  ...setup is run by the installer, which holds the lock, with STA_VIA_INSTALLER=1, told no wrapper was given" "$(grep -c '^SETUP  via=1 lock=\([0-9][0-9]*\) ppid=\1 given=0$' "$CALLS")" 1
check "  ...the lock is released" "$(lockof "$D")" ""
rc=$(run -- --yes)
check "a second run on the finished install: exit 0, no wrapper made, fit and setup run again, --yes reaches setup" "$rc:$(c '^MAKE-WRAPPER'):$(c '^FIT'):$(c '^SETUP --yes via=1')" "0:0:1:1"
fresh steam game; rc=$(run --)
check "a wrapper that is there and open to other accounts is closed before fit works in it" "$rc:$(grep -c '^FIT .* mode=700 ' "$CALLS")" "0:1"

# --- step 4 stands after the lock and before Steam's first start
fresh; rc=$(run --)
check "step 4 comes before Steam's installer, by the record: fit, then the download" "$(order):$(grep -c '^FIT .* steam=none$' "$CALLS")" "FIT CURL :1"
fresh; rc=$(run STUB_CURL_FILE="$T/SteamSetup.exe" --)
check "  ...and with the download there: fit, the download, Steam's installer under the wrapper's own Wine" "$(order | cut -d' ' -f1-3):$(grep -c '^WINE64 .*/SteamSetup\.exe /S$' "$CALLS")" "FIT CURL WINE64:1"
check "  ...the game absent: setup is not run" "$(c '^SETUP')" 0

# --- what fit answers, and what the installer does with it
fresh steam game; rc=$(run STUB_FIT_RC=5 STUB_FIT_SAY="$NOFIT" --)
check "fit's 5: its line is printed once, the install goes on, setup runs, and it ends 0 with the closing line" \
  "$rc:$(grep -c -F -x -e "$NOFIT" "$T/out"):$(c '^SETUP'):$(o '^Done\. Start the game from Applications: Surviving the Aftermath, or 14unch3r\.$')" "0:1:1:1"
fresh; rc=$(run STUB_FIT_RC=3 STUB_FIT_SAY="$BUSY" STUB_CURL_FILE="$T/SteamSetup.exe" --)
check "fit's 3: its line, exit 3, before Steam: no download, no Wine, no setup, the lock released" \
  "$rc:$(grep -c -F -x -e "$BUSY" "$T/out"):$(c '^CURL'):$(c '^WINE64'):$(c '^SETUP'):$(lockof "$D")" "3:1:0:0:0:"
for code in 1 2 9; do
  fresh; rc=$(run STUB_FIT_RC=$code STUB_CURL_FILE="$T/SteamSetup.exe" --)
  check "fit's $code: exit 1, before Steam: no download, no Wine, no setup" "$rc:$(c '^CURL'):$(c '^WINE64'):$(c '^SETUP'):$(o '^The install stopped\.')" "1:0:0:0:1"
done
fresh; rc=$(run STUB_FIT_RC=2 --)
check "  ...fit's 2 has its own words: not a wrapper this installer made, nothing in it changed" "$(o "^  !! ~/Applications/wrapper-684450\.app is not a wrapper this installer made, so nothing in it was changed\. ")" 1
fresh; rc=$(run STUB_FIT_RC=1 --)
check "  ...and fit's 1 the general ones, with its code" "$(o "^  !! This game's place in the wrapper could not be made (exit 1)\. The lines above say why\.\$")" 1
for code in 0 1 2 3 5; do
  fresh steam game; before=$(snap); rc=$(run STUB_FIT_RC=$code STUB_FIT_SAY="  fit says $code" -- --check)
  check "--check with a wrapper, fit answering $code: fit run once with --check, its line said, the report goes on to step 7, exit 0, nothing changed" \
    "$rc:$(c '^FIT'):$(grep -c "^FIT w=$D \[--check\] lock= " "$CALLS"):$(o "^  fit says $code\$"):$(grep -c '^Step [1-7] of 7' "$T/out"):$(c '^SETUP'):$([ "$(snap)" = "$before" ] && echo same)" "0:1:1:1:7:0:same"
done

# --- QT23 (docs/plans/launcher-in-applications.md, 3.4): at an end that worked the core opens the signed 14unch3r once,
#     when the run brought it or a copy built on this Mac is still in the home's Applications folder
mksigned() {   # <folder>: a signed 14unch3r.app in it
  local c="$1/14unch3r.app/Contents"
  mkdir -p "$c/_CodeSignature" "$c/MacOS"
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.1launcher.window</string><key>CFBundleShortVersionString</key><string>0.9.0</string><key>L1Commit</key><string>0123456789abcdef0123456789abcdef01234567</string></dict></plist>' > "$c/Info.plist"
}
QS="$T/qsys"; QH="$HOME/Applications/14unch3r.app"; export PLANT_SRC="$T/plant/14unch3r.app"; mksigned "$T/plant"
qnew() { rm -rf "$QS" "$QH"; mkdir -p "$QS"; fresh steam game; }   # no 14unch3r anywhere, and an install that will finish
qcompiled() { mkdir -p "$QH/Contents/MacOS"; printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.1launcher.window</string></dict></plist>' > "$QH/Contents/Info.plist"; }
qboth() { qnew; mksigned "$QS"; qcompiled; }   # the state of (2): a signed copy there before, and a compiled one
opens() { grep '^OPEN ' "$CALLS" | tr '\n' '|'; }
line() { grep -c -F -x -e "$1" "$T/out"; }
Q_SYS="14unch3r is now at $QS/14unch3r.app, the Mac's Applications folder, and opens now. If it asks about an older copy, that is the one in your home folder's Applications folder: Move to Trash leaves one 14unch3r."
Q_HOME="14unch3r is now at ~/Applications/14unch3r.app, the Applications folder in your home folder, because this account may not change the Mac's own, and opens now. In the Finder: Go, Home, Applications."
Q_NOW="14unch3r opens now: it is the window that lists every game."
qsaid() { echo "$(line "$Q_SYS")$(line "$Q_HOME")$(line "$Q_NOW")"; }   # how often each of the three sentences was said
check "QT23 (this suite's stand-in for open is the one on PATH)" "$(command -v open)" "$T/bin/open"
qnew; rc=$(run L1_APPLICATIONS="$QS" STUB_SETUP_PLANT="$QS" --)
check "QT23 (1) the setup brought the signed copy: exit 0, it is opened once with the install's lock gone, after one sentence that says where it is" \
  "$rc:$(opens):$(qsaid):$(tail -n 1 "$T/out")" "0:OPEN $QS/14unch3r.app installing=none|:100:$Q_SYS"
qnew; rc=$(run L1_APPLICATIONS="$QS" STUB_SETUP_PLANT="$HOME/Applications" --)
check "QT23 (1) ...brought into the home's Applications folder: the sentence in that form, and that copy opened" \
  "$rc:$(opens):$(qsaid)" "0:OPEN $QH installing=none|:010"
rm -rf "$QH"
qboth; rc=$(run L1_APPLICATIONS="$QS" --)
check "QT23 (2) (ET13i) a signed copy there before and a copy built on this Mac beside it: the signed one opened once, lock gone, with the line that it opens now" \
  "$rc:$(opens):$(qsaid)" "0:OPEN $QS/14unch3r.app installing=none|:001"
qnew; mksigned "$QS"; rc=$(run L1_APPLICATIONS="$QS" --)
check "ET6 (was QT23 (3)) a signed copy there before and no other: exit 0, and after the closing line and an empty one the line that it opens now; one open, the install's lock gone" \
  "$rc:$(opens):$(qsaid):$(tail -n 3 "$T/out" | sed '1s/^Done\. Start the game from Applications: .*\.$/DONE/' | tr '\n' '|')" "0:OPEN $QS/14unch3r.app installing=none|:001:DONE||$Q_NOW|"
qnew; mksigned "$HOME/Applications"; rc=$(run L1_APPLICATIONS="$QS" --)
check "ET6b (was QT23 (4)) the signed copy lies in the home's Applications folder, there before, and nothing else: the line that it opens now, and that copy opened" \
  "$rc:$(opens):$(qsaid)" "0:OPEN $QH installing=none|:001"
rm -rf "$QH"
qboth; rc=$(run L1_APPLICATIONS="$QS" STUB_SETUP_RC=1 --)
check "QT23 (5) an install that failed, in the state of (2): nothing opened" "$([ "$rc" != 0 ] && echo stopped):$(opens):$(qsaid)" "stopped::000"
qboth; rc=$(run L1_APPLICATIONS="$QS" -- --check)
check "QT23 (6) --check, in the state of (2): nothing opened" "$rc:$(opens):$(qsaid)" "0::000"
qboth; mkdir -p "$OPEN_UD"; ln -s "$$" "$OPEN_UD/updating"; rc=$(run L1_APPLICATIONS="$QS" L1_UPDATE=1 --)
check "QT23 (7) under an update, in the state of (2): nothing opened, the update's driver does that" "$rc:$(opens):$(qsaid)" "0::000"
rm -f "$OPEN_UD/updating"
qboth; rc=$(run L1_APPLICATIONS="$QS" STUB_SETUP_RC=5 --)
check "QT23 (8) a setup that exits 5, for a game with no words for it: the install stopped, nothing opened" "$rc:$(opens):$(qsaid)" "5::000"
# ET8 to ET25 (docs/plans/update-ends-in-window.md, 3.1 and 7.2): the copy built on this Mac when no signed one is
# there, nothing for something else at its path, nothing at a quiet end, and a failing open changes nothing
qother() {   # <foreign|link|wrapper>: at the built copy's path, something that is not one
  case "$1" in
    foreign) qcompiled; sed -i '' 's/local\.1launcher\.window/com.example.other/' "$QH/Contents/Info.plist" ;;
    wrapper) qcompiled; mkdir -p "$QH/Contents/SharedSupport" ;;
    link) rm -rf "$T/qelse.app"; mkdir -p "$T/qelse.app/Contents/MacOS" "$HOME/Applications"
          printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.1launcher.window</string></dict></plist>' > "$T/qelse.app/Contents/Info.plist"
          ln -s "$T/qelse.app" "$QH" ;;
  esac
}
qnew; qcompiled; rc=$(run L1_APPLICATIONS="$QS" --)
check "ET8 no signed copy and a copy built on this Mac: exit 0, the line that it opens now, and that copy opened with the install's lock gone" \
  "$rc:$(opens):$(qsaid)" "0:OPEN $QH installing=none|:001"
for kind in foreign link wrapper; do
  qnew; qother "$kind"; rc=$(run L1_APPLICATIONS="$QS" --)
  check "ET15 no signed copy, and at the built copy's path a $kind: exit 0, nothing said, nothing opened" "$rc:$(opens):$(qsaid)" "0::000"
done
qnew; mksigned "$QS"; rc=$(run L1_APPLICATIONS="$QS" -- --no-setup)
check "ET25 --no-setup, a signed copy there before: exit 0 with no closing line, so nothing said and nothing opened" "$rc:$(opens):$(qsaid):$(o '^Done')" "0::000:0"
qnew; mksigned "$QS"; rm -rf "$D"; world; rc=$(run L1_APPLICATIONS="$QS" STA_WRAPPER="$T/qtest.app" --)
check "ET25 ...a wrapper given that the game's app does not start, a signed copy there before: exit 0, nothing said, nothing opened" \
  "$rc:$(o 'Stopped before step 7: STA_WRAPPER names another wrapper'):$(opens):$(qsaid)" "0:1::000"
rm -rf "$T/qtest.app" "$D"; world
qnew; mksigned "$QS"; rc=$(run L1_APPLICATIONS="$QS" STUB_OPEN_RC=1 --)
check "ET20i the open fails: the install's exit code is 0 all the same, and the closing line as ever" "$rc:$(opens):$(qsaid):$(o '^Done\. Start the game')" "0:OPEN $QS/14unch3r.app installing=none|:001:1"
rm -rf "$QS" "$QH"

# --- the game running: its program's name among the processes whose open files are in this wrapper's prefix
SYS="drive_c/windows/system32/ntdll.dll"
fresh steam game; hold "Aftermath64.exe --pdx-launcher-session-token=MADEUPTOKEN --paradox-account-userid=MADEUPUSER" "$DS/prefix/$SYS"; rc=$(run --)
check "the game running in this wrapper, started by the Paradox launcher: exit 3, nothing run" "$rc:$(o '^  !! The game is running\. Quit it, then open the installer again\.$'):$(c '^FIT'):$(c '^SETUP')" "3:1:0:0"
check "  ...no command line was read, and none is in what it said" "$(c '^PS '):$(o MADEUP)" "0:0"
fresh steam game; hold "$DS/prefix/$GD/Aftermath64.exe" "$DS/prefix/$GD/Aftermath64.exe"; rc=$(run --)
check "  ...and started directly, under its own path: exit 3" "$rc" 3
fresh steam game; hold "Aftermath64.exe" "$T/other/wrapper-684450.app/Contents/SharedSupport/prefix/$SYS"; rc=$(run --)
check "the game running in another wrapper does not stop it" "$rc:$(c '^SETUP')" "0:1"
fresh steam game; hold "Aftermath64.exe" "$DS/prefix-old/$SYS"; rc=$(run --)
check "  ...nor in a prefix whose path only begins like this one's" "$rc:$(c '^SETUP')" "0:1"
fresh steam game; hold "vim $DS/prefix/$GD/Aftermath64.exe.notes" "/dev/null"; rc=$(run --)
check "  ...nor does a shell that names the file" "$rc:$(c '^SETUP')" "0:1"
world

# --- the wrapper: one given, and one somebody else made
rm -rf "$D"; world; rc=$(run STA_WRAPPER="$T/given.app" --)
check "a wrapper given by STA_WRAPPER that is not the one the game's app starts: made and fitted there, stopped before step 7, exit 0" \
  "$rc:$(c "^MAKE-WRAPPER .* --wrapper $T/given.app --mark game 684450\$"):$(c "^FIT w=$T/given.app "):$(o '^  Stopped before step 7: STA_WRAPPER names another wrapper than the one the game.s app starts\.$'):$(c '^SETUP')" "0:1:1:1:0"
fresh steam game; rc=$(run STA_WRAPPER="$D" --)
check "  ...the resolver's own wrapper given by name: setup runs, told a wrapper was given" "$rc:$(grep -c '^SETUP  via=1 lock=\([0-9][0-9]*\) ppid=\1 given=1$' "$CALLS")" "0:1"
check "a relative STA_WRAPPER is exit 2, by that name" "$(run STA_WRAPPER=other.app --):$(o '^STA_WRAPPER must be an absolute path: other.app$')" "2:1"
rm -rf "$D" "$T/given.app"; world; MINE="$HOME/Applications/Mine.app"; mkwrap "$MINE" steam game; chmod 700 "$MINE"
check "(an app in ~/Applications that holds the game's program and carries no marker is what the resolver finds)" "$(bash "$R/common/wrappers.sh" find game 684450)" "$MINE"
mine="$(cd "$MINE" && { find . | LC_ALL=C sort; find . -type f -exec shasum {} +; } | shasum | cut -c1-12)"
rc=$(run --)
check "it is not taken: the installer says so once, makes its own wrapper beside it, and the install goes on" \
  "$rc:$(o '^  ~/Applications/Mine\.app holds the game, but this installer did not make it\. It is left as it is\.$'):$(c "^MAKE-WRAPPER .* --wrapper $D --mark game 684450\$"):$(c "^FIT w=$D "):$(c '^SETUP')" "0:1:1:1:1"
check "  ...nothing in it was changed, and fit was not run in it" "$(cd "$MINE" && { find . | LC_ALL=C sort; find . -type f -exec shasum {} +; } | shasum | cut -c1-12):$(c "^FIT w=$MINE ")" "$mine:0"
rc=$(run --)
check "  ...from then on the marked one is what the resolver finds: nothing is said of the other, and none is made" "$rc:$(o 'Mine\.app'):$(c '^MAKE-WRAPPER'):$(c "^FIT w=$D ")" "0:0:0:1"
rm -rf "$MINE"

# --- options, and the installer's own files
check "--desktop is exit 2 for this game" "$(run -- --desktop):$(o 'unknown option: --desktop')" "2:1"
fresh steam game
check "--no-setup stops before step 7, after fit" "$(run -- --no-setup):$(o 'Stopped before step 7, as asked'):$(c '^FIT'):$(c '^SETUP')" "0:1:1:0"
check "the own-files list of step 7 names fit-wrapper.sh" "$(grep -c '^for f in "\$SETUP" "\$GAME_ROOT/launch-aftermath.sh" "\$GAME_ROOT/make-app.sh" "\$FIT" \\$' "$S")" 1
mv "$G/tools/fit-wrapper.sh" "$T/fit.aside"
check "fit-wrapper.sh gone: exit 4 in the own-files words at step 4, nothing run" "$(run --):$(o "^  The installer's own files are gone"):$(o 'No such file'):$(c '^SETUP')" "4:1:0:0"
mv "$T/fit.aside" "$G/tools/fit-wrapper.sh"
for gone in "$G/launch-aftermath.sh" "$G/make-app.sh" "$R/common/make-launcher-app.sh" "$R/common/games.tsv" "$R/common/signed-app.sh" "$R/common/signed-get.sh"; do
  mv "$gone" "$T/own.aside"
  check "${gone#"$R/"} gone: exit 4 in the own-files words, before setup runs" "$(run --):$(o "The installer's own files are gone"):$(c '^SETUP')" "4:1:0"
  mv "$T/own.aside" "$gone"
done
# what step 7's list alone guards: a fit-wrapper.sh that was there at step 4 and is gone when setup would copy it
fresh steam game
cat > "$G/tools/fit-wrapper.sh" << 'X'
#!/bin/bash
echo "FIT w=$1 once" >> "$CALLS"; rm -f "$0"; exit 0
X
check "fit-wrapper.sh gone after step 4: exit 4 at step 7, setup not run" "$(run --):$(c '^FIT'):$(o "The installer's own files are gone"):$(c '^SETUP')" "4:1:1:0"
cp "$FITSTUB" "$G/tools/fit-wrapper.sh"
check "  ...with it back: setup runs" "$(run --):$(c '^SETUP')" "0:1"

# --- this game's settings and functions, as the plan's 3.2 lists them
setting() { sed -n "s/^$1=//p" "$S"; }
check "the settings: title, ID, folder, program, the wrapper's variable, steps, space" \
  "$(setting GAME_TITLE)|$(setting GAME_APPID)|$(setting GAME_DIR)|$(setting GAME_EXE)|$(setting WRAPPER_VAR)|$(setting STEPS)|$(setting NEED_GB)" \
  '"Surviving the Aftermath"|684450|"Surviving the Aftermath"|"Aftermath64.exe"|STA_WRAPPER|7|10'
check "  ...TAKES_DESKTOP and WORDS_NOFIX are not set" "$(grep -c -E '^(TAKES_DESKTOP|WORDS_NOFIX)=' "$S")" 0
fn() { awk -v h="$2" 'index($0, h) == 1 { p = 1 } p { print } p && /^\}$/ { exit }' "$1"; }
envof() {   # game_env run alone, in an empty environment; prints the exports that matter, then how many of the other engine's
  env -i PATH=/usr/bin:/bin /bin/bash -c "$(fn "$S" 'game_env() {')"'
    APP=/w.app; SS=/w.app/Contents/SharedSupport; game_env
    echo "$WINEPREFIX|$WINEDEBUG|$WINEDLLOVERRIDES|$SteamAppId|$SteamGameId|$SteamOverlayGameId|$WINE|${PATH%%:*}|$DYLD_FALLBACK_LIBRARY_PATH"
    export -p | grep -c -E "WINEESYNC|WINEMSYNC|D3DMETAL"'
}
check "game_env exports what the launcher sets for the wrapper, and nothing of the other engine's" "$(envof | tr '\n' '#')" \
  "/w.app/Contents/SharedSupport/prefix|fixme-all|gameoverlayrenderer64=d;gameoverlayrenderer=d;winemenubuilder.exe=d|684450|684450|684450|/w.app/Contents/SharedSupport/wine/bin/wine64|/w.app/Contents/SharedSupport/wine/bin|/w.app/Contents/Frameworks:/w.app/Contents/SharedSupport/wine/lib:/usr/lib:/usr/local/lib#0#"
# --- the launcher's own lines, word for word
blk() { awk -v a="$2" -v b="$3" 'index($0, a) == 1 { p = 1 } p { print } p && index($0, b) == 1 { exit }' "$1"; }
check "the exports equal the launcher's: six lines" "$(blk "$S" 'export WINEPREFIX=' 'export SteamAppId=' | shasum | cut -c1-12):$(blk "$S" 'export WINEPREFIX=' 'export SteamAppId=' | wc -l | tr -d ' ')" \
  "$(blk "$LAUNCHER" 'export WINEPREFIX=' 'export SteamAppId=' | shasum | cut -c1-12):6"
check "WINE is the launcher's line" "$(grep -c -x -F 'WINE="$ENGINE/bin/wine64"' "$S"):$(grep -c -x -F 'WINE="$ENGINE/bin/wine64"' "$LAUNCHER")" "1:1"
check "game_running equals the launcher's: one line in each" "$(grep -c '^game_running() ' "$S"):$(grep '^game_running() ' "$S")" "1:$(grep '^game_running() ' "$LAUNCHER")"
check "  ...and setup's" "$(grep '^game_running() ' "$S")" "$(grep '^game_running() ' "$HERE/scripts/setup.sh")"
# --- HT3, the third leg: the video fix is made for the file the installer's engine pin holds
check "HT3 ENGINE_SHA in tools/fit-wrapper.sh equals the installer's, one line in each" \
  "$(grep -c '^ENGINE_SHA=' "$S"):$(grep -c '^ENGINE_SHA=' "$HERE/tools/fit-wrapper.sh"):$(grep '^ENGINE_SHA=' "$HERE/tools/fit-wrapper.sh")" "1:1:$(grep '^ENGINE_SHA=' "$S")"
check "HT3 ...and the patch file's head names the same engine" "$(sed -n 's/^engine-sha256: //p' "$HERE/tools/mfreadwrite-shared.patch")" "$(setting ENGINE_SHA)"

# --- the parts joined: the installer with the real setup.sh, fit-wrapper.sh, make-app.sh and launcher, in a second
#     scratch copy; the window's builder is a stub that records its call, and the xcrun stub compiles nothing
R2="$T/repo2"; G2="$R2/surviving-the-aftermath"; mkdir -p "$R2/common" "$G2/scripts" "$G2/tools"
cp "$S" "$G2/scripts/install.sh"; cp "$CORE" "$R2/common/install-core.sh"   # the copy under test: its mutants apply here too
cp "$HERE/scripts/setup.sh" "$G2/scripts/"; cp "$HERE/launch-aftermath.sh" "$HERE/make-app.sh" "$G2/"; cp "$HERE/tools/fit-wrapper.sh" "$G2/tools/"
cp "$REPO/common/wrappers.sh" "$REPO/common/tools.sh" "$REPO/common/paths.sh" "$REPO/common/updates.sh" "$REPO/common/games.tsv" "$REPO/common/signed-app.sh" "$REPO/common/signed-get.sh" "$R2/common/"
cp "$R/common/make-wrapper.sh" "$R2/common/"
printf '#!/bin/bash\necho "MAKE-LAUNCHER-APP $*" >> "$CALLS"\nexit 3\n' > "$R2/common/make-launcher-app.sh"
printf '%s\n' '# Changelog' '' '## Unreleased' '' '## v0.9.1 (2026-12-22)' '' 'Words.' > "$R2/CHANGELOG.md"
S2="$G2/scripts/install.sh"
run2() { local keep="$S"; S="$S2"; run "$@"; S="$keep"; }
STATE2="$(bash "$R2/common/paths.sh" | sed -n 's/^STA_STATE=//p')"; UD2="$(bash "$R2/common/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"   # asked of common/paths.sh, never spelled here
rm -rf "$D"; world; mkdir -p "$HOME/Documents"; echo "the player's own file" > "$HOME/Documents/keep.txt"
rc=$(run2 STUB_NEW_WRAPPER=steam STUB_CURL_FILE="$T/SteamSetup.exe" --)
P2="$DS/prefix/drive_c/users/Wineskin"
check "joined, a new wrapper with Steam and no game yet: the real fit gives it a Documents folder of its own before the game is asked for" \
  "$([ -d "$P2/Documents" ] && [ ! -L "$P2/Documents" ] && echo folder):$(plutil -extract 'Symlinks In User Folder' raw -o - "$D/Contents/Info.plist" 2>/dev/null):$(c '^SETUP')" "folder:0:0"
world; mkdir -p "$DS/prefix/$GD"; : > "$DS/prefix/$GD/Aftermath64.exe"
printf '"AppState"\n{\n\t"appid"\t\t"684450"\n\t"StateFlags"\t\t"4"\n}\n' > "$DS/prefix/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_684450.acf"
rc=$(run2 --)
check "joined, the game there: exit 0, and the real setup finished under the installer's lock" "$rc:$(o '^=== setup complete ===$'):$(o '^To update:  open the installer again\.$'):$(lockof "$D")" "0:1:1:"
check "  ...the launcher, wrappers.sh and fit-wrapper.sh are in the state folder, the same bytes" \
  "$(cmp -s "$HERE/launch-aftermath.sh" "$STATE2/launch-aftermath.sh" && echo same):$(cmp -s "$REPO/common/wrappers.sh" "$STATE2/wrappers.sh" && echo same):$(cmp -s "$HERE/tools/fit-wrapper.sh" "$STATE2/tools/fit-wrapper.sh" && echo same)" "same:same:same"
APP2="$HOME/Applications/Surviving the Aftermath.app"
check "  ...the game's app is built to run that launcher, for this wrapper's prefix" \
  "$(grep -c "^SCRIPT=\"$STATE2/launch-aftermath.sh\"\$" "$APP2/Contents/MacOS/launch" 2>/dev/null):$(plutil -extract L1Prefix raw -o - "$APP2/Contents/Info.plist" 2>/dev/null)" "1:$DS/prefix"
check "  ...the version is recorded for 684450, and the window's builder was asked" "$(cut -f1,2 "$UD2/installed/684450" 2>/dev/null | tr '\t' ' '):$(c '^MAKE-LAUNCHER-APP')" "checkout v0.9.1:1"
check "  ...this fixture's Wine is not the pinned one: fit's >> line is said at step 4, where setup runs fit again, and as the last of setup's words; the closing line is Done" \
  "$(grep -c -F -x -e "$NOFIT" "$T/out"):$(grep -B2 '^Done\.' "$T/out" | head -n 1):$(tail -n 1 "$T/out")" "3:$NOFIT:Done. Start the game from Applications: Surviving the Aftermath, or 14unch3r."
check "  ...the player's own Documents folder was never touched, and nothing in the wrapper is open to other accounts" \
  "$(cat "$HOME/Documents/keep.txt"):$(ls -A "$HOME/Documents" | wc -l | tr -d ' '):$( ( . "$R2/common/wrappers.sh"; l1w_close_say "$D" --check ) 2>&1 | wc -l | tr -d ' ')" "the player's own file:1:0"
rm -rf "$D"; world; MINE="$HOME/Applications/Mine.app"; mkwrap "$MINE" steam game; chmod 700 "$MINE"
rc=$(run2 --)
check "joined, with a wrapper somebody else made beside it: the installer's own is made, fitted and set up, and the app starts that one" \
  "$rc:$(o '^=== setup complete ===$'):$(plutil -extract L1Prefix raw -o - "$APP2/Contents/Info.plist" 2>/dev/null):$([ -e "$MINE/Contents/SharedSupport/prefix/drive_c/users/Wineskin/Documents" ] && echo touched || echo untouched)" "0:1:$DS/prefix:untouched"
rm -rf "$MINE"

echo "$fails failure(s)"
[ "$fails" = 0 ]
