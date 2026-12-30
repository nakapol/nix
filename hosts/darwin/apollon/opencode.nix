{
  pkgs,
  inputs,
  ...
}: let
  mcpNixos = inputs.mcp-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  programs.opencode = {
    enable = true;
    package = null; # opencode-desktop provides app and bundled CLI
    settings = {
      plugins = [
        "@mumme-it/opencode-caveman@1"
        "@prevalentware/opencode-goal-plugin@0.1.114"
      ];
      mcp.servers.nixos = {
        type = "local";
        command = ["${mcpNixos}/bin/mcp-nixos"];
      };
    };
  };
}
