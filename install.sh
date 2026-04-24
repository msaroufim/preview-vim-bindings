#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target_dir="$HOME/.hammerspoon"
target_file="$target_dir/init.lua"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required to install Hammerspoon: https://brew.sh"
  exit 1
fi

if ! brew list --cask hammerspoon >/dev/null 2>&1; then
  brew install --cask hammerspoon
fi

mkdir -p "$target_dir"

if [[ -f "$target_file" ]]; then
  backup_file="$target_file.backup.$(date +%Y%m%d-%H%M%S)"
  cp "$target_file" "$backup_file"
  echo "Backed up existing config to $backup_file"
fi

cp "$repo_dir/init.lua" "$target_file"
open -a Hammerspoon

echo "Installed Preview Vim bindings."
echo "Grant Accessibility access to Hammerspoon in System Settings if prompted."
echo "Then reload with: hs -c 'hs.reload()'"
