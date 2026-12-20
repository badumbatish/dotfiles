{ pkgs, lib, ... }:
{
  home.file.".lldbinit".source = ./lldb/lldbinit;
  home.file.".config/lldb/init.py".source = ./lldb/init.py;
}
