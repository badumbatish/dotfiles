# Linux-only modules: dev toolchains, language servers, profilers and the
# niri desktop. Dev work only happens on Linux, so the MacBook skips all of
# this (flake.nix imports this directory for jjasmine-linux only).
{
  imports = import ../import-dir.nix ./.;
}
