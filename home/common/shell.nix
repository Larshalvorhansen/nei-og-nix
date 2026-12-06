{ config, ... }:
let
  repo = "${config.home.homeDirectory}/nix-mac-setup";
in
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 50000;
      ignoreAllDups = true;
      share = true;
    };

    shellAliases = {
      g = "git";
      gs = "git status";
      n = "nvim";
      t = "tmux";
      ta = "tmux attach";
      ts = "tmux choose-tree -s";
      ls = "eza --icons";
      ll = "eza -alh --icons";
      tree = "eza --tree --icons";
      conf = "nvim ${repo}";
    };
  };

  programs.starship = {
    enable = true;
    settings.add_newline = false;
  };

  programs.zoxide.enable = true; # `z <part of dir name>`

  # Per-project dev shells: `echo "use flake" > .envrc && direnv allow`
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true; # caches the shell so cd'ing in is instant
  };

  home.sessionVariables.NH_FLAKE = repo;
}
