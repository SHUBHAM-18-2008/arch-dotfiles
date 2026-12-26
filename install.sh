#!/usr/bin/env bash
###############################################################################
# arch-dotfiles — One-command restore for a fresh Arch + Hyprland install
#
# Usage (on a fresh Arch install):
#   git clone https://github.com/SHUBHAM-18-2008/arch-dotfiles.git
#   cd arch-dotfiles
#   ./install.sh
#
# What it does:
#   1. Installs official Arch packages (pkglist.txt)
#   2. Installs yay + AUR packages (aurlist.txt)
#   3. Backs up any existing ~/.config + dotfiles
#   4. Restores all configs (Hyprland, Waybar, Rofi, Kitty, Nvim, etc.)
#   5. Enables essential services (NetworkManager, Bluetooth, PipeWire, SDDM)
#   6. Sets zsh as your default shell
###############################################################################
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config.backup-$(date +%Y%m%d-%H%M%S)"

have() { command -v "$1" >/dev/null 2>&1; }

echo "==> arch-dotfiles installer"
echo "==> Backing up existing configs to $BACKUP_DIR (if any exist)..."

# --- Back up anything that already exists so nothing is silently lost ---
mkdir -p "$BACKUP_DIR"
for item in "$HOME/.config" "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" \
            "$HOME/.bash_logout" "$HOME/.zlogin" "$HOME/.gtkrc-2.0" "$HOME/.p10k.zsh"; do
  if [ -e "$item" ]; then
    mv "$item" "$BACKUP_DIR/$(basename "$item")"
    echo "   backed up: $item"
  fi
done

# --- 1. Official packages ---
echo "==> Installing official Arch packages..."
sudo pacman -Syu --needed --noconfirm
sudo pacman -S --needed --noconfirm - < "$SCRIPT_DIR/pkglist.txt"

# --- 2. yay + AUR packages ---
if [ -s "$SCRIPT_DIR/aurlist.txt" ]; then
  if ! have yay; then
    echo "==> Installing yay (AUR helper)..."
    sudo pacman -S --needed --noconfirm base-devel git
    git clone https://aur.archlinux.org/yay.git /tmp/yay-build
    (cd /tmp/yay-build && makepkg -si --noconfirm)
    rm -rf /tmp/yay-build
  fi
  echo "==> Installing AUR packages..."
  yay -S --needed --noconfirm - < "$SCRIPT_DIR/aurlist.txt"
fi

# --- 3. Restore dotfiles & configs ---
echo "==> Restoring dotfiles and ~/.config..."
mkdir -p "$HOME/.config" "$HOME/.local/share/icons" "$HOME/Pictures"

cp -a "$SCRIPT_DIR/.config/"* "$HOME/.config/"

for dotfile in .zshrc .bashrc .bash_profile .bash_logout .zlogin .gtkrc-2.0 .p10k.zsh; do
  [ -f "$SCRIPT_DIR/$dotfile" ] && cp -a "$SCRIPT_DIR/$dotfile" "$HOME/$dotfile"
done

# launcher script
[ -f "$SCRIPT_DIR/window_switcher.py" ] && cp -a "$SCRIPT_DIR/window_switcher.py" "$HOME/window_switcher.py" && chmod +x "$HOME/window_switcher.py"

# icons + non-personal assets (pokemon gifs for kitty)
[ -d "$SCRIPT_DIR/icons" ] && cp -a "$SCRIPT_DIR/icons/"* "$HOME/.local/share/icons/"
[ -d "$SCRIPT_DIR/Pictures/pokemon-gifs" ] && cp -a "$SCRIPT_DIR/Pictures/pokemon-gifs" "$HOME/Pictures/"

chmod +x "$HOME/.config/bin"/*.sh 2>/dev/null || true

# --- 4. Enable essential services ---
echo "==> Enabling system services..."
sudo systemctl enable NetworkManager 2>/dev/null || true
sudo systemctl enable bluetooth 2>/dev/null || true
sudo systemctl enable pipewire 2>/dev/null || true
sudo systemctl enable pipewire-pulse 2>/dev/null || true
sudo systemctl enable wireplumber 2>/dev/null || true
sudo systemctl enable ly 2>/dev/null || sudo systemctl enable sddm 2>/dev/null || true
sudo systemctl enable zram-generator 2>/dev/null || true

# --- 5. Default shell ---
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  echo "==> Setting zsh as default shell..."
  chsh -s "$(command -v zsh)" "$USER" || true
fi

echo ""
echo "============================================================"
echo "==> DONE! Your Arch + Hyprland dotfiles have been restored."
echo "==> Old configs were backed up to: $BACKUP_DIR"
echo "==> Reboot (or log out and back in) to start Hyprland."
echo "============================================================"
