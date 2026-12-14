#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing official Arch packages..."
sudo pacman -S --needed --noconfirm - < "$SCRIPT_DIR/pkglist.txt"

if [ -s "$SCRIPT_DIR/aurlist.txt" ]; then
  if ! command -v yay >/dev/null 2>&1; then
    echo "==> Installing yay..."
    sudo pacman -S --needed --noconfirm base-devel git
    git clone https://aur.archlinux.org/yay.git /tmp/yay-build
    (cd /tmp/yay-build && makepkg -si --noconfirm)
    rm -rf /tmp/yay-build
  fi
  echo "==> Installing AUR packages..."
  yay -S --needed --noconfirm - < "$SCRIPT_DIR/aurlist.txt"
fi

echo "==> Restoring dotfiles..."
mkdir -p ~/.config ~/.local/share/icons ~/Pictures
cp -a "$SCRIPT_DIR/.config/"* ~/.config/
cp -a "$SCRIPT_DIR/.zshrc" "$SCRIPT_DIR/.bashrc" ~/
[ -d "$SCRIPT_DIR/Pictures/pokemon-gifs" ] && cp -a "$SCRIPT_DIR/Pictures/pokemon-gifs" ~/Pictures/
[ -d "$SCRIPT_DIR/icons" ] && cp -a "$SCRIPT_DIR/icons/"* ~/.local/share/icons/

chmod +x ~/.config/bin/*.sh 2>/dev/null || true

echo "==> Done! Reboot or log in to Hyprland."
