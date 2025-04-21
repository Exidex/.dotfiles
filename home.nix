{ config, pkgs, ... }:

{
  home = {
    username = "exidex";
    homeDirectory = "/home/exidex";
    stateVersion = "24.11";
  };

  programs.home-manager.enable = true;

}
