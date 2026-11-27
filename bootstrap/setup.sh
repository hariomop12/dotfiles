#!/usr/bin/env bash
# One-line bootstrap. Safe to paste on a fresh machine:
#   curl -fsSL https://raw.githubusercontent.com/hariomop12/dotfiles/main/bootstrap/setup.sh | bash
#
# It ONLY creates ~/.hariom-env. Nothing in the host home/config is modified.
set -Eeuo pipefail

PREFIX="${HOME}/.hariom-env"
REPO_URL="https://github.com/hariomop12/dotfiles.git"

log() { printf '\033[0;32m[+]\033[0m %s\n' "$*"; }
die() { printf '\033[0;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

case "$PREFIX" in
    "$HOME"/.hariom-env) ;;
    *) die "Refusing unexpected prefix: $PREFIX" ;;
esac

if [ -e "$PREFIX" ]; then
    die "$PREFIX already exists. Nothing was touched.
Run '${PREFIX}/uninstall.sh' first if you want a fresh install."
fi

command -v git >/dev/null 2>&1 || die "git is required"
command -v curl >/dev/null 2>&1 || die "curl is required"

CREATED=no
cleanup_on_error() {
    if [ "$CREATED" = yes ]; then
        printf '\033[1;33m[!]\033[0m Cleaning up partial install: %s\n' "$PREFIX" >&2
        rm -rf "$PREFIX"
    fi
}
trap cleanup_on_error ERR

log "Creating isolated prefix: $PREFIX"
mkdir -p "$PREFIX"
CREATED=yes

log "Cloning dotfiles (shallow) into $PREFIX/dotfiles"
git clone --depth 1 "$REPO_URL" "$PREFIX/dotfiles"
CREATED=no

log "Delegating to $PREFIX/dotfiles/bootstrap/install.sh"
exec bash "$PREFIX/dotfiles/bootstrap/install.sh"
