{pkgs, ...}: {
  time.timeZone = "Asia/Bangkok";

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 5;
  };

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    nano
    htop
    jq
  ];

  virtualisation.containers.registries.settings = {
    unqualified-search-registries = ["docker.io"];
  };

  services.journald.settings.Journal.SystemMaxUse = "1G";
}
