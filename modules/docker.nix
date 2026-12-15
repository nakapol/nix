{ config, lib, pkgs, ... }:

{
  virtualisation.docker.enable = true;
  programs.fuse.userAllowOther = true;
}
