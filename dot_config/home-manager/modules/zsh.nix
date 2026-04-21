{ config, pkgs, lib, ... }:
{

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    plugins = [
    ];

    initContent = lib.mkBefore ''
      zstyle ':fzf-tab:*' fzf-flags --header='ctrl-space: multi-select | enter: accept'

      if [[ -d "$HOME/go/bin" ]]; then
        export PATH="$HOME/go/bin:$PATH"
      fi

      if [[ -o interactive ]]; then

        unset SSH_AUTH_SOCK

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
          local flake stem
          for flake in ~/.config/nix/*/flake.nix(N); do
            stem="''${flake:h:t}"
            # match if any path component of $PWD equals $stem
            if [[ ":''${PWD//\//:}:" == *":$stem:"* ]]; then
              print -P "\n%F{39}[nix]%f %F{cyan}flake available:%f nix develop ~/.config/nix/$stem  %F{yellow}(alias: $stem-shell)%f"
              print -P "%F{39}[nix]%f %F{cyan}entering $stem devshell...%f"
              # Drop the harmless "SQLite database ... is busy (ignored)" noise
              # that nix prints when multiple panes evaluate the flake at once.
              exec nix develop ~/.config/nix/$stem -c zsh 2> >(grep -v "SQLite database.*is busy" >&2)
            fi
          done
        }
        _flake_autoload

        # Atuin's init exports ATUIN_TMUX_POPUP=false; flip it after init via one-shot precmd.
        if [[ -n $TMUX ]]; then
          _atuin_popup_enable() {
            export ATUIN_TMUX_POPUP=true
            add-zsh-hook -d precmd _atuin_popup_enable
          }
          add-zsh-hook precmd _atuin_popup_enable
        fi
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
      ];
      theme = "robbyrussell";
    };
  };
}
