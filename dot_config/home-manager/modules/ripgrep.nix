{ config, ... }:
{
  xdg.configFile."ripgrep/ripgreprc".text = ''
    --type-add=tablegen:*.td
  '';

  home.sessionVariables = {
    RIPGREP_CONFIG_PATH = "${config.xdg.configHome}/ripgrep/ripgreprc";
  };
}
