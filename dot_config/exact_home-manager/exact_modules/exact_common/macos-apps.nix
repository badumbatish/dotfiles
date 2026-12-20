# How .app bundles from home.packages (Discord from nixcord, kitty, ...) reach
# ~/Applications/Home Manager Apps on macOS.
#
# With stateVersion < 25.11 home-manager defaults to linkApps, which makes that
# folder a symlink into /nix/store. Spotlight does not index it, so Cmd-Space
# never finds those apps and opens the stock /Applications/Discord.app (same
# bundle id, no Vencord) instead. copyApps rsyncs real bundles there, which
# Spotlight indexes. The first switch may ask to grant the terminal the
# "App Management" permission (System Settings > Privacy & Security).
{ lib, pkgs, ... }:
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  targets.darwin.linkApps.enable = false;
  targets.darwin.copyApps.enable = true;
}
