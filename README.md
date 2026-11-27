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

### Quick reference

Load `bashrc-hariom` into the **current** shell (no new terminal needed):

```bash
source ~/.bashrc-hariom     # or just: rl   (alias defined in the file)
```

Kitty splits (kitty calls a split a "window"):

| Key | Action |
| --- | --- |
| `ctrl+shift+s` | split side-by-side (vertical divider) |
| `ctrl+shift+d` | split top/bottom (horizontal divider) |
| `ctrl+alt+arrows` | move focus between panes |
| `ctrl+shift+]` / `ctrl+shift+[` | next / previous pane |
| `ctrl+shift+r` then arrows, `Enter` | resize pane interactively |
| `ctrl+shift+w` | close pane |
| `ctrl+shift+l` | cycle layouts |
| `ctrl+shift+f5` | reload kitty.conf after editing |

Everything in `~/.config/kitty/kitty.conf` and `~/.tmux.conf` is a symlink to
this repo, so `git pull` updates your live setup.
