{ pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    # Absolute path: $SHELL is expanded from whatever env started the
    # tmux server (e.g. a nix-shell, where it is bash).
    shell = "${pkgs.zsh}/bin/zsh";

    terminal = "tmux-256color";
    historyLimit = 50000;
    mouse = true;
    escapeTime = 10;
    keyMode = "vi";
    focusEvents = true;

    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
    ];

    extraConfig = ''
      set -g set-clipboard on
      set -g allow-passthrough on
      set -g renumber-windows on
      set -g pane-border-lines "double"
      # tmux 3.8 gives popups (atuin, sesh) a grey theme by default; keep the
      # terminal's own colours, as 3.7 did.
      set -g popup-style default
      set -g popup-border-style default
      # True-color passthrough (kitty reports TERM=xterm-kitty)
      set -ag terminal-overrides ",xterm-kitty:RGB"
      set -ag terminal-overrides ",xterm-256color:RGB"

      # Mouse wheel into copy-mode
      bind -n WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
      bind -n WheelDownPane select-pane -t= \; send-keys -M

      # Session management
      bind-key k kill-session
      unbind m
      # Pass the client in: inside a popup tmux can't tell sesh which client
      # opened it (display-popup doesn't expand #{} itself, run-shell does)
      bind-key 'm' run-shell "tmux display-popup -c '#{client_name}' -E \"SESH_CLIENT='#{client_name}' sesh\""
      # prefix s / kitty alt+s: back to the previous session. History is
      # written by sesh and by this script only (see session-history.sh).
      bind-key 's' run-shell "~/.config/tmux/session-history.sh back '#{client_name}'"

      # Status bar
      # tmux 3.8 defaults to themegreen, a dark seagreen on light terminals; keep
      # the terminal's own green, as 3.7 did.
      set -g status-style bg=green,fg=black
      set -g status-left-length 40
      set -g status-left '#[bold] [#S] #[default]  '
    '';
  };
}
