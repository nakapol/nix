{...}: {
  home.username = "nakapol";
  home.homeDirectory = "/Users/nakapol";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user.name = "Nattapong Klumphet";
    settings.user.email = "aneekl014@gmail.com";
  };

  home.file.".ssh/amaterasu_deploy.pub".text = ''
    ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDA2a5R5QTEZHAz3030UBMka6Opym01h4Ic9yll8noI+0YD8oETCxzJmqfwfknj8zySLJdogvmAxcrft++5ZeVTAeXVhf1VctfliZGtq1R1ZsUa93d8gA975ErgOdTe/ek0kKruAhDHLMW7xh+0hZi8tQqgOpKZVCO1ABPE4NUKiUcn/yFKT8OFPf6RxQVSBX2A1MuoDrsVZK1GKrE6rqYWdHfOWsJgcPpvR4e9kQYNhDohvG+fuxsKn9QoKWMfy9I7ON8DbVa9+V/K+HNnoWBmVvjUQQKc9jNIkE1WPq9J+GJaOPodonRa5mjCbVrCXv3/p1N4SHKp1TUF/OA7r+1LsrXaRrkDDpxptHxZ1YpIG2ny9gXScPtVmrzwtaztohI2n76b/9MuGYlBO9dVauRMM784n6RI0pAVtW4Y1LuX051ctFXeV3+U4FBYYZeq0v4+dVdOmaWQAAK688hOtjlJc2Yo0WlslTksouwaguEKVTDp8zW1zc47oFS5hUkQiW2g9Ak53ZHx1UV5FQbrx2viFmNwsZUvuEcTA9GLOnMwTCSlD2hra+OO0UiJpIPNE0909If+wMKpf2GN2CkVZMko5gOk3j7foSeXIPUM/m/jp2QbUsJGodlHxQoqPp2gvGdxUz1lSg6XD6YN4McTCuDZIyLl1RSTlVgEzaPYv+7p8w== amaterasu-deploy-rsa
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."amaterasu-deploy" = {
      HostName = "192.168.1.16";
      User = "aneekl";
      IdentityFile = "/Users/nakapol/.ssh/amaterasu_deploy.pub";
      IdentitiesOnly = true;
    };
  };

  programs.bash.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      deploy-apollon = "sudo darwin-rebuild switch --flake /Users/nakapol/nix#apollon";
      deploy-amaterasu = "nix run nixpkgs#nixos-rebuild -- switch --flake /Users/nakapol/nix#amaterasu --target-host aneekl@amaterasu-deploy --build-host aneekl@amaterasu-deploy --elevate=sudo --ask-elevate-password";
    };
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "brew"
        "colored-man-pages"
        "copybuffer"
        "copypath"
        "extract"
        "gh"
        "git"
        "jsontools"
        "macos"
        "sudo"
        "z"
      ];
    };
    # Homebrew is a Nix-managed backend: keep `brew` reachable for
    # `brew upgrade` without letting it shadow Nix (append, don't prepend).
    initContent = ''
      export PATH="$PATH:/opt/homebrew/bin"
      export SSH_AUTH_SOCK=/Users/nakapol/.bitwarden-ssh-agent.sock
      export PATH="$HOME/.blood/bin:$PATH"
    '';
  };
}
