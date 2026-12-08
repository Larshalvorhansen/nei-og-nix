# System layer for the MacBook (nix-darwin). User-level config lives in home/.
{ pkgs, user, ... }:
{
  imports = [
    ./apps.nix
    ./fonts.nix
    ./homebrew.nix
    ./macos.nix
    ./maintenance.nix
    ./ssh.nix
  ];

  system.stateVersion = 6;
  system.primaryUser = user;

  users.users.${user} = {
    home = "/Users/${user}";
    description = "Main user account";
    shell = pkgs.zsh;
  };

  # Nix itself is Determinate Nix: nix-darwin must not manage the daemon or
  # /etc/nix/nix.conf. Local settings go in /etc/nix/nix.custom.conf.
  nix.enable = false;

  nixpkgs.config = {
    allowUnfree = true;
    allowUnsupportedSystem = true;
    permittedInsecurePackages = [ "electron-39.8.10" "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
  };

  # System zsh sets up PATH for Nix in /etc/zshrc. Completion init is left to
  # Home Manager so compinit doesn't run twice per shell.
  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };
}
