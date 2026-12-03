#!/usr/bin/env bash
# copies each top-level dir in this repo to ~/.config/<dir>
# existing targets are backed up first. --link symlinks instead of copying.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"
LINK=0
[[ ${1:-} == --link ]] && LINK=1

mkdir -p "$DEST"

for dir in "$REPO"/*/; do
  name="$(basename "$dir")"
  target="$DEST/$name"

  if [[ -e $target || -L $target ]]; then
    mkdir -p "$BACKUP"
    mv "$target" "$BACKUP/$name"
    echo "backed up $target"
  fi

  if (( LINK )); then
    ln -s "${dir%/}" "$target"
    echo "linked $name"
  else
    cp -r "${dir%/}" "$target"
    echo "copied $name"
  fi
done
