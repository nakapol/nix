{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    atkinson-hyperlegible-mono
    intel-one-mono
  ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    # Like modules/core.nix weekly GC, expressed as a launchd interval.
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
    options = "--delete-older-than 30d";
  };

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
    taps = [ "filosottile/musl-cross" ];
    brews = [
      # Linux cross compilers (nixpkgs pkgsCross is not a drop-in for this workflow)
      "filosottile/musl-cross/musl-cross"
      # macOS cleaner, no nixpkgs equivalent (nixpkgs `mole` is an SSH tool)
      "mole"
      # Not in nixpkgs; keep via brew until it lands upstream
      "pi-coding-agent"
    ];
  };
}
