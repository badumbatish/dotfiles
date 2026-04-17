{ pkgs, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    sd          # better sed
    atuin
    bat
    eza
    delta
    jq
    htop
    chezmoi
    tmux
    neovim
    python3
    uv
    nil
    nixpkgs-fmt
    clang-tools  # clangd + clang-format + clang-tidy
  ];
}
