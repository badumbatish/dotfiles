{ pkgs, lib, config, ... }:
# The one clangd used everywhere: ~/.local/bin/clangd.
#
# Why a fixed path instead of "clangd from PATH": every dev shell in
# ~/.config/nix puts *some* clangd on PATH ahead of ~/.nix-profile/bin --
# llvm.stdenv (iree) adds the unwrapped clang package's bin/, FHS shells
# (gcc, gccrs) bring their own clang-tools, an LLVM-13 shell (ccache) would
# bring 2021's clangd. Whichever won depended on the shell. Now:
#   - nvim runs this path directly (~/.config/nvim/lua/meta_configs.lua),
#     so the shell it was launched from does not matter;
#   - zsh prepends ~/.local/bin to PATH in every shell, including the inner
#     zsh of `nix develop` and FHS envs (modules/common/zsh.nix), so terminal
#     `clangd --check` runs the same binary as the editor.
# Dev shells therefore must not try to provide clangd themselves.
#
# --query-driver: compile_commands.json names the project's own compiler
# (nix cc-wrapper, FHS /usr/bin/gcc, ...), which knows its libc/libstdc++
# include paths. clangd asks that compiler instead of guessing, so the right
# headers are used no matter which nixpkgs pin or gcc a shell uses. Passing it
# also makes nixpkgs' clangd wrapper skip injecting *this* profile's headers
# via CPLUS_INCLUDE_PATH, which would be wrong for e.g. gcc11 or FHS shells.
# Files without a compile database still work (fallback `clang` resolves to a
# nix wrapper, which matches).
let
  queryDrivers = lib.concatStringsSep "," [
    "/nix/store/*/bin/clang*"
    "/nix/store/*/bin/gcc*"
    "/nix/store/*/bin/g++*"
    "/nix/store/*/bin/cc"
    "/nix/store/*/bin/c++"
    "${config.home.profileDirectory}/bin/*"
    # Inside buildFHSEnv shells (gcc, gccrs, llvm-project, work).
    "/usr/bin/*"
  ];

  clangd = pkgs.writeShellScriptBin "clangd" ''
    exec ${pkgs.clang-tools}/bin/clangd --query-driver=${lib.escapeShellArg queryDrivers} "$@"
  '';
in
{
  home.file.".local/bin/clangd".source = "${clangd}/bin/clangd";
}
