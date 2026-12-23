#!/bin/bash
# test-wrappers.sh -- common/wrappers.sh, the resolver of a game's Wine wrapper (docs/plans/wrapper-names.md,
# section 6: WT1 to WT5c, and WT12, the census of old names; OT15 of docs/plans/wrapper-opened-directly.md, the
# census of the words that sent a player to the Steam inside a wrapper; and KT1 to KT5 of
# docs/plans/wrapper-modes.md, the closing of a wrapper to the Mac's other accounts). No game, no Wine; scratch
# homes only.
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
#   MUTANT=30 the closing walk removed                                    KT1 (a)
#   MUTANT=31 the walk's go-rwx made o-rwx                                KT1 (b)
#   MUTANT=32 +022 made +002 in the walk's test                           KT1 (c)
#   MUTANT=33 the quick look says clean always                            KT1 (d)
#   MUTANT=34 the door's chmod removed                                    KT1 (e)
#   MUTANT=35 the door's test dropped from the quick look                 KT1 (f)
#   MUTANT=36 the choice of test removed, +022 always                     KT1 (g)
#   MUTANT=37 closed's count taken after the closing only                 KT1 (h)
#   MUTANT=38 the list taken without -print0 and tr                       KT1 (i)
#   MUTANT=39 the work taken out of its subshell                          KT1 (j)
#   MUTANT=40 the door's chmod moved before the walk                      KT1 (k)
#   MUTANT=41 the walk's bits made go-w                                   KT1 (l)
#   MUTANT=42 -P made -L in the closing walk                              KT2 (a)
#   MUTANT=43 ! -type l dropped from the closing walk                     KT2 (b)
#   MUTANT=44 -h dropped from the door's chmod                            KT2 (c)
#   MUTANT=45 the not-yours return made 0                                 KT3 (a)
#   MUTANT=46 --check ignored                                             KT3 (b)
#   MUTANT=47 --check's return 2 made 0                                   KT3 (c)
#   MUTANT=48 -user dropped from the closing walk                         KT3 (d)
#   MUTANT=49 the still-open reading removed                              KT4 (a)
#   MUTANT=50 the wrapper test removed                                    KT4 (b)
#   MUTANT=51 its link test removed                                       KT4 (c)
#   MUTANT=52 a reading walk's failure ignored                            KT4 (d)
#   MUTANT=53 /usr/bin/find made find                                     KT4 (e)
#   MUTANT=54 the reading after a first closing made +022                 KT4 (f)
#   MUTANT=55 pipefail removed                                            KT4 (g)
#   MUTANT=56 S1 said for "closed" alone                                  KT5 (a)
#   MUTANT=57 close_say's return made 0 always                            KT5 (b)
#   MUTANT=58 S1 said beside S2                                           KT5 (c)
#   MUTANT=59 the CS2 launcher's close-wrapper block below its first Wine line   KT9 (a)
#   MUTANT=60 its die made a go-on, in the CS2 launcher                          KT9 (c)
#   MUTANT=61 the same in the SM launcher                                        KT9 (c)
#   MUTANT=62 the block taken out of the SM launcher                             KT9
#   The third launcher, Surviving the Aftermath's (docs/plans/surviving-the-aftermath-install.md, HT8):
#   MUTANT=63 its find-wrapper block reads the checkout's wrappers.sh when deployed   WT15
#   MUTANT=64 its stop on two wrappers marked alike removed                           WT4b
#   MUTANT=65 its die made a go-on                                                    KT9 (c)
#   MUTANT=66 the block taken out of it                                               KT9
# (KT9 (b), one block changed, is common/test-launcher-parity.sh's MUTANT=39)
# Each must exit 1.
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
REPO="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
T="$(mktemp -d /tmp/test-wrappers.XXXXXX)"
trap 'chflags -R nouchg "$T" 2> /dev/null; chmod -R u+rwx "$T" 2> /dev/null; rm -rf "$T"' EXIT   # KT4 locks files
umask 022
W="$T/wrappers.sh"; cp "$REPO/common/wrappers.sh" "$W"
# the deployed readers (WT15, WT4b): a scratch runtime folder and a scratch state folder, each with wrappers.sh
# beside the launcher, and no checkout around them
RT="$T/rt"; SMST="$T/st"; STAST="$T/st-sta"; mkdir -p "$RT/patches" "$SMST" "$STAST"
cp "$REPO/cities-skylines-2/launchers/launch-cs2-dxmt11.sh" "$REPO/cities-skylines-2/scripts/patch-modconflict-badge.py" "$RT/"
cp -R "$REPO/cities-skylines-2/patches/_vendor" "$RT/patches/_vendor"
cp "$REPO/surviving-mars-relaunched/launch-relaunched.sh" "$SMST/"
cp "$REPO/surviving-the-aftermath/launch-aftermath.sh" "$STAST/"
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
  30) mutate 's{\n      /usr/bin/find -P \. -mindepth 1 ! -type l -user [^\n]*\n}{\n      : # MUTANT-30\n}' 'MUTANT-30' "$W" ;;
  31) mutate 's{chmod -h go-rwx \{\} \+}{chmod -h o-rwx {} +}' 'chmod -h o-rwx {} +' "$W" ;;
  32) mutate 's{-user "\$uid" -perm "\$bits"}{-user "\$uid" -perm "\${bits/022/002}"}' 'bits/022/002' "$W" ;;
  33) mutate 's{&& \[ -z "\$first" \] && exit 0}{; exit 0 # MUTANT-33}' 'MUTANT-33' "$W" ;;
  34) mutate 's{\n      /bin/chmod -h go-rwx \. [^\n]*\n}{\n      : # MUTANT-34\n}' 'MUTANT-34' "$W" ;;
  35) mutate 's{ -o \\\( -path \. -perm \+077 \\\) \\\) -print -quit}{ \\) -print -quit}' '+022 .) .) -print -quit' "$W" ;;
  36) mutate 's{\|\| bits=\+077 }{|| : MUTANT-36 }' 'MUTANT-36' "$W" ;;
  37) mutate 's#n=\$\(\( \$\{before%%#n=\$(( \${left%%#' 'n=$(( ${left%%' "$W" ;;
  38) mutate 's{"\$\@" -print0 2> /dev/null \| LC_ALL=C /usr/bin/tr [^|]* \|}{"\$\@" 2> /dev/null |}' '"$@" 2> /dev/null | LC_ALL=C /usr/bin/awk' "$W" ;;
  39) mutate 's{\n  \(\n    set \+e;(.*?)\n    exit "\$rc"\n  \)\n}{my $b = $1; $b =~ s/\bexit (\d)/return $1/g; qq~\n  {   # MUTANT-39\n    set +e;$b\n    return "\$rc"\n  }\n~}se' 'MUTANT-39' "$W" ;;
  40) mutate 's{(\n      /usr/bin/find -P \. -mindepth 1 ! -type l -user [^\n]*)(\n      /bin/chmod -h go-rwx \. [^\n]*)}{$2 # MUTANT-40$1}' 'MUTANT-40' "$W" ;;
  41) mutate 's{chmod -h go-rwx \{\} \+}{chmod -h go-w {} +}' 'chmod -h go-w {} +' "$W" ;;
  42) mutate 's{find -P \. (-mindepth 1 ! -type l -user)}{find -L . $1}' 'find -L . -mindepth' "$W" ;;
  43) mutate 's{(find -P \. -mindepth 1) ! -type l (-user)}{$1 $2}' 'mindepth 1 -user' "$W" ;;
  44) mutate 's{chmod -h go-rwx \. }{chmod go-rwx . }' 'chmod go-rwx \. ' "$W" ;;
  45) mutate 's{(not-yours %s\\n. "\$others"; rc=)1}{${1}0}' 'others"; rc=0' "$W" ;;
  46) mutate 's{if \[ "\$\{3:-\}" = --check \]; then}{if false; then # MUTANT-46}' 'MUTANT-46' "$W" ;;
  47) mutate 's{echo open-folder; rc=2}{echo open-folder; rc=0}; s{(open %s\\n. "\$before"; rc=)2}{${1}0}' 'before"; rc=0' "$W" ;;
  48) mutate 's{! -type l -user "\$uid" -perm}{! -type l -perm}' 'mindepth 1 ! -type l -perm "$bits" -exec' "$W" ;;
  49) mutate 's{\n      case "\$still" in [^\n]*\n}{\n      : # MUTANT-49\n}' 'MUTANT-49' "$W" ;;
  50) mutate 's{if \[ -L "\$a" \] \|\| \[ ! -d "\$a/Contents/SharedSupport/prefix" \] \|\| \[ ! -f "\$a/Contents/Info.plist" \]; then}{if [ -L "\$a" ]; then # MUTANT-50}' 'MUTANT-50' "$W" ;;
  51) mutate 's{if \[ -L "\$a" \] \|\| \[ ! -d "\$a/C}{if : MUTANT-51 && [ ! -d "\$a/C}' 'MUTANT-51' "$W" ;;
  52) mutate 's{\|\| unread=1}{|| :}g' '|| :; others=' "$W" ;;
  53) mutate 's{/usr/bin/find}{find}g' '^      find -P' "$W" ;;
  54) mutate 's{-perm "\$bits" -o -path}{-perm +022 -o -path}' 'perm +022 -o -path' "$W" ;;
  55) mutate 's{set \+e; set -o pipefail}{set +e # MUTANT-55}' 'MUTANT-55' "$W" ;;
  56) mutate 's{if \[ -n "\$shut" \]; then}{if [ -n "\$shut\${count#0}" ]; then # MUTANT-56}' 'MUTANT-56' "$W" ;;
  57) mutate 's{return "\$rc"\n}{return 0 # MUTANT-57\n}g' 'MUTANT-57' "$W" ;;
  58) mutate 's{(may need an administrator\."\n)    return "\$rc"\n}{$1    : # MUTANT-58\n}' 'MUTANT-58' "$W" ;;
  59) mutate 's/(# >>> close-wrapper .*?# <<< close-wrapper\n)(.*?# <<< rosetta-preflight\n)/$2# MUTANT-59\n$1/s' 'MUTANT-59' "$RT/launch-cs2-dxmt11.sh" ;;
  60) mutate 's/\|\| die "\$_cl The game/|| echo "MUTANT-60 \$_cl The game/' 'MUTANT-60' "$RT/launch-cs2-dxmt11.sh" ;;
  61) mutate 's/\|\| die "\$_cl The game/|| echo "MUTANT-61 \$_cl The game/' 'MUTANT-61' "$SMST/launch-relaunched.sh" ;;
  62) mutate 's/# >>> close-wrapper .*?# <<< close-wrapper\n/# MUTANT-62\n/s' 'MUTANT-62' "$SMST/launch-relaunched.sh" ;;
  63) mutate 's/if \[ ! -f "\$_l1w\/wrappers.sh" \] && \[ -f "\$_l1w\/\$WRAPPER_GAMEDIR\/scripts\/setup.sh" \]; then/if : MUTANT-63; then/' 'MUTANT-63' "$STAST/launch-aftermath.sh" ;;
  64) mutate 's/  2\) die "Two wrappers carry/  9) die "Two wrappers carry/' '9) die "Two wrappers' "$STAST/launch-aftermath.sh" ;;
  65) mutate 's/\|\| die "\$_cl The game/|| echo "MUTANT-65 \$_cl The game/' 'MUTANT-65' "$STAST/launch-aftermath.sh" ;;
  66) mutate 's/# >>> close-wrapper .*?# <<< close-wrapper\n/# MUTANT-66\n/s' 'MUTANT-66' "$STAST/launch-aftermath.sh" ;;
  29) mutate 's/^3\. Launch Steam inside the wrapper[^\n]*\n/3. MUTANT-29\n/m' 'MUTANT-29' "$C/cities-skylines-2/INSTALL.md" ;;
esac
cp "$W" "$RT/wrappers.sh"; cp "$W" "$SMST/wrappers.sh"; cp "$W" "$STAST/wrappers.sh"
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
R() { env -u CS2_WRAPPER -u SM_WRAPPER -u STA_WRAPPER HOME="$H" L1_SYSTEM_APPS="$H/SystemApplications" "$@"; }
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
check "WT5c Surviving the Aftermath's row: its variable, its program, no old name, and its wrapper's name" \
  "$(bash -c '. "$1"; l1w_row game 684450; echo "$?|$L1W_VAR|$L1W_PROGRAM|$L1W_OLD|$(l1w_name game 684450)"' _ "$W")" \
  "0|STA_WRAPPER|drive_c/Program Files (x86)/Steam/steamapps/common/Surviving the Aftermath/Aftermath64.exe||wrapper-684450.app"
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

# --- KT1 to KT5 (docs/plans/wrapper-modes.md, section 5): a wrapper closed to the Mac's other accounts. Every
#     number below was counted by hand from the fixture, never taken from a find of this file.
NL=$'\n'; UID1="$(id -u)"; UID2=$((UID1 + 1))
cl() { env HOME="$H" bash "$W" close "$@" 2>&1; echo "rc=$?"; }
clu() { env HOME="$H" bash -c '. "$1"; _l1w_close "$2" "$3" ${4:-}' _ "$W" "$@" 2>&1; echo "rc=$?"; }   # <app> <uid> [--check]
say() { env HOME="$H" bash "$W" close-say "$@" 2>&1; echo "rc=$?"; }
modes() { /usr/bin/find -P "$1" -exec stat -f '%i %Lp' {} + | LC_ALL=C sort; }   # by inode: a name may hold a line break
mode() { stat -f %Lp "$1"; }
heads() { grep -v '^  '; }   # the lines that start with a fixed word
# mkA <app>: shaped as an installer-made wrapper. Open to write: Contents, Frameworks, Logs, the prefix, drive_c,
# g775 and Info.plist (7); f777, f666, f775 and f664 (4); three odd names and the one with a line break (4): 15.
# Entries: 13 folders with the app's own, wine64, Info.plist, 7 files by mode, 4 odd names, one link: 27. With a bit
# for group or others once the door is shut: all but the door, the link and f700: 24.
mkA() {
  local a="$1" d
  mkw "$a" bare; d="$a/Contents/SharedSupport/prefix/drive_c/a/b/c"
  mkdir -p "$d" "$a/Contents/Frameworks" "$a/Contents/SharedSupport/Logs" "$a/Contents/SharedSupport/prefix/drive_c/g775"
  for m in 777 666 775 664 700 444 644; do : > "$d/f$m"; chmod "$m" "$d/f$m"; done
  for m in "with a space" "br{a}ce" "-dash" "line${NL}closed-folder"; do : > "$d/$m"; chmod 666 "$d/$m"; done
  ln -s /var/empty "$a/Contents/SharedSupport/prefix/z:"
  chmod 775 "$a/Contents/SharedSupport/prefix/drive_c/g775"; chmod 666 "$a/Contents/Info.plist"
  chmod 777 "$a/Contents" "$a/Contents/Frameworks" "$a/Contents/SharedSupport/Logs" "$a/Contents/SharedSupport/prefix" \
    "$a/Contents/SharedSupport/prefix/drive_c"
}
DC="Contents/SharedSupport/prefix/drive_c"
newhome; A="$H/Applications/a.app"; mkA "$A"
owners() { modes "$A" | awk '{ print $1, int($2 / 100) }'; }
was="$(owners)"; lnk="$(mode "$A/Contents/SharedSupport/prefix/z:")"
out="$(cl "$A")"
check "KT1 A: the lines are closed-folder and closed 15, exit 0, and no other line starts with a fixed word" "$(printf '%s\n' "$out" | heads | oneline)" "closed-folder|closed 15|rc=0"
check "KT1 A: five paths, relative, with no leading ./" "$(printf '%s\n' "$out" | grep -c '^  Contents')" 5
check "KT1 A: the door is 700, and nothing inside has a bit for group or others" "$(mode "$A"):$(/usr/bin/find -P "$A" ! -type l -perm +077 | wc -l | tr -d ' ')" "700:0"
check "KT1 A: every owner's bits are as before" "$(owners)" "$was"
check "KT1 A: 777, 666, 775, 664, 700, 444 and 644 became" "$(for m in 777 666 775 664 700 444 644; do mode "$A/$DC/a/b/c/f$m"; done | oneline)" "700|600|700|600|700|400|600"
check "KT1 A: the names with a space, braces, a dash and a line break are 600" "$(for m in "with a space" "br{a}ce" "-dash" "line${NL}closed-folder"; do mode "$A/$DC/a/b/c/$m"; done | oneline)" "600|600|600|600"
check "KT1 A: a second run says nothing, exit 0" "$(cl "$A")" "rc=0"
newhome; A="$H/Applications/a.app"; mkA "$A"
check "KT1 the caller's working folder is unchanged" "$(cd "$T" && . "$W" && l1w_close "$A" > /dev/null; pwd -P)" "$(cd "$T" && pwd -P)"
# closed <app>: a fixture wrapper with its door 700 and nothing open in it
closed() { mkw "$1" bare; mkdir -p "$1/$DC"; chmod 700 "$1"; }
newhome; B="$H/Applications/b.app"; closed "$B"; : > "$B/$DC/f"; chmod 664 "$B/$DC/f"; mkdir "$B/$DC/d"; chmod 777 "$B/$DC/d"; : > "$B/$DC/r"; chmod 644 "$B/$DC/r"
check "KT1 B: behind a closed door, closed 2 alone" "$(cl "$B" | heads | oneline)" "closed 2|rc=0"
check "KT1 B: 664, 777 and 644 are 600, 700 and 644" "$(mode "$B/$DC/f")|$(mode "$B/$DC/d")|$(mode "$B/$DC/r")" "600|700|644"
newhome; E="$H/Applications/e.app"; closed "$E"; : > "$E/$DC/f"; ln "$E/$DC/f" "$H/second name"; chmod 666 "$E/$DC/f"
check "KT1 E: a file opened again behind a closed door, which has a second name outside" "$(cl "$E" | oneline)|$(mode "$E/$DC/f")|$(mode "$H/second name")" "closed 1|  $DC/f|rc=0|600|600"
newhome; mkw "$H/Applications/c.app" bare
check "KT1 C: an open door with nothing writable inside" "$(cl "$H/Applications/c.app" | oneline)|$(mode "$H/Applications/c.app")" "closed-folder|rc=0|700"
newhome; D="$H/Applications/d.app"; closed "$D"; : > "$D/$DC/x${NL}closed-folder"; chmod 666 "$D/$DC/x${NL}closed-folder"
check "KT1 D: a name with a line break is one line and one count" "$(cl "$D" | oneline)" "closed 1|  $DC/x?closed-folder|rc=0"
src() { grep -nE -- "$1" "$W" | head -n 1 | cut -d: -f1; }
walk="$(src '-exec /bin/chmod -h ')"; door="$(src '^ *(/bin/)?chmod (-h )?go-rwx \. ')"
check "KT1 in the source, the door is closed after the inside" "$([ "${walk:-0}" -gt 0 ] && [ "${door:-0}" -gt "$walk" ] && echo after)" "after"

# KT2: links are neither followed nor changed. A hard link to a file of the player's is closed with the rest
newhome; A="$H/Applications/a.app"; closed "$A"; chmod 755 "$A"; mkdir "$H/outside"; : > "$H/outside/f"; : > "$H/lone"; : > "$H/hard"
chmod 777 "$H/outside"; chmod 666 "$H/outside/f" "$H/lone" "$H/hard"
mkdir "$A/Contents/SharedSupport/prefix/dosdevices"; ln -s "$H/outside" "$A/Contents/SharedSupport/prefix/dosdevices/z:"
ln -s "$H/lone" "$A/$DC/lone"; chmod -h 777 "$A/$DC/lone"; ln "$H/hard" "$A/$DC/hard"
lm() { echo "$(mode "$H/outside") $(mode "$H/outside/f") $(mode "$H/lone") $(mode "$A/Contents/SharedSupport/prefix/dosdevices/z:") $(mode "$A/$DC/lone")"; }
was="$(lm)"
check "KT2 the fixture's modes" "$was" "777 666 666 755 777"
check "KT2 one entry was open, the hard-linked file: no link is counted" "$(cl "$A" | oneline)" "closed-folder|closed 1|  $DC/hard|rc=0"
check "KT2 the modes outside and the links' own are as before" "$(lm)" "$was"
check "KT2 the hard-linked file of the player's is closed under both names" "$(mode "$H/hard")|$(mode "$A/$DC/hard")" "600|600"
check "KT2 every chmod of the closing carries -h (2 of 2)" "$(sed -n '/^_l1w_close()/,/^}/p' "$W" | grep -v '^ *#' | grep -oE 'chmod( -h)? ' | sort | uniq -c | tr -s ' ' | oneline)" " 2 chmod -h "

# KT3: entries that are not the player's, seen by asking for another uid; and --check
newhome; C3="$H/Applications/c3.app"; closed "$C3"   # the app, Contents, SharedSupport, prefix, drive_c, wine, bin, wine64, Info.plist
out="$(clu "$C3" "$UID2")"
check "KT3 a closed wrapper of another user's: not-yours 9 alone, five paths, exit 1" "$(printf '%s\n' "$out" | heads | oneline):$(printf '%s\n' "$out" | grep -c '^  ')" "not-yours 9|rc=1:5"
newhome; A="$H/Applications/a.app"; mkA "$A"; was="$(modes "$A" | sed "/^$(stat -f %i "$A") /d")"
check "KT3 A under another uid: the door closed, 24 entries open, 27 not the player's" "$(clu "$A" "$UID2" | heads | oneline)" "closed-folder|still-open 24|not-yours 27|rc=1"
check "KT3 ...the door is 700 and no mode inside changed" "$(mode "$A"):$([ "$(modes "$A" | sed "/^$(stat -f %i "$A") /d")" = "$was" ] && echo same)" "700:same"
newhome; A="$H/Applications/a.app"; mkA "$A"; was="$(modes "$A")"
check "KT3 --check on A: open-folder and open 15, exit 2" "$(cl "$A" --check | heads | oneline)" "open-folder|open 15|rc=2"
check "KT3 ...and every mode is as before" "$([ "$(modes "$A")" = "$was" ] && echo same)" "same"
check "KT3 --check with another uid is still exit 1" "$(clu "$A" "$UID2" --check | heads | oneline)" "open-folder|open 15|not-yours 27|rc=1"
check "KT3 a word other than --check is refused, and closes nothing" "$(cl "$A" --chek | tail -n 1):$(mode "$A")" "rc=2:755"

# KT4: what could not be closed, what could not be read, and what is not a wrapper
newhome; A="$H/Applications/a.app"; closed "$A"; chmod 755 "$A"; : > "$A/$DC/locked"; : > "$A/$DC/other"; chmod 666 "$A/$DC/locked" "$A/$DC/other"; chflags uchg "$A/$DC/locked"
out="$(cl "$A")"
check "KT4 a locked file: still-open names it, exit 2" "$(printf '%s\n' "$out" | heads | oneline):$(printf '%s\n' "$out" | sed -n '/^still-open/{n;p;}')" "closed-folder|closed 1|still-open 1|rc=2:  $DC/locked"
check "KT4 ...and the rest is closed" "$(mode "$A")|$(mode "$A/$DC/other")|$(mode "$A/$DC/locked")" "700|600|666"
newhome; A="$H/Applications/a.app"; closed "$A"; chmod 755 "$A"; : > "$A/$DC/locked"; chmod 644 "$A/$DC/locked"; chflags uchg "$A/$DC/locked"
check "KT4 a locked 644 file behind an open door is still open: a first closing reads every bit" "$(cl "$A" | oneline)" "closed-folder|still-open 1|  $DC/locked|rc=2"
newhome; A="$H/Applications/a.app"; closed "$A"; mkdir "$A/$DC/no"; : > "$A/$DC/no/f"; chmod 666 "$A/$DC/no/f"; chmod 000 "$A/$DC/no"
check "KT4 a folder that cannot be read: unread, exit 2" "$(cl "$A" | oneline)" "unread|rc=2"
check "KT4 ...the same under --check" "$(cl "$A" --check | oneline)" "unread|rc=2"
newhome; mkdir -p "$H/plain/Contents" "$H/noplist/Contents/SharedSupport/prefix"; : > "$H/plain/Contents/Info.plist"; : > "$H/file"
: > "$H/plain/f"; : > "$H/noplist/f"; chmod 777 "$H/plain/f" "$H/noplist/f"; mkA "$H/real.app"; ln -s "$H/real.app" "$H/link.app"; was="$(modes "$H")"
for a in "$H/plain" "$H/noplist" "$H/link.app" "$H/link.app/" "$H/link.app//" "$H/file" "$H/nowhere.app" ""; do
  check "KT4 not a wrapper: ${a#"$H"}" "$(cl "$a")" "not-a-wrapper $a${NL}rc=3"
done
check "KT4 ...and nothing changed in any of them" "$([ "$(modes "$H")" = "$was" ] && echo same)" "same"
check "KT4 a wrapper named with a slash at its end is closed" "$(cl "$H/real.app/" | heads | oneline)" "closed-folder|closed 15|rc=0"
newhome; A="$H/Applications/a.app"; mkA "$A"; mkdir "$H/bin"
for c in find chmod stat tr awk id; do printf '#!/bin/sh\necho HIJACKED\n' > "$H/bin/$c"; chmod 755 "$H/bin/$c"; done
check "KT4 programs of those names first in PATH, and an exported function find, change nothing" \
  "$(find() { echo HIJACKED; }; export -f find; env HOME="$H" PATH="$H/bin:$PATH" bash "$W" close "$A" 2>&1 | heads | oneline)|$(mode "$A")|$(mode "$A/Contents")" "closed-folder|closed 15|700|700"

# KT5: the sentences
S2T="If you put it there yourself, take it out and try again. If you did not, another account of this Mac wrote into this folder while it was open to them, and may have changed other files in it too: to be safe, remove the game and install it again (the guide, \"Uninstall\"). Removing what another account put there may need an administrator."
newhome; A="$H/Applications/a.app"; mkA "$A"
check "KT5 S4 under --check" "$(say "$A" --check)" "Would close ~/Applications/a.app to the other accounts of this Mac: they can read what is in it and write to 15 files and folders in it.${NL}rc=2"
check "KT5 S1 with the count" "$(say "$A")" "Closed to the other accounts of this Mac: ~/Applications/a.app. Until now they could read what is in it and write to 15 files and folders in it.${NL}rc=0"
check "KT5 nothing for a closed one" "$(say "$A")" "rc=0"
newhome; mkw "$H/Applications/c.app" bare
check "KT5 S4 with nothing writable" "$(say "$H/Applications/c.app" --check)" "Would close ~/Applications/c.app to the other accounts of this Mac: they can read what is in it.${NL}rc=2"
check "KT5 S1 with nothing writable" "$(say "$H/Applications/c.app")" "Closed to the other accounts of this Mac: ~/Applications/c.app. Until now they could read what is in it.${NL}rc=0"
newhome; B="$H/Applications/b.app"; closed "$B"; : > "$B/$DC/f"; chmod 664 "$B/$DC/f"
check "KT5 nothing for open <n> alone, its code kept" "$(say "$B" --check)" "rc=2"
check "KT5 nothing for closed <n> alone" "$(say "$B")" "rc=0"
check "KT5 nothing for what is not a wrapper, its code kept" "$(say "$H/nowhere.app")" "rc=3"
newhome; A="$H/Applications/a.app"; closed "$A"; : > "$A/$DC/x"$'\r'"y"; chmod 666 "$A/$DC/x"$'\r'"y"; chflags uchg "$A/$DC/x"$'\r'"y"
check "KT5 S3, a control character in the path shown as ?" "$(say "$A")" "~/Applications/a.app could not be closed to the other accounts of this Mac: 1 files and folders stay open, the first is $DC/x?y.${NL}rc=2"
newhome; A="$H/Applications/a.app"; closed "$A"; mkdir "$A/$DC/no"; chmod 000 "$A/$DC/no"
check "KT5 S3's form for a part that could not be read" "$(say "$A")" "~/Applications/a.app could not be closed to the other accounts of this Mac: a part of it could not be read.${NL}rc=2"
sed 's|_l1w_close "\$1" "\$(/usr/bin/id -u)"|_l1w_close "$1" '"$UID2"'|' "$W" > "$T/other-uid.sh"
check "KT5 the copy that asks for another uid was made" "$(grep -c "_l1w_close \"\$1\" $UID2 " "$T/other-uid.sh")" 1
newhome; A="$H/Applications/a.app"; mkA "$A"
check "KT5 S2 alone, though the door was open too" "$(env HOME="$H" bash "$T/other-uid.sh" close-say "$A" 2>&1; echo "rc=$?")" "Something in ~/Applications/a.app does not belong to your account: 27 in all, the first is .. $S2T${NL}rc=1"
check "KT5 S2 names the first path as the closing gave it" \
  "$(env HOME="$H" bash -c '. "$1"; _l1w_close() { printf "closed-folder\nstill-open 2\n  q\nnot-yours 2\n  Contents/a?b\n  c\n"; return 1; }; l1w_close_say "$2"; echo "rc=$?"' _ "$W" "$A")" \
  "Something in ~/Applications/a.app does not belong to your account: 2 in all, the first is Contents/a?b. $S2T${NL}rc=1"
newhome; A="$H/Applications/a.app"; mkA "$A"
check "KT1, KT5 under set -eu in the caller, nothing ends early" "$(env HOME="$H" bash -c 'set -eu; . "$1"; l1w_close_say "$2" --check > /dev/null || echo "rc=$?"; l1w_close "$2" > /dev/null; l1w_close_say "$2"; echo end' _ "$W" "$A" 2>&1 | oneline)" "rc=2|end"

# --- WT15, WT4b: the deployed readers find the wrapper with the wrappers.sh beside them, stop on two, and say so
#     when the file is gone. No Wine is started: each fixture's wine64 records every call.
WCALLS="$T/wine.calls"
rw() {   # <app>: a marked wrapper whose wine64 records its calls, with a prefix and nothing in it
  mkw "$1" bare game-wrapper "$2"
  printf '#!/bin/sh\necho "$0 $*" >> "%s"\nstat -f %%Lp "${0%%%%/Contents/*}" >> "%s.door"\necho wine-11.0\n' "$WCALLS" "$WCALLS" > "$1/Contents/SharedSupport/wine/bin/wine64"
}
cs2l() { : > "$WCALLS"; : > "$WCALLS.door"; env -u CS2_WRAPPER HOME="$H" CS2_QUIET=0 bash "$RT/launch-cs2-dxmt11.sh" < /dev/null 2>&1; }
sml() { : > "$WCALLS"; env -u SM_WRAPPER HOME="$H" SM_QUIET=0 SM_STATE="$SMST" bash "$SMST/launch-relaunched.sh" < /dev/null 2>&1; }
stal() { : > "$WCALLS"; env -u STA_WRAPPER HOME="$H" STA_QUIET=0 STA_STATE="$STAST" bash "$STAST/launch-aftermath.sh" < /dev/null 2>&1; }
badge() { env -u CS2_GAME_DIR HOME="$H" python3 "$RT/patch-modconflict-badge.py" 2>&1; }
newhome; rw "$H/Applications/marked one.app" 949230; rw "$H/Applications/marked sm.app" 3215050; rw "$H/Applications/marked sta.app" 684450
check "WT15 the CS2 launcher in a runtime folder, wrappers.sh beside it, finds the marked wrapper" "$(cs2l | grep -c 'inside marked one.app')" 1
check "WT15 the SM launcher in a state folder finds its marked wrapper" "$(sml | grep -v ' other accounts of this Mac' | grep -c 'marked sm.app')" 1
# the third launcher's own line for a wrapper with no game in it names the wrapper it found
check "WT15 the Surviving the Aftermath launcher in a state folder finds its marked wrapper" "$(stal | grep -c '^ERROR: Aftermath64.exe not found in marked sta\. ')" 1
check "WT15 the badge patch run by hand finds the marked wrapper" "$(badge | grep -c "marked one.app/Contents/SharedSupport/prefix/.*Game.dll not found")" 1
# --- KT9 (docs/plans/wrapper-modes.md, KB5): a launcher closes its wrapper before the first Wine process. Each start
#     here ends soon after: the fixtures hold no game.
newhome; A="$H/Applications/marked one.app"; B="$H/Applications/marked sm.app"; D="$H/Applications/marked sta.app"
kt9() { rm -rf "$A" "$B" "$D"; rw "$A" 949230; rw "$B" 3215050; rw "$D" 684450; : > "$A/Contents/open"; : > "$B/Contents/open"; : > "$D/Contents/open"; chmod 666 "$A/Contents/open" "$B/Contents/open" "$D/Contents/open"; }
S1T='Until now they could read what is in it and write to 1 files and folders in it\.$'
kt9; out="$(cs2l)"
check "KT9 the CS2 launcher closes its wrapper: said once, with the count, and the door is 700 at its first Wine process" \
  "$(printf '%s\n' "$out" | grep -c "^Closed to the other accounts of this Mac: ~/Applications/marked one\.app\. $S1T"):$(head -n 1 "$WCALLS.door"):$(stat -f %Lp "$A/Contents/open")" "1:700:600"
check "KT9 ...a second start says nothing of it" "$(cs2l | grep -c 'other accounts of this Mac')" 0
out="$(sml)"
check "KT9 the SM launcher closes its own: said once, with the count" \
  "$(printf '%s\n' "$out" | grep -c "^Closed to the other accounts of this Mac: ~/Applications/marked sm\.app\. $S1T"):$(stat -f %Lp "$B" "$B/Contents/open" | oneline)" "1:700|600"
check "KT9 ...a second start says nothing of it" "$(sml | grep -c 'other accounts of this Mac')" 0
out="$(stal)"
check "KT9 the Surviving the Aftermath launcher closes its own: said once, with the count, before its first Wine process" \
  "$(printf '%s\n' "$out" | grep -c "^Closed to the other accounts of this Mac: ~/Applications/marked sta\.app\. $S1T"):$(stat -f %Lp "$D" "$D/Contents/open" | oneline):$(wc -l < "$WCALLS" | tr -d ' ')" "1:700|600:0"
check "KT9 ...a second start says nothing of it" "$(stal | grep -c 'other accounts of this Mac')" 0
kt9; chflags uchg "$A/Contents/open" "$B/Contents/open" "$D/Contents/open"; out="$(cs2l; sml; stal)"
check "KT9 a file that cannot be closed: said by each, and each start goes on to its next stop" \
  "$(printf '%s\n' "$out" | grep -c 'could not be closed to the other accounts of this Mac: 1 files and folders stay open, the first is Contents/open\.$'):$(printf '%s\n' "$out" | grep -c '^ERROR: .*The game is not started from this folder'):$(printf '%s\n' "$out" | grep -c '^ERROR: ')" "3:0:3"
chflags nouchg "$A/Contents/open" "$B/Contents/open" "$D/Contents/open"
S2E='^ERROR: Something in ~/Applications/marked .* does not belong to your account: .* The game is not started from this folder\.$'
keep="$(cat "$RT/wrappers.sh"; echo x)"
sed 's|_l1w_close "\$1" "\$(/usr/bin/id -u)"|_l1w_close "$1" '"$UID2"'|' "$W" > "$RT/wrappers.sh"; cp "$RT/wrappers.sh" "$SMST/wrappers.sh"; cp "$RT/wrappers.sh" "$STAST/wrappers.sh"
cmp -s "$W" "$RT/wrappers.sh" && { echo "REFUSED: the wrappers.sh for another account was not made"; exit 2; }
kt9; out="$(cs2l)"; rc="$(cs2l > /dev/null; echo $?)"
check "KT9 something in it that is not the player's: the CS2 launcher stops with the sentence, exit 1, no Wine started" \
  "$rc:$(printf '%s\n' "$out" | grep -c "$S2E"):$(printf '%s\n' "$out" | grep -c '^ERROR: '):$(wc -l < "$WCALLS" | tr -d ' ')" "1:1:1:0"
out="$(sml)"; rc="$(sml > /dev/null; echo $?)"
check "KT9 ...the SM launcher too, and no other line of failure comes first or after" \
  "$rc:$(printf '%s\n' "$out" | grep -c "$S2E"):$(printf '%s\n' "$out" | grep -c '^ERROR: ')" "1:1:1"
out="$(stal)"; rc="$(stal > /dev/null; echo $?)"
check "KT9 ...and the Surviving the Aftermath launcher, with no Wine started" \
  "$rc:$(printf '%s\n' "$out" | grep -c "$S2E"):$(printf '%s\n' "$out" | grep -c '^ERROR: '):$(wc -l < "$WCALLS" | tr -d ' ')" "1:1:1:0"
# a wrappers.sh from before the closing: the start goes on, and nothing is said of a command that is not there
sed 's/^l1w_close_say() {/l1w_other() {/' "$W" > "$RT/wrappers.sh"; cp "$RT/wrappers.sh" "$SMST/wrappers.sh"; cp "$RT/wrappers.sh" "$STAST/wrappers.sh"
kt9; out="$(cs2l; sml; stal)"
check "KT9 with an older wrappers.sh beside them every start goes on, and says nothing of it" \
  "$(printf '%s\n' "$out" | grep -c 'command not found\|other accounts\|not started from this folder'):$(printf '%s\n' "$out" | grep -c '^ERROR: '):$(stat -f %Lp "$A" "$B" "$D" | oneline)" "0:3:755|755|755"
printf '%s' "${keep%x}" > "$RT/wrappers.sh"; cp "$RT/wrappers.sh" "$SMST/wrappers.sh"; cp "$RT/wrappers.sh" "$STAST/wrappers.sh"
check "KT9 (the real wrappers.sh is back beside all three)" "$(cmp -s "$W" "$RT/wrappers.sh" && cmp -s "$W" "$SMST/wrappers.sh" && cmp -s "$W" "$STAST/wrappers.sh" && echo same)" same
rw "$H/Applications/second.app" 949230; rw "$H/Applications/second sm.app" 3215050; rw "$H/Applications/second sta.app" 684450
out="$(cs2l)"
check "WT4b the CS2 launcher with two marked alike: exit 1, the duplicates line, no Wine started" \
  "$(printf '%s\n' "$out" | grep -c "^ERROR: Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in CS2_WRAPPER.$"):$(wc -l < "$WCALLS" | tr -d ' ')" "1:0"
out="$(sml)"
check "WT4b the SM launcher with two marked alike: the duplicates line, no Wine started" \
  "$(printf '%s\n' "$out" | grep -c "^ERROR: Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in SM_WRAPPER.$"):$(wc -l < "$WCALLS" | tr -d ' ')" "1:0"
out="$(stal)"
check "WT4b the Surviving the Aftermath launcher with two marked alike: the duplicates line, no Wine started" \
  "$(printf '%s\n' "$out" | grep -c "^ERROR: Two wrappers carry this game's marker. Move one to the Trash, or name the one to use in STA_WRAPPER.$"):$(wc -l < "$WCALLS" | tr -d ' ')" "1:0"
check "WT4b the badge patch with two marked alike: the duplicates line" "$(badge | grep -c 'two wrappers carry the game.s marker')" 1
mv "$RT/wrappers.sh" "$T/aside.sh" 2>/dev/null; rm -f "$SMST/wrappers.sh" "$STAST/wrappers.sh"
check "WT15 with wrappers.sh gone: the CS2 launcher stops with one plain line" "$(cs2l | grep -c '^ERROR: wrappers.sh is not beside the launcher')" 1
check "WT15 ...the SM launcher too" "$(sml | grep -c '^ERROR: wrappers.sh is not beside the launcher')" 1
check "WT15 ...the Surviving the Aftermath launcher too" "$(stal | grep -c '^ERROR: wrappers.sh is not beside the launcher')" 1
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
surviving-mars-relaunched/launch-relaunched.sh surviving-mars-relaunched/scripts/setup.sh surviving-mars-relaunched/INSTALL.md
surviving-the-aftermath/launch-aftermath.sh surviving-the-aftermath/scripts/setup.sh surviving-the-aftermath/README.md"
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
CS2L="$C/cities-skylines-2/launchers/launch-cs2-dxmt11.sh"; SML="$C/surviving-mars-relaunched/launch-relaunched.sh"; STAL="$C/surviving-the-aftermath/launch-aftermath.sh"
check "OT15 (c) the CS2 launcher's sign-in words name Steam's own sign-in window" "$(grep -c 'die "Steam did not auto-login.*Steam.s own sign-in window' "$CS2L")" 1
check "OT15 (c) the SM launcher's sign-in words name Steam's own sign-in window" "$(grep -c 'die "Steam did not sign in by itself.*Steam.s own sign-in window' "$SML")" 1
check "OT15 (c) the Surviving the Aftermath launcher's sign-in words name Steam's own sign-in window" "$(grep -c 'die "Steam did not sign in by itself.*Steam.s own sign-in window' "$STAL")" 1
for L in "$CS2L" "$SML" "$STAL"; do
  check "OT15 (c) $(basename "$L"): an update Steam left asks for a new start and Update first" "$(grep -c 'die "Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\."' "$L")" 1
done

echo "test-wrappers: $pass passed, $fail failed"
[ "$fail" = 0 ]
