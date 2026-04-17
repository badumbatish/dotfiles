{ config, pkgs, ... }:
{
  home.username = "jjasmine";
  home.homeDirectory = "/Users/jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  imports = [
    ./modules/packages.nix
    ./modules/zsh.nix
    ./modules/starship.nix
  ];

  programs.home-manager.enable = true;

}
