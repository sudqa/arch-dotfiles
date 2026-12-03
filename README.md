https://github.com/user-attachments/assets/33e062df-0ef5-4445-acce-7590d82b78ce

## Auto Installer
```bash
sudo pacman -Syu --needed --noconfirm git && git clone https://github.com/sudqa/arch-dotfiles ~/arch-dotfiles && bash ~/arch-dotfiles/install.sh
```

## Manual Install
### Install `yay` (AUR Helper)
```bash
sudo pacman -S --needed git base-devel
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```
---
### Mounting HDD
```bash
sudo mkdir /mnt/hdd
sudo vim /etc/fstab
```
Add to `/etc/fstab`
```
UUID=4ACAE882CAE86B9F  /mnt/hdd  ntfs-3g  uid=1000,gid=1000,umask=022,nofail  0  0
```
---
### Required Packages
```bash
sudo pacman -S --noconfirm kitty fuzzel ntfs-3g rocm-smi-lib xdg-desktop-portal xdg-desktop-portal-wlr 
```

### Required Themes and Fonts
```bash
sudo pacman -S --noconfirm noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra adw-gtk-theme
```

