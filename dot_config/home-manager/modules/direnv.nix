{ ... }:
{
  # Auto-load/unload a directory's .envrc on cd. New or edited .envrc files
  # stay inert until approved with `direnv allow`.
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };
}
