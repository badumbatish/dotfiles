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
  services.flameshot.enable = pkgs.stdenv.hostPlatform.isLinux;

  programs.home-manager.enable = true;

  # `targets.genericLinux` is for GNU/Linux distros that are *not* NixOS -- it
  # re-sources nix.sh, bolts /usr/share + snapd onto XDG_DATA_DIRS, adds Debian
  # zsh fpaths and distro terminfo dirs. All of that is redundant or wrong here.
  # It also flips `targets.genericLinux.gpu.enable` on by default, which is what
  # produced the bogus "GPU drivers require an update / non-nixos-gpu-setup"
  # prompt: that path exists to shim host GPU drivers into a Nix profile on a
  # foreign distro. On NixOS the drivers come from the system closure, so
  # running it would be actively harmful. The only Linux host built from this
  # flake is the NixOS box below, so this stays off on every platform.
  targets.genericLinux.enable = false;

  nixpkgs.config.allowUnfree = true;

  # Zotero 10 bundles its own Firefox ESR 140 runtime, which went EOL on
  # 2026-10-13 and is marked insecure in nixpkgs. Pinned to the exact version
  # so this stops applying (and the build fails loudly) once Zotero moves to a
  # newer ESR -- remove it then.
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];

}
