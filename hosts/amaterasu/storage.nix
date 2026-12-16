{pkgs, ...}: {
  systemd.services.hd-idle = {
    description = "hd-idle disk spindown daemon";
    wantedBy = ["multi-user.target"];
    after = ["local-fs.target"];
    serviceConfig = {
      ExecStart = "${pkgs.hd-idle}/bin/hd-idle -i 0 -a /dev/sda -i 1800 -a /dev/sdb -i 1800 -a /dev/sdc -i 1800 -a /dev/sdd -i 1800";
      Restart = "always";
    };
  };

  services.bcachefs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
}
