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

    # A tmux server started from inside `nix develop` (e.g. orca's
    # `npm run dev` in its dev shell) keeps that dev shell's environment as
    # its global one, and every pane opened afterwards inherits it:
    # IN_NIX_SHELL makes _flake_autoload skip the folder's own dev shell
    # (panes ended up in another project's dev shell, no FileCheck), and the old
    # PATH, TMPDIR and build variables leak in too. Such a shell's
    # NIX_BUILD_TOP is the server's; a real `nix develop` always makes a
    # fresh one (and its zsh can have tmux as its parent too, since nix
    # execs, so the parent process tells nothing). Restart as a clean
    # login shell, keeping what orca's login-shell.ts keeps plus the
    # session's own variables (tmux new-session -e). In .zshenv so it runs
    # before .zprofile/.zshrc do any work.
    envExtra = ''
      if [[ -o interactive && -n $IN_NIX_SHELL && -n $TMUX && -n $NIX_BUILD_TOP ]] \
         && [[ "$(tmux show-environment -g NIX_BUILD_TOP 2>/dev/null)" == "NIX_BUILD_TOP=$NIX_BUILD_TOP" ]]; then
        () {
          local -a keep args
          local n line login_shell
          keep=(HOME USER LOGNAME LANG LANGUAGE LC_ALL LC_COLLATE LC_CTYPE
                LC_MESSAGES LC_MONETARY LC_NUMERIC LC_TIME TZ
                TERM TERM_PROGRAM TERM_PROGRAM_VERSION COLORTERM TMUX TMUX_PANE
                DISPLAY WAYLAND_DISPLAY XAUTHORITY DBUS_SESSION_BUS_ADDRESS
                XDG_RUNTIME_DIR XDG_SESSION_ID XDG_SESSION_TYPE
                XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME
                SSH_AUTH_SOCK SSH_AGENT_PID SSH_CONNECTION SSH_CLIENT SSH_TTY)
          # The session's own variables ("-NAME" lines are removals).
          for line in ''${(f)"$(tmux show-environment 2>/dev/null)"}; do
            [[ $line == -* || $line != *=* ]] || keep+=("''${line%%=*}")
          done
          for n in ''${(u)keep}; do
            (( ''${(P)+n} )) && args+=("$n=''${(P)n}")
          done
          # The user database's shell, never $SHELL (a dev shell's bash).
          login_shell=''${$(getent passwd "$USER" 2>/dev/null)##*:}
          [[ -x $login_shell ]] || login_shell=/run/current-system/sw/bin/zsh
          print -P "%F{39}[nix]%f %F{yellow}tmux server env is from a nix shell (''${name:-?}); starting a clean login shell. tmux kill-server fixes it for good.%f" >&2
          exec /usr/bin/env -i "''${args[@]}" SHELL="$login_shell" \
            PATH=/usr/local/bin:/usr/bin:/bin "$login_shell" -l
        }
      fi
    '';

    initContent = lib.mkBefore ''
      zstyle ':fzf-tab:*' fzf-flags --header='ctrl-space: multi-select | enter: accept'

      # ctrl+left / ctrl+right word navigation (kitty/tmux send xterm-style CSI 1;5)
      bindkey "^[[1;5C" forward-word
      bindkey "^[[1;5D" backward-word

      # 10ms wait for multi-char key sequences (default 400ms delays bare ESC)
      KEYTIMEOUT=1

      if [[ $OSTYPE != darwin* ]]; then
        function _detect_wayland() {
          [[ -n ''${WAYLAND_DISPLAY:-} ]] && return 0
          local sock
          for sock in /run/user/$(id -u)/wayland-*(N-=); do
            export WAYLAND_DISPLAY="''${sock:t}"
            return 0
          done
          return 1
        }

        function pbcopy() {
          emulate -L zsh
          local file=$1 data
          if [[ -z $file ]]; then data=$(cat); else data=$(cat "$file"); fi

          if [[ -n ''${SSH_CONNECTION:-} ]]; then
            printf '\e]52;c;%s\a' "$(printf '%s' "$data" | base64)" > /dev/tty
          fi

          if grep -qi microsoft /proc/version 2>/dev/null; then
            printf '%s' "$data" | clip.exe
          elif _detect_wayland && (( $+commands[wl-copy] )); then
            printf '%s' "$data" | wl-copy
          elif (( $+commands[xclip] )); then
            printf '%s' "$data" | xclip -in -selection clipboard
          elif (( $+commands[xsel] )); then
            printf '%s' "$data" | xsel --clipboard --input
          elif [[ $OSTYPE == cygwin* ]]; then
            printf '%s' "$data" > /dev/clipboard
          elif [[ -z ''${SSH_CONNECTION:-} ]]; then
            print "pbcopy: platform $OSTYPE not supported or no clipboard tool found" >&2
            return 1
          fi
        }

        function pbpaste() {
          emulate -L zsh
          if grep -qi microsoft /proc/version 2>/dev/null; then
            powershell.exe -NoProfile Get-Clipboard | sed 's/\r$//' | sed -z '$ s/\n$//'
          elif _detect_wayland && (( $+commands[wl-paste] )); then
            wl-paste
          elif (( $+commands[xclip] )); then
            xclip -out -selection clipboard
          elif (( $+commands[xsel] )); then
            xsel --clipboard --output
          elif [[ $OSTYPE == cygwin* ]]; then
            cat /dev/clipboard
          else
            print "pbpaste: platform $OSTYPE not supported or no clipboard tool found" >&2
            return 1
          fi
        }
      fi

      if [[ $OSTYPE == darwin* && -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi

      if [[ -d "$HOME/go/bin" ]]; then
        export PATH="$HOME/go/bin:$PATH"
      fi

      if [[ -d "$HOME/.local/bin" ]]; then
        export PATH="$HOME/.local/bin:$PATH"
      fi

      if [[ -o interactive ]]; then
        preexec() { print -P "%F{8}[$(date '+%Y-%m-%d %H:%M:%S')]%f"; }

        unset SSH_AUTH_SOCK
        export SSH_ASKPASS=""
        export SSH_ASKPASS_REQUIRE=never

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

        # The _flake_autoload launcher below filters the dev shell's stderr
        # through grep, which leaves the inner shell (and everything it runs,
        # e.g. bazel) with a piped stderr, disabling color/curses output.
        # Once we ARE that inner shell, reattach stderr to the terminal.
        if [[ -n $IN_NIX_SHELL && -t 1 && ! -t 2 ]] && (exec 2>/dev/tty) 2>/dev/null; then
          exec 2>/dev/tty
        fi

        # A devshell's shellHook runs in bash and is gone once `nix develop -c zsh`
        # starts us, so shell functions it defines never reach this shell.
        # Flakes that offer functions (e.g. ~/.config/nix/ccache's use-gcc)
        # export the path of a POSIX-sh file as DEVSHELL_RC; source it here.
        if [[ -n $IN_NIX_SHELL && -n $DEVSHELL_RC && -r $DEVSHELL_RC ]]; then
          source "$DEVSHELL_RC"
        fi

        # Auto-generate a "<name>-shell" alias for every flake in ~/.config/nix/,
        # keeping the hint printed by _flake_autoload below always true.
        for _flake in ~/.config/nix/*/flake.nix(N); do
          alias "''${_flake:h:t}-shell"="nix develop ''${_flake:h}"
        done
        unset _flake

        _flake_autoload() {
          # Guard: if we're already inside a nix develop shell, don't recurse
          [[ -n $IN_NIX_SHELL ]] && return

          # Skip the home-manager config flake — it exports no devShell
          [[ $PWD/ == $HOME/.config/home-manager/* ]] && return

          # If current directory has its own flake, activate it first
          if [[ -f "$PWD/flake.nix" ]]; then
            # Drop the harmless "SQLite database ... is busy (ignored)" noise
            # that nix prints when multiple panes evaluate the flake at once.
            nix develop . -c zsh 2> >(grep -v "SQLite database.*is busy" >&2)
            return
          fi

          # Otherwise, check ~/.config/nix/ for a matching flake
          local flake stem
          for flake in ~/.config/nix/*/flake.nix(N); do
            stem="''${flake:h:t}"
            # match if any path component of $PWD equals $stem
            if [[ ":''${PWD//\//:}:" == *":$stem:"* ]]; then
              print -P "\n%F{39}[nix]%f %F{cyan}flake available:%f nix develop ~/.config/nix/$stem  %F{yellow}(alias: $stem-shell)%f"
              print -P "%F{39}[nix]%f %F{cyan}entering $stem devshell...%f"
              # Drop the harmless "SQLite database ... is busy (ignored)" noise
              # that nix prints when multiple panes evaluate the flake at once.
              nix develop ~/.config/nix/$stem -c zsh 2> >(grep -v "SQLite database.*is busy" >&2)
            fi
          done
        }
        _flake_autoload

        # direnv's hook goes AFTER _flake_autoload on purpose (its own
        # enableZshIntegration is off in modules/common/direnv.nix). _flake_autoload
        # blocks in `nix develop -c zsh`, so the inner devshell zsh is the
        # first shell to install the hook, and its first precmd loads the
        # .envrc on top of the devshell env. Flake first, then .envrc.
        # A devshell zsh started from a shell that already had this directory's
        # .envrc loaded (e.g. typing `zsh` in a checkout) inherits DIRENV_*, so
        # direnv would consider the .envrc loaded and never rerun it in the
        # devshell, skipping whatever it only does there (guarded on the
        # devshell's /usr/bin/just: llvm-test-suite's `just list`, triton's
        # `just setup`). Dropping DIRENV_FILE alone makes direnv reload it:
        # DIRENV_DIFF stays, so the outer load is reverted first.
        if [[ -n $IN_NIX_SHELL && -n $DIRENV_FILE ]]; then
          unset DIRENV_FILE
        fi
        eval "$(${lib.getExe config.programs.direnv.package} hook zsh)"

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
      gs = "git status";
      # --style=plain: no line-number gutter or frame, so mouse-selecting the
      # output copies cleanly. Use `bat` directly for the decorated view.
      cat = "bat --style=plain";
      j = "just";
      nv = "nvim";
      clauded = "claude --dangerously-skip-permissions";
    };

    sessionVariables = {
      MANPAGER = "nvim +Man!";
      EDITOR = "nvim";
      VISUAL = "nvim";
      LANG = "en_US.UTF-8";
      LC_ALL = "en_US.UTF-8";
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
