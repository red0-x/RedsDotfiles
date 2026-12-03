#!/usr/bin/env bash
# Link these dotfiles into $HOME. Existing entries are moved aside, never deleted.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_TAG="$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--dry-run]

Links the tracked configuration into $HOME:
  - every top-level entry in .config/ -> $XDG_CONFIG_HOME (default ~/.config)
  - .bashrc, .zshrc, .tmux.conf, .Xresources, .gtkrc-2.0 -> $HOME
  - bash/.bash_profile -> ~/.bash_profile
  - .local/bin/* -> ~/.local/bin

An existing file or directory at a target is moved to
<target>.dotfiles-backup-<timestamp> before the link is created.

Options:
  -n, --dry-run  Print the actions without moving or linking anything.
  -h, --help     Show this help.

Git identity is not linked; set that per machine.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

run() {
    if [ "$DRY_RUN" = 1 ]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

link() {
    local src="$1" dest="$2"
    if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
        echo "[ok]      $dest"
        return
    fi
    # Back up anything else there, including a link that points elsewhere.
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        local backup="${dest}.dotfiles-backup-${BACKUP_TAG}"
        echo "[backup]  $dest -> $backup"
        run mv "$dest" "$backup"
    fi
    echo "[link]    $dest -> $src"
    run mkdir -p "$(dirname "$dest")"
    run ln -sfn "$src" "$dest"
}

for entry in "$DOTFILES_DIR"/.config/*; do
    [ -e "$entry" ] || continue
    link "$entry" "$CONFIG_HOME/$(basename "$entry")"
done

for file in .bashrc .zshrc .tmux.conf .Xresources .gtkrc-2.0; do
    [ -f "$DOTFILES_DIR/$file" ] && link "$DOTFILES_DIR/$file" "$HOME/$file"
done

[ -f "$DOTFILES_DIR/bash/.bash_profile" ] &&
    link "$DOTFILES_DIR/bash/.bash_profile" "$HOME/.bash_profile"

for bin in "$DOTFILES_DIR"/.local/bin/*; do
    [ -e "$bin" ] || continue
    link "$bin" "$HOME/.local/bin/$(basename "$bin")"
done

if [ "$DRY_RUN" = 1 ]; then
    echo ""
    echo "Dry run only. Re-run without --dry-run to apply."
else
    echo ""
    echo "Linked. Restart your shell or run: source ~/.bashrc (or ~/.zshrc)"
fi
