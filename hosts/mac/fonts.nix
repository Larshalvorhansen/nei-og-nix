{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    # Sans-serif: headings, posters, slides
    source-sans # Source Sans 3
    inter
    ibm-plex # whole family: Sans, Serif, Mono, Condensed (incl. ~300 MB of CJK)
    fira # Fira Sans
    roboto
    open-sans

    # Serif: body text, papers, theses
    source-serif # Source Serif 4
    libertinus # Libertinus Serif/Sans/Math
    eb-garamond
    stix-two # Times-like, with matching maths font
    gyre-fonts # TeX Gyre: Pagella, Termes, Heros, ...

    # Monospace: code
    jetbrains-mono
    fira-code
    nerd-fonts.jetbrains-mono

    # Coverage and compatibility
    noto-fonts # fallback for almost any script, incl. Norwegian
    liberation_ttf # same metrics as Arial/Times/Courier, for matching Word docs
  ];
}
