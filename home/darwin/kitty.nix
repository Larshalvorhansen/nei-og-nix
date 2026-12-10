{ pkgs, ... }:

let
  themes = "${pkgs.kitty-themes}/share/kitty-themes/themes";
in
{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font Mono";
      size = 13;
    };

    settings = {
      # A little more air between lines and around the edges
      modify_font = "cell_height 110%";
      window_padding_width = 6;
      window_margin_width = 0;

      background_opacity = "1.0";
      background_blur = 0;

      # Cursor (no trail; smear-cursor.nvim does that inside Neovim)
      cursor_shape = "beam";
      cursor_beam_thickness = 1.8;
      cursor_blink_interval = 0.7;
      cursor_trail = 0;

      # Tab bar
      tab_bar_edge = "bottom";
      tab_bar_style = "powerline";
      tab_powerline_style = "round";
      tab_bar_min_tabs = 2;

      # Ligatures (!= as ≠ and so on), but plain characters under the cursor
      disable_ligatures = "cursor";

      # General
      confirm_os_window_close = 0;
      scrollback_lines = 10000;
      enable_audio_bell = false;
      url_style = "curly";
      detect_urls = true;

      # Allow Neovim to change font for .typ files
      allow_remote_control = "socket-only";

      # Automatically open zellij on start
      shell = "${pkgs.zellij}/bin/zellij attach --create main";
    };

    extraConfig = ''
      # Keybindings
      map ctrl+shift+t   new_tab
      map ctrl+shift+q   close_tab
      map ctrl+shift+w   close_os_window
      map ctrl+shift+enter new_window

      map ctrl+shift+equal   change_font_size all +2.0
      map ctrl+shift+minus   change_font_size all -2.0
      map ctrl+shift+0       change_font_size all 0

      # Ctrl+L is handled by zsh (home/common/shell.nix) so it also works in
      # tmux and Neovim. Ctrl+Shift+K empties the scrollback.
      map ctrl+shift+k       clear_terminal scrollback active
    '';
  };

  # Colours: 3024 Night when macOS is dark, 3024 Day when it's light. kitty
  # (0.38+) swaps between these files by itself when the appearance changes.
  # The stock 3024 themes map the "bright" ANSI colours to greys (a base16
  # quirk), so bright green text would be near-invisible. The overrides below
  # fix that, force a pitch-black background, and make yellow/cyan readable
  # on the light background.
  xdg.configFile."kitty/dark-theme.auto.conf".text = ''
    include ${themes}/3024_Night.conf
    background #000000
    color0  #000000
    color9  #ef5b4f
    color10 #2fd27a
    color11 #fff35c
    color12 #4cc0f0
    color13 #c58fb8
    color14 #d4f1fa
    selection_foreground #000000
    # Slot 232 = the background, so Zellij's bar blends in (home/common/zellij.nix)
    color232 #000000
    active_tab_foreground   #f7f7f7
    active_tab_background   #3a3332
    inactive_tab_foreground #7f7c7b
    inactive_tab_background #000000
    tab_bar_background      #000000
  '';

  xdg.configFile."kitty/light-theme.auto.conf".text = ''
    include ${themes}/3024_Day.conf
    color3  #a68b00
    color6  #1b8a99
    color7  #6f6b69
    color8  #9a9796
    color9  #c0281d
    color10 #00863f
    color11 #8a7400
    color12 #0083bd
    color13 #8a4f7d
    color14 #157480
    color15 #3a3332
    color232 #f7f7f7
    active_tab_foreground   #090200
    active_tab_background   #d6d4d3
    inactive_tab_foreground #7f7c7b
    inactive_tab_background #f7f7f7
    tab_bar_background      #f7f7f7
  '';

  xdg.configFile."kitty/no-preference-theme.auto.conf".text = ''
    include dark-theme.auto.conf
  '';
}
