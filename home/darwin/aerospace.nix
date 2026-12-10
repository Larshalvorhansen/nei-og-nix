# AeroSpace tiling window manager. Home Manager writes ~/.aerospace.toml and
# runs AeroSpace as a launchd agent. After editing: alt-shift-; then esc reloads.
{ config, pkgs, ... }:
let
  # Opens/gathers the windows for workspaces 1, 2 and 4 and lays them out.
  # The layout itself is described at the top of ws-layout.sh.
  wsLayout = pkgs.writeShellApplication {
    name = "ws-layout";
    runtimeInputs = [
      config.programs.aerospace.package
      pkgs.coreutils
      pkgs.gawk
    ];
    text = ''
      kitty_app="${config.programs.kitty.package}/Applications/kitty.app"
    ''
    + builtins.readFile ./ws-layout.sh;
  };
in
{
  home.packages = [ wsLayout ];

  programs.aerospace = {
    enable = true;
    launchd.enable = true;

    settings = {
      config-version = 2;
      start-at-login = false; # launchd starts it instead

      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;

      accordion-padding = 300;
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";

      on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
      automatically-unhide-macos-hidden-apps = false;

      key-mapping.preset = "qwerty";

      gaps = {
        inner.horizontal = 0;
        inner.vertical = 0;
        outer.left = 0;
        outer.right = 0;
        outer.bottom = 0;
        outer.top = 0;
      };

      mode.main.binding = {
        # Focus (vim keys)
        alt-h = "focus left";
        alt-j = "focus down";
        alt-k = "focus up";
        alt-l = "focus right";

        # Move window
        alt-shift-h = "move left";
        alt-shift-j = "move down";
        alt-shift-k = "move up";
        alt-shift-l = "move right";

        # Join with neighbour into a sub-container
        alt-shift-left = "join-with left";
        alt-shift-down = "join-with down";
        alt-shift-up = "join-with up";
        alt-shift-right = "join-with right";

        # Workspaces
        alt-1 = "workspace 1";
        alt-2 = "workspace 2";
        alt-3 = "workspace 3";
        alt-4 = "workspace 4";
        alt-tab = "workspace-back-and-forth";

        alt-shift-1 = "move-node-to-workspace 1 --focus-follows-window";
        alt-shift-2 = "move-node-to-workspace 2 --focus-follows-window";
        alt-shift-3 = "move-node-to-workspace 3 --focus-follows-window";
        alt-shift-4 = "move-node-to-workspace 4 --focus-follows-window";

        # Layout
        alt-slash = "layout tiles horizontal vertical";
        alt-comma = "layout accordion horizontal vertical";
        alt-f = "fullscreen";
        alt-shift-minus = "resize smart -50";
        alt-shift-equal = "resize smart +50";

        alt-shift-semicolon = "mode service";
      };

      # alt-shift-; then one key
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
        # Open everything and lay out workspaces 1, 2 and 4 (ws-layout.sh)
        l = [
          "exec-and-forget ${wsLayout}/bin/ws-layout"
          "mode main"
        ];
      };

      workspace-to-monitor-force-assignment = {
        "1" = "^Built-in.*$";
        "2" = "^DELL U.*$";
        "3" = "^DELL S.*$";
      };
    };
  };
}
