# Kvikk PDF (github.com/Larshalvorhansen/Kvikk-PDF) as the LaTeX preview.
# The app itself is installed by hand in /Applications; this only puts a
# `kvikk` command on PATH. VimTeX calls it for forward search
# (dotfiles/nvim/lua/plugins/vimtex.lua), and it hands the request to the
# running Kvikk window. Cmd+Shift+click in Kvikk jumps back to the line in Neovim.
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "kvikk";
      text = ''
        for app in "/Applications/kvikk-pdf.app" "/Applications/kvikk pdf.app"; do
          if [ -x "$app/Contents/MacOS/kvikk" ]; then
            exec "$app/Contents/MacOS/kvikk" "$@"
          fi
        done
        echo "kvikk: kvikk pdf.app not found in /Applications" >&2
        exit 1
      '';
    })
  ];
}
