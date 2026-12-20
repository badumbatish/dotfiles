# Command-line essentials installed on every machine (Linux and the MacBook).
# Dev toolchains, language servers and Linux-only apps live in
# ../linux/packages.nix, since dev work only happens on Linux.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    sd          # better sed
    delta
    jq
    htop
    tree
    ncdu
    unixtools.xxd
    zip
    unzip
    chezmoi
    neovim
    git
    gh
    openssh
    mosh
    nerd-fonts.cousine
    # discord: installed by nixcord, see discord.nix
    claude-code
  ];

  fonts.fontconfig.enable = true;
}
