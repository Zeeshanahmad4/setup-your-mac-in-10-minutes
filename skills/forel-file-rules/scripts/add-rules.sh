#!/bin/bash
# Adds file-sorting rules for software engineers to Forel (https://forel-app.github.io).
# Usage: add-rules.sh [--dry-run]
# Watching stays paused until you turn it on in Forel, so you can review the rules first.
set -euo pipefail

DB="${FOREL_DB:-$HOME/Library/Application Support/com.lab421.forel/forel.db}"
DRY=0
case "${1:-}" in --dry-run) DRY=1 ;; "") ;; *) echo "Usage: add-rules.sh [--dry-run]"; exit 2 ;; esac

q() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/''/g")"; }

N=0
rule() { # folder-id enabled name destination "kind~operator~value"...
  local folder="$1" on="$2" name="$3" dest="$4" id c kind op
  shift 4
  id="$(uuidgen)"
  echo "INSERT INTO rules (id,folder_id,name,enabled,condition_match,recursion_depth,priority,created_at) VALUES ('$id','$folder',$(q "$name"),$on,'all',0,$N,'$NOW');"
  N=$((N + 1))
  for c in "$@"; do
    kind="${c%%~*}"; c="${c#*~}"; op="${c%%~*}"; c="${c#*~}"
    echo "INSERT INTO conditions (id,rule_id,kind,operator,value,match_case) VALUES ('$(uuidgen)','$id','$kind','$op',$(q "$c"),0);"
  done
  echo "INSERT INTO actions (id,rule_id,kind,params,position) VALUES ('$(uuidgen)','$id','move_to_folder',json_object('destination',$(q "$HOME$dest"),'on_conflict','rename'),0);"
}

# Downloads stay where they are for one day, then get filed
AGE='date_added~older_than~1 days'
sql() {
  NOW="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  local dl dt
  dl="$(uuidgen)"; dt="$(uuidgen)"
  echo "BEGIN;"
  echo "INSERT INTO watched_folders (id,path,enabled,priority,created_at) VALUES ('$dl',$(q "$HOME/Downloads"),1,0,'$NOW'),('$dt',$(q "$HOME/Desktop"),1,1,'$NOW');"
  rule "$dl" 1 "Invoices and receipts" "/Documents/Invoices/{year}" 'extension~is~pdf' 'name~matches_regex~(?i)(invoice|receipt)' "$AGE"
  rule "$dl" 1 "Installers" "/Downloads/Installers" 'extension~matches_regex~^(dmg|pkg|iso|xip)$' "$AGE"
  rule "$dl" 1 "Archives" "/Downloads/Archives" 'extension~matches_regex~^(zip|tar|gz|tgz|bz2|xz|7z|rar)$' "$AGE"
  rule "$dl" 1 "Code" "/Downloads/Code" 'extension~matches_regex~^(js|jsx|ts|tsx|py|ipynb|rb|go|rs|java|kt|swift|c|h|cpp|cs|php|sh|zsh|html|css|scss|vue|patch|diff)$' "$AGE"
  rule "$dl" 1 "Data and logs" "/Downloads/Data" 'extension~matches_regex~^(json|jsonl|csv|tsv|sql|sqlite|db|parquet|yaml|yml|toml|xml|log|har)$' "$AGE"
  rule "$dl" 1 "Documents" "/Downloads/Documents" 'extension~matches_regex~^(pdf|doc|docx|xls|xlsx|ppt|pptx|pages|numbers|txt|md|rtf|epub)$' "$AGE"
  rule "$dl" 1 "Images and media" "/Downloads/Media" 'extension~matches_regex~^(png|jpg|jpeg|gif|svg|webp|heic|avif|psd|fig|mp4|mov|webm|mkv|mp3|wav|m4a)$' "$AGE"
  rule "$dt" 1 "Stray screenshots" "/Desktop/Screenshots" 'kind~is~image' 'screenshot~is_true~'
  rule "$dt" 0 "Old desktop files" "/Documents/From Desktop/{year}-{month}" 'kind~is_not~folder' 'date_added~older_than~30 days'
  echo "COMMIT;"
}

[ -f "$DB" ] || { echo "Forel has no data yet. Install it (brew install --cask forel), open it once, then quit it."; exit 1; }
VERSION="$(sqlite3 -readonly "$DB" 'PRAGMA user_version')"
[ "$VERSION" = 8 ] || { echo "This script knows Forel database version 8, but yours is $VERSION. Stopping."; exit 1; }
COUNT="$(sqlite3 -readonly "$DB" 'SELECT count(*) FROM watched_folders')"
[ "$COUNT" = 0 ] || { echo "Forel already watches $COUNT folder(s). Stopping, so your rules are not changed."; exit 1; }
if [ "$DRY" = 1 ]; then sql; echo "-- Dry run only. Nothing was changed."; exit 0; fi
if [ -z "${FOREL_DB:-}" ] && pgrep -f '^/Applications/Forel.app/Contents/MacOS/' >/dev/null; then
  echo "Quit Forel first, then run this again."; exit 1
fi

BACKUP="$HOME/Documents/forel-backup-$(date +%Y%m%d-%H%M%S).db"
mkdir -p "$HOME/Documents"
sqlite3 "$DB" "VACUUM INTO $(q "$BACKUP")"
sql | sqlite3 -bail "$DB"
echo "Added 9 rules (one is off). Backup: $BACKUP"
echo "Open Forel, review the rules, then turn on watching."
