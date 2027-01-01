{pkgs, ...}: {
  # Pin the Linux kernel to the 7.3 series.
  boot.kernelPackages = pkgs.linuxPackages_7_3;

  # Temporary diagnostic boot settings for the 7.3 kernel.
  boot.consoleLogLevel = 8;
  boot.kernelParams = [
    "nomodeset"
    "ignore_loglevel"
    "systemd.log_level=debug"
    "systemd.log_target=console"
  ];
  boot.initrd.systemd.emergencyAccess = true;

  # Bootloader & Dual-ESP Redundancy
  boot.loader.efi.efiSysMountPoint = "/boot1";
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 20;
    extraInstallCommands = ''
      if ! ${pkgs.util-linux}/bin/mountpoint -q /boot1; then
        echo "ERROR: primary ESP is not mounted at /boot1" >&2
        exit 1
      fi
      if ! ${pkgs.util-linux}/bin/mountpoint -q /boot2; then
        echo "ERROR: second ESP is not mounted at /boot2" >&2
        exit 1
      fi

      # Give boot2 its own firmware boot entry, then mirror boot1 files.
      ${pkgs.systemd}/bin/bootctl --esp-path=/boot2 install
      ${pkgs.rsync}/bin/rsync -rt --delete /boot1/ /boot2/
    '';
  };
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/boot1" = {
    device = "LABEL=nixboot1";
    fsType = "vfat";
    options = ["fmask=0077" "dmask=0077" "nofail" "x-systemd.device-timeout=5s"];
  };

  fileSystems."/boot2" = {
    device = "LABEL=nixboot2";
    fsType = "vfat";
    options = ["fmask=0077" "dmask=0077" "nofail" "x-systemd.device-timeout=5s"];
  };
}
