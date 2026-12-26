# arch-dotfiles

Personal Arch Linux + Hyprland setup (Waybar, Kitty, Rofi app launcher, Fastfetch, SwayNC, Matugen, Neovim, macOS cursors, Pokémon GIFs).

## One-Command Restore (Fresh Arch Install)

On a fresh Arch install (run as your normal user, NOT root):

```bash
git clone https://github.com/SHUBHAM-18-2008/arch-dotfiles.git
cd arch-dotfiles
chmod +x install.sh
./install.sh
```

That's it. The script will:
1. Install all official Arch packages (`pkglist.txt`)
2. Install `yay` + all AUR packages (`aurlist.txt`)
3. Back up any existing configs to `~/.config.backup-<timestamp>`
4. Restore your full `~/.config` (Hyprland, Waybar, Rofi, Kitty, Nvim, etc.) and dotfiles
5. Enable NetworkManager, Bluetooth, PipeWire, and the display manager
6. Set `zsh` as your default shell

Then reboot and log in to Hyprland.

## What's included

- `pkglist.txt` — official Arch packages (desktop, drivers, fonts, tools)
- `aurlist.txt` — AUR packages (yay, matugen, waypaper, brave, darkly, etc.)
- `.config/` — Hyprland, Waybar, Rofi, Kitty, Nvim, SwayNC, Fastfetch, Matugen, menus, GTK/Qt, and more
- Dotfiles — `.zshrc`, `.bashrc`, `.p10k.zsh`, `.gtkrc-2.0`, etc.
- `icons/` + `Pictures/pokemon-gifs` (non-personal assets)

## What's NOT included (personal data)

Personal folders are intentionally excluded so they aren't uploaded:
`~/Downloads`, `~/Documents`, `~/Pictures` (personal photos), `~/Music`, `~/Videos`,
`~/Desktop`, `~/Projects`, `~/Games`, plus browser profiles (Chrome/Brave/Discord/Steam)
and shell history.

Install those apps separately if you want them:
```bash
yay -S steam google-chrome discord ...   # your personal apps
```
