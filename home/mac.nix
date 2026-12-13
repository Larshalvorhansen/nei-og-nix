# Home Manager entry point for the MacBook: the shared dev setup from
# ./common plus this machine's own apps and settings.
{
  config,
  pkgs,
  user,
  ...
}:
{
  imports = [
    ./common
    ./darwin/aerospace.nix
    ./darwin/kitty.nix
    ./darwin/kvikk.nix
    ./darwin/ssh.nix
  ];

  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    # GUI apps (land in ~/Applications/Home Manager Apps)
    discord
    skimpdf
    zotero

    # Writing and publishing
    (texliveMedium.withPackages (
      ps: with ps; [
        latexmk
        chktex
        biber
        biblatex
        titlesec
        biblatex-ieee
      ]
    )) # add CTAN packages here
    tdf # terminal PDF viewer, auto-reloads (kitty graphics)
    typst-live
    mermaid-cli
    librsvg
    netlify-cli

    # Media
    ffmpeg
    imagemagick
    sox
    yt-dlp

    # Reading and chat (feeds: feed.nvim, see dotfiles/nvim)
    iamb
    kjv
    todoist
    when
    wiki-tui
    wikit

    # Toys
    asciiquarium-transparent
    cmatrix
    cowsay
  ];

  # LaTeX in the terminal: VimTeX compiles (latexmk, continuous) and shows
  # the PDF in Kvikk (./darwin/kvikk.nix; Skim stays installed as a
  # fallback); texlab gives completion and chktex warnings; Harper checks
  # spelling and grammar in English files, Neovim's spellchecker handles
  # Norwegian ones (language per file, see end of dotfiles/nvim/init.lua);
  # tex-fmt formats on save. See dotfiles/nvim.

  # tex-fmt: indent only, never re-wrap paragraphs (a project's own
  # tex-fmt.toml takes precedence over this one).
  home.file."Library/Application Support/tex-fmt/tex-fmt.toml".text = ''
    wrap = false
    tabsize = 2
  '';

  # Skim: reload the PDF when it changes, and Cmd+Shift+click in the PDF
  # jumps to that line in Neovim (inverse search via VimTeX).
  targets.darwin.defaults."net.sourceforge.skim-app.skim" = {
    SKAutoReloadFileUpdate = true;
    SKTeXEditorPreset = "";
    SKTeXEditorCommand = "${config.home.profileDirectory}/bin/nvim";
    SKTeXEditorArguments = ''--headless -c "VimtexInverseSearch %line '%file'"'';
  };

  # latexmk: PDF output, SyncTeX on, don't pop up Preview.app with -pvc
  home.file.".latexmkrc".text = ''
    $pdf_mode = 1;
    $view = 'none';
    $pdflatex = 'pdflatex -interaction=nonstopmode -synctex=1 %O %S';
    $sleep_time = 1; # -pvc checks for changes every second (default 2)
  '';

  programs.rbw = {
    enable = true;
    settings = {
      email = "larshalvorhansen1@gmail.com";
      pinentry = pkgs.pinentry_mac;
    };
  };

  programs.zsh.shellAliases = {
    rebuild = "nh darwin switch -H lhh"; # build, show diff, switch
    nixcheck = "~/nei-og-nix/scripts/check.sh";
    todo = "cd ~/Documents/dailyTodo && nvim todo.md";
    won = "networksetup -setairportpower en0 on";
    woff = "networksetup -setairportpower en0 off";
    batt = "pmset -g batt";
  };
}
