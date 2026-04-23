{ pkgs, lib, ... }:
let
  git-bisect-run = pkgs.writeShellApplication {
    name = "git-bisect-run";
    runtimeInputs = [ pkgs.git ];
    text = builtins.readFile ./scripts/git-bisect-run.sh;
  };

in
{
  home.packages = [
    git-bisect-run
  ];

  home.file.".local/bin/tg" = {
    source = ./scripts/tg.sh;
    executable = true;
  };
}
