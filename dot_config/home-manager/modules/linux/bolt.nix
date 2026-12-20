{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # LLVM BOLT — post-link binary optimizer
    llvmPackages.bolt

    # Cargo subcommand for PGO + BOLT workflows on Rust binaries
    cargo-pgo
  ];
}
