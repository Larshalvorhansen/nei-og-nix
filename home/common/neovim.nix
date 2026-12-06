# Neovim binary and its tools come from Nix; plugins are managed by lazy.nvim
# from dotfiles/nvim (linked read-only to ~/.config/nvim).
{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;

    # On Neovim's PATH only, not your shell's
    extraPackages = with pkgs; [
      basedpyright
      beancount-language-server
      gnumake
      go
      gopls
      lua-language-server
      lua51Packages.tiktoken_core
      marksman
      nil
      pyright
      python3Packages.jedi-language-server
      ripgrep
      ruff
      stylua
      vscode-langservers-extracted
      yaml-language-server
    ];
  };

  xdg.configFile."nvim".source = ../../dotfiles/nvim;
}
