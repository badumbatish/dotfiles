{ config, ... }:
let
  # Ayu Light, from modules/linux/stylix.nix.
  c = config.lib.stylix.colors.withHashtag;
in
{
  programs.fuzzel.enable = true;
  services.mako.enable = true;

  # No `useGrimAdapter`: that key came from a nixpkgs-only grim patch that is
  # gone as of flameshot 14. Flameshot 14 rejects unrecognized keys outright
  # ("Unrecognized setting"), so leaving it in makes every `flameshot gui`
  # bail out at startup. `enableWlrSupport` already defaults to true on Linux.
  services.flameshot.enable = true;

  # Electron/Chromium apps (Discord, ...) run as native Wayland clients.
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  # niri does not mkdir -p its `screenshot-path`. If the directory is missing
  # the save fails with ENOENT *and* niri never answers the
  # org.gnome.Shell.Screenshot D-Bus call, which hangs every portal client
  # (flameshot, browsers) forever. Keep the directory alive declaratively.
  home.file."Pictures/Screenshots/.keep".text = "";

  xdg.configFile."niri/config.kdl" = {
    text = ''
      input {
          mod-key "Alt"
          keyboard {
              repeat-delay 300
              repeat-rate 50
              xkb {
                  layout "us"
              }
          }
          touchpad {
              tap
          }
      }

      layout {
          gaps 10
          default-column-width { proportion 1.0; }
          preset-column-widths {
              proportion 0.33333
              proportion 0.5
              proportion 0.66667
              proportion 1.0
          }
          // A thin muted ring: marks the focused window without drawing an
          // accent-coloured frame around it. Unfocused windows get none.
          focus-ring {
              width 1
              active-color "${c.base03}"
              inactive-color "transparent"
          }
          // Light theme: a soft, low-alpha shadow instead of a near-black one.
          shadow {
              on
              softness 20
              spread 2
              color "#00000030"
          }
      }

      // Moving focus between columns/windows and switching workspaces is
      // animated with critically damped springs (damping-ratio 1.0, so no
      // overshoot). niri's defaults are stiffness 800 (view/window movement)
      // and 1000 (workspace switch); a spring's settle time scales with
      // 1/sqrt(stiffness), so 4x the stiffness is about twice as fast.
      // `slowdown 0.5` inside this block would halve every animation instead.
      animations {
          horizontal-view-movement { spring damping-ratio=1.0 stiffness=3200 epsilon=0.0001; }
          window-movement          { spring damping-ratio=1.0 stiffness=3200 epsilon=0.0001; }
          workspace-switch         { spring damping-ratio=1.0 stiffness=4000 epsilon=0.0001; }
      }

      window-rule {
          geometry-corner-radius 10
          clip-to-geometry true
      }

      workspace "web"
      workspace "term"

      window-rule {
          match app-id="google-chrome" at-startup=true
          open-on-workspace "web"
      }
      window-rule {
          match app-id="kitty" at-startup=true
          open-on-workspace "term"
      }

      spawn-at-startup "google-chrome-stable"
      spawn-at-startup "kitty"
      spawn-at-startup "mako"
      // Starts in the waybar tray; click the tray icon to open the window.
      spawn-at-startup "discord" "--start-minimized"

      prefer-no-csd

      screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

      binds {
          Mod+Shift+Slash { show-hotkey-overlay; }

          Mod+O { toggle-overview; }

          Mod+Return { spawn "kitty"; }
          Mod+T { spawn "kitty"; }
          Mod+Q { spawn "kitty"; }
          Mod+R { spawn "fuzzel"; }
          Mod+C { close-window; }

          Mod+Left  { focus-column-left; }
          Mod+Right { focus-column-right; }
          Mod+Up    { focus-window-up; }
          Mod+Down  { focus-window-down; }

          Mod+Shift+H { move-column-left; }
          Mod+Shift+J { move-window-down; }
          Mod+Shift+K { move-window-up; }
          Mod+Shift+L { move-column-right; }
          Mod+Shift+Left  { move-column-left; }
          Mod+Shift+Right { move-column-right; }
          Mod+Shift+Up    { move-window-up; }
          Mod+Shift+Down  { move-window-down; }

          Mod+F { fullscreen-window; }
          Mod+Shift+F { maximize-column; }

          Mod+1 { spawn "sh" "-c" "niri msg action focus-workspace 1; niri msg windows | grep -q google-chrome || google-chrome-stable &"; }
          Mod+2 { spawn "sh" "-c" "niri msg action focus-workspace 2; niri msg windows | grep -qw kitty || kitty &"; }
          Mod+3 { focus-workspace 3; }
          Mod+4 { focus-workspace 4; }
          Mod+5 { focus-workspace 5; }
          Mod+6 { focus-workspace 6; }
          Mod+7 { focus-workspace 7; }
          Mod+8 { focus-workspace 8; }
          Mod+9 { focus-workspace 9; }
          Mod+0 { focus-workspace 10; }
          Mod+Shift+1 { move-column-to-workspace 1; }
          Mod+Shift+2 { move-column-to-workspace 2; }
          Mod+Shift+3 { move-column-to-workspace 3; }
          Mod+Shift+4 { move-column-to-workspace 4; }
          Mod+Shift+5 { move-column-to-workspace 5; }
          Mod+Shift+6 { move-column-to-workspace 6; }
          Mod+Shift+7 { move-column-to-workspace 7; }
          Mod+Shift+8 { move-column-to-workspace 8; }
          Mod+Shift+9 { move-column-to-workspace 9; }
          Mod+Shift+0 { move-column-to-workspace 10; }

          Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
          Mod+WheelScrollUp   cooldown-ms=150 { focus-workspace-up; }

          Mod+W { switch-preset-column-width; }
          Mod+Minus { set-column-width "-10%"; }
          Mod+Equal { set-column-width "+10%"; }

          Print { screenshot; }
          Ctrl+Print { screenshot-screen; }
          Alt+Print { screenshot-window; }

          XF86AudioRaiseVolume allow-when-locked=true { spawn "wpctl" "set-volume" "-l" "1" "@DEFAULT_AUDIO_SINK@" "5%+"; }
          XF86AudioLowerVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-"; }
          XF86AudioMute        allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
          XF86AudioMicMute     allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }

          Mod+Shift+E { quit; }
          Mod+Shift+P { power-off-monitors; }
      }
    '';
  };
}
