#!/bin/bash
# test-wrappers.sh -- common/wrappers.sh, the resolver of a game's Wine wrapper (docs/plans/wrapper-names.md,
# section 6: WT1 to WT5c, and WT12, the census of old names; and OT15 of docs/plans/wrapper-opened-directly.md, the
# census of the words that sent a player to the Steam inside a wrapper). No game, no Wine; scratch homes only.
#   bash common/test-wrappers.sh    exit 0 = every case passed
#   MUTANT=1  step 2 (the marker) removed                          WT1
#   MUTANT=2  step 1 (the player's wrapper) moved after step 2     WT2
#   MUTANT=3  steps 2 and 3 swapped                                WT3 (a)
#   MUTANT=4  the prefix test dropped from step 3                  WT3 (b)
#   MUTANT=5  the count check replaced by "take the first"         WT4
#   MUTANT=6  the symlink test removed                             WT5 (a)
#   MUTANT=7  the quarantine test removed                          WT5 (b)
#   MUTANT=8  the wine64 test removed                              WT5 (c)
#   MUTANT=9  the tests dropped from step 4                        WT5 (d)
#   MUTANT=10 the group-or-others test applied to Contents too     WT5 (e)
#   MUTANT=11 Surviving Mars's row loses its program path          WT5b (a)
#   MUTANT=12 step 4's "marked otherwise" test removed             WT5b (b)
#   MUTANT=13 a row removed from the table                         WT5c (a)
#   MUTANT=14 list printing the path as it is                      WT5c (b)
#   MUTANT=15 the prefix test dropped from incomplete              WT5c (c)
#   MUTANT=16 incomplete reading every old name                    WT5c (d)
#   MUTANT=17 an old name put back into the census copy's repatch.sh                      WT12 (a)
#   MUTANT=18 the Windows Steam's old name put back into the copy's make-steam-shortcut.sh WT12 (b)
#   MUTANT=19 the CS2 launcher's look beside itself dropped                WT15 (b)
#   MUTANT=20 the SM launcher's look beside itself dropped                 WT15 (b)
#   MUTANT=21 the badge patch's look beside itself dropped                 WT15 (b)
#   MUTANT=22 the CS2 launcher treats exit 2 as none                       WT4b
#   MUTANT=23 the SM launcher treats exit 2 as none                        WT4b
#   MUTANT=24 the badge patch treats exit 2 as none                        WT4b
#   MUTANT=25 an old update message put back into the CS2 launcher        OT15 (a)
#   MUTANT=26 the SM launcher's sign-in words put back to the old ones    OT15 (a), (c)
#   MUTANT=27 an old sentence put back into a guide                       OT15 (a)
#   MUTANT=28 a new sentence removed from the CS2 launcher                OT15 (c)
#   MUTANT=29 the line of an allow-list entry gone from a guide           OT15 (b)
# Each must exit 1.
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
REPO="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
T="$(mktemp -d /tmp/test-wrappers.XXXXXX)"; trap 'rm -rf "$T"' EXIT
W="$T/wrappers.sh"; cp "$REPO/common/wrappers.sh" "$W"
# the deployed readers (WT15, WT4b): a scratch runtime folder and a scratch state folder, each with wrappers.sh
# beside the launcher, and no checkout around them
RT="$T/rt"; SMST="$T/st"; mkdir -p "$RT/patches" "$SMST"
cp "$REPO/cities-skylines-2/launchers/launch-cs2-dxmt11.sh" "$REPO/cities-skylines-2/scripts/patch-modconflict-badge.py" "$RT/"
cp -R "$REPO/cities-skylines-2/patches/_vendor" "$RT/patches/_vendor"
cp "$REPO/surviving-mars-relaunched/launch-relaunched.sh" "$SMST/"
# WT12 runs over a scratch copy of the files git knows (tracked, and new ones not ignored), never the checkout
C="$T/census"; mkdir -p "$C"
(cd "$REPO" && git ls-files -z --cached --others --exclude-standard | while IFS= read -r -d '' f; do [ -f "$f" ] && printf '%s\0' "$f"; done \
  | tar --null -T - -cf -) | (cd "$C" && tar xf -)
mutate() { perl -0pi -e "$1" "$3"; grep -q -- "$2" "$3" || { echo "REFUSED: mutant did not apply"; exit 2; }; }
case "${MUTANT:-0}" in
  1) mutate 's/\n  l1w_by_marker "\$role" "\$id"\n/\n  L1W_COUNT=0 # MUTANT-1\n/' 'MUTANT-1' "$W" ;;
  2) mutate 's/(  # 1\. .*?)(  # 2\. .*?)(  # 3\. )/$2  # MUTANT-2\n$1$3/s' 'MUTANT-2' "$W" ;;
  3) mutate 's/(  # 2\. .*?)(  # 3\. .*?)(  # 4\. )/$2  # MUTANT-3\n$1$3/s' 'MUTANT-3' "$W" ;;
  4) mutate 's/\n    \[ -d "\$a\/Contents\/SharedSupport\/prefix" \] \|\| continue\n/\n    : # MUTANT-4\n/' 'MUTANT-4' "$W" ;;
  5) mutate 's/if \[ "\$L1W_COUNT" = 1 \]; then printf .%s\\n. "\$L1W_HITS"; return 0; fi/if [ "\$L1W_COUNT" -ge 1 ]; then printf "%s\\n" "\$L1W_HITS" | head -n 1; return 0; fi # MUTANT-5/' 'MUTANT-5' "$W" ;;
  6) mutate 's/\n  if \[ -L "\$a" \]; then echo "a symlink"; return 1; fi\n/\n  : # MUTANT-6\n/' 'MUTANT-6' "$W" ;;
  7) mutate 's/\n  if xattr -p com\.apple\.quarantine [^\n]*\n/\n  : # MUTANT-7\n/' 'MUTANT-7' "$W" ;;
  8) mutate 's/\n  if \[ ! -x "\$a\/Contents\/SharedSupport\/wine\/bin\/wine64" \][^\n]*\n/\n  : # MUTANT-8\n/' 'MUTANT-8' "$W" ;;
  9) mutate 's/\n      l1w_fails "\$a" >\/dev\/null \|\| continue\n/\n      : # MUTANT-9\n/' 'MUTANT-9' "$W" ;;
  10) mutate 's/(\n  case "\$m" in [^\n]*\n)/$1  case "\$(stat -f %Lp "\$a\/Contents" 2>\/dev\/null)" in *[2367]?|*[2367]) echo "writable by group or others"; return 1 ;; esac # MUTANT-10\n/' 'MUTANT-10' "$W" ;;
  11) mutate 's/L1W_PROGRAM="\$L1W_PROGRAM_SM" ;;/L1W_PROGRAM="" ;; # MUTANT-11/' 'MUTANT-11' "$W" ;;
  12) mutate 's/\n      \[ -z "\$\(l1w_key "\$a" L1Role\)" \] \|\| continue\n/\n      : # MUTANT-12\n/' 'MUTANT-12' "$W" ;;
  13) mutate 's/    game:3215050\)\n.*?L1W_PROGRAM_SM" ;;\n/    # MUTANT-13\n/s' 'MUTANT-13' "$W" ;;
  14) mutate 's/echo "\$role \$id \$\(l1w_tilde "\$a"\)\$note"/echo "\$role \$id \$a\$note" # MUTANT-14/' 'MUTANT-14' "$W" ;;
  15) mutate 's/if \[ -d "\$first" \] && \[ ! -d "\$first\/Contents\/SharedSupport\/prefix" \]; then/if [ -d "\$first" ] \&\& : MUTANT-15; then/' 'MUTANT-15' "$W" ;;
  16) mutate 's/(\n  \[ "\$1" = game \] && l1w_row game "\$\{2:-\}" \|\| return 1\n)/$1  while IFS= read -r first; do if [ -d "\$first" ] && [ ! -d "\$first\/Contents\/SharedSupport\/prefix" ]; then printf "%s\\n" "\$first"; return 0; fi; done <<< "\$L1W_OLD"; return 1 # MUTANT-16\n/' 'MUTANT-16' "$W" ;;
  17) printf '%s\n' 'APP="$HOME/Applications/CS2dxmt11.app"   # MUTANT-17' >> "$C/cities-skylines-2/repatch.sh" ;;
  18) printf '%s\n' 'STORE="$HOME/Applications/CS2dxmt11-pk110.app"   # MUTANT-18' >> "$C/cities-skylines-2/scripts/make-steam-shortcut.sh" ;;
  19) mutate 's/if \[ ! -f "\$_l1w\/wrappers.sh" \] && \[ -f "\$_l1w\/\$WRAPPER_GAMEDIR\/scripts\/setup.sh" \]; then/if : MUTANT-19; then/' 'MUTANT-19' "$RT/launch-cs2-dxmt11.sh" ;;
  20) mutate 's/if \[ ! -f "\$_l1w\/wrappers.sh" \] && \[ -f "\$_l1w\/\$WRAPPER_GAMEDIR\/scripts\/setup.sh" \]; then/if : MUTANT-20; then/' 'MUTANT-20' "$SMST/launch-relaunched.sh" ;;
  21) mutate 's/    if not w.is_file\(\) and \(_here \/ "setup.sh"\).is_file\(\):/    if True:  # MUTANT-21/' 'MUTANT-21' "$RT/patch-modconflict-badge.py" ;;
  22) mutate 's/  2\) die "Two wrappers carry/  9) die "Two wrappers carry/' '9) die "Two wrappers' "$RT/launch-cs2-dxmt11.sh" ;;
  23) mutate 's/  2\) die "Two wrappers carry/  9) die "Two wrappers carry/' '9) die "Two wrappers' "$SMST/launch-relaunched.sh" ;;
  24) mutate 's/    if r.returncode == 2:/    if r.returncode == 99:  # MUTANT-24/' 'MUTANT-24' "$RT/patch-modconflict-badge.py" ;;
  25) printf '%s\n' '    steam_exe_up || die "Steam exited while updating the game. Open Steam inside the wrapper, let the update finish, then relaunch."' >> "$C/cities-skylines-2/launchers/launch-cs2-dxmt11.sh" ;;
  26) mutate 's/Otherwise start the game again and sign in when Steam\x27s own sign-in window opens/Otherwise open Steam in the SM wrapper, sign in, then launch again. Was/' 'open Steam in the SM wrapper' "$C/surviving-mars-relaunched/launch-relaunched.sh" ;;
  27) printf '%s\n' 'In the Steam inside the wrapper, right-click the game.' >> "$C/surviving-mars-relaunched/INSTALL.md" ;;
  28) mutate 's/ To go on with it, start the game again and choose Update first\./ Relaunch./' 'finished. Relaunch.' "$C/cities-skylines-2/launchers/launch-cs2-dxmt11.sh" ;;
  29) mutate 's/^3\. Launch Steam inside the wrapper[^\n]*\n/3. MUTANT-29\n/m' 'MUTANT-29' "$C/cities-skylines-2/INSTALL.md" ;;
esac
cp "$W" "$RT/wrappers.sh"; cp "$W" "$SMST/wrappers.sh"
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "   got:  $2"; echo "   want: $3"; fi; }

CS2P="drive_c/Program Files (x86)/Steam/steamapps/common/Cities Skylines II/Cities2.exe"
SMP="drive_c/Program Files (x86)/Steam/steamapps/common/Project Spark/Mars.exe"
STP="drive_c/Program Files (x86)/Steam/steam.exe"
n=0
newhome() { n=$((n + 1)); H="$T/h$n"; mkdir -p "$H/Applications" "$H/SystemApplications"; }
# mkw <path> <bare|cs2|sm|steam> [<role> [<app ID>]]: a fixture wrapper, its bundle folder 755
mkw() {
  local a="$1" k="$2"
  mkdir -p "$a/Contents/SharedSupport/prefix" "$a/Contents/SharedSupport/wine/bin"
  printf '#!/bin/sh\nexit 0\n' > "$a/Contents/SharedSupport/wine/bin/wine64"; chmod 755 "$a/Contents/SharedSupport/wine/bin/wine64"
  cat > "$a/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleName</key><string>Steambuild Metal</string><key>NSBGOnly</key><string>1</string></dict></plist>
EOF
  case "$k" in
    cs2) mkdir -p "$(dirname "$a/Contents/SharedSupport/prefix/$CS2P")"; : > "$a/Contents/SharedSupport/prefix/$CS2P" ;;
    sm) mkdir -p "$(dirname "$a/Contents/SharedSupport/prefix/$SMP")"; : > "$a/Contents/SharedSupport/prefix/$SMP" ;;
    steam) mkdir -p "$(dirname "$a/Contents/SharedSupport/prefix/$STP")"; : > "$a/Contents/SharedSupport/prefix/$STP" ;;
  esac
  [ -n "${3:-}" ] && plutil -replace L1Role -string "$3" "$a/Contents/Info.plist"
  [ -n "${4:-}" ] && plutil -replace L1SteamAppID -integer "$4" "$a/Contents/Info.plist"
  chmod 755 "$a"
}
R() { env -u CS2_WRAPPER -u SM_WRAPPER HOME="$H" L1_SYSTEM_APPS="$H/SystemApplications" "$@"; }
fnd() { R bash "$W" find "$@" 2>/dev/null; echo "rc=$?"; }   # <role> [<id>]: output, then rc=<code>
oneline() { tr '\n' '|' | sed 's/|$//'; }

# --- WT1: found by its marker, whatever its name
newhome; mkw "$H/Applications/Anything At All.app" bare game-wrapper 949230; mkw "$H/Applications/Other.app" bare; mkw "$H/Applications/Third.app" cs2
check "WT1 a marked bare wrapper among unmarked apps is found" "$(fnd game 949230 | oneline)" "$H/Applications/Anything At All.app|rc=0"
check "WT1 ...and nothing for the other game" "$(fnd game 3215050 | oneline)" "rc=1"

# --- WT2: a wrapper named by the player wins, taken as it is
newhome; mkw "$H/elsewhere/mine.app" bare; mkw "$H/Applications/m.app" bare game-wrapper 949230
check "WT2 the named wrapper is printed, its trailing slash gone" "$(R CS2_WRAPPER="$H/elsewhere/mine.app/" bash "$W" find game 949230; echo "rc=$?")" "$H/elsewhere/mine.app
rc=0"
check "WT2 a named path that does not exist is printed too" "$(R CS2_WRAPPER="$H/nowhere.app" bash "$W" find game 949230)" "$H/nowhere.app"
check "WT2 SM_WRAPPER for Surviving Mars, and not for Cities: Skylines II" \
  "$(R SM_WRAPPER="$H/elsewhere/mine.app" bash "$W" find game 3215050)|$(R SM_WRAPPER="$H/elsewhere/mine.app" bash "$W" find game 949230)" "$H/elsewhere/mine.app|$H/Applications/m.app"

# --- WT3: old names, only while nothing is marked
newhome; mkw "$H/Applications/CS2dxmt11.app" bare
check "WT3 an unmarked bare CS2dxmt11.app is found" "$(fnd game 949230 | oneline)" "$H/Applications/CS2dxmt11.app|rc=0"
newhome; mkdir -p "$H/Applications/CS2dxmt11.app/Contents"; mkw "$H/Applications/CS2.app" bare
check "WT3 an old-named app with no prefix is passed over for the next name" "$(fnd game 949230 | oneline)" "$H/Applications/CS2.app|rc=0"
newhome; mkw "$H/SystemApplications/CS2dxmt11.app" bare
check "WT3 the system folder's CS2dxmt11.app, last" "$(fnd game 949230 | oneline)" "$H/SystemApplications/CS2dxmt11.app|rc=0"
newhome; mkw "$H/Applications/SurvivingMars.app" bare; mkw "$H/Applications/CS2dxmt11-pk110.app" bare
check "WT3 Surviving Mars's and the Windows Steam's old names" "$(fnd game 3215050 | oneline)|$(fnd steam | oneline)" \
  "$H/Applications/SurvivingMars.app|rc=0|$H/Applications/CS2dxmt11-pk110.app|rc=0"
newhome; mkw "$H/Applications/CS2dxmt11.app" bare; mkw "$H/Applications/zz.app" bare game-wrapper 949230
check "WT3 with a marked bare wrapper beside it, the marked one is printed" "$(fnd game 949230 | oneline)" "$H/Applications/zz.app|rc=0"
newhome; mkw "$H/Applications/CS2dxmt11.app" bare steam-wrapper
check "WT3 an old-named app marked for another role is not this game's" "$(fnd game 949230 | oneline)" "rc=1"

# --- WT4: two markers
newhome; mkw "$H/Applications/a.app" bare game-wrapper 949230; mkw "$H/Applications/b.app" bare game-wrapper 949230
out="$(R bash "$W" find game 949230 2>/dev/null)"; rc=$?; err="$(R bash "$W" find game 949230 2>&1 >/dev/null)"
check "WT4 two wrappers marked alike: exit 2, standard output empty" "$rc|$out" "2|"
check "WT4 ...both paths on standard error, with ~" "$(printf '%s\n' "$err" | grep -c '^  ~/Applications/[ab]\.app$')" 2
check "WT4 ...and the line says what to do" "$(printf '%s\n' "$err" | grep -c 'Move one to the Trash, or name the one to use in CS2_WRAPPER')" 1
check "WT4 ...nothing of the home folder's name" "$(printf '%s\n' "$err" | grep -c "$H")" 0

# --- WT5: what is not a candidate, each alone and marked
nc() {   # <label> <setup command> <the test list names>
  newhome; eval "$2"
  check "WT5 not a candidate: $1 (find)" "$(fnd game 949230 | oneline)" "rc=1"
  check "WT5 not a candidate: $1 (list names the test)" "$(R bash "$W" list | grep -c "(passed over: $3)")" 1
}
nc "a symlink to a whole marked wrapper" 'mkw "$H/real/w.app" bare game-wrapper 949230; ln -s "$H/real/w.app" "$H/Applications/w.app"' "a symlink"
nc "an app in a subfolder" 'mkw "$H/Applications/Games/w.app" bare game-wrapper 949230' "not a direct child of ~/Applications"
nc "an Info.plist that does not parse" 'mkw "$H/Applications/w.app" bare; printf "<plist><dict><key>L1Role</key><string>game-wrapper" > "$H/Applications/w.app/Contents/Info.plist"' "its Info.plist does not parse"
nc "L1Role game" 'mkw "$H/Applications/w.app" bare game 949230' "L1Role game is not a wrapper.s"
nc "no prefix" 'mkw "$H/Applications/w.app" bare game-wrapper 949230; rm -rf "$H/Applications/w.app/Contents/SharedSupport/prefix"' "no prefix"
nc "no wine64" 'mkw "$H/Applications/w.app" bare game-wrapper 949230; chmod 644 "$H/Applications/w.app/Contents/SharedSupport/wine/bin/wine64"' "no wine64"
nc "a folder writable by group" 'mkw "$H/Applications/w.app" bare game-wrapper 949230; chmod 775 "$H/Applications/w.app"' "writable by group or others"
nc "a quarantine attribute" 'mkw "$H/Applications/w.app" bare game-wrapper 949230; xattr -w com.apple.quarantine "0081;00000000;Safari;" "$H/Applications/w.app"' "quarantined"
newhome; mkw "$H/Applications/w.app" bare game-wrapper 3215050
check "WT5 not a candidate: another app ID (find)" "$(fnd game 949230 | oneline)" "rc=1"
check "WT5 ...list shows it under its own ID" "$(R bash "$W" list)" "game-wrapper 3215050 ~/Applications/w.app"
uc() {   # <label> <setup command>: an unmarked game fixture under an unknown name, alone: step 4 asks the same tests
  newhome; eval "$2"; check "WT5 step 4 passes over $1" "$(fnd game 949230 | oneline)" "rc=1"
}
uc "a symlink" 'mkw "$H/real/g.app" cs2; ln -s "$H/real/g.app" "$H/Applications/g.app"'
uc "a folder writable by group" 'mkw "$H/Applications/g.app" cs2; chmod 775 "$H/Applications/g.app"'
uc "a quarantined app" 'mkw "$H/Applications/g.app" cs2; xattr -w com.apple.quarantine "0081;00000000;Safari;" "$H/Applications/g.app"'
newhome; mkw "$H/Applications/p3.app" bare game-wrapper 949230
chmod 777 "$H/Applications/p3.app/Contents" "$H/Applications/p3.app/Contents/SharedSupport/prefix"; chmod 666 "$H/Applications/p3.app/Contents/Info.plist"
check "WT5 a candidate shaped as P3 read an installer-made wrapper (folder 755, Contents and prefix 777)" "$(fnd game 949230 | oneline)" "$H/Applications/p3.app|rc=0"

# --- WT5b: step 4
newhome; mkw "$H/Applications/Unknown Name.app" cs2
check "WT5b an unmarked game fixture under an unknown name: Cities: Skylines II" "$(fnd game 949230 | oneline)" "$H/Applications/Unknown Name.app|rc=0"
newhome; mkw "$H/Applications/Unknown Name.app" sm
check "WT5b ...and Surviving Mars" "$(fnd game 3215050 | oneline)" "$H/Applications/Unknown Name.app|rc=0"
newhome; mkw "$H/Applications/store clone.app" cs2 steam-wrapper
check "WT5b one that holds the program but is marked steam-wrapper is passed over" "$(fnd game 949230 | oneline)" "rc=1"

# --- WT5c: the table, name, list, incomplete
rows=0; missing=""
while IFS="$(printf '\t')" read -r id _; do
  case "$id" in ''|\#*) continue ;; esac
  rows=$((rows + 1))
  bash -c '. "$1"; l1w_row game "$2"' _ "$W" "$id" || missing="$missing $id"
done < "$REPO/common/games.tsv"
check "WT5c every game of games.tsv has a row in the table ($rows games)" "${missing:-none}" "none"
check "WT5c name prints the three names" "$(bash "$W" name game 949230)|$(bash "$W" name game 3215050)|$(bash "$W" name steam)" \
  "wrapper-949230.app|wrapper-3215050.app|wrapper-0.app"
check "WT5c name refuses a game with no app ID" "$(bash "$W" name game 2>/dev/null; echo "rc=$?")" "rc=1"
newhome; mkw "$H/Applications/wrapper-949230.app" cs2 game-wrapper 949230; mkw "$H/Applications/wrapper-0.app" steam steam-wrapper
plutil -replace L1RenamePending -bool true "$H/Applications/wrapper-0.app/Contents/Info.plist"; mkw "$H/Applications/CS2dxmt11.app" bare
mkdir -p "$H/Applications/Cities Skylines II.app/Contents"; printf '%s' '<plist version="1.0"><dict><key>L1Role</key><string>game</string></dict></plist>' > "$H/Applications/Cities Skylines II.app/Contents/Info.plist"
check "WT5c list prints role, app ID and ~ path of each marked wrapper, and nothing else" "$(R bash "$W" list)" \
  "steam-wrapper - ~/Applications/wrapper-0.app  (rename pending)
game-wrapper 949230 ~/Applications/wrapper-949230.app"
check "WT5c ...and nothing of the home folder's name" "$(R bash "$W" list | grep -c "$H")" 0
inc() { R bash "$W" incomplete game "$@" 2>/dev/null; echo "rc=$?"; }
newhome; mkdir -p "$H/Applications/CS2dxmt11.app/Contents"
check "WT5c incomplete: CS2dxmt11.app with no prefix is printed" "$(inc 949230 | oneline)" "$H/Applications/CS2dxmt11.app|rc=0"
newhome; mkw "$H/Applications/CS2dxmt11.app" bare
check "WT5c incomplete: exit 1 when it has a prefix" "$(inc 949230 | oneline)" "rc=1"
newhome
check "WT5c incomplete: exit 1 when it is not there" "$(inc 949230 | oneline)" "rc=1"
newhome; mkdir -p "$H/Applications/CS2.app/Contents" "$H/SystemApplications/CS2dxmt11.app/Contents"
check "WT5c incomplete: exit 1 for a CS2.app or a system-folder CS2dxmt11.app with no prefix" "$(inc 949230 | oneline)" "rc=1"
newhome; mkdir -p "$H/Applications/SurvivingMars.app/Contents"
check "WT5c incomplete: SurvivingMars.app with no prefix is printed" "$(inc 3215050 | oneline)" "$H/Applications/SurvivingMars.app|rc=0"

# --- sourced: under set -eu, twice, exporting nothing
newhome; mkw "$H/Applications/x.app" bare game-wrapper 949230
out="$(R bash -c 'set -eu; before="$(env | sort)"; . "$1"; . "$1"; p="$(l1w_find game 949230)"; after="$(env | sort)"
  [ "$before" = "$after" ] && echo "$p" || echo "exports changed"' _ "$W" 2>&1)"
check "sourced twice under set -eu, nothing exported" "$out" "$H/Applications/x.app"

# --- the one write (l1w_mark): mode kept, CFBundleName only when it is the old name, the identifier untouched
newhome; mkw "$H/Applications/old.app" bare; chmod 666 "$H/Applications/old.app/Contents/Info.plist"
P="$H/Applications/old.app/Contents/Info.plist"
plutil -replace CFBundleName -string old "$P"; plutil -replace CFBundleIdentifier -string com.oldname123.wineskin "$P"
R bash -c '. "$1"; l1w_mark "$HOME/Applications/old.app" game 949230 1 old wrapper-949230' _ "$W"
check "l1w_mark writes the marker, renames the stored name, keeps the identifier and the mode" \
  "$(plutil -extract L1Role raw "$P")|$(plutil -extract L1SteamAppID raw "$P")|$(plutil -extract L1RenamePending raw "$P")|$(plutil -extract CFBundleName raw "$P")|$(plutil -extract CFBundleIdentifier raw "$P")|$(stat -f %Lp "$P")|$(ls -A "$H/Applications/old.app/Contents" | oneline)" \
  "game-wrapper|949230|true|wrapper-949230|com.oldname123.wineskin|666|Info.plist|SharedSupport"
R bash -c '. "$1"; l1w_mark "$HOME/Applications/old.app" steam - 0 x y' _ "$W"
check "l1w_mark to the Windows Steam's role: no app ID, no pending, another stored name left alone" \
  "$(plutil -extract L1Role raw "$P")|$(plutil -extract L1SteamAppID raw "$P" 2>/dev/null || echo none)|$(plutil -extract L1RenamePending raw "$P" 2>/dev/null || echo none)|$(plutil -extract CFBundleName raw "$P")" \
  "steam-wrapper|none|none|wrapper-949230"
printf 'not a plist' > "$P"
check "l1w_mark refuses an Info.plist that does not parse, and leaves it" "$(R bash -c '. "$1"; l1w_mark "$HOME/Applications/old.app" game 949230 1 2>&1; echo "rc=$?"' _ "$W" | oneline)|$(cat "$P")" \
  "~/Applications/old.app's Info.plist does not parse|rc=1|not a plist"

# --- WT15, WT4b: the deployed readers find the wrapper with the wrappers.sh beside them, stop on two, and say so
#     when the file is gone. No Wine is started: each fixture's wine64 records every call.
WCALLS="$T/wine.calls"
rw() {   # <app>: a marked wrapper whose wine64 records its calls, with a prefix and nothing in it
  mkw "$1" bare game-wrapper "$2"
  printf '#!/bin/sh\necho "$0 $*" >> "%s"\necho wine-11.0\n' "$WCALLS" > "$1/Contents/SharedSupport/wine/bin/wine64"
}
cs2l() { : > "$WCALLS"; env -u CS2_WRAPPER HOME="$H" CS2_QUIET=0 bash "$RT/launch-cs2-dxmt11.sh" < /dev/null 2>&1; }
sml() { : > "$WCALLS"; env -u SM_WRAPPER HOME="$H" SM_QUIET=0 SM_STATE="$SMST" bash "$SMST/launch-relaunched.sh" < /dev/null 2>&1; }
badge() { env -u CS2_GAME_DIR HOME="$H" python3 "$RT/patch-modconflict-badge.py" 2>&1; }
newhome; rw "$H/Applications/marked one.app" 949230; rw "$H/Applications/marked sm.app" 3215050
check "WT15 the CS2 launcher in a runtime folder, wrappers.sh beside it, finds the marked wrapper" "$(cs2l | grep -c 'inside marked one.app')" 1
check "WT15 the SM launcher in a state folder finds its marked wrapper" "$(sml | grep -c 'marked sm.app')" 1
check "WT15 the badge patch run by hand finds the marked wrapper" "$(badge | grep -c "marked one.app/Contents/SharedSupport/prefix/.*Game.dll not found")" 1
rw "$H/Applications/second.app" 949230; rw "$H/Applications/second sm.app" 3215050
out="$(cs2l)"
check "WT4b the CS2 launcher with two marked alike: exit 1, the duplicates line, no Wine started" \
  "$(printf '%s\n' "$out" | grep -c "^ERROR: Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in CS2_WRAPPER.$"):$(wc -l < "$WCALLS" | tr -d ' ')" "1:0"
out="$(sml)"
check "WT4b the SM launcher with two marked alike: the duplicates line, no Wine started" \
  "$(printf '%s\n' "$out" | grep -c "^ERROR: Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in SM_WRAPPER.$"):$(wc -l < "$WCALLS" | tr -d ' ')" "1:0"
check "WT4b the badge patch with two marked alike: the duplicates line" "$(badge | grep -c 'two wrappers carry the game.s marker')" 1
mv "$RT/wrappers.sh" "$T/aside.sh" 2>/dev/null; rm -f "$SMST/wrappers.sh"
check "WT15 with wrappers.sh gone: the CS2 launcher stops with one plain line" "$(cs2l | grep -c '^ERROR: wrappers.sh is not beside the launcher')" 1
check "WT15 ...the SM launcher too" "$(sml | grep -c '^ERROR: wrappers.sh is not beside the launcher')" 1
check "WT15 ...and the badge patch" "$(badge | grep -c '^FAIL: wrappers.sh is not beside this file')" 1

# --- WT12: the census. Code files (no .md) that spell an old wrapper name, against the list kept here.
# The resolver's table; the one dated record; and the fixtures of tests that hold old-name behaviour on purpose
# (a Mac not moved yet, the installer's old default, a store wrapper under its old name). A new entry needs a reason.
ALLOWED="cities-skylines-2/docs/wine-bugs/measurement-engine1116.txt
cities-skylines-2/scripts/test-install.golden
cities-skylines-2/scripts/test-install.sh
cities-skylines-2/scripts/test-licence-wait-probe.sh
cities-skylines-2/scripts/test-move-install.sh
cities-skylines-2/scripts/test-setup.sh
common/test-mac-inventory.sh
common/test-move-wrappers.sh
common/test-wrappers.sh
common/wrappers.sh
surviving-mars-relaunched/scripts/test-install.sh
surviving-mars-relaunched/scripts/test-setup.sh
surviving-mars-relaunched/tools/test-engine-source.sh"
got="$(cd "$C" && grep -rlE 'CS2dxmt11|SurvivingMars(\.app|[^A-Za-z]|$)|CS2\.app' --exclude='*.md' . 2>/dev/null | sed 's#^\./##' | LC_ALL=C sort)"
check "WT12 the code files that spell an old wrapper name are the census list" "$got" "$(printf '%s\n' "$ALLOWED" | LC_ALL=C sort)"

# --- OT15 (docs/plans/wrapper-opened-directly.md, option N): no launcher, setup or install guide sends a player to
# open the Steam inside a wrapper, outside the list kept here. A direct open of a wrapper made by the installer shows
# Wineskin's window and no Steam, so such words cannot be followed there. Each entry is "<file>|<text in the line>",
# and each names a step for a wrapper before its first setup, where the wrapper's own Steam is how Steam and the
# game are installed. An entry that matches no line fails, so the list stays live.
OPEN_RE='[Oo]pen Steam inside the wrapper|[Oo]pen Steam in the .* wrapper|In the Steam inside the wrapper|[Ll]aunch Steam inside the wrapper|via Steam (inside|in) the wrapper'
OPEN_FILES="cities-skylines-2/launchers/launch-cs2-dxmt11.sh cities-skylines-2/scripts/setup.sh cities-skylines-2/INSTALL.md
surviving-mars-relaunched/launch-relaunched.sh surviving-mars-relaunched/scripts/setup.sh surviving-mars-relaunched/INSTALL.md"
OPEN_ALLOWED="cities-skylines-2/INSTALL.md|3. Launch Steam inside the wrapper and
cities-skylines-2/launchers/launch-cs2-dxmt11.sh|Install it via Steam in the wrapper (INSTALL.md step 3)
cities-skylines-2/scripts/setup.sh|install the game via Steam inside the wrapper"
strays=""; dead=""
for f in $OPEN_FILES; do
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    ok=0
    while IFS='|' read -r af at; do [ "$af" = "$f" ] && case "$l" in *"$at"*) ok=1 ;; esac; done <<< "$OPEN_ALLOWED"
    [ "$ok" = 1 ] || strays="$strays$f: ${l:0:90}
"
  done <<< "$(grep -E "$OPEN_RE" "$C/$f")"
done
while IFS='|' read -r af at; do
  grep -E "$OPEN_RE" "$C/$af" | grep -qF -- "$at" || dead="$dead$af|$at
"
done <<< "$OPEN_ALLOWED"
check "OT15 (a) no line sends a player to open the Steam inside a wrapper, outside the list" "$strays" ""
check "OT15 (b) every entry of the list matches a line" "$dead" ""
CS2L="$C/cities-skylines-2/launchers/launch-cs2-dxmt11.sh"; SML="$C/surviving-mars-relaunched/launch-relaunched.sh"
check "OT15 (c) the CS2 launcher's sign-in words name Steam's own sign-in window" "$(grep -c 'die "Steam did not auto-login.*Steam.s own sign-in window' "$CS2L")" 1
check "OT15 (c) the SM launcher's sign-in words name Steam's own sign-in window" "$(grep -c 'die "Steam did not sign in by itself.*Steam.s own sign-in window' "$SML")" 1
for L in "$CS2L" "$SML"; do
  check "OT15 (c) $(basename "$L"): an update Steam left asks for a new start and Update first" "$(grep -c 'die "Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\."' "$L")" 1
done

echo "test-wrappers: $pass passed, $fail failed"
[ "$fail" = 0 ]
