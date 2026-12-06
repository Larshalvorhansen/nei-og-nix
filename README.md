# nix-mac-setup

![logo](assets/logo.png)

My macOS setup, fully declarative: [nix-darwin](https://github.com/nix-darwin/nix-darwin)
for the system, [Home Manager](https://github.com/nix-community/home-manager) for
the user environment, on [Determinate Nix](https://determinate.systems/).

## Layout

```
flake.nix               inputs + one output per machine
hosts/mac/              system layer (nix-darwin)
  default.nix           user, nixpkgs settings, imports
  apps.nix              GUI apps
  fonts.nix
  homebrew.nix          casks + Mac App Store apps
  macos.nix             dock, finder, keyboard, wallpaper
  maintenance.nix       weekly cleanup of old generations
home/
  mac.nix               Home Manager entry for the Mac
  common/               portable dev setup (zsh, starship, git, neovim, tmux, CLI tools)
  darwin/               mac-only user config (AeroSpace, kitty)
dotfiles/nvim/          Neovim config (lazy.nvim), linked to ~/.config/nvim
scripts/
  check.sh              build without activating and show what would change
  snapshot.sh           read-only dump of the live system state
assets/                 logo, wallpaper
```

`home/common` has nothing Mac-specific, so other machines can import it and get
the same shell and editor.

## Daily use

```bash
rebuild                 # nh darwin switch: build, show diff, switch
nixcheck                # build only, report to .claude/state/check.txt
nix flake update        # update all inputs, then rebuild
sudo darwin-rebuild --rollback
```

New files must be `git add`-ed before building; flakes ignore untracked files.

## Fresh install

```bash
./bootstrap.command
```

This installs Determinate Nix, clones this repo to `~/nix-mac-setup` and does the
first switch. Homebrew must be installed for `homebrew.nix`; Mac App Store apps
need you to be signed in to the App Store.

To use this yourself, change `user` in `flake.nix` and the git identity in
`home/common/git.nix`.
