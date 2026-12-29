---
name: forel-file-rules
description: Set up Forel, the open-source macOS file automation app and Hazel alternative, with rules that sort a software engineer's Downloads and Desktop into invoices, installers, archives, code, data, documents and media. Use when the user wants to organize Downloads automatically, sort files by type, or set up Forel on a Mac.
---

# Forel file rules

Paths below are relative to this skill's folder.

1. Install Forel: `brew install --cask forel`. Open it once so it creates its database, then quit it.
2. Preview: `bash scripts/add-rules.sh --dry-run`
3. Add the rules: `bash scripts/add-rules.sh`. It stops if Forel already has folders, so it never changes existing rules.
4. Have the user open Forel, allow access to Downloads, Desktop and Documents, review the rules, and turn on watching.

## Good to know

- A new Forel install starts paused. Rules do nothing until watching is on.
- Downloads are filed as soon as they finish. Nothing is deleted, and same-name files are both kept.
- Folders, `.env` files, `.pem` keys and unfinished downloads are left alone.
- The free plan allows 2 folders and 300 files a month. These rules use both folders.
- Skip Forel's suggested welcome rules, because they overlap with these.
- Do not use "older than" conditions for new files. In Forel 1.3.0 a file is checked when it arrives, not again as it ages, so those rules never run.
- The script writes to Forel's own database, tested with Forel 1.3.0. It stops on a different database version.
