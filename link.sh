#!/usr/bin/env bash
# Links every folder of this repo into $HOME with stow. Safe to run again.
# A config in the way (say the one Omarchy made) is moved aside to <name>.bak.<time>.
set -euo pipefail
cd "$(dirname "$0")"
shopt -s nullglob

stamp=$(date +%s)
packages=()

for pkg in */; do
  pkg=${pkg%/}
  packages+=("$pkg")

  for entry in "$pkg"/.config/* "$pkg"/.local/share/*; do
    target="$HOME/${entry#"$pkg"/}"
    # Free, already linked, or a running app's folder that links our files one by one
    [[ ! -e $target || -L $target ]] && continue
    [[ -d $target && -n $(find "$target" -lname '*dotfiles/*' -print -quit) ]] && continue
    mv "$target" "$target.bak.$stamp"
    echo "Moved aside: ${target/#$HOME/\~}.bak.$stamp"
  done
done

# Neovim follows the Omarchy theme through this link, which git leaves out
theme=nvim/.config/nvim/lua/plugins/theme.lua
if [[ -e ~/.local/state/omarchy/current/theme/neovim.lua && ! -L $theme ]]; then
  ln -s ../../../../../../.local/state/omarchy/current/theme/neovim.lua "$theme"
fi

stow --restow --target="$HOME" "${packages[@]}"
echo "Linked: ${packages[*]}"
