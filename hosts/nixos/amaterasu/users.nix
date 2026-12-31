{
  config,
  lib,
  pkgs,
  ...
}: {
  users.mutableUsers = false;

  users.users.root.hashedPassword = "!";

  age.secrets.aneekl-password.file = ../../../secrets/aneekl-password.age;
  users.users.aneekl = {
    isNormalUser = true;
    hashedPasswordFile = config.age.secrets.aneekl-password.path;
    extraGroups = [
      "wheel"
      "networkmanager"
      # "docker"
      "podman"
    ];
    packages = with pkgs; [
      tree
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE38WyRbG0Hgke9/Z8RoSNpwvMwyOTFK7Nd4AW4TJTHc aneekl014@gmail.com"
      "from=\"192.168.1.0/24,100.64.0.0/10\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJPr1DOvydSRSMJl05N5rk+lXAX0lBFNBCd84MCxuOIb amaterasu-deploy"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = ["aneekl"];
    };
  };
}
