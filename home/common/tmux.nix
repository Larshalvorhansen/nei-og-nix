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
      set -g status-interval 10
      set -g scroll-on-clear on # clearing pushes the screen into history

      # Colours are ANSI numbers, so tmux follows the kitty theme (light/dark)
      set -g status-style "bg=default,fg=colour8"
      set -g status-left "#[fg=colour4,bold] #S "
      set -g status-right "#[fg=colour8]%H:%M "
      set -g window-status-format " #I #W "
      set -g window-status-current-format "#[fg=colour4,bold] #I #W "
      set -g pane-border-style "fg=colour8"
      set -g pane-active-border-style "fg=colour4"
      set -g message-style "bg=default,fg=colour3"
      set -g mode-style "bg=colour4,fg=colour0"
      bind h split-window -h -c "#{pane_current_path}"
      bind v split-window -v -c "#{pane_current_path}"
      unbind '"'
      unbind %
    '';
  };
}
