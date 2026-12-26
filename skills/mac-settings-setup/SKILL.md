---
name: mac-settings-setup
description: Set up a new Mac or improve macOS settings by category, covering trackpad, screenshots, menu bar, desktop widgets, hot corners, Dock, windows, Finder, scrolling, and light or dark mode, with a preview and an undo script. Use when the user has a new Mac, wants better macOS defaults, or asks to change one of these settings.
---

# Mac settings setup

Paths below are relative to this skill's folder.

## Steps

1. Ask which categories the user wants, or suggest `all`: `trackpad`, `screenshots`, `menubar`, `desktop`, `hotcorners`, `dock`, `appearance`, `windows`, `finder`, `scrolling`.
2. Preview: `bash scripts/mac-settings.sh --dry-run all`
3. Apply: `bash scripts/mac-settings.sh trackpad screenshots` (or `all`). It writes an undo script to `~/Documents` and prints its path. Give the user that path.
4. Tell the user to save their work, then log out and back in.
5. Give them something to try for each change, and ask what feels wrong.

## Tell the user

- Three-finger drag moves Mission Control, App Expose and full-screen swipes to four fingers.
- Hot corners need Cmd held down, which prevents accidents.

## Change by hand

These are safer to change in the app itself:

| Setting | Where |
|---|---|
| Everything bigger | System Settings > Displays > Larger Text |
| Only text bigger | System Settings > Accessibility > Display > Text size |
| Night Shift | System Settings > Displays > Night Shift |
| Less transparent design | System Settings > Appearance > Liquid Glass > Tinted |
| Clipboard history | System Settings > Spotlight > Results from Clipboard |
| Safari downloads | Safari > Settings > General > uncheck Open "safe" files |

Do not suggest "More Space" to someone who finds text too small, because it makes everything smaller.
