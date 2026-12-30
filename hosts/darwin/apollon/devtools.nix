{
  pkgs,
  inputs,
  ...
}: let
  fenixPkgs = inputs.fenix.packages.${pkgs.stdenv.hostPlatform.system};
  rust = fenixPkgs.stable.withComponents [
    "cargo"
    "clippy"
    "rust-src"
    "rustc"
    "rustfmt"
  ];
in {
  # 1:1 port of `brew leaves` (top-level formulae). Transitive deps
  # (openssl, readline, gettext, ...) come from nixpkgs automatically.
  # Deliberate deviations, see ./darwin.nix and homebrew.casks:
  # python@3.13/3.14/3.15 -> single python3 (nothing depended on the old ones),
  # node@26 -> nodejs_26, mole -> nix-managed brew,
  # wezterm -> environment.systemPackages (gets an /Applications link).
  home.packages = with pkgs;
    [
      bash
      bat
      coreutils
      eza
      ffmpeg
      gh
      git
      gnupg
      go
      htop
      hugo
      imagemagick
      libjxl
      mas
      mediainfo
      nmap
      nodejs_26
      openssh
      p7zip
      pinentry-curses
      pkgconf
      protobuf
      python3
      restic
      rust-analyzer
      tmux
      unrar
      xdelta
    ]
    ++ [rust];
}
