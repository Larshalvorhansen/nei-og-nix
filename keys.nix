# Public SSH keys, one per machine. Public halves are meant to be shared, so
# committing them is safe; GitHub serves them openly too.
#
# Private keys never go in this repo or the Nix store (/nix/store is
# world-readable). Each machine makes its own key and keeps it:
#   Mac:   ssh-keygen -t ed25519 -C lhh@mac   (passphrase, held in the Keychain)
#   NixOS: the host key /etc/ssh/ssh_host_ed25519_key is created at first boot
#
# Used for: git's allowed_signers (home/common/git.nix) and, once the NAS joins,
# users.users.lhh.openssh.authorizedKeys.keys there.
{
  # Paste the output of `cat ~/.ssh/id_ed25519.pub` here:
  lhh-mac = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFHASy3evOX4iiuclKjkcg+7ywkS58YWGT5mz+S4Y50L lhh@mac";
}
