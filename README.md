# Mac Setup Guide: Best macOS Settings and Ghostty Terminal Config

Set up a new Mac in a few minutes. This repo has the **macOS settings worth changing first**, sorted by category, and a **ready-to-use Ghostty terminal config** with a glass background, the Rose Pine theme, and zsh autosuggestions. Run the scripts yourself, or let **Claude Code** do it with the two included skills.

No Homebrew needed. Every script has a preview mode and saves your old settings first.

**Tested on:** MacBook Pro 16-inch (M3 Pro), macOS 27.3.1, Ghostty 1.3.1

## Contents

- [Quick start](#quick-start)
- [Best Mac settings by category](#best-mac-settings-by-category)
- [Ghostty terminal setup](#ghostty-terminal-setup)
- [Use it with Claude Code](#use-it-with-claude-code)
- [Undo everything](#undo-everything)
- [FAQ](#faq)

## Quick start

You need Apple's command line tools (`xcode-select --install`) and, for the terminal part, [Ghostty](https://ghostty.org/download).

```bash
git clone https://github.com/Zeeshanahmad4/mac-setup-ghostty-claude-code.git
cd mac-setup-ghostty-claude-code
```

**Mac settings:** preview first, then apply.

```bash
./skills/mac-settings-setup/scripts/mac-settings.sh --dry-run all
./skills/mac-settings-setup/scripts/mac-settings.sh all
```

**Ghostty terminal:** preview first, then install.

```bash
./skills/ghostty-terminal-setup/scripts/install.sh --dry-run
./skills/ghostty-terminal-setup/scripts/install.sh
```

Then log out and back in for the Mac settings, and restart Ghostty with `Cmd + Q`.

## Best Mac settings by category

Apply one category by name, for example `mac-settings.sh trackpad screenshots`.

| Category | What changes | Why |
|---|---|---|
| `trackpad` | Tap to click, faster pointer, three-finger drag | Less pressing, and easier window moving and text selection |
| `screenshots` | Saved to `Pictures/Screenshots` | Keeps the desktop clean |
| `menubar` | Battery percentage | Shows exactly how much charge is left |
| `desktop` | Widgets appear only when you click the desktop | Fewer distractions |
| `hotcorners` | Hold `Cmd`: top left shows all windows, bottom left shows the desktop | The held key prevents accidents |
| `dock` | App Exposé gesture, and an Applications folder in the Dock | Find windows and apps faster |
| `appearance` | Automatic light and dark mode | Light by day, dark at night |

> Three-finger drag moves Mission Control, App Exposé and full-screen app swipes to **four fingers**.

### Settings to change by hand

| Setting | Where |
|---|---|
| Make everything bigger | System Settings → Displays → Larger Text |
| Make only text bigger | System Settings → Accessibility → Display → Text size |
| Night Shift | System Settings → Displays → Night Shift → Sunset to Sunrise |
| Less transparent Liquid Glass | System Settings → Appearance → Liquid Glass → Tinted |
| Clipboard history | System Settings → Spotlight → Results from Clipboard |
| Stop downloads opening by themselves | Safari → Settings → General → uncheck Open "safe" files |

## Ghostty terminal setup

| Setting | Value | Why |
|---|---|---|
| Theme | Rose Pine (dark), Rose Pine Dawn (light) | Soft colors that follow your Mac's light or dark mode |
| Font | JetBrains Mono, size 14 | Built into Ghostty and easy to read |
| Background | 80% solid with the native macOS glass effect | Glass look with readable text |
| Window | 114 × 32 | A comfortable size on a 16-inch MacBook Pro |
| Tabs | Native macOS tab bar | Easier to see on a glass background |
| Copying | Highlight to copy | Paste with `Cmd + V` |
| Clipboard | Asks before a program reads it | Safer than always allowing it |
| Alerts | Notifies you when a command over 30 seconds ends | Works while you are in another app |

Files: [ghostty.config](skills/ghostty-terminal-setup/config/ghostty.config) and [terminal.zsh](skills/ghostty-terminal-setup/config/terminal.zsh)

### What the zsh setup adds

- Grey suggestions from your history as you type (press `→` to accept)
- Commands turn green when valid and red when mistyped
- `↑` finds old commands that start with what you typed
- A prompt with the folder, the git branch and a green or red arrow

It uses [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting), both at a fixed version. Oh My Zsh, Starship and Nerd Fonts are not needed.

### Try six Ghostty themes

Type a command below, then press `Cmd + Shift + ,` to reload.

| Command | Theme | Look |
|---|---|---|
| `theme 0` | Catppuccin | Soft pastels |
| `theme 1` | TokyoNight | Deep blue, vivid colors |
| `theme 2` | Rose Pine (default) | Dark purple, pink and gold |
| `theme 3` | Kanagawa | Ink blue, warm text |
| `theme 4` | Gruvbox | Warm and retro |
| `theme 5` | Nord | Cool and calm |

### Useful Ghostty shortcuts on Mac

| Shortcut | Action |
|---|---|
| `Cmd + T` | New tab |
| `Cmd + D` | Split side by side |
| `Cmd + Shift + D` | Split top and bottom |
| `Cmd + Option + arrows` | Move between splits |
| `Cmd + Shift + Enter` | Zoom a split |
| `Cmd + F` | Search the window |
| `Cmd + Shift + ,` | Reload the config |

## Use it with Claude Code

The repo includes two [Claude Code](https://claude.com/claude-code) skills:

| Skill | What it does |
|---|---|
| [mac-settings-setup](skills/mac-settings-setup/SKILL.md) | Applies the Mac settings you choose, with undo |
| [ghostty-terminal-setup](skills/ghostty-terminal-setup/SKILL.md) | Installs and adjusts the terminal setup |

Copy them into your skills folder:

```bash
mkdir -p ~/.claude/skills
cp -R skills/* ~/.claude/skills/
```

Start a new Claude Code session and ask, for example, "set up my new Mac" or "make my Ghostty terminal look better".

## Undo everything

- **Mac settings:** each run saves an undo script. Run `bash ~/Documents/mac-settings-undo-<date>.sh`, then log out and back in. If the Applications folder was added to your Dock, drag it out.
- **Terminal:** your old files are in `~/Documents/terminal-backup-<date>`. Copy them back, or delete `~/.config/ghostty/config` and remove the `terminal.zsh` line from `~/.zshrc`.

## FAQ

### What should I change first on a new Mac?

Start with the trackpad: tap to click, a faster pointer and three-finger drag. Then move screenshots off the desktop and show the battery percentage.

### Where is the Ghostty config file on a Mac?

At `~/.config/ghostty/config`. Ghostty also reads `~/Library/Application Support/com.mitchellh.ghostty/`.

### Why are my Ghostty config changes not showing?

Press `Cmd + Shift + ,` to reload. Some settings, such as transparency, need a full restart: press `Cmd + Q`, not just the red button.

### How do I get a glass or transparent background in Ghostty?

Set `background-opacity = 0.80` and `background-blur = macos-glass-regular`, then restart Ghostty. The glass effect needs macOS 26 or newer. On older versions, use `background-blur = 20`.

### What is the best font size for Ghostty on a 16-inch MacBook Pro?

Size 14 works well with JetBrains Mono. Use 15 or 16 if you want larger text.

### Can I change the macOS system font?

No, macOS has no setting for it. You can change the text size and display scaling instead.

### Does this work with Ghostty 1.4?

It was tested on 1.3.1. After installing, check your version with `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config`.

## Contributing

Issues and pull requests are welcome, especially test results from other Macs and macOS versions.

## License

[MIT](LICENSE)
