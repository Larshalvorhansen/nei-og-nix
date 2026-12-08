{ config, lib, ... }:
let
  email = "larshalvorhansen1@gmail.com";
  pubkeys = builtins.attrValues (import ../../keys.nix);
in
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings.user = {
      name = "larshalvorhansen";
      inherit email;
    };

    # Sign commits and tags with the machine's SSH key (shows as Verified on
    # GitHub once the key is added there as a signing key).
    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      signByDefault = true;
      # Lets `git log --show-signature` verify locally
      allowedSigners = lib.concatMapStrings (k: ''${email} namespaces="git" ${k}'' + "\n") pubkeys;
    };
  };

  # Auth (hosts.yml) is left to `gh auth login`, since it's machine state.
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      aliases.co = "pr checkout";
    };
  };
}
