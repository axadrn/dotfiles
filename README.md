# Dotfiles

My config for an [Omarchy](https://omarchy.org) laptop and a Fedora dev server.
GNU Stow links each file from here into `$HOME`.

## Install

```bash
git clone git@github.com:axadrn/dotfiles.git ~/dotfiles
~/dotfiles/install-omarchy.sh
```

Installs my apps with Omarchy's installers, then links the dotfiles.

On the Fedora dev server, as your dev user:

```bash
~/dotfiles/install-dev-server.sh
```

## Changing things

- **Settings:** edit as usual. The files in `$HOME` are symlinks into this repo, so just commit.
- **New file:** move it into a package folder, then `cd ~/dotfiles && stow <package>`.
- **New app:** install it, then add the line to the install script.

Projects, secrets and databases are not here. Back them up yourself.

## Git

Every commit is signed with `~/.ssh/id_ed25519`. Add that key on GitHub once
per machine as a signing key: `gh ssh-key add ~/.ssh/id_ed25519.pub --type signing`.
