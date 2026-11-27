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

### Quick reference: bash aliases

All aliases live in `minimal/bashrc-hariom`. Load them into the **current**
shell (no new terminal needed) with:

```bash
source ~/.bashrc-hariom     # after that, just: rl
```

| Alias | Command | What it does |
| --- | --- | --- |
| `ll` | `ls -alF` | long listing, all files |
| `la` | `ls -A` | all files except `.` / `..` |
| `l` | `ls -CF` | compact columns |
| `c` | `clear` | clear screen |
| `h` | `history` | command history |
| `gs` | `git status` | working tree status |
| `ga` | `git add .` | stage everything |
| `gc 'msg'` | `git commit -m 'msg'` | commit with message |
| `glog` | `git log --oneline --graph --decorate -20` | compact graph log |
| `gp` | `git push` | push current branch |
| `gl` | `git pull` | pull current branch |
| `y` | `yazi` | file manager |
| `dot` | `cd "${HARIOM_PREFIX:-$HOME}/dotfiles"` | jump to this repo (isolated env aware) |
| `t` | `tmux` | start tmux |
| `ta <name>` | `tmux attach -t <name>` | attach to a session |
| `tls` | `tmux list-sessions` | list sessions |
| `rl` | `source "${HARIOM_RCFILE:-$HOME/.bashrc-hariom}"` | reload aliases in this shell |

Extras: `ls` and `grep` get `--color=auto` when `dircolors` is available;
zoxide adds `z <dir>` when installed; fzf keybindings (`ctrl+r`, `ctrl+t`,
`alt+c`) load automatically. Check `echo $HARIOM_BASHRC_LOADED` — `1` means
the file is loaded.

### Quick reference: kitty shortcuts

From `minimal/kitty.conf` (kitty calls a split a "window"):

| Key | Action |
| --- | --- |
| `ctrl+shift+s` | split side-by-side (vertical divider) |
| `ctrl+shift+d` | split top/bottom (horizontal divider) |
| `ctrl+shift+enter` | new pane in current tab |
| `ctrl+shift+t` | new tab |
| `ctrl+alt+left/right/up/down` | move focus between panes |
| `ctrl+shift+]` / `ctrl+shift+[` | next / previous pane |
| `ctrl+shift+r` then arrows, `Enter` | resize pane interactively |
| `ctrl+shift+w` | close pane |
| `ctrl+shift+l` | cycle layouts (splits, tall, stack, grid) |
| `ctrl+shift+c` / `ctrl+shift+v` | copy / paste |
| `ctrl+shift+f5` | reload kitty.conf after editing |
| `ctrl+shift+f2` | open kitty.conf in your editor |
| `f11` | toggle fullscreen |
| `Super + H` | minimize kitty window (GNOME shortcut, not a kitty action) |

Everything in `~/.config/kitty/kitty.conf` and `~/.tmux.conf` is a symlink to
this repo, so `git pull` updates your live setup. After pulling, press
`ctrl+shift+f5` in kitty (or restart it) to pick up changes.

## Isolated one-click environment (~/.hariom-env)

A second, **fully isolated** profile for a fresh machine. It never touches the
host setup: no `sudo`, no `apt install`, no edits to `~/.bashrc`, `~/.config`,
`~/bin`, no desktop entries and no symlinks outside `~/.hariom-env`.

```bash
curl -fsSL https://raw.githubusercontent.com/hariomop12/dotfiles/main/bootstrap/setup.sh | bash
```

What it installs (all inside `~/.hariom-env`):

- kitty (official installer, `dest=$PREFIX launch=n`) + this repo's `minimal/kitty.conf`
- opencode (official standalone Linux binary)
- tmux (Ubuntu `.deb` **extracted**, not installed), yazi, ncdu, btop, neovim, fzf, zoxide
- Zen Browser AppImage (checksum verified) + isolated profile via XDG dirs

Launchers (host `kitty`, `tmux`, `bash` etc. stay exactly as they are):

| Command | Purpose |
| --- | --- |
| `~/.hariom-env/bin/hcheck` | verify what got installed |
| `~/.hariom-env/bin/hkitty` | kitty with isolated config |
| `~/.hariom-env/bin/htmux` | tmux with private socket `-L hariom` + isolated config |
| `~/.hariom-env/bin/hbash` | bash with `--rcfile` pointing at `bashrc-hariom` |
| `~/.hariom-env/bin/hzen` | Zen Browser with isolated XDG dirs |
| `~/.hariom-env/bin/hyazi`, `hbtop`, `hncdu`, `hnvim`, `hfzf`, `hzoxide`, `hopencode` | prefix binaries |
| `eval "$(~/.hariom-env/bin/henv)"` | activate the isolated env in the current shell |

Remove everything with one command (only `~/.hariom-env` is deleted):

```bash
~/.hariom-env/uninstall.sh           # interactive
~/.hariom-env/uninstall.sh --yes     # scripted
```

Directory layout:

```
~/.hariom-env/
├── bin/            # binaries + h* launchers
├── config/         # isolated kitty/tmux/fzf configs (XDG_CONFIG_HOME)
├── data/ cache/ state/
├── apps/zen.AppImage
├── opt/            # neovim, btop, yazi, tmux trees
├── dotfiles/       # shallow clone of this repo
├── log/setup.log
└── uninstall.sh
```

Re-running `setup.sh` is refused while the prefix exists (no silent overwrite).
Set `HARIOM_FORCE=1` when running `bootstrap/install.sh` directly to refresh
binaries.
