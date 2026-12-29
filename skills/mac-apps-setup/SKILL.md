---
name: mac-apps-setup
description: Install and set up useful Mac apps for developers (Ghostty, VS Code, Cursor, Forel, Clop, Eye Break, Thock, Tendedero), start them at login, and hide menu bar icons. Use when the user wants app recommendations for a new Mac, asks to install one of these apps, wants to keep the Mac awake, or wants a menu bar app to run in the background without its icon.
---

# Mac apps setup

Paths below are relative to this skill's folder.

## Install

1. Ask which apps the user wants. Preview with `bash scripts/install-apps.sh --dry-run all`.
2. Install with `bash scripts/install-apps.sh clop forel`, or `all`. Homebrew needs the user's password to install, so they run its installer from https://brew.sh themselves.
3. Two apps are not in the script:
   - **Eye Break:** free in the Mac App Store, https://apps.apple.com/app/id6478033048
   - **Cursor:** from https://cursor.com. Check any Homebrew name first with `brew info --cask <name>`; in December 2026, `cursor` pointed to a package called `grok-build-app`.

## Set up each app

| App | Setup |
|---|---|
| Ghostty | Use the ghostty-terminal-setup skill |
| Forel | Use the forel-file-rules skill. To hide its Dock icon, use Forel's settings |
| Clop | Open it once. Its image folders start as Downloads and Desktop, so check whether it catches the Screenshots folder. It also converts some formats, such as HEIC to JPEG |
| Eye Break | Starts with a 20-second break every 20 minutes. It has no Dock icon, so its menu bar icon is the way to its settings |
| Tendedero | `Ctrl + Option + T` shows its line. It keeps what the user copies and saves new screenshots in its own folder, so tell them both |
| Thock | Needs permission to detect key presses. Ask first |

## Keep the Mac awake

`bash scripts/keep-awake.sh install` adds a Keep Awake app and an `awake` command (`awake 2h`, `awake off`). `uninstall` removes both.

## Start at login

Use the app's own setting if it has one. If not:

```bash
osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/EyeBreak.app", hidden:true}'
```

macOS may ask the user to allow control of System Events. Check first that the app is not already in the list, or it is added twice.

## Hide a menu bar icon

Try these in order:

1. The app's own setting. Clop has one.
2. System Settings > Menu Bar, and turn the app off if it is listed.
3. `bash scripts/menu-bar-icon.sh hide "Forel"`. This works for Forel. Eye Break turns its icon back on.
4. A menu bar organizer such as Hidden Bar. It needs the Accessibility permission and adds its own icon, so it is rarely worth it for one app.

You cannot see the menu bar. Ask the user whether the icon is gone, and tell them how to reopen the app: Cmd+Space, then its name.
