#!/bin/bash
# test-update-check.sh — exercises the launcher's pending-game-update check (step 2b, #17) without
# Steam, wine or the game. It sources the launcher's own code between the `>>> update-check` and
# `<<< update-check` markers, stubs what that code calls (note, step, die, steam_exe_up, ensure_patches,
# caffeinate, and _alert, which records), takes patches_note from the launcher as it is, and writes minimal
# appmanifest_949230.acf fixtures at "<temp>/Program Files (x86)/Steam/steamapps/", the real form of the path.
# Two runners: run_case, in real time, against a fake `wine` that records its arguments and then rewrites the
# fixture the way Steam does when an update lands; and sim_case, on a simulated clock, for the long wait
# (docs/plans/long-game-updates.md, section 7: rows GT1 to GT33).
#
#   bash scripts/test-update-check.sh [path/to/launch-cs2-dxmt11.sh]
#
# Exit 0 = every case passed. If the real pre-update manifest from 2026-10-10 is still in
# <workspace>/rollback-build23700737/, it is checked as well (local only; it is never committed,
# because it carries a SteamID).
#   MUTANT=1 ...   "Updating the game" is a pop-up again (note) and no step; must exit 1
#   MUTANT=2 ...   "Still updating" is a pop-up again and no step; must exit 1
#   MUTANT=3 ...   "Game updated" is a pop-up again and no step; must exit 1
#   MUTANT=4 ...   a folder under 0.1 GB is shown to the player as a size (GT4; was: a total of 0 bytes); must exit 1
#   MUTANT=5 ...   retired at step G3 (docs/plans/long-game-updates.md, 4.6): the dialog's text travels as arguments,
#                  so a test of its answer inside `[` loses nothing and no case can turn red; exits 2
#   MUTANT=6 ...   repatch.sh's exit 3 (no fix yet for this build) treated as 1 after an update; must exit 1
#   MUTANT=7 ...   the alert after an update made a note again (PD6); must exit 1
#   MUTANT=8 ...   Steam's 0 for a new build not written yet is said as a build number again; must exit 1
#   MUTANT=9 ...   the stop at the limit in all says only that it stopped, with no next steps (GT9); must exit 1
# (6 and 7: docs/plans/patch-outcomes.md, 2.6 and PT7.) The long wait's (docs/plans/long-game-updates.md, section 7),
# each "must exit 1":
#   10  GT31, GT26 acf_field reads a value that is no number again
#   11  GT31       acf_field reads the last pair of a key, not the first (head -1 made tail -1)
#   12  GT31       acf_field's number rule moved into the sed pattern
#   13  GT1        the tick gives update_size the manifest's BytesDownloaded in KB, not the folder's size
#   14  GT2        update_staged_kb measures the steamapps folder
#   15  GT2        "$UPD_DL" unquoted
#   16  GT2        the other game's ID in UPD_DL
#   17  GT3        update_staged_kb without its fallback to 0
#   18  GT4        the "less than before" rule removed
#   19  GT4        update_size's first guard narrowed to the empty case
#   20  GT4        update_staged_kb's guard narrowed to the empty case
#   21  GT5        `top` not raised at the tick
#   22  GT7        the folder's size left out of the mark
#   23  GT7, GT14  `moved` set at the first change only
#   24  GT9        the loop's `[ "$waited" -lt "$UPDATE_TIMEOUT" ]` removed (the loop is then never entered)
#   25  GT9        the loop's condition made `:` (red through run_case's own time limit)
#   26  GT10       `10#` removed from upd_num
#   27  GT10       upd_num's "at least" rule removed
#   28  GT10       the line that holds the tick to the standing-still limit removed (CAP)
#   29  GT14       `seen=$mark` dropped (CAP)
#   30  GT14       the UPDATE_QUIET branch removed
#   31  GT15       StateFlags left out of the mark
#   32  GT15       BytesDownloaded left out of the mark
#   33  GT15       BytesStaged left out of the mark
#   34  GT16       the standing-still default made 7200
#   35  GT16       `seen` left empty before the loop
#   36  GT17       the standing-still message built from UPDATE_TIMEOUT
#   37  GT17       the limit message built from UPDATE_STALL
#   38  GT18, GT33 the limit in all put back to 3600
#   39  GT18       upd_mins printing plain minutes
#   40  GT18       the tick's size taken from a value read once before the loop
#   41  GT19       the standing-still check moved outside the tick's `if`
#   42  GT20       the tick placed above the steam_exe_up line
#   43  GT21       the tick placed above the update_pending check
#   44  GT22       `${total:-?}` written `$total`
#   45  GT23       du's -P changed to -H
#   46  GT25       the sentence "Look at the Downloads page…" removed
#   47  GT25       "do not press it" removed
#   48  GT27       die without its _alert call
#   49  GT32       the caffeinate line removed
#   50  GT32       `kill "$caf"` removed
#   51  GT32       the `disown` after `caf=$!` removed (a "Terminated" line reaches the log)
#   52  GT33       the limit in all made 0 by default (CAP)
#   53  GT26       the old sentence put back in the dialog
#   54  GT26       the old Terminal form put back (no sentence)
#   55  GT26       the message pasted into the dialog's AppleScript source again
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
LAUNCHER="${1:-$REPO/launchers/launch-cs2-dxmt11.sh}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
# this game's own values; the long wait's part of this file reads them and is the same text in both games' files
ID=949230; OTHER_ID=3215050; GAME="Cities: Skylines II"; OTHER_GAME="Surviving Mars: Relaunched"; P=CS2
FROM=23700737; TO=25127643; HAS_PATCHES=1; MOFF=0
MSG_TAIL=" Mods follow the newest game version, so the installed build can break them."   # what this game's question says after the update's builds
ASK_WORDS='Updating can take a few minutes, or more than an hour for a large update. Keep a laptop plugged in and its lid open. To stop waiting, quit Steam.'

BLOCK="$T/block.sh"
sed -n '/^# >>> update-check/,/^# <<< update-check/p' "$LAUNCHER" > "$BLOCK"
[ -s "$BLOCK" ] || { echo "FAIL: no update-check block in $LAUNCHER"; exit 1; }
PNOTE="$T/patches-note.sh"   # defined outside the block; the block's second ensure_patches call uses it
sed -n '/^patches_note() {/,/^}/p' "$LAUNCHER" > "$PNOTE"
[ -s "$PNOTE" ] || { echo "FAIL: no patches_note in $LAUNCHER"; exit 1; }
# --- the mutants of docs/plans/long-game-updates.md (section 7). The same text in both games' files: a mutant's
#     number in this file is N + MOFF there. Each proves that it applied, or the run ends with exit 2.
mutated() { echo "REFUSED: mutant did not apply"; exit 2; }
mut() {    # <sed expression> <fixed text the block must hold afterwards, and did not hold before>
  grep -qF -- "$2" "$BLOCK" && mutated; sed -i '' "$1" "$BLOCK"; grep -qF -- "$2" "$BLOCK" || mutated
}
gone() {   # <sed expression> <fixed text the block held before, and must not hold afterwards>
  grep -qF -- "$2" "$BLOCK" || mutated; sed -i '' "$1" "$BLOCK"; grep -qF -- "$2" "$BLOCK" && mutated; return 0
}
move_tick() {   # <first|second>: the tick's `if` … `fi` is moved above the update_pending line, or above the steam_exe_up line
  python3 - "$BLOCK" "$1" <<'PY' || mutated
import io, sys
p, where = sys.argv[1], sys.argv[2]
L = io.open(p, encoding='utf-8').read().split('\n')
a = L.index('    if [ $((waited - last)) -ge "$UPDATE_TICK" ]; then'); z = L.index('    fi', a)
tick = L[a:z + 1]; del L[a:z + 1]
key = '    update_pending; rc=$?' if where == 'first' else '    steam_exe_up || die "'
i = [n for n, l in enumerate(L) if l.startswith(key)]
assert len(i) == 1 and i[0] < a
L[i[0]:i[0]] = tick
io.open(p, 'w', encoding='utf-8').write('\n'.join(L))
PY
}
new_mutant() {   # <N>
  case "$1" in
    10) gone '/^  case "\$v" in \*\[!0-9\]\*|???????????????????\*) v= ;; esac$/d' ') v= ;; esac' ;;
    11) mut 's/ "\$MANIFEST" 2>\/dev\/null | head -1)$/ "$MANIFEST" 2>\/dev\/null | tail -1)/' '2>/dev/null | tail -1)' ;;
    12) gone '/^  case "\$v" in \*\[!0-9\]\*|???????????????????\*) v= ;; esac$/d' ') v= ;; esac'
        mut 's/^  v=\$(sed -n "s\/^\[\[:space:\]\]\*\\"\$1\\"\[\[:space:\]\]\*\\"\\(\[^\\"\]\*\\)\\"\.\*\/\\1\/p" /  v=$(sed -n "s\/^[[:space:]]*\\"$1\\"[[:space:]]*\\"\\([0-9]\\{1,18\\}\\)\\".*\/\\1\/p" /' '\([0-9]\{1,18\}\)' ;;
    13) mut 's/^      else size=\$(update_size "\$kb" "\$top"); fi$/      else size=$(update_size "$(($(acf_field BytesDownloaded) \/ 1024))" "$(($(acf_field BytesDownloaded) \/ 1024))"); fi/' 'else size=$(update_size "$(($(acf_field BytesDownloaded) / 1024))"' ;;
    14) mut 's/^  kb=\$(du -skP "\$UPD_DL" /  kb=$(du -skP "${MANIFEST%\/*}" /' 'du -skP "${MANIFEST%/*}" ' ;;
    15) mut 's/^  kb=\$(du -skP "\$UPD_DL" /  kb=$(du -skP $UPD_DL /' 'du -skP $UPD_DL ' ;;
    16) mut "s/^UPD_DL=\"\\\${MANIFEST%\\/\\*}\\/downloading\\/$ID\"/UPD_DL=\"\${MANIFEST%\\/*}\\/downloading\\/$OTHER_ID\"/" "/downloading/$OTHER_ID\"" ;;
    17) gone "/^  case \"\\\$kb\" in ''|\\*\\[!0-9\\]\\*|???????????????\\*) kb=0 ;; esac\$/d" ') kb=0 ;; esac' ;;
    18) gone '/^  \[ "\$kb" -lt "\$top" \] && return 0 /d' '[ "$kb" -lt "$top" ] && return 0' ;;
    19) mut "s/^  case \"\\\$1\" in ''|\\*\\[!0-9\\]\\*|???????????????\\*) return 0 ;; esac\$/  case \"\$1\" in '') return 0 ;; esac/" "  case \"\$1\" in '') return 0 ;; esac" ;;
    20) mut "s/^  case \"\\\$kb\" in ''|\\*\\[!0-9\\]\\*|???????????????\\*) kb=0 ;; esac\$/  case \"\$kb\" in '') kb=0 ;; esac/" "  case \"\$kb\" in '') kb=0 ;; esac" ;;
    21) gone 's/; \[ "\$kb" -gt "\$top" \] && top=\$kb$//' '&& top=$kb' ;;
    22) gone 's/^  seen="\$(update_staged_kb) \$(acf_field StateFlags) /  seen="$(acf_field StateFlags) /; s/^      mark="\$kb \$(acf_field StateFlags) /      mark="$(acf_field StateFlags) /' 'mark="$kb '
        grep -q '^  seen="\$(acf_field StateFlags) ' "$BLOCK" || mutated ;;
    23) mut 's/then seen=\$mark; moved=\$waited; fi$/then seen=$mark; [ "$moved" = 0 ] \&\& moved=$waited; fi/' '[ "$moved" = 0 ] && moved=$waited; fi' ;;
    24) mut 's/^  while \[ "\$UPDATE_TIMEOUT" = 0 \] || \[ "\$waited" -lt "\$UPDATE_TIMEOUT" \]; do$/  while [ "$UPDATE_TIMEOUT" = 0 ]; do/' '  while [ "$UPDATE_TIMEOUT" = 0 ]; do' ;;
    25) mut 's/^  while \[ "\$UPDATE_TIMEOUT" = 0 \] || \[ "\$waited" -lt "\$UPDATE_TIMEOUT" \]; do$/  while :; do/' '  while :; do' ;;
    26) mut 's/^  local n=\$((10#\$1))$/  local n=$(($1))/' '  local n=$(($1))' ;;
    27) gone 's/^  if \[ "\$n" -ge "\$3" \]; then echo "\$n"; else echo "\$2"; fi$/  echo "$n"/' 'if [ "$n" -ge "$3" ]' ;;
    28) gone '/^\[ "\$UPDATE_TICK" -le "\$UPDATE_STALL" \] || UPDATE_TICK=\$UPDATE_STALL /d' '|| UPDATE_TICK=$UPDATE_STALL' ;;
    29) mut 's/then seen=\$mark; moved=\$waited; fi$/then moved=$waited; fi/' '!= "$seen" ]; then moved=$waited; fi' ;;
    30) gone '/^      if \[ \$((waited - moved)) -ge "\$UPDATE_QUIET" \]; then size=/d; s/^      else size=\$(update_size "\$kb" "\$top"); fi$/      size=$(update_size "$kb" "$top")/' '-ge "$UPDATE_QUIET" ]' ;;
    31) gone 's/ \$(acf_field StateFlags) \$(acf_field BytesDownloaded) \$(acf_field BytesStaged)"$/ $(acf_field BytesDownloaded) $(acf_field BytesStaged)"/' ' $(acf_field StateFlags) $(acf_field BytesDownloaded)' ;;
    32) gone 's/ \$(acf_field BytesDownloaded) \$(acf_field BytesStaged)"$/ $(acf_field BytesStaged)"/' '$(acf_field BytesDownloaded) $(acf_field BytesStaged)"' ;;
    33) gone 's/ \$(acf_field BytesDownloaded) \$(acf_field BytesStaged)"$/ $(acf_field BytesDownloaded)"/' '$(acf_field BytesDownloaded) $(acf_field BytesStaged)"' ;;
    34) mut "s/^UPDATE_STALL=\\\$(upd_num \"\\\${${P}_UPDATE_STALL:-}\" 3600 1) /UPDATE_STALL=\$(upd_num \"\${${P}_UPDATE_STALL:-}\" 7200 1) /" "_UPDATE_STALL:-}\" 7200 1)" ;;
    35) mut 's/^  seen="\$(update_staged_kb) .*$/  seen=""/' '  seen=""' ;;
    36) mut 's/in the game update for \$(upd_mins \$UPDATE_STALL), so /in the game update for $(upd_mins $UPDATE_TIMEOUT), so /' 'in the game update for $(upd_mins $UPDATE_TIMEOUT), so ' ;;
    37) mut 's/is not finished after \$(upd_mins \$UPDATE_TIMEOUT), so /is not finished after $(upd_mins $UPDATE_STALL), so /' 'is not finished after $(upd_mins $UPDATE_STALL), so ' ;;
    38) mut "s/_UPDATE_TIMEOUT:-}\" 86400 0) /_UPDATE_TIMEOUT:-}\" 3600 0) /" "_UPDATE_TIMEOUT:-}\" 3600 0) " ;;
    39) gone 's/^  if \[ "\$h" = 0 \]; then echo "\$m min"; .*$/  echo "$(($1 \/ 60)) min"/' 'if [ "$h" = 0 ]; then echo "$m min"' ;;
    40) mut 's/^  seen="\$(update_staged_kb) /  local first; first=$(update_staged_kb); seen="$first /; s/^      else size=\$(update_size "\$kb" "\$top"); fi$/      else size=$(update_size "$first" "$first"); fi/' 'else size=$(update_size "$first" "$first"); fi'
        grep -q '^  local first; first=\$(update_staged_kb); seen="\$first ' "$BLOCK" || mutated ;;
    41) python3 - "$BLOCK" <<'PY' || mutated
import io, sys
p = sys.argv[1]
L = io.open(p, encoding='utf-8').read().split('\n')
i = [n for n, l in enumerate(L) if l.startswith('      [ $((waited - moved)) -ge "$UPDATE_STALL" ] && die "')]
assert len(i) == 1
line = L.pop(i[0])[2:]
a = L.index('    if [ $((waited - last)) -ge "$UPDATE_TICK" ]; then'); z = L.index('    fi', a)
L.insert(z + 1, line)
io.open(p, 'w', encoding='utf-8').write('\n'.join(L))
PY
        grep -q '^    \[ \$((waited - moved)) -ge "\$UPDATE_STALL" \] && die "' "$BLOCK" || mutated ;;
    42) move_tick second; [ "$(grep -n -m1 'if \[ \$((waited - last)) -ge' "$BLOCK" | cut -d: -f1)" -lt "$(grep -n -m1 '^    steam_exe_up || die ' "$BLOCK" | cut -d: -f1)" ] || mutated ;;
    43) move_tick first; [ "$(grep -n -m1 'if \[ \$((waited - last)) -ge' "$BLOCK" | cut -d: -f1)" -lt "$(grep -n -m1 '^    update_pending; rc=' "$BLOCK" | cut -d: -f1)" ] || mutated ;;
    44) mut 's/to stage \${total:-?} bytes/to stage $total bytes/' 'to stage $total bytes' ;;
    45) mut 's/^  kb=\$(du -skP "\$UPD_DL" /  kb=$(du -skH "$UPD_DL" /' 'du -skH "$UPD_DL" ' ;;
    46) gone "/seen no progress/s/ Look at the Downloads page in Steam's window: [^.]*\\.//" 'Look at the Downloads page' ;;
    47) sed -i '' '/seen no progress/s/do not press it: //' "$BLOCK"; grep 'seen no progress' "$BLOCK" | grep -q 'do not press it' && mutated ;;
    48) ;;   # applied to the launcher's die, where the long wait's cases cut it out (below)
    49) gone '/^  caffeinate -i -w \$\$ /d' 'caffeinate -i -w' ;;
    50) gone 's/then kill "\$caf" 2>\/dev\/null; echo "Game updated/then echo "Game updated/' 'kill "$caf"' ;;
    51) gone 's/ & caf=\$!; disown   # the Mac/ \& caf=$!   # the Mac/' 'caf=$!; disown' ;;
    52) mut "s/_UPDATE_TIMEOUT:-}\" 86400 0) /_UPDATE_TIMEOUT:-}\" 0 0) /" "_UPDATE_TIMEOUT:-}\" 0 0) " ;;
    53) mut 's/ -- "\$msg \$UPD_ASK_WORDS" "\$TITLE" / -- "$msg Updating takes several minutes." "$TITLE" /' ' -- "$msg Updating takes several minutes." "$TITLE" ' ;;
    54) mut 's/^        printf .%s %s\\nUpdate first? \(.*\) "\$msg" "\$UPD_ASK_WORDS" "\$UPDATE_ASK_SECS"$/        printf '"'"'%s\\nUpdate first? \1 "$msg" "$UPDATE_ASK_SECS"/' "        printf '%s\\nUpdate first? " ;;
    55) python3 - "$BLOCK" <<'PY' || mutated
import io, sys
p = sys.argv[1]; s = io.open(p, encoding='utf-8').read()
a = s.index('        btn=$(osascript '); b = s.index('\n', a)
s = s[:a] + '        btn=$(osascript -e "button returned of (display dialog \\"$msg $UPD_ASK_WORDS\\" buttons {\\"Play anyway\\", \\"Update first\\"} default button \\"Update first\\" with title \\"$TITLE\\" giving up after $UPDATE_ASK_SECS)" 2>/dev/null)' + s[b:]
io.open(p, 'w', encoding='utf-8').write(s)
PY
        grep -q 'display dialog \\"\$msg \$UPD_ASK_WORDS\\" buttons' "$BLOCK" || mutated ;;
    *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
  esac
}
NEWMUT=0
case "${MUTANT:-0}" in
  0) ;;
  1) sed -i '' -e 's/^  echo "Updating the game through Steam /  note "Updating the game through Steam /' -e '/^  step 4 "Updating the game\. A large /d' "$BLOCK"
     grep -q '^  note "Updating the game through Steam ' "$BLOCK" && ! grep -q 'step 4 "Updating the game\. A large ' "$BLOCK" || mutated ;;
  2) sed -i '' -e 's/^      echo "Still updating the game /      note "Still updating the game /' -e '/^      step 4 "Updating the game: /d' "$BLOCK"
     grep -q '^      note "Still updating the game ' "$BLOCK" && ! grep -q 'step 4 "Updating the game: ' "$BLOCK" || mutated ;;
  3) sed -i '' 's/echo "Game updated to build \$UPD_FROM\."; step 4 "The game is updated…"; return 0; fi$/note "Game updated to build $UPD_FROM."; return 0; fi/' "$BLOCK"
     grep -q 'note "Game updated to build \$UPD_FROM\."; return 0; fi$' "$BLOCK" || mutated ;;
  4) gone '/^  \[ "\$kb" -lt 97657 \] && return 0 /d' '[ "$kb" -lt 97657 ] && return 0' ;;
  5) echo "REFUSED: mutant 5 is retired (docs/plans/long-game-updates.md, 4.6)"; exit 2 ;;
  6) sed -i '' 's/^  ensure_patches || patches_note \$? update$/  ensure_patches || patches_note 1 update/' "$BLOCK"
     grep -q '^  ensure_patches || patches_note 1 update$' "$BLOCK" || mutated ;;
  7) sed -i '' 's/^  \[ "\$QUIET" = 1 \] && _alert "\$s" warning$/  note "$s"/' "$PNOTE"
     grep -q '^  note "\$s"$' "$PNOTE" || mutated ;;
  8) sed -i '' "s/^  case \"\$UPD_TO\" in ''|0|/  case \"\$UPD_TO\" in ''|/" "$BLOCK"
     grep -q '^  case "\$UPD_TO" in '"''"'|"\$UPD_FROM")' "$BLOCK" || mutated ;;
  9) gone '/is not finished after/s/ Steam is still open and may still be updating it: .* for what holds the update up\."$/"/' 'may still be updating it' ;;
  *) NEWMUT=$((MUTANT + MOFF)); new_mutant "$NEWMUT" ;;
esac

SAPPS="$T/Program Files (x86)/Steam/steamapps"; MF="$SAPPS/appmanifest_$ID.acf"
mkdir -p "$SAPPS"
# mk_manifest <flags> <buildid> <target> [file]. BYTES_TODO, BYTES_DONE, BYTES_TOSTAGE and BYTES_STAGED replace the
# four counts, BUILDID the build number, and OMIT="<key> <key>" leaves top-level keys out. A depot's entry holds a
# second, deeper BytesDownloaded and BytesToDownload pair, as a real manifest can. Read by the cases of sim_case too.
cat > "$T/lib.sh" <<LIB
MF="\${MF:-$MF}"
mk_manifest() {
  local f="\${4:-\$MF}"
  cat <<EOF | awk -v omit=" \${OMIT:-} " '{ k = \$1; gsub(/"/, "", k); if (/^\\t"/ && index(omit, " " k " ")) next; print }' > "\$f.new" && mv "\$f.new" "\$f"
"AppState"
{
	"appid"		"$ID"
	"StateFlags"		"\$1"
	"buildid"		"\${BUILDID:-\$2}"
	"BytesToDownload"		"\${BYTES_TODO:-5108493840}"
	"BytesDownloaded"		"\${BYTES_DONE:-0}"
	"BytesToStage"		"\${BYTES_TOSTAGE:-6000000000}"
	"BytesStaged"		"\${BYTES_STAGED:-0}"
	"TargetBuildID"		"\$3"
	"InstalledDepots"
	{
		"$((ID + 1))"
		{
			"manifest"		"759759680630981357"
			"size"		"82891646983"
		}
	}
	"DlcDownloads"
	{
		"$((ID + 2))"
		{
			"BytesDownloaded"		"111"
			"BytesToDownload"		"222"
		}
	}
}
EOF
}
LIB
. "$T/lib.sh"

# Fake wine: logs argv, and on a steam:// URL rewrites the manifest to the finished state after
# FAKE_DELAY seconds (unset FAKE_DELAY = Steam never finishes).
FAKEWINE="$T/wine64"
cat > "$FAKEWINE" <<'EOF'
#!/bin/bash
echo "$*" >> "$FAKE_ARGLOG"
case "$*" in *steam://*)
  [ -n "${FAKE_DELAY:-}" ] && ( sleep "$FAKE_DELAY"
    sed -e 's/"StateFlags"\t\t"[0-9]*"/"StateFlags"\t\t"4"/' \
        -e "s/\"buildid\"\t\t\"[0-9]*\"/\"buildid\"\t\t\"$FAKE_NEWBUILD\"/" \
        "$FAKE_MANIFEST" > "$FAKE_MANIFEST.new" && mv "$FAKE_MANIFEST.new" "$FAKE_MANIFEST" ) & ;;
esac
exit 0
EOF
chmod +x "$FAKEWINE"
# Fakes first on PATH for every case: an `osascript` that records its arguments, one a line, and answers with
# FAKE_BUTTON; and a `caffeinate` that does nothing, so that no test keeps this Mac awake.
FAKEBIN="$T/fakebin"; mkdir -p "$FAKEBIN"
printf '%s\n' '#!/bin/bash' 'printf "%s\n" "$@" >> "${FAKE_OSALOG:-/dev/null}"' '[ -n "${FAKE_BUTTON:-}" ] && echo "$FAKE_BUTTON"' 'exit 0' > "$FAKEBIN/osascript"
printf '%s\n' '#!/bin/bash' 'exit 0' > "$FAKEBIN/caffeinate"
chmod +x "$FAKEBIN/osascript" "$FAKEBIN/caffeinate"
# A real-time case ends after CASE_LIMIT seconds whatever the block does (the alarm outlives the exec): a mutant
# that never leaves the wait is red and does not hang the file. macOS has no `timeout`.
CASE_LIMIT=40
limited() { python3 -c 'import os, signal, sys; signal.alarm(int(sys.argv[1])); os.execvp(sys.argv[2], sys.argv[2:])' "$CASE_LIMIT" "$@"; }

# run_case <name> <stdin-file> <env...> — runs check_game_update in a clean subshell, output to $T/<name>.out.
# Every case caps the update wait at 15 s, and ends after CASE_LIMIT seconds whatever happens.
run_case() {
  local name="$1" in="$2"; shift 2
  : > "$T/$name.args"
  env PATH="$FAKEBIN:$PATH" CS2_UPDATE_TIMEOUT=15 "$@" FAKE_ARGLOG="$T/$name.args" FAKE_MANIFEST="$MF" MF="$MF" \
    python3 -c 'import os, signal, sys; signal.alarm(int(sys.argv[1])); os.execvp(sys.argv[2], sys.argv[2:])' "$CASE_LIMIT" bash -c '
      set -u
      QUIET="${QUIET:-0}"; TITLE="Cities: Skylines II"; WINE="'"$FAKEWINE"'"; STEAM="steam.exe"
      MANIFEST="${MANIFEST_OVERRIDE:-$MF}"
      note() { echo "NOTE: $1"; }
      step() { echo "STEP $1: $2"; }
      die()  { echo "DIE: $1"; exit 1; }
      steam_exe_up() { [ "${FAKE_STEAM_GONE:-0}" = 1 ] && return 1; return 0; }
      ensure_patches() { echo "ENSURE_PATCHES"; return "${PATCHES_RC:-0}"; }
      _alert() { echo "ALERT: $1 [${2:-}]"; }
      . "'"$PNOTE"'"
      . "'"$BLOCK"'"
      check_game_update
      echo "RC:$?"
    ' < "$in" > "$T/$name.out" 2>&1
}

PASS=0; FAIL=0
expect() {   # expect <name> has|lacks <regex>
  local name="$1" mode="$2" re="$3" hit=0
  grep -qE -- "$re" "$T/$name.out" "$T/$name.args" 2>/dev/null && hit=1
  if { [ "$mode" = has ] && [ "$hit" = 1 ]; } || { [ "$mode" = lacks ] && [ "$hit" = 0 ]; }; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1)); echo "FAIL [$name] expected $mode /$re/ — output:"; sed 's/^/    /' "$T/$name.out" | head -40
    [ -s "$T/$name.args" ] && sed 's/^/    wine: /' "$T/$name.args"
  fi
}

NUL=/dev/null

# 1. clean manifest: StateFlags 4, buildid == TargetBuildID -> not flagged
mk_manifest 4 25127643 25127643; run_case current $NUL
expect current has 'is current'; expect current lacks 'WARNING|steam://'

# 2. TargetBuildID 0 is "no target", not a pending build
mk_manifest 4 25127643 0; run_case target0 $NUL
expect target0 has 'is current'

# 3. the real 2026-10-10 state: StateFlags 6, build ids differ -> flagged; headless -> warn, launch
mk_manifest 6 23700737 25127643; run_case headless $NUL
expect headless has 'WARNING: game update waiting \(build 23700737 -> 25127643\)'
expect headless lacks 'steam://|ENSURE_PATCHES'; expect headless has 'RC:0'

# 4. StateFlags 4 but a different target build is still pending
mk_manifest 4 23700737 25127643; run_case flags4mismatch $NUL CS2_UPDATE=skip
expect flags4mismatch has 'WARNING: game update waiting'

# 5. StateFlags not 4 with no target recorded still counts
mk_manifest 6 23700737 ""; run_case flagsonly $NUL CS2_UPDATE=skip
expect flagsonly has 'WARNING: game update waiting \(installed build 23700737\)'

# 5b. Steam has marked an update as needed and has not written the new build's number yet: it writes 0
#     (the MacBook, 2026-12-04, StateFlags not 4). Said without a number, never as "-> 0"
mk_manifest 1046 23700737 0; run_case target0pending $NUL CS2_UPDATE=skip
expect target0pending has 'WARNING: game update waiting \(installed build 23700737\) — launching'
expect target0pending lacks '-> 0'

# 6. unreadable manifest -> skipped, never fatal; and a StateFlags that is no number reads as unreadable
run_case nomanifest $NUL MANIFEST_OVERRIDE="$T/does-not-exist.acf"
expect nomanifest has 'update check skipped'; expect nomanifest has 'RC:0'
mk_manifest 'six' 23700737 25127643; run_case flagsword $NUL
expect flagsword has 'update check skipped'; expect flagsword has 'RC:0'; expect flagsword lacks 'steam://'
OMIT=StateFlags mk_manifest 6 23700737 25127643; run_case noflags $NUL
expect noflags has 'update check skipped'

# 7. apply: Steam finishes after 2 s -> validate forwarded, success noted, patches re-ensured
mk_manifest 6 23700737 25127643
run_case apply $NUL CS2_UPDATE=apply CS2_UPDATE_POLL=1 CS2_UPDATE_TICK=1 FAKE_DELAY=2 FAKE_NEWBUILD=25127643
expect apply has 'steam.exe steam://validate/949230'
expect apply has 'Game updated to build 25127643'
expect apply has 'ENSURE_PATCHES'; expect apply lacks 'DIE'
# 7b. each of the three progress messages is a line of detail in the log and a step 4 for the player's
#     window, never a pop-up. UPDATE_TICK is 1 s here so that "so far" is reached; it is 60 in a launch.
#     There is no download folder here, so the real du reads 0 KB and the player's line carries no size.
expect apply has '^Updating the game through Steam \(build 23700737 -> 25127643\)…$'
expect apply has '^STEP 4: Updating the game\. A large update can take over an hour…$'
expect apply has '^Still updating the game — 0 min so far \(StateFlags 6, 0 KB in the download folder, to stage 6000000000 bytes, last change at 0 min\)\.$'
expect apply has '^STEP 4: Updating the game: 0 min so far…$'
expect apply has '^Game updated to build 25127643\.$'
expect apply has '^STEP 4: The game is updated…$'
expect apply lacks '^NOTE: (Updating the game|Still updating|Game updated)'
expect apply lacks 'Terminated|syntax error|integer expression|unbound variable|command not found'

# 7c. a fix not out yet for the new build (ensure_patches returns 3), or another failure (1), after the update:
#     from the app (QUIET=1) an alert that waits and no notification; from a terminal the printed line
NOFIX_SENT='The game is updated\. Not every Mac fix is out yet for the new build; it may still run\. See INSTALL\.md, After a game update\.'
FAIL_SENT="WARNING: some fixes did not apply to the new game build — see INSTALL\.md 'After a game update'\."
for q in 1 0; do for prc in 3 1; do
  mk_manifest 6 23700737 25127643
  run_case "patches$prc-q$q" $NUL QUIET=$q PATCHES_RC=$prc CS2_UPDATE=apply CS2_UPDATE_POLL=1 FAKE_DELAY=1 FAKE_NEWBUILD=25127643
done; done
expect patches3-q1 has "^$NOFIX_SENT\$"; expect patches3-q1 has "^ALERT: $NOFIX_SENT \[warning\]\$"
expect patches3-q1 lacks '^NOTE: |not every patch|some fixes did not apply'; expect patches3-q1 has 'RC:0'
expect patches3-q0 has "^$NOFIX_SENT\$"; expect patches3-q0 lacks '^ALERT|^NOTE: '
expect patches1-q1 has "^$FAIL_SENT\$"; expect patches1-q1 has "^ALERT: $FAIL_SENT \[warning\]\$"
expect patches1-q1 lacks '^NOTE: |Not every Mac fix'
expect patches1-q0 has "^$FAIL_SENT\$"; expect patches1-q0 lacks '^ALERT|^NOTE: '

# 8 (GT9). apply, Steam never finishes -> dies at the limit in all, with the whole message, and does not repatch
mk_manifest 6 23700737 25127643
run_case timeout $NUL CS2_UPDATE=apply CS2_UPDATE_POLL=1 CS2_UPDATE_TIMEOUT=3
expect timeout has "^DIE: The game update is not finished after 0 min, so Cities: Skylines II will not start this time\\. Steam is still open and may still be updating it: leave Steam open and keep the Mac awake\\. When Cities: Skylines II shows a Play button in Steam's library, do not press it: quit Steam \\(in Steam's menu, Steam > Exit\\), then start the game again from its app\\. If no Play button comes, look at the Downloads page in Steam's window for what holds the update up\\.\$"
expect timeout lacks 'ENSURE_PATCHES|seen no progress'

# 9. apply, Steam exits mid-update -> dies with that reason
mk_manifest 6 23700737 25127643
run_case steamgone $NUL CS2_UPDATE=apply CS2_UPDATE_POLL=1 FAKE_STEAM_GONE=1
expect steamgone has '^DIE: Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\.$'

# 9b. the size in the player's line comes from the download folder now: GT1 to GT5, below.

# 9c. the app's dialog (QUIET=1), under /bin/bash 3.2, the shell the app runs: a fake `osascript` answers.
#     Its text travels as arguments since step G3 (GT26, below); its answer is assigned before it is tested.
dialog_case() {   # dialog_case <name> <button or empty> <env...>; BUILDID replaces the installed build's number
  local name="$1" button="$2"; shift 2
  : > "$T/$name.args"; : > "$T/$name.osa"
  mk_manifest 6 23700737 25127643
  env PATH="$FAKEBIN:$PATH" FAKE_BUTTON="$button" FAKE_OSALOG="$T/$name.osa" CS2_UPDATE_TIMEOUT=15 "$@" \
    FAKE_ARGLOG="$T/$name.args" FAKE_MANIFEST="$MF" MF="$MF" \
    /bin/bash -c '
      set -u
      QUIET=1; TITLE="Cities: Skylines II"; WINE="'"$FAKEWINE"'"; STEAM="steam.exe"; MANIFEST="$MF"
      note() { echo "NOTE: $1"; }; step() { echo "STEP $1: $2"; }; die() { echo "DIE: $1"; exit 1; }
      steam_exe_up() { return 0; }; ensure_patches() { echo "ENSURE_PATCHES"; }
      . "'"$BLOCK"'"
      check_game_update; echo "RC:$?"
    ' < "$NUL" > "$T/$name.out" 2>&1
}
dialog_case dlgupdate "Update first" CS2_UPDATE_POLL=1 FAKE_DELAY=1 FAKE_NEWBUILD=25127643
expect dlgupdate has 'steam://validate/949230'; expect dlgupdate has 'ENSURE_PATCHES'
expect dlgupdate lacks 'too many arguments|WARNING: game update waiting'
if grep -q 'buttons {"Play anyway", "Update first"}' "$T/dlgupdate.osa"; then PASS=$((PASS + 1))
else FAIL=$((FAIL + 1)); echo "FAIL dlgupdate: osascript did not get the dialog's buttons whole"; fi
dialog_case dlgplay "Play anyway"
expect dlgplay has 'WARNING: game update waiting'; expect dlgplay lacks 'steam://|too many arguments'
dialog_case dlgnone ""
expect dlgnone has 'WARNING: game update waiting'; expect dlgnone lacks 'steam://|too many arguments'

# 10-12. interactive terminal (`script` supplies a tty): "n" plays, Enter updates, silence plays.
#        Input is held back 1 s: typed before the prompt, `script` loses it and sends EOF, which
#        also means "play" — so an undelayed "n" case passes vacuously (it did, 2026-10-10).
tty_case() {   # tty_case <name> <input> <env...>
  local name="$1" input="$2"; shift 2
  : > "$T/$name.args"
  printf '%s' "$input" > "$T/$name.in"
  mk_manifest 6 23700737 25127643
  # shellcheck disable=SC2016
  env PATH="$FAKEBIN:$PATH" CS2_UPDATE_TIMEOUT=15 "$@" FAKE_ARGLOG="$T/$name.args" FAKE_MANIFEST="$MF" MF="$MF" \
    script -q "$T/$name.out" bash -c '
      set -u
      QUIET=0; TITLE="Cities: Skylines II"; WINE="'"$FAKEWINE"'"; STEAM="steam.exe"; MANIFEST="$MF"
      note() { echo "NOTE: $1"; }; step() { echo "STEP $1: $2"; }; die() { echo "DIE: $1"; exit 1; }
      steam_exe_up() { return 0; }; ensure_patches() { echo "ENSURE_PATCHES"; }
      . "'"$BLOCK"'"
      check_game_update; echo "RC:$?"
    ' < <(sleep 1; cat "$T/$name.in"; sleep 20) > /dev/null 2>&1
}
tty_case ttyno $'n\n'
expect ttyno has 'Update first\? \[Y/n\]'; expect ttyno has 'WARNING: game update waiting'
expect ttyno lacks 'steam://'
tty_case ttyyes $'\n' CS2_UPDATE_POLL=1 FAKE_DELAY=1 FAKE_NEWBUILD=25127643
expect ttyyes has 'steam://validate/949230'; expect ttyyes has 'ENSURE_PATCHES'
tty_case ttysilent '' CS2_UPDATE_ASK_SECS=1
expect ttysilent has 'WARNING: game update waiting'; expect ttysilent lacks 'steam://'

# ---------------------------------------------------------------------------------------------------------
# The long wait (docs/plans/long-game-updates.md, section 7): rows GT1 to GT33, on a simulated clock.
# This part is the same text in both games' test-update-check.sh; the values at the head of the file
# (ID, OTHER_ID, GAME, OTHER_GAME, P, WINEVAR, HAS_PATCHES) make it each game's own.
#
# sim_case <name> <text> <env...>: runs the block under /bin/bash with sleep, du, caffeinate, kill, steam_exe_up,
# step, note, die and ensure_patches as shell functions, defined before the block is read. <text> is shell: what
# it runs at once sets the case up, and its scenario() is called after every sleep with NOW, the clock in
# seconds. sleep adds its argument to the clock; after SIM_CAP polls (400) it prints CAP and ends the case.
#   DU_KB=<n>|missing|abc   what the fake du prints (missing: nothing, and it returns 1)
#   STEAM_UP=1|0            what steam_exe_up answers
#   mf <StateFlags>         writes the manifest of an update that is waiting, with the BYTES_* values set
#   mf_done                 writes the manifest of the finished update
#   SIM_REALDU=1            the real du;  SIM_REAL=1  the launcher's own die, _alert and step (GT27)
#   SIM_DIRECT=1            after the block is read, direct() of <text> is called and no update is checked for
# Output: <name>.out (stdout), <name>.err (stderr), <name>.args (the wine log), <name>.rec (caffeinate, kill
# and wine calls, in the order they were written), <name>.du (the fake du's arguments, one call a line, each
# argument in <>), <name>.osa (the fake osascript's arguments, one a line).
cat > "$T/sim.sh" <<'EOF'
set -u
. "$SIM_T/lib.sh"
NOW=0; POLLS=0; DU_KB=0; STEAM_UP=1
REC="$SIM_T/$SIM_NAME.rec"
STEAM="steam.exe"; MANIFEST="$MF"
fakewine() { echo "$*" >> "$SIM_T/$SIM_NAME.args"; echo "wine $*" >> "$REC"; }
WINE=fakewine; STEAM_WINE=fakewine
mf() { mk_manifest "$1" "$SIM_FROM" "$SIM_TO"; }
mf_done() { mk_manifest 4 "$SIM_TO" "$SIM_TO"; }
scenario() { :; }
sleep() {
  NOW=$((NOW + $1)); POLLS=$((POLLS + 1))
  if [ "$POLLS" -gt "${SIM_CAP:-400}" ]; then echo "CAP"; exit 3; fi
  scenario
  return 0
}
if [ "${SIM_REALDU:-0}" != 1 ]; then
  du() {
    printf '<%s>' "$@" >> "$SIM_T/$SIM_NAME.du"; echo >> "$SIM_T/$SIM_NAME.du"
    [ "$DU_KB" = missing ] && return 1
    local last; for last in "$@"; do :; done
    printf '%s\t%s\n' "$DU_KB" "$last"
  }
fi
caffeinate() { echo "caffeinate $*" >> "$REC"; }
kill() { echo "kill $*" >> "$REC"; }
steam_exe_up() { [ "$STEAM_UP" = 1 ]; }
ensure_patches() { echo "ENSURE_PATCHES"; return 0; }
patches_note() { echo "PATCHES_NOTE $*"; }
if [ "${SIM_REAL:-0}" = 1 ]; then
  QUIET=1; PANEL=1; STEPS=5; TITLE="$SIM_TITLE"
  . "$SIM_T/feedback.sh"
  . "$SIM_T/die.sh"
else
  QUIET="${QUIET:-0}"; TITLE="$SIM_TITLE"
  step() { echo "STEP $1: $2"; }
  note() { echo "NOTE: $1"; }
  die()  { echo "DIE: $1"; exit 1; }
  _alert() { echo "ALERT: $1 [${2:-}]"; }
fi
. "$SIM_T/$SIM_NAME.scen"
. "$SIM_T/block.sh"
if [ "${SIM_DIRECT:-0}" = 1 ]; then direct; else check_game_update; echo "RC:$?"; fi
EOF
sim_case() {
  local name="$1" text="$2"; shift 2
  : > "$T/$name.args"; : > "$T/$name.rec"; : > "$T/$name.du"; : > "$T/$name.osa"
  printf '%s\n' "$text" > "$T/$name.scen"
  rm -rf "$SAPPS/downloading"; mk_manifest 6 "$FROM" "$TO"
  ( cd "$T/cwd" && env PATH="$FAKEBIN:$PATH" FAKE_OSALOG="$T/$name.osa" "$@" SIM_T="$T" SIM_NAME="$name" SIM_TITLE="$GAME" SIM_FROM="$FROM" SIM_TO="$TO" MF="$MF" \
      /bin/bash "$T/sim.sh" < /dev/null > "$T/$name.out" 2> "$T/$name.err" )
}
count() { grep -cE -- "$2" "$T/$1" 2>/dev/null; }   # <file under $T> <regex>: the number of lines that match
is() {   # is <what> <got> <want>
  if [ "$2" = "$3" ]; then PASS=$((PASS + 1)); else FAIL=$((FAIL + 1)); echo "FAIL [$1] got '$2', want '$3'"; fi
}
LOGLINE='^Still updating the game — '      # a "log line" of section 7
STEPLINE='^STEP 4: Updating the game: '     # a "step line"
quiet_err() { is "$1: nothing on stderr" "$(cat "$T/$1.err")" ""; }
UPD="${P}_UPDATE=apply"; POLL60="${P}_UPDATE_POLL=60"
GROW='DU_KB=1000000
scenario() { DU_KB=$((1000000 + NOW * 100)); }'   # the folder grows at every poll, Steam never finishes
mkdir -p "$T/cwd"
sed -n '/^# >>> launch-feedback (/,/^# <<< launch-feedback$/p' "$LAUNCHER" > "$T/feedback.sh"
sed -n '/^die() {/,/^}/p' "$LAUNCHER" > "$T/die.sh"
[ -s "$T/feedback.sh" ] && [ -s "$T/die.sh" ] || { echo "FAIL: no launch-feedback block or no die in $LAUNCHER"; exit 1; }
if [ "$NEWMUT" = 48 ]; then
  sed -i '' 's/_alert "\$1"$/:/' "$T/die.sh"; grep -q '_alert' "$T/die.sh" && mutated
fi
STALL_MSG="The app has seen no progress in the game update for 1 h, so it has stopped waiting and $GAME will not start this time\\. Steam is still open\\. Look at the Downloads page in Steam's window: the update may be paused, waiting behind another download, or stopped because the disk is full or the internet connection is gone\\. Once it runs again, leave Steam open and keep the Mac awake\\. When $GAME shows a Play button in Steam's library, do not press it: quit Steam \\(in Steam's menu, Steam > Exit\\), then start the game again from its app\\."

# GT1. the size comes from the folder, not from the manifest's counts (the MacBook's numbers of 2026-12-04)
MAC='DU_KB=54391316; BYTES_TOSTAGE=77067439482; BYTES_STAGED=7967037004; BYTES_DONE=640342208; BYTES_TODO=67329044880; mf 1046
scenario() { [ "$NOW" -ge 120 ] && mf_done; return 0; }'
sim_case gt1 "$MAC" $UPD $POLL60
is "gt1: one step line" "$(count gt1.out "$STEPLINE")" 1
expect gt1 has '^STEP 4: Updating the game: 1 min so far, 55\.6 GB written…$'
is "gt1: no step line holds 0.6 or of" "$(grep -E -- "$STEPLINE" "$T/gt1.out" | grep -cE '0\.6| of ')" 0
expect gt1 has "^Game updated to build $TO\\.\$"
# GT22. the log line's form; a total that is missing or no number reads as ?
expect gt1 has '^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage 77067439482 bytes, last change at 0 min\)\.$'
sim_case gt22a "OMIT=BytesToStage; $MAC" $UPD $POLL60
expect gt22a has '^Still updating the game — 1 min so far \(StateFlags 1046, 54391316 KB in the download folder, to stage \? bytes, last change at 0 min\)\.$'
sim_case gt22b "BYTES_TOSTAGE='1). Sign in (2'
DU_KB=54391316; mf 1046
scenario() { [ \"\$NOW\" -ge 120 ] && mf_done; return 0; }" $UPD $POLL60
expect gt22b has ', to stage \? bytes, last change at 0 min\)\.$'; expect gt22b lacks 'Sign in'
# GT23. the call and the path: one form of the du call; a download folder that is a link reads 0
is "gt23: du is called in one form, -skP and the folder" "$(LC_ALL=C sort -u "$T/gt1.du")" "<-skP><$T/Program Files (x86)/Steam/steamapps/downloading/$ID>"
is "gt23: du was called" "$([ "$(wc -l < "$T/gt1.du" | tr -d ' ')" -ge 2 ] && echo yes)" yes
LINK='mkdir -p "$SIM_T/tree" "${MF%/*}/downloading"; dd if=/dev/zero of="$SIM_T/tree/f" bs=1024 count=4096 2>/dev/null
ln -s "$SIM_T/tree" "${MF%/*}/downloading/'"$ID"'"
scenario() { [ "$NOW" -ge 120 ] && mf_done; return 0; }'
sim_case gt23 "$LINK" SIM_REALDU=1 $UPD $POLL60
expect gt23 has ', 0 KB in the download folder, '; quiet_err gt23

# GT2. the real du on the real form of the path, with the other game's folder beside it
TWO='mkdir -p "${MF%/*}/downloading/'"$ID"'" "${MF%/*}/downloading/'"$OTHER_ID"'"
dd if=/dev/zero of="${MF%/*}/downloading/'"$ID"'/f" bs=1024 count=2048 2>/dev/null
dd if=/dev/zero of="${MF%/*}/downloading/'"$OTHER_ID"'/f" bs=1024 count=4096 2>/dev/null
scenario() { [ "$NOW" -ge 120 ] && mf_done; return 0; }'
sim_case gt2 "$TWO" SIM_REALDU=1 $UPD $POLL60
expect gt2 has ', 2048 KB in the download folder, '; quiet_err gt2

# GT3. no download folder, the real du
sim_case gt3 'scenario() { [ "$NOW" -ge 120 ] && mf_done; return 0; }' SIM_REALDU=1 $UPD $POLL60
expect gt3 has ', 0 KB in the download folder, '; quiet_err gt3
expect gt3 has '^STEP 4: Updating the game: 1 min so far…$'

# GT4. update_size called directly, and a du that prints no number
sim_case gt4 'direct() {
  echo "a[$(update_size 97656 97656)]"; echo "b[$(update_size 97657 97657)]"; echo "c[$(update_size 54391316 60000000)]"
  echo "d[$(update_size abc 0)]"; echo "e[$(update_size "" 5)]"; echo "f[$(update_size " 5" 5)]"
  echo "g[$(update_size 123456789012345 0)]"
}' SIM_DIRECT=1
is "gt4: update_size, seven calls" "$(tr '\n' ' ' < "$T/gt4.out")" "a[] b[, 0.1 GB written] c[] d[] e[] f[] g[] "
quiet_err gt4
sim_case gt4du 'DU_KB=abc
scenario() { [ "$NOW" -ge 120 ] && mf_done; return 0; }' $UPD $POLL60
expect gt4du has ', 0 KB in the download folder, '; quiet_err gt4du

# GT5. the size never runs backwards
sim_case gt5 'scenario() { case "$NOW" in 60) DU_KB=50000000 ;; 120) DU_KB=75000000 ;; 180) DU_KB=20000000 ;; 240) DU_KB=0 ;; 300) mf_done ;; esac; }' $UPD $POLL60
is "gt5: the four step lines" "$(grep -E -- "$STEPLINE" "$T/gt5.out" | tr '\n' '|')" \
  "STEP 4: Updating the game: 1 min so far, 51.2 GB written…|STEP 4: Updating the game: 2 min so far, 76.8 GB written…|STEP 4: Updating the game: 3 min so far…|STEP 4: Updating the game: 4 min so far…|"
expect gt5 has "^Game updated to build $TO\\.\$"

# GT7. moving until the limit in all
sim_case gt7 "$GROW" $UPD $POLL60 "${P}_UPDATE_STALL=120" "${P}_UPDATE_TIMEOUT=600"
expect gt7 has '^DIE: The game update is not finished after 10 min, so '; expect gt7 lacks 'seen no progress'
is "gt7: log lines" "$(count gt7.out "$LOGLINE")" 10

# GT10. settings that are no plain number
for v in 08 0800 0 00 abc "" 12345678901234567890123 -1 " 5"; do
  sim_case gt10v 'direct() { echo "$UPDATE_POLL $UPDATE_TICK $UPDATE_STALL $UPDATE_TIMEOUT $UPDATE_ASK_SECS"; }' SIM_DIRECT=1 \
    "${P}_UPDATE_POLL=$v" "${P}_UPDATE_TICK=$v" "${P}_UPDATE_STALL=$v" "${P}_UPDATE_TIMEOUT=$v" "${P}_UPDATE_ASK_SECS=$v"
  case "$v" in 08) want="8 8 8 8 8" ;; 0800) want="800 800 800 800 800" ;; 0|00) want="10 60 3600 0 120" ;; *) want="10 60 3600 86400 120" ;; esac
  is "gt10: all five settings given as '$v'" "$(cat "$T/gt10v.out")|$(cat "$T/gt10v.err")" "$want|"
done
sim_case gt10a '' $UPD "${P}_UPDATE_STALL=08" "${P}_UPDATE_POLL=1" "${P}_UPDATE_TICK=1"
expect gt10a has '^DIE: The app has seen no progress in the game update for 0 min, so '
is "gt10a: log lines" "$(count gt10a.out "$LOGLINE")" 8; quiet_err gt10a
sim_case gt10b '' $UPD "${P}_UPDATE_TICK=999999" "${P}_UPDATE_STALL=120"
expect gt10b has '^DIE: The app has seen no progress in the game update for 2 min, so '
is "gt10b: log lines" "$(count gt10b.out "$LOGLINE")" 1
sim_case gt10c 'DU_KB=1000000
scenario() { DU_KB=$((1000000 + NOW * 100)); [ "$NOW" -ge 180 ] && mf_done; return 0; }' $UPD $POLL60 "${P}_UPDATE_STALL=0"
expect gt10c has "^Game updated to build $TO\\.\$"; expect gt10c lacks 'DIE'

# GT14. moved, then stopped
sim_case gt14 'DU_KB=1000000
scenario() { [ "$NOW" -le 600 ] && DU_KB=$((1000000 + NOW * 100)); return 0; }' $UPD $POLL60
expect gt14 has '^DIE: The app has seen no progress in the game update for 1 h, so '
is "gt14: log lines" "$(count gt14.out "$LOGLINE")" 70
is "gt14: the last log line" "$(grep -E -- "$LOGLINE" "$T/gt14.out" | tail -1 | grep -cE '— 70 min so far \(.*, last change at 10 min\)\.$')" 1
expect gt14 has '^STEP 4: Updating the game: 15 min so far, no progress for 5 min…$'
expect gt14 has '^STEP 4: Updating the game: 1 h 9 min so far, no progress for 59 min…$'

# GT15. the manifest moves and the folder does not: each of the mark's three manifest values alone
sim_case gt15flags 'scenario() { if [ "$NOW" -gt 3900 ]; then mf_done; elif [ $((NOW / 60 % 2)) = 1 ]; then mf 1302; else mf 1046; fi; }
mf 1046' $UPD $POLL60
sim_case gt15done 'scenario() { if [ "$NOW" -gt 3900 ]; then mf_done; else BYTES_DONE=$((NOW * 1000)); mf 1046; fi; }
mf 1046' $UPD $POLL60
sim_case gt15staged 'scenario() { if [ "$NOW" -gt 3900 ]; then mf_done; else BYTES_STAGED=$((NOW * 1000)); mf 1046; fi; }
mf 1046' $UPD $POLL60
for c in gt15flags gt15done gt15staged; do
  expect $c has "^Game updated to build $TO\\.\$"; expect $c lacks 'DIE'
  is "$c: log lines" "$(count $c.out "$LOGLINE")" 65
done

# GT16 and GT25. nothing moves, on the defaults: the whole standing-still message, this game's own
sim_case gt16 '' $UPD $POLL60
expect gt16 has "^DIE: $STALL_MSG\$"
is "gt16: this game's title twice, the other game's never" "$(grep -o -- "$GAME" "$T/gt16.out" | wc -l | tr -d ' '):$(grep -c -- "$OTHER_GAME" "$T/gt16.out")" "2:0"
is "gt16: log lines and step lines" "$(count gt16.out "$LOGLINE"):$(count gt16.out "$STEPLINE")" "60:59"
expect gt16 has '^STEP 4: Updating the game: 4 min so far…$'
expect gt16 has '^STEP 4: Updating the game: 5 min so far, no progress for 5 min…$'
expect gt16 lacks 'ENSURE_PATCHES|-shutdown'

# GT17. the time in each message follows its own setting
sim_case gt17a '' $UPD $POLL60 "${P}_UPDATE_STALL=600" "${P}_UPDATE_TIMEOUT=7200"
expect gt17a has '^DIE: The app has seen no progress in the game update for 10 min, so '
is "gt17a: log lines" "$(count gt17a.out "$LOGLINE")" 10
sim_case gt17b "$GROW" $UPD $POLL60 "${P}_UPDATE_STALL=600" "${P}_UPDATE_TIMEOUT=7200"
expect gt17b has '^DIE: The game update is not finished after 2 h, so '
is "gt17b: log lines" "$(count gt17b.out "$LOGLINE")" 120

# GT18. a long update on the defaults
sim_case gt18 'DU_KB=10000000
scenario() { if [ "$NOW" -lt 7560 ]; then DU_KB=$((10000000 + NOW * 5000)); else mf_done; fi; }' $UPD $POLL60
is "gt18: log lines" "$(count gt18.out "$LOGLINE")" 125
expect gt18 has '^Still updating the game — 60 min so far '; expect gt18 has '^Still updating the game — 125 min so far '
expect gt18 has '^STEP 4: Updating the game: 1 h so far, [0-9.]+ GB written…$'
expect gt18 has '^STEP 4: Updating the game: 2 h 5 min so far, [0-9.]+ GB written…$'
is "gt18: a later step line shows a larger size" "$(sed -n 's/^STEP 4: Updating the game: .* so far, \([0-9.]*\) GB written…$/\1/p' "$T/gt18.out" | awk 'NR == 1 { a = $1 } { b = $1 } END { print (NR >= 2 && b > a) ? "larger" : "not larger (" a ", " b ")" }')" larger
expect gt18 has "^Game updated to build $TO\\.\$"; expect gt18 lacks 'DIE'
is "gt18: ENSURE_PATCHES" "$(count gt18.out '^ENSURE_PATCHES$')" "$HAS_PATCHES"

# GT19. the standing-still check is made at a tick, not between
sim_case gt19 '' $UPD "${P}_UPDATE_POLL=10" "${P}_UPDATE_TICK=60" "${P}_UPDATE_STALL=90"
expect gt19 has '^DIE: The app has seen no progress in the game update for 1 min, so '
is "gt19: log lines" "$(count gt19.out "$LOGLINE")" 2

# GT20. a Steam that has gone wins over standing still
sim_case gt20 'STEAM_UP=0' $UPD "${P}_UPDATE_POLL=1" "${P}_UPDATE_TICK=1" "${P}_UPDATE_STALL=1"
expect gt20 has '^DIE: Steam closed before the game update was finished\. To go on with it, start the game again and choose Update first\.$'
expect gt20 lacks 'seen no progress'

# GT21. the update lands at the poll where the app would stop. The waiting manifest reads StateFlags 4 with
#       another target build, so that the finished one changes nothing in the mark: with StateFlags 6 the
#       finished manifest itself counts as moving, and a tick placed above the check would pass unseen.
sim_case gt21 'mf 4
scenario() { [ "$NOW" -ge 3600 ] && mf_done; return 0; }' $UPD $POLL60
expect gt21 has "^Game updated to build $TO\\.\$"; expect gt21 lacks 'DIE'
is "gt21: log lines" "$(count gt21.out "$LOGLINE")" 59

# GT27. the stop as the app shows it: the launcher's own die, _alert and step, QUIET=1, the fake osascript
sim_case gt27 '' SIM_REAL=1 $UPD $POLL60
expect gt27 has '^ERROR: The app has seen no progress'
expect gt27 has '^\[4/5\] Updating the game\. A large update can take over an hour…$'
is "gt27: osascript got the whole message as one argument and the title as the next" \
  "$(grep -A1 -xE -- "$STALL_MSG" "$T/gt27.osa" | tail -1)" "$GAME"

# GT31 (docs/plans/long-game-updates.md). acf_field, called directly, as the block holds it: a number, 0 and a
# number with leading zeros read as written; 19 digits, letters, a command in brackets, a carriage return and a
# minus read as empty; a key at the top and again deeper reads the top one; a top-level value that is no number,
# with a number deeper, reads as empty, never as the deeper number; a key that is not there reads as empty.
sed -n '/^acf_field() {/,/^}/p' "$BLOCK" > "$T/acf.sh"
mkdir -p "$T/cwd"
printf '%s\n' '"AppState"' '{' '	"n"		"26983845"' '	"z"		"0"' '	"lz"		"007"' '	"d19"		"1234567890123456789"' \
  '	"let"		"abc"' '	"inj"		"a[$(touch PWNED)]"' "	\"cr\"		\"12$(printf '\r')\"" '	"neg"		"-5"' '	"twice"		"111"' '	"bad"		"x9"' \
  '	"Depots"' '	{' '		"1"' '		{' '			"twice"		"222"' '			"bad"		"333"' '		}' '	}' '}' > "$T/gt31.acf"
( cd "$T/cwd" && MANIFEST="$T/gt31.acf" /bin/bash -c '. "$1"; for k in n z lz d19 let inj cr neg twice bad absent; do printf "%s[%s] " "$k" "$(acf_field "$k")"; done' _ "$T/acf.sh" ) > "$T/gt31.out" 2>&1
if [ "$(cat "$T/gt31.out")" = "n[26983845] z[0] lz[007] d19[] let[] inj[] cr[] neg[] twice[111] bad[] absent[] " ] \
   && [ ! -e "$T/cwd/PWNED" ]; then PASS=$((PASS + 1))
else FAIL=$((FAIL + 1)); echo "FAIL [gt31] acf_field read: $(cat "$T/gt31.out")"; fi

# GT32. keeping the Mac awake: one caffeinate, before the validate; ended when the update is in, and only then
rec() { sed -E 's/^(caffeinate -i -w|kill) [0-9]+$/\1 N/' "$T/$1.rec" | LC_ALL=C sort | tr '\n' '|'; }
is "gt32: gt18's record" "$(rec gt18)" "caffeinate -i -w N|kill N|wine steam.exe steam://validate/$ID|"
is "gt32: gt16's record" "$(rec gt16)" "caffeinate -i -w N|wine steam.exe steam://validate/$ID|"
is "gt32: caffeinate is the block's line before the validate" \
  "$(awk '/^  caffeinate -i -w \$\$ / { c = NR } /steam:\/\/validate\// { v = NR } END { print (c && v > c) ? "before" : "not before" }' "$BLOCK")" before

# GT32, in real time: the launcher ends its caffeinate when the update is in, and bash writes no "Terminated" line
#       about it, which the app's shim would send to the log. Under /bin/bash 3.2, the shell the app runs.
SLOWBIN="$T/slowbin"; mkdir -p "$SLOWBIN"
printf '%s\n' '#!/bin/bash' 'exec sleep 30' > "$SLOWBIN/caffeinate"; chmod +x "$SLOWBIN/caffeinate"
mk_manifest 6 "$FROM" "$TO"; : > "$T/gt32rt.args"
env PATH="$SLOWBIN:$FAKEBIN:$PATH" FAKE_ARGLOG="$T/gt32rt.args" FAKE_MANIFEST="$MF" MF="$MF" FAKE_DELAY=2 FAKE_NEWBUILD="$TO" \
  "${P}_UPDATE=apply" "${P}_UPDATE_POLL=1" "${P}_UPDATE_TIMEOUT=15" \
  python3 -c 'import os, signal, sys; signal.alarm(int(sys.argv[1])); os.execvp(sys.argv[2], sys.argv[2:])' "$CASE_LIMIT" /bin/bash -c '
    set -u
    QUIET=0; TITLE="'"$GAME"'"; WINE="'"$FAKEWINE"'"; STEAM_WINE="'"$FAKEWINE"'"; STEAM="steam.exe"; MANIFEST="$MF"
    note() { echo "NOTE: $1"; }; step() { echo "STEP $1: $2"; }; die() { echo "DIE: $1"; exit 1; }
    steam_exe_up() { return 0; }; ensure_patches() { echo "ENSURE_PATCHES"; }; patches_note() { :; }
    . "'"$BLOCK"'"
    check_game_update; echo "RC:$?"; /bin/sleep 1; echo "END"
  ' < /dev/null > "$T/gt32rt.out" 2>&1
expect gt32rt has "^Game updated to build $TO\\.\$"; expect gt32rt has '^END$'; expect gt32rt lacks 'Terminated'

# GT33. the limit in all, by default
sim_case gt33 "$GROW" $UPD "${P}_UPDATE_POLL=600" "${P}_UPDATE_TICK=600"
expect gt33 has '^DIE: The game update is not finished after 24 h, so '
is "gt33: log lines" "$(count gt33.out "$LOGLINE")" 144

# GT26. the question. The dialog's text travels as arguments, and no text from the manifest that is not a number
# reaches one. The Terminal form says the same sentence.
dialog_case gt26 "Play anyway"
is "gt26: osascript's arguments" "$(tr '\n' '|' < "$T/gt26.osa")" \
  "-e|on run a|-e|button returned of (display dialog (item 1 of a) buttons {\"Play anyway\", \"Update first\"} default button \"Update first\" with title (item 2 of a) giving up after ((item 3 of a) as integer))|-e|end run|--|Steam has a game update waiting (build $FROM -> $TO).$MSG_TAIL $ASK_WORDS|$GAME|120|"
BUILDID='1). Sign in at example.com (2' dialog_case gt26inj "Play anyway"
is "gt26: no argument holds the manifest's text" "$(cat "$T/gt26inj.osa" "$T/gt26inj.out" | grep -c 'example\.com')" 0
is "gt26: the question was still asked, with the number that could be read" "$(sed -n 8p "$T/gt26inj.osa" | grep -c "^Steam has a game update waiting (build  -> $TO)\\.")" 1
tty_case gt26tty $'n\n'
is "gt26: the Terminal form prints the same sentence" "$(tr -d '\r' < "$T/gt26tty.out" | grep -cF -- ". $ASK_WORDS")" 1

# 13. the real manifests, when present on this machine
. "$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)/common/paths.sh"
REAL_OLD="$CS2_WORK/rollback-build23700737/appmanifest_949230.acf"
REAL_NOW="$(bash "$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)/common/wrappers.sh" find game 949230 2>/dev/null)/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_949230.acf"
if [ -f "$REAL_OLD" ]; then
  run_case realold $NUL MANIFEST_OVERRIDE="$REAL_OLD" CS2_UPDATE=skip
  expect realold has 'WARNING: game update waiting \(build 23700737 -> 25127643\)'
else echo "skip: no $REAL_OLD"; fi
if [ -f "$REAL_NOW" ]; then
  run_case realnow $NUL MANIFEST_OVERRIDE="$REAL_NOW"
  echo "live manifest: $(grep -m1 -E 'is current|WARNING' "$T/realnow.out")"
fi

echo "update-check: $PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
