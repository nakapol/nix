{
  description = "Amaterasu NAS + Apollon Mac";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  inputs.agenix.url = "github:ryantm/agenix";
  inputs.agenix.inputs.nixpkgs.follows = "nixpkgs";

  inputs.nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
  inputs.nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

  inputs.home-manager.url = "github:nix-community/home-manager/release-26.11";
  inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs";

  inputs.fenix.url = "github:nix-community/fenix";
  inputs.fenix.inputs.nixpkgs.follows = "nixpkgs";

  inputs.mcp-nixos.url = "github:utensils/mcp-nixos";
  inputs.mcp-nixos.inputs.nixpkgs.follows = "nixpkgs";

  outputs = inputs @ {
    self,
    nixpkgs,
    agenix,
    nix-darwin,
    home-manager,
    fenix,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-darwin"];
  in {
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    # One import graph, laid bare. Every module a machine loads is
    # listed here; nix files themselves import nothing.
    nixosConfigurations.amaterasu = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        agenix.nixosModules.default
        ./modules/shared/nix.nix
        ./hosts/nixos/amaterasu/configuration.nix
        ./hosts/nixos/amaterasu/hardware-configuration.nix
        ./hosts/nixos/amaterasu/boot.nix
        ./hosts/nixos/amaterasu/networking.nix
        ./hosts/nixos/amaterasu/sysctl.nix
        ./hosts/nixos/amaterasu/core.nix
        ./hosts/nixos/amaterasu/storage.nix
        ./hosts/nixos/amaterasu/graphics.nix
        ./hosts/nixos/amaterasu/users.nix
        ./hosts/nixos/amaterasu/containers/proxy.nix
        ./hosts/nixos/amaterasu/containers/tailscale.nix
        ./hosts/nixos/amaterasu/containers/homeassistant.nix
        ./hosts/nixos/amaterasu/containers/misc.nix
        ./hosts/nixos/amaterasu/containers/seedbox.nix
      ];
    };

    darwinConfigurations.apollon = nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      specialArgs = {inherit inputs;};
      modules = [
        ./modules/shared/nix.nix
        home-manager.darwinModules.home-manager
        ./hosts/darwin/apollon/configuration.nix
        ./hosts/darwin/apollon/darwin.nix
      ];
      # home.nix + devtools.nix are home-manager user modules and are
      # wired via hosts/darwin/apollon/configuration.nix (home-manager.users.nakapol.imports).
    };
  };
}
