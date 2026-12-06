{
  config,
  pkgs,
  lib,
  ...
}:
{
  system.stateVersion = 6;
  system.primaryUser = "lhh";

  imports = [ ../modules/tmux.nix ];

  users.users.lhh = {
    home = "/Users/lhh";
    description = "Main user account";
    shell = pkgs.zsh;
  };

  nix.package = pkgs.nix;
  nix.enable = false;
  nixpkgs.config = {
    allowUnfree = true;
    allowUnsupportedSystem = true;
    permittedInsecurePackages = [
      "electron-39.8.10"
    ];
  };

  nix.settings.trusted-users = [ "@admin" ];

  environment.systemPackages = with pkgs; [
    # Development
    cargo
    git
    git-lfs
    lean4
    nixfmt
    nodejs
    pyright
    rustc
    tree-sitter

    # Vim plugins
    vimPlugins.vim-dadbod
    vimPlugins.vim-dadbod-ui
    vimPlugins.vim-dadbod-completion

    # Python
    (python3.withPackages (
      ps: with ps; [
        pandas
        matplotlib
        numpy
        yfinance
      ]
    ))

    # Databases
    postgresql
    sqlite
    sqls
    visidata

    # Terminal
    cmatrix
    eza
    fd
    glow
    fastfetch
    pinentry_mac
    skim
    when
    wikit
    wiki-tui
    zoxide
    newsboat

    # Media
    audacity
    #davinci-resolve
    ffmpeg
    imagemagick
    inkscape
    sox

    # Documents
    pandoc
    librsvg
    mermaid-cli
    pdfarranger
    stirling-pdf
    typst
    typst-live

    # Desktop apps
    element-desktop
    firefox
    google-chrome
    obsidian
    signal-desktop
    spotify
    teams
    vscode
    wireshark

    # Window management
    sketchybar

    # Other
    asciiquarium-transparent
    mas
    radicale
    todoist

  ];

  homebrew = {
    enable = true;
    casks = [
      "xquartz"
    ];
  };
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    interactiveShellInit = ''
      eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"
    '';
  };

  fonts.packages = with pkgs; [
    # Sans-serif: headings, posters, slides
    source-sans # Source Sans 3 (this poster's headings)
    inter
    ibm-plex # whole family: Sans, Serif, Mono, Condensed
    fira # Fira Sans
    roboto
    open-sans

    # Serif: body text, papers, theses
    source-serif # Source Serif 4
    libertinus # Libertinus Serif/Sans/Math
    eb-garamond
    stix-two # Times-like, with matching maths font
    gyre-fonts # TeX Gyre: Pagella, Termes, Heros, …

    # Monospace: code
    jetbrains-mono
    fira-code
    nerd-fonts.jetbrains-mono

    # Coverage and compatibility
    noto-fonts # fallback for almost any script, incl. Norwegian
    liberation_ttf # same metrics as Arial/Times/Courier, for matching Word docs
  ];
  system.activationScripts.masApps.text = ''
    echo "Installing App Store apps with mas..."
    mas install 937984704   # Amphetamine
    mas install 1289583905  # Pixelmator Pro
    mas install 1192318775  # GeoExpert
  '';


  launchd.user.agents.desktopSetup = {
    serviceConfig = {
      Label = "org.nixos.desktop-setup";
      ProgramArguments = [
        "/usr/bin/osascript"
        "-e"
        ''
          tell application "Finder"
            set desktop picture to POSIX file "/Users/lhh/nix-mac-setup/wallpaper.png"
            do shell script "defaults write com.apple.finder CreateDesktop -bool false"
            do shell script "killall Finder"
          end tell
        ''
      ];
      RunAtLoad = true;
    };
  };

  system.defaults = {
    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      orientation = "right";
      magnification = false;
      tilesize = 18;
      show-recents = false;
      persistent-apps = [ ];
    };

    finder.AppleShowAllFiles = true;

    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleKeyboardUIMode = 3;
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      NSAutomaticWindowAnimationsEnabled = false;
      NSDocumentSaveNewDocumentsToCloud = false;
      NSNavPanelExpandedStateForSaveMode = true;
      NSNavPanelExpandedStateForSaveMode2 = true;
      PMPrintingExpandedStateForPrint = true;
      PMPrintingExpandedStateForPrint2 = true;
      _HIHideMenuBar = true;
    };
  };

  security.accessibilityPrograms = [ ];
}
