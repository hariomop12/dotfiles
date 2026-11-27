#!/usr/bin/env bash
# One-command removal. Deletes ONLY ~/.hariom-env.
# Everything else on the host was never touched.
set -Eeuo pipefail

PREFIX="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$PREFIX" in
    "$HOME"/.hariom-env) ;;
    *)
        printf '\033[0;31m[x]\033[0m Refusing to remove unexpected path: %s\n' "$PREFIX" >&2
        exit 1
        ;;
esac

if [ "${1:-}" != "--yes" ]; then
    printf 'This deletes %s and everything inside it.\n' "$PREFIX"
    printf 'Nothing outside this folder was ever created by the installer.\n'
    ans=""
    read -rp 'Type y to confirm [y/N]: ' ans || ans=""
    case "$ans" in
        y|Y) ;;
        *) printf 'Cancelled. Nothing removed.\n'; exit 0 ;;
    esac
fi

if [ -x "${PREFIX}/bin/tmux" ]; then
    "${PREFIX}/bin/tmux" -L hariom kill-server 2>/dev/null || true
fi

rm -rf "$PREFIX"
printf '\033[0;32m[+]\033[0m Removed %s\n' "$PREFIX"
printf '\033[0;32m[+]\033[0m Host setup was untouched.\n'
