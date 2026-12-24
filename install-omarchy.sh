#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Apps
omarchy install service 1password
omarchy install service dropbox # hidden in the Omarchy menu on 16K-page Macs, but runs; link via tray icon
omarchy install service tailscale
omarchy install browser brave
omarchy install ai cli claude
omarchy pkg add github-cli stow go-task hcloud

# Email and calendar: Fastmail web apps; email links open in the default browser
omarchy webapp install "Email" "https://app.fastmail.com/" ""
omarchy webapp install "Calendar" "https://app.fastmail.com/calendar/" ""
xdg-mime default omarchy-browser.desktop x-scheme-handler/mailto

# Theme
omarchy theme set "Tokyo Night"

# Dotfiles: delete the configs Omarchy made, link the ones from this repo
rm -rf ~/.config/{omarchy,hypr,nvim,git,tmux} ~/.config/herdr/config.toml ~/.bashrc
stow */
