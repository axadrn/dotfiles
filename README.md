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

Every folder here is linked whole into `$HOME`: `~/.config/hypr` is
`~/dotfiles/hypr/.config/hypr`. Change, add or delete a file in either place
and git sees it. Just commit.

- **New app config:** make `<app>/.config/<app>/`, move the files in, run `./link.sh`.
- **New app:** install it, then add the line to `install-omarchy.sh`.
- **Link again** (safe any time): `./link.sh`

Projects, secrets and databases are not here. Back them up yourself.
