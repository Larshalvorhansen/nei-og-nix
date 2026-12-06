{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings.user = {
      name = "larshalvorhansen";
      email = "larshalvorhansen1@gmail.com";
    };
  };

  # Auth (hosts.yml) is left to `gh auth login`, since it's machine state.
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };
}
