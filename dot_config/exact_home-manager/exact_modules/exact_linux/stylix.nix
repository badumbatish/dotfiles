# Desktop theme: one base16 palette (Ayu Light) for the niri desktop, applied
# by stylix (github:nix-community/stylix, imported for jjasmine-linux only in
# flake.nix).
#
# autoEnable is off on purpose: the terminal tools (kitty, bat, btop, fzf,
# tmux, nvim) are shared with the MacBook and already tuned for Ayu Light by
# hand in ../common, so stylix only themes the desktop pieces listed under
# `targets`. waybar.nix and niri.nix read the same palette through
# `config.lib.stylix.colors` instead of stylix's own targets, to keep their
# hand-written layouts.
#
# Palette: https://github.com/tinted-theming/schemes/blob/spec-0.11/base16/ayu-light.yaml
{ config, pkgs, ... }:
let
  c = config.lib.stylix.colors.withHashtag;

  # The NixOS snowflake recoloured in the palette's accents (its two blue
  # gradients become orange and blue) over a soft light gradient. Rendered at
  # the monitor's native 3840x2160.
  wallpaper =
    pkgs.runCommand "ayu-light-snowflake.png"
      {
        nativeBuildInputs = [
          pkgs.imagemagick
          pkgs.resvg
        ];
      }
      ''
        sed \
          -e 's/#699ad7/${c.base0A}/; s/#7eb1dd/${c.base09}/; s/#7ebae4/${c.base09}/' \
          -e 's/#415e9a/${c.base0D}/; s/#4a6baf/${c.base0D}/; s/#5277c3/${c.base0C}/' \
          ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg > flake.svg
        resvg --width 900 flake.svg flake.png
        magick -size 3840x2160 -define gradient:angle=135 \
          gradient:'${c.base00}'-'${c.base02}' \
          \( flake.png -channel A -evaluate multiply 0.85 +channel \) \
          -gravity center -composite "$out"
      '';
in
{
  stylix = {
    enable = true;
    # Both stylix and home-manager track their master branches, whose release
    # numbers bump at different times (here 26.11 vs 27.05), so the version
    # check warns on every build without meaning anything.
    enableReleaseChecks = false;
    autoEnable = false;
    polarity = "light";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/ayu-light.yaml";
    image = wallpaper;
    imageScalingMode = "fill";

    fonts.monospace = {
      package = pkgs.nerd-fonts.cousine;
      name = "Cousine Nerd Font Mono";
    };

    targets = {
      gtk.enable = true;
      fuzzel.enable = true;
      mako.enable = true;
      # Equicord gets a stylix.theme.css built from the palette.
      nixcord.enable = true;
      wpaperd.enable = true;
    };
  };

  # Draws stylix.image on every output; started with the graphical session.
  services.wpaperd.enable = true;
}
