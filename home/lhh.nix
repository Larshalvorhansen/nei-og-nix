{ config, pkgs, ... }: {

  imports = [ ../modules/kitty.nix ];

  home.username = "lhh";
  home.homeDirectory = "/Users/lhh";
  home.stateVersion = "26.05";

  # User Packages
  home.packages = with pkgs; [
    alacritty
    black
    jankyborders
    cowsay
    csvlens
    discord
    fzf
    gh
    go
    gopls
    harper
    iamb
    jless
    karabiner-elements
    kjv
    lynx
    netlify-cli
    prettier
    ripgrep
    rust-analyzer
    rustfmt
    shfmt
    skimpdf
    stylua
    tldr
    tinymist
    tree
    typescript-language-server
    typstyle
    websocat
    w3m
    wget
    yt-dlp
    zotero

    # LaTeX: live preview in the terminal
    # (texliveMedium covers most papers; add CTAN packages in the list below)
    (texliveMedium.withPackages (ps: with ps; [ latexmk ]))
    tdf # terminal PDF viewer, auto-reloads on change (kitty graphics)
    texlab # LaTeX LSP
  ];

  programs.neovim = {
    enable = true;
    vimAlias = true;
    viAlias = true;
    withRuby = false;
    withPython3 = false;

    extraPackages = with pkgs; [
      pyright
      basedpyright
      lua-language-server
      stylua
      ripgrep
      beancount-language-server
      gopls
      go
      nil
      vscode-langservers-extracted
      yaml-language-server
      marksman
      ruff
      lua51Packages.tiktoken_core
      gnumake
      python3Packages.jedi-language-server
    ];

    plugins = with pkgs.vimPlugins; [
      #nvim-treesitter.withAllGrammars
      harpoon2
    ];

    initLua = ''
      vim.opt.clipboard = "unnamedplus"
    '';
  };

  # Point this to a folder in your dotfiles repo containing your LazyVim Lua files
  xdg.configFile."nvim".source = ../.config/nvim;

  # Zsh Configuration
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    shellAliases = {
      g = "git";
      k = "kubectl";
      ls = "eza --icons";
      tree = "eza --tree --icons";
      ll = "ls -alh";
      gs = "git status";
      conf = "nvim $HOME/nix-mac-setup/.config";
      nixing = "nvim $HOME/nix-mac-setup/home/lhh.nix";
      n = "nvim";
      t = "tmux";
      ta = ''tmux attach -t "$(tmux ls -F '#{session_name}' | head -n 0)"'';
      ts = "tmux choose-tree -s";
      todo = "cd $HOME/Documents/dailyTodo && nvim todo.md";
      won = "networksetup -setairportpower en0 on";
      woff = "networksetup -setairportpower en0 off";
      batt = "pmset -g batt";
    };

    initContent = ''
      source ${
        pkgs.fetchFromGitHub {
          owner = "zdharma-continuum";
          repo = "zinit";
          rev = "v3.8.0";
          sha256 = "sha256-yGUcwrwLXpsB3nzGITbi/0ycZej09GvozDoscEf7qp4=";
        }
      }/zinit.zsh

      zinit light zsh-users/zsh-autosuggestions
      zinit light zsh-users/zsh-completions
      zinit light zsh-users/zsh-syntax-highlighting
      zinit light romkatv/powerlevel10k
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
    '';
  };

  # Git Configuration
  programs.git.enable = true;

  # Per-project dev shells: `echo "use flake" > .envrc && direnv allow`
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true; # caches the shell so cd'ing in is instant
  };

  # latexmk defaults: PDF output, SyncTeX on, don't pop up Preview.app with -pvc
  home.file.".latexmkrc".text = ''
    $pdf_mode = 1;
    $view = 'none';
    $pdflatex = 'pdflatex -interaction=nonstopmode -synctex=1 %O %S';
  '';

  # Bitwarden CLI Configuration
  programs.rbw = {
    enable = true;
    settings = {
      email = "larshalvorhansen1@gmail.com";
      pinentry = pkgs.pinentry_mac;
    };
  };

  # AeroSpace Window Manager Configuration
  programs.aerospace = {
    enable = true;
    launchd.enable = true; # Ensures Home Manager handles the background service lifecycle

    settings = {
      config-version = 2;
      # Startup Commands
      "after-startup-command" = [ "exec-and-forget sketchybar" ];

      # Notify Sketchybar & Borders about workspace changes safely without subshell splitting
      "exec-on-workspace-change" = [
        "exec-and-forget sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE"
        "exec-and-forget borders active_color=0xff00ff00 inactive_color=0xff1a4d1a width=7"
      ];

      # Start AeroSpace at login
      "start-at-login" = false;

      # Normalizations
      "enable-normalization-flatten-containers" = true;
      "enable-normalization-opposite-orientation-for-nested-containers" = true;

      # Layouts
      "accordion-padding" = 300;
      "default-root-container-layout" = "tiles";
      "default-root-container-orientation" = "auto";

      # Callbacks
      "on-focused-monitor-changed" = [ "move-mouse monitor-lazy-center" ];
      "automatically-unhide-macos-hidden-apps" = false;

      # Key Mapping
      "key-mapping" = {
        preset = "qwerty";
      };

      # Gaps
      gaps = {
        inner.horizontal = 2;
        inner.vertical = 2;
        outer.left = 2;
        outer.right = 2;
        outer.bottom = 2;
        outer.top = 2;
      };

      # Main Bindings
      mode.main.binding = {

        alt-shift-left = "join-with left";
        alt-shift-down = "join-with down";
        alt-shift-up = "join-with up";
        alt-shift-right = "join-with right";

        alt-h = "focus left";
        alt-j = "focus down";
        alt-k = "focus up";
        alt-l = "focus right";

        alt-shift-h = "move left";
        alt-shift-j = "move down";
        alt-shift-k = "move up";
        alt-shift-l = "move right";

        alt-1 = "workspace 1";
        alt-2 = "workspace 2";
        alt-3 = "workspace 3";
        alt-4 = "workspace 4";

        alt-shift-1 = "move-node-to-workspace 1 --focus-follows-window";
        alt-shift-2 = "move-node-to-workspace 2 --focus-follows-window";
        alt-shift-3 = "move-node-to-workspace 3 --focus-follows-window";
        alt-shift-4 = "move-node-to-workspace 4 --focus-follows-window";

        # Application Launchers
        #        alt-o = "exec-and-forget open -a /Applications/Obsidian.app";
      };

      # Service Mode
      mode.service.binding = {
        esc = [
          "reload-config"
          "mode main"
        ];
        r = [
          "flatten-workspace-tree"
          "mode main"
        ];
        f = [
          "layout floating tiling"
          "mode main"
        ];
        backspace = [
          "close-all-windows-but-current"
          "mode main"
        ];
      };

      # Quick App Switch Modal
      mode.apps.binding = {
        alt-w = [
          "exec-and-forget open -a /Applications/WezTerm.app"
          "mode main"
        ];
      };

      # Monitor Assignments
      "workspace-to-monitor-force-assignment" = {
        "1" = "^Built-in.*$";
        "2" = "^DELL U.*$";
        "3" = "^DELL S.*$";
      };
    };
  };

  # XDG Dotfile Config Symlinks
  xdg.configFile."configstore/update-notifier-netlify-cli.json".source =
    ../.config/configstore/update-notifier-netlify-cli.json;
  xdg.configFile."gh/config.yml".source = ../.config/gh/config.yml;
  xdg.configFile."gh/hosts.yml".source = ../.config/gh/hosts.yml;
  xdg.configFile."neofetch/config.conf".source = ../.config/neofetch/config.conf;
}
