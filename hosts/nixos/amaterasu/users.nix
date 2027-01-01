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
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCv9tPloitu/BSCMNaF39PLb9AO5eXkUcQjkWmqQJCsEajzMMTZEFprGhGyrF4B0ClWqtNR4HuBuYsKC9q9co7DNmmqDIwcdjwTTHcAs3oTAlAXeZGsTYEUE8l9ISsR1b7I+r6Z2eevQ+lys3ky+9QSNOd5UMLHaI3KgXx1udR3MvIrW7A8bmNG14x6awElVr7OvhAx+Sk+w1yFPTUwHFfH+Gg/LDuoLASYf5mTNgvdpCxgzONAknq8spr4XR7y8gfWjITApktTK+WkcEhJQKszA0xe4k8gRcsP1LZnplnNeoRDQp1ugfEQPPoEtKZSn2TNKglMTJWlgc88s0HErQIOtv1Ocyo8N4yf5C5aak3Z0uHFTBPSzkb+c6WqVinwTL4mNfDqV4+cqxrFl0Hk/8HOn2E+PogLT5JOYJUbN1HIi1sbPYlmVaBZoHxa5GyE9ZGOmdG0ad9xlbMuHEQQtNMG1SxMaAjO4kFTL3rLz634JZKnk5lAH87d80PMMQ4N15Ub4PMsfxdXHnywz1OtFfqbP+0AToq1fGWuQb/ovLf9y/SwKIXV5qGp7Slh7sVWoGrwv+P7mf5M175htda7c9WDnuwDPi1H6efYq5/N7uamFz7Gp62B6C/A0/7E1OlAaJcDc9TOco4s6M+AsSolklxtNumgwANWdq4qTTpfUKQzCw== aneekl-rsa"
      "from=\"192.168.1.0/24,100.64.0.0/10\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDA2a5R5QTEZHAz3030UBMka6Opym01h4Ic9yll8noI+0YD8oETCxzJmqfwfknj8zySLJdogvmAxcrft++5ZeVTAeXVhf1VctfliZGtq1R1ZsUa93d8gA975ErgOdTe/ek0kKruAhDHLMW7xh+0hZi8tQqgOpKZVCO1ABPE4NUKiUcn/yFKT8OFPf6RxQVSBX2A1MuoDrsVZK1GKrE6rqYWdHfOWsJgcPpvR4e9kQYNhDohvG+fuxsKn9QoKWMfy9I7ON8DbVa9+V/K+HNnoWBmVvjUQQKc9jNIkE1WPq9J+GJaOPodonRa5mjCbVrCXv3/p1N4SHKp1TUF/OA7r+1LsrXaRrkDDpxptHxZ1YpIG2ny9gXScPtVmrzwtaztohI2n76b/9MuGYlBO9dVauRMM784n6RI0pAVtW4Y1LuX051ctFXeV3+U4FBYYZeq0v4+dVdOmaWQAAK688hOtjlJc2Yo0WlslTksouwaguEKVTDp8zW1zc47oFS5hUkQiW2g9Ak53ZHx1UV5FQbrx2viFmNwsZUvuEcTA9GLOnMwTCSlD2hra+OO0UiJpIPNE0909If+wMKpf2GN2CkVZMko5gOk3j7foSeXIPUM/m/jp2QbUsJGodlHxQoqPp2gvGdxUz1lSg6XD6YN4McTCuDZIyLl1RSTlVgEzaPYv+7p8w== amaterasu-deploy-rsa"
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
