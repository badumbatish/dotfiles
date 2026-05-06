{ pkgs, ... }:
{
  home.packages = [
    pkgs.jdk21
    pkgs.jdt-language-server
    pkgs.coursier
  ];

  home.sessionVariables = {
    JAVA_HOME = "${pkgs.jdk21.home}";
  };
}
