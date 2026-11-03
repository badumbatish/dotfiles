{ pkgs, ... }:
{
  # JetBrains kotlin-lsp, used by nvim's lua/lsp/kotlin_lsp.lua. See
  # kotlin-lsp/package.nix for why it is packaged here instead of from nixpkgs.
  home.packages = [
    (pkgs.callPackage ./kotlin-lsp/package.nix { })
  ];
}
