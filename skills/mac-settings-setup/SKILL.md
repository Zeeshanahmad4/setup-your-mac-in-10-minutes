---
name: mac-settings-setup
description: Set up a new Mac or improve macOS settings by category, covering trackpad, screenshots, menu bar, desktop widgets, hot corners, Dock, windows, Finder, scrolling, and light or dark mode, and clean unused apps out of the Dock, with a preview and an undo script. Use when the user has a new Mac, wants better macOS defaults, or asks to change one of these settings.
---

# Mac settings setup

Paths below are relative to this skill's folder.

## Steps

1. Ask which categories the user wants, or suggest `all`: `trackpad`, `screenshots`, `menubar`, `desktop`, `hotcorners`, `dock`, `appearance`, `windows`, `finder`, `scrolling`.
2. Preview: `bash scripts/mac-settings.sh --dry-run all`
3. Apply: `bash scripts/mac-settings.sh trackpad screenshots` (or `all`). It writes an undo script to `~/Documents` and prints its path. Give the user that path.
4. Tell the user to save their work, then log out and back in.
5. Give them something to try for each change, and ask what feels wrong.

## Clean the Dock

On a new Mac, offer to remove Apple's rarely used apps from the Dock:

1. Run `bash scripts/dock-cleanup.sh --dry-run` and show the user the list.
2. Ask which of those they use, then run `bash scripts/dock-cleanup.sh --keep "Mail,Photos"` with their answers, or without `--keep`.
3. Give them the undo command it prints.

It keeps Apps, Safari, Calendar, Notes, App Store, System Settings and every app the user added. It only changes the Dock. Never uninstall apps as part of this.

## Tell the user

- Three-finger drag moves Mission Control, App Expose and full-screen swipes to four fingers.
- Hot corners need Cmd held down, which prevents accidents.

## Finder

The `finder` category also shows folder sizes and restarts Finder. On a brand-new Mac it may skip the sizes until a Finder window has been opened in list view.

## Change by hand

These are safer to change in the app itself:

| Setting | Where |
|---|---|
| Everything bigger | System Settings > Displays > Larger Text |
| Only text bigger | System Settings > Accessibility > Display > Text size |
| Firewall | System Settings > Network > Firewall |
| Lock sooner | System Settings > Lock Screen > Require password |
| Touch ID | System Settings > Touch ID & Password |
| Battery charge limit | System Settings > Battery > Charging |
| Night Shift | System Settings > Displays > Night Shift |
| Less transparent design | System Settings > Appearance > Liquid Glass > Tinted |
| Clipboard history | System Settings > Spotlight > Results from Clipboard |
| Safari downloads | Safari > Settings > General > uncheck Open "safe" files |

Do not suggest "More Space" to someone who finds text too small, because it makes everything smaller.
