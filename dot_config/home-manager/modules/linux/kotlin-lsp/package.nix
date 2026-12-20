# JetBrains' official Kotlin language server (https://github.com/Kotlin/kotlin-lsp).
#
# Not in nixpkgs, so this repackages the standalone distribution from the
# JetBrains CDN. The GitHub release page itself carries no assets.
#
# These are EAP builds and refuse to start 30 days after they were built
# ("This build of kotlin-server has expired"), so this needs bumping about
# monthly. RELEASES.md and the GitHub releases lag weeks behind the CDN; the
# freshest build number is the one the VS Code extension downloads, visible
# in its package.json / extension.js:
#   https://open-vsx.org/api/JetBrains/kotlin-server/linux-x64/latest
# (the "version" string of the form 271.2085.0 inside the .vsix).
# To bump: change `version`, then refresh each hash from `<url>.sha256`
# (plain hex there — `nix hash convert --hash-algo sha256 --to sri <hex>`
# gives the SRI form).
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
  libx11,
  libxext,
  libxi,
  libxrender,
  libxtst,
  zlib,
}:
let
  version = "271.2085.0";
  base = "https://download.jetbrains.com/language-server/kotlin-server/${version}";

  sources = {
    x86_64-linux = {
      url = "${base}/kotlin-server-${version}.tar.gz";
      hash = "sha256-45jnmQJ/QXSeoz+qV0cDB9E9QPkQlhhYx+MK29d4rgg=";
    };
    aarch64-linux = {
      url = "${base}/kotlin-server-${version}-aarch64.tar.gz";
      hash = "sha256-h3ruYSoX2rSBREZigqZBTsWKtCihC5fH4T7dm2s9yW4=";
    };
    x86_64-darwin = {
      url = "${base}/kotlin-server-${version}.sit";
      hash = "sha256-aEV6sYJTMePqyFGRt8MnN8vYmThn9anFDf4BLFUJ6Pc=";
    };
    aarch64-darwin = {
      url = "${base}/kotlin-server-${version}-aarch64.sit";
      hash = "sha256-LSI4j1i+b036eo8YweIxhxFk3KzBbkB1WQKdcjKBa0o=";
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
    libx11
    libxext
    libxi
    libxrender
    libxtst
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
