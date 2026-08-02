{ config, pkgs, ... }:
let
  addons = pkgs.nur.repos.rycee.firefox-addons;
in
{
  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";

    profiles.default = {
      id = 0;
      isDefault = true;

      extensions.packages = with addons; [
        ublock-origin
        sponsorblock
      ];

      settings = {
        "extensions.autoDisableScopes" = 0;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      };

      userChrome = ''
        #tabbrowser-tabs .tab-label {
          font-size: 20px !important;
        }
      '';
    };
  };
}
