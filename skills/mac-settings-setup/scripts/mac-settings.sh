#!/bin/bash
# Applies macOS settings by category and writes an undo script.
# Usage: mac-settings.sh [--dry-run] all | trackpad screenshots menubar desktop hotcorners dock appearance
set -euo pipefail

DRY=0
UNDO=""

quote() { printf '%q' "$1"; }

# set_pref <any|host> <domain> <key> <bool|int|float|string> <value>
set_pref() {
  local scope="$1" domain="$2" key="$3" type="$4" value="$5" old oldtype flag=""
  [ "$scope" = host ] && flag="-currentHost"
  if [ "$DRY" = 1 ]; then echo "  would set $domain $key = $value"; return; fi
  if old="$(defaults $flag read "$domain" "$key" 2>/dev/null)"; then
    oldtype="$(defaults $flag read-type "$domain" "$key" | awk '{print $3}')"
    case "$oldtype" in
      boolean) oldtype=bool; [ "$old" = 1 ] && old=true || old=false ;;
      integer) oldtype=int ;;
      float|string) ;;
      *) echo "  skipped $key: unexpected type $oldtype"; return ;;
    esac
    echo "defaults $flag write $(quote "$domain") $(quote "$key") -$oldtype $(quote "$old")" >> "$UNDO"
  else
    echo "defaults $flag delete $(quote "$domain") $(quote "$key") 2>/dev/null || true" >> "$UNDO"
  fi
  defaults $flag write "$domain" "$key" "-$type" "$value"
  echo "  set $key = $value"
}

trackpad() {
  echo "Trackpad: tap to click, faster pointer, three-finger drag"
  local d
  for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    set_pref any "$d" Clicking bool true
    set_pref any "$d" TrackpadThreeFingerDrag bool true
    # Three fingers now drag, so swipes move to four fingers
    set_pref any "$d" TrackpadThreeFingerHorizSwipeGesture int 0
    set_pref any "$d" TrackpadThreeFingerVertSwipeGesture int 0
    set_pref any "$d" TrackpadFourFingerHorizSwipeGesture int 2
    set_pref any "$d" TrackpadFourFingerVertSwipeGesture int 2
  done
  set_pref host NSGlobalDomain com.apple.mouse.tapBehavior int 1
  set_pref any NSGlobalDomain com.apple.mouse.tapBehavior int 1
  set_pref any NSGlobalDomain com.apple.trackpad.scaling float 2
}

screenshots() {
  echo "Screenshots: save to Pictures/Screenshots"
  [ "$DRY" = 1 ] || mkdir -p "$HOME/Pictures/Screenshots"
  set_pref any com.apple.screencapture location string "$HOME/Pictures/Screenshots"
}

menubar() {
  echo "Menu bar: battery percentage"
  set_pref host com.apple.controlcenter BatteryShowPercentage bool true
}

desktop() {
  echo "Desktop: show widgets only when you click the desktop"
  set_pref any com.apple.WindowManager StandardHideWidgets bool true
}

hotcorners() {
  echo "Hot corners: hold Cmd. Top left = all windows, bottom left = desktop"
  set_pref any com.apple.dock wvous-tl-corner int 2
  set_pref any com.apple.dock wvous-tl-modifier int 1048576
  set_pref any com.apple.dock wvous-bl-corner int 4
  set_pref any com.apple.dock wvous-bl-modifier int 1048576
}

dock() {
  echo "Dock: App Expose gesture and an Applications folder"
  set_pref any com.apple.dock showAppExposeGestureEnabled bool true
  if defaults read com.apple.dock persistent-others 2>/dev/null | grep -q '"file:///Applications/"'; then
    echo "  the Applications folder is already in the Dock"
  elif [ "$DRY" = 1 ]; then
    echo "  would add the Applications folder"
  else
    defaults write com.apple.dock persistent-others -array-add '<dict><key>tile-data</key><dict><key>arrangement</key><integer>1</integer><key>displayas</key><integer>1</integer><key>showas</key><integer>2</integer><key>file-label</key><string>Applications</string><key>file-data</key><dict><key>_CFURLString</key><string>file:///Applications/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict><key>tile-type</key><string>directory-tile</string></dict>'
    echo "  added the Applications folder (to undo, drag it out of the Dock)"
  fi
}

appearance() {
  echo "Appearance: automatic light and dark mode"
  set_pref any NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically bool true
}

usage() { sed -n '2,3p' "${BASH_SOURCE[0]}"; }

main() {
  local all="trackpad screenshots menubar desktop hotcorners dock appearance" chosen="" a
  [ "$(uname)" = Darwin ] || { echo "macOS only."; exit 1; }
  for a in "$@"; do
    case "$a" in
      --dry-run) DRY=1 ;;
      all) chosen="$all" ;;
      trackpad|screenshots|menubar|desktop|hotcorners|dock|appearance) chosen="$chosen $a" ;;
      *) usage; exit 2 ;;
    esac
  done
  [ -n "$chosen" ] || { usage; exit 2; }
  if [ "$DRY" = 0 ]; then
    UNDO="$HOME/Documents/mac-settings-undo-$(date +%Y%m%d-%H%M%S).sh"
    printf '#!/bin/bash\n# Puts back the settings from before mac-settings.sh ran.\n' > "$UNDO"
  fi
  for a in $chosen; do "$a"; done
  if [ "$DRY" = 1 ]; then echo "Dry run only. Nothing was changed."; return; fi
  echo "To undo: bash \"$UNDO\""
  echo "Log out and back in to finish."
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then main "$@"; fi
