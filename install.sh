#!/usr/bin/env bash
###############################################################################
# arch-dotfiles — One-command restore for a fresh Arch + Hyprland install
#
# Usage (on a fresh Arch install, run as your normal user — NOT root):
#
#   git clone https://github.com/SHUBHAM-18-2008/arch-dotfiles.git
#   cd arch-dotfiles
#   chmod +x install.sh
#   ./install.sh
#
# What it does:
#   1. Installs official Arch packages (pkglist.txt) — skips any that fail
#   2. Bootstraps yay, then installs AUR packages (aurlist.txt) — skips failures
#   3. Backs up any existing ~/.config + dotfiles (never overwrites silently)
#   4. Restores your full ~/.config (Hyprland, Waybar, Rofi, Kitty, Nvim, etc.)
#   5. Restores dotfiles (.zshrc, .p10k.zsh, etc.) + window_switcher.py
#   6. Enables essential services (NetworkManager, Bluetooth, PipeWire, SDDM)
#   7. Sets zsh as your default shell
###############################################################################
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config.backup-$(date +%Y%m%d-%H%M%S)"
FAILED=()

have() { command -v "$1" >/dev/null 2>&1; }

warn() { echo "   [warn] $*" >&2; }

echo "==> arch-dotfiles one-command restore"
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
sudo pacman -Syu --needed --noconfirm || warn "full system sync had issues (continuing...)"

if [ -s "$SCRIPT_DIR/pkglist.txt" ]; then
  while IFS= read -r pkg || [ -n "$pkg" ]; do
    # skip blank lines and comments
    [[ -z "$pkg" || "$pkg" == \#* ]] && continue
    if sudo pacman -S --needed --noconfirm "$pkg" 2>/dev/null; then
      echo "   ok: $pkg"
    else
      warn "failed: $pkg"
      FAILED+=("$pkg")
    fi
  done < "$SCRIPT_DIR/pkglist.txt"
fi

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
  while IFS= read -r pkg || [ -n "$pkg" ]; do
    [[ -z "$pkg" || "$pkg" == \#* ]] && continue
    if yay -S --needed --noconfirm "$pkg" 2>/dev/null; then
      echo "   ok: $pkg"
    else
      warn "failed: $pkg"
      FAILED+=("$pkg")
    fi
  done < "$SCRIPT_DIR/aurlist.txt"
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
echo "==> RESTORE COMPLETE."
echo "==> Old configs were backed up to: $BACKUP_DIR"
if [ "${#FAILED[@]}" -gt 0 ]; then
  echo "==> Some packages failed to install (hardware-specific or unavailable):"
  for f in "${FAILED[@]}"; do echo "      - $f"; done
  echo "==> You can install them manually later if needed."
fi
echo "==> Reboot (or log out and back in) to start Hyprland."
echo "============================================================"
