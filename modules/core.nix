{ config, lib, pkgs, ... }:

{
  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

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

  programs.git = {
    enable = true;
    config = {
      user.name = "aneekl";
      user.email = "aneekl014@gmail.com";
  };
};

  virtualisation.containers.registries.settings = {
    unqualified-search-registries = [ "docker.io" ];
  };
}
