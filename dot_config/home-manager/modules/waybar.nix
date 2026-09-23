{ pkgs, lib, ... }:
let
  # U+F2F5, the Nerd Font sign-out arrow. Deliberately not the IEC power glyph
  # (U+F011), which reads as "shut the machine down" rather than "end session".
  # Written as a JSON \u escape so the file stays pure ASCII -- a pasted
  # private-use codepoint is too easy for an editor to silently drop.
  logoutIcon = builtins.fromJSON ''"\uf2f5"'';

  audio-sink-picker = pkgs.writeShellApplication {
    name = "audio-sink-picker";
    runtimeInputs = [ pkgs.pulseaudio pkgs.jq pkgs.fuzzel ];
    text = ''
      mapfile -t sinks < <(pactl --format=json list sinks | jq -r '.[] | [.name, .description] | @tsv')
      default=$(pactl get-default-sink)

      menu=""
      for line in "''${sinks[@]}"; do
        name=''${line%%$'\t'*}
        desc=''${line#*$'\t'}
        marker=" "
        [ "$name" = "$default" ] && marker="*"
        menu+="$marker $desc"$'\n'
      done

      choice=$(printf '%s' "$menu" | fuzzel --dmenu --prompt="Output: ") || exit 0
      choice=''${choice:2}

      for line in "''${sinks[@]}"; do
        desc=''${line#*$'\t'}
        if [ "$desc" = "$choice" ]; then
          pactl set-default-sink "''${line%%$'\t'*}"
          break
        fi
      done
    '';
  };
in
{
  home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ audio-sink-picker ];

  programs.waybar = {
    enable = pkgs.stdenv.hostPlatform.isLinux;

    # Run under systemd (graphical-session.target) instead of niri
    # spawn-at-startup, so switches and crashes restart the bar.
    systemd.enable = pkgs.stdenv.hostPlatform.isLinux;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 32;
      spacing = 8;

      modules-left = [ "niri/workspaces" "niri/window" ];
      modules-center = [ "clock" ];
      modules-right = [ "pulseaudio" "cpu" "memory" "network" "tray" "custom/logout" ];

      "niri/workspaces" = {
        format = "{index}";
      };

      "niri/window" = {
        max-length = 60;
        separate-outputs = true;
      };

      clock = {
        format = "{:%a %b %d}";
        tooltip-format = "<tt>{calendar}</tt>";
      };

      pulseaudio = {
        format = "VOL {volume}%";
        format-muted = "MUTED";
        on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        on-click-right = "audio-sink-picker";
        tooltip-format = "{desc}";
        scroll-step = 5;
      };

      cpu = {
        format = "CPU {usage}%";
        interval = 3;
      };

      memory = {
        format = "MEM {percentage}%";
        interval = 3;
      };

      network = {
        format-ethernet = "ETH {bandwidthDownBytes}";
        format-wifi = "WIFI {essid} {signalStrength}%";
        format-disconnected = "NO NET";
        interval = 3;
        tooltip-format = "{ifname}: {ipaddr}";
      };

      tray = {
        icon-size = 16;
        spacing = 8;
      };

      # Same action as the Mod+Shift+E bind. niri draws its own
      # "press Enter to confirm" overlay, so a stray click is recoverable.
      "custom/logout" = {
        format = logoutIcon;
        tooltip = true;
        tooltip-format = "Log out of niri";
        on-click = "niri msg action quit";
      };
    };

    style = ''
      * {
        font-family: "Cousine Nerd Font Mono", monospace;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background: rgba(26, 26, 26, 0.85);
        color: #e0e0e0;
        border-bottom: 2px solid rgba(51, 204, 255, 0.4);
      }

      #workspaces button {
        padding: 0 8px;
        margin: 4px 2px;
        border-radius: 8px;
        color: #808080;
        background: transparent;
        border: none;
      }

      #workspaces button.active {
        color: #1a1a1a;
        background: linear-gradient(45deg, #33ccff, #00ff99);
        font-weight: bold;
      }

      #workspaces button:hover {
        color: #e0e0e0;
        background: rgba(255, 255, 255, 0.1);
      }

      #window {
        margin-left: 8px;
        color: #b0b0b0;
      }

      #clock {
        font-weight: bold;
        color: #33ccff;
      }

      #pulseaudio, #cpu, #memory, #network, #tray, #custom-logout {
        padding: 0 10px;
        margin: 4px 0;
        color: #c0c0c0;
      }

      #custom-logout {
        margin-right: 4px;
        padding: 0 12px;
        border-radius: 8px;
        font-size: 15px;
      }

      #custom-logout:hover {
        color: #1a1a1a;
        background: #ff5555;
      }

      #pulseaudio.muted {
        color: #ff5555;
      }

      #network.disconnected {
        color: #ff5555;
      }
    '';
  };
}
