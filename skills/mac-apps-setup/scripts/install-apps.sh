#!/bin/bash
# Installs Mac apps for developers with Homebrew. Skips apps you already have.
# Usage: install-apps.sh [--dry-run] all | ghostty vscode forel clop thock tendedero   (all = the first four)
set -euo pipefail

usage() { sed -n '2,3p' "${BASH_SOURCE[0]}"; }
BREW="$(command -v brew || true)"
[ -n "$BREW" ] || { [ -x /opt/homebrew/bin/brew ] && BREW=/opt/homebrew/bin/brew; } || true
[ -n "$BREW" ] || { [ -x /usr/local/bin/brew ] && BREW=/usr/local/bin/brew; } || true

DRY=0; APPS=""
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    all) APPS="ghostty vscode forel clop" ;;
    ghostty|vscode|forel|clop|thock|tendedero) APPS="$APPS $a" ;;
    *) usage; exit 2 ;;
  esac
done
[ -n "$APPS" ] || { usage; exit 2; }

install() { # cask, app name
  if [ -d "/Applications/$2.app" ]; then echo "$2: already installed"
  elif [ "$DRY" = 1 ]; then echo "$2: would run brew install --cask $1"
  elif [ -z "$BREW" ]; then echo "$2: needs Homebrew, see https://brew.sh"; return 1
  else "$BREW" install --cask "$1"; fi
}

for a in $APPS; do
  case "$a" in
    ghostty) install ghostty Ghostty ;;
    vscode) install visual-studio-code "Visual Studio Code" ;;
    forel) install forel Forel ;;
    clop) install clop Clop ;;
    thock) install kamillobinski/thock/thock Thock ;;
    tendedero) install tendedero Tendedero ;;
  esac
done
