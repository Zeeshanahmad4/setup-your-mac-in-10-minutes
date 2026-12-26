#!/bin/bash
# Removes Apple's rarely used default apps from the Dock. The apps stay installed.
# Usage: dock-cleanup.sh [--dry-run] [--keep "Mail,Photos"] | --undo <backup.plist>
# Keeps Apps, Safari, Calendar, Notes, App Store, System Settings and every app you added yourself.
set -euo pipefail

DOMAIN="${DOCK_DOMAIN:-com.apple.dock}"   # set only for testing
PB=/usr/libexec/PlistBuddy
DRY=0; KEEP=""; UNDO=""

REMOVE='Messages|com.apple.MobileSMS
Mail|com.apple.mail
Maps|com.apple.Maps
Photos|com.apple.Photos
FaceTime|com.apple.FaceTime
Phone|com.apple.mobilephone
Contacts|com.apple.AddressBook
Reminders|com.apple.reminders
Freeform|com.apple.freeform
TV|com.apple.TV
Music|com.apple.Music
News|com.apple.news
Podcasts|com.apple.podcasts
Stocks|com.apple.stocks
Home|com.apple.Home
Books|com.apple.iBooksX
Journal|com.apple.journal
Games|com.apple.games
iPhone Mirroring|com.apple.ScreenContinuity
Keynote|com.apple.iWork.Keynote
Numbers|com.apple.iWork.Numbers
Pages|com.apple.iWork.Pages'

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --keep) KEEP="${2?--keep needs app names}"; shift ;;
    --undo) UNDO="${2:?--undo needs a backup file}"; shift ;;
    *) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 2 ;;
  esac
  shift
done

write_apps() { # plist file: puts its app list in the Dock
  defaults write "$DOMAIN" persistent-apps "$(plutil -extract persistent-apps xml1 -o - "$1")"
  [ "$DOMAIN" != com.apple.dock ] || killall Dock
}

if [ -n "$UNDO" ]; then
  [ -f "$UNDO" ] || { echo "Not found: $UNDO"; exit 1; }
  write_apps "$UNDO"; echo "Dock apps restored."; exit 0
fi

# Every name in --keep must be one this script knows
OLDIFS="$IFS"; IFS=','
for k in $KEEP; do
  k="$(echo "$k" | sed 's/^ *//;s/ *$//')"
  printf '%s\n' "$REMOVE" | grep -qi "^$k|" || { echo "Unknown app in --keep: $k"; exit 2; }
  REMOVE="$(printf '%s\n' "$REMOVE" | grep -vi "^$k|" || true)"
done
IFS="$OLDIFS"

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
defaults export "$DOMAIN" "$TMP/dock.plist"
cp "$TMP/dock.plist" "$TMP/backup.plist"
$PB -c 'Print :persistent-apps' "$TMP/dock.plist" >/dev/null 2>&1 || { echo "No Dock apps found."; exit 0; }

COUNT=0
while $PB -c "Print :persistent-apps:$COUNT" "$TMP/dock.plist" >/dev/null 2>&1; do COUNT=$((COUNT + 1)); done
REMOVED=0; i=$((COUNT - 1))
while [ "$i" -ge 0 ]; do   # last to first, so positions stay right
  id="$($PB -c "Print :persistent-apps:$i:tile-data:bundle-identifier" "$TMP/dock.plist" 2>/dev/null || true)"
  line="$(printf '%s\n' "$REMOVE" | grep -iF "|$id" | awk -F'|' -v id="$id" 'tolower($2) == tolower(id)' || true)"
  if [ -n "$id" ] && [ -n "$line" ]; then
    if [ "$DRY" = 1 ]; then echo "  would remove ${line%%|*}"; else echo "  removed ${line%%|*}"; fi
    $PB -c "Delete :persistent-apps:$i" "$TMP/dock.plist"
    REMOVED=$((REMOVED + 1))
  fi
  i=$((i - 1))
done

if [ "$REMOVED" = 0 ]; then echo "The Dock is already clean."; exit 0; fi
if [ "$DRY" = 1 ]; then echo "Dry run only. Nothing was changed."; exit 0; fi
BACKUP="$HOME/Documents/dock-backup-$(date +%Y%m%d-%H%M%S).plist"
mkdir -p "$HOME/Documents"; cp "$TMP/backup.plist" "$BACKUP"
write_apps "$TMP/dock.plist"
echo "Removed $REMOVED apps from the Dock. They are still in your Applications folder."
echo "To undo: \"$0\" --undo \"$BACKUP\""
