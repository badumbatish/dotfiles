# Discord with the Equicord client mod (a Vencord fork with extra plugins),
# managed by nixcord (github:4evy/nixcord, module imported in flake.nix).
# Equicord rather than Vencord for Questify, which Vencord lacks. To go back,
# set clientMod = "vencord", drop questify and re-enable sortFriendRequests.
#
# Plugins are declared below. On every `home-manager switch`, nixcord rewrites
# the client mod's settings.json (on macOS:
# ~/Library/Application Support/Equicord/settings/settings.json) from this
# file, so a toggle flipped in Discord's settings only lasts until the next
# switch: to keep it, add it here. Plugin and option names:
# https://4evy.github.io/nixcord/?category=equicord#sec-options
{ ... }:
{
  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "equicord";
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
      shikiCodeblocks.enable = true;
      # sortFriendRequests.enable = true; # Vencord-only, not in Equicord
      translate.enable = true;
      typingTweaks.enable = true;
      userVoiceShow.enable = true;
      whoReacted.enable = true;

      # Equicord-only. Hides Quests everywhere; its auto-complete options stay
      # at their default (off).
      questify = {
        enable = true;
        disableQuestsEverything = true;
      };
    };
  };
}
