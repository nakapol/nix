{ lib, pkgs, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc =
    {
      automatic = true;
      options = "--delete-older-than 30d";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      dates = "weekly";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      # Like the NixOS weekly GC, expressed as a launchd interval.
      interval = {
        Weekday = 0;
        Hour = 3;
        Minute = 0;
      };
    };
}
