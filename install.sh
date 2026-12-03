#!/usr/bin/env bash
# arch dotfiles installer. idempotent, safe to rerun.
# usage: ./install.sh [-y|--yes]   (-y skips all prompts, installs everything)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"

# --- edit these ---
HDD_UUID="4ACAE882CAE86B9F"
HDD_MOUNT="/mnt/hdd"
PACKAGES=(kitty fuzzel ntfs-3g rocm-smi-lib xdg-desktop-portal xdg-desktop-portal-wlr)
THEMES_FONTS=(noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra adw-gtk-theme)
# ------------------

YES=0
[[ ${1:-} == -y || ${1:-} == --yes ]] && YES=1

[[ $EUID -eq 0 ]] && { echo "run as normal user, not root"; exit 1; }
command -v pacman >/dev/null || { echo "not arch"; exit 1; }

step() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ask()  { (( YES )) && return 0; read -r -p "$1 [Y/n] " a; [[ -z $a || $a =~ ^[Yy] ]]; }

install_yay() {
  if command -v yay >/dev/null; then step "yay already installed"; return; fi
  step "installing yay"
  sudo pacman -S --needed --noconfirm git base-devel
  tmp="$(mktemp -d)"
  git clone https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --noconfirm)
  rm -rf "$tmp"
}

mount_hdd() {
  step "configuring hdd mount"
  sudo pacman -S --needed --noconfirm ntfs-3g
  sudo mkdir -p "$HDD_MOUNT"
  if grep -q "$HDD_UUID" /etc/fstab; then
    echo "fstab entry exists, skipping"
  else
    sudo cp /etc/fstab "/etc/fstab.bak.$(date +%s)"
    echo "UUID=$HDD_UUID  $HDD_MOUNT  ntfs-3g  uid=1000,gid=1000,umask=022,nofail  0  0" \
      | sudo tee -a /etc/fstab >/dev/null
    echo "added fstab entry (backup saved)"
  fi
  sudo systemctl daemon-reload
  sudo mount -a || echo "mount failed, check uuid"
}

install_packages() {
  step "installing packages"
  sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
}

install_themes_fonts() {
  step "installing themes and fonts"
  sudo pacman -S --needed --noconfirm "${THEMES_FONTS[@]}"
}

install_dotfiles() {
  step "installing dotfiles to $CONFIG_DEST"
  mkdir -p "$CONFIG_DEST"
  for dir in "$REPO"/*/; do
    name="$(basename "$dir")"
    ask "install $name?" || continue
    target="$CONFIG_DEST/$name"
    if [[ -e $target || -L $target ]]; then
      mkdir -p "$BACKUP"
      mv "$target" "$BACKUP/$name"
      echo "backed up $name"
    fi
    cp -r "${dir%/}" "$target"
    echo "copied $name"
  done
}

ask "yay (aur helper)?"   && install_yay
ask "mount hdd?"          && mount_hdd
ask "packages?"           && install_packages
ask "themes and fonts?"   && install_themes_fonts
ask "dotfiles?"           && install_dotfiles

step "done"
