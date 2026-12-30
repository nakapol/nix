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

  programs.bash.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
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
