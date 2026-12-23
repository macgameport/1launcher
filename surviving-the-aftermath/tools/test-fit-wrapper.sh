#!/bin/bash
# test-fit-wrapper.sh -- tools/fit-wrapper.sh on fixture wrappers in a scratch folder, with a scratch HOME whose
# Documents folder holds one file (docs/plans/surviving-the-aftermath-install.md, HT1, HT2 and two legs of HT3).
# pgrep, lsof and sleep are stubs, so this Mac's processes are never read and nothing waits. No Wine, no Steam,
# no network. Every link made here points into the scratch folder, and every wrapper's path has a space in it.
# The two sha256 values of the real file are swapped for a fixture's in a scratch copy of the script, as mutants
# are applied: the shipped script reads no variable for them. The account numbers of the fixtures are put
# together when the test runs.
#   bash tools/test-fit-wrapper.sh               exit 0 = every case passed
#   L1_STA_STOCK_DLL=<path> ...                  one more case: the real constants on the engine's own file
#   Part B (HT1):
#   MUTANT=1  ...  the byte written to Wine's file itself, not to a copy; must exit 1
#   MUTANT=2  ...  the sha256 test after the write removed; must exit 1
#   MUTANT=3  ...  the test of the byte before the write removed; must exit 1
#   MUTANT=4  ...  conv=notrunc dropped; must exit 1
#   MUTANT=5  ...  an unknown file fixed anyway; must exit 1
#   MUTANT=6  ...  --check writing; must exit 1
#   MUTANT=7  ...  the note not looked at; must exit 1
#   MUTANT=8  ...  the byte read from both of od's outputs; must exit 1
#   Part A (HT2):
#   MUTANT=9  ...  the link's test dropped, and rm -rf (red by the gate on the script's text); must exit 1
#   MUTANT=10 ...  the removal with a slash after the name and -r (the scratch home's file is gone); must exit 1
#   MUTANT=11 ...  mkdir -p (red by the gate on the text); must exit 1
#   MUTANT=12 ...  the marker test removed; must exit 1
#   MUTANT=13 ...  the manifest not counted as a sign of the game; must exit 1
#   MUTANT=14 ...  [ -e <pattern> ] in the place of the loop (an account's number on standard error); must exit 1
#   MUTANT=15 ...  the slash at the end of the wrapper's path not taken off; must exit 1
#   MUTANT=16 ...  the test that nothing of Wine holds the wrapper removed; must exit 1
#   MUTANT=17 ...  the key written after the link is removed; must exit 1
#   MUTANT=18 ...  a real folder treated as a link to replace; must exit 1
#   The constants (HT3):
#   MUTANT=19 ...  a constant changed in the script alone; must exit 1
#   MUTANT=20 ...  a constant changed in the patch's head alone; must exit 1
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
REAL="$HERE/fit-wrapper.sh"; REALPATCH="$HERE/mfreadwrite-shared.patch"
T="$(mktemp -d /tmp/fit-wrapper-test.XXXX)"
trap 'chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"' EXIT
R="$T/real.sh"; PC="$T/patch"; cp "$REAL" "$R"; cp "$REALPATCH" "$PC"
mut() {   # <from> <to> <file>: one literal replacement; refused when the text is not there
  FROM="$1" TO="$2" perl -0pi -e '$c = s/\Q$ENV{FROM}\E/$ENV{TO}/; END { exit 3 unless $c }' "$3" \
    || { echo "REFUSED: mutant did not apply"; exit 2; }
}
case "${MUTANT:-0}" in
  1) mut 'dd of="$TMP"' 'dd of="$F"' "$R" ;;
  2) mut '  [ "$(sha "$TMP")" = "$3" ] || return 1
' '' "$R" ;;
  3) mut '  [ "$b" = "$1" ] || return 1
' '' "$R" ;;
  4) mut ' conv=notrunc' '' "$R" ;;
  5) mut '    *) FSTATE=other ;;' '    *) FSTATE=stock ;;' "$R" ;;
  6) mut 'if [ "$MODE" = check ]; then
  case "$A" in' 'if [ "$MODE" = never ]; then
  case "$A" in' "$R" ;;
  7) mut 'elif [ -e "$NOTE" ] || [ "$MODE" = off ]; then HAVE_NOTE=1' 'elif [ "$MODE" = off ]; then HAVE_NOTE=1' "$R" ;;
  8) mut '-N 1 "$TMP" 2> /dev/null | tr' '-N 1 "$TMP" 2>&1 | tr' "$R" ;;
  9) mut '    [ -L "$D" ] && rm -f -- "$D"' '    rm -rf -- "$D"' "$R" ;;
  10) mut '    [ -L "$D" ] && rm -f -- "$D"' '    [ -L "$D" ] && rm -rf "$D/"' "$R" ;;
  11) mut 'mkdir -m 700 "$D"' 'mkdir -p -m 700 "$D"' "$R" ;;
  12) mut ' \
   || [ "$(key L1Role)" != game-wrapper ] || [ "$(key L1SteamAppID)" != "$APPID" ]; then' '; then' "$R" ;;
  13) mut 'for f in "$STEAMDIR/steamapps/appmanifest_$APPID.acf" "$STEAMDIR' 'for f in "$STEAMDIR' "$R" ;;
  14) mut '  for f in "$ud"/*/"$APPID"/remotecache.vdf; do
    if [ -e "$f" ] || [ -L "$f" ]; then return 0; fi
  done' '  [ -e "$ud"/*/"$APPID"/remotecache.vdf ] && return 0' "$R" ;;
  15) mut 'while [ "${W%/}" != "$W" ]; do W="${W%/}"; done' ':' "$R" ;;
  16) mut 'if [ "$CHANGE" = 1 ] && ! held_wait; then' 'if false; then' "$R" ;;
  17) mut '  make|replace)
    key_off || fail "The wrapper'"'"'s Info.plist could not be written: nothing else was changed."
    [ -L "$D" ] && rm -f -- "$D"' '  make|replace)
    [ -L "$D" ] && rm -f -- "$D"
    key_off || fail "late"' "$R" ;;
  18) mut 'elif [ -d "$D" ]; then
  if [ "$KEYNOW" = 0 ]; then A=none; else A=key; fi' 'elif [ -d "$D" ]; then
  A=replace' "$R" ;;
  19) mut 'DLL_OFFSET=11336' 'DLL_OFFSET=11337' "$R" ;;
  20) mut 'byte-after: 01' 'byte-after: 02' "$PC" ;;
esac
pass=0; fail=0
check() { if [ "$2" = "$3" ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "   got:  $2"; echo "   want: $3"; fi; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
con() { sed -n "s/^$1=//p" "$R"; }   # a constant as the script under test has it

# --- the fixture files: the real size, a 00 at the offset; "fixed" is "stock" with 01 there
SIZE=139264; OFF=11336
{ printf 'L1 fixture of mfreadwrite.dll'; head -c $((SIZE - 29)) /dev/zero; } > "$T/stock.dll"
cp "$T/stock.dll" "$T/fixed.dll"; printf '\001' | dd of="$T/fixed.dll" bs=1 seek=$OFF count=1 conv=notrunc 2> /dev/null
cp "$T/stock.dll" "$T/odd.dll";   printf '\007' | dd of="$T/odd.dll" bs=1 seek=$OFF count=1 conv=notrunc 2> /dev/null   # not 00 at the offset
cp "$T/stock.dll" "$T/other.dll"; printf 'x' | dd of="$T/other.dll" bs=1 seek=100 count=1 conv=notrunc 2> /dev/null     # a Wine this was not made for
FS="$(sha "$T/stock.dll")"; FF="$(sha "$T/fixed.dll")"
check "the fixtures: the real size, and two different files" "$(stat -f %z "$T/stock.dll"):$([ "$FS" != "$FF" ] && echo differ)" "$SIZE:differ"
swapped() {   # <copy> <stock sha> <fixed sha>: the script under test with a fixture's two values
  cp "$R" "$1"
  mut "DLL_STOCK=$(con DLL_STOCK)" "DLL_STOCK=$2" "$1"; mut "DLL_FIXED=$(con DLL_FIXED)" "DLL_FIXED=$3" "$1"
  check "  the swap hit each value once ($(basename "$1"))" "$(grep -c "^DLL_STOCK=$2\$" "$1"):$(grep -c "^DLL_FIXED=$3\$" "$1")" "1:1"
}
S="$T/fit.sh"; swapped "$S" "$FS" "$FF"
S_BADFIXED="$T/fit-badfixed.sh"; swapped "$S_BADFIXED" "$FS" "$(printf 'no such file' | shasum -a 256 | cut -d' ' -f1)"
# a file with the "stock" sha256 whose byte is not 00; its "fixed" is that file with 01, so that only the byte's test stops it
cp "$T/odd.dll" "$T/odd01.dll"; printf '\001' | dd of="$T/odd01.dll" bs=1 seek=$OFF count=1 conv=notrunc 2> /dev/null
S_ODD="$T/fit-odd.sh"; swapped "$S_ODD" "$(sha "$T/odd.dll")" "$(sha "$T/odd01.dll")"

# --- stubs: pgrep prints the lines of $T/pgrep.out, lsof those of $T/lsof.out, sleep counts and returns
mkdir -p "$T/stubs" "$T/od-stub" "$T/rm-stub" "$T/mkdir-stub"
printf '#!/bin/bash\ncat "%s/pgrep.out" 2>/dev/null\n' "$T" > "$T/stubs/pgrep"
printf '#!/bin/bash\ncat "%s/lsof.out" 2>/dev/null\n' "$T" > "$T/stubs/lsof"
printf '#!/bin/bash\necho s >> "%s/sleeps"\n' "$T" > "$T/stubs/sleep"
printf '#!/bin/bash\necho "od: a warning on standard error" >&2\nexec /usr/bin/od "$@"\n' > "$T/od-stub/od"
cat > "$T/rm-stub/rm" <<EOF
#!/bin/bash
for a; do last="\$a"; done
case "\$last" in */Documents) plutil -extract 'Symlinks In User Folder' raw -o - "\${last%/SharedSupport/*}/Info.plist" >> "$T/key-at-rm" 2>/dev/null ;; esac
exec /bin/rm "\$@"
EOF
cat > "$T/mkdir-stub/mkdir" <<EOF
#!/bin/bash
for a; do last="\$a"; done
case "\$last" in */Documents) ln -s "$T/home/Documents" "\$last" ;; esac   # Wine made its link again first
exec /bin/mkdir "\$@"
EOF
chmod +x "$T/stubs"/* "$T/od-stub/od" "$T/rm-stub/rm" "$T/mkdir-stub/mkdir"

N=0
newhome() { chmod -R u+rwx "$T/home" 2>/dev/null; rm -rf "$T/home"; mkdir -p "$T/home/Documents"; echo "the player's own file" > "$T/home/Documents/keep.txt"; }
mkw() {   # <documents: link|real|absent|file> <dll: stock|fixed|other|...> [<app ID or none>]: sets W
  N=$((N + 1)); W="$T/my apps $N/wrapper-684450.app"; local id="${3:-684450}" mark=""
  mkdir -p "$W/Contents/SharedSupport/prefix/drive_c/users/Wineskin" "$W/Contents/SharedSupport/wine/lib/wine/x86_64-windows" \
    "$W/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps"
  [ "$id" = none ] || mark="<key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>$id</integer>"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict>%s<key>Symlinks In User Folder</key><integer>1</integer><key>CFBundleName</key><string>x</string></dict></plist>\n' "$mark" \
    > "$W/Contents/Info.plist"; chmod 600 "$W/Contents/Info.plist"
  P="$W/Contents/SharedSupport/prefix/drive_c/users/Wineskin"; D="$P/Documents"
  case "$1" in
    link) ln -s "$T/home/Documents" "$D" ;;
    real) mkdir "$D"; echo "a save" > "$D/save.txt" ;;
    file) echo x > "$D" ;;
  esac
  F="$W/Contents/SharedSupport/wine/lib/wine/x86_64-windows/mfreadwrite.dll"
  [ "$2" = none ] || { cp "$T/$2.dll" "$F"; chmod 644 "$F"; }
  STEAM="$W/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam"; NOTE="$W/Contents/SharedSupport/l1-video-fix-off"
  : > "$T/pgrep.out"; : > "$T/lsof.out"; : > "$T/sleeps"; : > "$T/key-at-rm"
}
run() {   # <script> <args...>: prints the exit code; output in $T/out and $T/err
  local s="$1"; shift
  ( export PATH="${STUBS:+$STUBS:}$T/stubs:$PATH" HOME="$T/home"; bash "$s" "$@" ) > "$T/out" 2> "$T/err"; echo $?
}
keyof() { plutil -extract 'Symlinks In User Folder' raw -o - "$1/Contents/Info.plist" 2>/dev/null; }
docs() { if [ -L "$D" ]; then echo link; elif [ -d "$D" ]; then echo "folder:$(stat -f %Lp "$D")"; elif [ -e "$D" ]; then echo file; else echo absent; fi; }
home_ok() { [ "$(cat "$T/home/Documents/keep.txt" 2>/dev/null)" = "the player's own file" ] && echo kept || echo GONE; }
STUBS=""

# ================= HT1: part B (the Documents folder is in place: a real one, the key 0)
bfix() { mkw real "$1" "${2:-684450}"; plutil -replace 'Symlinks In User Folder' -integer 0 "$W/Contents/Info.plist"; }
newhome
bfix stock; ino="$(stat -f %i "$F")"; rc="$(run "$S" "$W")"
check "HT1 the stock file becomes the fixed one" "$rc:$(sha "$F")" "0:$FF"
check "  ...and is another file with the same mode: it was written beside and renamed" "$([ "$(stat -f %i "$F")" != "$ino" ] && echo new):$(stat -f %Lp "$F")" "new:644"
check "  ...one line says so, nothing on standard error, no working copy left" "$(grep -c 'Video fix: applied' "$T/out"):$(wc -c < "$T/err" | tr -d ' '):$(ls "$W/Contents/SharedSupport" | grep -c '^l1-fit')" "1:0:0"
ino="$(stat -f %i "$F")"; rc="$(run "$S" "$W")"
check "HT1 a fixed file is left" "$rc:$(sha "$F"):$([ "$(stat -f %i "$F")" = "$ino" ] && echo same):$(grep -c 'Video fix: in place' "$T/out")" "0:$FF:same:1"
bfix other; h="$(sha "$F")"; rc="$(run "$S" "$W")"
check "HT1 another Wine's file is left, exit 5, one >> line" "$rc:$([ "$(sha "$F")" = "$h" ] && echo same):$(grep -c '^  >> ' "$T/out")" "5:same:1"
bfix none; ln -s "$T/stock.dll" "$F"; rc="$(run "$S" "$W")"
check "HT1 a link in the file's place is left, exit 5" "$rc:$([ -L "$F" ] && echo link):$(sha "$T/stock.dll")" "5:link:$FS"
bfix none; head -c 100 "$T/stock.dll" > "$F"; rc="$(run "$S" "$W")"
check "HT1 a file shorter than the offset is left, exit 5" "$rc:$(stat -f %z "$F")" "5:100"
bfix none; rc="$(run "$S" "$W")"
check "HT1 no file at all: exit 5" "$rc:$([ -e "$F" ] && echo made || echo none)" "5:none"
bfix stock; rc="$(run "$S_BADFIXED" "$W")"
check "HT1 a copy whose sha256 after the write is not the fixed one: stopped, the file as it was, no working copy" \
  "$rc:$(sha "$F"):$(ls "$W/Contents/SharedSupport" | grep -c '^l1-fit')" "1:$FS:0"
bfix odd; h="$(sha "$F")"; rc="$(run "$S_ODD" "$W")"
check "HT1 the stock sha256 but not 00 at the offset: stopped, the file as it was" "$rc:$([ "$(sha "$F")" = "$h" ] && echo same)" "1:same"
bfix stock; chmod 555 "$(dirname "$F")"; rc="$(run "$S" "$W")"; chmod 755 "$(dirname "$F")"
check "HT1 the file's folder read-only: stopped, the file still the stock one" "$rc:$(sha "$F")" "1:$FS"
bfix fixed; rc="$(run "$S" "$W" --video-fix-off)"
check "HT1 --video-fix-off gives the stock file back and leaves the note" "$rc:$(sha "$F"):$([ -e "$NOTE" ] && echo note):$(stat -f %Lp "$NOTE")" "0:$FS:note:600"
rc="$(run "$S" "$W")"
check "  ...a later run leaves the file, and says it is off as asked" "$rc:$(sha "$F"):$(grep -c 'left off, as asked' "$T/out")" "0:$FS:1"
rc="$(run "$S" "$W" --check)"
check "  ...--check says the same and changes nothing" "$rc:$(sha "$F"):$(grep -c 'left off, as asked' "$T/out")" "0:$FS:1"
rc="$(run "$S" "$W" --video-fix-on)"
check "  ...--video-fix-on removes the note and fixes" "$rc:$(sha "$F"):$([ -e "$NOTE" ] && echo note || echo none)" "0:$FF:none"
rc="$(run "$S" "$W")"
check "  ...and the run after it leaves the fixed file" "$rc:$(sha "$F"):$(grep -c 'Video fix: in place' "$T/out")" "0:$FF:1"
bfix stock; rc="$(run "$S" "$W" --video-fix-off)"
check "HT1 --video-fix-off on a stock file: only the note" "$rc:$(sha "$F"):$([ -e "$NOTE" ] && echo note)" "0:$FS:note"
bfix other; h="$(sha "$F")"; rc="$(run "$S" "$W" --video-fix-off)"
check "HT1 --video-fix-off on another Wine's file: exit 5, no note, nothing changed" "$rc:$([ "$(sha "$F")" = "$h" ] && echo same):$([ -e "$NOTE" ] && echo note || echo none)" "5:same:none"
for st in stock fixed other; do
  bfix "$st"; h="$(sha "$F")"; ino="$(stat -f %i "$F")"; rc="$(run "$S" "$W" --check)"
  case "$st" in other) want=5 ;; *) want=0 ;; esac
  check "HT1 --check on a $st file changes nothing, exit $want" "$rc:$([ "$(sha "$F")" = "$h" ] && echo same):$([ "$(stat -f %i "$F")" = "$ino" ] && echo same)" "$want:same:same"
done
bfix stock; rc="$(run "$S" "$W" --check)"
check "  ...and says what a run would do" "$(grep -c 'Video fix: would be applied' "$T/out")" 1
bfix stock; echo x > "$W/Contents/SharedSupport/l1-fit.abc123"; echo "outside" > "$T/outside.txt"; ln -s "$T/outside.txt" "$W/Contents/SharedSupport/l1-fit.link"
rc="$(run "$S" "$W")"
check "HT1 a working copy an ended run left is removed; a link of that name is not followed" \
  "$rc:$([ -e "$W/Contents/SharedSupport/l1-fit.abc123" ] && echo left || echo gone):$(cat "$T/outside.txt")" "0:gone:outside"
bfix stock; STUBS="$T/od-stub"; rc="$(run "$S" "$W")"; STUBS=""
check "HT1 od's standard error is not read with the byte" "$rc:$(sha "$F")" "0:$FF"
if [ -n "${L1_STA_STOCK_DLL:-}" ]; then
  bfix none; cp "$L1_STA_STOCK_DLL" "$F"; rc="$(run "$R" "$W")"
  check "HT1 the real constants on the engine's own file" "$rc:$(sha "$F")" "0:$(con DLL_FIXED)"
else echo "SKIP: the real constants on the engine's own file (give its path in L1_STA_STOCK_DLL)"
fi

# ================= HT2: part A
newhome; mkw link fixed; STUBS="$T/rm-stub"; rc="$(run "$S" "$W")"; STUBS=""
check "HT2 a link becomes a folder of the wrapper's own, mode 700, and the player's file is still there" "$rc:$(docs):$(home_ok)" "0:folder:700:kept"
check "  ...the key is 0, and was 0 before the link was removed" "$(keyof "$W"):$(tr '\n' ' ' < "$T/key-at-rm")" "0:0 "
check "  ...Info.plist kept its mode and its other keys; nothing of ours left beside it" \
  "$(stat -f %Lp "$W/Contents/Info.plist"):$(plutil -extract CFBundleName raw -o - "$W/Contents/Info.plist"):$(ls -A "$W/Contents" | grep -c 'l1-fit')" "600:x:0"
check "  ...one line says so" "$(grep -c 'replaced by a folder of the wrapper' "$T/out")" 1
rc="$(run "$S" "$W")"
check "  ...and a second run changes nothing" "$rc:$(docs):$(grep -c "Documents: the wrapper's own folder\$" "$T/out")" "0:folder:700:1"
newhome; mkw real fixed; rc="$(run "$S" "$W")"
check "HT2 a real folder with a file in it is left with the file, and its key made 0" "$rc:$(docs):$(cat "$D/save.txt"):$(keyof "$W")" "0:folder:755:a save:0"
newhome; mkw absent fixed; rc="$(run "$S" "$W")"
check "HT2 an absent folder is made, mode 700, the key 0, and a line says so" "$rc:$(docs):$(keyof "$W"):$(grep -c "made the wrapper's own folder" "$T/out")" "0:folder:700:0:1"
A1="$((10000 + 1111))"; A2="$((20000 + 2222))"
newhome; mkw link fixed; mkdir -p "$STEAM/userdata/$A1/684450"; : > "$STEAM/userdata/$A1/684450/remotecache.vdf"; rc="$(run "$S" "$W")"
check "HT2 a link in a wrapper with Steam's record of the game's saves is left, with its line; the key is not touched" \
  "$rc:$(docs):$(keyof "$W"):$(grep -c 'has had the game' "$T/out"):$(home_ok)" "0:link:1:1:kept"
newhome; mkw link fixed; : > "$STEAM/steamapps/appmanifest_684450.acf"; rc="$(run "$S" "$W")"
check "HT2 the same with only the game's manifest" "$rc:$(docs)" "0:link"
newhome; mkw link fixed; mkdir -p "$STEAM/steamapps/common/Surviving the Aftermath"; : > "$STEAM/steamapps/common/Surviving the Aftermath/Aftermath64.exe"; rc="$(run "$S" "$W")"
check "HT2 the same with only the game's program" "$rc:$(docs)" "0:link"
newhome; mkw link fixed; for a in "$A1" "$A2"; do mkdir -p "$STEAM/userdata/$a/684450"; : > "$STEAM/userdata/$a/684450/remotecache.vdf"; done; rc="$(run "$S" "$W")"
check "HT2 two accounts' records: left, and neither number is printed" "$rc:$(docs):$(cat "$T/out" "$T/err" | grep -c -e "$A1" -e "$A2")" "0:link:0"
newhome; mkw link fixed; mkdir -p "$STEAM/userdata/$A1/684450"; ln -s "$T/nowhere" "$STEAM/userdata/$A1/684450/remotecache.vdf"; rc="$(run "$S" "$W")"
check "HT2 a dangling link named as the record counts" "$rc:$(docs)" "0:link"
newhome; mkw link fixed; mkdir -p "$STEAM/userdata"; chmod 000 "$STEAM/userdata"; rc="$(run "$S" "$W")"; chmod 700 "$STEAM/userdata"
check "HT2 a userdata folder that cannot be read counts" "$rc:$(docs)" "0:link"
newhome; mkw file fixed; rc="$(run "$S" "$W")"
check "HT2 a plain file in the folder's place: stopped, nothing changed" "$rc:$(docs):$(keyof "$W")" "1:file:1"
newhome; mkw absent stock; mv "$P" "$T/elsewhere-$N"; ln -s "$T/elsewhere-$N" "$P"; rc="$(run "$S" "$W")"
check "HT2 the user folder a link: stopped, nothing changed" "$rc:$(ls -A "$T/elsewhere-$N" | wc -l | tr -d ' '):$(sha "$F"):$(keyof "$W")" "1:0:$FS:1"
newhome; mkw link stock; ln -s "$W" "$T/a link to it.app"
for arg in "$T/a link to it.app" "$T/a link to it.app/" "$T/a link to it.app//"; do
  rc="$(run "$S" "$arg")"
  check "HT2 the wrapper's path a link (${arg##*.app}): exit 2, nothing changed" "$rc:$(docs):$(sha "$F"):$(keyof "$W"):$(home_ok)" "2:link:$FS:1:kept"
done
rc="$(run "$S" "$W/")"
check "HT2 the wrapper's own path with a slash at its end is taken" "$rc:$(docs)" "0:folder:700"
newhome; mkw link stock; STUBS="$T/mkdir-stub"; rc="$(run "$S" "$W")"; STUBS=""
check "HT2 a link that came back before the folder was made: stopped, the link there, the player's file untouched" "$rc:$(docs):$(home_ok)" "1:link:kept"
for id in 949230 none; do
  newhome; mkw link stock "$id"; rc="$(run "$S" "$W")"
  check "HT2 a wrapper marked for $id: exit 2, nothing changed" "$rc:$(docs):$(sha "$F"):$(keyof "$W")" "2:link:$FS:1"
done
newhome; mkw link stock; rmdir "$W/Contents/SharedSupport/prefix/drive_c/users/Wineskin" 2>/dev/null; rm -rf "$W/Contents/SharedSupport/prefix"; rc="$(run "$S" "$W")"
check "HT2 a marked app with no prefix: exit 2" "$rc" 2
rc="$(run "$S" "$T/no such.app")"; check "HT2 no such folder: exit 2" "$rc" 2
newhome; mkw link stock
check "HT2 a wrong option, no path, three words: exit 2 each, nothing changed" "$(run "$S" "$W" --fix):$(run "$S"):$(run "$S" "$W" --check extra):$(docs):$(sha "$F")" "2:2:2:link:$FS"
SSR="$(cd "$W/Contents/SharedSupport" && pwd -P)"; echo 4242 > "$T/pgrep.out"; echo "wine64 4242 x cwd DIR 1,2 3 4 $SSR/prefix/drive_c" > "$T/lsof.out"
rc="$(run "$S" "$W")"
check "HT2 something of Wine holds the wrapper: exit 3 after ten looks, nothing changed" "$rc:$(docs):$(sha "$F"):$(keyof "$W"):$(wc -l < "$T/sleeps" | tr -d ' ')" "3:link:$FS:1:10"
check "  ...--check says 3 too" "$(run "$S" "$W" --check):$(docs)" "3:link"
echo "wine64 4242 x cwd DIR 1,2 3 4 $SSR-other/prefix/drive_c" > "$T/lsof.out"; rc="$(run "$S" "$W")"
check "  ...another wrapper's Wine does not count" "$rc:$(docs):$(sha "$F")" "0:folder:700:$FF"
echo "wine64 4242 x cwd DIR 1,2 3 4 $SSR/prefix/drive_c" > "$T/lsof.out"; : > "$T/sleeps"; rc="$(run "$S" "$W")"
check "  ...and a held wrapper that needs no change is 0, with no wait" "$rc:$(wc -l < "$T/sleeps" | tr -d ' ')" "0:0"
newhome; mkw link stock; rc="$(run "$S" "$W" --check)"
check "HT2 --check changes nothing and says what a run would do" "$rc:$(docs):$(keyof "$W"):$(sha "$F"):$(grep -c 'would be replaced' "$T/out")" "0:link:1:$FS:1"
newhome; mkw link fixed; rc="$(run "$S" "$W")"
check "HT2 what a run leaves is closed: nothing in the wrapper is open to the group or to others but what was" \
  "$(find "$D" "$W/Contents/Info.plist" -perm +077 | wc -l | tr -d ' ')" 0

# --- the gate on the script's text, comments apart
code="$(grep -v '^[[:space:]]*#' "$R")"
check "HT2 exactly one rm names \$D, and it is the guarded line" \
  "$(printf '%s\n' "$code" | grep -E '(^|[^a-z])rm ' | grep -F '"$D' | sed 's/^ *//')" '[ -L "$D" ] && rm -f -- "$D"'
check "HT2 no mv or cp names \$D; no mkdir -p; no set -x" \
  "$(printf '%s\n' "$code" | grep -E '(^|[^a-z])(mv|cp) ' | grep -cF '"$D'):$(printf '%s\n' "$code" | grep -cE 'mkdir +(-[a-z0-9 ]+ )*-p|mkdir -p'):$(printf '%s\n' "$code" | grep -cE 'set -[a-z]*x')" "0:0:0"
check "HT2 it reads no other file of the repo, and no variable for its constants" \
  "$(printf '%s\n' "$code" | grep -cE '^[[:space:]]*(\.|source) '):$(printf '%s\n' "$code" | grep -cE '\$\{?(L1_|STA_)')" "0:0"

# ================= HT3: the constants (the leg that ties ENGINE_SHA to the installer's pin is in scripts/test-install.sh)
bad=""
for c in APPID ENGINE_SHA DLL_BYTES DLL_STOCK DLL_FIXED DLL_OFFSET BYTE_STOCK BYTE_FIXED; do
  [ "$(grep -c "^$c=" "$R")" = 1 ] && printf '%s' "$(con "$c")" | grep -qE '^[0-9a-f]+$' || bad="$bad $c"
done
check "HT3 each constant is assigned once, as a literal" "${bad:-none}" none
head_of() { sed -n "s/^$1: //p" "$PC"; }
check "HT3 the script's constants are the patch's head" \
  "$(con ENGINE_SHA)|$(con DLL_BYTES)|$(con DLL_OFFSET)|$(con BYTE_STOCK)|$(con BYTE_FIXED)|$(con DLL_STOCK)|$(con DLL_FIXED)" \
  "$(head_of engine-sha256)|$(head_of size)|$(head_of file-offset)|$(head_of byte-before)|$(head_of byte-after)|$(head_of sha256-before)|$(head_of sha256-after)"
check "HT3 the offset and the size are the fixtures' too" "$(con DLL_OFFSET):$(con DLL_BYTES)" "$OFF:$SIZE"
check "HT3 the patch changes one line of one file" "$(grep -c '^+++ ' "$PC"):$(grep -c '^-[^-]' "$PC"):$(grep -c '^+[^+]' "$PC")" "1:1:1"

echo "test-fit-wrapper: $pass passed, $fail failed"
[ "$fail" = 0 ]
