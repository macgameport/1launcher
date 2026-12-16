# 14unch3r for every account of a Mac: one copy in `/Applications`, as an install option

**Status: Not yet checked; not to be built before the signed 14unch3r (see Depends on).** Drafted 2026-12-01 by
an agent on James's word ("Plan it now, but make it dependent on the signed app"). No code step of this plan
starts before both conditions under "Depends on" are met and the plan has passed `check it` against the tree
as it is then. It has no tracking issue yet: one is opened when the plan is checked.

Facts are marked **[record]** (a file of this repository, or a page of Apple's, opened on 2026-12-01),
**[measured]** (a command run on the Studio on 2026-12-01, macOS 27) and **[inferred, not measured]**. Code
lines are those of `main` at `b345d4f`.

## Depends on

1. **James's decision to join the Apple Developer Program**, as an individual or as an organisation. It was
   declined once: 99 USD a year, and an individual's certificate is issued in the holder's legal name
   (`docs/plans/simple-install.md:284-285`; K3, `docs/plans/simple-install.md:142`). LFD2 says 14unch3r is
   compiled on the player's Mac "until we are a registered developer"
   (`docs/plans/launcher-first-install.md:714-716`). [record]
   **2026-12-04: James has decided, and is applying** ("I am applying for Apple Developer for when we are ready
   to create the precompiled app"). Until the membership is granted this condition is not met; which form of
   membership, and so whose name a signature carries, is not recorded here.
   **2026-12-14: the membership is granted** (James: "now that I am an apple developer"). It is an
   organisation's, so a Developer ID signature would carry that organisation's name; whether this project signs
   under it is James's decision, not yet taken. On the Studio that day `security find-identity -v -p codesigning`
   listed two Apple Development identities and no Developer ID Application identity, which only the account
   holder can make. [measured] The signed-app plan (item 2) was drafted, checked and decided the same day:
   `docs/plans/signed-app.md`. It releases a disk image, not a package (its section 4, N6), so this plan is
   reworked before its check.
2. **A separate plan that ships a ready-built, Developer ID signed and notarized 14unch3r**
   (`docs/plans/signed-app.md`, drafted, checked and decided 2026-12-14; its steps SB1 to SB4 built 2026-12-16, nothing signed or
   released).
   The root `README.md`'s roadmap names it (`README.md:102-103` when this was drafted). Until 2026-12-14 no file
   in `docs/plans/` planned it. [record]

This plan does not design the signing. Section 2 lists what it needs from that plan. If the signed-app plan
decides one of those points differently, this plan is reworked before its check.

## 0. What James asked for (2026-12-01)

14unch3r can be installed once for every macOS account of a Mac, in `/Applications`, as an option at install
time. The install for one account, in `~/Applications`, stays, and stays the default.

**Not in this plan, in any design here:** the games. A game's Wine wrapper, the Windows Steam, the game's files,
its saves and its Steam sign-in stay in each account. A second account downloads each game again and signs in
to Steam itself. Sharing game files between accounts is a different subject (file ownership inside a Wine
prefix, and Steam's licence terms) and is not planned.

## 1. What is true today

**1.1 The app is built per account, by a compile.** `common/make-launcher-app.sh` compiles
`common/launcher-window.swift` on the player's Mac (`:72`) into `$HOME/Applications` (`:26`); `--dest` builds
somewhere else, for tests (`:35`). It replaces only its own app (`own_app`, `:47-54`). Its exit codes are
0 built, 1 refused, 2 a wrong option, 3 skipped (`:13-15`). [record]

**1.2 Who runs the builder.** [record]

| Caller | Line | How |
|---|---|---|
| `common/install-launcher.sh` | `:162` | no option; a failure is exit 1; then it opens `$HOME/Applications/14unch3r.app` (`:177`) |
| `cities-skylines-2/scripts/setup.sh` | `:559-569` | no option; on 0 it writes the launcher's stamp, otherwise `launcher_stays` |
| `surviving-mars-relaunched/scripts/setup.sh` | `:273-274` | no option, or `--dest` beside the game's app when `SM_APP` is set |
| `common/update-games.sh` | `:187` | not directly: it runs `install-launcher.sh` with no argument |

The two games' `scripts/install.sh` only test that the builder's file is there
(`cities-skylines-2/scripts/install.sh:112`, `surviving-mars-relaunched/scripts/install.sh:230`), and
`surviving-mars-relaunched/make-app.sh:193` only names it in a hint. None of the three runs it.

**1.3 The app holds one account's path.** After the build the builder writes the key `L1UpdateDir` into the
app's `Info.plist`: the installing account's update folder as an absolute path, taken from `common/paths.sh`
(`common/make-launcher-app.sh:130-138`; the rule is `common/paths.sh:16`, `:19`, `:32`). The window reads the
key (`common/launcher-window.swift:923-927`) and uses it unless `--update-dir` is given (`:1974`). A second
account that opened this app would be sent to the first account's folder. [record]

**1.4 The window looks in the running account's `~/Applications`, and beside itself.** `windowFolders()`
returns `$HOME/Applications` and the folder that holds the app (`common/launcher-window.swift:352-360`); the
comment says "Not /Applications: no builder writes there by default" (`:340-341`). An app that ran from
`/Applications` would therefore read every app in `/Applications` for the project's marker. [record]

**1.5 An account without the update tool cannot install a game from the window.** The tool is
`<update folder>/updates.sh`, a regular file (`common/launcher-window.swift:914-920`); each setup deploys it
(`common/install-launcher.sh:131-134`). With no tool, a click on a game that is not set up answers `.guide`
(`:848`). The window runs the tool with `L1_UPDATE_DIR` set to the folder the tool lies in (`:932`), and the
tool, run with no `L1_UPDATE_DIR`, also takes its own folder (`common/updates.sh:539`). So a copy of the tool
inside an app would, as the code stands, keep its record inside the app. [record]

**1.6 What is kept per account.** In `~/Library/Application Support/1launcher/_update/`: the stamps
`installed/<Steam app ID>` and `launcher` (`common/updates.sh:171`, `:194`, `:212-213`), `offer`, `tried`,
`notes.md`, `noted`, `off`, the locks `updating` and `installing` with `installing-game`, and the deployed
`updates.sh` (root `CLAUDE.md`, the list of places outside the repo). The launcher's stamp counts in the
account's state: the lowest version among it and the games decides `ready` or `current`
(`common/updates.sh:296-307`). The update's driver reads it, removes it when nothing of the project is left
(`common/update-games.sh:172-175`), and rebuilds 14unch3r through `install-launcher.sh` when it is older than
the fetch (`:187`). The window's one preference, the last game started, is written through
`UserDefaults.standard` (`common/launcher-window.swift:2111`, `:2274`), so macOS keeps it per account under the
app's identifier, `local.1launcher.window` (`common/make-launcher-app.sh:28`, `:112`). The Desktop alias
`~/Desktop/14unch3r` is made by a setup on a yes (`cities-skylines-2/scripts/setup.sh:586-612`). [record]

**1.7 `/Applications`.** `drwxrwxr-x root admin` [measured: `ls -ld /Applications`]. An account in the group
`admin` can write there without a password; a standard account cannot. A bundle that one administrator copies
there belongs to that account, and a second administrator cannot replace its inner folders; a package that
Apple's Installer installs for the whole computer is written as root, after an administrator's password.
[inferred, not measured]

**1.8 Apple's tools.** The Command Line Tools are in `/Library/Developer/CommandLineTools`, one copy for all
accounts [inferred, not measured]. A ready-built 14unch3r does not take the need for them away: each game's
setup compiles the start-up progress window (`surviving-mars-relaunched/make-app.sh:121-130`). [record]

**1.9 Why it is per account today.** No builder needs a right the player does not have; the installers refuse
to run as root (`common/install-launcher.sh:47`); an app compiled on the Mac is not checked by Gatekeeper, and
a downloaded unsigned one stranded an approval at SL2 (root `CLAUDE.md`, "In progress"); and every other part
of the project is per account anyway. [record]

**1.10 What must not change** (root `CLAUDE.md`, "Published addresses"). The root `install.sh` and its words:
`install.sh launcher [<ref>]` takes a ref and nothing else, and rejects any option with exit 2
(`install.sh:90-92`). `common/install-launcher.sh`: its path, its call with no argument and the meaning of its
exit codes (`common/install-launcher.sh:23-26`, `:35`). `common/games.tsv`'s rows. `release` moves only to a
`v` tag. Installer apps are released as `installer-<n>`; a pushed `v*` or `installer-*` tag can be neither moved
nor deleted. [record]

## 2. What this plan needs from the signed-app plan

Each is a requirement on that plan's result, not a design of it.

| # | Needed | Why |
|---|---|---|
| N1 | **Nothing is written into the app after it is signed.** No `L1UpdateDir`, no file added. | A changed `Info.plist` breaks the signature [inferred, not measured]. It forces 3.2, for the per-account install as well; whichever plan is built first carries 3.2's first rule |
| N2 | **The app's version is in its `Info.plist`**: `CFBundleShortVersionString` is the release's number without the `v`. Today `CFBundleVersion` is the constant `1.0` (`common/make-launcher-app.sh:115`) | 3.4 reads it in place of a stamp |
| N3 | **One bundle identifier, fixed for good, and written in the repository.** Whether it stays `local.1launcher.window` is that plan's decision | `own_app` and `launcher_app` test it (`common/make-launcher-app.sh:53`, `common/update-games.sh:161-167`); the preference file is named after it |
| N4 | **The Team ID of the certificate, written in the repository**, and one command that says whether an app or a package is the project's, signed and notarized | 3.3's rule for "the shared copy" rests on it |
| N5 | **The app holds `games.tsv` and `updates.sh` of its own version** in `Contents/Resources`, sealed by the signature | 3.2: an account that never ran a setup has no deployed tool |
| N6 | **The app is released as an installer package** (`.pkg`, made with `productbuild`, signed with a Developer ID Installer certificate, notarized, the ticket stapled), not only as a ZIP or a disk image; with a Distribution file whose `domains` element can be set as 3.1 needs; with the app's component marked not relocatable; with one package identifier, fixed | 3.1. A copy by hand into `/Applications` belongs to one administrator (1.7) |
| N7 | **A fixed form for the package's address** on a release's page, which a script can build from a version | 3.5 fetches it |
| N8 | **The app is not sandboxed**: it reads `~/Applications`, runs `/bin/bash` with the tool, and opens Terminal | [inferred, not measured] that the hardened runtime notarization asks for allows this |
| N9 | **What `install.sh launcher` does once a signed app exists**: fetch the built app, or go on compiling | 3.1's second route and AD2 are written for either; AD2 is decided after N9 |

## 3. Design

### 3.1 The option

**Through Apple's Installer.** The Distribution file of a product archive may hold one `domains` element, a
child of `installer-gui-script`, with three attributes: `enable_anywhere`, `enable_currentUserHome` and
`enable_localSystem`. Apple's reference says of `enable_currentUserHome`: "A home directory installation is
done as the current user (not as `root`), and it cannot write outside of the home directory." Without the
element, `enable_currentUserHome` is false and `enable_localSystem` is true. [record: Apple, Distribution
Definition XML Schema Reference, in the documentation archive at `developer.apple.com`, fetched 2026-12-01]

The package is built with `enable_anywhere="false" enable_currentUserHome="true" enable_localSystem="true"`
and the install location `/Applications`. Installer then shows its own pane with "Install for all users of
this computer" and "Install for me only"; the first asks for an administrator's password and writes
`/Applications/14unch3r.app` as root, the second writes `~/Applications/14unch3r.app` as the player.
[inferred, not measured: the pane's words, that it is shown on macOS 14 to 27, and that the home install lands
in `~/Applications`. Probe AP1.]

`pkgbuild`'s component key `BundleIsRelocatable` makes Installer "search for and update the bundle when it has
been relocated"; it "defaults to false" for packages built on macOS 27 and later. [measured: `man pkgbuild` on
the Studio.] It is set to false in the component's property list whatever the build Mac: with it true, an
install "for all users" on a Mac that holds a copy in `~/Applications` could be written over that copy
instead. [inferred, not measured. Probe AP2.]

**Through the pasted line.** `install.sh launcher` takes no option (1.10), and `install-launcher.sh` takes no
argument. Three ways (AD2): a question asked in Terminal by `install-launcher.sh`; a new published word or
option, which can never be withdrawn and which the `install-launcher.sh` of an older ref would not know; or no
route at all, the package's page being the only way to the shared copy. **Recommended: the question.** It is
asked only when all of these hold: standard input is a terminal (the pattern of the Desktop question,
`cities-skylines-2/scripts/setup.sh:592-594`); the run is not an update (`L1_UPDATE`,
`common/install-launcher.sh:20`); the account is in the group `admin`; no shared copy is there yet. Its default
is No. On a yes the script fetches the release's package (N7), checks it (N4), opens it in Installer and ends
with exit 0 and a line that says Installer has the rest: it never copies into `/Applications` itself and never
calls `sudo`. `L1_ALL_ACCOUNTS=0` or `1` answers in the question's place, for tests only, and is not written in
a guide. Nothing published is added, and the exit codes keep their meaning.

### 3.2 What the app finds when it runs, in any account

1. **The update folder.** `--update-dir` wins, as now. Then `L1UpdateDir`, when the app's `Info.plist` has it:
   only a compiled app does, and it keeps working as it does today. Otherwise the running account's default,
   `$HOME/Library/Application Support/1launcher/_update`, with `$HOME` read as `windowFolders()` reads it
   (`common/launcher-window.swift:353-354`). The spelling is the third one beside `common/paths.sh:16` and
   `common/updates.sh:462`; `common/test-paths.sh` holds the three equal.
2. **The tool.** In a signed app: the app's own `Contents/Resources/updates.sh` (N5), always; it is the
   app's version and no account can change it. In a compiled app: `<update folder>/updates.sh`, as now.
   `askUpdate` passes the update folder as `L1_UPDATE_DIR`, and no longer the tool's own folder (`:932`). A tool
   run from inside an app with no `L1_UPDATE_DIR` refuses, where today it would take its own folder
   (`common/updates.sh:539`).
3. **The record's folder for an account that has none.** The tool makes `_update` when it first writes there,
   as a folder of the account's own that only it can write to, by the rule the installer uses
   (`common/install-launcher.sh:81`, `:122`). The window itself writes nothing but its preference.
4. **Where the tiles come from.** `$HOME/Applications`, as now. The app's own folder is added only when it is
   not `/Applications`: games are never there, and a marker in an app that any administrator put there would
   otherwise become a tile in every account.
5. **A deployed `updates.sh`** stays in each account that set up a game: the games' launchers call it for the
   notice (root `CLAUDE.md`, the built-in update). The signed app does not read it.

### 3.3 One copy

**"The shared copy"** is `/Applications/14unch3r.app` when it is a real folder, owned by root, carries the
identifier of N3 and passes the check of N4. Anything else of that name is not the shared copy; it is left
alone, and nothing here writes to it.

- **The builder.** `common/make-launcher-app.sh` with no `--dest`, on a Mac with the shared copy, builds
  nothing, says "14unch3r is installed for every account of this Mac; no copy is made for this account" and
  exits with a new code, 4. With `--dest` it builds as now. The builder's codes are not a published contract
  (1.10 names only `install-launcher.sh`'s).
- **The setups** take 4 as "nothing to build": no `launcher_stays` line, and the account's stamp
  `_update/launcher` is removed, since it records a copy that no longer counts.
- **`install-launcher.sh`** on a Mac with the shared copy: deploys the tool as now, builds nothing, removes the
  stamp, opens the shared copy, exit 0.
- **The account's own older copy.** When the shared copy is there and `~/Applications/14unch3r.app` is the
  builder's own app (`own_app`), the script that notices moves it into `~/.Trash` under its name with a time
  stamp, and says so. It is never deleted. If the move fails, it is left, and the line says to move it by
  hand. [inferred, not measured: that a script started from Terminal may move a folder into `~/.Trash` on
  macOS 27 without a question from macOS. Probe AP3. No script of the project moves anything to the Trash
  today.]
- **The Desktop alias.** An alias made for the per-account copy follows it into the Trash [inferred, not
  measured]. The window's `--alias` mode says whether the alias is the project's
  (`common/launcher-window.swift:1893-1899`); only then is it replaced by one for the shared copy. AP3 measures
  this too.
- **Other accounts' copies** cannot be touched and are not looked for. Each is handled when that account next
  runs a setup, an update or the pasted line. Until then that account has two apps of the name; Spotlight
  shows both to that account only, and which one a double-click on a game's tile or Spotlight opens is not
  decided by the project [inferred, not measured]. A compiled copy that starts while the shared copy is there
  says one line at its foot: that 14unch3r is now installed for every account and this copy can go to the
  Trash.

### 3.4 The version of the shared copy

The shared copy's version is the app's own (N2). No account's `_update/launcher` records it, and the state
rule of `common/updates.sh` (`:296-307`) is not changed: an account's state is decided by its games alone, so
an account that cannot update the shared copy is not held at `ready` by it. Backward compatibility: a stamp
left by an older copy is removed by 3.3; a tree of an older version that still writes one writes it only
after a build, and its builder does not know the shared copy, so on such a Mac `install.sh launcher <old ref>`
builds a second, per-account copy. That is said in the guide, not prevented.

The window compares its own version with the offered one (`offer`, which the tool already fetches once a day)
and shows what follows in 3.5. Until the shared copy is updated, its `games.tsv` is its own version's: a game
added by a later release appears as a tile only after an administrator updated the app.

### 3.5 Updating the shared copy

Only an administrator can. The update's driver gains a branch before `the_launcher`'s rebuild
(`common/update-games.sh:170-187`): with the shared copy there, it never runs `install-launcher.sh` for a
rebuild.

- **An account in `admin`:** when the shared copy is older than the fetch, the driver fetches that version's
  package (N7), checks it (N4) and opens it in Installer, with a closing line that says so. Installer asks
  for the password. The driver does not wait for Installer.
- **A standard account:** the driver updates the account's games and leaves the app. Its closing line and the
  window's foot line say: "14unch3r itself is installed for every account. An administrator of this Mac
  updates it." This does not count as "left" (`LEFT`, `:179`), so the update still ends "Everything is up to
  date" for what the account can change (AD5).
- **The window**, in a shared copy older than the offer: a foot line with those words, and for an
  administrator a button that does what the driver's branch does.

Alternatives (AD4): the Sparkle framework would replace a root-owned app after one password. It is a new
dependency (needs James's word), a second update mechanism beside the built-in one, and it adds a feed address
and a signing key that must be kept for good. Or no mechanism: a line with the package's address. **Recommended:
the package opened in Installer.**

### 3.6 Removing it, and going back

- **Remove for all accounts:** an administrator moves `/Applications/14unch3r.app` to the Trash (Finder asks
  for the password, the copy being root's), and may forget the receipt with
  `sudo pkgutil --forget <the identifier of N6>`. [inferred, not measured: that a later install works with the
  receipt left in place.] Each account's `_update`, preference file and Desktop alias stay until that account
  removes them; the guide lists them.
- **Back to one copy per account:** remove the shared copy, then, in each account that wants 14unch3r, open
  the package and choose "Install for me only", or paste the launcher's line.
- **The feature itself** cannot be recalled once a package is published: a shared copy may stay on a Mac for
  years. So the rule of 3.3 and the branch of 3.5 stay in the code for as long as the project ships anything.

## 4. Steps (none before "Depends on" is met and the plan is checked)

- **A0. Probes** AP1 to AP3 (section 7), with a package signed by the signed-app plan's tools. Their results
  are folded in before A1.
- **A1. Run-time resolution** (3.2): the window's update folder and tool; `askUpdate`; the tool's refusal;
  `common/test-paths.sh`. May already be built by the signed-app plan (N1).
- **A2. The package's Distribution file and component property list** (3.1), in whatever script the signed-app
  plan gives for the package.
- **A3. One copy** (3.3): the shared-copy test as one function in one file, read by the builder, both setups,
  `install-launcher.sh` and the driver; the builder's exit 4; the move to the Trash; the alias.
- **A4. The version and the update** (3.4, 3.5): the window's foot line and button; the driver's branch.
- **A5. The question** in `install-launcher.sh` (3.1, AD2).
- **A6. Documents:** the root `CLAUDE.md` (the list of places outside the repo gains
  `/Applications/14unch3r.app`, written only by Apple's Installer, before anything is released that writes it;
  "Published addresses" gains the package's identifier and what section 9 names), the guides, `CHANGELOG.md`.
- **A7. Live steps** AL1 to AL6, then the release by the gate (`common/check-release-move.sh`), on James's
  word.

## 5. Decisions for James

| # | Question | Options | Recommended |
|---|---|---|---|
| AD1 | How does the shared copy get into `/Applications`? | (a) only by Apple's Installer, from the signed package, as root; (b) also by a copy an administrator's script makes, owned by that account | (a). With (b) one administrator can change what every other account runs, and a second administrator cannot update it (1.7) |
| AD2 | How does the pasted line offer it? | (a) a question in Terminal, default No, which on a yes opens the package in Installer; (b) a new published word or option; (c) not at all: the package's page only | (a), decided after N9. (b) can never be withdrawn; (c) hides the option from the route the guides lead with |
| AD3 | Which install is the default? | (a) for this account; (b) for every account | (a): it needs no password and is what every Mac has today |
| AD4 | How is the shared copy updated? | (a) the new package, fetched, checked and opened in Installer; (b) Sparkle; (c) a line with the address | (a) |
| AD5 | Does a standard account's update end "Everything is up to date" when the shared copy is behind? | (a) yes, with one line that names the administrator's part; (b) no: "Not everything was updated", exit 3 | (a): the account did all it can |
| AD6 | The account's own older copy, when the shared copy is there | (a) moved to the Trash by the next setup, update or pasted line, and said; (b) left, with a line; (c) asked each time | (a), if AP3 shows the move raises no question from macOS; otherwise (b) |
| AD7 | May a checkout's setup still build a per-account copy beside a shared one? | (a) no, unless `--dest` is given; (b) yes, always | (a): two copies in one account is the state 3.3 exists to end |
| AD8 | On which Macs are AL2 to AL5 run? | (a) the family iMac, in its owner's account and a second account, on the owner's word; (b) a new account on the Studio | (a). LFD15 keeps new accounts off the Studio (`docs/plans/launcher-first-install.md:2366`) |
| AD9 | A new place outside the repository: `/Applications/14unch3r.app` | yes or no | Yes, written by Apple's Installer only; recorded in the root `CLAUDE.md` in step A6 |

## 6. Tests

All of these run without a certificate. A signed app is stood in for by a folder built with `--dest` whose
"is the project's, signed" answer comes from a stub of N4's command, and the shared copy's place by a variable
that only the tests set. Each mutant is applied to the real source and seen red, then put back.

| # | File | What it shows | Mutant that must turn it red |
|---|---|---|---|
| AT1 | `common/test-launcher-window.sh` | `--update-tool` with no `L1UpdateDir` and `HOME` set to a scratch folder prints the tool for that home; with the key, the key's folder; `--update-dir` wins over both | the default folder is taken from `NSHomeDirectory()`; the key is ignored |
| AT2 | `common/test-launcher-window.sh` | a stand-in signed app run with two different `HOME`s reads and writes each home's `_update` and nothing inside the app (the app's tree is listed before and after) | `askUpdate` passes the tool's own folder as `L1_UPDATE_DIR` |
| AT3 | `common/test-updates.sh` | the tool, run from a `Contents/Resources` folder with no `L1_UPDATE_DIR`, refuses and writes nothing | the refusal removed |
| AT4 | `common/test-launcher-window.sh` | `--grid` of a home with no `_update`: a game that is not set up answers `ask-install`, not `guide` | the bundled tool is not looked for |
| AT5 | `common/test-launcher-window.sh` | an app whose own folder is the stand-in for `/Applications` lists no app of that folder | the own folder is always added |
| AT6 | `common/test-make-launcher-app.sh` | with a shared copy: no `--dest` builds nothing and exits 4; `--dest` builds; a root-owned folder that fails N4's check is not a shared copy | exit 0 in place of 4; the ownership test dropped; the check dropped |
| AT7 | both `scripts/test-setup.sh`, `common/test-install-launcher.sh` | on exit 4: no "stays at" line, the stamp `launcher` is gone, the per-account copy is in the scratch Trash under a new name, a wrapper of the same name is not moved | the stamp kept; the copy deleted in place of moved; `own_app` not asked |
| AT8 | `common/test-update-games.sh` | with a shared copy older than the fetch: `install-launcher.sh` is not run; an account in `admin` (a stub of `id`) gets the package fetched, checked and handed to a stub of `open`; a standard one gets the line, and the run ends "Everything is up to date", exit 0 | the branch removed; the check skipped before `open`; the standard case counted in `LEFT` |
| AT9 | `common/test-install-launcher.sh` | the question: not asked without a terminal, under an update, for a standard account, or with a shared copy there; No builds as today; Yes opens the package and copies nothing; any argument is still exit 2 | each of the four conditions dropped, one at a time; Yes copies the app itself |
| AT10 | `common/test-updates.sh`, `common/test-launcher-window.sh` | the state of an account with games at the offered version and a shared copy behind it is `current`; the window's foot line names the administrator | the app's version entered into the lowest version |
| AT11 | `common/test-bootstrap.sh` | `install.sh launcher --anything` is still refused with exit 2 | (existing case; kept green) |

Not testable without the certificate, and so left to the live steps: Installer's pane, the ownership of what
it writes, Gatekeeper's answer, and the signature after a second account ran the app.

## 7. Probes and live steps (each on James's word)

No name of a person and no host name is written into any record of these steps: "the family iMac", "its
owner", "the second account". Captures are of the window's region only and stay in the workspace.

**Probes, before A1, on the Studio, with a signed test package:**

- **AP1.** Open the package in Installer on macOS 27: is the pane shown, with which words; where does each
  choice write; who owns the result. Not installed for all users on the Studio unless James says so: the
  pane's words can be read and the install cancelled.
- **AP2.** With a copy in `~/Applications` and `BundleIsRelocatable` false, then true: where "for all users"
  writes. In a scratch volume or on the family iMac, not in the Studio's `/Applications`.
- **AP3.** A script started from Terminal moves a folder into `~/.Trash`: does macOS ask; does a Desktop
  alias follow the moved app.

**Live steps, on the family iMac (AD8), in order:**

- **AL1.** The owner's account, with a per-account compiled copy present: the pasted line, Yes to the
  question, "Install for all users". Pass: `/Applications/14unch3r.app` is root's and passes N4's check; the
  owner's old copy is in the Trash; the app opens and lists the owner's games.
- **AL2.** The second account, standard, which never held the project: 14unch3r is found by Spotlight, opens
  with no question from Gatekeeper, shows every game as not set up, and a click installs one in that account.
  Pass: the game's files and `_update` are in the second account's home; nothing in the owner's home or in the
  app changed (`codesign --verify` still passes).
- **AL3.** Both accounts, one after the other with fast user switching: each sees its own games, last game
  and update state.
- **AL4.** With a shared copy one version behind: the standard account's Update updates its game, ends
  "Everything is up to date", and the window names the administrator; the owner's Update opens Installer, and
  after the password the app is the new version for both.
- **AL5.** Removal by 3.6, then "Install for me only" in the owner's account: the second account has no
  14unch3r, and its game still starts from its own app.
- **AL6.** On the Studio, in its own account: the package, "Install for me only", over the compiled copy.
  Pass: one app, in `~/Applications`, signed; the games start. This is the default route's check and needs no
  second account.

## 8. Exit criteria

1. AT1 to AT11 pass, every mutant in the table was applied and seen red, and every other test file passes on
   the same commit.
2. AP1 to AP3 were run and their results are in this plan in place of each "[inferred, not measured]" they
   settle.
3. AL1 to AL6 passed, or James said in words which one the release goes without.
4. No published word, path or exit code of 1.10 changed: `common/test-bootstrap.sh` and
   `common/test-install-launcher.sh` hold the old cases unchanged.
5. The root `CLAUDE.md` names `/Applications/14unch3r.app` and the package's identifier before the release
   that writes them; the guides say what each choice does, who can update a shared copy, and how to remove it.
6. A Mac that never chooses the option behaves as before in every test and in AL6.
7. An as-built header on this plan, and its tracking issue closed.

## 9. What becomes published, and can never be withdrawn

The package's identifier (N6) and the form of its address (N7), both the signed-app plan's; the place
`/Applications/14unch3r.app` and the rule of 3.3 for what counts as the shared copy; the rule that a shared
copy is updated only by a package of the same identifier and Team ID. No new word of `install.sh` and no new
argument of `install-launcher.sh`.

## 10. Rollback

- **Before a release:** revert the commits; nothing outside the repository was written except by the live
  steps, which 3.6 undoes on each Mac.
- **After a release:** a later release may stop offering the option (the question removed, the package built
  with `enable_localSystem="false"`). Shared copies already installed keep working and keep being updated by
  3.5, which stays (3.6). A Mac goes back by 3.6.
- **A bad package** gets a successor, as a wrong release does (root `CLAUDE.md`, "Releases"); a tag is never
  moved.

## 11. Files this plan would touch

`common/launcher-window.swift`, `common/make-launcher-app.sh`, `common/install-launcher.sh`,
`common/update-games.sh`, `common/updates.sh`, `common/paths.sh` (a comment only),
`cities-skylines-2/scripts/setup.sh`, `surviving-mars-relaunched/scripts/setup.sh`, the tests of section 6,
the signed-app plan's package script, the root `CLAUDE.md`, `README.md`, both install guides, `CHANGELOG.md`.
Not touched: the root `install.sh`, `common/games.tsv`, the games' launchers and `scripts/install.sh`.

## What this draft could not verify

- Every line marked [inferred, not measured]: Installer's pane and where each choice writes (AP1); relocation
  (AP2); the move to the Trash and the alias (AP3); ownership in `/Applications` after a copy by hand (1.7);
  that a changed `Info.plist` breaks a signature (N1); the hardened runtime (N8); the receipt (3.6); which of
  two copies macOS opens (3.3).
- Apple's reference for `domains` is in the documentation archive; whether a newer page supersedes it was not
  looked for.
- Whether the signed app keeps the identifier `local.1launcher.window`, and what `install.sh launcher` does
  once a built app exists (N3, N9): both belong to a plan that is not written.
- Sparkle was not opened; what 3.5 says of it is general knowledge. [inferred, not measured]
- No test and no script was run for this draft. The two measurements are `ls -ld /Applications` and
  `man pkgbuild` on the Studio.

## Review log

Not yet checked; not to be built before the signed 14unch3r (see Depends on).

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|

Key paths this plan depends on: `install.sh`, `common/install-launcher.sh`, `common/make-launcher-app.sh`,
`common/launcher-window.swift`, `common/updates.sh`, `common/update-games.sh`, `common/paths.sh`, both games'
`scripts/setup.sh`, and the signed-app plan when it exists.
