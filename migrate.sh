#!/usr/bin/env bash
# Usage: ./dotfiles.sh backup|restore [folder]
# Default folder: ./settings next to this script
set -euo pipefail

# Paths relative to $HOME. Add new programs here.
ITEMS=(
  # Zed (native, Flatpak)
  .config/zed
  .var/app/dev.zed.Zed/config/zed
  # Godot editor settings (native, Flatpak)
  .config/godot
  .var/app/org.godotengine.Godot/config/godot
  # Alacritty
  .config/alacritty
  .alacritty.toml
  # Shell
  .zshrc
  .zshenv
  .zprofile
  .p10k.zsh
  .bashrc
  .bash_profile
  .bash_aliases
  .profile
  # Neovim / LazyVim
  .config/nvim
)

usage() { echo "Usage: $0 backup|restore [folder]" >&2; exit 1; }

[[ $# -ge 1 ]] || usage
ACTION=$1
STORE=${2:-"$(cd "$(dirname "$0")" && pwd)/settings"}

backup() {
  mkdir -p "$STORE"
  for item in "${ITEMS[@]}"; do
    src="$HOME/$item"
    dst="$STORE/$item"
    if [[ ! -e $src ]]; then
      echo "skip     $item (not found)"
      continue
    fi
    mkdir -p "$(dirname "$dst")"
    # Copy to a temp name first, so a failed copy keeps the old backup.
    # -L follows symlinks, so real files are saved.
    rm -rf "$dst.tmp"
    cp -RLp "$src" "$dst.tmp"
    rm -rf "$dst"
    mv "$dst.tmp" "$dst"
    echo "saved    $item"
  done
  echo "Done. Backup is in: $STORE"
}

restore() {
  [[ -d $STORE ]] || { echo "Backup folder not found: $STORE" >&2; exit 1; }
  old="$HOME/.settings-before-restore/$(date +%Y%m%d-%H%M%S)"
  for item in "${ITEMS[@]}"; do
    src="$STORE/$item"
    dst="$HOME/$item"
    [[ -e $src ]] || continue
    # Keep whatever is already there.
    if [[ -e $dst || -L $dst ]]; then
      mkdir -p "$(dirname "$old/$item")"
      mv "$dst" "$old/$item"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -Rp "$src" "$dst"
    echo "restored $item"
  done
  if [[ -d $old ]]; then echo "Previous files were moved to: $old"; fi
  echo "Done."
}

case $ACTION in
  backup)  backup ;;
  restore) restore ;;
  *)       usage ;;
esac
