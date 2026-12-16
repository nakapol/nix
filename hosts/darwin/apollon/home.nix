{...}: {
  home.username = "nakapol";
  home.homeDirectory = "/Users/nakapol";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    userName = "Nattapong Klumphet";
    userEmail = "aneekl014@gmail.com";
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
    '';
  };
}
