#!/bin/bash
# signed-app.sh: the one place that holds what a signed 14unch3r is (docs/plans/signed-app.md, 3.6): who may have
# signed it, how one app is tested, and where a script looks for one. Sourced by every script that builds, replaces or
# opens 14unch3r; it defines functions and the names below, and is safe under set -eu.
#
#   l1s_requirement <team>           what the app must satisfy, as a code requirement's text
#   l1s_keys <team>                  the two texts a signed copy carries, one per line: L1Requirement (the app's, and
#                                    notarized) and L1ImageRequirement (the image's)
#   l1s_check <app> <team> [--strict]   0 when that app is a 14unch3r the team signed and nothing in it has changed
#   l1s_notarized <app> <team>       the same, strictly, and Apple has notarized it: it may ask Apple over the network
#   l1s_check_image <image> <team>   0 when that disk image is the one the team signed for the app
#   l1s_version <app>                its version with a v, TAB, its commit; only of an app that passed l1s_check
#   l1s_find                         the path of this Mac's signed copy, and 0; or 1
#
# The requirement is given to codesign with -R, which evaluates it. A signer can write any text into a bundle as its
# own requirement, so the text that codesign -d -r- prints is never compared. Without --strict a colour label of
# Finder's on the app does no harm; --strict is for a copy that was just made.
#
# The team is set since the first signed release, v0.5.0 (SA8, 2026-12-17): from then it is published for ever.
# Test variables: L1_APPLICATIONS, the system's Applications folder (default /Applications), and L1_CODESIGN.

L1S_TEAM="YQ6GN48UYN"
L1S_ID="local.1launcher.window"
_L1S_TEAM='^[A-Z0-9]{10}$'
_L1S_HEX='^[0-9a-f]{40}$'
_L1S_VER='^(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})$'

_l1s_text() {   # <identifier> <team>: Apple's form for a Developer ID: its authority's mark, then the certificate's
  [[ "$2" =~ $_L1S_TEAM ]] || return 1
  printf 'identifier "%s" and anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] exists and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and certificate leaf[subject.OU] = "%s"\n' "$1" "$2"
}

l1s_requirement() { _l1s_text "$L1S_ID" "${1:-}"; }

l1s_keys() {   # <team>
  local app
  app="$(_l1s_text "$L1S_ID" "${1:-}")" || return 1
  printf '%s and notarized\n' "$app"
  _l1s_text "$L1S_ID.dmg" "$1"
}

l1s_check() {   # <app> <team> [--strict]
  local text strict=""
  [ "${3:-}" = --strict ] && strict=--strict
  text="$(l1s_requirement "${2:-}")" || return 1
  { [ -d "$1" ] && [ ! -L "$1" ]; } || return 1
  { [ ! -e "$1/Contents/SharedSupport" ] && [ ! -L "$1/Contents/SharedSupport" ]; } || return 1   # every Wine wrapper has one
  [ "$(plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist" 2>/dev/null)" = "$L1S_ID" ] || return 1
  "${L1_CODESIGN:-/usr/bin/codesign}" --verify $strict -R="$text" "$1" > /dev/null 2>&1
}

l1s_notarized() {   # <app> <team>
  local text
  l1s_check "$1" "${2:-}" --strict || return 1
  text="$(l1s_keys "$2" | sed -n 1p)"
  "${L1_CODESIGN:-/usr/bin/codesign}" --verify --strict --check-notarization -R="$text" "$1" > /dev/null 2>&1
}

l1s_check_image() {   # <image> <team>
  local text
  text="$(l1s_keys "${2:-}" | sed -n 2p)"
  { [ -n "$text" ] && [ -f "$1" ] && [ ! -L "$1" ]; } || return 1
  "${L1_CODESIGN:-/usr/bin/codesign}" --verify --strict -R="$text" "$1" > /dev/null 2>&1
}

l1s_version() {   # <app>
  local v c
  v="$(plutil -extract CFBundleShortVersionString raw "$1/Contents/Info.plist" 2>/dev/null)" || return 1
  c="$(plutil -extract L1Commit raw "$1/Contents/Info.plist" 2>/dev/null)" || return 1
  { [[ "$v" =~ $_L1S_VER ]] && [[ "$c" =~ $_L1S_HEX ]]; } || return 1
  printf 'v%s\t%s\n' "$v" "$c"
}

l1s_find() {
  local app
  [ -n "$L1S_TEAM" ] || return 1
  for app in "${L1_APPLICATIONS:-/Applications}/14unch3r.app" "$HOME/Applications/14unch3r.app"; do
    if l1s_check "$app" "$L1S_TEAM"; then printf '%s\n' "$app"; return 0; fi
  done
  return 1
}
