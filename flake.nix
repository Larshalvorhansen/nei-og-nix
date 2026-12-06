{
  description = "Lars's Nix configuration: nix-darwin + Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Makes Nix-installed .app bundles show up in Spotlight/Launchpad/Dock.
    # Keeps its own nixpkgs on purpose (it builds a Common Lisp tool).
    mac-app-util.url = "github:hraban/mac-app-util";
  };

  outputs =
    {
      nixpkgs,
      darwin,
      home-manager,
      mac-app-util,
      ...
    }@inputs:
    let
      user = "lhh";
      macSystem = "aarch64-darwin";
      macPkgs = nixpkgs.legacyPackages.${macSystem};
    in
    {
      # sudo darwin-rebuild switch --flake .#lhh   (or: nh darwin switch -H lhh)
      darwinConfigurations.lhh = darwin.lib.darwinSystem {
        system = macSystem;
        specialArgs = { inherit inputs user; };
        modules = [
          mac-app-util.darwinModules.default
          ./hosts/mac
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs user; };
              sharedModules = [ mac-app-util.homeManagerModules.default ];
              users.${user}.imports = [ ./home/mac.nix ];
            };
          }
        ];
      };

      # `nix develop ~/nix-mac-setup`: Lean 4 toolchain (lean, lake, language server)
      devShells.${macSystem}.default = macPkgs.mkShell {
        packages = [ macPkgs.lean4 ];
      };

      # `nix fmt` formats every .nix file in the repo
      formatter.${macSystem} = macPkgs.nixfmt-tree;
    };
}
