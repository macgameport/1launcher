#!/bin/bash
# signed-get.sh: how a setup from a release brings the signed 14unch3r (docs/plans/launcher-in-applications.md,
# 3.1): the test of "from a release", the test of "a copy built on this Mac", and the fetch, which tests the
# release's image and puts the app into an Applications folder. Read with `.` after common/updates.sh and
# common/signed-app.sh; it defines functions, sets no trap in the shell that reads it, reads nothing from the
# environment but what those two files read, and is safe under set -eu.
#
#   l1s_from_release <tree>          "<tag>TAB<commit>" and 0 when this run was fetched from a release and <tree> is
#                                    that release's; or 1. The one test of "from a release".
#   l1s_compiled                     0 when ~/Applications/14unch3r.app is a copy built on this Mac
#   l1s_get <tag> <commit> <folder>  fetches the image of <tag>, tests it, and puts the app at <folder>/14unch3r.app.
#                                    It prints the app's path and returns 0; or one sentence and 1; or one sentence
#                                    and 2, which means: <folder> cannot be written to, try another.
#
# l1s_get asks nothing and never replaces anything. A signed copy that is at the name already, or that comes while
# it runs, is the answer; anything else by that name is left and said. It builds the copy in a hidden folder inside
# <folder> and renames it into place, then finds out by the copy's inode whether the name was taken in between,
# and undoes its own half. Its whole body runs in a subshell with traps of its own, so the caller's traps stand,
# and every way out detaches the image and removes what the run made.
#
# A run marks its two folders, the hidden one and the download's, with its process number (a file `pid`). A later
# run removes the leftovers of a killed one, in <folder> and in the temporary folder, and leaves a folder whose
# mark names a process that is still going. The mark is written by a redirect, never read through $( ): the
# subshell's own number is not $$ (that is the caller's), and through a command substitution it comes out as the
# number of a process that has ended whenever the function is itself called inside $( ).
#
# The address and the protocol are plain assignments, as in common/check-release-move.sh, whose sixth question
# makes the same fetch and the same tests at every release; common/test-signed-get.sh holds the two equal. No
# variable of the environment names them. It refuses L1_CODESIGN without L1_APPLICATIONS: a test's stand-in for
# codesign must never decide what goes into the real /Applications.

l1s_from_release() {   # <tree>
  local PATH=/usr/bin:/bin:/usr/sbin:/sbin ref="${L1_FETCHED_REF:-}" commit="${L1_FETCHED_COMMIT:-}" v
  [[ "$commit" =~ $_L1U_COMMIT ]] || return 1
  v="$(l1u_version_of "${1:-}/CHANGELOG.md")" || return 1   # it prints nothing but a version
  { [ "$ref" = release ] || [ "$ref" = "$v" ]; } || return 1   # the branch, or the tag this tree is
  printf '%s\t%s\n' "$v" "$commit"
}

l1s_compiled() {
  local PATH=/usr/bin:/bin:/usr/sbin:/sbin app="$HOME/Applications/14unch3r.app"
  { [ -d "$app" ] && [ ! -L "$app" ]; } || return 1
  { [ ! -e "$app/Contents/SharedSupport" ] && [ ! -L "$app/Contents/SharedSupport" ]; } || return 1   # a Wine wrapper
  [ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist" 2>/dev/null)" = "$L1S_ID" ] || return 1
  ! l1s_check "$app" "$L1S_TEAM"
}

_l1s_num_le() {   # <a.b.c> <x.y.z>: 0 when the first is not above the second, number by number
  local a b i x y
  IFS=. read -r -a a <<< "$1"; IFS=. read -r -a b <<< "$2"
  for i in 0 1 2; do
    x="${a[$i]:-0}"; y="${b[$i]:-0}"
    { [[ "$x" =~ ^[0-9]{1,6}$ ]] && [[ "$y" =~ ^[0-9]{1,6}$ ]]; } || return 1
    [ "$((10#$x))" -lt "$((10#$y))" ] && return 0
    [ "$((10#$x))" -gt "$((10#$y))" ] && return 1
  done
  return 0
}

l1s_get() (   # <tag> <commit> <folder>
  set +e
  PATH=/usr/bin:/bin:/usr/sbin:/sbin
  IMAGES="https://github.com/macgameport/1launcher/releases/download" PROTO="=https"
  tag="${1:-}"; commit="${2:-}"; F="${3:-}"; F="${F%/}"
  tmp="${TMPDIR:-/tmp}"; tmp="${tmp%/}"
  DL=""; H=""; IN=0; INO=""; me=""; t="$F/14unch3r.app"
  cleanup() {   # every way out: the image detached, the download folder gone, the hidden folder emptied from inside
    [ -n "$DL" ] && [ -d "$DL/mnt" ] && /usr/bin/hdiutil detach "$DL/mnt" -force -quiet > /dev/null 2>&1
    [ -n "$DL" ] && /bin/rm -rf "$DL" 2> /dev/null
    if [ "$IN" = 1 ]; then
      /usr/bin/find -x . -mindepth 1 -delete 2> /dev/null
      IN=0; cd /; /bin/rmdir "$H" 2> /dev/null
    fi
    return 0
  }
  trap cleanup EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; trap 'exit 129' HUP
  look() {   # the name: a signed copy there is the answer; anything else by that name is left as it is
    if [ -e "$t" ] || [ -L "$t" ]; then
      if l1s_check "$t" "$L1S_TEAM"; then printf '%s\n' "$t"; exit 0; fi
      echo "Something named 14unch3r is in $F and is not the signed one; it was left as it is. Move it to the Trash, then run this again."; exit 1
    fi
  }
  held() {   # <folder>: 0 when its mark names a process that is still going (kill -0 of 0 and of -1 return 0)
    local n=""
    { [ -f "$1/pid" ] && [ ! -L "$1/pid" ]; } || return 1
    { IFS= read -r n < "$1/pid"; } 2> /dev/null
    { [[ "$n" =~ ^[0-9]{1,9}$ ]] && [ "$((10#$n))" -gt 1 ]; } || return 1
    kill -0 "$((10#$n))" 2> /dev/null
  }
  sweep() {   # <folder>: what a killed run of this account left is removed; anything else is left
    { [ -d "$1" ] && [ ! -L "$1" ]; } || return 0
    [ "$(/usr/bin/stat -f %u "$1" 2> /dev/null)" = "$me" ] || return 0
    held "$1" && return 0
    if [ -d "$1/mnt" ] && [ ! -L "$1/mnt" ]; then /usr/bin/hdiutil detach "$1/mnt" -force -quiet > /dev/null 2>&1; fi
    ( cd "$1" 2> /dev/null && /usr/bin/find -x . -mindepth 1 -delete 2> /dev/null )
    /bin/rmdir "$1" 2> /dev/null
    return 0
  }

  # 1. refusals
  me="$(/usr/bin/id -u)"
  [ "$me" != 0 ] || { echo "The signed 14unch3r is not fetched as root."; exit 1; }
  if [ -n "${L1_CODESIGN:-}" ] && [ -z "${L1_APPLICATIONS:-}" ]; then echo "A stand-in for codesign is set (L1_CODESIGN) and L1_APPLICATIONS is not: nothing is fetched."; exit 1; fi
  { [[ "$tag" =~ $_L1U_VER ]] && [[ "$commit" =~ $_L1U_COMMIT ]]; } || { echo "The signed 14unch3r is fetched for a version like v0.5.0 and a commit of 40 digits."; exit 1; }
  [ "${F#/}" != "$F" ] || { echo "The folder for 14unch3r is named by its full path, from /."; exit 1; }   # the body changes folder
  { [ -d "$F" ] && [ ! -L "$F" ]; } || { echo "$F is not a folder."; exit 1; }

  # 2. a look at the name
  look

  # 3. leftovers of a killed run, in the folder and in the temporary folder
  for d in "$F"/.14unch3r-get.*; do sweep "$d"; done
  for d in "$tmp"/14unch3r-dl.*; do sweep "$d"; done

  # 4. the hidden folder, before anything is fetched; from here the copy is named only by a relative path
  H="$(/usr/bin/mktemp -d "$F/.14unch3r-get.XXXXXX" 2> /dev/null)" || { echo "$F cannot be written to."; exit 2; }
  cd "$H" 2> /dev/null || { /bin/rmdir "$H" 2> /dev/null; echo "$F cannot be written to."; exit 2; }
  IN=1
  { /bin/sh -c 'echo $PPID' > ./pid; } 2> /dev/null || { echo "The fetch of the signed 14unch3r could not mark its folder in $F."; exit 1; }

  # 5. the fetch: curl's own exit must be 0 and the answer's code 200
  DL="$(/usr/bin/mktemp -d "$tmp/14unch3r-dl.XXXXXX" 2> /dev/null)" || { echo "No folder for the download of 14unch3r could be made."; exit 1; }
  /bin/cp ./pid "$DL/pid" 2> /dev/null || { echo "The fetch of the signed 14unch3r could not mark its download folder."; exit 1; }
  code="$(/usr/bin/curl -q -sS -L --proto "$PROTO" --tlsv1.2 --max-redirs 5 --connect-timeout 10 --max-time 120 --max-filesize 52428800 \
    -o "$DL/14unch3r.dmg" -w '%{http_code}' "$IMAGES/$tag/14unch3r.dmg" 2> /dev/null)"; rc=$?
  case "$rc:$code" in
    0:200) ;;
    *:404) echo "The release $tag has no 14unch3r.dmg (GitHub answered 404)."; exit 1 ;;
    63:*) echo "The 14unch3r.dmg of the release $tag is over 50 MB and was not fetched (curl 63)."; exit 1 ;;
    0:*) echo "GitHub answered $code for the 14unch3r.dmg of the release $tag."; exit 1 ;;
    *) echo "The signed 14unch3r of $tag could not be fetched (curl $rc)."; exit 1 ;;
  esac
  size="$(/usr/bin/stat -f %z "$DL/14unch3r.dmg" 2> /dev/null)" || size=0
  { [ "$size" -gt 0 ] && [ "$size" -lt 52428800 ]; } || { echo "What GitHub sent as the 14unch3r.dmg of $tag is empty or not under 50 MB."; exit 1; }

  # 6. the image's signature, before it is attached
  l1s_check_image "$DL/14unch3r.dmg" "$L1S_TEAM" || { echo "The image of $tag is not signed as 14unch3r's images are."; exit 1; }

  # 7. attach
  /bin/mkdir "$DL/mnt" 2> /dev/null || { echo "The image of $tag could not be opened."; exit 1; }
  /usr/bin/hdiutil attach -quiet -nobrowse -readonly -noautoopen -mountpoint "$DL/mnt" "$DL/14unch3r.dmg" < /dev/null > /dev/null 2>&1 \
    || { echo "The image of $tag could not be opened."; exit 1; }

  # 8. the item, tested where it is mounted: a bad app is never written into the folder
  { [ -d "$DL/mnt/14unch3r.app" ] && [ ! -L "$DL/mnt/14unch3r.app" ]; } || { echo "The image of $tag holds no 14unch3r.app that is a folder."; exit 1; }
  l1s_notarized "$DL/mnt/14unch3r.app" "$L1S_TEAM" || { echo "The 14unch3r in the image of $tag is not the signed, notarized one."; exit 1; }

  # 9. the copy, and its tests
  /usr/bin/ditto "$DL/mnt/14unch3r.app" ./14unch3r.app > /dev/null 2>&1 || { echo "14unch3r could not be copied into $F."; exit 1; }
  l1s_notarized ./14unch3r.app "$L1S_TEAM" || { echo "The copy of 14unch3r from the image of $tag did not pass its test."; exit 1; }
  v="$(l1s_version ./14unch3r.app)" || { echo "The version of the 14unch3r in the image of $tag could not be read."; exit 1; }
  [ "${v%%$'\t'*}" = "$tag" ] || { echo "The image of $tag holds 14unch3r ${v%%$'\t'*}."; exit 1; }
  [ "${v#*$'\t'}" = "$commit" ] || { echo "The 14unch3r in the image of $tag was built from another commit."; exit 1; }
  min="$(plutil -extract LSMinimumSystemVersion raw ./14unch3r.app/Contents/Info.plist 2> /dev/null)" || min=""
  here="$(/usr/bin/sw_vers -productVersion 2> /dev/null)"
  [ -n "$min" ] || { echo "The 14unch3r of $tag does not say which macOS it needs."; exit 1; }
  _l1s_num_le "$min" "$here" || { echo "14unch3r $tag needs macOS $min or later and this Mac has ${here:-another}: see https://github.com/macgameport/1launcher/releases for the versions before it."; exit 1; }
  INO="$(/usr/bin/stat -f %i ./14unch3r.app 2> /dev/null)"
  [ -n "$INO" ] || { echo "14unch3r could not be copied into $F."; exit 1; }

  # 10. the placing: a rename within one folder, then the final path is tested
  look
  /bin/mv ./14unch3r.app "$t" 2> /dev/null
  if [ -d "$t" ] && [ ! -L "$t" ] && [ "$(/usr/bin/stat -f %i "$t" 2> /dev/null)" = "$INO" ]; then
    if l1s_check "$t" "$L1S_TEAM"; then printf '%s\n' "$t"; exit 0; fi
    /bin/mv "$t" ./14unch3r.app 2> /dev/null   # this run's copy, and it fails where it lies: back into the hidden folder
    echo "The copy of 14unch3r did not pass its test in $F; nothing was left there."; exit 1
  fi
  if [ "$(/usr/bin/stat -f %i "$t/14unch3r.app" 2> /dev/null)" = "$INO" ]; then   # the name was taken in between: the copy went inside
    /bin/mv "$t/14unch3r.app" ./14unch3r.app 2> /dev/null
    look
  fi
  if [ -e ./14unch3r.app ]; then look; echo "14unch3r could not be put into $F."; exit 1; fi
  echo "Something took the name 14unch3r in $F while this ran, and the copy is not where it should be: look behind $t."; exit 1
)
