{
  programs.tmux = {
    enable = true;
    mouse = true;
    escapeTime = 10; # don't make Esc in Neovim wait half a second
    terminal = "screen-256color";

    extraConfig = ''
      set -ag terminal-overrides ",xterm-kitty:RGB"
      set -g allow-passthrough on # lets tdf/kitty images show inside tmux
      set -g status-position top
      set -g status-bg colour52
      set -g status-fg white
      set -g status-interval 10
      bind h split-window -h -c "#{pane_current_path}"
      bind v split-window -v -c "#{pane_current_path}"
      unbind '"'
      unbind %
    '';
  };
}
