{ ... }:
{
  # Auto-load/unload a directory's .envrc on cd. New or edited .envrc files
  # stay inert until approved with `direnv allow`.
  programs.direnv = {
    enable = true;
    # The zsh hook is installed by hand in modules/common/zsh.nix, directly after
    # _flake_autoload, so a directory's ~/.config/nix/<name> devshell is always
    # entered before its .envrc is loaded (the .envrc can then rely on the
    # devshell's tools/env, e.g. iree's .envrc + ~/.config/nix/iree).
    enableZshIntegration = false;
    # orca's agent worktrees: their .envrc is a symlink to the main checkout's
    # (which is reviewed and allowed there), so load it without `direnv allow`.
    # The whitelist matches the symlink's own path, and edits to the main
    # .envrc are picked up without re-allowing.
    # ~/.local/share/orca/wt is where they were before, now a link to
    # ~/Developer/orca, for shells that still stand in it.
    config.whitelist.prefix = [
      "~/Developer/orca"
      "~/.local/share/orca/wt"
    ];
  };
}
