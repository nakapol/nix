{
  lib,
  pkgs,
  inputs,
  ...
}: {
  system.primaryUser = "nakapol";
  system.stateVersion = 6;

  # Home Manager uses the system package set, so the overlay applies here.
  nixpkgs.overlays = [inputs.mcp-nixos.overlays.default];
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) ["unrar"];

  # Declared so home-manager picks up username/home automatically.
  users.users.nakapol = {
    name = "nakapol";
    home = "/Users/nakapol";
  };

  networking.hostName = "apollon";
  networking.computerName = "Apollon";
  networking.localHostName = "apollon";

  # GUI terminal from nixpkgs (gets a /Applications link); remaining
  # GUI apps stay as nix-managed casks below.
  environment.systemPackages = with pkgs; [wezterm];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = {inherit inputs;};
  # Existing ~/.zshrc, ~/.oh-my-zsh etc. are moved aside, not deleted.
  home-manager.backupFileExtension = "backup";
  home-manager.users.nakapol.imports = [./home.nix ./devtools.nix ./opencode.nix];

  homebrew.casks = [
    "appcleaner"
    "bitwarden"
    "brave-browser"
    "discord"
    "iina"
    "microsoft-auto-update"
    "microsoft-excel"
    "microsoft-powerpoint"
    "microsoft-word"
    "opencode-desktop"
    "raspberry-pi-imager"
    "spotify"
    "stremio"
    "tailscale-app"
    "telegram"
    "the-unarchiver"
    "vesktop"
    "vorssaint"
    "waterfox"
    "zen"
  ];

  homebrew.masApps = {
    wBlock = 6746388723;
  };
}
