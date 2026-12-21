#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Apps
omarchy install service 1password
omarchy install service dropbox
omarchy install service tailscale
omarchy install browser brave
omarchy install ai cli claude
omarchy pkg add github-cli stow

# GitHub: log in, then add this computer's SSH key named like the computer
[[ -f ~/.ssh/id_ed25519 ]] || ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
gh auth login --git-protocol ssh --skip-ssh-key --scopes admin:public_key
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(hostname)"

# Theme
omarchy theme set "Tokyo Night"

# Dotfiles: delete the configs Omarchy made, link the ones from this repo
rm -rf ~/.config/{omarchy,hypr,nvim,git} ~/.config/herdr/config.toml ~/.bashrc
stow */
