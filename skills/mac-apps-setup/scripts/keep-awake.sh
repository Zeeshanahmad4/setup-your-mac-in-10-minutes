#!/bin/bash
# Adds a Keep Awake app and an "awake" command. They use macOS's own caffeinate, so nothing is downloaded.
# Usage: keep-awake.sh install|uninstall
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMD="$HOME/.local/bin/awake"; APP="$HOME/Applications/Keep Awake.app"

case "${1:-}" in
  install)
    if [ -e "$CMD" ] && ! cmp -s "$HERE/awake" "$CMD"; then echo "A different $CMD already exists. Stopping."; exit 1; fi
    if [ -e "$APP" ]; then echo "Keep Awake is already installed"; exit 0; fi
    mkdir -p "$HOME/.local/bin" "$HOME/Applications"
    cp "$HERE/awake" "$CMD"; chmod +x "$CMD"
    osacompile -o "$APP" -e 'set r to do shell script "\"$HOME/.local/bin/awake\""' -e 'activate' \
      -e 'display dialog r with title "Keep Awake" buttons {"OK"} default button "OK" giving up after 4' 2>/dev/null
    echo "Installed. Press Cmd + Space, type Keep Awake and press Enter to turn it on or off."
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "To type awake in the terminal, add this to ~/.zshrc: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;; esac ;;
  uninstall)
    if [ -x "$CMD" ] && cmp -s "$HERE/awake" "$CMD"; then "$CMD" off; rm -f "$CMD"; fi
    rm -rf "${HOME:?}/Applications/Keep Awake.app"; echo "Removed." ;;
  *) sed -n '2,3p' "${BASH_SOURCE[0]}"; exit 2 ;;
esac
