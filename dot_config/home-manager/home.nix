{ config, pkgs, lib, ... }:
{
  home.username = "jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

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
  ];

  services.flameshot.enable = pkgs.stdenv.isLinux;

  programs.home-manager.enable = true;

  targets.genericLinux.enable = pkgs.stdenv.isLinux;

  nixpkgs.config.allowUnfree = true;

}
