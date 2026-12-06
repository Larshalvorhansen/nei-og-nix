# macOS preferences, applied on every switch.
{ ... }:
let
  wallpaper = ../../assets/wallpaper.png;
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

  # Set the wallpaper at login. The image is copied into the Nix store, so it
  # doesn't depend on where this repo is checked out.
  launchd.user.agents.wallpaper = {
    serviceConfig = {
      ProgramArguments = [
        "/usr/bin/osascript"
        "-e"
        ''tell application "Finder" to set desktop picture to POSIX file "${wallpaper}"''
      ];
      RunAtLoad = true;
    };
  };
}
