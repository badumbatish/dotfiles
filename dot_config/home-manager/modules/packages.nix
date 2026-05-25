{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    sd          # better sed
    delta
    jq
    htop
    speedtest-cli
    chezmoi
    neovim
    python314
    python314.pkgs.pexpect
    python314.pkgs.pyyaml
    python314.pkgs.lit
    uv
    redis
    nixd
    nixpkgs-fmt
    clang-tools  # clangd + clang-format + clang-tidy
    lldb
    android-tools
    gh
    hyperfine
    vscode-json-languageserver
    nom
    fastfetch
    hyfetch
    macchina
    ncdu
    pdftk
    unixtools.xxd
    ffmpeg
    protobuf
    grpc
    mold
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
    libxml2.out
    libxml2.dev
    libxml2.bin
    pkg-config
    meson
    ninja
    cloc
    rustc
    cargo
    tree-sitter
    clippy
    rustfmt
    rust-analyzer
    nerd-fonts.cousine
    flock
    just
    nodejs
    openssh
    perl
    openssl
    openssl.dev
    openmpi
    flameshot
  ];

  fonts.fontconfig.enable = true;
}
