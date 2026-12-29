#!/bin/bash
# Applies macOS settings by category and writes an undo script.
# Usage: mac-settings.sh [--dry-run] all | trackpad screenshots menubar desktop hotcorners dock appearance windows finder scrolling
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
  echo "Screenshots: save to Desktop/Screenshots"
  [ "$DRY" = 1 ] || mkdir -p "$HOME/Desktop/Screenshots"
  set_pref any com.apple.screencapture location string "$HOME/Desktop/Screenshots"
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

windows() {
  echo "Windows: minimize into the app icon, faster animation, no recent apps, Mission Control grouped by app"
  set_pref any com.apple.dock minimize-to-application bool true
  set_pref any com.apple.dock mineffect string scale
  set_pref any com.apple.dock show-recents bool false
  set_pref any com.apple.dock expose-group-apps bool true
}

FINDER=com.apple.finder
finder_list_view() { # folder sizes, bigger text and icons in list view (these sit inside a nested setting)
  local work bak root k n=0
  if [ "$DRY" = 1 ]; then echo "  would show folder sizes, text size 14 and larger icons in list view, and restart Finder"; return; fi
  work="$(mktemp)"; bak="${UNDO%.sh}-finder.plist"
  defaults export "$FINDER" "$bak"; cp "$bak" "$work"
  for root in StandardViewSettings FK_StandardViewSettings; do
    for k in ListViewSettings ExtendedListViewSettingsV2; do
      plutil -extract "$root.$k" xml1 -o /dev/null "$work" >/dev/null 2>&1 || continue
      plutil -replace "$root.$k.calculateAllSizes" -bool true "$work"
      plutil -replace "$root.$k.textSize" -integer 14 "$work"
      plutil -replace "$root.$k.iconSize" -integer 32 "$work"
      n=$((n + 1))
    done
  done
  if [ "$n" = 0 ]; then
    echo "  skipped folder sizes: open a Finder window in list view (Cmd + 2) once, then run this again"; rm -f "$work" "$bak"; return
  fi
  defaults import "$FINDER" "$work"; rm -f "$work"
  echo "defaults import $(quote "$FINDER") $(quote "$bak"); killall Finder 2>/dev/null || true" >> "$UNDO"
  [ "$FINDER" != com.apple.finder ] || killall Finder 2>/dev/null || true
  echo "  set folder sizes, text size 14 and larger icons in list view"
}

finder() {
  echo "Finder: path and status bars, list view with folder sizes, search this folder, folders first, open Downloads, show extensions, larger sidebar, full Save window"
  finder_list_view
  set_pref any com.apple.finder ShowPathbar bool true
  set_pref any com.apple.finder ShowStatusBar bool true
  set_pref any com.apple.finder FXPreferredViewStyle string Nlsv
  set_pref any com.apple.finder FXDefaultSearchScope string SCcf
  set_pref any com.apple.finder _FXSortFoldersFirst bool true
  set_pref any com.apple.finder NewWindowTarget string PfLo
  set_pref any com.apple.finder NewWindowTargetPath string "file://$HOME/Downloads/"
  set_pref any NSGlobalDomain AppleShowAllExtensions bool true
  set_pref any NSGlobalDomain NSTableViewDefaultSizeMode int 3
  set_pref any NSGlobalDomain NSNavPanelExpandedStateForSaveMode bool true
  set_pref any NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 bool true
}

scrolling() {
  echo "Scrolling: click the scroll bar to jump to that spot"
  set_pref any NSGlobalDomain AppleScrollerPagingBehavior bool true
}

usage() { sed -n '2,3p' "${BASH_SOURCE[0]}"; }

main() {
  local all="trackpad screenshots menubar desktop hotcorners dock appearance windows finder scrolling" chosen="" a
  [ "$(uname)" = Darwin ] || { echo "macOS only."; exit 1; }
  for a in "$@"; do
    case "$a" in
      --dry-run) DRY=1 ;;
      all) chosen="$all" ;;
      trackpad|screenshots|menubar|desktop|hotcorners|dock|appearance|windows|finder|scrolling) chosen="$chosen $a" ;;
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
