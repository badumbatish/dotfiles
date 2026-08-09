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
    clang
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
    sqlite.out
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
    mosh
    perl
    ghc
    cabal-install
    haskell-language-server
    ormolu
    hlint
    openssl
    openssl.dev
    openvpn
    openmpi
    discord
    claude-code
    # bazelisk ships sha256sum/shasum helpers that shadow GNU coreutils in the
    # profile and break tools that parse `sha256sum` output (e.g. blink.cmp)
    (bazelisk.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        rm -f $out/bin/sha256sum $out/bin/shasum
      '';
    }))
    (writeShellScriptBin "og_bazel" ''exec ${lib.getExe bazelisk} "$@"'')
    zip
    unzip
  ] ++ lib.optionals stdenv.isLinux [
    google-chrome
    grim
  ];

  fonts.fontconfig.enable = true;
}
