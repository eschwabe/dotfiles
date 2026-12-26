{
  description = "Personal configuration for macOS and Linux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = lib.genAttrs systems;

      mkHome =
        { system, modules }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          modules = [ self.homeModules.default ] ++ modules;
        };
    in
    {
      homeModules.default = ./modules;

      lib = { inherit mkHome; };

      homeConfigurations = {
        laptop = mkHome {
          system = "aarch64-darwin";
          modules = [ ./hosts/laptop.nix ];
        };
        linux = mkHome {
          system = "x86_64-linux";
          modules = [ ./hosts/linux.nix ];
        };
      };

      templates.private-profile = {
        path = ./templates/private-profile;
        description = "A private profile that adds to these dotfiles";
      };

      checks = forAllSystems (system: import ./checks.nix { inherit lib mkHome system; });

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
