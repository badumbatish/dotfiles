# JetBrains' official Kotlin language server (https://github.com/Kotlin/kotlin-lsp).
#
# Not in nixpkgs, so this repackages the standalone distribution from the
# JetBrains CDN. Download links and checksums for each release are listed in
# https://github.com/Kotlin/kotlin-lsp/blob/main/RELEASES.md; the GitHub
# release page itself carries no assets. To bump: change `version`, then
# refresh each hash from `<url>.sha256` (they are plain hex there —
# `nix hash convert --hash-algo sha256 --to sri <hex>` gives the SRI form).
#
# The archive bundles its own JetBrains Runtime plus a native launcher, both
# linked against /lib64/ld-linux, so on Linux autoPatchelfHook rewrites them
# to the Nix glibc instead of relying on nix-ld. The macOS archive is a zip
# with a `.sit` extension and the same directory layout.
#
# The server never writes into its install directory (caches go to
# `--system-path`, or a fresh /tmp/idea-system* when that flag is absent), so
# a read-only store path is fine.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  unzip,
  alsa-lib,
  freetype,
  libxkbcommon,
  wayland,
  xorg,
  zlib,
}:
let
  version = "263.4702.0";
  base = "https://download.jetbrains.com/language-server/kotlin-server/${version}";

  sources = {
    x86_64-linux = {
      url = "${base}/kotlin-server-${version}.tar.gz";
      hash = "sha256-HhHS5f77+eohWtjda+lfIiKJfNCG6Mt6ZhpSCEpZBAU=";
    };
    aarch64-linux = {
      url = "${base}/kotlin-server-${version}-aarch64.tar.gz";
      hash = "sha256-7HyyVKZmKgf/+fEOQ2Uiavq2xAAI+Kl0wQrF54XWUQ8=";
    };
    x86_64-darwin = {
      url = "${base}/kotlin-server-${version}.sit";
      hash = "sha256-YqtzWUexyFW1BfZPXbj71/8LUqNasYl5OMbb/HskyKM=";
    };
    aarch64-darwin = {
      url = "${base}/kotlin-server-${version}-aarch64.sit";
      hash = "sha256-ldo/xtO5CSx2FjRQRKBe24XlQI3GSNCB5OQzWVyJK+w=";
    };
  };

  system = stdenv.hostPlatform.system;
  source = sources.${system} or (throw "kotlin-lsp: no release for ${system}");
  isDarwin = stdenv.hostPlatform.isDarwin;
in
stdenv.mkDerivation {
  pname = "kotlin-lsp";
  inherit version;

  src = fetchurl {
    inherit (source) url hash;
    # The macOS archive is a zip; give it a name the stdenv unpacker recognises.
    name = "kotlin-server-${version}${if isDarwin then ".zip" else ".tar.gz"}";
  };

  nativeBuildInputs = lib.optionals isDarwin [ unzip ] ++ lib.optionals (!isDarwin) [ autoPatchelfHook ];

  # Runtime libraries the bundled JBR's .so files declare as NEEDED. Only
  # libjli/libz/libgcc_s matter for the headless server; the X11, Wayland,
  # ALSA and FreeType ones back optional AWT/sound modules that are never
  # loaded here, but are provided so autoPatchelf has nothing to complain about.
  buildInputs = lib.optionals (!isDarwin) [
    stdenv.cc.cc.lib
    zlib
    freetype
    alsa-lib
    libxkbcommon
    wayland
    xorg.libX11
    xorg.libXext
    xorg.libXi
    xorg.libXrender
    xorg.libXtst
  ];

  # 1.2 GB of jars plus a JBR whose binaries are already release builds:
  # stripping would take a while and gain nothing.
  dontStrip = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec $out/bin
    cp -r . $out/libexec/kotlin-lsp
    # kotlin-lsp.sh is a deprecated wrapper that only warns and execs the
    # launcher, so point straight at the launcher. The launcher resolves its
    # own location through the symlink and finds product-info.json from there.
    ln -s $out/libexec/kotlin-lsp/bin/intellij-server $out/bin/kotlin-lsp
    # Name nvim-lspconfig's upstream kotlin_lsp config uses.
    ln -s $out/libexec/kotlin-lsp/bin/intellij-server $out/bin/intellij-server

    runHook postInstall
  '';

  meta = {
    description = "Official JetBrains language server for Kotlin, based on IntelliJ IDEA";
    homepage = "https://github.com/Kotlin/kotlin-lsp";
    changelog = "https://github.com/Kotlin/kotlin-lsp/blob/main/RELEASES.md";
    # Upstream LICENSE.txt is Apache 2.0; the bundled JetBrains Runtime is GPL-2.0 with Classpath exception.
    license = with lib.licenses; [ asl20 gpl2Classpath ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "kotlin-lsp";
  };
}
