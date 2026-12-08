# The portable dev setup: shell, editor, git, tmux/zellij and command-line tools.
# Nothing in here is Mac-specific, so any future machine (NAS, Lenovo) can
# import it as-is.
{ pkgs, ... }:
{
  imports = [
    ./git.nix
    ./neovim.nix
    ./shell.nix
    ./ssh.nix
    ./tmux.nix
    ./zellij.nix
  ];

  home.packages = with pkgs; [
    # Nix
    nh # `nh darwin switch`, `nh os switch`, `nh clean`; shows a diff first
    nixfmt

    # Secrets hygiene: gitleaks scans staged changes in scripts/check.sh
    gitleaks

    # Languages and toolchains
    cargo
    rustc
    rust-analyzer
    rustfmt
    go
    gopls
    nodejs
    lean4
    (python3.withPackages (
      ps: with ps; [
        pandas
        matplotlib
        numpy
        yfinance
      ]
    ))

    # Formatters and language servers
    black
    harper
    prettier
    pyright
    shfmt
    stylua
    tex-fmt # LaTeX formatter
    texlab # LaTeX language server
    tinymist
    tree-sitter
    typescript-language-server
    typstyle

    # Data
    csvlens
    jless
    postgresql
    sqlite
    sqls
    visidata

    # Files and search
    eza
    fd
    fzf
    ripgrep
    skim
    tree

    # Writing
    glow
    pandoc
    typst

    # Network
    lynx
    w3m
    websocat
    wget

    # Misc
    fastfetch
    tldr
  ];
}
