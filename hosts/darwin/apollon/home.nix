{...}: {
  home.username = "nakapol";
  home.homeDirectory = "/Users/nakapol";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  programs.ssh = {
    enable = true;
    # OpenSSH defaults suffice; hm's legacy Host * block is deprecated.
    enableDefaultConfig = false;
    # OrbStack injects this include and requires it before any Host block
    # (home-manager emits includes at the top of the generated file).
    includes = ["~/.orbstack/ssh/config"];
  };

  programs.git = {
    enable = true;
    settings.user.name = "Nattapong Klumphet";
    settings.user.email = "aneekl014@gmail.com";
  };

  programs.bash.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = ["git"];
    };
    # Kept from the old ~/.zshrc: OrbStack integration (OrbStack stays as a cask).
    # Homebrew is a Nix-managed backend now: keep `brew` reachable for
    # `brew upgrade` without letting it shadow Nix (append, don't prepend).
    initContent = ''
      source ~/.orbstack/shell/init.zsh 2>/dev/null || :
      export PATH="$PATH:/opt/homebrew/bin"
      export SSH_AUTH_SOCK=/Users/nakapol/.bitwarden-ssh-agent.sock
      export PATH="$HOME/.blood/bin:$PATH"
    '';
  };
}
