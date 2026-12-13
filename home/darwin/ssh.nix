# macOS: keep the key's passphrase in the login Keychain, so the key unlocks
# with the Mac and the passphrase is never typed again. Apple's ssh knows
# UseKeychain; IgnoreUnknown keeps a Nix-built ssh from choking on it.
{
  programs.ssh.settings."*" = {
    IgnoreUnknown = [ "UseKeychain" ];
    UseKeychain = true;
  };

  # git signs commits with ssh-keygen, which never reads the Keychain; it only
  # asks the agent. So load the key from the Keychain into the agent in each new
  # shell (no prompt). Apple's ssh-add, since only it has --apple-load-keychain.
  programs.zsh.initContent = ''
    /usr/bin/ssh-add -l >/dev/null 2>&1 || /usr/bin/ssh-add --apple-load-keychain -q >/dev/null 2>&1
  '';
}
