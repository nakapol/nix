{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "tnas423";

  # Bootloader & Dual-ESP Redundancy
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
    extraInstallCommands = ''
      if ! mountpoint -q /boot2; then
        echo "ERROR: second ESP is not mounted at /boot2" >&2
        exit 1
      fi

      ${pkgs.rsync}/bin/rsync -rt --delete /boot/ /boot2/
    '';
  };
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/boot2" = {
    device = "/dev/disk/by-label/nixboot1";
    fsType = "vfat";
    options = [ "umask=0077" "nofail" ];
  };

  # Networking: Active-Backup Bond -> Bridge br0
  networking = {
    useDHCP = false;
    networkmanager.enable = false;
    firewall.enable = true;

    bonds.bond0 = {
      interfaces = [ "enp1s0" "enp2s0" ];
      driverOptions = {
        mode = "active-backup";
        miimon = "100";
      };
    };

    bridges.br0 = {
      interfaces = [ "bond0" ];
    };

    interfaces = {
      enp1s0.useDHCP = false;
      enp2s0.useDHCP = false;
      bond0.useDHCP = false;
      br0 = {
        useDHCP = false;
        ipv4.addresses = [{
          address = "192.168.1.16";
          prefixLength = 24;
        }];
      };
    };

    defaultGateway = "192.168.1.1";
    nameservers = [ "1.1.1.1" "8.8.8.8" ];
  };

  # Kernel & Network Sysctl Tuning
  boot.kernel.sysctl = {
    # Network performance & TCP BBR
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_max" = 16777216;
    "net.ipv4.tcp_rmem" = "4096 87380 16777216";
    "net.ipv4.tcp_wmem" = "4096 65536 16777216";
    "net.core.somaxconn" = 4096;
    "net.ipv4.tcp_max_syn_backlog" = 4096;
    "net.ipv4.ip_local_port_range" = "1024 65535";
    "net.ipv4.tcp_tw_reuse" = 1;

    # Memory & VM (tuned for zram)
    "vm.swappiness" = 10;
    "vm.dirty_ratio" = 15;
    "vm.dirty_background_ratio" = 5;

    # Basic hardening
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.default.accept_redirects" = 0;
    "net.ipv4.conf.all.send_redirects" = 0;
    "net.ipv4.conf.default.send_redirects" = 0;
    "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
  };

  system.stateVersion = "26.11";
}
