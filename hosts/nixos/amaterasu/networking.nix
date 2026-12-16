{...}: {
  # Networking: Active-Backup Bond -> Bridge br0
  networking = {
    useDHCP = false;
    networkmanager.enable = false;
    firewall.enable = true;
    nftables.enable = true;

    bonds.bond0 = {
      interfaces = ["enp1s0" "enp2s0"];
      driverOptions = {
        mode = "active-backup";
        miimon = "100";
      };
    };

    bridges.br0 = {
      interfaces = ["bond0"];
    };

    interfaces = {
      enp1s0.useDHCP = false;
      enp2s0.useDHCP = false;
      bond0.useDHCP = false;
      br0 = {
        useDHCP = false;
        ipv4.addresses = [
          {
            address = "192.168.1.16";
            prefixLength = 24;
          }
        ];
      };
    };

    defaultGateway = "192.168.1.1";
    nameservers = ["1.1.1.1" "8.8.8.8"];
  };
}
