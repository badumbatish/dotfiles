{ ... }:
{
  xdg.configFile."chezmoi/chezmoi.toml".text = ''
    [cd]
      command = "zsh"
  '';
}
