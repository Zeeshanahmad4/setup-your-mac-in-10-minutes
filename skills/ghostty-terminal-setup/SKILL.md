---
name: ghostty-terminal-setup
description: Set up or adjust the Ghostty terminal on macOS with a glass background, Rose Pine theme, JetBrains Mono, and zsh autosuggestions and syntax highlighting. Use when the user wants to install, style, fix or change Ghostty, its theme, font size, window size, transparency, tabs or shell prompt on a Mac.
---

# Ghostty terminal setup

Paths below are relative to this skill's folder.

## Install

1. Check the current state: the Ghostty version, `~/.config/ghostty/config`, and `~/.zshrc`. If the user already has a config, tell them it will be replaced and backed up, and get their OK.
2. Preview: `bash scripts/install.sh --dry-run`
3. Install: `bash scripts/install.sh`. It backs up old files to `~/Documents/terminal-backup-<date>` and downloads two zsh plugins from GitHub.
4. Tell the user to quit Ghostty fully with Cmd+Q and reopen it. If Claude Code is running inside Ghostty, this closes the session; `claude --continue` in the same folder brings it back.

## Adjust

Edit `~/.config/ghostty/config`, then validate it:

`/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config`

| Request | Setting |
|---|---|
| Text size | `font-size`. Window size is counted in letters, so adjust it too |
| Window size | `window-width`, `window-height`, or `maximize = true` |
| More or less glass | `background-opacity`: 0.65 is more, 0.90 is less |
| macOS older than 26 | `background-blur = 20` in place of the glass effect |
| Theme | `theme 0` to `theme 5` in a new tab, or set `theme` to a name from `+list-themes` |

## Lessons learned

- Changes not showing usually means Ghostty has not reloaded. Compare its start time (`ps -axo lstart,comm`) with the config's modified time before looking elsewhere.
- Keep `copy-on-select = clipboard`. People expect highlighting to copy.
- `window-save-state = always` restores the old window size and hides a new default size.
- `macos-titlebar-style = tabs` can be hard to see on glass. Use `native`.
- A `global:` keybind, such as a drop-down terminal, needs the macOS Accessibility permission. Explain that before adding one.
- `ghostty +validate-config` can overwrite the start of a file its output is redirected to. Do not redirect it into a shared log.
- You cannot see the user's screen. Ask them to confirm how it looks.
