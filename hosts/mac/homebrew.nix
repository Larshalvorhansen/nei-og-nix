# Homebrew is only for things nixpkgs can't provide on macOS.
# nix-darwin runs `brew bundle` on every switch; it never upgrades or removes
# anything unless told to (see homebrew.onActivation).
{
  homebrew = {
    enable = true;

    brews = [ "mas" ]; # needed by masApps below

    casks = [ "xquartz" ];

    # Mac App Store apps (you must be signed in to the App Store).
    # Removing an entry does NOT uninstall the app.
    masApps = {
      "Amphetamine" = 937984704;
      "Bitwarden" = 1352778147;
      "DaVinci Resolve" = 571213070;
      "Pixelmator Pro" = 1289583905;
      "Slack" = 803453959;
      "Tailscale" = 1475387142;
    };
  };
}
