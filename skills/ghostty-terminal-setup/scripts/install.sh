#!/bin/bash
# Installs the Ghostty and zsh setup. Backs up every file it changes.
# Usage: install.sh [--dry-run]
set -euo pipefail

DRY=0
case "${1:-}" in
  --dry-run) DRY=1 ;;
  "") ;;
  *) echo "Usage: install.sh [--dry-run]"; exit 2 ;;
esac

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../config" && pwd)"
BACKUP="$HOME/Documents/terminal-backup-$(date +%Y%m%d-%H%M%S)"
PLUGINS="$HOME/.config/zsh/plugins"
GHOSTTY=/Applications/Ghostty.app/Contents/MacOS/ghostty

run() { if [ "$DRY" = 1 ]; then echo "would run: $*"; else "$@"; fi; }

backup() {
  [ -f "$1" ] || return 0
  run mkdir -p "$BACKUP"
  run cp -p "$1" "$BACKUP/$2"
}

plugin() { # name, version
  if [ -d "$PLUGINS/$1" ]; then echo "$1 is already installed"; return; fi
  run git -c advice.detachedHead=false clone -q --depth 1 --branch "$2" \
    "https://github.com/zsh-users/$1.git" "$PLUGINS/$1"
}

[ "$(uname)" = Darwin ] || { echo "This setup is for macOS only."; exit 1; }
[ -x "$GHOSTTY" ] || echo "Note: Ghostty is not in /Applications. Get it from https://ghostty.org/download"
xcode-select -p >/dev/null 2>&1 || { echo "git is needed. Run: xcode-select --install"; exit 1; }

backup "$HOME/.config/ghostty/config" ghostty-config
backup "$HOME/.config/zsh/terminal.zsh" terminal.zsh
backup "$HOME/.zshrc" zshrc

run mkdir -p "$HOME/.config/ghostty" "$PLUGINS"
run cp "$SRC/ghostty.config" "$HOME/.config/ghostty/config"
run cp "$SRC/terminal.zsh" "$HOME/.config/zsh/terminal.zsh"
plugin zsh-autosuggestions v0.7.1
plugin zsh-syntax-highlighting 0.8.0

if ! grep -qs 'config/zsh/terminal.zsh' "$HOME/.zshrc"; then
  if [ "$DRY" = 1 ]; then
    echo "would add one line to ~/.zshrc"
  else
    printf '\n# Terminal look and shortcuts\n[[ -r "$HOME/.config/zsh/terminal.zsh" ]] && source "$HOME/.config/zsh/terminal.zsh"\n' >> "$HOME/.zshrc"
  fi
fi

if [ "$DRY" = 0 ] && [ -x "$GHOSTTY" ]; then
  "$GHOSTTY" +validate-config && echo "Ghostty accepted the config."
fi
[ -d "$BACKUP" ] && echo "Backup of your old files: $BACKUP"
if [ "$DRY" = 1 ]; then echo "Dry run only. Nothing was changed."; else echo "Done. Quit Ghostty with Cmd+Q and open it again."; fi
