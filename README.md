# Hariom's Dotfiles

Portable kitty + bash setup. The original Hyprland config is still in `config/`.

## Portable files

| Repo file | Installed at |
| --- | --- |
| `minimal/kitty.conf` | `~/.config/kitty/kitty.conf` |
| `minimal/bashrc-hariom` | `~/.bashrc-hariom` (sourced from `~/.bashrc`) |
| `minimal/tmux.conf` | optional (`tmux source-file minimal/tmux.conf`) |

If not already linked, set it up with:

```bash
git clone https://github.com/hariomop12/dotfiles.git ~/dotfiles
mkdir -p ~/.config/kitty
ln -sfn ~/dotfiles/minimal/kitty.conf ~/.config/kitty/kitty.conf
ln -sfn ~/dotfiles/minimal/bashrc-hariom ~/.bashrc-hariom
grep -q 'bashrc-hariom' ~/.bashrc || echo 'source ~/.bashrc-hariom' >> ~/.bashrc
```

tmux is used with defaults; `minimal/tmux.conf` is there only if needed:

```bash
tmux source-file ~/dotfiles/minimal/tmux.conf
```

Everything is a symlink to this repo, so `git pull` updates the live setup.
In kitty press `ctrl+shift+f5` after pulling.

## Bash aliases

Load into the current shell with `source ~/.bashrc-hariom` (or just `rl`).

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
| `dot` | `cd "$HOME/dotfiles"` | jump to this repo |
| `t` | `tmux` | start tmux |
| `ta <name>` | `tmux attach -t <name>` | attach to a session |
| `tls` | `tmux list-sessions` | list sessions |
| `rl` | `source ~/.bashrc-hariom` | reload aliases in this shell |

Extras: colored `ls`/`grep`, zoxide `z <dir>` and fzf keybindings
(`ctrl+r`, `ctrl+t`, `alt+c`) load automatically when installed.
`echo $HARIOM_BASHRC_LOADED` → `1` means the file is loaded.

## Kitty shortcuts

| Key | Action |
| --- | --- |
| `ctrl+shift+s` | split side-by-side |
| `ctrl+shift+d` | split top/bottom |
| `ctrl+shift+enter` | new pane in current tab |
| `ctrl+shift+t` | new tab |
| `ctrl+alt+left/right/up/down` | move focus between panes |
| `ctrl+shift+]` / `ctrl+shift+[` | next / previous pane |
| `ctrl+shift+r` then arrows, `Enter` | resize pane |
| `ctrl+shift+w` | close pane |
| `ctrl+shift+l` | cycle layouts |
| `ctrl+shift+c` / `ctrl+shift+v` | copy / paste |
| `ctrl+shift+f5` | reload kitty.conf |
| `ctrl+shift+f2` | open kitty.conf in editor |
| `f11` | toggle fullscreen |

## Hyprland setup (original)

Arch + Hyprland with the ml4w-glass-center theme lives in `config/`.
Run the root `install.sh` to link it.
