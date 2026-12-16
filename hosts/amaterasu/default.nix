{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ./networking.nix
    ./sysctl.nix
  ];

  networking.hostName = "amaterasu";

  system.stateVersion = "26.11";
}
