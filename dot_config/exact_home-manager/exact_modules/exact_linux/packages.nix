# Dev toolchains, language servers and apps for the Linux machine only. The
# everyday CLI set shared with the MacBook is in ../common/packages.nix.
{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    speedtest-cli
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
    glab        # GitLab CLI: orca reads MRs through it
    hyperfine
    vscode-json-languageserver
    nom
    fastfetch
    hyfetch
    macchina
    pdftk
    ffmpeg
    protobuf
    grpc
    mold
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
    flock
    just
    nodejs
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
    zotero       # paper reader / reference manager
    # Google Antigravity's terminal agent. Ships the `agy` binary, not
    # `antigravity` -- that name belongs to the Electron IDE packages
    # (antigravity / antigravity-ide / *-fhs), which this is independent of.
    # Unfree; allowed by `nixpkgs.config.allowUnfree` in home.nix.
    antigravity-cli
    # bazelisk ships sha256sum/shasum helpers that shadow GNU coreutils in the
    # profile and break tools that parse `sha256sum` output (e.g. blink.cmp)
    #
    # `bazel` is a relative symlink to the same binary, not a wrapper script:
    # bazelisk only ever reads os.Args[1:], so argv[0] does not change its
    # behaviour and the two names are literally interchangeable. This also
    # reaches tools that exec `bazel` directly, and replaces the per-project
    # shim that dev-shell flakes in ~/.config/nix used to put in their FHS env.
    (bazelisk.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        rm -f $out/bin/sha256sum $out/bin/shasum
        ln -s bazelisk $out/bin/bazel
      '';
    }))
    (writeShellScriptBin "og_bazel" ''exec ${lib.getExe bazelisk} "$@"'')
    google-chrome
    grim
  ];

  # Zotero 10 bundles its own Firefox ESR 140 runtime, which went EOL on
  # 2026-10-13 and is marked insecure in nixpkgs. Pinned to the exact version
  # so this stops applying (and the build fails loudly) once Zotero moves to a
  # newer ESR -- remove it then.
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];
}
