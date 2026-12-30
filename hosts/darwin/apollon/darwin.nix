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
      # RAR extraction; free Homebrew alternative to unfree `unrar`
      "unar"
      # Apple's Linux container runtime; service runs via launchd below
      "container"
    ];
  };

  launchd.user.agents.container = {
    serviceConfig = {
      ProgramArguments = [
        "/opt/homebrew/opt/container/bin/container"
        "system"
        "start"
        "--disable-kernel-install"
      ];
      RunAtLoad = true;
      LimitLoadToSessionType = ["Aqua" "Background" "StandardIO"];
      StandardOutPath = "/opt/homebrew/var/log/container.log";
      StandardErrorPath = "/opt/homebrew/var/log/container.log";
    };
  };
}
