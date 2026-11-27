#!/usr/bin/env bash
# Hariom's isolated environment installer.
#
# Rules (non-negotiable):
#   * Everything lives under $HOME/.hariom-env
#   * No sudo, no apt install, no writes to ~/.config, ~/.bashrc, ~/bin, etc.
#   * Existing host tools/config are never modified or removed
set -Eeuo pipefail

PREFIX="${HOME}/.hariom-env"
REPO="${PREFIX}/dotfiles"
REPO_URL="https://github.com/hariomop12/dotfiles.git"
BIN="${PREFIX}/bin"
LOG="${PREFIX}/log/setup.log"
FORCE="${HARIOM_FORCE:-0}"

case "$PREFIX" in
    "$HOME"/.hariom-env) ;;
    *) printf '[x] Refusing unexpected prefix: %s\n' "$PREFIX" >&2; exit 1 ;;
esac

mkdir -p "${PREFIX}"/{bin,config/kitty,config/tmux,config/fzf,apps,state,data,cache,log,opt,tmp}
: > "$LOG"

log()   { printf '\033[0;32m[+]\033[0m %s\n' "$*"; echo "[$(date '+%F %T')] $*" >> "$LOG"; }
warn()  { printf '\033[1;33m[!]\033[0m %s\n' "$*"; echo "[$(date '+%F %T')] WARN: $*" >> "$LOG"; }
die()   { printf '\033[0;31m[x]\033[0m %s\n' "$*" >&2; echo "[$(date '+%F %T')] ERROR: $*" >> "$LOG"; exit 1; }
have()  { command -v "$1" >/dev/null 2>&1; }
step()  { local label="$1"; shift; log "--- $label ---"; if "$@"; then :; else warn "$label failed (continuing)"; fi; }

# Architecture mapping
case "$(uname -m)" in
    x86_64|amd64)
        FZF_ARCH='linux_amd64'; ZOIDE_ARCH='x86_64-unknown-linux-musl'
        YAZI_ARCH='x86_64-unknown-linux-gnu'; BTOP_ARCH='x86_64-unknown-linux-musl'
        NCDU_ARCH='x86_64'; ZEN_ARCH='x86_64'; OPENCODE_ARCH='linux-x64'
        KITTY_ARCH='x86_64' ;;
    aarch64|arm64)
        FZF_ARCH='linux_arm64'; ZOIDE_ARCH='aarch64-unknown-linux-musl'
        YAZI_ARCH='aarch64-unknown-linux-gnu'; BTOP_ARCH='aarch64-unknown-linux-musl'
        NCDU_ARCH='aarch64'; ZEN_ARCH='aarch64'; OPENCODE_ARCH='linux-arm64'
        KITTY_ARCH='arm64' ;;
    *) die "Unsupported architecture: $(uname -m)" ;;
esac

# ---------- helpers ----------
fetch() {
    local url="$1" dest="$2" sha="${3:-}" tmp="${PREFIX}/tmp/$(basename "$2").part"
    rm -f "$tmp"
    if have curl; then
        curl -fL --retry 3 -o "$tmp" "$url" || { warn "download failed: $url"; return 1; }
    elif have wget; then
        wget -q -O "$tmp" "$url" || { warn "download failed: $url"; return 1; }
    else
        warn "curl or wget required"; return 1
    fi
    if [ -n "$sha" ]; then
        local got; got="$(sha256sum "$tmp" | awk '{print $1}')"
        if [ "$got" != "$sha" ]; then
            warn "checksum mismatch for $(basename "$dest")"; rm -f "$tmp"; return 1
        fi
    fi
    mv "$tmp" "$dest"
}

gh_asset() {
    local repo="$1" pattern="$2" json
    json="$(curl -fsSL -m 30 "https://api.github.com/repos/${repo}/releases/latest")" || return 1
    if have jq; then
        printf '%s\n' "$json" | jq -r '.assets[]?.browser_download_url' | grep -E "$pattern" | head -1
    else
        printf '%s\n' "$json" | grep -o '"browser_download_url": "[^"]*"' \
            | sed 's/.*: "//; s/"$//' | grep -E "$pattern" | head -1
    fi
}

gh_digest() {
    local repo="$1" name="$2" json
    json="$(curl -fsSL -m 30 "https://api.github.com/repos/${repo}/releases/latest")" || return 1
    if have jq; then
        printf '%s\n' "$json" | jq -r --arg n "$name" '.assets[]? | select(.name==$n) | .digest // ""' | sed 's/^sha256://'
    else
        printf '%s\n' "$json" | grep -A2 "\"name\": \"${name}\"" | grep -o 'sha256:[a-f0-9]*' | head -1 | cut -d: -f2
    fi
}

# Single static binary from a tar archive: install_tar NAME URL [INNER_PATH]
install_tar() {
    local name="$1" url="$2" inner="${3:-$1}" dest="${BIN}/$1"
    if [ -x "$dest" ] && [ "$FORCE" != 1 ]; then log "$name already installed"; return 0; fi
    local archive="${PREFIX}/tmp/${name}.archive" dir="${PREFIX}/tmp/${name}.extract"
    rm -rf "$dir"; mkdir -p "$dir"
    fetch "$url" "$archive" || return 1
    tar -xf "$archive" -C "$dir" || { warn "cannot extract $name"; return 1; }
    local src="${dir}/${inner}"
    if [ ! -f "$src" ]; then
        src="$(find "$dir" -type f -name "$name" -perm -u+x | head -1)"
    fi
    [ -f "$src" ] || { warn "$name binary not found in archive"; return 1; }
    install -m 0755 "$src" "$dest"
    rm -rf "$dir" "$archive"
    log "Installed $name"
}

# Full extracted tree with a symlink into bin: install_tree NAME URL LINKNAME INNER_BIN
install_tree() {
    local name="$1" url="$2" link="$3" inner="$4"
    local dest="${PREFIX}/opt/${name}"
    if [ -x "${BIN}/${link}" ] && [ "$FORCE" != 1 ]; then log "$link already installed"; return 0; fi
    rm -rf "$dest"; mkdir -p "$dest"
    local archive="${PREFIX}/tmp/${name}.archive"
    fetch "$url" "$archive" || return 1
    tar -xf "$archive" -C "$dest" || { warn "cannot extract $name"; return 1; }
    local src="${dest}/${inner}"
    if [ ! -f "$src" ]; then
        src="$(find "$dest" -type f -name "$link" -perm -u+x | head -1)"
    fi
    [ -f "$src" ] || { warn "$link binary not found in $name archive"; return 1; }
    chmod 0755 "$src"
    ln -sfn "$src" "${BIN}/${link}"
    rm -f "$archive"
    log "Installed $link (tree: opt/$name)"
}

# ---------- 0. repo check ----------
if [ ! -d "${REPO}/.git" ]; then
    [ -e "$REPO" ] && die "$REPO exists but is not a git checkout"
    log "Cloning dotfiles into $REPO"
    git clone --depth 1 "$REPO_URL" "$REPO" || die "git clone failed"
fi

# ---------- 1. kitty ----------
install_kitty() {
    if [ -x "${PREFIX}/kitty.app/bin/kitty" ] && [ "$FORCE" != 1 ]; then
        log "kitty already installed"; return 0
    fi
    have curl || have wget || { warn "curl/wget missing, kitty skipped"; return 1; }
    log "Installing kitty into $PREFIX/kitty.app (launch=n, no host symlinks)"
    # shellcheck disable=SC2312
    curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh \
        | sh /dev/stdin dest="$PREFIX" launch=n
    [ -x "${PREFIX}/kitty.app/bin/kitty" ] || { warn "kitty binary missing after install"; return 1; }
    ln -sfn "${PREFIX}/kitty.app/bin/kitty" "${BIN}/kitty"
}

# ---------- 2. opencode (official standalone binary) ----------
install_opencode() {
    local url="https://opencode.ai/update/api/latest/cli/opencode/opencode-${OPENCODE_ARCH}.tar.gz"
    install_tar opencode "$url" opencode
}

# ---------- 3. terminal tools ----------
install_fzf() {
    local url; url="$(gh_asset junegunn/fzf "fzf-.*-${FZF_ARCH}\\.tar\\.gz$")"
    [ -n "$url" ] || { warn "fzf release not found"; return 1; }
    install_tar fzf "$url" fzf
    local bindings="https://raw.githubusercontent.com/junegunn/fzf/master/shell/key-bindings.bash"
    fetch "$bindings" "${PREFIX}/config/fzf/key-bindings.bash" || warn "fzf key-bindings download failed"
}

install_zoxide() {
    local url; url="$(gh_asset ajeetdsouza/zoxide "zoxide-.*-${ZOIDE_ARCH}\\.tar\\.gz$")"
    [ -n "$url" ] || { warn "zoxide release not found"; return 1; }
    install_tar zoxide "$url" zoxide
}

install_yazi() {
    [ -x "${BIN}/yazi" ] && [ "$FORCE" != 1 ] && { log "yazi already installed"; return 0; }
    local url; url="$(gh_asset sxyazi/yazi "yazi-${YAZI_ARCH}\\.zip$")"
    [ -n "$url" ] || { warn "yazi release not found"; return 1; }
    have unzip || { warn "unzip missing, yazi skipped"; return 1; }
    local archive="${PREFIX}/tmp/yazi.zip" dir="${PREFIX}/opt/yazi"
    fetch "$url" "$archive" || return 1
    rm -rf "$dir"; mkdir -p "$dir"
    unzip -q "$archive" -d "$dir" || { warn "cannot unzip yazi"; return 1; }
    local bin; bin="$(find "$dir" -type f -name yazi -perm -u+x | head -1)"
    [ -n "$bin" ] || { warn "yazi binary not found"; return 1; }
    chmod 0755 "$bin"
    ln -sfn "$bin" "${BIN}/yazi"
    if [ -f "$(dirname "$bin")/ya" ]; then ln -sfn "$(dirname "$bin")/ya" "${BIN}/ya"; fi
    rm -f "$archive"
    log "Installed yazi"
}

install_btop() {
    local url; url="$(gh_asset aristocratos/btop "btop-${BTOP_ARCH}\\.tar\\.gz$")"
    [ -n "$url" ] || { warn "btop release not found"; return 1; }
    install_tree btop "$url" btop btop/bin/btop
}

install_neovim() {
    local version="nvim-linux-x86_64"
    [ "$OPENCODE_ARCH" = "linux-arm64" ] && version="nvim-linux-arm64"
    local url="https://github.com/neovim/neovim/releases/latest/download/${version}.tar.gz"
    install_tree nvim "$url" nvim "${version}/bin/nvim"
}

install_ncdu() {
    local file; file="$(curl -fsSL -m 30 https://dev.yorhel.nl/download/ \
        | grep -oE "ncdu-[0-9][0-9.]*-linux-${NCDU_ARCH}\\.tar\\.gz" | sort -Vu | tail -1)"
    [ -n "$file" ] || { warn "ncdu release not found"; return 1; }
    install_tar ncdu "https://dev.yorhel.nl/download/${file}" ncdu
}

# tmux has no official static binary; extract the distro .deb without installing it.
install_tmux() {
    [ -x "${BIN}/tmux" ] && [ "$FORCE" != 1 ] && { log "tmux already installed"; return 0; }
    have apt-get || { warn "apt-get missing; tmux skipped (no system packages installed)"; return 1; }
    have dpkg-deb || { warn "dpkg-deb missing; tmux skipped"; return 1; }
    local tmp="${PREFIX}/tmp/tmux-deb" deb bin missing
    rm -rf "$tmp"; mkdir -p "$tmp"
    if ! (cd "$tmp" && apt-get download tmux); then warn "apt-get download tmux failed"; return 1; fi
    deb="$(find "$tmp" -name 'tmux_*.deb' | head -1)"
    [ -n "$deb" ] || { warn "tmux .deb not found"; return 1; }
    rm -rf "${PREFIX}/opt/tmux"; mkdir -p "${PREFIX}/opt/tmux"
    dpkg-deb -x "$deb" "${PREFIX}/opt/tmux" || { warn "cannot extract tmux .deb"; return 1; }
    bin="${PREFIX}/opt/tmux/usr/bin/tmux"
    [ -f "$bin" ] || { warn "tmux binary missing in .deb"; return 1; }
    install -m 0755 "$bin" "${BIN}/tmux"
    missing="$(ldd "$bin" 2>/dev/null | grep 'not found' || true)"
    [ -n "$missing" ] && warn "tmux needs shared libs not found on this host: $missing"
    rm -rf "$tmp"
    log "Installed tmux (extracted .deb, no apt install)"
}

# ---------- 4. Zen Browser AppImage ----------
install_zen() {
    [ -f "${PREFIX}/apps/zen.AppImage" ] && [ "$FORCE" != 1 ] && { log "Zen AppImage already present"; return 0; }
    local url="https://github.com/zen-browser/desktop/releases/latest/download/zen-${ZEN_ARCH}.AppImage"
    local sha; sha="$(gh_digest zen-browser/desktop "zen-${ZEN_ARCH}.AppImage")"
    local dest="${PREFIX}/apps/zen.AppImage"
    fetch "$url" "$dest" "$sha" || return 1
    chmod 0755 "$dest"
    if ldconfig -p 2>/dev/null | grep -q 'libfuse\.so\.2'; then
        log "Zen AppImage ready (fuse2 available)"
    else
        log "fuse2 missing -> extracting AppImage for AppRun launcher"
        local dir="${PREFIX}/opt/zen"; rm -rf "$dir"; mkdir -p "$dir"
        (cd "$dir" && "$dest" --appimage-extract >/dev/null 2>&1) \
            || warn "AppImage extraction failed; launcher will try the AppImage directly"
    fi
}

# ---------- 5. configs + launchers ----------
wire_configs() {
    ln -sfn "${REPO}/minimal/kitty.conf" "${PREFIX}/config/kitty/kitty.conf"
    ln -sfn "${REPO}/minimal/tmux.conf"  "${PREFIX}/config/tmux/tmux.conf"
    log "Configs linked from repo into isolated XDG dirs"
}

wire_launchers() {
    local f name
    for f in "${REPO}"/bootstrap/launchers/*; do
        [ -f "$f" ] || continue
        install -m 0755 "$f" "${BIN}/$(basename "$f")"
    done
    for name in hyazi hbtop hncdu hnvim hfzf hzoxide hopencode; do
        ln -sfn hrun "${BIN}/${name}"
    done
    install -m 0755 "${REPO}/bootstrap/uninstall.sh" "${PREFIX}/uninstall.sh"
    log "Launchers installed in $BIN (h* prefix)"
}

# ---------- go ----------
printf '\n========================================\n'
printf ' Hariom isolated environment installer\n'
printf ' Prefix: %s\n' "$PREFIX"
printf ' Host files: UNTOUCHED\n'
printf '========================================\n\n'

step "kitty"              install_kitty
step "opencode"           install_opencode
step "tmux"               install_tmux
step "yazi"               install_yazi
step "ncdu"               install_ncdu
step "btop"               install_btop
step "neovim"             install_neovim
step "fzf"                install_fzf
step "zoxide"             install_zoxide
step "zen browser"        install_zen
step "configs"            wire_configs
step "launchers"          wire_launchers

printf '\n%s\n' "Done. Log: $LOG"
printf '%s\n' "Start here: '${BIN}/hcheck'  |  '${BIN}/hkitty'  |  '${BIN}/hbash'"
printf '%s\n' "Remove everything: '${PREFIX}/uninstall.sh'"
