{ config, pkgs, ... }:
{

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];

    initContent = ''
      zstyle ':fzf-tab:*' fzf-flags --header='ctrl-space: multi-select | enter: accept'

      if [[ -o interactive ]]; then
        _auto_venv() {
          if [[ -z "$VIRTUAL_ENV" && -f "$PWD/.venv/bin/activate" ]]; then
            source "$PWD/.venv/bin/activate"
          fi
        }
        # autoload: lazy-load the add-zsh-hook helper from $fpath (-U = no alias expansion)
        autoload -U add-zsh-hook
        # register _auto_venv to fire on every chpwd (cd/pushd/popd)
        add-zsh-hook chpwd _auto_venv
        # run once for the initial $PWD at shell start
        _auto_venv

        _flake_autoload() {
          local flake stem cache
          for flake in ~/.config/nix/*/flake.nix(N); do
            stem="''${flake:h:t}"
            # match if any path component of $PWD equals $stem
            if [[ ":''${PWD//\//:}:" == *":$stem:"* ]]; then
              print -P "%F{39}[nix]%f %F{cyan}flake available:%f nix develop ~/.config/nix/$stem  %F{yellow}(alias: $stem-shell)%f"
              cache="$HOME/.cache/nix-dev-env-$stem"
              if [[ ! -f $cache || ~/.config/nix/$stem/flake.lock -nt $cache ]]; then
                print -P "%F{39}[nix]%f building $stem devshell env..."
                mkdir -p "$HOME/.cache"
                nix print-dev-env ~/.config/nix/$stem > $cache 2>/dev/null || { rm -f $cache; continue; }
              fi
              eval "$(<$cache)"
              print -P "%F{39}[nix]%f %F{green}loaded:%f $stem devshell"
            fi
          done
        }
        _flake_autoload
      fi
    '';

    shellAliases = {
      ll = "eza -l";
      gs = "git status";
      cat = "bat";
      xla-shell = "nix develop ~/.config/nix/xla";
    };

    sessionVariables = {
      MANPAGER = "nvim +Man!";
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    history = {
      size = 10000;
      path = "${config.xdg.dataHome}/zsh/history";
    };

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "sudo"
        "fzf"
        "z"
      ];
      theme = "robbyrussell";
    };
  };
}
