#!/bin/bash
# Sets up a Mac in one go: apps, terminal, Downloads sorting, macOS settings, a clean Dock and Claude Code skills.
# Usage: ./setup.sh [--dry-run] [--yes] [--keep "Mail,Photos"]   (--keep: Dock apps to leave in place)
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=""; YES=0; KEEP=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=--dry-run ;;
    --yes) YES=1 ;;
    --keep) KEEP="${2:?--keep needs app names}"; shift ;;
    *) sed -n '2,3p' "${BASH_SOURCE[0]}"; exit 2 ;;
  esac
  shift
done
[ "$(uname)" = Darwin ] || { echo "macOS only."; exit 1; }

FAILED=""
step() { # title, command...
  local title="$1"; shift
  echo; echo "== $title"
  "$@" || { echo "!! This step did not finish: $title"; FAILED="$FAILED
  - $title"; }
}

homebrew() {
  if command -v brew >/dev/null || [ -x /opt/homebrew/bin/brew ] || [ -x /usr/local/bin/brew ]; then echo "Homebrew is installed"; return; fi
  if [ -n "$DRY" ]; then echo "would run the official Homebrew installer from https://brew.sh"; return; fi
  [ -t 0 ] || { echo "Install Homebrew from https://brew.sh first. It needs your Mac password."; return 1; }
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

forel() {
  local db="$HOME/Library/Application Support/com.lab421.forel/forel.db" bin='^/Applications/Forel.app/Contents/MacOS/' p
  if [ -f "$db" ] && [ "$(sqlite3 -readonly "$db" 'SELECT count(*) FROM watched_folders')" != 0 ]; then
    echo "Forel already has folders, so your rules are not changed"; return
  fi
  if [ -n "$DRY" ]; then echo "would open Forel once, then add 9 rules (watching stays paused)"; return; fi
  [ -d /Applications/Forel.app ] || { echo "Forel is not installed"; return 1; }
  [ -f "$db" ] || { open -g -a Forel; for _ in $(seq 1 20); do [ -f "$db" ] && break; sleep 1; done; sleep 3; }
  p="$(pgrep -f "$bin" || true)"
  [ -z "$p" ] || kill $p
  for _ in 1 2 3 4 5 6 7 8; do pgrep -f "$bin" >/dev/null || break; sleep 1; done
  "$HERE/skills/forel-file-rules/scripts/add-rules.sh"
}

skills() {
  local s n
  for s in "$HERE"/skills/*/; do
    n="$(basename "$s")"
    if [ -e "$HOME/.claude/skills/$n" ]; then echo "$n: already there"
    elif [ -n "$DRY" ]; then echo "$n: would copy to ~/.claude/skills"
    else mkdir -p "$HOME/.claude/skills"; cp -R "$HERE/skills/$n" "$HOME/.claude/skills/"; echo "$n: added"; fi
  done
}

cat <<'T'
This will:
  1. Install Homebrew if it is missing (asks for your Mac password)
  2. Install Ghostty, VS Code, Forel and Clop, skipping any you have
  3. Set up the Ghostty terminal and zsh (your old files are backed up)
  4. Add Forel rules that sort Downloads (paused until you turn them on)
  5. Change macOS settings in 10 categories (an undo script is saved)
  6. Remove rarely used Apple apps from the Dock (they stay installed, and a backup is saved)
  7. Add the Claude Code skills
T
if [ -z "$DRY" ] && [ "$YES" = 0 ]; then
  printf 'Continue? [y/N] '; read -r answer
  case "$answer" in y|Y|yes) ;; *) echo "Nothing was changed."; exit 0 ;; esac
fi

step "Homebrew" homebrew
step "Apps" "$HERE/skills/mac-apps-setup/scripts/install-apps.sh" $DRY all
step "Ghostty terminal" "$HERE/skills/ghostty-terminal-setup/scripts/install.sh" $DRY
step "Downloads sorting with Forel" forel
step "macOS settings" "$HERE/skills/mac-settings-setup/scripts/mac-settings.sh" $DRY all
step "Dock cleanup" "$HERE/skills/mac-settings-setup/scripts/dock-cleanup.sh" $DRY --keep "$KEEP"
step "Claude Code skills" skills

echo
if [ -n "$FAILED" ]; then echo "Finished, but these steps need another look:$FAILED"; exit 1; fi
[ -z "$DRY" ] || { echo "Dry run only. Nothing was changed."; exit 0; }
cat <<'T'
Your Mac is set up. Last steps:
  1. Log out and back in
  2. Open Forel, check the rules, and turn on watching
  3. Install Eye Break from the Mac App Store if you want break reminders
T
