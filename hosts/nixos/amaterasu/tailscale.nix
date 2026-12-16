{
  config,
  pkgs,
  ...
}: {
  services.tailscale.enable = true;

  # Always allow traffic on the tailscale interface + the tailscaled listen port
  networking.firewall = {
    trustedInterfaces = [config.services.tailscale.interfaceName]; # "tailscale0"
    allowedUDPPorts = [config.services.tailscale.port]; # 41641
  };

  # Force tailscaled to manage rules natively via nftables
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # Tailscale guidance: on high-throughput nodes (subnet routers / exit nodes)
  # disable UDP GRO on the physical NICs to avoid dropped packets. Surface is
  # the active-backup bond's slaves, not the bridge (bridges have no GRO ring).
  # networkd-dispatcher is a no-op here (this host uses scripted networking),
  # so apply once at boot once the NICs exist; drivers don't reset the toggle
  # on link flaps, so a boot-time toggle covers this always-up server.
  systemd.services.tailscale-gro-optimization = {
    description = "Disable UDP GRO on physical NICs (Tailscale tuning)";
    wantedBy = ["multi-user.target"];
    after = ["network.target" "sys-subsystem-net-devices-enp1s0.device" "sys-subsystem-net-devices-enp2s0.device"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = [
        "${pkgs.ethtool}/bin/ethtool -K enp1s0 rx-udp-gro-forwarding on rx-gro-list off"
        "${pkgs.ethtool}/bin/ethtool -K enp2s0 rx-udp-gro-forwarding on rx-gro-list off"
      ];
    };
  };
}
