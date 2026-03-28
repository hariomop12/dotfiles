#!/usr/bin/env bash

set -e

echo "================================"
echo " Hariom's Dotfiles Installer"
echo "================================"

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[x]${NC} $1"; }

# Step 1: Install paru if not present
install_paru() {
    if ! command -v paru &>/dev/null; then
        log "Installing paru AUR helper..."
        sudo pacman -S --needed git base-devel
        git clone https://aur.archlinux.org/paru.git /tmp/paru
        cd /tmp/paru && makepkg -si --noconfirm
        cd "$DOTFILES_DIR"
    else
        log "paru already installed"
    fi
}

# Step 2: Install all packages
install_packages() {
    log "Installing packages..."
    # Filter comments and empty lines
    packages=$(grep -v '^#' "$DOTFILES_DIR/packages.txt" | grep -v '^$' | tr '\n' ' ')
    paru -S --needed --noconfirm $packages
}

# Step 3: Copy configs
install_configs() {
    log "Copying configs to ~/.config/..."
    for dir in "$DOTFILES_DIR/config"/*/; do
        name=$(basename "$dir")
        if [ -d "$HOME/.config/$name" ]; then
            warn "Backing up existing ~/.config/$name to ~/.config/${name}.bak"
            mv "$HOME/.config/$name" "$HOME/.config/${name}.bak"
        fi
        cp -r "$dir" "$HOME/.config/$name"
        log "Installed: $name"
    done
}

# Step 4: Copy home dotfiles
install_home() {
    log "Copying home dotfiles..."
    [ -f "$DOTFILES_DIR/home/.zshrc" ]    && cp "$DOTFILES_DIR/home/.zshrc"    ~/
    [ -f "$DOTFILES_DIR/home/.bashrc" ]   && cp "$DOTFILES_DIR/home/.bashrc"   ~/
    [ -f "$DOTFILES_DIR/home/.gitconfig" ] && cp "$DOTFILES_DIR/home/.gitconfig" ~/
}

# Step 5: Set zsh as default shell
set_shell() {
    if [ "$SHELL" != "$(which zsh)" ]; then
        log "Setting zsh as default shell..."
        chsh -s "$(which zsh)"
    fi
}

# Step 6: Enable services
enable_services() {
    log "Enabling services..."
    sudo systemctl enable --now NetworkManager
    sudo systemctl enable --now bluetooth
    sudo systemctl enable --now docker
    sudo usermod -aG docker "$USER"
}

# Main
echo ""
echo "What do you want to install?"
echo "1) Everything (full install)"
echo "2) Configs only"
echo "3) Packages only"
read -rp "Choice [1-3]: " choice

case $choice in
    1)
        install_paru
        install_packages
        install_configs
        install_home
        set_shell
        enable_services
        ;;
    2)
        install_configs
        install_home
        ;;
    3)
        install_paru
        install_packages
        ;;
    *)
        error "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN} Done! Please reboot your system${NC}"
echo -e "${GREEN}================================${NC}"
