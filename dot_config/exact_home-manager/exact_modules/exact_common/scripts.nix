{ pkgs, lib, ... }:
let
  git-bisect-run = pkgs.writeShellApplication {
    name = "git-bisect-run";
    runtimeInputs = [ pkgs.git ];
    text = builtins.readFile ./scripts/git-bisect-run.sh;
  };

  # Backs the `git p` alias (modules/common/git.nix).
  git-p = pkgs.writeShellApplication {
    name = "git-p";
    runtimeInputs = [ pkgs.git pkgs.fzf pkgs.gawk pkgs.gnused ];
    text = builtins.readFile ./scripts/git-p.sh;
  };

in
{
  home.packages = [
    git-bisect-run
    git-p
  ];

  home.file.".local/bin/tg" = {
    source = ./scripts/tg.sh;
    executable = true;
  };
}
