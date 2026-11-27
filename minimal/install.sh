#!/usr/bin/env bash
# Install the minimal profile: kitty + tmux + bashrc-hariom.
# Safe to re-run: existing files are backed up once with a timestamp.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log()   { printf "${GREEN}[+]${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}[!]${NC} %s\n" "$1"; }
error() { printf "${RED}[x]${NC} %s\n" "$1" >&2; }

backup() {
    local target="$1" bak="${1}.bak.$(date +%Y%m%d-%H%M%S)"
    mv "$target" "$bak"
    warn "Moved $target -> $bak"
}

backup_copy() {
    local target="$1" bak="${1}.bak.$(date +%Y%m%d-%H%M%S)"
    cp -a "$target" "$bak"
    warn "Backed up $target -> $bak"
}

link_file() {
    local src="$REPO_DIR/minimal/$1" dest="$2"
    [ -f "$src" ] || { error "Missing $src"; exit 1; }
    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
        log "Already linked: $dest"
        return
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup "$dest"
    fi
    ln -s "$src" "$dest"
    log "Linked $dest -> $src"
}

# ~/.bashrc stays a normal file; it just sources the repo file.
MARKER='# hariom-dotfiles: load bashrc-hariom'
SOURCE_LINE='[ -f "$HOME/.bashrc-hariom" ] && . "$HOME/.bashrc-hariom"'

wire_bashrc() {
    if [ ! -f "$HOME/.bashrc" ]; then
        printf '%s\n%s\n' "$MARKER" "$SOURCE_LINE" > "$HOME/.bashrc"
        log "Created ~/.bashrc with bashrc-hariom loader"
        return
    fi
    if grep -Fq "$MARKER" "$HOME/.bashrc"; then
        log "~/.bashrc already sources bashrc-hariom"
        return
    fi
    backup_copy "$HOME/.bashrc"
    printf '\n%s\n%s\n' "$MARKER" "$SOURCE_LINE" >> "$HOME/.bashrc"
    log "Added bashrc-hariom loader to ~/.bashrc"
}

echo "======================================"
echo " Hariom's minimal dotfiles installer"
echo "======================================"

link_file kitty.conf "$HOME/.config/kitty/kitty.conf"
link_file tmux.conf  "$HOME/.tmux.conf"
link_file bashrc-hariom "$HOME/.bashrc-hariom"
wire_bashrc

echo ""
log "Done. Next steps:"
echo "  - kitty:  ctrl+shift+f5  (reload config)"
echo "  - tmux:   tmux source-file ~/.tmux.conf   (or prefix + r)"
echo "  - bash:   exec bash      (or open a new terminal)"
