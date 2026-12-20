{ ... }:
# TODO(nixos): drop the non-nixos-gpu-setup workaround once migrated.
# On NixOS, enable `hardware.graphics.enable = true` at the system level
# and kitty will pick up GPU drivers natively — no shim needed.
{
  programs.kitty = {
    enable = true;

    font = {
      name = "Cousine Nerd Font Mono";
      size = 12;
    };

    themeFile = "ayu_light";

    settings = {
      shell = "zsh";
      editor = "nvim";

      scrollback_pager_history_size = 500;
      scrollback_lines = 50000;

      # Minimize keyboard-to-screen delay
      input_delay = 0;
      repaint_delay = 2;
      sync_to_monitor = "no";
      wayland_enable_ime = "no";

      # Cursor animation
      cursor_trail = 1;
      cursor_trail_decay = "0.1 0.2";
    };

    keybindings = {
      "cmd+m" = "combine : send_key ctrl+u : send_text all sesh\\r";
      "cmd+l" = "combine : send_key ctrl+u : send_text all cdi\\r";
      "cmd+d" = "send_key ctrl+b send_key d";
      "cmd+n" = "send_key ctrl+b send_key n";
      "cmd+s" = "send_key ctrl+b send_key s";
      "cmd+p" = "send_key ctrl+b send_key p";

      "alt+m" = "combine : send_key ctrl+u : send_text all sesh\\r";
      "alt+l" = "combine : send_key ctrl+u : send_text all cdi\\r";
      "alt+d" = "send_key ctrl+b send_key d";
      "alt+n" = "send_key ctrl+b send_key n";
      "alt+s" = "send_key ctrl+b send_key s";
      "alt+p" = "send_key ctrl+b send_key p";
      "alt+e" = "send_key esc";
      "alt+o" = "send_key backspace";
      "alt+u" = "send_key up";
      "alt+i" = "send_key enter";
      "alt+y" = "send_key enter";
    };

    extraConfig = ''
      # Drop Claude Code's desktop notifications (OSC 99) without touching
      # other apps' notifications.
      filter_notification title:"^Claude Code"
      symbol_map U+e000-U+e00a,U+e0a0-U+e0a2,U+e0a3,U+e0b0-U+e0b3,U+e0b4-U+e0c8,U+e0ca,U+e0cc-U+e0d7,U+e200-U+e2a9,U+e300-U+e3e3,U+e5fa-U+e6b7,U+e700-U+e8ef,U+ea60-U+ec1e,U+ed00-U+efce,U+f000-U+f2ff,U+f300-U+f381,U+f400-U+f533,U+f0001-U+f1af0 Symbols Nerd Font Mono
    '';
  };
}
