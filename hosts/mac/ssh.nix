# Pinned SSH host keys (/etc/ssh/ssh_known_hosts): ssh checks these instead of
# trusting whatever answers on first connect.
{
  programs.ssh.knownHosts = {
    # From docs.github.com, "GitHub's SSH key fingerprints"
    # (SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU)
    "github.com".publicKey =
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

    # Add when the NAS joins: run `cat /etc/ssh/ssh_host_ed25519_key.pub` on nasaret
    # nasaret.publicKey = "ssh-ed25519 AAAA...";
  };
}
