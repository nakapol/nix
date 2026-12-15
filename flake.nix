{
  description = "Terramaster423 NixOS ";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.agenix.url = "github:ryantm/agenix";
  inputs.agenix.inputs.nixpkgs.follows = "nixpkgs";
  inputs.nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
  inputs.nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  inputs.home-manager.url = "github:nix-community/home-manager/release-26.11";
  inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs";
  inputs.fenix.url = "github:nix-community/fenix";
  inputs.fenix.inputs.nixpkgs.follows = "nixpkgs";

  outputs = { self, nixpkgs, agenix,... }@inputs: {
    nixosConfigurations.tnas423 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        agenix.nixosModules.default
        ./hosts/tnas423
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

    darwinConfigurations.knotbook = inputs.nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      specialArgs = { inherit inputs; };
      modules = [ ./hosts/knotbook ];
    };
  };
}
