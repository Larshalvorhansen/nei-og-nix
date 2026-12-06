#!/bin/bash
# First-time setup on a fresh Mac. Safe to re-run.
set -euo pipefail

REPO="$HOME/nix-mac-setup"

# 1. Determinate Nix (flakes enabled out of the box)
if ! command -v nix >/dev/null 2>&1; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --determinate
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# 2. Homebrew (used for casks and Mac App Store apps)
if ! [ -x /opt/homebrew/bin/brew ]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 3. This repo
if [ ! -d "$REPO" ]; then
  nix shell nixpkgs#git -c git clone https://github.com/larshalvorhansen/nix-mac-setup.git "$REPO"
fi

# 4. nix-darwin doesn't overwrite /etc files it didn't create
for f in /etc/bashrc /etc/zshrc; do
  if [ -f "$f" ] && [ ! -L "$f" ] && [ ! -f "$f.before-nix-darwin" ]; then
    sudo mv "$f" "$f.before-nix-darwin"
  fi
done

# 5. First switch (afterwards just run `rebuild`)
sudo nix run github:nix-darwin/nix-darwin#darwin-rebuild -- switch --flake "$REPO#lhh"

echo "Done. Open a new terminal."
