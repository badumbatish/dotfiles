# Discord with the Vencord client mod, managed by nixcord
# (github:4evy/nixcord, module imported in flake.nix).
#
# Vencord plugins are declared below. On every `home-manager switch`, nixcord
# rewrites ~/.config/Vencord/settings/settings.json from this file, so a toggle
# flipped in Discord's Vencord settings only lasts until the next switch: to
# keep it, add it here. Plugin and option names:
# https://4evy.github.io/nixcord/?category=vencord#sec-options
{ ... }:
{
  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config.plugins = {
      alwaysAnimate.enable = true;
      anonymiseFileNames.enable = true;
      betterFolders.enable = true;
      betterSearch.enable = true;
      betterSessions.enable = true;
      betterYouTubeEmbeds.enable = true;
      clearUrls.enable = true;
      copyFileContents.enable = true;
      directFileDownload.enable = true;
      fixImagesQuality.enable = true;
      imageZoom.enable = true;
      newGuildSettings.enable = true;
      noOnboardingDelay.enable = true;
      onePingPerDm.enable = true;
      sortFriendRequests.enable = true;
      translate.enable = true;
      typingTweaks.enable = true;
      whoReacted.enable = true;
    };
  };
}
