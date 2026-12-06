# nix-mac-setup: maintainer notes

nix-darwin + home-manager flake for one Mac (`macbookpro-home`, aarch64-darwin,
user `lhh`). Nix itself is **Determinate Nix**, so `nix.enable = false` and
nix-darwin does not manage the daemon or `/etc/nix/nix.conf`.

## How it hangs together

```
flake.nix
├─ devShells.default            Lean 4 shell (all systems, via flake-utils)
└─ darwinConfigurations.lhh
   ├─ mac-app-util (darwin)     makes Nix .app bundles Spotlight/Dock-launchable
   ├─ darwin/configuration.nix  SYSTEM layer (root)
   │   ├─ imports modules/tmux.nix        programs.tmux (nix-darwin option)
   │   ├─ environment.systemPackages      most CLI + GUI apps
   │   ├─ homebrew.casks                  xquartz only
   │   ├─ fonts.packages
   │   ├─ system.defaults                 dock, finder, NSGlobalDomain
   │   ├─ launchd.user.agents.desktopSetup  wallpaper via osascript
   │   └─ system.activationScripts.{masApps,aerospaceConfig}  (see issues)
   └─ home-manager → home/lhh.nix  USER layer
       ├─ imports modules/kitty.nix       programs.kitty
       ├─ home.packages                   more CLI tools, LSPs, LaTeX
       ├─ programs.neovim  + xdg "nvim" ← .config/nvim (LazyVim, read-only link)
       ├─ programs.zsh                    aliases, zinit, p10k
       ├─ programs.{git,direnv,rbw}
       ├─ programs.aerospace (+launchd)   the AeroSpace config that is live
       └─ xdg.configFile ← .config/{gh,neofetch,configstore}
```

Not wired in (dead files): `modules/aerospace.nix` (a fragment, not a module),
`modules/skhd.nix`, `modules/yabai.nix`, `test`, `fix.sh`, `*.bak.*`.
`.config/{alacritty,sketchybar,tmux}` exist in the repo but nothing links them.

## Workflow

1. Edit. **`git add` new files**: flakes ignore untracked files.
2. `./scripts/check.sh` builds without activating and prints the closure diff.
3. `sudo darwin-rebuild switch --flake .#lhh`
4. `./scripts/snapshot.sh` dumps live state to `.claude/state/*.txt` (read-only).

Update inputs: `nix flake update` (or `nix flake update nixpkgs`), then check.sh.
Roll back: `sudo darwin-rebuild --rollback`.

## Conventions

- GUI apps and system-wide tools go in `darwin/configuration.nix`; user CLI tools,
  LSPs and anything with a home-manager `programs.*` module go in `home/lhh.nix`.
  Don't list a package in both.
- Format with `nixfmt`.
- Files linked via `xdg.configFile.*.source` are read-only in place; apps that
  write to their own config (gh, netlify) can't.

## Known issues (updated 2026-12-06 from snapshot)

Open:
- **Public repo contains Stirling-PDF runtime data**: `darwin/configs/` (JWT
  private key, DB backup with credentials table, H2 DB), `darwin/logs/`,
  `darwin/pipeline/`. Now gitignored but still tracked and still in history.
- `system.activationScripts.masApps` never runs (nix-darwin only executes
  activation scripts with specific names). Use `homebrew.masApps` or drop it.
- `homebrew.enable = true`, but `brew` isn't on PATH.
- AeroSpace `alt-w` launches WezTerm, which isn't installed.
- Flake inputs date from Aug 2026, and no input `follows` nixpkgs.
- 35 system generations; current closure is about 29 GB. GC hasn't been run.
- `bootstrap.command` targets `#lhh-macbook` (config is `lhh`) and installs
  upstream Nix, not Determinate. README structure section is stale.
- `.DS_Store` is tracked despite `.gitignore`. Dead files are listed above.

Fixed 2026-12-06 (uncommitted until switched):
- ladybird broke the build (`-lGL` on darwin). Removed; the manual
  /Applications/Ladybird.app is still there.
- Duplicate packages across layers. A bare `python3` in home shadowed the
  system `python3.withPackages`, so pandas etc. didn't import.
- Wallpaper agent pointed at `.jpg` (exit 1 at login).
- Dead `aerospaceConfig` activation script that duplicated HM programs.aerospace.
