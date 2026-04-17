{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    sd          # better sed
    bat
    eza
    delta
    jq
    htop
    chezmoi
    neovim
    python314
    uv
    bazel_9
    bazelisk
    redis
    nil
    nixpkgs-fmt
    clang-tools  # clangd + clang-format + clang-tidy
    lldb
    android-tools
    gh
    hyperfine
    vscode-json-languageserver
    git
    gnumake
    cmake
    cmake-language-server
    (lib.lowPrio starpls)
    autoconf
    automake
    ccache
    sccache
    doxygen
    sqlite
    zlib
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
  ];
}
