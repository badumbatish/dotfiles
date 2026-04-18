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
          # Guard: if we're already inside a nix develop shell, don't recurse
          [[ -n $IN_NIX_SHELL ]] && return
          local flake stem lockfile
          for flake in ~/.config/nix/*/flake.nix(N); do
            stem="''${flake:h:t}"
            # match if any path component of $PWD equals $stem
            if [[ ":''${PWD//\//:}:" == *":$stem:"* ]]; then
              print -P "\n%F{39}[nix]%f %F{cyan}flake available:%f nix develop ~/.config/nix/$stem  %F{yellow}(alias: $stem-shell)%f"
              print -P "%F{39}[nix]%f %F{cyan}entering $stem devshell...%f"
              lockfile="''${XDG_CACHE_HOME:-$HOME/.cache}/flake-env.lock"
              mkdir -p -- "''${lockfile:h}"
              # Serialize only the eval/cache-warm phase; lock auto-releases when flock's child exits
              flock "$lockfile" nix develop ~/.config/nix/$stem -c true >/dev/null 2>&1
              exec nix develop ~/.config/nix/$stem -c zsh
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
