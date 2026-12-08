#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Run as your normal user.
if [ "$(id -u)" -eq 0 ]; then
    echo 'Run this as your dev user, not root.' >&2
    exit 1
fi

# Package sources
sudo dnf install -y dnf5-plugins
sudo dnf -y copr enable dejan/lazygit
sudo dnf config-manager addrepo --overwrite \
    --from-repofile=https://pkgs.tailscale.com/stable/fedora/tailscale.repo

# Memory: compressed swap in RAM, Fedora's default that server images lack
sudo dnf install -y zram-generator-defaults
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service

# Dotfiles tool
sudo dnf install -y stow

# Editor
sudo dnf install -y neovim tree-sitter-cli ripgrep fd-find fzf
git clone https://github.com/LazyVim/starter ~/.config/nvim
rm -rf ~/.config/nvim/.git

# Git
sudo dnf install -y git git-lfs gh git-filter-repo lazygit

# Build tools
sudo dnf install -y gcc gcc-c++ make curl unzip tar

# Go
sudo dnf install -y golang go-task golangci-lint
sudo ln -sfn /usr/bin/go-task /usr/local/bin/task
go install github.com/a-h/templ/cmd/templ@v0.3.1070

# Rust
sudo dnf install -y rust cargo

# Node
sudo dnf install -y nodejs24 nodejs24-npm
npm install --global --prefix "$HOME/.local" pnpm

# Libraries for Playwright's headless Chromium
sudo dnf install -y nss nspr atk at-spi2-atk at-spi2-core cups-libs libdrm dbus-libs \
    libxkbcommon libXcomposite libXdamage libXext libXfixes libXrandr mesa-libgbm pango cairo \
    alsa-lib dejavu-sans-fonts

# Tailwind CSS standalone CLI
arch=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/')
mkdir -p ~/.local/bin
curl -fsSL "https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.3/tailwindcss-linux-$arch" -o ~/.local/bin/tailwindcss
chmod +x ~/.local/bin/tailwindcss

# Bun
curl -fsSL https://bun.com/install | BUN_INSTALL="$HOME/.bun" PATH="$HOME/.bun/bin:$PATH" bash

# Claude Code
curl -fsSL https://claude.ai/install.sh | bash

# Codex
curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh

# Stripe CLI
npm install --global --prefix "$HOME/.local" @stripe/cli

# Herdr
curl -fsSL https://herdr.dev/install.sh | sh

# Docker
sudo dnf install -y moby-engine docker-cli docker-compose docker-buildx
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json >/dev/null <<'EOF'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
EOF
sudo systemctl enable --now docker
sudo usermod -aG docker "$(id -un)"

# Tailscale
sudo dnf install -y tailscale
sudo systemctl enable --now tailscaled

# Hetzner Cloud CLI
sudo dnf install -y hcloud

# Dotfiles
stow git

echo 'Done. Log out and back in for Docker.'
echo 'Connect Tailscale: sudo tailscale up'
echo 'Connect GitHub: gh auth login'
echo 'Connect Stripe: stripe login'
echo 'Connect Hetzner: hcloud context create <project>'
