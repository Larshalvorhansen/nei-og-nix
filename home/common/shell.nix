{ config, ... }:
let
  repo = "${config.home.homeDirectory}/nei-og-nix";
in
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Lines starting with # are comments at the prompt too, so pasted
    # snippets with comments run instead of failing on the comment line.
    setOptions = [ "INTERACTIVE_COMMENTS" ];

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
      ls = "eza --icons=auto";
      ll = "eza -alh --icons=auto";
      tree = "eza --tree --icons=auto";
      conf = "nvim ${repo}";
    };

    # Ctrl+L and `clear` move the prompt to the top but keep everything in the
    # scrollback, so nothing is lost. In kitty this uses kitty's "scroll into
    # scrollback, then clear" escape; inside tmux and Zellij the normal clear
    # is enough because both push the cleared screen into the history.
    initContent = ''
      _clear_keep_scrollback() {
        if [[ -z $TMUX && -z $ZELLIJ && $TERM == xterm-kitty ]]; then
          builtin print -rn -- $'\r\e[0J\e[H\e[22J' >"$TTY"
          builtin zle .reset-prompt
          builtin zle -R
        else
          builtin zle .clear-screen
        fi
      }
      zle -N _clear_keep_scrollback
      bindkey '^L' _clear_keep_scrollback

      clear() {
        if [[ -z $TMUX && -z $ZELLIJ && $TERM == xterm-kitty ]]; then
          builtin print -rn -- $'\e[H\e[22J'
        else
          builtin print -rn -- $'\e[H\e[2J'
        fi
      }

      # Typewriter mode: keep the prompt in the upper half of the window.
      # Prints blank lines and moves back up, so the screen only scrolls when
      # the prompt would otherwise sit in the bottom half. Change LINES / 2 to
      # LINES / 3 to let it sit lower, or LINES * 2 / 3 to keep it higher.
      _prompt_stay_high() {
        local n=$(( LINES / 2 ))
        (( n > 0 )) || return
        repeat $n builtin print
        builtin print -n -- $'\e['"''${n}A"
      }
      autoload -Uz add-zsh-hook
      add-zsh-hook precmd _prompt_stay_high
    '';
  };

  # One-line prompt: folder, git, nix shell, how long the last command took.
  # Colours are ANSI names, so they follow the kitty theme (light and dark).
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_state$git_status$nix_shell$cmd_duration$character";
      directory = {
        style = "bold blue";
        truncation_length = 3;
        truncate_to_repo = true;
      };
      git_branch = {
        format = "[$symbol$branch]($style) ";
        symbol = " ";
        style = "purple";
      };
      git_status.style = "red";
      nix_shell = {
        format = "[$symbol]($style) ";
        symbol = "❄️";
      };
      cmd_duration = {
        min_time = 2000;
        format = "[$duration]($style) ";
        style = "yellow";
      };
      character = {
        success_symbol = "[❯](green)";
        error_symbol = "[❯](red)";
      };
    };
  };

  programs.zoxide.enable = true; # `z <part of dir name>`

  # Per-project dev shells: `echo "use flake" > .envrc && direnv allow`
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true; # caches the shell so cd'ing in is instant
  };

  home.sessionVariables.NH_FLAKE = repo;
}
