{ config, pkgs, lib, ... }:
{
  home.username = "jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  imports = [
    ./modules/packages.nix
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
  ];

  programs.home-manager.enable = true;

  targets.genericLinux.enable = pkgs.stdenv.isLinux;

}
