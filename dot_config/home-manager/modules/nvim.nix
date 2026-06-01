
{ pkgs, lib, ... }:
{
  programs.neovim = {
    # If you already enable Neovim in another module, delete this line —
    # the module system will merge the `plugins` list below into your
    # existing config. Keep it if this is the only place Neovim is set up.
    # enable = true;

    plugins = [
      {
        plugin = pkgs.vimPlugins.sqlite-lua;
        # The store path is interpolated at build time, so it always matches
        # the sqlite you actually installed and never goes stale.
        config = "let g:sqlite_clib_path = '${pkgs.sqlite.out}/lib/libsqlite3${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}'";
      }
    ];
  };
}

