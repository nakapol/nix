{pkgs, ...}: {
  systemd.services.hd-idle = {
    description = "hd-idle disk spindown daemon";
    wantedBy = ["multi-user.target"];
    after = ["local-fs.target"];
    serviceConfig = {
      ExecStart = "${pkgs.hd-idle}/bin/hd-idle -i 0 -a /dev/disk/by-id/ata-HUH721212ALE601_8CGW7NVE -i 1800 -a /dev/disk/by-id/ata-HUH721212ALE601_8DJYETXH -i 1800 -a /dev/disk/by-id/ata-HUH721212ALE601_8DK0AZ5H -i 1800 -a /dev/disk/by-id/ata-HUH721212ALE601_AAHP69WH -i 1800";
      Restart = "always";
    };
  };

  services.bcachefs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
}
