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

# LSP
omarchy pkg add lua-language-server
omarchy pkg add pyright
omarchy pkg add typescript-language-server
omarchy pkg add bash-language-server
omarchy pkg add gopls
# Formatters
omarchy pkg add stylua
omarchy pkg add ruff
omarchy pkg add prettier
omarchy pkg add shfmt
# Rust
omarchy pkg add rustup
rustup default stable
rustup component add rust-analyzer

# Email and calendar: Fastmail web apps; email links open in the default browser
omarchy webapp install "Email" "https://app.fastmail.com/" ""
omarchy webapp install "Calendar" "https://app.fastmail.com/calendar/" ""
xdg-mime default omarchy-browser.desktop x-scheme-handler/mailto

# Theme
omarchy theme set "Tokyo Night"

# Dotfiles: delete the configs Omarchy made, link the ones from this repo
rm -rf ~/.config/{omarchy,hypr,nvim,git,tmux,yapbird} ~/.config/herdr/config.toml ~/.bashrc
stow */

# Omarchy shell plugins
[ -d ~/.config/omarchy/plugins/axadrn.moin ] || omarchy plugin add https://github.com/axadrn/omarchy-moin --yes
[ -d ~/.config/omarchy/plugins/axadrn.yapbird ] || omarchy plugin add https://github.com/axadrn/omarchy-yapbird --yes

# Tmux session restore plugins
mkdir -p ~/.local/share/tmux/plugins
[ -d ~/.local/share/tmux/plugins/tmux-resurrect ] || git clone https://github.com/tmux-plugins/tmux-resurrect ~/.local/share/tmux/plugins/tmux-resurrect
[ -d ~/.local/share/tmux/plugins/tmux-continuum ] || git clone https://github.com/tmux-plugins/tmux-continuum ~/.local/share/tmux/plugins/tmux-continuum
