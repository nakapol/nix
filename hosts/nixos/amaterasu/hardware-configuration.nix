{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" "sdhci_pci" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];
  boot.supportedFilesystems = [ "bcachefs" ];

  fileSystems."/" = {
    device = "UUID=3cae2a3a-015b-43d8-9c27-0bb840994bee";
    fsType = "bcachefs";
    options = [ "noatime" "degraded" ];
  };

  fileSystems."/boot1" = {
    device = "LABEL=nixboot1";
    fsType = "vfat";
    options = [ "fmask=0022" "dmask=0022" "nofail" "x-systemd.device-timeout=5s" ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
