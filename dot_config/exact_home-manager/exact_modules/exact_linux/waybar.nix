{ config, pkgs, lib, ... }:
let
  # Ayu Light, from modules/linux/stylix.nix.
  c = config.lib.stylix.colors.withHashtag;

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
  home.packages = [ audio-sink-picker ];

  programs.waybar = {
    enable = true;

    # Run under systemd (graphical-session.target) instead of niri
    # spawn-at-startup, so switches and crashes restart the bar.
    systemd.enable = true;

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
        background: alpha(${c.base00}, 0.92);
        color: ${c.base05};
        border-bottom: 2px solid alpha(${c.base09}, 0.5);
      }

      #workspaces button {
        padding: 0 8px;
        margin: 4px 2px;
        border-radius: 8px;
        color: ${c.base04};
        background: transparent;
        border: none;
      }

      #workspaces button.active {
        color: ${c.base07};
        background: linear-gradient(45deg, ${c.base09}, ${c.base0A});
        font-weight: bold;
      }

      #workspaces button:hover {
        color: ${c.base06};
        background: ${c.base01};
      }

      #window {
        margin-left: 8px;
        color: ${c.base05};
      }

      #clock {
        font-weight: bold;
        color: ${c.base09};
      }

      #pulseaudio, #cpu, #memory, #network, #tray, #custom-logout {
        padding: 0 10px;
        margin: 4px 0;
        color: ${c.base05};
      }

      #custom-logout {
        margin-right: 4px;
        padding: 0 12px;
        border-radius: 8px;
        font-size: 15px;
      }

      #custom-logout:hover {
        color: ${c.base00};
        background: ${c.base08};
      }

      #pulseaudio.muted {
        color: ${c.base08};
      }

      #network.disconnected {
        color: ${c.base08};
      }
    '';
  };
}
