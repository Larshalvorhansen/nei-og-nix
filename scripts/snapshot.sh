#!/usr/bin/env bash
# snapshot.sh: read-only dump of the live nix-darwin state on this Mac.
#
# Writes plain-text reports to .claude/state/ (gitignored) so the setup can be
# inspected from outside macOS. Changes nothing, needs no sudo.
#
#   ./scripts/snapshot.sh
#
# Reports:
#   system.txt    nix version/config, generations, last-switch diff, flake inputs, git
#   packages.txt  PATH order, shadowed binaries, duplicates, brew/mas/apps
#   services.txt  launchd agents and running WM/bar processes
#   dotfiles.txt  which dotfiles are nix-managed symlinks vs. stray real files
set -u

REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/.claude/state"
mkdir -p "$OUT"
cd "$REPO" || exit 1

hdr() { printf '\n===== %s\n' "$*"; }
run() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
  printf '[exit %s]\n' "$?"
}
have() { command -v "$1" >/dev/null 2>&1; }

SYS_BIN=/run/current-system/sw/bin
USR_BIN=/etc/profiles/per-user/$USER/bin

# --------------------------------------------------------------- system.txt
{
  hdr "snapshot"
  date '+%Y-%m-%d %H:%M:%S %z'
  run sw_vers
  run uname -m
  run scutil --get LocalHostName

  hdr "nix"
  run nix --version
  have determinate-nixd && run determinate-nixd version
  for f in /etc/nix/nix.conf /etc/nix/nix.custom.conf "$HOME/.config/nix/nix.conf"; do
    [ -f "$f" ] && { echo "--- $f"; cat "$f"; }
  done
  run df -h /nix

  hdr "current system"
  run readlink /run/current-system
  run nix path-info -S /run/current-system

  hdr "activation script: which custom blocks actually run"
  act=/run/current-system/activate
  for pat in "Installing App Store apps" "aerospace/aerospace.toml" "home-manager" "homebrew"; do
    printf '%-28s %s\n' "$pat" "$(grep -c "$pat" "$act" 2>/dev/null) hit(s) in $act"
  done

  hdr "system generations (newest last)"
  ls -l /nix/var/nix/profiles/ 2>&1 | grep 'system-' | tail -n 15

  hdr "last switch: closure diff (previous -> current generation)"
  gens=$(ls -d /nix/var/nix/profiles/system-*-link 2>/dev/null |
    sed -E 's/.*system-([0-9]+)-link/\1/' | sort -n | tail -n 2)
  set -- $gens
  if [ $# -eq 2 ]; then
    run nix store diff-closures "/nix/var/nix/profiles/system-$1-link" \
      "/nix/var/nix/profiles/system-$2-link"
  else
    echo "fewer than two generations"
  fi

  hdr "flake inputs"
  run nix flake metadata --no-write-lock-file

  hdr "git"
  run git status --short --branch
  run git log --oneline -n 10
} >"$OUT/system.txt" 2>&1

# ------------------------------------------------------------- packages.txt
{
  hdr "PATH (first match wins)"
  echo "$PATH" | tr ':' '\n'

  hdr "binaries found more than once on PATH"
  for b in python3 python nvim vim tmux git typst nixfmt eza fd ffmpeg glow mas \
    vd pyright cmatrix rsvg-convert node cargo rustc gh aerospace sketchybar \
    borders zoxide rbw sqlite3 psql pandoc; do
    paths=$(type -ap "$b" 2>/dev/null | awk '!seen[$0]++')
    n=$(printf '%s\n' "$paths" | grep -c .)
    if [ "$n" -gt 1 ]; then
      echo "$b ($n):"
      printf '%s\n' "$paths" | sed 's/^/    /'
    elif [ "$n" -eq 0 ]; then
      echo "$b: NOT FOUND"
    fi
  done

  hdr "python3 that wins on PATH: can it import the system python packages?"
  run python3 -c 'import sys; print(sys.executable); import pandas, numpy, matplotlib, yfinance; print("ok")'

  hdr "bin counts"
  echo "system profile: $(ls "$SYS_BIN" 2>/dev/null | wc -l | tr -d ' ')"
  echo "user profile:   $(ls "$USR_BIN" 2>/dev/null | wc -l | tr -d ' ')"

  hdr "binaries in BOTH system and user (home-manager) profile"
  comm -12 <(ls "$SYS_BIN" 2>/dev/null | sort) <(ls "$USR_BIN" 2>/dev/null | sort)

  hdr "homebrew"
  if have brew; then
    run brew list --formula
    run brew list --cask
  else
    echo "brew not on PATH"
  fi

  hdr "mas"
  have mas && run mas list

  hdr "apps"
  for d in /Applications "/Applications/Nix Apps" "$HOME/Applications" \
    "$HOME/Applications/Home Manager Apps" "$HOME/Applications/Home Manager Trampolines" \
    "/Applications/Nix Trampolines"; do
    [ -d "$d" ] && { echo "--- $d"; ls "$d"; }
  done
} >"$OUT/packages.txt" 2>&1

# ------------------------------------------------------------- services.txt
{
  pat='nixos|nix-|determinate|aerospace|sketchybar|borders|skhd|yabai|radicale|desktop-setup|stirling'
  hdr "launchctl list (filtered; columns: pid status label)"
  launchctl list 2>&1 | grep -iE "$pat"

  hdr "launchd plists"
  for d in "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons; do
    echo "--- $d"
    ls -l "$d" 2>&1 | grep -iE "$pat"
  done

  hdr "running processes"
  ps -axo pid,etime,command 2>/dev/null | grep -iE 'AeroSpace|sketchybar|borders|skhd|yabai|radicale|stirling' | grep -v grep

  hdr "aerospace"
  if have aerospace; then
    run aerospace --version
    run aerospace config --config-path
  fi
} >"$OUT/services.txt" 2>&1

# ------------------------------------------------------------- dotfiles.txt
{
  hdr "dotfiles: N = nix-managed symlink, L = other symlink, F = real file/dir (unmanaged)"
  for p in "$HOME"/.zshrc "$HOME"/.zshenv "$HOME"/.zprofile "$HOME"/.p10k.zsh \
    "$HOME"/.aerospace.toml "$HOME"/.latexmkrc "$HOME"/.gitconfig "$HOME"/.config/*; do
    [ -e "$p" ] || [ -L "$p" ] || continue
    if [ -L "$p" ]; then
      t=$(readlink "$p")
      case "$t" in /nix/store/*) k=N ;; *) k=L ;; esac
      printf '%s  %s -> %s\n' "$k" "${p/#$HOME/~}" "$t"
    else
      printf 'F  %s\n' "${p/#$HOME/~}"
    fi
  done

  hdr "~/.config/aerospace"
  ls -la "$HOME/.config/aerospace" 2>&1

  hdr "home-manager clobber backups (*.backup)"
  find "$HOME" "$HOME/.config" "$HOME/Library/LaunchAgents" -maxdepth 2 -name '*.backup' 2>/dev/null
} >"$OUT/dotfiles.txt" 2>&1

echo "snapshot written to ${OUT/#$HOME/~}/"
ls -1 "$OUT"
