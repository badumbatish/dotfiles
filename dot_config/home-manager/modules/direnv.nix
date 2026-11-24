{ ... }:
{
  # Auto-load/unload a directory's .envrc on cd. New or edited .envrc files
  # stay inert until approved with `direnv allow`.
  programs.direnv = {
    enable = true;
    # The zsh hook is installed by hand in modules/zsh.nix, directly after
    # _flake_autoload, so a directory's ~/.config/nix/<name> devshell is always
    # entered before its .envrc is loaded (the .envrc can then rely on the
    # devshell's tools/env, e.g. iree's .envrc + ~/.config/nix/iree).
    enableZshIntegration = false;
  };
}
