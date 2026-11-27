# Hariom's Dotfiles

Arch Linux + Hyprland setup with ml4w-glass-center theme.

## Stack
- WM: Hyprland
- Bar: Waybar
- Terminal: Kitty
- Shell: Zsh
- Launcher: Rofi
- Notifications: Swaync
- Lock: Hyprlock

## Fresh Install
```bash
# 1. Install Arch Linux (base only, no DE)
# 2. Clone this repo
git clone https://github.com/hariomop12/dotfiles.git
cd dotfiles

# 3. Run installer
chmod +x install.sh
./install.sh
```

## Minimal profile (kitty + tmux + bash)

For a portable, distro-agnostic setup without Hyprland:

```bash
git clone https://github.com/hariomop12/dotfiles.git ~/dotfiles
chmod +x ~/dotfiles/minimal/install.sh
~/dotfiles/minimal/install.sh
```

It symlinks (and backs up any existing files first):

| Repo file | Installed at |
| --- | --- |
| `minimal/kitty.conf` | `~/.config/kitty/kitty.conf` |
| `minimal/tmux.conf` | `~/.tmux.conf` |
| `minimal/bashrc-hariom` | `~/.bashrc-hariom` (sourced from `~/.bashrc`) |

tmux reads `~/.tmux.conf` first; on tmux >= 3.2 it also accepts
`~/.config/tmux/tmux.conf` when `~/.tmux.conf` is absent. Apply changes with
`tmux source-file ~/.tmux.conf` or `prefix + r`.

Re-running the installer is safe: it never deletes your files, it makes
timestamped `.bak.*` copies before replacing anything.
