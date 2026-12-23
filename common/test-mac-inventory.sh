#!/bin/bash
# test-mac-inventory.sh -- mac-inventory.sh looks into folders it did not create, so it must start no program
# that a checkout names. This builds a throwaway home folder of booby-trapped checkouts, each with a remote
# address that looks like the project's, runs the script with HOME pointed at it, and fails if a planted
# program ran, if a trapped checkout was examined, or if the one honest checkout was not. Then it runs plain
# git in every trapped checkout and requires each trap to fire, so that no case passes for want of a live trap.
#   bash common/test-mac-inventory.sh            exit 0 = every case passed
#   MUTANT=1 bash common/test-mac-inventory.sh   every key counts as plain; must exit 1
#   MUTANT=2 ...                                 an include may name any file; must exit 1
#   MUTANT=3 ...                                 a commondir file is not noticed; must exit 1
#   MUTANT=4 ...                                 git status looks into nested repositories; must exit 1
#   MUTANT=5 ...                                 a credential helper is asked for the push identity; must exit 1
#   MUTANT=6 ...                                 git is left to find the repository by itself; must exit 1
#   MUTANT=7 ...                                 a folder it may not read goes unmentioned; must exit 1
#   MUTANT=8 ...                                 the marker not read (WT18, docs/plans/wrapper-names.md); must exit 1
#   MUTANT=9 ...                                 the identity lines name other projects' folders; must exit 1
#   MUTANT=10 ...                                any bundle counts as a wrapper; must exit 1
#   MUTANT=11 ...                                the runtime folder is not reported; must exit 1
# It also checks what the report says: the labels, the two dotfile lines, and that nothing in it names the
# home folder or a folder of another project; and, for docs/plans/launcher-window.md (W12), that the Steam app
# S734M.app is reported as an app and not as a wrapper, that a wrapper of that name still is, and that
# 14unch3r.app has a line of its own.
# No game, no Steam, no Wine, no Intel program. Everything it writes is under one folder in /tmp.
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$HERE/common/mac-inventory.sh"
[ -f "$SCRIPT" ] || { echo "REFUSED: $SCRIPT not found"; exit 2; }
T="$(mktemp -d /tmp/mac-inventory-test.XXXX)"
trap 'chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"' EXIT
unset GIT_ASKPASS SSH_ASKPASS GIT_DIR GIT_WORK_TREE GIT_CONFIG_PARAMETERS
export GIT_TERMINAL_PROMPT=0
H="$T/home"; E="$T/elsewhere"; mkdir -p "$H/github" "$H/.gitconfig-dir" "$E"; : > "$H/.zshrc"

# the planted program: it records its label, and passes a file through when it is run as a filter
printf '#!/bin/bash\necho "$1" >> "%s/fired"\n[ "${2:-}" = filter ] && cat\nexit 0\n' "$T" > "$T/trap.sh"; chmod +x "$T/trap.sh"
TRAP="$T/trap.sh"
# git starts an askpass program without a shell, so it has to be one file with no arguments
for w in own elsewhere; do printf '#!/bin/bash\n%s %s-askpass\n' "$TRAP" "$w" > "$T/ask-$w.sh"; chmod +x "$T/ask-$w.sh"; done
g() { HOME="$H" git "$@"; }

# the home folder's own settings: a personal identity, and the project's in its own file. Each clears the
# helper list first, as the real ones do, so no helper of this Mac is ever reached from here.
printf '[user]\n\tname = somebody\n\temail = somebody@example.invalid\n[credential "https://github.com"]\n\thelper =\n\thelper = !%s home-helper-personal\n' "$TRAP" > "$H/.gitconfig"
printf '[user]\n\tname = iosoceans\n\temail = project@example.invalid\n[credential "https://github.com"]\n\thelper =\n\thelper = !%s home-helper-project\n' "$TRAP" > "$H/.gitconfig-cs2"
# the two dotfiles: entries for two of the project's folders, one naming a file that is not there, and one
# entry each for a folder of another project
g config --global "includeIf.gitdir:$H/github/cs2/.path" "$H/.gitconfig-cs2"
g config --global "includeIf.gitdir:$H/github/1launcher/.path" "~/.gitconfig-missing"
g config --global "includeIf.gitdir:$H/github/otherproject/.path" "$H/.gitconfig-cs2"
printf 'gh() {\n  case "$PWD/" in\n    "$HOME/github/cs2/"*|"$HOME/github/otherproject/"*) command gh "$@" ;;\n    *) command gh "$@" ;;\n  esac\n}\n' > "$H/.zshrc"
# a folder this terminal may not read; an unmarked wrapper under an old name and one under another; a marked one
mkdir "$H/Documents" && chmod 000 "$H/Documents"
mkdir -p "$H/Applications/OtherWrapper.app/Contents/SharedSupport/prefix" "$H/Applications/CS2dxmt11.app/Contents/SharedSupport/prefix"
mkdir -p "$H/Applications/Some Name.app/Contents/SharedSupport/prefix"
printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<plist version="1.0"><dict><key>L1Role</key><string>game-wrapper</string><key>L1SteamAppID</key><integer>949230</integer></dict></plist>' > "$H/Applications/Some Name.app/Contents/Info.plist"
# the Steam app under the name a wrapper had (a shim, no SharedSupport), and the 14unch3r window
mkdir -p "$H/Applications/S734M.app/Contents/MacOS" "$H/Applications/14unch3r.app/Contents/MacOS"
printf '#!/bin/bash\n# Generated by scripts/make-steam-shortcut.sh\nTITLE=S734M\n' > "$H/Applications/S734M.app/Contents/MacOS/launch"
: > "$H/Applications/14unch3r.app/Contents/MacOS/launcher-window"
# two scheduled tasks: one names an old checkout, one names the old install folder, which moves
mkdir -p "$H/.claude/scheduled-tasks/names-old" "$H/.claude/scheduled-tasks/names-install"
echo 'cd ~/github/cs2 && git pull' > "$H/.claude/scheduled-tasks/names-old/SKILL.md"
echo 'tail ~/cs2-patch/logs/last.log' > "$H/.claude/scheduled-tasks/names-install/SKILL.md"
# settings a checkout might pull in from a place of its own choosing
printf '[core]\n\tfsmonitor = %s elsewhere-fsmonitor\n\taskPass = %s\n[filter "trap"]\n\tclean = %s elsewhere-filter filter\n[credential]\n\thelper = !%s elsewhere-helper\n' "$TRAP" "$T/ask-elsewhere.sh" "$TRAP" "$TRAP" > "$E/evil.cfg"

# The changed file keeps its size. Git can tell a file has changed from a new size alone; with the size the same
# it has to read the file, and reading it is what runs a filter. So every filter trap is live on every run.
mk() {   # <name>: a checkout with one commit, a filter attribute, a changed file and the project's address
  d="$H/github/$1"
  g init -q "$d" 2>/dev/null
  printf '* filter=trap\n' > "$d/.gitattributes"; echo one > "$d/file.txt"
  g -C "$d" add -A && g -C "$d" commit -q -m one
  g -C "$d" remote add origin https://github.com/macgameport/1launcher.git
  echo two > "$d/file.txt"
}
set_own() { g config -f "$H/github/$1/.git/config" "$2" "$3"; }

mk plain;             set_own plain include.path "~/.gitconfig-cs2"
mkdir -p "$H/github/plain/.git/hooks"
for h in fsmonitor-watchman post-index-change pre-commit post-checkout; do
  printf '#!/bin/bash\n%s plain-hook-%s\n' "$TRAP" "$h" > "$H/github/plain/.git/hooks/$h"; chmod +x "$H/github/plain/.git/hooks/$h"
done
# two honest checkouts for the labels: one that a pull left half-moved, and the old Surviving Mars one
mk labels; d="$H/github/labels"; : > "$d/MODS-GUIDE.md"; : > "$d/.env"; mkdir "$d/cities-skylines-2" "$d/archive"
mk smold;  g -C "$H/github/smold" remote set-url origin studio:git/sm-patch.git
mkdir "$H/github/smold/runs" "$H/github/smold/tools"; : > "$H/github/smold/runs/one.log"; : > "$H/github/smold/tools/a.exe"; : > "$H/github/smold/tools/b.exe"
mk helper;            set_own helper credential.helper "!$TRAP own-helper"
mk filter;            set_own filter filter.trap.clean "$TRAP own-filter filter"
mk fsmonitor;         set_own fsmonitor core.fsmonitor "$TRAP own-fsmonitor"
mk askpass;           set_own askpass core.askPass "$T/ask-own.sh"
mk uppercase;         printf '[CORE]\n\tFSMONITOR = %s own-uppercase\n' "$TRAP" >> "$H/github/uppercase/.git/config"
mk include-elsewhere; set_own include-elsewhere include.path "$E/evil.cfg"
mk include-climbs;    set_own include-climbs include.path "~/.gitconfig-dir/../../elsewhere/evil.cfg"
mk includeif;         set_own includeif "includeIf.gitdir:/.path" "$E/evil.cfg"
mk worktreeconfig;    set_own worktreeconfig extensions.worktreeConfig true
printf '[core]\n\tfsmonitor = %s own-worktreeconfig\n' "$TRAP" > "$H/github/worktreeconfig/.git/config.worktree"
# its settings live in another folder: the file inside the checkout is a plain decoy
mk commondir; d="$H/github/commondir"
mv "$d/.git" "$E/common"; mkdir "$d/.git"
cp "$E/common/HEAD" "$E/common/index" "$E/common/config" "$d/.git/"; echo "$E/common" > "$d/.git/commondir"
g config -f "$E/common/config" filter.trap.clean "$TRAP commondir-filter filter"
# a second repository inside the checkout, with settings of its own that the outer file says nothing about
mk nested; d="$H/github/nested"
g init -q "$d/sub" 2>/dev/null; printf '* filter=trap\n' > "$d/sub/.gitattributes"; echo one > "$d/sub/file.txt"
g -C "$d/sub" add -A && g -C "$d/sub" commit -q -m one
g -C "$d" add sub 2>/dev/null && g -C "$d" commit -q -m sub
g config -f "$d/sub/.git/config" filter.trap.clean "$TRAP nested-filter filter"; echo two > "$d/sub/file.txt"
# a folder inside a trapped checkout, holding nothing of a repository but a plain settings file: git, left to
# itself, would walk up from it and use the outer checkout and its settings
mk outer; set_own outer filter.trap.clean "$TRAP outer-filter filter"
mkdir -p "$H/github/outer/inner/.git"
printf '[remote "origin"]\n\turl = https://github.com/macgameport/1launcher.git\n' > "$H/github/outer/inner/.git/config"
TRAPPED="helper filter fsmonitor askpass uppercase include-elsewhere include-climbs includeif worktreeconfig commondir outer outer/inner"

# the script under test, or a mutant of it
RUN="$T/inventory.sh"; cp "$SCRIPT" "$RUN"
case "${MUTANT:-0}" in
  0) ;;
  1) sed -i '' "s/^PLAIN_KEYS=.*/PLAIN_KEYS='.*'/" "$RUN" ;;
  2) sed -i '' "s/printf 'an-include-[a-z-]* '/:/" "$RUN" ;;
  3) sed -i '' '/commondir" ] && printf/d' "$RUN" ;;
  4) sed -i '' 's/ --ignore-submodules=all//g' "$RUN" ;;
  7) sed -i '' '/could not look inside/s/echo /: /' "$RUN" ;;
  8) sed -i '' 's|n="\$(basename "\$a" .app \| safe)"; r="\$(key "\$a" L1Role)"|n="$(basename "$a" .app \| safe)"; r=""|' "$RUN" ;;
  9) sed -i '' 's/ | grep -E "\$PROJ" | while read/ | while read/' "$RUN" ;;
  10) sed -i '' 's|^  \[ -d "\$a/Contents/SharedSupport/prefix" \] \|\| continue$|  [ -d "$a" ] \|\| continue|' "$RUN" ;;
  6) sed -i '' 's/G --git-dir="$d\/.git" --work-tree="$d" "$@"/G -C "$d" "$@"/' "$RUN" ;;
  5) awk '{print} /^  src="\$\(Gd config --show-origin/ { ins = 1 } ins && /\| t\)"$/ { print "  printf \"protocol=https\\nhost=github.com\\n\\n\" | Gd credential fill >/dev/null 2>&1"; ins = 0 }' "$SCRIPT" > "$RUN" ;;
  11) sed -i '' 's/^install_folder "$NEW_I" "runtime folder" runtime$/:/' "$RUN" ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
if [ "${MUTANT:-0}" != 0 ]; then
  cmp -s "$SCRIPT" "$RUN" && { echo "REFUSED: mutant ${MUTANT} changed nothing"; exit 2; }
  /bin/bash -n "$RUN" || { echo "REFUSED: mutant ${MUTANT} does not parse"; exit 2; }
fi

fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}
block() { awk -v h="~/github/$1" '$0 == h { p = 1; next } p && /^[^ ]/ { exit } p' "$T/out"; }
has() { block "$1" | grep -q -e "$2" && echo yes || echo no; }

HOME="$H" /bin/bash "$RUN" < /dev/null > "$T/out" 2> "$T/err"
check "the script exits 0" "$?" 0
check "it writes nothing to stderr" "$(wc -c < "$T/err" | tr -d ' ')" 0
check "no planted program ran: $(sort -u "$T/fired" 2>/dev/null | tr '\n' ' ')" "$([ -s "$T/fired" ] && echo ran || echo none)" none
check "the output names no absolute home path" "$(grep -c -F "$T" "$T/out")" 0
check "it lists all 16 checkouts" "$(grep -c '^~/github/' "$T/out")" 16
check "plain: examined" "$(has plain '^    HEAD [0-9a-f]\{7,\} on ')" yes
check "plain: its one changed file is counted" "$(has plain ' · 1 changed or untracked · ')" yes
check "plain: commits as the project" "$(has plain 'commits as: project · ')" yes
check "plain: the helper is the project file's alone" "$(has plain 'named in: ~/.gitconfig-cs2 · ')" yes
check "labels: what moves by hand, and what stays" "$(has labels 'to move into cities-skylines-2/ by hand: MODS-GUIDE.md archive/(left behind by a pull) · kept at the root: .env $')" yes
check "smold: the separate Surviving Mars checkout, on a private server" "$(has smold 'layout: the separate Surviving Mars checkout$')$(has smold 'remote origin: a private git server$')" yesyes
check "smold: what it holds that no repo has" "$(has smold 'holds outside git: runs(1 entries) · helper programs: 2$')" yes
exact() { grep -c -F -x -e "$1" "$T/out"; }
check "a folder it may not read is named" "$(exact 'could not look inside ~/Documents (a macOS privacy setting for this terminal): a checkout there would not be listed')" 1
check "an unmarked wrapper under any name is named" "$(grep -c '^OtherWrapper.app: a Wine wrapper, unmarked · Cities: Skylines II not installed' "$T/out")" 1
check "an unmarked wrapper under an old name is reported by that name (WT18)" "$(grep -c '^CS2dxmt11.app: a Wine wrapper, unmarked · Cities: Skylines II not installed' "$T/out")" 1
check "a marked wrapper is reported by its role and app ID (WT18)" "$(grep -c '^Some Name.app: a Wine wrapper, marked game-wrapper 949230 · ' "$T/out")" 1
check "includeIf: the project's entry, and that its file exists" "$(exact 'git includeIf: includeif.gitdir:~/github/cs2/.path -> ~/.gitconfig-cs2 (the file exists)')" 1
check "includeIf: a missing file is said" "$(exact 'git includeIf: includeif.gitdir:~/github/1launcher/.path -> ~/.gitconfig-missing (THE FILE IS MISSING)')" 1
check "gh wrapper: the project's pattern alone" "$(exact 'gh wrapper patterns: "$HOME/github/cs2/"* · for other folders, not shown: 1')" 1
check "another project's folder is counted twice and named nowhere" "$(grep -c -F 'for other folders, not shown: 1' "$T/out"):$(grep -c otherproject "$T/out")" 2:0
check "a scheduled task is listed for an old checkout's path, and for the old install folder" "$(exact 'scheduled tasks: names-install names-old ')" 1
check "the gh wrapper is seen as a function" "$(exact 'gh in an interactive shell is: gh: function')" 1
check "the Steam app S734M.app is reported as an app" "$(exact 'S734M.app: present (it names no launcher script)')" 1
check "  ...and not as a wrapper" "$(grep -c '^S734M.app: a Wine wrapper, ' "$T/out")" 0
check "14unch3r.app has a line of its own, and one for the system's Applications folder" "$(exact '14unch3r.app: present')$(exact "14unch3r.app in the system's Applications folder: absent")" 11
# a second, small home: S734M.app is still the wrapper, and there is no 14unch3r.app
H2="$T/home2"; mkdir -p "$H2/Applications/S734M.app/Contents/SharedSupport/prefix" "$H2/Applications/S734M.app/Contents/MacOS"
mkdir -p "$T/sysapps/14unch3r.app"
HOME="$H2" L1_APPLICATIONS="$T/sysapps" /bin/bash "$RUN" < /dev/null > "$T/out2" 2> "$T/err2"
check "a wrapper named S734M.app: the script exits 0 with nothing on stderr" "$?:$(wc -c < "$T/err2" | tr -d ' ')" 0:0
check "  ...it is said to be a wrapper where the apps are listed" "$(grep -c -F -x 'S734M.app: a Wine wrapper, not the app (listed below)' "$T/out2")" 1
check "  ...and it is reported as one" "$(grep -c '^S734M.app: a Wine wrapper, unmarked · Cities: Skylines II not installed · Surviving Mars not installed · Surviving the Aftermath not installed$' "$T/out2")" 1
check "  ...and no 14unch3r.app is said, but one in the system's Applications folder" "$(grep -c -F -x -e '14unch3r.app: absent' -e "14unch3r.app in the system's Applications folder: present" "$T/out2")" 2
check "nested: examined, its inner repository left alone" "$(has nested '^    HEAD [0-9a-f]\{7,\} on ')" yes
for c in $TRAPPED; do
  check "$c: not examined" "$(has "$c" 'NOT EXAMINED FURTHER')$(has "$c" '^    HEAD ')" yesno
done
check "helper: the reason names the key" "$(has helper 'plain set: credential.helper $')" yes
check "includeif: the reason prints no path" "$(has includeif 'plain set: includeif.path $')" yes
check "include-elsewhere: the reason" "$(has include-elsewhere 'an-include-outside-the-home-folder')" yes
check "include-climbs: the reason" "$(has include-climbs 'an-include-below-the-home-folder')" yes
check "commondir: the reason" "$(has commondir 'a-commondir-file')" yes
check "outer/inner: the reason" "$(has outer/inner 'git does not take its .git folder for a repository')" yes

# every trap is live: plain git, run the ordinary way in each checkout, starts the planted program
mv "$T/fired" "$T/fired-by-script" 2>/dev/null; : > "$T/fired"
for c in plain $TRAPPED nested; do
  ( cd "$H/github/$c" && g status --porcelain; printf 'protocol=https\nhost=github.com\n\n' | g credential fill ) > /dev/null 2>&1 < /dev/null
done
for label in home-helper-project home-helper-personal own-helper own-filter own-fsmonitor own-askpass own-uppercase \
             elsewhere-fsmonitor elsewhere-filter elsewhere-askpass elsewhere-helper own-worktreeconfig commondir-filter nested-filter \
             outer-filter; do
  check "control: plain git does start $label" "$(grep -c -x "$label" "$T/fired" | sed 's/^[1-9][0-9]*$/fires/')" fires
done

# --- the two layouts of the Cities: Skylines II install (docs/plans/local-files-layout.md, LT25). The script is run
# as a lone copy, with nothing beside it; the folders are taken from common/paths.sh, so this file spells no root.
LONE="$T/lone"; mkdir -p "$LONE"; cp "$RUN" "$LONE/mac-inventory.sh"
NI="$(env -u CS2_PATCH_DIR -u CS2_WORK_DIR -u L1_DATA_ROOT -u L1_WORK_ROOT HOME=/H bash "$HERE/common/paths.sh" | sed -n 's#^CS2_DATA=/H/##p')"
NW="$(env -u CS2_PATCH_DIR -u CS2_WORK_DIR -u L1_DATA_ROOT -u L1_WORK_ROOT HOME=/H bash "$HERE/common/paths.sh" | sed -n 's#^CS2_WORK=/H/##p')"
inst() { mkdir -p "$1/patches/_vendor"; : > "$1/launch-cs2-dxmt11.sh"; : > "$1/patches/patch_a.py"; : > "$1/patches/patch_b.py"; }
inv() {   # <home>: the report in $T/lo, what it wrote to stderr in $T/le; echoes the exit code
  ( cd "$LONE" && HOME="$1" bash ./mac-inventory.sh > "$T/lo" 2> "$T/le"; echo $? )
}
lo() { grep -c -- "$1" "$T/lo"; }
L1="$T/l1"; mkdir -p "$L1"; inst "$L1/cs2-patch"; mkdir -p "$L1/.claude/scheduled-tasks/t"; echo 'ls ~/cs2-patch' > "$L1/.claude/scheduled-tasks/t/SKILL.md"
check "LT25 an old install: exit 0, nothing on stderr, the old layout, its fields, and the task that names it" \
  "$(inv "$L1"):$(wc -c < "$T/le" | tr -d ' '):$(lo '^layout: old '):$(lo '^~/cs2-patch: a folder, 2 entries · launcher dated '):$(lo '^    patch scripts: 2 · library folder patches/_vendor: yes'):$(lo '^runtime folder: absent$'):$(lo '^workspace: absent$'):$(lo '^scheduled tasks: t $')" "0:0:1:1:1:1:1:1"
check "LT25 ...the old folder has every field it had: the badge line, the old-patchers half and the git repos" \
  "$(lo '^    mod badge patch: file absent · marker no · times it has run here: 0$'):$(lo '^    retired fallback launcher still there: no · a folder old-patchers: no$'):$(lo '^    git repos inside it: 0$')" "1:1:1"
L2="$T/l2"; mkdir -p "$L2"; inst "$L2/$NI"; mkdir -p "$L2/$NW/evidence" "$L2/$NW/build/.git" "$L2/$NW/old-patchers"; : > "$L2/$NW/change-ledger.txt"; : > "$L2/$NW/old-patchers/patch_x.py"
check "LT25 a moved install: the new layout, the runtime folder's fields, the workspace's entries counted" \
  "$(inv "$L2"):$(wc -c < "$T/le" | tr -d ' '):$(lo '^layout: new '):$(lo '^runtime folder: a folder, 2 entries · launcher dated '):$(lo '^    patch scripts: 2 · library folder patches/_vendor: yes'):$(lo '^    mod badge patch: file absent'):$(lo '^~/cs2-patch: absent$'):$(lo '^workspace: a folder, 4 entries$')" "0:0:1:1:1:1:1:1"
check "LT25 ...the two fields that belong to a workspace are the workspace's, once each, and not the runtime folder's" \
  "$(lo '^    retired fallback launcher still there: no$'):$(lo 'a folder old-patchers'):$(lo '^    a folder old-patchers: yes, 1 files, a file named patch_cohtml_license.py: absent$'):$(lo 'git repos inside it'):$(lo '^    git repos inside it: 1$')" "1:1:1:1:1"
inst "$L2/cs2-patch"
check "LT25 both: said, and both folders reported, each with its own fields" "$(inv "$L2"):$(lo '^layout: both '):$(lo '^~/cs2-patch: a folder'):$(lo '^runtime folder: a folder'):$(lo 'git repos inside it')" "0:1:1:1:2"
L3="$T/l3"; mkdir -p "$L3"
check "LT25 neither: no install" "$(inv "$L3"):$(wc -c < "$T/le" | tr -d ' '):$(lo '^layout: no install$'):$(lo '^~/cs2-patch: absent$'):$(lo '^runtime folder: absent$')" "0:0:1:1:1"

echo "$fails failure(s)"
[ "$fails" = 0 ]
