{ inputs, ... }:

{
  imports = [
    ./configuration.nix
    inputs.home-manager.darwinModules.home-manager
  ];
}
