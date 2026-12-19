#!/usr/bin/env bash
cd "$(dirname "$0")"
git diff --quiet || { echo 'Commit or stash your dotfiles changes first.' >&2; exit 1; }

# Apps
omarchy install service 1password
omarchy install service dropbox
omarchy install service tailscale
omarchy install browser brave
omarchy install ai cli claude
omarchy install dictation hex
omarchy pkg add github-cli stow git-lfs

# Dotfiles: take over the files Omarchy made, then reset them to this repo

stow --adopt omarchy git nvim herdr hex
git restore .
