# GUI apps and Mac-only system tools. Command-line dev tools live in
# home/common so they follow you to other machines.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Browsers
    firefox
    google-chrome

    # Communication
    element-desktop
    signal-desktop
    teams

    # Notes and productivity
    obsidian

    # Development
    vscode
    wireshark

    # Media and documents
    audacity
    inkscape
    pdfarranger
    spotify
    stirling-pdf

    # Other
    pinentry_mac # GUI passphrase prompt for rbw / gpg
    radicale # CalDAV/CardDAV server
  ];
}
