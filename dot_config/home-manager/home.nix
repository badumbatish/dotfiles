{ config, pkgs, ... }:
{
  home.username = "jjasmine";
  home.homeDirectory = "/Users/jjasmine";
  home.stateVersion = "24.05";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.packages = with pkgs; [
    # Search & navigation
    ripgrep
    fd
    fzf
    atuin       # better ctrl-R

    # CLI enhancements
    bat
    eza         # better ls
    delta       # better git diff
    jq
    htop

    # Dev tools
    chezmoi
    tmux
    neovim
    python3
    uv
    nil          # Nix LSP
    nixpkgs-fmt  # Nix formatter (pairs with nil)
  ];

  programs.home-manager.enable = true;

  programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        ll = "eza -l";
        gs = "git status";
      };

      history = {
        size = 10000;
        path = "${config.xdg.dataHome}/zsh/history";
      };

      oh-my-zsh = {
        enable = true;
        plugins = [ "git" "sudo" "fzf" "z" ];
        theme = "robbyrussell";
      };
    };
}
