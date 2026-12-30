{pkgs, ...}: {
  fonts.packages = with pkgs; [
    atkinson-hyperlegible-mono
    intel-one-mono
  ];
  # Homebrew stays only as a declarative backend for things nixpkgs
  # cannot provide (casks in configuration.nix plus these formulae).
  # cleanup = "uninstall" removes any brew formula/cask not listed here.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = false;
      cleanup = "uninstall";
    };
    brews = [
      # macOS cleaner, no nixpkgs equivalent (nixpkgs `mole` is an SSH tool)
      "mole"
      # Apple's Linux container runtime; current Homebrew package + service integration
      {
        name = "container";
        start_service = true;
        restart_service = "changed";
      }
    ];
  };
}
