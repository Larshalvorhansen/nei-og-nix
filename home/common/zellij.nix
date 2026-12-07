# Zellij, a terminal workspace (an alternative to tmux, which stays installed).
# Start it with `zj`. Ctrl+g locks Zellij so every key goes to the program
# inside; Ctrl+p/t/n/s/o/h open the pane/tab/resize/scroll/session/move modes,
# and the bar at the top shows which mode you're in.
#
# Colours: like tmux and Starship, the theme uses only kitty palette numbers,
# so it follows the kitty theme and switches light/dark with macOS. The bar's
# background is palette slot 232, which kitty.nix sets to the terminal
# background in both themes (ANSI 0-15 has no slot for the light background).
#
# AeroSpace: it takes its Alt keys before any app sees them, and kitty sends
# Option as a normal key anyway (it types [ ] { } @ on a Norwegian layout).
# Zellij's copies of AeroSpace's keys are unbound below so that no key means
# two things, here or on the Lenovo later.
{
  programs.zellij = {
    enable = true;

    extraConfig = ''
      theme "kitty"
      default_layout "compact-top"
      pane_frames false
      simplified_ui true
      show_startup_tips false
      show_release_notes false
      scroll_buffer_size 10000

      keybinds {
          unbind "Alt h" "Alt j" "Alt k" "Alt l" "Alt f"
      }
    '';

    # One bar at the top, like the tmux status line.
    layouts.compact-top = ''
      layout {
          default_tab_template {
              pane size=1 borderless=true {
                  plugin location="compact-bar"
              }
              children
          }
      }
    '';

    # 232 = terminal background, 7 = text, 15 = bright text, 8 = dim grey,
    # 4 = blue accent (same roles as in the tmux status bar).
    themes.kitty = ''
      themes {
          kitty {
              text_unselected {
                  base 7
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              text_selected {
                  base 15
                  background 8
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              ribbon_unselected {
                  base 8
                  background 232
                  emphasis_0 1
                  emphasis_1 15
                  emphasis_2 4
                  emphasis_3 5
              }
              ribbon_selected {
                  base 232
                  background 4
                  emphasis_0 1
                  emphasis_1 3
                  emphasis_2 5
                  emphasis_3 6
              }
              table_title {
                  base 4
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              table_cell_unselected {
                  base 7
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              table_cell_selected {
                  base 15
                  background 8
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              list_unselected {
                  base 7
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              list_selected {
                  base 15
                  background 8
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              frame_unselected {
                  base 8
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 2
                  emphasis_3 5
              }
              frame_selected {
                  base 4
                  background 232
                  emphasis_0 3
                  emphasis_1 6
                  emphasis_2 5
                  emphasis_3 2
              }
              frame_highlight {
                  base 3
                  background 232
                  emphasis_0 5
                  emphasis_1 3
                  emphasis_2 3
                  emphasis_3 3
              }
              exit_code_success {
                  base 2
                  background 232
                  emphasis_0 6
                  emphasis_1 2
                  emphasis_2 5
                  emphasis_3 4
              }
              exit_code_error {
                  base 1
                  background 232
                  emphasis_0 3
                  emphasis_1 1
                  emphasis_2 1
                  emphasis_3 1
              }
              multiplayer_user_colors {
                  player_1 5
                  player_2 4
                  player_3 6
                  player_4 3
                  player_5 2
                  player_6 1
                  player_7 13
                  player_8 12
                  player_9 14
                  player_10 11
              }
          }
      }
    '';
  };

  programs.zsh.shellAliases = {
    zj = "zellij";
    zja = "zellij attach --create main"; # reattach to (or start) one session
    zjl = "zellij list-sessions";
  };
}
