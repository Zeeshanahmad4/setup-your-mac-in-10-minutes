# Set Up Your Mac in 10 Minutes: Best Settings, Apps and Terminal, Automatically

**You could spend a year getting your Mac just right. Or you could spend 10 minutes.**

You know how it goes. In week one, you turn on tap to click. In month two, you finally fix the screenshots piling up on your desktop. In month six, you find out Finder can show the full path. A year later, your Downloads folder is a disaster, your terminal is still plain, and you are *still* finding settings you wish you had changed on day one.

**This repo is that whole year, in one command.** It installs the apps, changes the settings, styles the terminal and sorts your Downloads, while you make a coffee.

![Ghostty terminal on a Mac with the Rose Pine theme, JetBrains Mono font and a git branch prompt](images/ghostty-rose-pine-glass-mac.png)

| Doing it by hand | With this repo |
|---|---|
| Hunting through System Settings | 10 categories of settings, changed for you |
| Watching "best Mac apps" videos | Developer apps installed in one go |
| Copying terminal configs from blogs | A finished Ghostty setup with a glass look |
| Dragging 15 apps you never open out of the Dock | A clean Dock, with a backup |
| Cleaning Downloads every month | Rules that sort new files by themselves |
| Forgetting what you changed | Backups and an undo script |

## Contents

- [Start here: install Claude Code in your terminal](#start-here-install-claude-code-in-your-terminal)
- [Set up your Mac with one command](#set-up-your-mac-with-one-command)
- [Best Mac settings by category](#best-mac-settings-by-category)
- [Clean up the Mac Dock](#clean-up-the-mac-dock)
- [Ghostty terminal setup](#ghostty-terminal-setup)
- [Organize Downloads automatically](#organize-downloads-automatically)
- [Best Mac apps for developers](#best-mac-apps-for-developers)
- [Secure a new Mac](#secure-a-new-mac)
- [Everyday Mac tips](#everyday-mac-tips)
- [Free proxy for Mac and iPhone](#free-proxy-for-mac-and-iphone)
- [Use it with Claude Code](#use-it-with-claude-code)
- [Undo everything](#undo-everything)
- [FAQ](#faq)

## Start here: install Claude Code in your terminal

[Claude Code](https://claude.com/claude-code) is an AI assistant that lives in your terminal. It can run this setup for you, explain each change, and fix anything you don't like afterwards.

**1. Open Terminal:** press `Cmd + Space`, type `Terminal` and press Enter.

**2. Install Claude Code** with the [official installer](https://code.claude.com/docs/en/setup):

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

**3. Download this repo.** If your Mac offers to install the command line developer tools, accept, wait for it to finish, and run this again.

```bash
git clone https://github.com/Zeeshanahmad4/setup-your-mac-in-10-minutes.git
cd setup-your-mac-in-10-minutes
```

**4. Let Claude set up your Mac:**

```bash
claude "Read the README and the skills folder, then set up my Mac. Show me the plan first."
```

Claude Code needs a paid Claude plan or a Console account. **Don't have one? Skip it.** The next section does the same setup without it.

## Set up your Mac with one command

See everything it would do, without changing anything:

```bash
./setup.sh --dry-run
```

Then run it:

```bash
./setup.sh
```

It installs the apps, sets up the terminal, adds the Downloads rules, changes the macOS settings, cleans the Dock and adds the Claude Code skills. It asks once before it starts, and Homebrew asks for your Mac password.

**When it finishes:** log out and back in, then open Forel, check the rules and turn on watching.

> **How long does it take?** Plan for about 10 minutes on a fast connection. Downloading Apple's developer tools on a brand-new Mac can add more.

**Tested on:** MacBook Pro 16-inch (M3 Pro), macOS 27.3.1, Ghostty 1.3.1, Forel 1.3.0

Want only one part? Every section below has its own script, with a preview mode.

## Best Mac settings by category

Preview, then apply everything:

```bash
./skills/mac-settings-setup/scripts/mac-settings.sh --dry-run all
./skills/mac-settings-setup/scripts/mac-settings.sh all
```

Or apply only the categories you name, such as `trackpad screenshots`.

| Category | What changes | Why |
|---|---|---|
| `trackpad` | Tap to click, faster pointer, three-finger drag | Less pressing, and easier window moving and text selection |
| `screenshots` | Saved to a `Screenshots` folder on the desktop | Keeps the desktop tidy |
| `menubar` | Battery percentage | Shows exactly how much charge is left |
| `desktop` | Widgets appear only when you click the desktop | Fewer distractions |
| `hotcorners` | Hold `Cmd`: top left shows all windows, bottom left shows the desktop | The held key prevents accidents |
| `dock` | App Exposé gesture, and an Applications folder in the Dock | Find windows and apps faster |
| `appearance` | Automatic light and dark mode | Light by day, dark at night |
| `windows` | Minimize into the app icon, faster animation, no recent apps in the Dock, Mission Control grouped by app | Less clutter, and windows are easier to find |
| `finder` | Path bar, status bar, list view with folder sizes, larger text, icons and sidebar, folders first, search the current folder, open Downloads, show file extensions, full Save window | Better for working with code and projects |
| `scrolling` | Click the scroll bar to jump to that spot | Faster in long pages |

> Three-finger drag moves Mission Control, App Exposé and full-screen app swipes to **four fingers**.

![Finder on a Mac in list view with the path bar and status bar turned on](images/finder-list-view-path-bar-mac.png)

### Settings to change by hand

| Setting | Where |
|---|---|
| Make everything bigger | System Settings → Displays → Larger Text |
| Make only text bigger | System Settings → Accessibility → Display → Text size |
| Night Shift | System Settings → Displays → Night Shift → Sunset to Sunrise |
| Less transparent Liquid Glass | System Settings → Appearance → Liquid Glass → Tinted |
| Clipboard history | System Settings → Spotlight → Results from Clipboard |
| Stop downloads opening by themselves | Safari → Settings → General → uncheck Open "safe" files |

## Clean up the Mac Dock

A new Mac comes with a Dock full of apps you may never open. This removes them **from the Dock only**. Nothing is uninstalled.

```bash
./skills/mac-settings-setup/scripts/dock-cleanup.sh --dry-run
./skills/mac-settings-setup/scripts/dock-cleanup.sh
```

| Removed from the Dock | Kept |
|---|---|
| Messages, Mail, Maps, Photos, FaceTime, Phone, Contacts, Reminders, Freeform, TV, Music, News, Podcasts, Stocks, Home, Books, Journal, Games, iPhone Mirroring, Keynote, Numbers, Pages | Apps, Safari, Calendar, Notes, App Store, System Settings, and every app you added |

Use some of them? Keep them by name: `dock-cleanup.sh --keep "Mail,Photos"`. It works with the full setup too: `./setup.sh --keep "Mail,Photos"`.

## Ghostty terminal setup

```bash
./skills/ghostty-terminal-setup/scripts/install.sh --dry-run
./skills/ghostty-terminal-setup/scripts/install.sh
```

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

## Organize Downloads automatically

[Forel](https://forel-app.github.io) is an open-source Hazel alternative that sorts files on your Mac. These rules are made for software engineers:

![Forel app on a Mac showing rules that sort the Downloads folder](images/forel-downloads-rules-mac.png)

| Files | Go to |
|---|---|
| PDFs with "invoice" or "receipt" in the name | `Documents/Invoices/<year>` |
| `.dmg`, `.pkg`, `.iso`, `.xip` | `Downloads/Installers` |
| `.zip`, `.tar`, `.gz`, `.7z` and more | `Downloads/Archives` |
| `.js`, `.ts`, `.py`, `.go`, `.sh` and more | `Downloads/Code` |
| `.json`, `.csv`, `.sql`, `.yaml`, `.log` and more | `Downloads/Data` |
| PDF, Office files, `.md`, `.txt` | `Downloads/Documents` |
| `.fig`, `.psd`, `.sketch`, `.ai`, `.xd` | `Downloads/Design` |
| Images, video and audio | `Downloads/Media` |
| Screenshots left on the desktop | `Desktop/Screenshots` |

Downloads are filed as soon as they finish. Nothing is deleted, and `.env` files, `.pem` keys, folders and unfinished downloads are left alone.

```bash
brew install --cask forel   # or download it from the Forel website
# Open Forel once, quit it, then:
./skills/forel-file-rules/scripts/add-rules.sh --dry-run
./skills/forel-file-rules/scripts/add-rules.sh
```

Open Forel, review the rules, and turn on watching. The free plan covers 2 folders and 300 files a month.

## Best Mac apps for developers

| App | What it's for | Install |
|---|---|---|
| [Ghostty](https://ghostty.org) | Fast, native terminal | `brew install --cask ghostty` |
| [Visual Studio Code](https://code.visualstudio.com) | Code editor | `brew install --cask visual-studio-code` |
| [Cursor](https://cursor.com) | AI code editor | From its website |
| [Forel](https://forel-app.github.io) | Sorts files automatically | `brew install --cask forel` |
| [Clop](https://lowtechguys.com/clop/) | Shrinks images and videos | `brew install --cask clop` |
| [Eye Break](https://apps.apple.com/app/id6478033048) | Reminds you to rest your eyes | Mac App Store (free) |
| [Tendedero](https://tendedero.app) | Hangs screenshots and copied items on a line at the top of the screen | `brew install --cask tendedero` |
| [Thock](https://github.com/kamillobinski/thock) | Mechanical keyboard sounds | `brew install --cask kamillobinski/thock/thock` |

Install the first four Homebrew apps (Ghostty, VS Code, Forel, Clop) at once. Apps you already have are skipped. Tendedero and Thock are optional: add them by name, such as `install-apps.sh tendedero thock`.

```bash
./skills/mac-apps-setup/scripts/install-apps.sh --dry-run all
./skills/mac-apps-setup/scripts/install-apps.sh all
```

**Tips**

- **Clop** watches Downloads and Desktop by default. If it misses your screenshots, add the `Screenshots` folder in its settings.
- **Clop** also converts some formats, such as HEIC to JPEG. Turn that off if you need the original files.
- **Eye Break** follows the 20-20-20 rule: every 20 minutes, look at something 20 feet (6 metres) away for 20 seconds.
- **Tendedero** keeps what you copy, and moves new screenshots to its own folder while it runs. Be careful when you copy passwords.
- **Thock** needs permission to detect your key presses, so install it only if you are comfortable with that.

### Keep your Mac awake during long downloads and builds

This adds a **Keep Awake** app and an `awake` command. It uses the `caffeinate` tool built into macOS, so nothing is downloaded.

```bash
./skills/mac-apps-setup/scripts/keep-awake.sh install
```

| Do this | Result |
|---|---|
| `Cmd + Space`, type **Keep Awake**, Enter | On for 4 hours, or off if it is already on |
| `awake 2h` or `awake 90m` | On for that long |
| `awake off` | Off |

The screen can still turn off, and closing the lid still puts the Mac to sleep.

### Hide a menu bar icon

Some apps have no setting for this. This script hides the icon while the app keeps running:

```bash
./skills/mac-apps-setup/scripts/menu-bar-icon.sh hide "Forel"
```

Use `show` to bring it back. It works for Forel, but not for Eye Break, which turns its icon back on.

## Secure a new Mac

These take about five minutes. Most need your password, so the setup script leaves them to you.

| Do this | Where in System Settings |
|---|---|
| Add a fingerprint | Touch ID & Password |
| Ask for the password soon after the screen turns off | Lock Screen → Require password → After 1 minute or less |
| Turn on the firewall | Network → Firewall |
| Check that FileVault (disk encryption) is on | Privacy & Security → FileVault |
| Install security updates automatically | General → Software Update → Automatic Updates |
| Set AirDrop to Contacts Only | General → AirDrop & Handoff |
| Review apps that can control your Mac | Privacy & Security |
| Set up a backup drive | General → Time Machine |

Bought it used or refurbished? Check the battery: **System Settings → Battery → Battery Health**.

## Everyday Mac tips

### Spotlight shortcuts

Press `Cmd + Space` first, then:

| Press | Opens |
|---|---|
| `Cmd + 2` | File search |
| `Cmd + 3` | Actions, such as starting a timer |
| `Cmd + 4` | Clipboard history |

### Make the battery last longer

- If your Mac is plugged in most of the day, set a **charge limit** of 80% or 90% in **System Settings → Battery → Charging**. Older Macs may not have it.
- Use 100% on days you are away from a charger.

### Clean up apps you don't need

1. **See what is busy:** open **Activity Monitor** and sort by **CPU** or **Energy**.
2. **Stop apps starting by themselves:** **System Settings → General → Login Items & Extensions**.
3. **Look for forgotten remote-control apps.** If you no longer use one, uninstall it, because it can control your Mac.
4. **Uninstall properly:** use the app's own uninstaller if it has one. Otherwise, drag the app to the Trash.
5. **Save your projects first,** and check the Trash before you empty it.
6. **Keep Xcode** if you write code, because other developer tools may depend on it.

Quitting busy apps helps the battery. Deleting apps mostly frees up space.

## Free proxy for Mac and iPhone

Already have a small server for about $4 a month? Use it as your own private proxy, with no extra subscription: SSH on the Mac, and the free WireGuard app on the iPhone.

**[Read the step-by-step guide](docs/free-proxy-mac-iphone.md)**

## Use it with Claude Code

The repo includes four [Claude Code](https://claude.com/claude-code) skills:

| Skill | What it does |
|---|---|
| [mac-settings-setup](skills/mac-settings-setup/SKILL.md) | Applies the Mac settings you choose and cleans the Dock, with undo |
| [ghostty-terminal-setup](skills/ghostty-terminal-setup/SKILL.md) | Installs and adjusts the terminal setup |
| [forel-file-rules](skills/forel-file-rules/SKILL.md) | Adds rules that sort Downloads and Desktop |
| [mac-apps-setup](skills/mac-apps-setup/SKILL.md) | Installs the apps, starts them at login, and hides menu bar icons |

`setup.sh` adds them for you. To add them yourself:

```bash
mkdir -p ~/.claude/skills
cp -R skills/* ~/.claude/skills/
```

Start a new Claude Code session and ask, for example, "set up my new Mac" or "make my Ghostty terminal look better".

## Undo everything

- **Mac settings:** each run saves an undo script. Run `bash ~/Documents/mac-settings-undo-<date>.sh`, then log out and back in. If the Applications folder was added to your Dock, drag it out.
- **Dock cleanup:** run the undo command it printed: `dock-cleanup.sh --undo ~/Documents/dock-backup-<date>.plist`.
- **Keep Awake:** run `./skills/mac-apps-setup/scripts/keep-awake.sh uninstall`.
- **Forel:** turn off or delete the rules in the app. A copy of its old database is in `~/Documents/forel-backup-<date>.db`.
- **Terminal:** your old files are in `~/Documents/terminal-backup-<date>`. Copy them back, or delete `~/.config/ghostty/config` and remove the `terminal.zsh` line from `~/.zshrc`.

## FAQ

### How long does it take to set up a new Mac?

By hand, it is easy to keep adjusting things for months. With `setup.sh`, the main setup takes about 10 minutes, depending on your internet speed.

### Can I set up a new Mac automatically?

Yes. Run `./setup.sh` to install the apps and apply the settings with one command. A few things, such as Night Shift and logging out, still need you.

### How do I remove apps from the Mac Dock without deleting them?

Drag the app out of the Dock until you see "Remove", or run `dock-cleanup.sh` to clear the default ones at once. The apps stay in your Applications folder.

### Is it safe to run?

Preview it first with `./setup.sh --dry-run`. It backs up your terminal files and saves an undo script for the macOS settings. The scripts are short, so you can read them before you run them.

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

### How do I organize my Downloads folder automatically on a Mac?

Use a file automation app such as Forel (free and open source) or Hazel (paid). This repo includes ready-made Forel rules that sort downloads by type as soon as they finish.

### How do I show the path and file extensions in Finder?

Run `./skills/mac-settings-setup/scripts/mac-settings.sh finder`, then log out and back in.

### What apps should a developer install on a new Mac?

Start with a terminal (Ghostty), an editor (VS Code or Cursor), a file sorter (Forel) and an image optimizer (Clop).

### How do I keep my Mac awake without an app from the internet?

Run `caffeinate -i` in the terminal, and press `Ctrl + C` to stop. The Keep Awake script above adds an app and a timer for it.

### Can I use my own server as a proxy on Mac and iPhone?

Yes. A Mac can use SSH, which is built in, and an iPhone can use the free WireGuard app. See the [proxy guide](docs/free-proxy-mac-iphone.md).

### How do I hide a menu bar icon on a Mac?

Check the app's own settings, then System Settings → Menu Bar. If the app is in neither, try the `menu-bar-icon.sh` script above.

### Does this work with Ghostty 1.4?

It was tested on 1.3.1. After installing, check your version with `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config`.

## Contributing

Issues and pull requests are welcome, especially test results from other Macs and macOS versions.

## License

[MIT](LICENSE)
