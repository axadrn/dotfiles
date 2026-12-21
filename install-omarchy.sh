#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Apps
omarchy install service 1password
omarchy install service dropbox
omarchy install service tailscale
omarchy install browser brave
omarchy install ai cli claude
omarchy install dictation hex
omarchy pkg add github-cli stow

# Theme
omarchy theme set "Tokyo Night"

# Dotfiles: delete the configs Omarchy made, link the ones from this repo
rm -rf ~/.config/{omarchy,hypr,nvim,git} ~/.config/herdr/config.toml
stow */

# Neovim follows the Omarchy theme
ln -sf ~/.local/state/omarchy/current/theme/neovim.lua ~/.config/nvim/lua/plugins/theme.lua
