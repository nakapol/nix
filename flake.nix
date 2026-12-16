{
  description = "Amaterasu NAS + Apollon Mac";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    fenix.url = "github:nix-community/fenix";
    fenix.inputs.nixpkgs.follows = "nixpkgs";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-darwin" ];

      perSystem = { pkgs, ... }: {
        formatter = pkgs.alejandra;
      };

      flake = {
        nixosConfigurations.amaterasu = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            inputs.agenix.nixosModules.default
            ./hosts/amaterasu
            ./modules/core.nix
            ./modules/users.nix
            # ./modules/docker.nix
            ./modules/nas-storage.nix
            ./containers/proxy.nix
            ./containers/homeassistant.nix
            ./containers/misc.nix
            ./containers/seedbox.nix
          ];
        };

        darwinConfigurations.apollon = inputs.nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/apollon ];
        };
      };
    };
}
