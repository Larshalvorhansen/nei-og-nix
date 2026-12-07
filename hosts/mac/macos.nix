# macOS preferences, applied on every switch.
{ pkgs, user, ... }:
let
  wallpaperLight = ../../assets/wallpaper.png;
  wallpaperDark = ../../assets/wallpaper-dark.png;

  # Sets the wallpaper that matches the current appearance. Does nothing if
  # that picture is already set, so it is cheap to run often.
  setWallpaper = pkgs.writeShellScript "set-wallpaper" ''
    if [ "$(/usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null)" = "Dark" ]; then
      pic="${wallpaperDark}"
    else
      pic="${wallpaperLight}"
    fi
    state="$HOME/Library/Caches/nix-wallpaper"
    [ "$(cat "$state" 2>/dev/null)" = "$pic" ] && exit 0
    /usr/bin/osascript -e "tell application \"Finder\" to set desktop picture to POSIX file \"$pic\"" \
      && echo "$pic" > "$state"
  '';
in
{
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

    finder = {
      AppleShowAllFiles = true;
      CreateDesktop = false; # no icons on the desktop
    };

    NSGlobalDomain = {
      # Light by day, dark by night. kitty, Neovim, tmux and the wallpaper
      # all follow. Set AppleInterfaceStyle = "Dark" instead to pin dark.
      AppleInterfaceStyleSwitchesAutomatically = true;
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

  # Wallpaper: the light Nix snowflake by day, a dark version by night.
  # Runs at login, whenever the global preferences change (that is where the
  # appearance is stored), and every 10 minutes as a fallback.
  launchd.user.agents.wallpaper = {
    serviceConfig = {
      ProgramArguments = [ "${setWallpaper}" ];
      RunAtLoad = true;
      WatchPaths = [ "/Users/${user}/Library/Preferences/.GlobalPreferences.plist" ];
      StartInterval = 600;
    };
  };
}
