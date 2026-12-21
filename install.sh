#!/usr/bin/env bash

set -e

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_DIR="$HOME/.config/nvim"
BACKUP_DIR="$HOME/.config/nvim_backup_$(date +%Y%m%d-%H%M%S)"

if ! command -v nvim >/dev/null 2>&1; then
  echo "Neovim (nvim) is not installed or not in PATH." >&2
  exit 1
fi

# A real directory (not a link) that is this repository, or holds it: moving it
# to the backup would take the repository away and leave a broken link.
if [ -d "$NVIM_DIR" ] && [ ! -L "$NVIM_DIR" ]; then
  nvim_real="$(cd "$NVIM_DIR" && pwd -P)"
  source_real="$(cd "$SOURCE_DIR" && pwd -P)"
  case "$source_real/" in
    "$nvim_real"/*)
      echo "The Neovim config directory is, or contains, this repository ($SOURCE_DIR). Move the repository elsewhere before running this script." >&2
      exit 1
      ;;
  esac
fi

echo -e "\033[0;32mInstalling nvime for Neovim on Mac/Linux...\033[0m"

echo -e "\033[0;32m1. Creating backup for current Neovim configuration...\033[0m"
if [ -d "$NVIM_DIR" ] || [ -L "$NVIM_DIR" ]; then
    echo "  --> Moving current config to $BACKUP_DIR"
    mv "$NVIM_DIR" "$BACKUP_DIR"
fi

echo -e "\033[0;32m2. Creating symbolic link for Neovim...\033[0m"
mkdir -p "$HOME/.config"
ln -sfn "$SOURCE_DIR" "$NVIM_DIR"

echo -e "\033[0;32m3. Initializing lazy.nvim...\033[0m"
echo -e "\033[0;33mPlease open Neovim manually to let lazy.nvim download and install the plugins.\033[0m"

echo -e "\033[0;32mnvime has been successfully linked. Let's vimming!\033[0m"
