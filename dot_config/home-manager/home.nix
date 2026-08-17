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

  # No `useGrimAdapter`: that key came from a nixpkgs-only grim patch that is
  # gone as of flameshot 14. Flameshot 14 rejects unrecognized keys outright
  # ("Unrecognized setting"), so leaving it in makes every `flameshot gui`
  # bail out at startup. `enableWlrSupport` already defaults to true on Linux.
  services.flameshot.enable = pkgs.stdenv.isLinux;

  programs.home-manager.enable = true;

  targets.genericLinux.enable = pkgs.stdenv.isLinux;

  nixpkgs.config.allowUnfree = true;

}
