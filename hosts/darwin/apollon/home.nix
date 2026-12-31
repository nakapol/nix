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
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJPr1DOvydSRSMJl05N5rk+lXAX0lBFNBCd84MCxuOIb amaterasu-deploy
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
