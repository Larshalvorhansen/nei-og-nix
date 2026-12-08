# SSH client, shared by every machine. The key itself is per machine and never
# committed: ~/.ssh/id_ed25519, public half listed in ../../keys.nix.
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false; # Home Manager's old implicit defaults; set below instead

    settings = {
      "github.com".User = "git";

      # NAS, by Tailscale MagicDNS name
      nasaret.User = "lhh";

      # Defaults; Home Manager always writes this block last
      "*" = {
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = true; # offer only that key, never everything in the agent
        AddKeysToAgent = "yes"; # unlock once per login
        ForwardAgent = false;
        HashKnownHosts = false;
        ServerAliveInterval = 60;
      };
    };
  };
}
