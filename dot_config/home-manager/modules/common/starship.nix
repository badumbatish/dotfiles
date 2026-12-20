{ ... }:
{
  programs.starship = {
    enable = true;
    # zsh/bash integration auto-enables when those shells are on.
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[✗](bold red)";
      };
      git_status.disabled = true;
    };
  };
}
