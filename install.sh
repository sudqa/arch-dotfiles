#!/usr/bin/env bash
# arch dotfiles installer (gum tui). idempotent, safe to rerun.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"

# --- edit these ---
HDD_UUID="4ACAE882CAE86B9F"
HDD_MOUNT="/mnt/hdd"
PACKAGES=(kitty fuzzel mpv eog ntfs-3g rocm-smi-lib xdg-desktop-portal xdg-desktop-portal-wlr)
THEMES_FONTS=(noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra adw-gtk-theme)
# ------------------

[[ $EUID -eq 0 ]] && { echo "run as normal user, not root"; exit 1; }
command -v pacman >/dev/null || { echo "not arch"; exit 1; }

# gum bootstrap
command -v gum >/dev/null || sudo pacman -S --needed --noconfirm gum

step() { gum style --foreground 4 --bold "==> $*"; }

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
  mapfile -t dirs < <(find "$REPO" -mindepth 1 -maxdepth 1 -type d -not -name '.*' -printf '%f\n' | sort)
  ((${#dirs[@]})) || { echo "no config dirs found"; return; }
  step "choose config dirs"
  mapfile -t picked < <(gum choose --no-limit --selected="$(IFS=,; echo "${dirs[*]}")" "${dirs[@]}")
  ((${#picked[@]})) || { echo "nothing selected"; return; }
  mode=$(gum choose --header "install mode" copy link)
  mkdir -p "$CONFIG_DEST"
  for name in "${picked[@]}"; do
    target="$CONFIG_DEST/$name"
    if [[ -e $target || -L $target ]]; then
      mkdir -p "$BACKUP"
      mv "$target" "$BACKUP/$name"
      echo "backed up $name"
    fi
    if [[ $mode == link ]]; then ln -s "$REPO/$name" "$target"; else cp -r "$REPO/$name" "$target"; fi
    echo "$mode $name"
  done
}

STEPS=("yay (aur helper)" "mount hdd" "packages" "themes and fonts" "dotfiles")
mapfile -t chosen < <(gum choose --no-limit --header "select steps" \
  --selected="$(IFS=,; echo "${STEPS[*]}")" "${STEPS[@]}")
((${#chosen[@]})) || { echo "nothing selected"; exit 0; }
gum confirm "run: ${chosen[*]} ?" || exit 0

for s in "${chosen[@]}"; do
  case "$s" in
    "yay (aur helper)") install_yay ;;
    "mount hdd")        mount_hdd ;;
    "packages")         install_packages ;;
    "themes and fonts") install_themes_fonts ;;
    "dotfiles")         install_dotfiles ;;
  esac
done

step "done"
