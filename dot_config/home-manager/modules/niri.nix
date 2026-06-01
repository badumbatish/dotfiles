{ pkgs, lib, ... }:
{
  programs.fuzzel.enable = pkgs.stdenv.isLinux;
  programs.waybar.enable = pkgs.stdenv.isLinux;
  services.mako.enable = pkgs.stdenv.isLinux;
}
