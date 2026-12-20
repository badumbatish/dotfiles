# The module files in `dir`: every regular *.nix file except default.nix.
# Prefix a file with _ to keep it out (scratch/WIP files). Subdirectories
# (git-hooks, scripts, ...) are assets referenced by the modules.
dir:
let
  entries = builtins.readDir dir;
  isModule =
    name:
    entries.${name} == "regular"
    && builtins.match "[^_].*\\.nix" name != null
    && name != "default.nix";
in
map (name: dir + "/${name}") (builtins.filter isModule (builtins.attrNames entries))
