#!/bin/bash
# test-launcher-window.sh -- compiles common/launcher-window.swift (14unch3r's window) and asks its text modes
# about fixture apps made in a scratch folder: which apps are rows, their order and states (--list, --folders),
# the row selected when the window opens (--default), whether a start asks first (--second), what Steam's
# package cache says the account owns (--owned) and the offers made of it (--list --games), and a start
# (--start); the icon's pixels (--icon-at), the grid's layout, text, accessibility and colours (--grid) and what
# keys, clicks and VoiceOver do to it (--act), both on the real views with no window; the SVG (--svg) and the
# Desktop alias (--alias); and the update parts (docs/plans/built-in-update.md, 3.5, UT8): the foot line in --grid
# and --act with --update-dir, the update's sheet (--update-sheet), what the menu item answers (--update-menu),
# the one call of --open (--update-open), which button runs it (--update-answer) and where the tool is found
# (--update-tool), all against a stub updates.sh in the scratch folder that records its calls: no network, no
# Terminal, and nothing of the real update folder. Every one of those modes returns before any window is made,
# and the window itself is never started here: the program is only ever run with a mode. No game, no Steam, no
# Wine, no real Steam file, and nothing of the preferences domain local.1launcher.window. The only apps started
# are this test's own fixture apps under /tmp (LSUIElement, a shim that appends its process number to a file and
# sleeps 30 s); they are stopped, and taken out of LaunchServices' list, at exit. The packageinfo.vdf files are
# written here from fixed bytes (python3 -I). Plans: docs/plans/launcher-window.md, W1 W2 W3 W7 W9;
# docs/plans/launcher-window-look.md, W13 to W17; docs/plans/built-in-update.md, UT8.
#   bash common/test-launcher-window.sh     exit 0 = every case passed; exit 2 = not a pass: swiftc is missing,
#                                           a mutant did not apply, or open cannot start an app here (over ssh)
#   MUTANT=1 ...    the role test dropped; must exit 1
#   MUTANT=2 ...    a text app id accepted; must exit 1
#   MUTANT=3 ...    a boolean app id accepted; must exit 1
#   MUTANT=4 ...    the title taken from the file name first; must exit 1
#   MUTANT=5 ...    rows ordered by path, not by title; must exit 1
#   MUTANT=6 ...    no size limit on Info.plist; must exit 1
#   MUTANT=7 ...    rows told apart by the path as given, not the resolved one; must exit 1
#   MUTANT=8 ...    a refused kill read as alive; must exit 1
#   MUTANT=9 ...    the manifest test dropped; must exit 1
#   MUTANT=10 ...   absent wins over busy; must exit 1
#   MUTANT=11 ...   a lock target +7 read as 7; must exit 1
#   MUTANT=12 ...   a Steam app read as busy; must exit 1
#   MUTANT=13 ...   the last app id ignored; must exit 1
#   MUTANT=14 ...   a row with the busy row's prefix asked; must exit 1
#   MUTANT=15 ...   the Steam app not asked; must exit 1
#   MUTANT=16 ...   the second busy title given; must exit 1
#   MUTANT=17 ...   open -n always; must exit 1
#   MUTANT=18 ...   open -n never; must exit 1
#   MUTANT=19 ...   exit 0 on a failed open; must exit 1
#   MUTANT=20 ...   the path passed through a shell; must exit 1
#   MUTANT=21 ...   the appids name test dropped; must exit 1
#   MUTANT=22 ...   ids under depotids counted; must exit 1
#   MUTANT=23 ...   a file not read cleanly answered not-owned; must exit 1
#   MUTANT=24 ...   the 8-byte token always read; must exit 1
#   MUTANT=25 ...   no size limit on packageinfo.vdf; must exit 1
#   MUTANT=26 ...   only the first file read; must exit 1
#   (MUTANT=27 retired 2026-11-26: "an offer for a game that has an app". Which games are offered is decided by
#   tableOffers since docs/plans/launcher-first-install.md, 3.7, and the line it dropped in offerRows now only
#   spares a question about ownership; MUTANT=87 holds the case.)
#   MUTANT=28 ...   a guide address not on https://github.com/ accepted; must exit 1 (since the same plan the
#                   test that decides it is tableOffers's, and that is the line this mutant changes)
#   MUTANT=29 ...   no time limit on the child that reads the files; must exit 1
#   MUTANT=30 ...   the files read in the list's own process, not a child's; must exit 1
#   MUTANT=31 ...   the mark not stroked in the icon; must exit 1
#   MUTANT=32 ...   the arc ended at 302 degrees, not 238; must exit 1
#   MUTANT=33 ...   the small form's stroke at 0.05; must exit 1
#   MUTANT=34 ...   5 to a row; must exit 1
#   MUTANT=35 ...   the group gap dropped; must exit 1
#   MUTANT=36 ...   the least width dropped; must exit 1
#   MUTANT=37 ...   the button role dropped; must exit 1
#   MUTANT=38 ...   an offer's label without the guide words; must exit 1
#   MUTANT=39 ...   offers not starting a row; must exit 1
#   MUTANT=40 ...   the offers block given the games' left edge; must exit 1
#   MUTANT=41 ...   the first tile selected whatever the last id; must exit 1
#   MUTANT=42 ...   the title allowed 3 lines; must exit 1
#   MUTANT=43 ...   the file name cut at its tail; must exit 1
#   MUTANT=44 ...   an absent game not dim; must exit 1
#   MUTANT=45 ...   the tile's help left as the tooltip; must exit 1
#   MUTANT=46 ...   acceptsFirstMouse true; must exit 1
#   MUTANT=47 ...   the pill the accent colour; must exit 1
#   MUTANT=48 ...   the outline dropped; must exit 1
#   MUTANT=49 ...   the second line at alpha 0.5; must exit 1
#   MUTANT=50 ...   the mark at alpha 0.4; must exit 1
#   MUTANT=51 ...   a start on the press; must exit 1
#   MUTANT=52 ...   the release not compared with the armed tile; must exit 1
#   MUTANT=53 ...   a second click counted; must exit 1
#   MUTANT=54 ...   a reload not disarming; must exit 1
#   MUTANT=55 ...   down moving one tile on; must exit 1
#   MUTANT=56 ...   right wrapping to the first; must exit 1
#   MUTANT=57 ...   Escape dropped; must exit 1
#   MUTANT=58 ...   Space dropped; must exit 1
#   MUTANT=59 ...   Space taken under a sheet; must exit 1
#   MUTANT=60 ...   the press action starting nothing; must exit 1
#   MUTANT=61 ...   blocked not asked; must exit 1
#   MUTANT=62 ...   focus never answered; must exit 1
#   MUTANT=63 ...   a reload selecting the default; must exit 1
#   MUTANT=64 ...   the selection not scrolled into view; must exit 1
#   MUTANT=65 ...   the 1's top at 0.70, not 0.76; must exit 1
#   MUTANT=66 ...   a second line break written at the end; must exit 1
#   MUTANT=67 ...   an existing path overwritten; must exit 1
#   MUTANT=68 ...   a symlink to the app read as have; must exit 1
#   MUTANT=69 ...   an alias to another app read as have; must exit 1
#   MUTANT=70 ...   exit 0 on a failed write; must exit 1
#   MUTANT=71 ...   the role guard widened to any role that starts game or steam (WT6, wrapper-names); must exit 1
#   MUTANT=72 ...   the lookup of the marked wrapper removed (WT6b); must exit 1
#   MUTANT=73 ...   the first button of the update's sheet made to give open (UT8); must exit 1
#   MUTANT=74 ...   the test of the sheet's answer dropped before the one call of --open (source gate 2); must exit 1
#   MUTANT=75 ...   the first call of the tool made --refresh; must exit 1
#   MUTANT=76 ...   "Update" made the first button; must exit 1
#   MUTANT=77 ...   the line that sets `sheet` dropped before the update's sheet (source gate 1); must exit 1
#   MUTANT=78 ...   the foot line shown for current; must exit 1
#   MUTANT=79 ...   the offered text shown unmatched; must exit 1
#   MUTANT=80 ...   the limit removed from the calls of the tool; must exit 1
#   MUTANT=81 ...   row 6 of the menu's answers placed after row 7; must exit 1
#   MUTANT=82 ...   the foot line's release not compared with what was armed; must exit 1
#   MUTANT=83 ...   the foot line's press action doing nothing; must exit 1
#   MUTANT=84 ...   a relative --update-dir taken; must exit 1
#   MUTANT=85 ...   a tool that is a link taken; must exit 1
#   MUTANT=86 ...   the scroll rule left without the foot line's height; must exit 1
# The listing of every game of the table (docs/plans/launcher-first-install.md, 3.7; LFT6, the cases of LF5a):
#   MUTANT=87 ...   a set-up game listed as not set up; must exit 1
#   MUTANT=88 ...   begun shown without a marker; must exit 1
#   MUTANT=89 ...   the tiles hidden when ownership is not known; must exit 1
#   MUTANT=90 ...   with no app, no tile selected; must exit 1
# The placeholder of a game that is not set up (the same plan, 3.10; LFT10):
#   MUTANT=91 ...   the rule for a number dropped, so that a numeral gives an initial; must exit 1
#   MUTANT=92 ...   "&" given an initial; must exit 1
#   MUTANT=93 ...   three letters taken; must exit 1
#   MUTANT=94 ...   the letters not made upper case; must exit 1
#   MUTANT=95 ...   the placeholder drawn for a set-up game; must exit 1
#   MUTANT=96 ...   the generic application icon drawn for a game that is not set up; must exit 1
#   MUTANT=97 ...   the letters' alpha made 0.3; must exit 1
# The click, the sheets and the install (the same plan, 3.7; LFT6, the cases of LF5b):
#   MUTANT=98 ...   "Install" made the first button; must exit 1
#   MUTANT=99 ...   the first button made to give open; must exit 1
#   MUTANT=100 ...  the third button made to give open; must exit 1
#   MUTANT=101 ...  the tool called before the sheet's answer; must exit 1
#   MUTANT=102 ...  the ID passed to the tool unmatched; must exit 1
#   MUTANT=103 ...  the limit removed from the call of --install; must exit 1
#   MUTANT=104 ...  the fallback with no tool dropped; must exit 1
#   MUTANT=105 ...  the test for a game in use dropped; must exit 1
#   MUTANT=106 ...  the test for a running install dropped; must exit 1
#   MUTANT=107 ...  the state manual made to ask; must exit 1
#   MUTANT=108 ...  the state ready made to ask; must exit 1
#   MUTANT=109 ...  the order of manual and a running install turned round; must exit 1
#   MUTANT=110 ...  a short sheet's second button made to give open; must exit 1
#   MUTANT=111 ...  a set-up game started with no question while an install runs; must exit 1
# The install's lock as the window reads it (the same plan, 3.8; LFT13, the window's cases):
#   MUTANT=112 ...  the start's rule dropped (a link older than the Mac's last start read as live); must exit 1
#   MUTANT=113 ...  a wrapper's lock read as installing; must exit 1
# A click before the tool's first answer (LFL7's finding, 2026-12-01):
#   MUTANT=114 ...  the wait for the first answer dropped; must exit 1
# A signed copy (docs/plans/signed-app.md, 3.1 to 3.3; ST1 to ST4 and ST6):
#   MUTANT=115 ...  the fixed folder misspelled; must exit 1
#   MUTANT=116 ...  the fixed folder used by a compiled copy; must exit 1
#   MUTANT=117 ...  the key alone makes a signed copy; must exit 1
#   MUTANT=118 ...  the signature's folder alone makes a signed copy; must exit 1
#   MUTANT=119 ...  the tool taken from the record's folder; must exit 1
#   MUTANT=120 ...  the tool's own folder given to it as the record's; must exit 1
#   MUTANT=121 ...  the tool given this program's environment; must exit 1
#   MUTANT=122 ...  the seal not checked; must exit 1
#   MUTANT=123 ...  the seal checked with the strict flag; must exit 1
#   MUTANT=124 ...  every place taken as installed; must exit 1
#   MUTANT=125 ...  the name in Applications not looked at; must exit 1
#   MUTANT=126 ...  the folder the app lies in read for games; must exit 1
#   MUTANT=127 ...  the notice not asked first at a click; must exit 1
#   MUTANT=128 ...  the notice's line not at the foot; must exit 1
#   MUTANT=129 ...  another program asked who owns a game; must exit 1
#   MUTANT=130 ...  the compiled copy's words used; must exit 1
#   MUTANT=131 ...  --signed not given to the tool; must exit 1
#   MUTANT=132 ...  the record not made ready at open; must exit 1
#   MUTANT=133 ...  a question to the tool not held back until the record is ready; must exit 1
#   MUTANT=134 ...  the tool counted as answered before it was asked; must exit 1
#   MUTANT=135 ...  a tile's second line not told that this copy installs nothing; must exit 1
#   MUTANT=136 ...  its tooltip not told; must exit 1
#   MUTANT=137 ...  its spoken words not told; must exit 1
#   MUTANT=138 ...  every copy's tiles told so; must exit 1
#   MUTANT=139 ...  dark plates under the names in the disk image's window; must exit 1
#   MUTANT=140 ...  that picture at one size only; must exit 1
# The signed copy's question about an older copy (docs/plans/launcher-in-applications.md, 3.6, QD9; QT28):
#   MUTANT=141 ...  the question left as it was (it names "your Applications folder", where there are two); must exit 1
#   MUTANT=142 ...  its text left as it was (it does not say what keeping the older copy means); must exit 1
set -u
export L1_APPLICATIONS=/var/empty/Applications   # never this Mac's own signed 14unch3r (docs/plans/signed-app.md, 3.6; ST21)
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/launcher-window.swift"
LAUNCHER="$HERE/../cities-skylines-2/launchers/launch-cs2-dxmt11.sh"
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
[ -f "$SRC" ] || { echo "REFUSED: $SRC not found"; exit 2; }
[ -f "$LAUNCHER" ] || { echo "REFUSED: $LAUNCHER not found (W2 copies its acquire_lock)"; exit 2; }
xcrun -f swiftc >/dev/null 2>&1 || { echo "REFUSED: swiftc is missing (install the Xcode Command Line Tools); nothing was tested"; exit 2; }
T="$(mktemp -d /tmp/launcher-window-test.XXXX)"
KEEP=""      # background processes of this test, stopped at exit
STARTED=""   # files the fixture apps append their process numbers to
APPS=""      # fixture apps given to open, by their resolved paths: taken out of LaunchServices' list at exit
cleanup() {
  local f p
  for p in $KEEP; do kill "$p" 2>/dev/null; done
  for f in $STARTED; do [ -f "$f" ] && for p in $(cat "$f"); do kill "$p" 2>/dev/null; done; done
  rm -rf "$T"
  # Unregistered while its bundle was still there, the fixture started last was back in LaunchServices' list
  # within the second, in 4 runs of 4. Deleted first, then unregistered by the path LaunchServices keeps (under
  # /private/tmp), none was left in 6 runs of 6 (2026-11-10).
  if [ -x "$LSREGISTER" ]; then
    printf '%s\n' "$APPS" | while IFS= read -r a; do [ -n "$a" ] && "$LSREGISTER" -u "$a" > /dev/null 2>&1; done
  fi
}
trap cleanup EXIT
cp "$SRC" "$T/w.swift"
mutated() { echo "REFUSED: mutant did not apply"; exit 2; }
drop() {   # <fixed text>: delete the one source line that holds it
  [ "$(grep -cF -- "$1" "$T/w.swift")" = 1 ] || mutated
  grep -vF -- "$1" "$T/w.swift" > "$T/w.new" && mv "$T/w.new" "$T/w.swift"
}
swap() {   # <fixed text> <new line>: replace the one source line that holds the text, keeping its indent
  [ "$(grep -cF -- "$1" "$T/w.swift")" = 1 ] || mutated
  OLD="$1" NEW="$2" awk 'index($0, ENVIRON["OLD"]) { match($0, /^ */); print substr($0, 1, RLENGTH) ENVIRON["NEW"]; next } { print }' \
    "$T/w.swift" > "$T/w.new" && mv "$T/w.new" "$T/w.swift"
  [ "$(grep -cF -- "$2" "$T/w.swift")" -ge 1 ] || mutated
}
case "${MUTANT:-0}" in
  0) ;;
  1) drop 'guard roleText == "game" || roleText == "steam" else { return nil }' ;;
  2) swap 'guard let n = v as? NSNumber else { return nil }' 'guard let n = (v as? NSNumber) ?? (v as? String).flatMap({ Int($0) }).map({ NSNumber(value: $0) }) else { return nil }' ;;
  3) drop 'if CFGetTypeID(n) == CFBooleanGetTypeID() { return nil }' ;;
  4) swap 'let raw = text(d["CFBundleDisplayName"]) ?? text(d["CFBundleName"]) ?? base' 'let raw = base' ;;
  5) drop 'if c != .orderedSame { return c == .orderedAscending }' ;;
  6) swap 'readPlainFile(path + "/Contents/Info.plist", limit: 1_048_576)' 'guard let data = readPlainFile(path + "/Contents/Info.plist", limit: 1 << 40) else { return nil }' ;;
  7) swap 'let key = realPath(path) ?? path' 'let key = path' ;;
  8) swap 'return kill(pid, 0) == 0' 'return kill(pid, 0) == 0 || errno == EPERM' ;;
  9) swap 'return fm.fileExists(atPath: marker) ? .ready : .absent' 'return .ready' ;;
  10) swap 'if r.role == .game, lockHeldByLiveProcess(p) { return .busy }' 'if r.role == .game, fm.fileExists(atPath: marker), lockHeldByLiveProcess(p) { return .busy }' ;;
  11) drop 'guard !t.isEmpty, t.utf8.allSatisfy({ $0 >= 0x30 && $0 <= 0x39 }) else { return false }' ;;
  12) swap 'if r.role == .game, lockHeldByLiveProcess(p) { return .busy }' 'if lockHeldByLiveProcess(p) { return .busy }' ;;
  13) drop 'if let id = last, let r = rows.filter' ;;
  14) swap '!samePrefix($0.prefix, chosen.prefix) }' 'let busy = rows.filter { $0.role == .game && $0.state == .busy }' ;;
  15) swap 'guard chosen.role == .game || chosen.role == .steam else { return nil }' 'guard chosen.role == .game else { return nil }' ;;
  16) swap 'return busy.first' 'return busy.last' ;;
  17) swap 'func openArguments(_ target: String, new: Bool) -> [String] { new ? ["-n", target] : [target] }' 'func openArguments(_ target: String, new: Bool) -> [String] { ["-n", target] }' ;;
  18) swap 'func openArguments(_ target: String, new: Bool) -> [String] { new ? ["-n", target] : [target] }' 'func openArguments(_ target: String, new: Bool) -> [String] { [target] }' ;;
  19) swap 'if p.terminationReason == .exit && p.terminationStatus == 0 { return nil }' 'return nil' ;;
  20) swap 'p.arguments = openArguments(target, new: new)' 'p.executableURL = URL(fileURLWithPath: "/bin/sh"); p.arguments = ["-c", "/usr/bin/open " + openArguments(target, new: new).joined(separator: " ")]' ;;
  21) swap 'appids: depth == 1 && name.elementsEqual("appids".utf8), ids: &ids)' 'guard children(depth: depth + 1, appids: depth == 1, ids: &ids) else { return false }' ;;
  22) swap 'appids: depth == 1 && name.elementsEqual("appids".utf8), ids: &ids)' 'guard children(depth: depth + 1, appids: depth == 1 && (name.elementsEqual("appids".utf8) || name.elementsEqual("depotids".utf8)), ids: &ids) else { return false }' ;;
  23) swap 'return clean ? "not-owned" : "unknown"' 'return "not-owned"' ;;
  24) swap 'if token { guard r.skip(8) else { return nil } }' 'guard r.skip(8) else { return nil }' ;;
  25) swap 'readPlainFile(file, limit: 16_777_216)' 'guard let data = readPlainFile(file, limit: 1 << 40), let ids = ownedIDs(data) else { continue }' ;;
  26) swap 'for file in files {' 'for file in files.prefix(1) {' ;;
  27) echo "REFUSED: mutant 27 is retired (the header says where its case went)"; exit 2 ;;
  28) swap 'guard !have.contains(g.id), !seen.contains(g.id), g.address.hasPrefix("https://github.com/") else { continue }' 'guard !have.contains(g.id), !seen.contains(g.id) else { continue }' ;;
  29) swap 'let deadline = Date().addingTimeInterval(limit)' 'let deadline = Date.distantFuture' ;;
  30) swap 'guard let out = runChild(helper, ["--owned", String(id)] + files, limit: 5) else { return "unknown" }' 'let out = ownership(of: id, in: files)' ;;
  31) drop 'markPath(in: small ? smallBox : iconBox, stroke:' ;;
  32) swap 'static let to = 238.0' 'static let to = 302.0' ;;
  33) swap 'static let smallStroke = 0.085' 'static let smallStroke = 0.05' ;;
  34) swap 'static let perRow = 4' 'static let perRow = 5' ;;
  35) swap 'if i > 0 { x += r.role == .steam' 'if i > 0 { x += Look.gap }' ;;
  36) swap 'let width = max(widest + 2 * Look.margin, Look.least)' 'let width = widest + 2 * Look.margin' ;;
  37) drop 'setAccessibilityRole(.button)' ;;
  38) swap 'opens the set-up guide in your browser' 'if r.role == .offer { return "\(r.title), not set up on this Mac" }' ;;
  39) swap 'for (bi, group) in [apps, offers].enumerated() {' 'for (bi, group) in [apps + offers].enumerated() {' ;;
  40) swap 'let blockW = block.map { $0.w }.max() ?? 0' 'let blockW = blocks[0].map { $0.w }.max() ?? 0' ;;
  41) swap 'let pick = tiles.firstIndex { $0.row.key == keep }' 'let pick: Int? = tiles.isEmpty ? nil : 0' ;;
  42) swap 'static let titleLines = 2' 'static let titleLines = 3' ;;
  43) swap 'cut((r.path as NSString).lastPathComponent, Look.titleFont, .middle)]' 'cut((r.path as NSString).lastPathComponent, Look.titleFont, .end)]' ;;
  44) swap 'func dim(_ r: Row) -> Bool { r.role == .offer || r.state == .absent }' 'func dim(_ r: Row) -> Bool { r.role == .offer || (r.state == .absent && r.role == .steam) }' ;;
  45) drop 'override func accessibilityHelp() -> String? { nil }' ;;
  46) swap 'override func acceptsFirstMouse(for e: NSEvent?) -> Bool { false }' 'override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }' ;;
  47) swap 'static let pill = NSColor(srgbRed' 'static let pill = NSColor.controlAccentColor' ;;
  48) swap 'static let outlineWidth: CGFloat = 1.5' 'static let outlineWidth: CGFloat = 0' ;;
  49) swap 'static let secondAlpha: CGFloat = 0.88' 'static let secondAlpha: CGFloat = 0.5' ;;
  50) swap 'static let markAlpha: CGFloat = 0.075' 'static let markAlpha: CGFloat = 0.4' ;;
  51) swap 'static let startOnPress = false' 'static let startOnPress = true' ;;
  52) swap 'guard unblocked(), clicks == 1, let i = tile(at: p), tiles[i].row.key == armed else { return nil }' 'guard unblocked(), clicks == 1, let i = tile(at: p) else { return nil }' ;;
  53) swap 'guard unblocked(), clicks == 1, let i = tile(at: p), tiles[i].row.key == armed else { return nil }' 'guard unblocked(), let i = tile(at: p), tiles[i].row.key == armed else { return nil }' ;;
  54) drop 'armed = nil   // a reload disarms' ;;
  55) swap 'let next = tiles.indices.filter { tiles[$0].cell.0 == from.cell.0 + d }' 'let next = [min(i + d, tiles.count - 1)].filter { $0 >= 0 }' ;;
  56) swap 'select(max(0, min(i + (code == 124 ? 1 : -1), tiles.count - 1)))' 'select((i + (code == 124 ? 1 : -1) + tiles.count) % tiles.count)' ;;
  57) drop 'case 53: return sheetUp ? .endSheet : .quit' ;;
  58) drop 'case 49: return sheetUp ? .pass : .start' ;;
  59) swap 'case 49: return sheetUp ? .pass : .start' 'case 49: return .start' ;;
  60) drop 'onStart(t.row)   // the press action starts the tile' ;;
  61) swap 'func unblocked() -> Bool { !blocked() }' 'func unblocked() -> Bool { true }' ;;
  62) drop 'override func isAccessibilityFocused() -> Bool { selected }' ;;
  63) swap 'let keep = chosen?.key' 'let keep: String? = nil' ;;
  64) swap 'offset = scrollOffset(for: tiles[i].frame, from: before, shown: shown)' 'offset = before' ;;
  65) swap 'static let one: [(Double, Double)]' 'static let one: [(Double, Double)] = [(0.30, 0.605), (0.455, 0.70), (0.455, 0.08)]' ;;
  66) swap '</svg>' '</svg>\n' ;;
  67) swap 'guard rest.count == 3, state == "none" else { print(state); exit(0) }' 'guard rest.count == 3 else { print(state); exit(0) }' ;;
  68) swap 'guard (st.st_mode & S_IFMT) == S_IFREG else { return "other" }' 'guard (st.st_mode & S_IFMT) != S_IFDIR else { return "other" }' ;;
  69) swap 'return a == b ? "have" : "other"' 'return "have"' ;;
  70) swap 'if let why = makeAlias(app, path) { print("failed\t\(why)"); exit(1) }' 'if let why = makeAlias(app, path) { print("failed\t\(why)"); exit(0) }' ;;
  71) swap 'guard roleText == "game" || roleText == "steam" else { return nil }' 'guard let rt = roleText, rt.hasPrefix("game") || rt.hasPrefix("steam") else { return nil }'
      swap 'let role: Role = roleText == "steam" ? .steam : .game' 'let role: Role = (roleText ?? "").hasPrefix("steam") ? .steam : .game' ;;
  72) swap 'if let p = r.prefix, !fm.fileExists(atPath: p), let w = markedWrapper(f, names, role: r.role, appID: r.appID) {' 'if let p = r.prefix, !fm.fileExists(atPath: p), false, let w = markedWrapper(f, names, role: r.role, appID: r.appID) {' ;;
  73) swap 'case (.games, .alertSecondButtonReturn), (.both, .alertThirdButtonReturn): return "open"' 'case (.games, .alertFirstButtonReturn), (.both, .alertThirdButtonReturn): return "open"' ;;
  74) drop 'guard does == "open" else { return }' ;;
  75) swap 'static let state: ([String], Double) = ([], 5)' 'static let state: ([String], Double) = (["--refresh"], 5)' ;;
  76) swap 'buttons: [Look.notNow, Look.update], notes:' 'buttons: [Look.update, Look.notNow], notes: noteLines(notes))' ;;
  77) drop "sheet = .question(a.window)   // the update's question" ;;
  78) swap 'no line in any other state' 'guard let s = s, s.word == "ready" || s.word == "current" else { return nil }' ;;
  79) swap 'guard f[1] == "-" || isVersion(f[1]), f[2] == "-" || isVersion(f[2]) else { return nil }' 'guard f[1] == "-" || isVersion(f[1]) else { return nil }' ;;
  80) swap 'runChild("/bin/bash", (Own.signed ? ["-p"] : []) + [tool.path] + arguments, limit: limit,' 'runChild("/bin/bash", (Own.signed ? ["-p"] : []) + [tool.path] + arguments, limit: 86_400,' ;;
  81) swap 'if fetch == "failed" || s.word != "current" {' 'if s.word != "current" { return .alert(Look.unreadMessage, Look.unreadText) }' ;;
  82) swap 'guard unblocked(), clicks == 1, onFootLine(p), footArmed else { return false }' 'guard unblocked(), clicks == 1, onFootLine(p) else { return false }' ;;
  83) drop 'onFoot()   // the press action is the click' ;;
  84) drop 'guard dir.hasPrefix("/") else { return nil }' ;;
  85) swap 'guard lstat(tool, &st) == 0, (st.st_mode & S_IFMT) == S_IFREG else { return nil }' 'guard stat(tool, &st) == 0, (st.st_mode & S_IFMT) == S_IFREG else { return nil }' ;;
  86) drop 'if let line = footRect, tiles[i].cell.0 == tiles.last?.cell.0 {' ;;
  87) swap 'guard !have.contains(g.id), !seen.contains(g.id), g.address.hasPrefix("https://github.com/") else { continue }' 'guard !seen.contains(g.id), g.address.hasPrefix("https://github.com/") else { continue }' ;;
  88) swap 'wrappers.count == 1 ? .begun : .notSetUp))' 'prefix: nil, state: g.id == installing ? .installing : .begun))' ;;
  89) swap 'return offers.map { r in' 'return offers.filter { $0.state == .begun || ids.contains($0.appID ?? 0) }.map { r in' ;;
  90) swap '(defaultRow(apps, last: last) ?? offers.first).flatMap' 'let pick = tiles.firstIndex { $0.row.key == keep } ?? defaultRow(apps, last: last).flatMap { d in tiles.firstIndex { $0.row.key == d.key } }' ;;
  91) drop 'if i > 0, core.allSatisfy({ $0.isNumber }) || core.allSatisfy({ "IVX".contains($0) }) { continue }' ;;
  92) swap 'let core = word.filter { $0.isLetter || $0.isNumber }' 'let core = word' ;;
  93) swap 'enumerated() where out.count < 2 {' 'for (i, word) in title.split(whereSeparator: { $0.isWhitespace }).enumerated() where out.count < 3 {' ;;
  94) swap 'if let upper = String(first).uppercased().first { out.append(upper) }' 'out.append(first)' ;;
  95) swap 'func tileIcon(_ r: Row) -> TileIcon { r.role == .offer ? .initials(initials(r.sortTitle)) : .app }' 'func tileIcon(_ r: Row) -> TileIcon { .initials(initials(r.sortTitle)) }' ;;
  96) swap 'placeholderIcon(row.sortTitle).draw(in: iconRect,' 'NSWorkspace.shared.icon(for: .applicationBundle).draw(in: iconRect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)'
      swap 'import AppKit' 'import AppKit; import UniformTypeIdentifiers' ;;
  97) swap 'static let initialsAlpha: CGFloat = 0.88' 'static let initialsAlpha: CGFloat = 0.3' ;;
  98) swap 'buttons: [Look.notNow, begun ? Look.carryOn : Look.install, Look.readGuide], notes: nil)' 'buttons: [begun ? Look.carryOn : Look.install, Look.notNow, Look.readGuide], notes: nil)' ;;
  99) swap 'case ("ask-install", "second"): return "open"' 'case ("ask-install", "second"), ("ask-install", "first"): return "open"' ;;
  100) swap 'case ("ask-install", "third"): return "guide"' 'case ("ask-install", "third"): return "open"' ;;
  101) swap 'guard let w = words("ask-install", r) else { return }' 'guard let w = words("ask-install", r) else { return }; self.install(r)' ;;
  102) swap 'guard let d = dir, more.count == 1, let id = lastID(more[0]) else { usage() }' 'guard let d = dir, more.count == 1, let id = Int(more[0]) else { usage() }' ;;
  103) swap 'afterInstall(askUpdate(tool, ["--install", String(id)] + Call.signed, limit: 10))' 'afterInstall(askUpdate(tool, ["--install", String(id)] + Call.signed, limit: 86_400))' ;;
  104) drop 'guard tool else { return .guide }' ;;
  105) drop 'if let title = busy { return .tellQuitFirst(title) }' ;;
  106) drop 'if installing { return .tellInstalling }' ;;
  107) drop 'if state?.word == "manual" { return .tellManual }' ;;
  108) drop 'if state?.word == "ready" { return .tellUpdateFirst }' ;;
  109) swap 'if state?.word == "manual" { return .tellManual }' 'if installing { return .tellInstalling }; if state?.word == "manual" { return .tellManual }' ;;
  110) swap 'case ("tell-manual", "second"), ("tell-update-first", "second"), ("tell-installing", "second"), ("tell-quit-first", "second"): return "guide"' 'case ("tell-manual", "second"), ("tell-update-first", "second"), ("tell-installing", "second"), ("tell-quit-first", "second"): return "open"' ;;
  111) drop 'if installing { return .askInstallRunning }' ;;
  112) drop 'if let start = lastStart(), st.st_mtimespec.tv_sec < start { return (false, nil) }' ;;
  114) drop 'guard answered else { return .waitForState }' ;;
  113) swap 'prefix: nil, state: g.id == installing ? .installing : wrappers.count == 1 ? .begun : .notSetUp))' 'prefix: nil, state: (g.id == installing || wrappers.contains { lockHeldByLiveProcess($0 + "/Contents/SharedSupport/prefix") }) ? .installing : wrappers.count == 1 ? .begun : .notSetUp))' ;;
  115) swap '/_update" : updateKey())' 'given ?? (Own.signed ? homeFolder() + "/Library/_update" : updateKey())' ;;
  116) swap '/_update" : updateKey())' 'given ?? homeFolder() + "/Library/_update"' ;;
  117) drop 'guard lstat(app + "/Contents/_CodeSignature", &st) == 0' ;;
  118) swap 'guard let app = ownBundle(), let d = ownPlist(app), text(d["L1Commit"]) != nil' 'guard let app = ownBundle(), let d = ownPlist(app) else { return nil }' ;;
  119) swap 'return updateTool(own.app + "/Contents/Resources")' 'return updateTool(folder).map { UpdateTool(folder: folder, path: $0) }' ;;
  120) swap 'return updateTool(own.app + "/Contents/Resources")' 'return updateTool(own.app + "/Contents/Resources").map { UpdateTool(folder: own.app + "/Contents/Resources", path: $0) }' ;;
  121) swap 'only: Own.signed ? toolEnvironment(tool.folder) : nil)' 'adding: ["L1_UPDATE_DIR": tool.folder], only: nil)' ;;
  122) swap 'return SecStaticCodeCheckValidity(c, SecCSFlags(rawValue: 0), nil) == errSecSuccess' 'return SecStaticCodeCheckValidity(c, SecCSFlags(rawValue: kSecCSBasicValidateOnly), nil) == errSecSuccess' ;;
  123) swap 'return SecStaticCodeCheckValidity(c, SecCSFlags(rawValue: 0), nil) == errSecSuccess' 'return SecStaticCodeCheckValidity(c, SecCSFlags(rawValue: kSecCSStrictValidate | kSecCSRestrictSidebandData), nil) == errSecSuccess' ;;
  124) swap 'guard folders.contains((a as NSString).deletingLastPathComponent) else { return .elsewhere }' 'if !folders.contains((a as NSString).deletingLastPathComponent) { return .installed }' ;;
  125) swap 'lastPathComponent == "14unch3r.app" ? .installed : .misnamed' 'return .installed' ;;
  126) swap 'if !Own.signed, let b = ownBundle() { all' 'if let b = ownBundle() { all.append((b as NSString).deletingLastPathComponent) }' ;;
  127) drop 'if let n = notice { return .tellCopy(n) }' ;;
  128) swap 'let notice = footNotice?.words.foot' 'let notice: String? = nil' ;;
  129) swap 'let named = Own.signed ? "" :' 'let named = ProcessInfo.processInfo.environment["L1_OWNED_HELPER"] ?? ""' ;;
  130) swap 'static var whose: String {' 'static var whose: String { "14unch3r or a game here" }' ;;
  131) swap 'static var signed: [String] {' 'static var signed: [String] { [] }' ;;
  132) drop '        makeReady()' ;;
  133) drop 'guard recordReady else { early.append' ;;
  134) swap 'guard !recordReady, let tool = tool else { return }' 'guard !recordReady, let tool = tool else { return }; answered = true' ;;
  135) swap 'let s = shownSecond(r, tool: tool, held: held)' 'let s = shownSecond(r, tool: tool)' ;;
  136) swap 'tip = secondLine(r, tool: tool, held: held)' 'tip = secondLine(r, tool: tool)' ;;
  137) swap 'spoken(r, tool: tool, held: held)' 'setAccessibilityLabel(spoken(r, tool: tool))' ;;
  138) swap 'held: notice != nil)' 'tiles = (apps + offers).enumerated().map { TileView($1, frame: l.frames[$0], cell: l.cells[$0], tool: installs, held: true) }' ;;
  139) swap 'static let plate = NSColor(srgbRed: 0.84, green: 0.86, blue: 0.90, alpha: 1)' 'static let plate = NSColor(srgbRed: 0.30, green: 0.30, blue: 0.30, alpha: 1)' ;;
  140) swap 'for scale in [1, 2] {' 'for scale in [1] {' ;;
  141) swap 'static let oldCopyAsk = ' 'static let oldCopyAsk = "An older 14unch3r, built on this Mac, is in your Applications folder. Move it to the Trash?"' ;;
  142) swap 'static let oldCopyText = ' 'static let oldCopyText = "This copy is the one to use from now on. If the 14unch3r shortcut on your Desktop opens the older one, it is made to open this one, and macOS may ask first whether 14unch3r may use your Desktop folder. If you keep it, you are asked again after this copy'\''s next update."' ;;
  *) echo "REFUSED: no mutant ${MUTANT}"; exit 2 ;;
esac
P="$T/launcher-window"
if ! xcrun swiftc -O -o "$P" "$T/w.swift" > "$T/swiftc.out" 2>&1; then
  [ "${MUTANT:-0}" = 0 ] || { echo "REFUSED: mutant ${MUTANT} does not compile"; sed 's/^/    /' "$T/swiftc.out"; exit 2; }
  echo "FAIL  the window does not compile:"; sed 's/^/    /' "$T/swiftc.out"; exit 1
fi
fails=0
check() {  # <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS  $1"; else echo "FAIL  $1 (got '$2', want '$3')"; fails=$((fails + 1)); fi
}
TAB="$(printf '\t')"

# --- fixtures: an Info.plist from its keys, apps as the builders write them, fake Wine prefixes
plist() {   # <app> <dict body>: an XML Info.plist
  mkdir -p "$1/Contents"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0"><dict>%s</dict></plist>\n' "$2" > "$1/Contents/Info.plist"
}
k() { printf '<key>%s</key>%s' "$1" "$2"; }
s() { printf '<string>%s</string>' "$1"; }
n() { printf '<integer>%s</integer>' "$1"; }
game() {    # <app> <title> <app id> [<prefix>]
  plist "$1" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(n "$3")")$(k CFBundleName "$(s "$2")")${4:+$(k L1Prefix "$(s "$4")")}"
}
steamapp() {   # <app> <title> [<prefix>]
  plist "$1" "$(k L1Role "$(s steam)")$(k CFBundleName "$(s "$2")")${3:+$(k L1Prefix "$(s "$3")")}"
}
prefix() {  # <name>: makes a fake Wine prefix and prints its path
  mkdir -p "$T/px/$1/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps"
  printf '%s' "$T/px/$1/Contents/SharedSupport/prefix"
}
manifest() { : > "$1/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_$2.acf"; }
steamexe() { : > "$1/drive_c/Program Files (x86)/Steam/steam.exe"; }
list() { "$P" --list "$@" 2>&1; }
state() { "$P" --list "$1" 2>&1 | cut -f3; }
line() { printf '%s\t%s\t%s\t%s\t%s' "$@"; }

# --- W1: which apps are rows, their titles and order; the folders
F="$T/w1"
game "$F/one/Game.app" Cities 949230
check "a game app is listed with its id, title and path" "$(list "$F/one")" "$(line game 949230 unknown Cities "$F/one/Game.app")"
nolist() { check "not listed: $1" "$(list "$2")" ""; }
plist "$F/norole/X.app" "$(k L1SteamAppID "$(n 949230)")$(k CFBundleName "$(s X)")"
nolist "no L1Role" "$F/norole"
plist "$F/otherrole/X.app" "$(k L1Role "$(s wrapper)")$(k L1SteamAppID "$(n 949230)")$(k CFBundleName "$(s X)")"
nolist "another role" "$F/otherrole"
plist "$F/noid/X.app" "$(k L1Role "$(s game)")$(k CFBundleName "$(s X)")"
nolist "a game with no id" "$F/noid"
for v in 0 -5 2147483648; do
  plist "$F/id$v/X.app" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(n "$v")")"
  nolist "an id of $v" "$F/id$v"
done
plist "$F/idtext/X.app" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(s 949230)")"
nolist "an id that is text" "$F/idtext"
plist "$F/idtrue/X.app" "$(k L1Role "$(s game)")$(k L1SteamAppID '<true/>')"
nolist "an id that is <true/>" "$F/idtrue"
plist "$F/idreal/X.app" "$(k L1Role "$(s game)")$(k L1SteamAppID '<real>949230</real>')"
nolist "an id that is a real" "$F/idreal"
mkdir -p "$F/broken/X.app/Contents"
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>L1Role</key><string>game</string>' > "$F/broken/X.app/Contents/Info.plist"
nolist "a plist that does not parse" "$F/broken"
# a valid game plist padded inside a string to exactly 1,048,576 bytes, and one byte past it
pad() {   # <folder> <total bytes>
  local keys have
  keys="$(k L1Role "$(s game)")$(k L1SteamAppID "$(n 949230)")$(k CFBundleName "$(s Big)")"
  plist "$1/X.app" "$keys$(k Pad "$(s "")")"
  have=$(wc -c < "$1/X.app/Contents/Info.plist" | tr -d ' ')
  plist "$1/X.app" "$keys$(k Pad "$(s "$(head -c $(($2 - have)) /dev/zero | tr '\0' x)")")"
}
pad "$F/max" 1048576
check "a plist of exactly 1,048,576 bytes is listed" "$(wc -c < "$F/max/X.app/Contents/Info.plist" | tr -d ' ') $(list "$F/max" | cut -f4)" "1048576 Big"
pad "$F/over" 1048577
check "a plist of 1,048,577 bytes, otherwise a valid game plist, is not listed" "$(wc -c < "$F/over/X.app/Contents/Info.plist" | tr -d ' ') $(list "$F/over")" "1048577 "
mkdir -p "$F/sym"; ln -s "$F/one/Game.app" "$F/sym/Link.app"
nolist "a symlink named *.app" "$F/sym"
mkdir -p "$F/notdir"; : > "$F/notdir/File.app"
nolist "a plain file named *.app" "$F/notdir"
game "$F/upper/Up.APP" Up 949230
check ".APP is listed" "$(list "$F/upper")" "$(line game 949230 unknown Up "$F/upper/Up.APP")"
game "$F/binary/Bin.app" Binary 949230
plutil -convert binary1 "$F/binary/Bin.app/Contents/Info.plist"
check "a binary plist is listed" "$(head -c 6 "$F/binary/Bin.app/Contents/Info.plist") $(list "$F/binary" | cut -f4)" "bplist Binary"
plist "$F/t1/File Name.app" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(n 1)")$(k CFBundleDisplayName "$(s Shown)")$(k CFBundleName "$(s Bundle)")"
check "the title is the display name first" "$(list "$F/t1" | cut -f4)" "Shown"
plist "$F/t2/File Name.app" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(n 1)")$(k CFBundleDisplayName "$(s "")")$(k CFBundleName "$(s Bundle)")"
check "then the bundle name (an empty display name counts as none)" "$(list "$F/t2" | cut -f4)" "Bundle"
plist "$F/t3/File Name.app" "$(k L1Role "$(s game)")$(k L1SteamAppID "$(n 1)")"
check "then the file name without .app" "$(list "$F/t3" | cut -f4)" "File Name"
game "$F/t4/X.app" "$(printf 'One\tTwo\nThree')" 1
check "a tab or a line break in a title becomes a space" "$(list "$F/t4" | cut -f4)" "One Two Three"
game "$F/twin/x2.app" Twin 1; game "$F/twin/x1.app" Twin 2; game "$F/twin/y.app" twin 3; game "$F/twin/z.app" Other 4
check "apps with one title, in any case, each show their file name" "$(list "$F/twin" | cut -f4 | tr '\n' '|')" "Other|Twin (x1.app)|Twin (x2.app)|twin (y.app)|"
game "$F/order/z1.app" Bravo 1; game "$F/order/a1.app" charlie 2; game "$F/order/m1.app" alpha 3
steamapp "$F/order/b2.app" "Steam B"; steamapp "$F/order/a2.app" "steam a"
check "order: games then Steam apps, each by title without case, not by path" \
  "$(list "$F/order" | cut -f1,4 | tr '\t\n' ':|')" "game:alpha|game:Bravo|game:charlie|steam:steam a|steam:Steam B|"
case "$F" in
  /tmp/*) check "one app reached through /tmp and /private/tmp is one row, kept as first reached" \
            "$(list "$F/one" "/private$F/one")" "$(line game 949230 unknown Cities "$F/one/Game.app")" ;;
  *) check "the scratch folder is under /tmp" "$F" "/tmp/..." ;;
esac
check "a folder given twice is read once" "$(list "$F/one" "$F/one/" | wc -l | tr -d ' ')" 1
pre=$(prefix w1)
manifest "$pre" 1
game "$F/rel/X.app" Rel 1 "drive_c/../Contents/SharedSupport/prefix"
check "a relative L1Prefix counts as none: unknown" "$(state "$F/rel")" unknown
mkdir -p "$T/px/w1/Contents/SharedSupport/prefix-old"
game "$F/old/X.app" Old 1 "$T/px/w1/Contents/SharedSupport/prefix-old"
check "an L1Prefix not ending in the prefix segment counts as none: unknown" "$(state "$F/old")" unknown
game "$F/slash/X.app" Slash 1 "$pre/"
check "an L1Prefix with a trailing slash counts as none: unknown" "$(state "$F/slash")" unknown
check "--folders, run bare with HOME set: that folder's Applications and nothing else" \
  "$(HOME="$T/home" "$P" --folders 2>&1)" "$T/home/Applications"

# --- W2: states. Paths: <prefix>/.launcher.lock, the game's appmanifest_<id>.acf, the Steam app's steam.exe
S="$T/w2"
sleep 300 & LIVE=$!; disown; KEEP="$KEEP $LIVE"
withlock() {   # <name> <lock target>: a game with a manifest whose lock is a symlink to the target
  local p
  p=$(prefix "w2-$1")
  manifest "$p" 949230
  ln -s "$2" "$p/.launcher.lock"
  game "$S/$1/G.app" G 949230 "$p"
}
withlock live "$LIVE"
check "busy: a lock naming a live process of this user" "$(state "$S/live")" busy
/bin/bash -c 'exit 0' & dead=$!; wait "$dead"
withlock dead "$dead"
check "ready: a lock naming a dead number" "$(state "$S/dead")" ready
withlock one 1
check "ready: a lock naming process 1" "$(state "$S/one")" ready
withlock zero 0
check "ready: a lock naming 0 (kill(0, 0) would ask about this program's own group)" "$(state "$S/zero")" ready
withlock plus "+$LIVE"
check "ready: a lock naming +<a live number> (+7 style: not digits only)" "$(state "$S/plus")" ready
withlock text abc
check "ready: a lock naming text" "$(state "$S/text")" ready
other=$(ps -A -o pid=,uid= | awk -v me="$(id -u)" '$2 != me && $1 > 1 { print $1; exit }')
if [ -n "$other" ] && ! kill -0 "$other" 2>/dev/null; then
  withlock other "$other"
  check "ready: a lock naming another user's live process (kill refused)" "$(state "$S/other")" ready
else
  echo "REFUSED: found no live process of another user to name in a lock"; exit 2
fi
pf=$(prefix w2-file); manifest "$pf" 949230; echo "$LIVE" > "$pf/.launcher.lock"; game "$S/file/G.app" G 949230 "$pf"
check "ready: a lock that is a plain file naming a live process" "$(state "$S/file")" ready
# the launchers' own acquire_lock, copied out as common/test-launch-lock.sh copies it
fn() {
  awk -v f="$1" 'index($0, f "() {") == 1 { print; if ($0 ~ /; }[[:space:]]*$/) exit; p = 1; next }
                 p { print; if ($0 ~ /^}/) exit }' "$2"
}
{
  echo 'LOCK="$1"'
  echo 'note() { :; }; step() { :; }; die() { echo "DIE $1"; exit 1; }; game_running() { return 1; }'
  for f in lock_holder acquire_lock release_lock; do
    fn "$f" "$LAUNCHER" | grep -q . || { echo "REFUSED: $f not found in $LAUNCHER" >&2; exit 2; }
    fn "$f" "$LAUNCHER"
  done
} > "$T/fns.sh" || exit 2
printf '. "$1" "$2"\nacquire_lock "$3" || { echo BUSY; exit 1; }\ntrap release_lock EXIT\necho GOT; sleep "$4"\n' > "$T/launcher.sh"
pa=$(prefix w2-acq); manifest "$pa" 949230; game "$S/acq/G.app" G 949230 "$pa"
/bin/bash "$T/launcher.sh" "$T/fns.sh" "$pa/.launcher.lock" 1 2 > "$T/acq.out" & acq=$!; KEEP="$KEEP $acq"
for _ in $(seq 1 25); do [ -L "$pa/.launcher.lock" ] && break; sleep 0.2; done
check "busy: a lock taken by the launchers' own acquire_lock" "$(state "$S/acq")" busy
wait "$acq"
check "ready once that launcher has exited and released it" "$(cat "$T/acq.out") $(state "$S/acq")" "GOT ready"
pb=$(prefix w2-absent); game "$S/absent/G.app" G 949230 "$pb"
check "absent: a prefix without the manifest" "$(state "$S/absent")" absent
manifest "$pb" 949230
check "ready: the same prefix with the manifest" "$(state "$S/absent")" ready
manifest "$pb" 3215050; rm "$pb/drive_c/Program Files (x86)/Steam/steamapps/appmanifest_949230.acf"
check "absent: a manifest of another game only" "$(state "$S/absent")" absent
game "$S/none/G.app" G 949230
check "unknown: no prefix" "$(state "$S/none")" unknown
pn=$(prefix w2-busyabsent); ln -s "$LIVE" "$pn/.launcher.lock"; game "$S/busyabsent/G.app" G 949230 "$pn"
check "busy: a busy row without a manifest" "$(state "$S/busyabsent")" busy
psm=$(prefix w2-steam); steamapp "$S/steam/S.app" S734M "$psm"
check "a Steam app is absent without steam.exe" "$(list "$S/steam")" "$(line steam - absent S734M "$S/steam/S.app")"
steamexe "$psm"
check "a Steam app is ready with steam.exe" "$(state "$S/steam")" ready
ln -s "$LIVE" "$psm/.launcher.lock"
check "a Steam app is never busy, even with a live lock in its prefix" "$(state "$S/steam")" ready

# --- W3: the row selected when the window opens; whether a start asks first
D="$T/w3"
pa=$(prefix w3-alpha); manifest "$pa" 100; pb=$(prefix w3-beta)
game "$D/one/a.app" Alpha 100 "$pa"; game "$D/one/b.app" Beta 200 "$pb"; steamapp "$D/one/s.app" S734M
check "--default: the last game when listed, even absent" "$(state "$D/one" | tr '\n' ' ')$("$P" --default 200 "$D/one")" "ready absent unknown $D/one/b.app"
ln -s "$LIVE" "$pb/.launcher.lock"
check "--default: the last game when listed, even busy" "$("$P" --default 200 "$D/one" "$D/one")" "$D/one/b.app"
check "--default: the first game when the last is not listed" "$("$P" --default 999 "$D/one")" "$D/one/a.app"
check "--default: the first game when none is recorded" "$("$P" --default - "$D/one")" "$D/one/a.app"
check "--default: a last id that is not a number counts as none" "$("$P" --default 200x "$D/one")" "$D/one/a.app"
game "$D/two/b1.app" Beta 200; game "$D/two/b0.app" Zeta 200; game "$D/two/a.app" Alpha 100
check "--default: with two apps for the last id, the first by path" "$("$P" --default 200 "$D/two")" "$D/two/b0.app"
steamapp "$D/steam/s.app" S734M; steamapp "$D/steam/t.app" "Another Steam"
check "--default: the first Steam app when there is no game" "$("$P" --default 200 "$D/steam")" "$D/steam/t.app"
mkdir -p "$D/empty"
check "--default: nothing with no row" "$("$P" --default 200 "$D/empty"; echo "rc=$?")" "rc=0"
Q="$T/w3q"
p1=$(prefix q-mars); p2=$(prefix q-cities); p3=$(prefix q-steam); p4=$(prefix q-anno)
for f in quiet busy two; do
  game "$Q/$f/mars.app" Mars 3215050 "$p1"; game "$Q/$f/mars copy.app" "Mars copy" 3215050 "$p1"
  game "$Q/$f/cities.app" Cities 949230 "$p2"; steamapp "$Q/$f/s734m.app" S734M "$p3"
done
game "$Q/two/anno.app" Anno 1 "$p4"
check "--second: go when nothing is busy" "$("$P" --second "$Q/quiet/cities.app" "$Q/quiet")" go
ln -s "$LIVE" "$p1/.launcher.lock"; ln -s "$LIVE" "$p4/.launcher.lock"
check "--second: go for the busy row itself" "$("$P" --second "$Q/busy/mars.app" "$Q/busy")" go
check "--second: go for another app with the busy row's prefix" "$("$P" --second "$Q/busy/mars copy.app" "$Q/busy")" go
check "--second: ask, naming the busy game, for a game with another prefix" "$("$P" --second "$Q/busy/cities.app" "$Q/busy")" "ask${TAB}Mars"
check "--second: ask for the Steam app" "$("$P" --second "$Q/busy/s734m.app" "$Q/busy")" "ask${TAB}Mars"
check "--second: with two busy games, the first by title" "$("$P" --second "$Q/two/cities.app" "$Q/two")" "ask${TAB}Anno"
check "--second: the path may be spelled another way" "$("$P" --second "/private$Q/busy/cities.app/" "$Q/busy")" "ask${TAB}Mars"
check "--second: go for a path that is no row" "$("$P" --second "$Q/busy/nothing.app" "$Q/busy")" go
check "--second: go for a folder that is no row" "$("$P" --second "$Q/busy" "$Q/busy")" go

# --- usage: anything else exits 2 before any window
usage() { local name="$1"; shift; "$P" "$@" > "$T/usage.out" 2>&1; check "usage: $name exits 2" "$?" 2; }
usage "--list" --list
usage "--list --games" --list --games
usage "--default <id> and no folder" --default 1
usage "--second <app> and no folder" --second "$Q/busy/mars.app"
usage "--start" --start
usage "--start <app> now" --start "$Q/busy/mars.app" now
usage "--folders <folder>" --folders "$T"
usage "--bogus <folder>" --bogus "$T"
usage "--games <tsv> --list <folder> (a mode after --games)" --games "$T/games.tsv" --list "$T"

# --- W7: --owned, and offers. Every packageinfo.vdf here is written by this test from fixed bytes, in the
# layout of plan section 1; none is read, copied or cut from Steam's own.
V="$T/w7"
mkdir -p "$V/fuzz"
cat > "$T/vdf.py" <<'EOF'
import os, random, struct, sys
out = sys.argv[1]
def node(t, name, v=None):
    head = bytes([t]) + name.encode() + b"\0"
    if t == 0: return head + b"".join(v) + b"\x08"
    if t == 1: return head + v.encode() + b"\0"
    if t == 2: return head + struct.pack("<I", v)
    if t == 7: return head + struct.pack("<Q", v)
    return head + v
def ids(*vals): return [node(2, str(i), v) for i, v in enumerate(vals)]
def package(pid, children, token=True):
    head = struct.pack("<I", pid) + bytes(range(20)) + struct.pack("<I", 7)
    if token: head += struct.pack("<Q", 0x1122334455667788)
    return head + node(0, str(pid), children) + b"\x08"
def vdf(packages, magic=0x06565528, end=True, tail=b""):
    return struct.pack("<II", magic, 1) + b"".join(packages) + (struct.pack("<I", 0xFFFFFFFF) if end else b"") + tail
def write(name, data):
    with open(os.path.join(out, name), "wb") as f: f.write(data)
def owning(token=True, extra=()):
    return [package(1001, [node(2, "packageid", 1001), node(1, "billingtype", "10"), *extra,
                           node(0, "appids", ids(949230, 1111, 2222)), node(0, "depotids", ids(949231)),
                           node(0, "extended", [node(1, "k", "v"), node(7, "big", 1 << 40)])], token),
            package(1002, [node(0, "appids", ids(3215050))], token)]
good = vdf(owning())
write("own28.vdf", good)
write("own27.vdf", vdf(owning(False), magic=0x06565527))
write("depot.vdf", vdf([package(5, [node(0, "appids", ids(4444)), node(0, "depotids", ids(949230))])]))
write("deep.vdf", vdf([package(5, [node(0, "appids", ids(4444)), node(0, "extended", [node(0, "appids", ids(949230))])])]))
write("nopkg.vdf", vdf([]))
write("trunc.vdf", good[: len(good) // 2])
rng = random.Random(1103)
write("noise.vdf", bytes(rng.randrange(256) for _ in range(4096)))
write("magic.vdf", vdf(owning(), magic=0x06565529))
write("magic2.vdf", vdf(owning(), magic=0x07565528))
write("type3.vdf", vdf([package(5, [node(0, "appids", ids(949230)), node(3, "f", b"\0\0\0\0")])]))
def chain(levels):   # nested nodes under a root, the deepest at depth 1 + levels
    n = node(0, "d%d" % (levels + 1), [])
    for d in range(levels, 1, -1): n = node(0, "d%d" % d, [n])
    return n
write("nest8.vdf", vdf([package(5, [node(0, "appids", ids(949230)), chain(7)])]))
write("nest9.vdf", vdf([package(5, [node(0, "appids", ids(949230)), chain(8)])]))
write("noend.vdf", vdf(owning(), end=False))
write("trail.vdf", vdf(owning(), tail=b"\0"))
def padded(total):
    small = len(vdf(owning(extra=[node(1, "pad", "")])))
    return vdf(owning(extra=[node(1, "pad", "x" * (total - small))]))
write("max.vdf", padded(16777216))
write("big.vdf", padded(16777217))
fuzz = random.Random(20261110)
for i in range(200):
    b = bytearray(good)
    at = fuzz.randrange(len(b))
    b[at] = (b[at] + 1 + fuzz.randrange(255)) % 256
    write("fuzz/%03d.vdf" % i, bytes(b))
EOF
python3 -I "$T/vdf.py" "$V" || { echo "REFUSED: the fixture files could not be written"; exit 2; }
owned() { "$P" --owned "$@" 2>&1; }
check "--owned: an id under a root's appids, 0x28 header: owned" "$(owned 949230 "$V/own28.vdf")" owned
check "--owned: the same in the 0x27 header, with no token: owned" "$(owned 949230 "$V/own27.vdf")" owned
check "--owned: an id of the second package: owned" "$(owned 3215050 "$V/own28.vdf")" owned
check "--owned: an id in no package: not-owned" "$(owned 730 "$V/own28.vdf")" not-owned
check "--owned: the number only under depotids: not-owned" "$(owned 949230 "$V/depot.vdf")" not-owned
check "--owned: only under an appids one level deeper: not-owned" "$(owned 949230 "$V/deep.vdf")" not-owned
check "--owned: a valid file with no package: not-owned" "$(owned 949230 "$V/nopkg.vdf")" not-owned
for f in "trunc:a truncated file" "noise:a fixed block of noise" "magic:another magic (low byte 0x29)" \
         "magic2:another magic (0x07565528)" "type3:a node of type 3" "nest9:a nesting of 9" \
         "noend:no end mark" "trail:a byte after the end mark"; do
  check "--owned: unknown for ${f#*:}" "$(owned 949230 "$V/${f%%:*}.vdf")" unknown
done
check "--owned: a nesting of 8 is read" "$(owned 949230 "$V/nest8.vdf")" owned
check "--owned: a file of exactly 16,777,216 bytes is read" "$(wc -c < "$V/max.vdf" | tr -d ' ') $(owned 949230 "$V/max.vdf")" "16777216 owned"
check "--owned: an owning file padded inside a string to 16,777,217 bytes: unknown" "$(wc -c < "$V/big.vdf" | tr -d ' ') $(owned 949230 "$V/big.vdf")" "16777217 unknown"
ln -s "$V/own28.vdf" "$V/link.vdf"
check "--owned: a symlink to a valid file: unknown" "$(owned 949230 "$V/link.vdf")" unknown
check "--owned: no file: unknown" "$(owned 949230 "$V/absent.vdf")" unknown
check "--owned: one bad file and one owning: owned" "$(owned 949230 "$V/trunc.vdf" "$V/own28.vdf")" owned
check "--owned: one bad file and one clean without the id: not-owned" "$(owned 949230 "$V/trunc.vdf" "$V/depot.vdf")" not-owned
odd=0; seen=""
for f in "$V"/fuzz/*.vdf; do
  out="$("$P" --owned 949230 "$f" 2>&1)"; rc=$?
  case "$out $rc" in "owned 0"|"not-owned 0"|"unknown 0") seen="$seen $out" ;; *) odd=$((odd + 1)); echo "      $f: '$out' exit $rc" ;; esac
done
check "--owned: 200 single-byte changes to a valid file, fixed seed: each answer one word, exit 0" "$odd $(ls "$V"/fuzz | wc -l | tr -d ' ')" "0 200"
echo "      (the 200: $(printf '%s\n' $seen | sort | uniq -c | tr -s ' ' | tr '\n' ',' | sed 's/,$//'))"
usage "--owned <id> and no file" --owned 949230
usage "--owned <id that is no number> <file>" --owned 94x "$V/own28.vdf"
# offers: a table of five games; the account owns four of them by the Steam app's packageinfo.vdf. Since
# docs/plans/launcher-first-install.md (3.7) every game of the table that has no app is an offer row, whether or not
# a cache says the account owns it: what the cache changes is the state, owned where there was not-set-up.
printf '# app id\tfolder\ttitle\tguide\n949230\tcs2\tCities: Skylines II\thttps://github.com/example/1launcher/blob/main/cs2.md\n3215050\tsmr\tSurviving Mars: Relaunched\thttps://github.com/example/1launcher/blob/main/smr.md\n1111\tf\tA File Game\tfile:///etc/hosts\n2222\th\tAn Http Game\thttp://github.com/example/h\n4444\tn\tNot Owned\thttps://github.com/example/n\n' > "$T/games.tsv"
O="$T/w7o"
pso=$(prefix w7-steam); pmo=$(prefix w7-mars); pbad=$(prefix w7-bad)
mkdir -p "$pso/drive_c/Program Files (x86)/Steam/appcache" "$pbad/drive_c/Program Files (x86)/Steam/appcache"
cp "$V/own28.vdf" "$pso/drive_c/Program Files (x86)/Steam/appcache/packageinfo.vdf"
cp "$V/trunc.vdf" "$pbad/drive_c/Program Files (x86)/Steam/appcache/packageinfo.vdf"
steamapp "$O/main/s.app" S734M "$pso"; game "$O/main/mars.app" Mars 3215050 "$pmo"
steamapp "$O/bad/s.app" S734M "$pbad"; game "$O/bad/mars.app" Mars 3215050 "$pmo"
steamapp "$O/noprefix/s.app" S734M
OFFER="$(line offer 949230 owned "Cities: Skylines II" https://github.com/example/1launcher/blob/main/cs2.md)"
OFFER2="$(line offer 4444 not-set-up "Not Owned" https://github.com/example/n)"
check "offers: every ported game with no app is an offer line, after the Steam apps: owned where the cache says so, not-set-up otherwise; a set-up game, a file address and an http address give none" \
  "$(list --games "$T/games.tsv" "$O/main")" \
  "$(line game 3215050 absent Mars "$O/main/mars.app")
$(line steam - absent S734M "$O/main/s.app")
$OFFER
$OFFER2"
kinds() { cut -f1,3 | tr '\t\n' ': '; }   # each row's role and state
NOTOWN="game:absent steam:absent offer:not-set-up offer:not-set-up "
check "offers: none without --games" "$(list "$O/main" | cut -f1 | tr '\n' ' ')" "game steam "
check "offers: when the only file is not read cleanly (unknown): the two offers, neither owned" "$(list --games "$T/games.tsv" "$O/bad" | kinds)" "$NOTOWN"
check "offers: when no row has a prefix there is nothing to ask: the three games with no app, none owned" "$(list --games "$T/games.tsv" "$O/noprefix" | kinds)" "steam:unknown offer:not-set-up offer:not-set-up offer:not-set-up "
printf '#!/bin/bash\nsleep 8\necho owned\n' > "$T/slow.sh"
printf '#!/bin/bash\nexit 1\n' > "$T/fails.sh"
printf '#!/bin/bash\necho owned\nexit 1\n' > "$T/saysfails.sh"
printf '#!/bin/bash\necho owned\nkill -SEGV $$\n' > "$T/crashes.sh"
chmod +x "$T/slow.sh" "$T/fails.sh" "$T/saysfails.sh" "$T/crashes.sh"
t0=$(date +%s)
out="$(L1_OWNED_HELPER="$T/slow.sh" "$P" --list --games "$T/games.tsv" "$O/main" 2>&1)"
t1=$(date +%s)
check "offers: a helper that sleeps 8 s: the rows within 7 s, and no offer is owned" \
  "$([ $((t1 - t0)) -lt 7 ] && echo in-time || echo "after $((t1 - t0)) s") $(printf '%s\n' "$out" | kinds)" "in-time $NOTOWN"
check "offers: a helper that exits 1 without a word: no offer is owned" \
  "$(L1_OWNED_HELPER="$T/fails.sh" "$P" --list --games "$T/games.tsv" "$O/main" 2>&1 | kinds)" "$NOTOWN"
check "offers: a helper that says owned and exits 1: no offer is owned" \
  "$(L1_OWNED_HELPER="$T/saysfails.sh" "$P" --list --games "$T/games.tsv" "$O/main" 2>&1 | kinds)" "$NOTOWN"
check "offers: a helper that says owned and crashes: no offer is owned" \
  "$(L1_OWNED_HELPER="$T/crashes.sh" "$P" --list --games "$T/games.tsv" "$O/main" 2>&1 | kinds)" "$NOTOWN"
check "offers: L1_OWNED_HELPER naming no program: no offer is owned" \
  "$(L1_OWNED_HELPER="$T/none.sh" "$P" --list --games "$T/games.tsv" "$O/main" 2>&1 | kinds)" "$NOTOWN"

# --- W13: the icon carries the mark, and a small form for 16 and 32 pixels (docs/plans/launcher-window-look.md)
check "--icon-at: ink on the ring, the stems and both flags; body in the opening, between the stems and beside them; clear outside" \
  "$("$P" --icon-at 512,242 243,511 780,511 483,575 540,575 433,395 650,458 512,780 512,575 672,575 64,959 | tr '\n' ' ')" "ink ink ink ink ink ink ink body body body clear "
check "--icon-at small: ink at 512,192, which is body in the full form" "$("$P" --icon-at small 512,192):$("$P" --icon-at 512,192)" "ink:body"

# --- W14: --grid. A tile line: tile, row, column, x, y, role, selected, dim, AX role, label, help, title lines,
# the title as shown, the second line as shown, the fifteenth field, the picture it draws: icon=app, or
# icon=initials:<letters> for the placeholder (docs/plans/launcher-first-install.md, 3.10), and the sixteenth,
# tip=<the tooltip's sentence, or ->.
grid() { "$P" --grid "$@" 2>&1; }
gsize() { grid "$@" | awk -F'\t' '$1 == "size" { printf "%s by %s", $2, $3 }'; }
origins() { grid "$@" | awk -F'\t' '$1 == "tile" { printf "%s,%s ", $4, $5 }'; }
field() {   # <column> <grid arguments...>: that column of every tile line, one per line
  local c="$1"; shift
  grid "$@" | awk -F'\t' -v c="$c" '$1 == "tile" { print $c }'
}
mkgames() {   # <folder> <games> <Steam apps>
  local i
  for ((i = 1; i <= $2; i++)); do game "$1/g$(printf %02d $i).app" "Game $(printf %02d $i)" $((500 + i)); done
  for ((i = 1; i <= $3; i++)); do steamapp "$1/s$i.app" "Steam $i"; done
}
Gd="$T/w14"; mkdir -p "$Gd/none"
check "grid: an empty folder is 444 by 172, both strings, no tile" "$(gsize - "$Gd/none")|$(grid - "$Gd/none" | grep -c '^tile')|$(grid - "$Gd/none" | grep '^empty')" \
  "444 by 172|0|empty${TAB}No games are set up on this Mac yet.${TAB}https://github.com/macgameport/1launcher/blob/main/README.md"
mkgames "$Gd/1-0" 1 0; mkgames "$Gd/2-1" 2 1; mkgames "$Gd/3-1" 3 1; mkgames "$Gd/4-1" 4 1; mkgames "$Gd/5-1" 5 1; mkgames "$Gd/8-0" 8 0
mkgames "$Gd/7-1" 7 1; mkgames "$Gd/17-0" 17 0
check "grid: 1 game" "$(gsize - "$Gd/1-0") $(origins - "$Gd/1-0")" "444 by 172 162,4 "
check "grid: 2 games and Steam" "$(gsize - "$Gd/2-1") $(origins - "$Gd/2-1")" "444 by 172 24,4 152,4 300,4 "
check "grid: 3 games and Steam" "$(gsize - "$Gd/3-1") $(origins - "$Gd/3-1")" "572 by 172 24,4 152,4 280,4 428,4 "
check "grid: 4 games and Steam" "$(gsize - "$Gd/4-1") $(origins - "$Gd/4-1")" "552 by 326 24,4 152,4 280,4 408,4 24,158 "
check "grid: 5 games and Steam" "$(gsize - "$Gd/5-1") $(origins - "$Gd/5-1")" "552 by 326 24,4 152,4 280,4 408,4 24,158 172,158 "
check "grid: 8 games, two full rows" "$(gsize - "$Gd/8-0")" "552 by 326"
check "grid: 7 games and Steam, the group gap in row 2" "$(gsize - "$Gd/7-1")" "572 by 326"
check "grid: 17 games are 552 by 788, shown 600 high, the last tile at 24,620" \
  "$(gsize - "$Gd/17-0")|$(grid - "$Gd/17-0" | grep '^window')|$(origins - "$Gd/17-0" | awk '{ print $NF }')" "552 by 788|window${TAB}552${TAB}600|24,620"
check "grid: the mark: side, left edge and depth below, at 444 and at 552" \
  "$(grid - "$Gd/2-1" | grep '^mark')|$(grid - "$Gd/4-1" | grep '^mark')" "mark${TAB}333${TAB}55.5${TAB}27|mark${TAB}414${TAB}69${TAB}33"
check "grid: every tile is AXButton with no help; the group is AXGroup Games with its help; the first click activates" \
  "$(field 9 - "$Gd/5-1" | sort -u)|$(field 11 - "$Gd/5-1" | sort -u)|$(grid - "$Gd/5-1" | grep '^group')|$(grid - "$Gd/5-1" | grep '^first-click')" \
  "AXButton|-|group${TAB}AXGroup${TAB}Games${TAB}Click a game, or press Return, to start it or set it up.|first-click${TAB}activates"
check "grid: the selected tile is the last game when listed, else the first game" \
  "$(grid 503 "$Gd/5-1" | awk -F'\t' '$7 == "selected" { print $13 }')|$(grid 999 "$Gd/5-1" | awk -F'\t' '$7 == "selected" { print $13 }')" "Game 03|Game 01"
game "$O/two/mars.app" Mars 3215050 "$pmo"; game "$O/two/other.app" Other 777 "$pmo"; steamapp "$O/two/s.app" S734M "$pso"
check "grid: 2 games, Steam, 2 offers: the offers and their label at the offers block's left edge, the three groups 346 high" \
  "$(gsize --games "$T/games.tsv" - "$O/two") $(origins --games "$T/games.tsv" - "$O/two")|$(grid --games "$T/games.tsv" - "$O/two" | grep '^label')" \
  "444 by 346 24,4 152,4 300,4 98,178 226,178 |label${TAB}98${TAB}158${TAB}Not set up on this Mac"
check "grid: an offer's label ends with the guide words; it shows the short line and is dim, owned or not" \
  "$(grid --games "$T/games.tsv" - "$O/two" | awk -F'\t' '$6 == "offer" { print $10 "|" $14 "|" $8 }')" \
  "Cities: Skylines II, not set up on this Mac, opens the set-up guide in your browser|Not set up. Opens its guide.|dim
Not Owned, not set up on this Mac, opens the set-up guide in your browser|Not set up. Opens its guide.|dim"
check "grid: an absent Steam app shows the short line and is dim; its label holds the full sentence" \
  "$(grid - "$O/two" | awk -F'\t' '$6 == "steam" { print $10 "|" $14 "|" $8 }')" "S734M, Windows Steam not found. Build this app again.|Windows Steam not found|dim"
pga=$(prefix w14-absent); pgr=$(prefix w14-ready); manifest "$pgr" 949230
game "$Gd/inst/absent.app" "Not Here" 3215050 "$pga"; game "$Gd/inst/ready.app" "Here" 949230 "$pgr"
check "grid: a game not installed in Steam shows so and is dim; an installed one is not" \
  "$(grid - "$Gd/inst" | awk -F'\t' '$1 == "tile" { printf "%s|%s|%s|%s ", $13, $14, $8, $10 }')" \
  "Here|-|-|Here Not Here|Not installed in Steam|dim|Not Here, Not installed in Steam. See its set-up guide. "
game "$Gd/same/Surviving Mars Relaunched.app" "Surviving Mars: Relaunched" 3215050
game "$Gd/same/Surviving Mars Relaunched copy.app" "Surviving Mars: Relaunched" 3215051
check "grid: two apps with one title: 2 lines each, line 1 the title, and the two shown titles differ" \
  "$(field 12 - "$Gd/same" | tr '\n' ' ')|$(field 13 - "$Gd/same" | sed 's/ | .*//' | sort -u | wc -l | tr -d ' ')|$(field 13 - "$Gd/same" | sort -u | wc -l | tr -d ' ')" "2 2 |1|2"
game "$Gd/long/long.app" "Surviving Mars: Relaunched Deluxe Edition of the Red Planet" 77
endsdots() {   # <shown title>: whether its second line ends in an ellipsis (a function: bash 3.2 ends $( at a case pattern's paren)
  case "$1" in
    *" | "*…) echo ellipsis ;;
    *) echo none ;;
  esac
}
check "grid: a title that wraps to three lines shows 2, the second ending in an ellipsis" \
  "$(field 12 - "$Gd/long")|$(endsdots "$(field 13 - "$Gd/long")")" "2|ellipsis"
paint() { grid --games "$T/games.tsv" - "$O/two" | awk -F'\t' -v k="$1" '$1 == "paint" && $2 == k { $1 = ""; $2 = ""; sub(/^  /, ""); print }'; }
atleast() { awk -v v="$1" -v m="$2" 'BEGIN { exit !(v != "-" && v + 0 >= m) }' && echo ok || echo "$1"; }
check "grid: paint: the pill is #0059D1 at 6.27; title, second line and label at least 4.5" \
  "$(paint pill)|$(atleast "$(paint title)" 4.5)|$(atleast "$(paint second)" 4.5)|$(atleast "$(paint label)" 4.5)" "#0059D1 6.27|ok|ok|ok"
check "grid: paint: the outline at least 4.5 on the background and 3 on the plate" \
  "$(atleast "$(paint outline | cut -d' ' -f1)" 4.5)|$(atleast "$(paint outline | cut -d' ' -f2)" 3)" "ok|ok"

# --- W15: --act. A step's line: the step, what it did, then focus and offset.
act() { "$P" --act "$@" 2>&1 | awk -F'\t' '{ o = ""; for (i = 2; i <= NF && $i != "focus"; i++) o = o (o == "" ? "" : " ") $i; print o }' | paste -sd'|' -; }
focus() { "$P" --act "$@" 2>&1 | awk -F'\t' '{ for (i = 1; i < NF; i++) if ($i == "focus") print $(i + 1) }' | paste -sd' ' -; }
offset() { "$P" --act "$@" 2>&1 | awk -F'\t' '{ print $NF }' | paste -sd' ' -; }
check "act: right moves on and stays at the last tile; left stays at the first" "$(act right,right,right,right,left,left,left,left - "$Gd/3-1")" \
  "selected Game 02|selected Game 03|selected Steam 1|selected Steam 1|selected Game 03|selected Game 02|selected Game 01|selected Game 01"
check "act: right goes from the end of row 1 to the start of row 2" "$(act right,right,right,right - "$Gd/5-1")" "selected Game 02|selected Game 03|selected Game 04|selected Game 05"
check "act: down goes to the nearest tile of the next row, Steam and not the fifth game, and stays on the last row; up the reverse" \
  "$(act right,right,right,down,down,up,up - "$Gd/5-1")" \
  "selected Game 02|selected Game 03|selected Game 04|selected Steam 1|selected Steam 1|selected Game 02|selected Game 02"
check "act: down goes into the offers row, a start there gives its address, and up goes to the nearest tile above" \
  "$(act down,return,up --games "$T/games.tsv" - "$O/two")" "selected Cities: Skylines II|guide https://github.com/example/1launcher/blob/main/cs2.md|selected Other"
check "act: return, enter and space start the selection; escape quits" "$(act right,return,enter,space,escape - "$Gd/3-1")" \
  "selected Game 02|start $Gd/3-1/g02.app|start $Gd/3-1/g02.app|start $Gd/3-1/g02.app|quit"
check "act: under a sheet, escape ends it, and space and return pass to it" "$(act sheet:escape,sheet:space,sheet:return - "$Gd/3-1")" "end-sheet|pass|pass"
check "act: press and release on one tile start it, and it is selected after the press" "$(act press:160:40,release:170:100 - "$Gd/3-1")" "selected Game 02|start $Gd/3-1/g02.app"
check "act: press on one tile and release on another, or in a gap: nothing" "$(act press:160:40,release:30:40,press:160:40,release:146:40 - "$Gd/3-1")" "selected Game 02|nothing|selected Game 02|nothing"
check "act: a second click starts nothing" "$(act press:160:40,release2:160:40 - "$Gd/3-1")" "selected Game 02|nothing"
check "act: a reload between press and release starts nothing" "$(act press:160:40,reload,release:160:40 - "$Gd/3-1")" "selected Game 02|selected Game 02|nothing"
check "act: press and release between two tiles, and in the margin: nothing" "$(act press:146:40,release:146:40,press:10:10,release:10:10 - "$Gd/3-1")" "nothing|nothing|nothing|nothing"
check "act: while blocked, a click, return, right and the press action do nothing; unblocked they act" \
  "$(act block,press:160:40,release:160:40,return,right,axpress:1,unblock,right,return - "$Gd/3-1")" \
  "selected Game 01|nothing|nothing|nothing|nothing|nothing|selected Game 01|selected Game 02|start $Gd/3-1/g02.app"
check "act: axpress:2 starts tile 2" "$(act axpress:2 - "$Gd/3-1")" "start $Gd/3-1/g02.app"
check "act: axfocus:3 selects tile 3, and after every move focus names the selected tile" \
  "$(act axfocus:3 - "$Gd/3-1")|$(focus right,axfocus:3,left,left,down - "$Gd/5-1")" "selected Game 03|2 3 2 1 5"
check "act: a reload keeps the selection on the same app" "$(act right,reload - "$Gd/3-1")" "selected Game 02|selected Game 02"
check "act: with 17 games the grid scrolls to the selected tile and back" "$(offset down,down,down,down,up,up,up,up - "$Gd/17-0")" "0 0 34 188 188 188 154 0"

# --- W16: --svg
REPOROOT="$HERE/.."
"$P" --svg "$T/mark.svg"
check "svg: well formed, equal to docs/images/14unch3r.svg, the path of 2.8, and no text, image, script or link" \
  "$(xmllint --noout "$T/mark.svg" > /dev/null 2>&1; echo $?):$(cmp -s "$T/mark.svg" "$REPOROOT/docs/images/14unch3r.svg" && echo same):$(grep -cF 'd="M654.44 739.96A268.80 268.80 0 1 0 369.56 739.96M384.00 444.80L483.20 345.60L483.20 780.80M540.80 780.80L540.80 345.60L649.60 457.60L540.80 483.20"' "$T/mark.svg"):$(grep -c '<text\|<image\|<script\|href' "$T/mark.svg")" "0:same:1:0"
check "svg: README.md names the file once" "$(grep -c 'docs/images/14unch3r.svg' "$REPOROOT/README.md")" 1

# --- the picture behind the icons in the disk image's window (docs/plans/signed-app.md, 3.7), for common/sign-launcher.sh
pixels() {   # <tiff> <x,y>...: the size, then red, green and blue at each place from the top left, for its larger form
  local f="$1"; shift
  tiffutil -extract 1 "$f" -out "$T/one.tiff" > /dev/null 2>&1; sips -s format bmp "$T/one.tiff" --out "$T/one.bmp" > /dev/null 2>&1
  python3 -I - "$T/one.bmp" "$@" << 'PY'
import struct, sys
b = open(sys.argv[1], "rb").read(); start = struct.unpack_from("<I", b, 10)[0]; w, h, _, bits = struct.unpack_from("<iiHH", b, 18)
row = (w * bits // 8 + 3) & ~3; print("%dx%d" % (w, abs(h)))
for a in sys.argv[2:]:
    x, y = map(int, a.split(",")); o = start + (y if h < 0 else h - 1 - y) * row + x * bits // 8; print(*b[o:o + 3][::-1])
PY
}
PICTURE="$("$P" --image-background "$T/window.tiff" 2>&1); $?"
check "image-background: its six measures, and the picture at one and at two pixels to a point" \
  "$PICTURE|$(tiffutil -info "$T/window.tiff" 2> /dev/null | sed -n 's/.*Image Width: \([0-9]*\) Image Length: \([0-9]*\).*/\1x\2/p' | tr '\n' ' ')" "660 410 144 170 490 220; 0|660x410 1320x820 "
check "image-background: a plate under each name, light enough for Finder's black; dark beside it; the arrow is white" \
  "$(pixels "$T/window.tiff" 340,624 980,624 340,740 700,440 | awk 'NR == 1 { print; next } { print ($1 > 200 && $2 > 200 && $3 > 200) ? "light" : ($1 < 90 && $2 < 90 && $3 < 110) ? "dark" : "between" }' | tr '\n' ' ')" "1320x820 light light dark light "
check "image-background: a place that cannot be written to: exit 1, and said" "$("$P" --image-background "$T/none/x.tiff" 2>&1; echo $?)" "launcher-window: the picture could not be drawn or written
1"

# --- W17: --alias
A="$T/w17"; mkdir -p "$A/apps/Fix.app/Contents" "$A/apps/Other.app/Contents" "$A/desk" "$A/moved"
al() { local o; o="$("$P" --alias "$@" 2>&1)"; printf '%s:%s' "$o" $?; }
sig() { stat -f '%i' "$1" 2>/dev/null; shasum < "$1" 2>/dev/null | cut -c1-12; }
check "alias: none for an empty path" "$(al "$A/apps/Fix.app" "$A/desk/14")" "none:0"
check "alias: make prints made" "$(al "$A/apps/Fix.app" "$A/desk/14" make)" "made:0"
check "  ...the file is an alias by file, and reads have" "$(file -b "$A/desk/14" | grep -c -i 'alias'):$(al "$A/apps/Fix.app" "$A/desk/14")" "1:have:0"
before="$(sig "$A/desk/14")"
check "  ...make again prints have, bytes and inode unchanged" "$(al "$A/apps/Fix.app" "$A/desk/14" make)$([ "$(sig "$A/desk/14")" = "$before" ] && echo :same)" "have:0:same"
echo plain > "$A/desk/plain"; mkdir "$A/desk/folder"; ln -s "$A/apps/Fix.app" "$A/desk/link"; ln -s "$A/nowhere" "$A/desk/dangling"
"$P" --alias "$A/apps/Other.app" "$A/desk/toother" make > /dev/null
for x in plain folder link dangling toother; do
  before="$(ls -lTd "$A/desk/$x"; [ -f "$A/desk/$x" ] && sig "$A/desk/$x")"
  check "alias: other, and untouched under make: $x" "$(al "$A/apps/Fix.app" "$A/desk/$x")$(al "$A/apps/Fix.app" "$A/desk/$x" make)$([ "$(ls -lTd "$A/desk/$x"; [ -f "$A/desk/$x" ] && sig "$A/desk/$x")" = "$before" ] && echo same)" "other:0other:0same"
done
mv "$A/apps/Fix.app" "$A/moved/Fix.app"
check "alias: after the app is moved it reads have for the new path" "$(al "$A/moved/Fix.app" "$A/desk/14")" "have:0"
out="$(al "$A/apps/Gone.app" "$A/desk/new" make)"
check "alias: a target that does not exist: failed, exit 1, nothing written" "$(printf '%s' "$out" | cut -f1):${out##*:}:$([ -e "$A/desk/new" ] && echo there)" "failed:1:"
out="$(al "$A/moved/Fix.app" "$A/nofolder/14" make)"
check "alias: a folder that does not exist: failed, exit 1" "$(printf '%s' "$out" | cut -f1):${out##*:}" "failed:1"

# --- W9: --start, around fixture apps; last, since it needs a session that can start apps
W="$T/w9"
fixture() {   # <app> <file it appends to>: an LSUIElement app whose shim appends its process number and sleeps
  mkdir -p "$1/Contents/MacOS"
  plist "$1" "$(k CFBundleExecutable "$(s fix)")$(k CFBundleIdentifier "$(s "local.launcher-window-test.$RANDOM$RANDOM")")$(k CFBundlePackageType "$(s APPL)")$(k LSUIElement '<true/>')"
  printf '#!/bin/bash\necho $$ >> %q\nexec sleep 30\n' "$2" > "$1/Contents/MacOS/fix"
  chmod +x "$1/Contents/MacOS/fix"
  STARTED="$STARTED $2"
  APPS="$APPS
$(cd "$(dirname "$1")" && pwd -P)/${1##*/}"
}
count() { [ -f "$1" ] && wc -l < "$1" | tr -d ' ' || echo 0; }
waitfor() { local i; for i in $(seq 1 50); do [ "$(count "$1")" -ge "$2" ] && return 0; sleep 0.2; done; return 1; }
fixture "$W/FixA.app" "$W/a.pids"
out="$("$P" --start "$W/FixA.app" 2>&1)"; rc=$?
if [ "$out $rc" != "started 0" ] || ! waitfor "$W/a.pids" 1; then
  echo "REFUSED: open could not start a fixture app here (got '$out', exit $rc); W9 needs a logged-in session"; exit 2
fi
check "--start: started, exit 0, and the app's number there within 10 s" "$out $rc $(count "$W/a.pids")" "started 0 1"
first=$(head -1 "$W/a.pids")
check "the fixture is alive before a plain start" "$(kill -0 "$first" 2>/dev/null && echo alive)" alive
out="$("$P" --start "$W/FixA.app" 2>&1)"; rc=$?
sleep 5
check "--start of an app still alive: started, and no second copy" "$out $rc $(count "$W/a.pids")" "started 0 1"
check "the fixture is alive before a start with new" "$(kill -0 "$first" 2>/dev/null && echo alive)" alive
out="$("$P" --start "$W/FixA.app" new 2>&1)"; rc=$?
waitfor "$W/a.pids" 2
check "--start with new: a second copy" "$out $rc $(count "$W/a.pids")" "started 0 2"
mkdir -p "$W/Empty.app/Contents"
plist "$W/Empty.app" "$(k CFBundleExecutable "$(s fix)")$(k CFBundleIdentifier "$(s "local.launcher-window-test.$RANDOM$RANDOM")")$(k CFBundlePackageType "$(s APPL)")$(k LSUIElement '<true/>')"
APPS="$APPS
$(cd "$W" && pwd -P)/Empty.app"
out="$("$P" --start "$W/Empty.app" 2>&1)"; rc=$?
check "--start of a bundle with no executable: failed, a sentence, exit 1" \
  "$(printf '%s' "$out" | cut -f1) $rc $([ -n "$(printf '%s' "$out" | cut -s -f2)" ] && echo said)" "failed 1 said"
fixture "$W/a b;c/FixC.app" "$W/c.pids"
out="$("$P" --start "$W/a b;c/FixC.app" 2>&1)"; rc=$?
waitfor "$W/c.pids" 1
check "--start: the path is one argument (a folder named with a space and a ;)" "$out $rc $(count "$W/c.pids")" "started 0 1"
for f in $STARTED; do [ -f "$f" ] && for p in $(cat "$f"); do kill "$p" 2>/dev/null; done; done

# --- WT6, WT6b (docs/plans/wrapper-names.md, 3.1 and 3.9): a wrapper is never a row; a renamed one is found again
wrap() {   # <app> <game-wrapper|steam-wrapper> [<app id>]: a marked Wine wrapper with a prefix, as setup leaves one
  mkdir -p "$1/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steamapps"
  plist "$1" "$(k L1Role "$(s "$2")")${3:+$(k L1SteamAppID "$(n "$3")")}$(k CFBundleName "$(s 'Steambuild Metal')")"
}
F="$T/wt6"
game "$F/Cities.app" Cities 949230; steamapp "$F/S734M.app" S734M
wrap "$F/wrapper-949230.app" game-wrapper 949230; wrap "$F/wrapper-0.app" steam-wrapper; wrap "$F/wrapper-3215050.app" game-wrapper 3215050
check "WT6 marked wrappers of both roles are not rows: the game app and the Steam app only" "$(list "$F" | cut -f1,4 | tr '\t\n' ': ')" "game:Cities steam:S734M "
F="$T/wt6b"; G="$F/wrapper-949230.app/Contents/SharedSupport/prefix"
wrap "$F/wrapper-949230.app" game-wrapper 949230; manifest "$G" 949230
game "$F/Cities.app" Cities 949230 "$F/gone.app/Contents/SharedSupport/prefix"
wrap "$F/wrapper-0.app" steam-wrapper; steamexe "$F/wrapper-0.app/Contents/SharedSupport/prefix"
steamapp "$F/S734M.app" S734M "$F/old-store.app/Contents/SharedSupport/prefix"
check "WT6b a game app whose L1Prefix is gone, one marked wrapper of its id beside it: ready" "$(list "$F" | cut -f1,3 | tr '\t\n' ': ')" "game:ready steam:ready "
wrap "$F/second.app" game-wrapper 949230; manifest "$F/second.app/Contents/SharedSupport/prefix" 949230
check "WT6b ...with two marked alike: absent, as today" "$(list "$F" | grep '^game' | cut -f3)" absent
F="$T/wt6c"; wrap "$F/wrapper-949230.app" game-wrapper 949230; manifest "$F/wrapper-949230.app/Contents/SharedSupport/prefix" 949230
game "$F/Cities.app" Cities 949230 "$(prefix wt6c-real)"
check "WT6b ...a prefix that exists is used as it is, whatever is beside it" "$(list "$F" | grep '^game' | cut -f3)" absent

# --- UT8 (docs/plans/built-in-update.md, 3.5): the update parts. The tool is a stub updates.sh in a scratch
# folder: it writes one line per call to args.log, its arguments in brackets and then L1_UPDATE_DIR as it got it,
# and answers from the files beside it: out (no argument), out.notes (--notes), out.open (--open), out.other
# (anything else, which no text mode asks). Nothing here reaches a network, Terminal or the real update folder.
U="$T/ut8"
tool() {   # <name> [<state line>] [<notes>] [<answer to --open>]: makes the stub's folder and prints its path
  local d="$U/$1"
  mkdir -p "$d"
  cat > "$d/updates.sh" <<'STUB'
#!/bin/bash
d="${0%/*}"
printf '[%s] %s\n' "$*" "${L1_UPDATE_DIR:-unset}" >> "$d/args.log"
case "${1:-}" in
  '') f=out ;;
  --notes) f=out.notes ;;
  --open) f=out.open ;;
  *) f=out.other ;;
esac
[ -f "$d/$f" ] && cat "$d/$f"
exit 0
STUB
  [ -n "${2:-}" ] && printf '%s\n' "$2" > "$d/out"
  [ -n "${3:-}" ] && printf '%s\n' "$3" > "$d/out.notes"
  [ -n "${4:-}" ] && printf '%s\n' "$4" > "$d/out.open"
  printf '%s' "$d"
}
calls() { [ -f "$1/args.log" ] && paste -sd'|' "$1/args.log" || echo none; }
FOOT="1launcher v0.4.0 is out. Click to see what changed."
RDY=$(tool ready "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-" "v0.4.0 (2026-12-01)

- One thing.
- Another.")
plainout="$(grid - "$Gd/1-0")"; out="$(grid --update-dir "$RDY" - "$Gd/1-0")"
check "UT8 the first call of the tool has no argument, and L1_UPDATE_DIR is the folder in use" "$(calls "$RDY")" "[] $RDY"
ft() { printf '%s\n' "$out" | awk -F'\t' -v c="$1" '$1 == "foot" { print $c }'; }
check "UT8 ready: --grid holds one foot line with the plan's text, after the tile lines" \
  "$(printf '%s\n' "$out" | grep -c '^foot')|$(ft 6)|$(printf '%s\n' "$out" | awk -F'\t' '$1 == "tile" { t = NR } $1 == "foot" { f = NR } END { print (f == t + 1) ? "after" : "elsewhere" }')" "1|$FOOT|after"
check "UT8 ...the grid is 24 points higher, and the window with it" \
  "$(printf '%s\n' "$plainout" | sed -n '1,2p' | tr '\t\n' ' |')$(printf '%s\n' "$out" | sed -n '1,2p' | tr '\t\n' ' |')" "size 444 172|window 444 172|size 444 196|window 444 196|"
check "UT8 ...the line is 8 below the last row and 16 high, and its middle is the grid's within 1 point" \
  "$(ft 3) $(ft 5) $(awk -v x="$(ft 2)" -v w="$(ft 4)" 'BEGIN { d = x + w / 2 - 222; print (d <= 1 && d >= -1) ? "centred" : "off by " d }')" "158 16 centred"
check "UT8 ...it is a button for VoiceOver, with the plan's label" "$(ft 7)|$(ft 8)" "AXButton|1launcher v0.4.0 is out, shows what changed"
check "UT8 ...the tiles, the row selected at open, the group and the mark are as without the tool" \
  "$(printf '%s\n' "$out" | grep '^tile\|^group\|^first-click\|^mark')" "$(printf '%s\n' "$plainout" | grep '^tile\|^group\|^first-click\|^mark')"
plabel() { awk -F'\t' '$1 == "paint" && $2 == "label" { print $3 }'; }
check "UT8 ...paint label, which is this line alone here, is at least 4.5 (and - without the line)" \
  "$(atleast "$(printf '%s\n' "$out" | plabel)" 4.5)|$(printf '%s\n' "$plainout" | plabel)" "ok|-"
out="$(grid --games "$T/games.tsv" --update-dir "$RDY" - "$O/two")"
check "UT8 with an offer row the line is under it, and the grid is 444 by 370" "$(printf '%s\n' "$out" | awk -F'\t' '$1 == "size" { printf "%s by %s", $2, $3 }') $(ft 3) $(ft 6)" "444 by 370 332 $FOOT"
check "UT8 ...paint label, over both labels, is at least 4.5" "$(atleast "$(printf '%s\n' "$out" | plabel)" 4.5)" ok
# the click: in the system font the foot line of $Gd/1-0 is at 83,158 and 278 by 16; the points are taken from the line
out="$(grid --update-dir "$RDY" - "$Gd/1-0")"
fx=$(awk -v x="$(ft 2)" -v w="$(ft 4)" 'BEGIN { print x + w / 2 }'); fy=$(awk -v y="$(ft 3)" -v h="$(ft 5)" 'BEGIN { print y + h / 2 }')
fl=$(ft 2); ftop=$(ft 3)
: > "$RDY/args.log"; : > "$T/ut8.acts"
uact() { act "$@" | tee -a "$T/ut8.acts"; }
check "UT8 act: foot prints sheet update" "$(uact foot --update-dir "$RDY" - "$Gd/1-0")" "sheet update"
check "UT8 ...and the tool was called once, with no argument: not with --open" "$(calls "$RDY")" "[] $RDY"
check "UT8 act: a press on the line arms it, and a release there with one click opens the sheet" \
  "$(uact "press:$fx:$fy,release:$fx:$fy" --update-dir "$RDY" - "$Gd/1-0")" "armed foot|sheet update"
check "UT8 act: the hit area is the text's rectangle grown by 6 at the sides and 4 above and below" \
  "$(uact "press:$((fl - 5)):$((ftop - 3)),press:$((fl - 7)):$fy,press:$fx:$((ftop - 5)),press:$fx:$((ftop + 19)),press:$fx:$((ftop + 21))" --update-dir "$RDY" - "$Gd/1-0")" \
  "armed foot|nothing|nothing|armed foot|nothing"
check "UT8 act: a press on the line and a release on a tile, and the reverse: nothing" \
  "$(uact "press:$fx:$fy,release:200:40,press:200:40,release:$fx:$fy" --update-dir "$RDY" - "$Gd/1-0")" "armed foot|nothing|selected Game 01|nothing"
check "UT8 act: after a release elsewhere a release on the line does nothing; nor does a second click" \
  "$(uact "press:$fx:$fy,release:10:10,release:$fx:$fy,press:$fx:$fy,release2:$fx:$fy" --update-dir "$RDY" - "$Gd/1-0")" "armed foot|nothing|nothing|armed foot|nothing"
check "UT8 act: a reload between press and release: nothing" "$(uact "press:$fx:$fy,reload,release:$fx:$fy" --update-dir "$RDY" - "$Gd/1-0")" "armed foot|selected Game 01|nothing"
check "UT8 act: while blocked, the click and the press action do nothing; unblocked, axpress:foot opens the sheet" \
  "$(uact "block,foot,press:$fx:$fy,release:$fx:$fy,axpress:foot,unblock,axpress:foot" --update-dir "$RDY" - "$Gd/1-0")" \
  "selected Game 01|nothing|nothing|nothing|nothing|selected Game 01|sheet update"
check "UT8 act: with no foot line, foot and axpress:foot and a click where it would be: nothing" \
  "$(uact "foot,axpress:foot,press:$fx:$fy,release:$fx:$fy" - "$Gd/1-0")" "nothing|nothing|nothing|nothing"
check "UT8 act: the line is not in the arrows' order: down and right stay on the one game" "$(uact down,right --update-dir "$RDY" - "$Gd/1-0")" "selected Game 01|selected Game 01"
check "UT8 act: none of those steps on the line printed start" "$(grep -c start "$T/ut8.acts")" 0
check "UT8 act: under the sheet, Escape ends it and Return passes to it; with the line shown, Return still starts the game" \
  "$(act foot,sheet:escape,sheet:return,return --update-dir "$RDY" - "$Gd/1-0")" "sheet update|end-sheet|pass|start $Gd/1-0/g01.app"
# 17 games: the last row's tile is at y 620, so the line is at 774 and ends at 790, past what 600 points show
out="$(grid --update-dir "$RDY" - "$Gd/17-0")"
check "UT8 17 games: the grid is 552 by 812, shown 600 high, the line at 774" "$(printf '%s\n' "$out" | sed -n '1,2p' | tr '\t\n' ' |')$(ft 3)" "size 552 812|window 552 600|774"
last=$(offset down,down,down,down --update-dir "$RDY" - "$Gd/17-0" | awk '{ print $NF }')
check "UT8 ...with the last row selected the line's rectangle ends inside the shown part (offset 212)" \
  "$last $([ $(( $(ft 3) + $(ft 5) )) -le $((last + 600)) ] && echo shown || echo cut)" "212 shown"
check "UT8 ...and the rows above scroll as without the line" "$(offset down,down,down,up,up,up --update-dir "$RDY" - "$Gd/17-0")" "0 0 34 34 34 0"

# the sheet
sheet() { "$P" --update-sheet --update-dir "$@" 2>&1; }
: > "$RDY/args.log"
check "UT8 sheet: message, text with the installed version, the buttons Not Now then Update, and the notes line by line" "$(sheet "$RDY" "$Gd/1-0")" \
"message${TAB}1launcher v0.4.0 is out.
text${TAB}This Mac has v0.3.0. Update opens Terminal and runs the installer again for 14unch3r and each game set up here. It may ask you a question there.
button${TAB}Not Now
button${TAB}Update
note${TAB}v0.4.0 (2026-12-01)
note${TAB}
note${TAB}- One thing.
note${TAB}- Another."
check "UT8 ...the tool was asked for the state and then for --notes, and nothing else" "$(calls "$RDY")" "[] $RDY|[--notes] $RDY"
NOV=$(tool nov "ready${TAB}-${TAB}v0.4.0${TAB}-")
check "UT8 sheet: with - as the installed version the first sentence is absent; with no notes, the one line with the address" \
  "$(sheet "$NOV" "$Gd/1-0" | grep '^text\|^note')" \
"text${TAB}Update opens Terminal and runs the installer again for 14unch3r and each game set up here. It may ask you a question there.
note${TAB}What changed: https://github.com/macgameport/1launcher/blob/release/CHANGELOG.md"
sleep 300 & LIVE8=$!; disown; KEEP="$KEEP $LIVE8"
pz=$(prefix ut8-zulu); pa=$(prefix ut8-alpha); pq=$(prefix ut8-quiet)
ln -s "$LIVE8" "$pz/.launcher.lock"; ln -s "$LIVE8" "$pa/.launcher.lock"
game "$U/busy/z.app" Alpha 11 "$pa"; game "$U/busy/a.app" Zulu 12 "$pz"; game "$U/busy/q.app" Quiet 13 "$pq"
check "UT8 sheet: with a game in use, the other sheet: it names the first busy row of the list, one button, no notes" "$(sheet "$RDY" "$U/busy")" \
"message${TAB}Quit Alpha first.
text${TAB}The update leaves a running game as it is. Quit it, then update.
button${TAB}OK"
CUR=$(tool current "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-")
check "UT8 sheet: none when the state is not ready, with a game in use too; --notes is not asked" "$(sheet "$CUR" "$Gd/1-0")|$(sheet "$CUR" "$U/busy")|$(calls "$CUR")" "none|none|[] $CUR|[] $CUR"

# --update-open: the one call of --open, and what its answer does
uopen() { "$P" --update-open --update-dir "$1" 2>&1; }
NOANSWER="failure${TAB}The update did not open.${TAB}The update tool did not answer."
OPN=$(tool opened "" "" opened)
check "UT8 open: opened gives quit, and the tool was run with exactly --open" "$(uopen "$OPN")|$(calls "$OPN")" "quit|[--open] $OPN"
FLD=$(tool failed "" "" "failed${TAB}No update is waiting.")
check "UT8 open: failed and a sentence gives the message and that sentence" "$(uopen "$FLD")" "failure${TAB}The update did not open.${TAB}No update is waiting."
SIL=$(tool silent)
check "UT8 open: no answer gives The update tool did not answer." "$(uopen "$SIL")" "$NOANSWER"
EX1=$(tool exits1 "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-" "" opened); sed -i '' 's/^exit 0$/exit 1/' "$EX1/updates.sh"
grep -q '^exit 1$' "$EX1/updates.sh" || { echo "REFUSED: the stub that exits 1 was not made"; exit 2; }
check "UT8 open: a tool that says opened and exits 1, a word that is neither, and a folder with no tool: the same" \
  "$(uopen "$EX1")|$(uopen "$(tool odd "" "" "started")")|$(uopen "$U/absent")" "$NOANSWER|$NOANSWER|$NOANSWER"

# --update-answer: which button runs the update
check "UT8 answer: second gives open; first and escape give nothing" "$("$P" --update-answer second)|$("$P" --update-answer first)|$("$P" --update-answer escape)" "open|nothing|nothing"

# --update-menu: the seven rows of the plan's table, in its order
umenu() { "$P" --update-menu --update-dir "$1" "$2" 2>&1; }
UNREAD="alert${TAB}The list of versions could not be read from GitHub.${TAB}Check the network and try again later."
check "UT8 menu row 1: off" "$(umenu "$(tool off "off${TAB}-${TAB}-${TAB}-")" skipped)" "alert${TAB}Checking for updates is switched off on this Mac.${TAB}The install guide says how to switch it on."
check "UT8 menu row 2: none" "$(umenu "$(tool none "none${TAB}-${TAB}v0.4.0${TAB}-")" skipped)" \
  "alert${TAB}This Mac is not yet set up for updates.${TAB}Paste each game's installer line once more. After that, 14unch3r says when a new version is out."
check "UT8 menu row 3: manual, from a checkout" "$(umenu "$(tool checkout "manual${TAB}v0.3.0${TAB}-${TAB}checkout")" skipped)" \
  "alert${TAB}No update is offered on this Mac.${TAB}14unch3r or a game here was set up from a checkout. Update with git pull, then run install.sh launcher and each game's setup."
check "UT8 menu row 4: manual, any other line" "$(umenu "$(tool named "manual${TAB}v0.2.0${TAB}v0.4.0${TAB}v0.2.0")" skipped)" \
  "alert${TAB}No update is offered on this Mac.${TAB}14unch3r or a game here was set up from a named version. Paste the installer line from the guide again to follow new versions."
check "UT8 menu row 5: ready gives the sheet, after a failed fetch too" "$(umenu "$RDY" fetched)|$(umenu "$RDY" failed)" "sheet|sheet"
UNK=$(tool unknown "unknown${TAB}v0.4.0${TAB}-${TAB}-")
check "UT8 menu row 6: current with a failed fetch; unknown; no answer to the refresh; an answer that is no state" \
  "$(umenu "$CUR" failed)|$(umenu "$UNK" fetched)|$(umenu "$CUR" -)|$(umenu "$(tool seventh "later${TAB}v0.3.0${TAB}v0.4.0${TAB}-")" fetched)" "$UNREAD|$UNREAD|$UNREAD|$UNREAD"
NEWEST="alert${TAB}1launcher v0.4.0 is the newest version.${TAB}A game set up before updates were recorded is not counted until its line is pasted once."
check "UT8 menu row 7: current, fetched or skipped" "$(umenu "$CUR" fetched)|$(umenu "$CUR" skipped)" "$NEWEST|$NEWEST"

# no foot line, and the list as without the tool: every other state, and every answer that is not usable
same() { check "UT8 no foot line, the list as without the tool: $1" "$(grid --update-dir "$2" - "$Gd/1-0")" "$plainout"; }
same "off" "$U/off"; same "none" "$U/none"; same "manual" "$U/checkout"; same "unknown" "$UNK"; same "current" "$CUR"
same "a seventh word" "$U/seventh"
same "an offered text that is not a version (v0.04.0)" "$(tool lead0 "ready${TAB}v0.3.0${TAB}v0.04.0${TAB}-")"
same "an offered text with a word after the version" "$(tool word "ready${TAB}v0.3.0${TAB}v0.4.0 now${TAB}-")"
same "ready with - on offer" "$(tool dash "ready${TAB}v0.3.0${TAB}-${TAB}-")"
same "an installed text that is not a version" "$(tool inst "ready${TAB}soon${TAB}v0.4.0${TAB}-")"
same "a tool that answers ready and exits 1" "$EX1"
same "a tool that says nothing" "$SIL"
same "a folder with no tool" "$U/absent"
LNK="$U/link"; mkdir -p "$LNK"; ln -s "$RDY/updates.sh" "$LNK/updates.sh"; cp "$RDY/out" "$LNK/out"
same "a tool that is a link" "$LNK"
check "UT8 no foot line, the list as without the tool: a relative --update-dir" "$(cd "$U" && "$P" --grid --update-dir ready - "$Gd/1-0" 2>&1)" "$plainout"
SLOW=$(tool slow "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-"); sed -i '' 's/^d="\${0%\/\*}"$/sleep 8; &/' "$SLOW/updates.sh"
grep -q '^sleep 8; d=' "$SLOW/updates.sh" || { echo "REFUSED: the slow stub was not made"; exit 2; }
t0=$(date +%s); out="$(grid --update-dir "$SLOW" - "$Gd/1-0")"; t1=$(date +%s)
check "UT8 a tool that hangs past the 5 s limit: the list within 7 s, as without the tool" \
  "$([ $((t1 - t0)) -lt 7 ] && echo in-time || echo "after $((t1 - t0)) s") $([ "$out" = "$plainout" ] && echo same || echo differs)" "in-time same"
check "UT8 only the first line counts, and fields past the fifth are ignored" \
  "$(grid --update-dir "$(tool more "ready${TAB}v0.3.0${TAB}v0.10.12${TAB}-${TAB}fetched${TAB}later
off${TAB}-${TAB}-${TAB}-")" - "$Gd/1-0" | awk -F'\t' '$1 == "foot" { print $6 }')" "1launcher v0.10.12 is out. Click to see what changed."
check "UT8 with no tile there is no foot line, and the size is as today" "$(grid --update-dir "$RDY" - "$Gd/none")" "$(grid - "$Gd/none")"
usage "--grid --update-dir with no value" --grid --update-dir
usage "--act <steps> --games <tsv> --update-dir with no value" --act foot --games "$T/games.tsv" --update-dir
usage "--update-sheet with no --update-dir" --update-sheet "$Gd/1-0"
usage "--update-sheet --update-dir <dir> and no folder" --update-sheet --update-dir "$RDY"
usage "--update-menu with a word that is no fetch word" --update-menu --update-dir "$RDY" sometimes
usage "--update-open --update-dir <dir> <folder>" --update-open --update-dir "$RDY" "$Gd/1-0"
usage "--update-answer fourth" --update-answer fourth
usage "--update-answer with no such offer" --update-answer second other
usage "--update-tool <folder>" --update-tool "$Gd/1-0"

# --update-tool: where the tool is found (the key L1UpdateDir is read in common/test-make-launcher-app.sh)
utool() { "$P" --update-tool "$@" 2>&1; }
check "UT8 tool: an absolute folder with a regular updates.sh gives its path" "$(utool --update-dir "$RDY")" "$RDY/updates.sh"
mkdir -p "$U/dir/updates.sh"
check "UT8 tool: a relative folder, a link, a folder with none, and a folder named updates.sh give -" \
  "$(cd "$U" && utool --update-dir ready)|$(utool --update-dir "$LNK")|$(utool --update-dir "$U/absent")|$(utool --update-dir "$U/dir")" "-|-|-|-"
check "UT8 tool: outside an app and with no --update-dir: -" "$(utool)" "-"

check "UT8 no text mode asked the tool to --refresh" "$(cat "$U"/*/args.log | grep -c -- '--refresh')" 0

# --- LFT6, the cases of LF5a (docs/plans/launcher-first-install.md, 3.7): every game of the table is a row, from
# files alone. A click on one opens its guide, with today's words, and needs no tool; the sheets come with LF5b.
L="$T/lf5a"; mkdir -p "$L/none" "$L/begun" "$L/twins" "$L/steamonly"
printf '949230\tcs2\tCities: Skylines II\thttps://github.com/example/cs2\n3215050\tsmr\tSurviving Mars: Relaunched\thttps://github.com/example/smr\n777\twr\tWorkers & Resources: Soviet Republic\thttps://github.com/example/wr\n' > "$L/three.tsv"
check "LFT6 --list --games with no app at all: one offer row per game of the table, each not-set-up, by title" \
  "$(list --games "$L/three.tsv" "$L/none" | cut -f1-4 | tr '\t\n' ': ')" \
  "offer:949230:not-set-up:Cities: Skylines II offer:3215050:not-set-up:Surviving Mars: Relaunched offer:777:not-set-up:Workers & Resources: Soviet Republic "
check "LFT6 ...an offer's path is the game's guide address, and without --games there is no row" \
  "$(list --games "$L/three.tsv" "$L/none" | cut -f5 | tr '\n' ' ')|$(list "$L/none")" "https://github.com/example/cs2 https://github.com/example/smr https://github.com/example/wr |"
wrap "$L/begun/wrapper-3215050.app" game-wrapper 3215050; wrap "$L/begun/wrapper-0.app" steam-wrapper
check "LFT6 one wrapper marked for a game and no app: that game is begun, the others not-set-up; a Steam wrapper begins nothing" \
  "$(list --games "$L/three.tsv" "$L/begun" | cut -f2,3 | tr '\t\n' ': ')" "949230:not-set-up 3215050:begun 777:not-set-up "
wrap "$L/twins/a.app" game-wrapper 3215050; wrap "$L/twins/b.app" game-wrapper 3215050
check "LFT6 two wrappers marked alike: not-set-up" "$(list --games "$L/three.tsv" "$L/twins" | cut -f2,3 | tr '\t\n' ': ')" "949230:not-set-up 3215050:not-set-up 777:not-set-up "
check "LFT6 the one wrapper reached through two folders, and by two spellings of one folder, is one: begun" \
  "$(mkdir -p "$L/other"; list --games "$L/three.tsv" "$L/begun" "$L/begun/../begun" "$L/other" | awk -F'\t' '$2 == 3215050 { print $3 }')" begun
check "LFT6 a wrapper in each of two folders, marked alike: two, so not-set-up" \
  "$(wrap "$L/other/w.app" game-wrapper 3215050; list --games "$L/three.tsv" "$L/begun" "$L/other" | awk -F'\t' '$2 == 3215050 { print $3 }')" not-set-up
game "$L/setup/cs2.app" "Cities: Skylines II" 949230; wrap "$L/setup/wrapper-949230.app" game-wrapper 949230
check "LFT6 a game that is set up has no offer row, its marked wrapper beside it or not" \
  "$(list --games "$L/three.tsv" "$L/setup" | cut -f1,2,3 | tr '\t\n' ': ')" "game:949230:unknown offer:3215050:not-set-up offer:777:not-set-up "
check "LFT6 the cache says owned: the state owned for that game, and no other row changes (the first offers case above holds the whole listing)" \
  "$(list --games "$T/games.tsv" "$O/main" | awk -F'\t' '$1 == "offer" { printf "%s:%s ", $2, $3 }')" "949230:owned 4444:not-set-up "
# --grid with offers only: the label, the help, the selection, the words of today, the colours
og() { grid --games "$L/three.tsv" - "$L/none"; }
check "LFT6 --grid with no app: three tiles under the label, the group's help says a game can be set up, the first offer is selected" \
  "$(og | grep -c '^tile'):$(og | grep '^label' | cut -f4):$(og | grep '^group' | cut -f4):$(og | awk -F'\t' '$1 == "tile" { printf "%s ", $7 }')" \
  "3:Not set up on this Mac:Click a game, or press Return, to start it or set it up.:selected - - "
check "LFT6 ...with no --update-dir each offer has today's guide words: the second line, the tooltip's sentence in its label, and nothing to start" \
  "$(og | awk -F'\t' '$1 == "tile" { print $14 }' | sort -u):$(og | awk -F'\t' '$1 == "tile" && $10 ~ /, not set up on this Mac, opens the set-up guide in your browser$/ { n++ } END { print n + 0 }'):$(og | grep -c '^empty')" \
  "Not set up. Opens its guide.:3:0"
opaint() { og | awk -F'\t' -v k="$1" '$1 == "paint" && $2 == k { print $3 }'; }
check "LFT6 ...paint with offers only: title, second line and label at least 4.5" "$(atleast "$(opaint title)" 4.5)|$(atleast "$(opaint second)" 4.5)|$(atleast "$(opaint label)" 4.5)" "ok|ok|ok"
check "LFT6 the keys with no app: right and left move among the offers, down and up stay in their one row, and Return opens the selected one's guide" \
  "$(act right,right,left,down,up,return --games "$L/three.tsv" - "$L/none")" \
  "selected Surviving Mars: Relaunched|selected Workers & Resources: Soviet Republic|selected Surviving Mars: Relaunched|selected Surviving Mars: Relaunched|selected Surviving Mars: Relaunched|guide https://github.com/example/smr"
check "LFT6 with an app there the selection is the app's, as before, and the offers follow it" \
  "$(grid --games "$L/three.tsv" - "$L/setup" | awk -F'\t' '$1 == "tile" { printf "%s:%s ", $6, $7 }')" "game:selected offer:- offer:- "

# --- LFT10 (the same plan, 3.10): the placeholder of a game that is not set up, read from a tile's fifteenth field
icons() { awk -F'\t' '$1 == "tile" { printf "%s|%s|%s ", $13, $8, $15 }'; }
check "LFT10 the three titles the project knows, with no app: CS, SM and WR, each dim" \
  "$(og | awk -F'\t' '$1 == "tile" { printf "%s:%s ", $15, $8 }')" "icon=initials:CS:dim icon=initials:SM:dim icon=initials:WR:dim "
printf '1\ta\tAlpha III Beta\thttps://github.com/example/1\n2\tb\tAlpha 2 Beta\thttps://github.com/example/2\n3\tc\tAlpha 3D Beta\thttps://github.com/example/3\n4\td\t9 Lives\thttps://github.com/example/4\n5\te\t2nd Alpha\thttps://github.com/example/5\n6\tf\tSolo\thttps://github.com/example/6\n7\tg\talpha & beta\thttps://github.com/example/7\n8\th\t&\thttps://github.com/example/8\n9\ti\tAlpha IV\thttps://github.com/example/9\n10\tj\tII Alpha\thttps://github.com/example/10\n11\tk\tAlpha ii beta\thttps://github.com/example/11\n12\tl\t(Alpha) "Beta"\thttps://github.com/example/12\n13\tm\tAlpha 1800 X Beta\thttps://github.com/example/13\n' > "$L/letters.tsv"
letters() { T10="$1, " grid --games "$L/letters.tsv" - "$L/none" | T10="$1, " awk -F'\t' '$1 == "tile" && index($10, ENVIRON["T10"]) == 1 { print $15 }'; }
for pair in "Alpha III Beta=AB" "Alpha 2 Beta=AB" "Alpha 3D Beta=A3" "9 Lives=9L" "2nd Alpha=2A" "Solo=S" "alpha & beta=AB" "&=" \
            "Alpha IV=A" "II Alpha=IA" "Alpha ii beta=AI" '(Alpha) "Beta"=AB' "Alpha 1800 X Beta=AB"; do
  check "LFT10 the letters of ${pair%%=*}: ${pair#*=}" "$(letters "${pair%%=*}")" "icon=initials:${pair#*=}"
done
check "LFT10 the tree's own common/games.tsv: every game's tile has one or two letters" \
  "$(grid --games "$HERE/games.tsv" - "$L/none" | awk -F'\t' '$1 == "tile" { n++; if ($15 ~ /^icon=initials:..?$/) ok++ } END { print (n > 1 && n == ok) ? "all" : n + 0 ":" ok + 0 }')" all
pwa=$(prefix lf5a-absent); pwr=$(prefix lf5a-ready); manifest "$pwr" 949230; pws=$(prefix lf5a-steam)
game "$L/mixed/cs2.app" "Cities: Skylines II" 949230 "$pwr"; steamapp "$L/mixed/s.app" S734M "$pws"
check "LFT10 one game set up and one not, and a Steam app: the set-up game and the Steam app draw their app's icon, the other its letters; the set-up game is not dim" \
  "$(grid --games "$L/three.tsv" - "$L/mixed" | icons)" \
  "Cities: Skylines II|-|icon=app S734M|dim|icon=app Surviving Mars: | Relaunched|dim|icon=initials:SM Workers & | Resources: Sovie…|dim|icon=initials:WR "
game "$L/absent/smr.app" "Surviving Mars: Relaunched" 3215050 "$pwa"
check "LFT10 a set-up game that is absent draws its app's icon and is dim" \
  "$(grid --games "$L/three.tsv" - "$L/absent" | awk -F'\t' '$1 == "tile" && $6 == "game" { print $8 ":" $15 }')" "dim:icon=app"
check "LFT10 the game of a begun wrapper draws its letters, and so does an owned offer" \
  "$(grid --games "$L/three.tsv" - "$L/begun" | awk -F'\t' '$1 == "tile" && $10 ~ /^Surviving/ { print $15 }'):$(grid --games "$T/games.tsv" - "$O/main" | awk -F'\t' '$1 == "tile" && $10 ~ /^Cities/ { print $6 ":" $15 }')" \
  "icon=initials:SM:offer:icon=initials:CS"
check "LFT10 paint initials: 4.5 or more with a placeholder shown, and - with none" \
  "$(atleast "$(opaint initials)" 4.5)|$(grid - "$L/mixed" | awk -F'\t' '$1 == "paint" && $2 == "initials" { print $3 }')|$(grid --games "$L/letters.tsv" - "$L/none" | grep -c '^paint.initials')" "ok|-|1"
echo "      (paint initials with the three titles: $(opaint initials))"

# The source gates of 3.5, each a count taken from the source this run compiled (a mutant's, under MUTANT).
WS="$T/w.swift"
below() { awk '/- the window$/ { p = 1 } p' "$WS"; }
code() { sed -E 's,(^|[[:space:]])//.*$,,'; }   # without the comments
check "UT8 source gate 1: each of the 10 lines that show a sheet (6 of the updates and the start, 3 of the install, 1 about an older copy, docs/plans/signed-app.md 3.6) has, just before it, a line that sets sheet to a question or a failure" \
  "$(awk '/beginSheetModal\(/ { n++; if (prev ~ /sheet = \.(question|failure)\(/) ok++ } { prev = $0 } END { print n + 0 ":" ok + 0 }' "$WS")" "10:10"
check "UT8 source gate 2: \"--open\" occurs once, in openUpdate, which is called on two lines: in --update-open, and in the window after a test of sheetAnswer's word for open" \
  "$(grep -c '"--open"' "$WS"):$(awk '/^func openUpdate\(/ { p = 1 } p && /"--open"/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS"):$(code < "$WS" | grep 'openUpdate(' | grep -vc '^func openUpdate('):$(awk '/^    case "/ { p = /"--update-open"/ } p && /openUpdate\(/ { n++ } END { print n + 0 }' "$WS"):$(below | code | awk '/^    (@objc )?func / { g = 0 } /let does = sheetAnswer\(answer, what\)/ { a = 1 } a && /guard does == "open" else \{ return \}/ { g = 1; a = 0 } /openUpdate\(/ { n++; if (g) ok++ } END { print n + 0 ":" ok + 0 }')" "1:1:2:1:1:1"
check "UT8 source gate 3: /bin/bash is run once, in askUpdate; the window reaches the tool on 4 lines (the third is the install's, the fourth a signed copy's first call), each in a block sent off the main thread" \
  "$(grep -c '"/bin/bash"' "$WS"):$(awk '/^func askUpdate\(/ { p = 1 } p && /"\/bin\/bash"/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS"):$(below | code | awk '/^    (@objc )?func / { off = 0 } /DispatchQueue\.global\(/ { off = 1 } /ask(Update|State|Ready)\(|open(Update|Install)\(/ { n++; if (off) ok++ } /DispatchQueue\.main\.async/ { off = 0 } END { print n + 0 ":" ok + 0 }')" "1:1:4:4"
SENT='is out|Not Now|"Update"|What changed|Quit .* first\.|leaves a running game|update did not open|did not answer|Check for Updates|switched off|not yet set up|No update is offered|could not be read|newest version|opens Terminal'
check "UT8 the fourth count: the update's sentences are constants of Look (23 lines: the 18 of the update, 4 of a signed copy's own (docs/plans/signed-app.md, 3.5), and the install's sheet that says a newer version is out), and no other code holds one, below the window's marker or above it" \
  "$(awk '/^enum Look \{/ { p = 1 } p { print } p && /^}/ { exit }' "$WS" | code | grep -cE "$SENT"):$(awk '/^enum Look \{/ { p = 1 } !p { print } p && /^}/ { p = 0 }' "$WS" | code | grep -cE "$SENT"):$(below | code | grep -cE "$SENT")" "23:0:0"

# --- LFT6, the cases of LF5b (docs/plans/launcher-first-install.md, 3.7), and LFT13's window cases (3.8). A stub
# tool in a folder of its own gives the state; the install's lock, when a case has one, is a link in that folder.
itool() {   # <name> <state line> [<pid of a running install> [<game id, or - for no game file>]]: prints the folder
  local d; d="$(tool "lf5b-$1" "$2")"
  if [ -n "${3:-}" ]; then ln -s "$3" "$d/installing"; [ "${4:-3215050}" = - ] || echo "${4:-3215050}" > "$d/installing-game"; fi
  printf '%s' "$d"
}
click() { act "$@" | awk -F'|' '{ print $NF }'; }   # what the last step of an --act gave
( exit 0 ) & DEADP=$!; wait "$DEADP"
ICUR=$(itool current "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-")
IUNK=$(itool unknown "unknown${TAB}v0.4.0${TAB}-${TAB}-")
INON=$(itool none "none${TAB}-${TAB}-${TAB}-")
IOFF=$(itool off "off${TAB}-${TAB}v0.4.0${TAB}-")
IMAN=$(itool manual "manual${TAB}v0.4.0${TAB}-${TAB}checkout")
IRDY=$(itool ready "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-")
IRUN=$(itool running "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$)
IMANRUN=$(itool manual-running "manual${TAB}v0.4.0${TAB}-${TAB}checkout" $$)
IRDYRUN=$(itool ready-running "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-" $$)
pib=$(prefix lf5b-busy); manifest "$pib" 949230; ln -s $$ "$pib/.launcher.lock"; pio=$(prefix lf5b-other); manifest "$pio" 3215050
game "$L/busy/cs2.app" "Cities: Skylines II" 949230 "$pib"
game "$L/busy2/cs2.app" "Cities: Skylines II" 949230 "$pib"; game "$L/busy2/smr.app" "Surviving Mars: Relaunched" 3215050 "$pio"
tiles() { grid "$@" | awk -F'\t' '$1 == "tile" && $6 == "offer" { printf "%s|%s|%s\n", $14, $16, $10 }'; }   # second line, tooltip's sentence, spoken
check "LFT6 with a tool, a game that is not set up: its second line, its tooltip's sentence and its spoken words say that a click installs" \
  "$(tiles --games "$L/three.tsv" --update-dir "$ICUR" - "$L/none" | sort -u)" \
  "Not set up. Click to install.|tip=Not set up on this Mac. Click to install.|Cities: Skylines II, not set up on this Mac, asks before it installs
Not set up. Click to install.|tip=Not set up on this Mac. Click to install.|Surviving Mars: Relaunched, not set up on this Mac, asks before it installs
Not set up. Click to install.|tip=Not set up on this Mac. Click to install.|Workers & Resources: Soviet Republic, not set up on this Mac, asks before it installs"
check "LFT6 ...a begun game" "$(tiles --games "$L/three.tsv" --update-dir "$ICUR" - "$L/begun" | grep '^Install')" \
  "Install not finished. Click to carry on.|tip=Install not finished. Click to carry on.|Surviving Mars: Relaunched, install not finished, asks before it carries on"
check "LFT6 ...a game being installed" "$(tiles --games "$L/three.tsv" --update-dir "$IRUN" - "$L/none" | grep '^Installing')" \
  "Installing in Terminal.|tip=Installing in Terminal.|Surviving Mars: Relaunched, installing in Terminal"
check "LFT6 ...a game a cache says the account has: the second line says so, the tooltip and the spoken words are a not-set-up game's" \
  "$(tiles --games "$T/games.tsv" --update-dir "$ICUR" - "$O/main" | grep '^In your')" \
  "In your Steam library. Click to install.|tip=Not set up on this Mac. Click to install.|Cities: Skylines II, not set up on this Mac, asks before it installs"
check "LFT6 ...with a folder that holds no tool, and with none named: today's guide words for every offer" \
  "$(tiles --games "$L/three.tsv" --update-dir "$U/absent" - "$L/none" | cut -d'|' -f1,2 | sort -u):$(tiles --games "$L/three.tsv" - "$L/none" | cut -d'|' -f1,2 | sort -u)" \
  "Not set up. Opens its guide.|tip=Not set up on this Mac. Opens the set-up guide.:Not set up. Opens its guide.|tip=Not set up on this Mac. Opens the set-up guide."
check "LFT6 --list with --update-dir and a live installing whose game file names a game: that game is installing; with a dead one, and without --update-dir, it is not" \
  "$(list --games "$L/three.tsv" --update-dir "$IRUN" "$L/none" | cut -f2,3 | tr '\t\n' ': ')|$(list --games "$L/three.tsv" --update-dir "$(itool dead "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" "$DEADP")" "$L/none" | cut -f3 | sort -u)|$(list --games "$L/three.tsv" "$L/none" | cut -f3 | sort -u)" \
  "949230:not-set-up 3215050:installing 777:not-set-up |not-set-up|not-set-up"
# the click: one case per line of 3.7's list, in its order
check "LFT6 the click, no tool: guide and the address, as an offer always did" "$(click start --games "$L/three.tsv" - "$L/none")" "guide https://github.com/example/cs2"
check "LFT6 the click, the state manual: tell-manual" "$(click start --games "$L/three.tsv" --update-dir "$IMAN" - "$L/none")" "tell-manual"
check "LFT6 the click before the tool's first answer: wait-state, in the state manual and in current; with no tool still the guide; a set-up game still starts" \
  "$(click unanswered,start --games "$L/three.tsv" --update-dir "$IMAN" - "$L/none")|$(click unanswered,start --games "$L/three.tsv" --update-dir "$ICUR" - "$L/none")|$(click unanswered,start --games "$L/three.tsv" - "$L/none")|$(click unanswered,start --games "$L/three.tsv" --update-dir "$IMAN" - "$L/mixed")" \
  "wait-state|wait-state|guide https://github.com/example/cs2|start $L/mixed/cs2.app"
check "LFT6 the click, the state ready: tell-update-first" "$(click start --games "$L/three.tsv" --update-dir "$IRDY" - "$L/none")" "tell-update-first"
check "LFT6 the click, an install running: tell-installing, on the game being installed and on another" \
  "$(click start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/none")|$(click right,start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/none")" "tell-installing|tell-installing"
check "LFT6 the click, a game in use: tell-quit-first and its title" "$(click down,start --games "$L/three.tsv" --update-dir "$ICUR" - "$L/busy")" "tell-quit-first Cities: Skylines II"
for st in "$IUNK" "$ICUR" "$INON" "$IOFF"; do
  check "LFT6 the click, the state ${st##*lf5b-}: ask-install; Return and a click give the same" \
    "$(click start --games "$L/three.tsv" --update-dir "$st" - "$L/none")|$(click return --games "$L/three.tsv" --update-dir "$st" - "$L/none")" "ask-install|ask-install"
done
check "LFT6 the order: manual with an install running gives tell-manual; ready with an install running gives tell-update-first; an install running with a game in use gives tell-installing" \
  "$(click start --games "$L/three.tsv" --update-dir "$IMANRUN" - "$L/none")|$(click start --games "$L/three.tsv" --update-dir "$IRDYRUN" - "$L/none")|$(click down,start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/busy")" \
  "tell-manual|tell-update-first|tell-installing"
check "LFT6 a set-up game still gives start and its app; with an install running, ask-install-running; and the Steam app with an install running too" \
  "$(click start --games "$L/three.tsv" --update-dir "$ICUR" - "$L/mixed")|$(click start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/mixed")|$(click right,start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/mixed")" \
  "start $L/mixed/cs2.app|ask-install-running|ask-install-running"
check "LFT6 ...with a busy game of another prefix as well: today's question for that game" \
  "$(click right,start --games "$L/three.tsv" --update-dir "$IRUN" - "$L/busy2")|$(click right,start --games "$L/three.tsv" --update-dir "$ICUR" - "$L/busy2")" "ask Cities: Skylines II|ask Cities: Skylines II"
check "LFT6 in none of those clicks was the tool asked to install anything" "$(cat "$U"/lf5b-*/args.log | grep -c -- '--install')" 0
# the sheets, by name
isheet() { "$P" --install-sheet "$@" 2>&1 | tr '\n' '|'; }
ITEXT="text${TAB}Terminal opens and runs the game's installer, fetched now from GitHub; it may also bring a newer 14unch3r. It says first what the game needs, and may ask you a question there. It waits while you sign in to Steam and the game downloads. You can stop it at any time; open 14unch3r and click the game again to carry on."
check "LFT6 the sheet that asks: its message, its text, and three buttons, the safe one first" "$(isheet ask-install --games "$L/three.tsv" 3215050 "$L/none")" \
  "message${TAB}Install Surviving Mars: Relaunched now?|$ITEXT|button${TAB}Not Now|button${TAB}Install|button${TAB}Read the Guide|"
check "LFT6 ...for a begun game: the other message, and Carry On" "$(isheet ask-install --games "$L/three.tsv" 3215050 "$L/begun")" \
  "message${TAB}Carry on installing Surviving Mars: Relaunched now?|$ITEXT|button${TAB}Not Now|button${TAB}Carry On|button${TAB}Read the Guide|"
check "LFT6 the sheet for manual: its text holds the game's folder from the table; OK, Read the Guide" "$(isheet tell-manual --games "$L/three.tsv" 3215050 "$L/none")" \
  "message${TAB}Surviving Mars: Relaunched is not installed from this window on this Mac.|text${TAB}14unch3r or a game here was set up from a checkout or a named version. From a checkout: bash smr/scripts/install.sh. Otherwise paste the game's line from its guide.|button${TAB}OK|button${TAB}Read the Guide|"
check "LFT6 the sheet for update first" "$(isheet tell-update-first --games "$L/three.tsv" 3215050 "$L/none")" \
  "message${TAB}Update 1launcher first.|text${TAB}A newer version is out. Click the line at the foot of this window to update, then click the game again.|button${TAB}OK|button${TAB}Read the Guide|"
check "LFT6 the sheet for a running install" "$(isheet tell-installing --games "$L/three.tsv" 3215050 "$L/none")" \
  "message${TAB}An install is running in Terminal.|text${TAB}Only one install runs at a time. Its Terminal window shows how far it is; click this game again when it has finished.|button${TAB}OK|button${TAB}Read the Guide|"
check "LFT6 the sheet for a game in use: that game's title in both sentences" "$(isheet tell-quit-first --games "$L/three.tsv" 3215050 "$L/busy")" \
  "message${TAB}Quit Cities: Skylines II first.|text${TAB}Installing a game needs Steam, and only one Steam at a time can use your account. Quit Cities: Skylines II, then click the game again.|button${TAB}OK|button${TAB}Read the Guide|"
check "LFT6 the question before a set-up game is started while an install runs: Don't Start first, Start Anyway" "$(isheet ask-install-running --games "$L/three.tsv" 949230 "$L/mixed")" \
  "message${TAB}An install is running in Terminal.|text${TAB}Starting Cities: Skylines II now takes the installer's Steam offline, and the download stops until the installer is opened again. Wait for the install to finish, or start anyway.|button${TAB}Don't Start|button${TAB}Start Anyway|"
usage "--install-sheet with a name that is no sheet" --install-sheet tell-nothing --games "$L/three.tsv" 3215050 "$L/none"
usage "--install-sheet with no table" --install-sheet ask-install 3215050 "$L/none"
usage "--install-sheet for an id the table does not hold" --install-sheet ask-install --games "$L/three.tsv" 12345 "$L/none"
# the answers
ians() { local b o=""; for b in first second third escape; do o="$o$("$P" --install-answer "$1" "$b" 2>&1) "; done; printf '%s' "$o"; }
check "LFT6 the answer, the sheet that asks: only the second button gives open, the third the guide, the first and Escape nothing" "$(ians ask-install)" "nothing open guide nothing "
for n in tell-manual tell-update-first tell-installing tell-quit-first; do
  check "LFT6 the answer, $n: the first button and Escape give nothing, the second the guide, and no button gives open" "$(ians "$n")" "nothing guide nothing nothing "
done
check "LFT6 the answer, the question about a running install: only the second button starts" "$(ians ask-install-running)" "nothing start nothing nothing "
usage "--install-answer for a name that is no sheet" --install-answer nothing first
usage "--install-answer with a button that is none" --install-answer ask-install fourth
# the opening: the one call of --install
iopen() { "$P" --install-open --update-dir "$1" "${2:-3215050}" 2>&1; }
IOPN=$(tool lf5b-opened "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-"); echo opened > "$IOPN/out.other"
check "LFT6 the opening: a tool that says opened gives quit, and it was run with exactly --install and the id" "$(iopen "$IOPN")|$(calls "$IOPN")" "quit|[--install 3215050] $IOPN"
IFLD=$(tool lf5b-failed "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-"); printf 'failed\tAn update is running in Terminal. Wait for it to finish, then click the game again.\n' > "$IFLD/out.other"
check "LFT6 ...failed and a sentence gives that sentence" "$(iopen "$IFLD")" "failure${TAB}An update is running in Terminal. Wait for it to finish, then click the game again."
ONE="failure${TAB}This Mac's update tool could not start the install. Paste the game's installer line from its guide."
IEX2=$(tool lf5b-exits2 "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-"); echo opened > "$IEX2/out.other"; sed -i '' 's/^exit 0$/exit 2/' "$IEX2/updates.sh"
ISIL=$(tool lf5b-silent "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-")
check "LFT6 ...a tool that exits 2 (an older one's usage error), one that prints nothing, and a folder with no tool: each the one sentence" \
  "$(iopen "$IEX2")|$(iopen "$ISIL")|$(iopen "$U/absent")" "$ONE|$ONE|$ONE"
ISLO=$(tool lf5b-slow "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-"); echo opened > "$ISLO/out.other"; sed -i '' 's|^d="${0%/\*}"$|d="${0%/*}"; [ "${1:-}" = --install ] \&\& /bin/sleep 13|' "$ISLO/updates.sh"
t0=$(date +%s); slow="$(iopen "$ISLO")"; t1=$(date +%s)
check "LFT6 ...a tool that sleeps past the limit of 10 s: the one sentence, within 12 s" "$slow|$([ $((t1 - t0)) -lt 12 ] && echo in-time || echo "after $((t1 - t0)) s")" "$ONE|in-time"
for bad in 0 -5 12x 99999999999; do usage "--install-open with the id $bad" --install-open --update-dir "$IOPN" "$bad"; done
check "LFT6 ...and none of those reached the tool" "$(calls "$IOPN")" "[--install 3215050] $IOPN"
# LFT10: the tile of a running install draws its letters
check "LFT10 the tile of a running install draws its letters, and is dim" \
  "$(grid --games "$L/three.tsv" --update-dir "$IRUN" - "$L/none" | awk -F'\t' '$1 == "tile" && $14 ~ /^Installing/ { print $15 ":" $8 }')" "icon=initials:SM:dim"
# LFT13, the window's cases: the lock as the window reads it, on the fixtures of the rule in shell
istate() { list --games "$L/three.tsv" --update-dir "$1" "${2:-$L/none}" | awk -F'\t' '$2 == 3215050 { print $3 }'; }
check "LFT13 the window: a live installing whose game file names the game gives installing" "$(istate "$IRUN")" installing
IDEAD=$(itool l-dead "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" "$DEADP")
IPLAIN=$(itool l-plain "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-"); echo $$ > "$IPLAIN/installing"; echo 3215050 > "$IPLAIN/installing-game"
IOLD=$(itool l-old "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$); touch -h -t 202001010000 "$IOLD/installing"
INAN=$(itool l-nan "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" not-a-number)
check "LFT13 the window: a link to a process that is gone, a plain file, a link older than the Mac's last start, and a link to no number are not installing; and a click there asks" \
  "$(istate "$IDEAD")|$(istate "$IPLAIN")|$(istate "$IOLD")|$(istate "$INAN")|$(click right,start --games "$L/three.tsv" --update-dir "$IOLD" - "$L/none")" "not-set-up|not-set-up|not-set-up|not-set-up|ask-install"
INOG=$(itool l-nogame "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$ -)
ILNK=$(itool l-linkgame "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$ -); echo 3215050 > "$T/real-game"; ln -s "$T/real-game" "$ILNK/installing-game"
IBAD=$(itool l-badgame "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$ 12x)
IZER=$(itool l-zerogame "current${TAB}v0.4.0${TAB}v0.4.0${TAB}-" $$ 03215050)
for d in "$INOG" "$ILNK" "$IBAD" "$IZER"; do
  check "LFT13 the window: a live lock whose game file is ${d##*lf5b-l-}: it names no game, so no tile says installing, and a click still gives tell-installing" \
    "$(istate "$d")|$(click right,start --games "$L/three.tsv" --update-dir "$d" - "$L/none")" "not-set-up|tell-installing"
done
wrap "$L/wlock/wrapper-3215050.app" game-wrapper 3215050; ln -s $$ "$L/wlock/wrapper-3215050.app/Contents/SharedSupport/prefix/.launcher.lock"
check "LFT13 the window: a wrapper's live .launcher.lock with no install lock is not installing: the game is begun, and a click asks" \
  "$(istate "$ICUR" "$L/wlock")|$(click right,start --games "$L/three.tsv" --update-dir "$ICUR" - "$L/wlock")" "begun|ask-install"
check "LFT13 the window: a set-up game's start with a live install gives ask-install-running (the lock alone decides: no game file is needed)" \
  "$(click start --games "$L/three.tsv" --update-dir "$INOG" - "$L/mixed")" "ask-install-running"

# LFT10's source gates (docs/plans/launcher-first-install.md, 3.10)
calls() { code < "$WS" | grep -F -- "$1" | grep -vc "^func $1"; }   # the lines that call it, its own definition apart
check "LFT10 source gate: the generic application icon is drawn nowhere, and nothing imports the framework it needed" \
  "$(grep -c 'applicationBundle' "$WS"):$(grep -c 'UniformTypeIdentifiers' "$WS")" "0:0"
check "LFT10 source gate: tileIcon is called on three lines (the drawing, the tile's line of --grid, the paint line), placeholderIcon on one" \
  "$(calls 'tileIcon('):$(awk '/^    override func draw\(/ { p = 1 } p && /tileIcon\(/ { n++ } p && /^    }/ { p = 0 } END { print n + 0 }' "$WS"):$(awk '/^@MainActor func initialsRatio\(/ { p = 1 } p && /tileIcon\(/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS"):$(calls 'placeholderIcon(')" "3:1:1:1"
check "LFT10 source gate: the body alone and the letters' rectangle come from two helpers, each called by the picture and by the paint line" \
  "$(calls 'drawPlaceholderBody('):$(calls 'placeholderLetters('):$(awk '/^func placeholderIcon\(/ { p = 1 } p && /drawPlaceholderBody\(|placeholderLetters\(/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS"):$(awk '/^@MainActor func initialsRatio\(/ { p = 1 } p && /drawPlaceholderBody\(|placeholderLetters\(/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS")" "2:2:2:2"
# LFT6's source gates (docs/plans/launcher-first-install.md, 3.7), as the update's sheet has them above
check "LFT6 source gate: \"--install\" occurs once, in openInstall, which is called on two lines: in --install-open, and in the window's install(), off the main thread" \
  "$(grep -c '"--install"' "$WS"):$(awk '/^func openInstall\(/ { p = 1 } p && /"--install"/ { n++ } p && /^}/ { p = 0 } END { print n + 0 }' "$WS"):$(code < "$WS" | grep 'openInstall(' | grep -vc '^func openInstall('):$(awk '/^    case "/ { p = /"--install-open"/ } p && /openInstall\(/ { n++ } END { print n + 0 }' "$WS"):$(below | code | awk '/^    func install\(/ { p = 1 } p && /DispatchQueue\.global\(/ { off = 1 } p && /openInstall\(/ && off { n++ } p && /^    }/ { p = 0 } END { print n + 0 }')" "1:1:2:1:1"
check "LFT6 source gate: the window's install() is called on one line, under the answer open of the sheet that asks" \
  "$(below | code | grep -c 'install(r)'):$(below | code | grep 'install(r)' | grep -c 'case "open": self.install(r)')" "1:1"

# --- ST1 to ST4 and ST6 (docs/plans/signed-app.md, 3.1 to 3.3): a signed copy. The program under test is put in a
# bundle made here and signed ad hoc, which needs no certificate, in the Applications folder of a scratch home. Its tool
# is the real common/updates.sh, or a stub that writes its arguments and its environment to a file outside the bundle.
SH="$(cd "$T" && pwd -P)/sh"; SA="$SH/Applications/14unch3r.app"; SLOG="$T/signed.log"; HEX40=0123456789abcdef0123456789abcdef01234567
SREC="$(env -u L1_UPDATE_DIR -u L1_DATA_ROOT HOME="$SH" bash "$HERE/paths.sh" | sed -n 's/^L1_UPDATE_DIR=//p')"
case "$SREC" in "$SH"/?*) ;; *) echo "REFUSED: common/paths.sh gave no record folder in the scratch home"; exit 2 ;; esac
cat > "$T/recorder.sh" <<STUB
#!/bin/bash
{ printf '[%s] %s\\n' "\$*" "\${L1_UPDATE_DIR:-unset}"; env | sed 's/=.*//' | sort | tr '\\n' ' '; echo; } >> "$SLOG"
case "\${1:-}" in
  '') printf '%s\\n' "\$(cat "$T/signed.state")" ;;
  --signed-ready) printf '%s\\n' "\$(cat "$T/signed.ready")" ;;
  --signed-state) printf 'unknown\\t%s\\t-\\n' "\$2" ;;
  --install) echo opened ;;
esac
STUB
printf 'current\tv0.5.0\tv0.5.0\t-\n' > "$T/signed.state"; echo ready > "$T/signed.ready"
sapp() {   # <app> <tool> [unsigned|nokey]: a bundle of this program with that tool in it
  local key; key="$(k L1Commit "$(s "$HEX40")")"; [ "${3:-}" = nokey ] && key=""
  rm -rf "${1:?}"; mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"
  plist "$1" "$(k CFBundleIdentifier "$(s local.1launcher.window)")$(k CFBundleExecutable "$(s launcher-window)")$(k CFBundlePackageType "$(s APPL)")$(k CFBundleShortVersionString "$(s 0.5.0)")$key"
  cp "$P" "$1/Contents/MacOS/launcher-window"; cp "$2" "$1/Contents/Resources/updates.sh"; cp "$L/three.tsv" "$1/Contents/Resources/games.tsv"
  [ "${3:-}" = unsigned ] || codesign --force -s - "$1" 2> /dev/null || { echo "REFUSED: codesign could not sign a bundle ad hoc"; exit 2; }
}
sw() { env HOME="$SH" "${SW:-$SA}/Contents/MacOS/launcher-window" "$@" 2>&1; }
seal() { (cd "$1" && find . -type f -exec shasum {} + | LC_ALL=C sort | shasum | cut -c1-12; codesign --verify --strict "$1" 2> /dev/null && echo strict); }
mkdir -p "$SH/Applications"; sapp "$SA" "$HERE/updates.sh"
own() { printf 'copy\t%s\t%s\t%s\t%s\t%s' "$@"; }
check "ST1 a signed copy: its version, no notice, the fixed folder, its own tool" "$(sw --own)" "$(own signed v0.5.0 - "$SREC" "$SA/Contents/Resources/updates.sh")"
check "ST1 ...that folder, which is common/paths.sh's, is the tool's own default too" "$(HOME="$SH"; . "$HERE/updates.sh"; _l1u_default_dir)" "$SREC"
check "ST1 ...--update-dir wins, and the tool is still its own" "$(sw --own --update-dir "$RDY")|$(sw --update-tool --update-dir "$RDY")" "$(own signed v0.5.0 - "$RDY" "$SA/Contents/Resources/updates.sh")|$SA/Contents/Resources/updates.sh"
mkdir -p "$SREC"; cp "$HERE/updates.sh" "$SREC/updates.sh"
sapp "$T/one/14unch3r.app" "$HERE/updates.sh" unsigned; sapp "$T/two/14unch3r.app" "$HERE/updates.sh" nokey
check "ST1 only one of the two marks is a compiled copy: no folder, no tool, in a home where the tool is deployed" \
  "$(SW="$T/one/14unch3r.app" sw --own)|$(SW="$T/two/14unch3r.app" sw --own)|$(env HOME="$SH" "$P" --own)" "$(own compiled - - - -)|$(own compiled - - - -)|$(own compiled - - - -)"
check "ST1 a compiled copy is asked nothing about its record" "$(SW="$T/one/14unch3r.app" sw --own-ready)" "not-asked"
rm -rf "${SREC:?}"

# ST3, with the real tool
was="$(seal "$SA")"
check "ST3 --own-ready: ready, and the record's folders are made in the home" "$(sw --own-ready):$([ -d "$SREC/installed" ] && echo there)" "ready:there"
sw --grid --update-dir "$SREC" - "$SH/Applications" > /dev/null; sw --act start --update-dir "$SREC" - "$SH/Applications" > /dev/null; sw --update-menu --update-dir "$SREC" skipped > /dev/null; sw --folders > /dev/null; sw --list --update-dir "$SREC" "$SH/Applications" > /dev/null; sw --update-sheet --update-dir "$SREC" "$SH/Applications" > /dev/null
check "ST3 after those modes every file of the bundle is as it was, and its signature still holds, strictly" "$(seal "$SA"):$(ls -A "$SA/Contents/Resources" | tr '\n' ' ')" "$was:games.tsv updates.sh "
xattr -wx com.apple.FinderInfo 0000000000000000000C00000000000000000000000000000000000000000000 "$SA"
check "ST3 a colour label of Finder's on the app, which fails a strict check: it works" "$(codesign --verify --strict "$SA" 2> /dev/null || echo strict-fails):$(sw --own | cut -f4,6)" "strict-fails:-$TAB$SA/Contents/Resources/updates.sh"
xattr -d com.apple.FinderInfo "$SA"
echo "# changed" >> "$SA/Contents/Resources/updates.sh"
check "ST3 its tool changed after the signing: damaged, no tool, nothing asked" "$(sw --own | cut -f4,6)|$(sw --own-ready)" "damaged$TAB-|not-asked"
check "ST3 ...the foot line says so, every grey tile's answer says so, and an app that is set up still starts" \
  "$(sw --grid --games "$L/three.tsv" --update-dir "$SREC" - "$L/mixed" | awk -F'\t' '$1 == "foot" { print $6 "|" $8 }')|$(sw --act right,right,start,foot --games "$L/three.tsv" --update-dir "$SREC" - "$L/mixed" | awk -F'\t' '{ print $2 " " $3 }' | tail -2 | tr '\n' ':')|$(sw --act start --games "$L/three.tsv" --update-dir "$SREC" - "$L/mixed" | cut -f2,3)" \
  "This copy of 14unch3r is damaged. Download it again.|This copy of 14unch3r is damaged. Download it again.|tell-copy damaged:sheet damaged:|start$TAB$L/mixed/cs2.app"

# ST2, with the recorder
sapp "$SA" "$T/recorder.sh"; DECOY=$(tool decoy "ready${TAB}v0.3.0${TAB}v0.4.0${TAB}-")
printf 'echo ran >> "%s/bash-env"\n' "$T" > "$T/evil.sh"; : > "$SLOG"
BASH_ENV="$T/evil.sh" L1_OPEN=/tmp/x L1_CURL=/tmp/x L1_SYSCTL=/tmp/x LANG=en_US.UTF-8 sw --grid --games "$L/three.tsv" --update-dir "$DECOY" - "$L/none" > /dev/null
check "ST2 a signed copy runs its own tool with the folder in use, though that folder holds another" "$(sed -n 1p "$SLOG"):$([ -e "$DECOY/args.log" ] && echo asked || echo none)" "[] $DECOY:none"
check "ST2 ...and nothing of the outside reaches it but what the plan lists" \
  "$(sed -n 2p "$SLOG" | tr ' ' '\n' | grep . | grep -vxE 'HOME|TMPDIR|PATH|LANG|LC_ALL|LC_CTYPE|USER|LOGNAME|SHELL|SSH_AUTH_SOCK|L1_UPDATE_DIR|PWD|SHLVL|_' | tr '\n' ' '):$(sed -n 2p "$SLOG" | grep -c 'LANG .*PATH'):$([ -e "$T/bash-env" ] && echo ran || echo none)" ":1:none"
: > "$SLOG"; sw --own-ready > /dev/null; sw --install-open --update-dir "$SREC" 949230 > /dev/null
check "ST2 with no folder given, the fixed one; and an install is asked with --signed" "$(grep '^\[' "$SLOG" | tr '\n' '|')" "[--signed-ready] $SREC|[--install 949230 --signed] $SREC|"
printf 'failed\tA sentence.\n' > "$T/signed.ready"; a="$(sw --own-ready)"; : > "$T/signed.ready"
check "ST2 --own-ready hands on the tool's sentence, and says so when it did not answer" "$a|$(sw --own-ready)" "failed${TAB}A sentence.|failed${TAB}The update tool did not answer."
echo ready > "$T/signed.ready"
check "ST2 another program is not asked who owns a game" "$(L1_OWNED_HELPER=/usr/bin/false sw --list --games "$T/games.tsv" "$O/main" | cut -f3 | grep -c owned):$(list --games "$T/games.tsv" "$O/main" | cut -f3 | grep -c owned)" "1:1"
printf 'manual\tv0.4.0\t-\tcheckout\n' > "$T/signed.state"
words3="$(sw --install-sheet ask-install --games "$L/three.tsv" 949230 "$L/none"; sw --install-sheet tell-manual --games "$L/three.tsv" 949230 "$L/none"; sw --update-menu --update-dir "$SREC" skipped)"
printf 'manual\tv0.4.0\t-\tv0.4.0\n' > "$T/signed.state"; words3="$words3 $(sw --update-menu --update-dir "$SREC" skipped)"
printf 'ready\tv0.4.0\tv0.5.0\t-\n' > "$T/signed.state"; words3="$words3 $(sw --update-sheet --update-dir "$SREC" "$L/none")"
check "ST2 the words of a signed copy speak of the games alone: no sentence says a setup or an update brings 14unch3r" \
  "$(printf '%s' "$words3" | grep -cE '14unch3r or a game|newer 14unch3r|for 14unch3r|install\.sh launcher'):$(printf '%s' "$words3" | grep -oE 'A game here was set up|again for each game set up here|then run each game' | sort | uniq -c | awk '{ printf "%s ", $1 }')" "0:3 1 1 "
printf 'current\tv0.5.0\tv0.5.0\t-\n' > "$T/signed.state"

# ST4: where it lies
pl() { "$P" --place "$@" 2>&1; }
mkdir -p "$T/apps/14unch3r.app" "$T/apps/14unch3r 2.app" "$T/apps/sub/14unch3r.app" "$T/lh"; ln -s "$T/apps" "$T/lh/Applications"
check "ST4 installed: 14unch3r.app in the one folder or the other, also when the home's is a link" \
  "$(pl "$T/apps/14unch3r.app" "$SH" "$T/apps"):$(pl "$SA" "$SH" "$T/apps"):$(pl "$T/apps/14unch3r.app" "$T/lh" /nowhere)" "installed:installed:installed"
check "ST4 misnamed: another name there" "$(pl "$T/apps/14unch3r 2.app" "$SH" "$T/apps")" misnamed
check "ST4 elsewhere: the image, Downloads, a path macOS made up, a folder inside Applications" \
  "$(pl "/Volumes/14unch3r/14unch3r.app" "$SH" "$T/apps"):$(pl "$SH/Downloads/14unch3r.app" "$SH" "$T/apps"):$(pl "/private/var/folders/ab/T/AppTranslocation/0A-1B/d/14unch3r.app" "$SH" "$T/apps"):$(pl "$T/apps/sub/14unch3r.app" "$SH" "$T/apps")" "elsewhere:elsewhere:elsewhere:elsewhere"
head -1 "$L/three.tsv" > "$L/one-game.tsv"
DL="$SH/Downloads/14unch3r.app"; sapp "$DL" "$T/recorder.sh"; : > "$SLOG"; printf 'ready\tv0.4.0\tv0.5.0\t-\n' > "$T/signed.state"
rm -rf "${SREC:?}"
check "ST4 opened from Downloads: the notice, at the foot before the update's line, and as every grey tile's answer before every other" \
  "$(SW="$DL" sw --own | cut -f4)|$(SW="$DL" sw --grid --games "$L/three.tsv" --update-dir "$SREC" - "$L/none" | awk -F'\t' '$1 == "foot" { print $6 "|" $8 }')|$(SW="$DL" sw --act unanswered,start,foot --games "$L/three.tsv" --update-dir "$SREC" - "$L/busy" | awk -F'\t' '{ print $2 " " $3 }' | tail -1)|$(SW="$DL" sw --act unanswered,start --games "$L/three.tsv" --update-dir "$SREC" - "$L/none" | cut -f2,3 | tail -1)" \
  "elsewhere|Drag 14unch3r into Applications, then open it there.|Drag 14unch3r into Applications, then open it there.|sheet elsewhere|tell-copy${TAB}elsewhere"
check "ST4 ...its tool is asked nothing, the record is not made, and a game that is set up still starts" \
  "$(SW="$DL" sw --own-ready):$(wc -c < "$SLOG" | tr -d ' '):$([ -e "$SREC" ] && echo made || echo none):$(SW="$DL" sw --act start --games "$L/three.tsv" --update-dir "$SREC" - "$L/mixed" | cut -f2,3)" "not-asked:0:none:start$TAB$L/mixed/cs2.app"
stiles() { sw --grid "$@" | awk -F'\t' '$1 == "tile" && $6 == "offer" { printf "%s|%s|%s\n", $14, $16, $10 }' | sort -u; }
check "ST4 ...and no tile there says that a click installs: not set up, in the Steam library, and begun" \
  "$( (SW="$DL"; stiles --games "$L/one-game.tsv" - "$L/none"; stiles --games "$T/games.tsv" - "$O/main" | grep '^In your'; stiles --games "$L/three.tsv" - "$L/begun" | grep '^Install') )" \
  "Not set up.|tip=Not set up on this Mac.|Cities: Skylines II, not set up on this Mac, says why it cannot install
In your Steam library.|tip=Not set up on this Mac.|Cities: Skylines II, not set up on this Mac, says why it cannot install
Install not finished.|tip=Install not finished.|Surviving Mars: Relaunched, install not finished, says why it cannot carry on"
TWO="$SH/Applications/14unch3r 2.app"; sapp "$TWO" "$T/recorder.sh"
check "ST4 in Applications under another name: its own sentence" "$(SW="$TWO" sw --own | cut -f4)|$(SW="$TWO" sw --grid --games "$L/three.tsv" - "$L/none" | awk -F'\t' '$1 == "foot" { print $6 }')" "misnamed|This copy is not named 14unch3r. Click to see what to do."
check "ST4 each notice has a sheet: a message, a text that says what to do, and a foot line" \
  "$(for n in damaged elsewhere misnamed; do "$P" --copy-sheet "$n" | cut -f1 | tr '\n' ' '; done)$("$P" --copy-sheet damaged | grep -c 'https://github.com/macgameport/1launcher/releases'):$("$P" --copy-sheet misnamed | grep -c 'name this one 14unch3r')" \
  "message text foot message text foot message text foot 1:1"
check "ST4 ...and the foot line is no wider than the narrowest window" \
  "$(head -1 "$L/three.tsv" > "$L/one.tsv"; for d in "$DL" "$TWO"; do SW="$d" sw --grid --games "$L/one.tsv" - "$L/none" | awk -F'\t' '$1 == "size" { w = $2 } $1 == "foot" { print (w == 444 && $2 >= 24) ? "fits" : "wide " w " " $2 }'; done | tr '\n' ' ')" "fits fits "
rm -rf "${TWO:?}"
sapp "$T/apps2/14unch3r.app" "$T/recorder.sh"; game "$T/apps2/other.app" "Another" 777
check "ST4 a signed copy reads the home's Applications alone, not the folder it lies in; a compiled one reads both" \
  "$(SW="$T/apps2/14unch3r.app" sw --folders)|$(SW="$T/one/14unch3r.app" sw --folders | wc -l | tr -d ' ')" "$SH/Applications|2"
check "ST4 a record that could not be made ready: a grey tile tells it, a set-up game starts" \
  "$(sw --act unready,start --games "$L/three.tsv" --update-dir "$SREC" - "$L/none" | cut -f2,3 | tail -1)|$(sw --act unready,start --games "$L/three.tsv" --update-dir "$SREC" - "$L/mixed" | cut -f2 | tail -1)" "tell-copy${TAB}not-ready|start"
usage "--own with a folder that is no option's" --own "$T"
usage "--place with two words" --place "$T" "$T"
usage "--copy-sheet with no notice of that name" --copy-sheet other

# ST6, source gates: the order in the window, which no text mode opens
check "ST6 the window's first act at open is to make the record ready, before the first question" \
  "$(below | code | awk '/^    func askUpdates\(/ { p = 1; next } p && NF { print; if (++n == 2) exit }' | sed 's/^ *//' | tr '\n' '|')" "makeReady()|ask(Call.state) { state, notes in|"
check "ST6 every question goes through ask(), which holds it back until the record is ready: the guard stands before the only askState of the window" \
  "$(below | code | grep -c 'askState('):$(below | code | awk '/^    func ask\(_ call/ { p = 1 } p && /guard recordReady else \{ early\.append/ { g = NR } p && /askState\(/ { print (g && g < NR) ? "held" : "not held"; exit }')" "1:held"
check "ST6 the tool is counted as answered in take() alone, and the record as ready only after askReady" \
  "$(below | code | grep -c 'answered = true'):$(below | code | awk '/^    func take\(/ { p = 1 } p && /answered = true/ { print "take"; exit } p && /^    }/ { exit }'):$(below | code | awk '/^    func makeReady\(/ { p = 1 } p && /askReady\(/ { a = NR } p && /recordReady = true/ { print (a && a < NR) ? "after" : "before"; exit }')" "1:take:after"
check "ST6 the two refreshes are a signed copy's too" "$(code < "$WS" | grep -c '\["--refresh"\] + signed')" 2

# QT28 (docs/plans/launcher-in-applications.md, 3.6, QD9): the signed copy's question about an older copy, both
# strings whole, as the sheet's text mode prints them. They name the home's Applications folder, since the Mac
# now has 14unch3r in two, and say what keeping the older copy means.
check "QT28 the question names the Applications folder of the home folder" "$("$P" --old-copy-sheet | awk -F'\t' '$1 == "message" { print $2 }')" \
  "An older 14unch3r, built on this Mac, is in the Applications folder of your home folder. Move it to the Trash?"
check "QT28 its text says that a kept older copy stays at its version and no longer updates" "$("$P" --old-copy-sheet | awk -F'\t' '$1 == "text" { print $2 }')" \
  "This copy is the one to use from now on. If the 14unch3r shortcut on your Desktop opens the older one, it is made to open this one, and macOS may ask first whether 14unch3r may use your Desktop folder. If you keep the older one, it stays at its version and no longer updates, and you are asked again after this copy's next update."
check "QT28 the sheet is those two lines and its two buttons, the one that keeps the copy first" "$("$P" --old-copy-sheet | cut -f1 | tr '\n' ' '):$("$P" --old-copy-sheet | awk -F'\t' '$1 == "button" { printf "[%s]", $2 }')" \
  "message text button button :[Keep It][Move to Trash]"

echo "$fails failure(s)"
[ "$fails" = 0 ]
