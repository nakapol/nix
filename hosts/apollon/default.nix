{ pkgs, inputs, ... }:

{
  imports = [
    ../../modules/darwin.nix
    inputs.home-manager.darwinModules.home-manager
  ];

  system.primaryUser = "nakapol";
  system.stateVersion = 6;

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
  environment.systemPackages = with pkgs; [ wezterm ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs; };
  # Existing ~/.zshrc, ~/.oh-my-zsh etc. are moved aside, not deleted.
  home-manager.backupFileExtension = "backup";
  home-manager.users.nakapol = import ./home.nix;

  homebrew.casks = [
    "appcleaner"
    "brave-browser"
    "discord"
    "iina"
    "microsoft-auto-update"
    "microsoft-excel"
    "microsoft-powerpoint"
    "microsoft-word"
    "orbstack"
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
    Bitwarden = 1352778147;
    wBlock = 6746388723;
  };
}
