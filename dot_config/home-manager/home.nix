{ config, pkgs, lib, ... }:
{
  home.username = "jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.sessionVariables.NIXOS_OZONE_WL = "1";

  imports = [
    ./modules/packages.nix
    ./modules/nvim.nix
    ./modules/zsh.nix
    ./modules/starship.nix
    ./modules/tmux.nix
    ./modules/atuin.nix
    ./modules/git.nix
    ./modules/ripgrep.nix
    ./modules/java.nix
    ./modules/newsboat.nix
    ./modules/tealdeer.nix
    ./modules/kitty.nix
    ./modules/firefox.nix
    ./modules/repos.nix
    ./modules/scripts.nix
    ./modules/lldb.nix
    ./modules/bat.nix
    ./modules/zoxide.nix
    ./modules/btop.nix
    ./modules/eza.nix
    ./modules/perf.nix
    ./modules/bolt.nix
    ./modules/chezmoi.nix
    ./modules/gnome.nix
    ./modules/niri.nix
    ./modules/waybar.nix
  ];

  services.flameshot = {
    enable = pkgs.stdenv.isLinux;
    package = pkgs.flameshot.override { enableWlrSupport = pkgs.stdenv.isLinux; };
    settings.General.useGrimAdapter = true;
  };

  programs.home-manager.enable = true;

  targets.genericLinux.enable = pkgs.stdenv.isLinux;

  nixpkgs.config.allowUnfree = true;

}
