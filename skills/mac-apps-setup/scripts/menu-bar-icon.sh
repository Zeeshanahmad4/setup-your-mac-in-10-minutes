#!/bin/bash
# Hides or shows a menu bar app's icon. The app is closed and opened again.
# Usage: menu-bar-icon.sh hide|show "App Name"
# Some apps turn their icon back on when they start. The script tells you if that happens.
set -euo pipefail

case "${1:-}" in hide) V=false; WANT=0 ;; show) V=true; WANT=1 ;; *) sed -n '2,4p' "${BASH_SOURCE[0]}"; exit 2 ;; esac
NAME="${2:-}"; APP="/Applications/$NAME.app"; KEY="NSStatusItem VisibleCC Item-0"
[ -n "$NAME" ] && [ -d "$APP" ] || { echo "Not found: $APP"; exit 1; }
[ "$(defaults read "$APP/Contents/Info" LSUIElement 2>/dev/null || echo 0)" = 1 ] || {
  echo "$NAME is not a menu bar app, so closing it could lose unsaved work. Stopping."; exit 1; }
ID="$(defaults read "$APP/Contents/Info" CFBundleIdentifier)"

pids() { pgrep -f "^$APP/Contents/MacOS/" || true; }
P="$(pids)"
[ -z "$P" ] || kill $P
for _ in 1 2 3 4 5 6 7 8; do [ -z "$(pids)" ] && break; sleep 1; done
[ -z "$(pids)" ] || { echo "$NAME did not close. Quit it, then try again."; exit 1; }

defaults write "$ID" "$KEY" -bool "$V"
open -g -a "$APP"
sleep 5
if [ "$(defaults read "$ID" "$KEY" 2>/dev/null || echo 1)" = "$WANT" ]; then
  echo "$NAME: set to $1. Check the menu bar."
else
  echo "$NAME changed the setting back when it opened, so this does not work for it."; exit 1
fi
