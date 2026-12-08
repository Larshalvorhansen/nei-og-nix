# nei-og-nix: maintainer notes

nix-darwin + Home Manager flake for one Mac (`macbookpro-home`, aarch64-darwin,
user `lhh`, config `lhh`). Nix is **Determinate Nix**: `nix.enable = false`, so
nix-darwin doesn't manage the daemon or `/etc/nix/nix.conf` (local settings go
in `/etc/nix/nix.custom.conf`). The repo is public: never commit secrets or app
state.

## How it hangs together

```
flake.nix                    inputs (darwin + home-manager follow nixpkgs), user = "lhh"
└─ darwinConfigurations.lhh
   ├─ mac-app-util            Nix .app bundles visible to Spotlight/Dock
   ├─ hosts/mac/              SYSTEM layer (nix-darwin, root)
   │   ├─ default.nix         user, nix.enable=false, nixpkgs.config, system zsh
   │   ├─ apps.nix            GUI apps (environment.systemPackages)
   │   ├─ fonts.nix
   │   ├─ homebrew.nix        xquartz cask + masApps (App Store)
   │   ├─ macos.nix           system.defaults, wallpaper launchd agent
   │   └─ maintenance.nix     weekly `nh clean all` launchd daemon
   └─ home-manager → home/mac.nix   USER layer
       ├─ common/             PORTABLE dev setup, reusable on other hosts
       │   ├─ default.nix     CLI tools + toolchains
       │   ├─ shell.nix       zsh (HM plugins), starship, zoxide, direnv, NH_FLAKE
       │   ├─ git.nix         git (+lfs), gh
       │   ├─ neovim.nix      nvim + LSPs; config = dotfiles/nvim (lazy.nvim)
       │   └─ tmux.nix
       ├─ darwin/aerospace.nix, darwin/kitty.nix
       └─ mac.nix itself      mac-only packages, rbw, latexmk, mac aliases
```

## Conventions

- Dev tools that make sense on any machine go in `home/common`. Mac-only or GUI
  user apps go in `home/mac.nix`. System-wide GUI apps go in `hosts/mac/apps.nix`.
  A package is listed in exactly one place.
- Anything with a Home Manager `programs.*` module is configured through it,
  not added as a bare package.
- Custom-named `system.activationScripts.*` are never run by nix-darwin; use
  launchd agents or proper options instead.
- Format with `nix fmt`. New files must be `git add`-ed before building.
- Files linked via `xdg.configFile.*.source` are read-only in place.

## Workflow

1. Edit, then `git add -A`.
2. `./scripts/check.sh` (alias `nixcheck`) builds without activating and prints the closure diff.
3. `rebuild` (= `nh darwin switch -H lhh`) or `sudo darwin-rebuild switch --flake .#lhh`
4. `./scripts/snapshot.sh` dumps live state to `.claude/state/*.txt` (read-only).

Update inputs: `nix flake update`, then check.sh. Roll back: `sudo darwin-rebuild --rollback`.

## SSH and secrets (2026-12-08)

The repo is public, so the rule is: **public keys in the repo, private keys never** (not
even encrypted, and never in /nix/store, which is world-readable).

- One key per machine, made on that machine: the Mac's is `~/.ssh/id_ed25519` (passphrase
  kept in the login Keychain via `UseKeychain`); NixOS hosts use their own
  `/etc/ssh/ssh_host_ed25519_key`. Lose or retire a machine → drop its line in keys.nix.
- `keys.nix`: public keys by machine. Feeds git's allowed_signers; the NAS will use it for
  `users.users.lhh.openssh.authorizedKeys.keys` (with password and root login off).
- `home/common/ssh.nix`: client config (github.com, nasaret, `IdentitiesOnly`,
  `AddKeysToAgent`). `home/darwin/ssh.nix`: Keychain. `hosts/mac/ssh.nix`: pinned host
  keys in /etc/ssh/ssh_known_hosts (github.com now; nasaret when it joins).
- Commits and tags are SSH-signed (`home/common/git.nix`); the key must also be added on
  GitHub as a *signing* key, separate from the authentication key.
- check.sh runs `gitleaks` on staged changes and stops before building if it finds one.
- Real secrets (tunnel tokens, service passwords) go through sops-nix when the NAS joins:
  encrypted YAML in the repo, recipients in `.sops.yaml` = an age key for editing on the
  Mac + each host's SSH host key via `ssh-to-age`; decrypted to /run/secrets at activation.

## Plans

- Multi-host later: NAS (NixOS; holds family photos, so change it carefully;
  secrets need sops-nix before its config can live in this public repo) and the
  Lenovo (standalone Home Manager importing home/common). The Raspberry Pi stays
  on Pi OS.

## Known issues / follow-ups

- Stirling-PDF state (JWT key, DB backup) was committed Sep–Dec 2026. It's
  untracked now but still in git history (incl. darwin/configs/backup/keys/jwt-key-*.key,
  public on GitHub). Rotate both: change the admin password, delete Stirling's JWT key so
  it makes a new one, and don't start Stirling from inside this repo.
- Flake inputs date from Aug 2026; run `nix flake update` once the restructure has built.
- `ibm-plex` pulls about 300 MB of CJK fonts; could be trimmed with an override.
- Duplicate manual installs exist next to the Nix ones: /Applications/Signal.app, Zotero.app.
