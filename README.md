<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/84f60041-689a-43a0-a23d-73a2719b1e68" />

https://github.com/user-attachments/assets/33e062df-0ef5-4445-acce-7590d82b78ce

### auto installation 
```bash
sudo pacman -Syu --needed --noconfirm git && git clone https://github.com/sudqa/arch-dotfiles ~/arch-dotfiles && bash ~/arch-dotfiles/install.sh
```

### manual installation 
yay
```bash
sudo pacman -S --needed git base-devel
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```

hdd (skip if no disk)
```bash
sudo mkdir /mnt/hdd
sudo vim /etc/fstab
UUID=4ACAE882CAE86B9F  /mnt/hdd  ntfs-3g  uid=1000,gid=1000,umask=022,nofail  0  0
```

req pkgs
```bash
sudo pacman -S --noconfirm kitty ntfs-3g noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra adw-gtk-theme
```

mv the files to .config and reboot
