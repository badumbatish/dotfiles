{ ... }:
{
  home.username = "jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Modules come from ./modules/common (every machine) and ./modules/linux
  # (Linux only); flake.nix picks the set for each homeConfiguration.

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
}
