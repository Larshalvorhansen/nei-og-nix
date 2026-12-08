# macOS: keep the key's passphrase in the login Keychain, so the key unlocks
# with the Mac and the passphrase is never typed again. Apple's ssh knows
# UseKeychain; IgnoreUnknown keeps a Nix-built ssh from choking on it.
{
  programs.ssh.settings."*" = {
    IgnoreUnknown = [ "UseKeychain" ];
    UseKeychain = true;
  };
}
