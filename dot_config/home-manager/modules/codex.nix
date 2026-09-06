{ pkgs, lib, ... }:
let
  # OpenAI's terminal agent (the `codex` binary). GPT-6 Astra needs Codex
  # >= 0.153.1; nixpkgs (nixos-unstable) is still on 0.151.0 and, while
  # nixos-unstable-small / master already carry 0.153.4, Hydra has no cached
  # build of it, so `pkgs.codex` from there would mean a full from-source Rust
  # build (V8 bindings and all) on every nixpkgs bump.
  #
  # Instead this pins OpenAI's own release tarball. Linux builds are static
  # musl binaries and run on NixOS unpatched. Each tarball bundles `codex`, its
  # `codex-code-mode-host` V8 companion, a `rg`, and on Linux `bwrap` + `zsh`,
  # in a layout the binary discovers through the sibling codex-package.json,
  # so the tree is installed as-is rather than cherry-picking bin/.
  #
  # To bump: change `version`, then refresh every hash with
  #   nix hash convert --hash-algo sha256 --to sri "$(nix-prefetch-url \
  #     https://github.com/openai/codex/releases/download/rust-v<ver>/codex-package-<target>.tar.gz)"
  # Drop this whole derivation in favour of `pkgs.codex` once nixos-unstable
  # ships >= 0.153.1.
  version = "0.153.4";

  release = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-qCIYfhokIMYcWSZyG/vYeHAe2VVHybsNTeRJiha6GCE=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-/DlcsEOhCTqw2zT0Sroxmb+qnOZAzZvn/ViPRLDaZKQ=";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      hash = "sha256-NUONofv3ptt92zvOyERI+mAVuhiEYUcql9nR2n2cQ1M=";
    };
    x86_64-darwin = {
      target = "x86_64-apple-darwin";
      hash = "sha256-PuY41xVchW7zHz9Khcshld4ZOZYtOSTJNbJPBRRWSj0=";
    };
  };

  system = pkgs.stdenv.hostPlatform.system;
  asset =
    release.${system} or (throw "codex: no prebuilt OpenAI release for ${system}");

  codex = pkgs.stdenvNoCC.mkDerivation {
    pname = "codex";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-package-${asset.target}.tar.gz";
      inherit (asset) hash;
    };

    # The tarball has several top-level entries, so stdenv can't guess a root.
    sourceRoot = ".";

    nativeBuildInputs = [ pkgs.installShellFiles ];

    dontConfigure = true;
    dontBuild = true;
    # Prebuilt, signed upstream binaries: leave them byte-for-byte alone.
    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r bin codex-* "$out"/
      runHook postInstall
    '';

    # Same completions nixpkgs' codex derivation installs.
    postInstall = ''
      installShellCompletion --cmd codex \
        --bash <("$out"/bin/codex completion bash) \
        --fish <("$out"/bin/codex completion fish) \
        --zsh <("$out"/bin/codex completion zsh)
    '';

    meta = {
      description = "Lightweight coding agent that runs in your terminal";
      homepage = "https://github.com/openai/codex";
      changelog = "https://raw.githubusercontent.com/openai/codex/refs/tags/rust-v${version}/CHANGELOG.md";
      license = lib.licenses.asl20;
      mainProgram = "codex";
      platforms = builtins.attrNames release;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };
in
{
  programs.codex = {
    enable = true;
    package = codex;

    # `settings` is deliberately left empty: home-manager would turn
    # ~/.codex/config.toml into a read-only store symlink, and codex itself
    # writes to that file (trusting a project, `/model`, login state).
    # Profiles land in their own ~/.codex/<name>.config.toml, which is fine.
    #
    # `codex -p astra` (or `codex --profile astra`). Astra is not forced as the
    # global default because access is still a staged rollout on OpenAI's side;
    # a default model the account can't see would break every plain `codex`.
    profiles.astra = {
      model = "gpt-6-astra";
      model_provider = "openai";
      model_reasoning_effort = "xhigh";
    };
  };
}
