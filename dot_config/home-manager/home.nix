{ config, pkgs, lib, ... }:
{
  home.username = "jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.sessionVariables.NIXOS_OZONE_WL = "1";

  # Every top-level *.nix in ./modules is a module; subdirectories
  # (git-hooks, scripts, ...) are assets referenced by the modules.
  # Prefix a file with _ to keep it out of the import (scratch/WIP files).
  imports =
    let
      entries = builtins.readDir ./modules;
      isModule =
        name:
        entries.${name} == "regular" && lib.hasSuffix ".nix" name && !lib.hasPrefix "_" name;
    in
    map (name: ./modules + "/${name}") (builtins.filter isModule (builtins.attrNames entries));

  services.flameshot = {
    enable = pkgs.stdenv.isLinux;
    package = pkgs.flameshot.override { enableWlrSupport = pkgs.stdenv.isLinux; };
    settings.General.useGrimAdapter = true;
  };

  programs.home-manager.enable = true;

  targets.genericLinux.enable = pkgs.stdenv.isLinux;

  nixpkgs.config.allowUnfree = true;

}
