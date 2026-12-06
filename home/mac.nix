# Home Manager entry point for the MacBook: the shared dev setup from
# ./common plus this machine's own apps and settings.
{ pkgs, user, ... }:
{
  imports = [
    ./common
    ./darwin/aerospace.nix
    ./darwin/kitty.nix
  ];

  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    # GUI apps (land in ~/Applications/Home Manager Apps)
    discord
    karabiner-elements
    skimpdf
    zotero

    # Writing and publishing
    (texliveMedium.withPackages (ps: with ps; [ latexmk ])) # add CTAN packages here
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

    # Reading, chat and feeds
    iamb
    kjv
    newsboat
    todoist
    when
    wiki-tui
    wikit

    # Toys
    asciiquarium-transparent
    cmatrix
    cowsay
  ];

  # latexmk: PDF output, SyncTeX on, don't pop up Preview.app with -pvc
  home.file.".latexmkrc".text = ''
    $pdf_mode = 1;
    $view = 'none';
    $pdflatex = 'pdflatex -interaction=nonstopmode -synctex=1 %O %S';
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
    nixcheck = "~/nix-mac-setup/scripts/check.sh";
    todo = "cd ~/Documents/dailyTodo && nvim todo.md";
    won = "networksetup -setairportpower en0 on";
    woff = "networksetup -setairportpower en0 off";
    batt = "pmset -g batt";
  };
}
