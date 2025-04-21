{ config, pkgs, nixgl, ... }: {
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  fonts.fontconfig.enable = true;

  nixGL = {
    packages = import nixgl { inherit pkgs; };
    defaultWrapper = "mesa";
    installScripts = [ "mesa" ];
  };

  programs.neovide = {
    enable = true;
    package = config.lib.nixGL.wrap pkgs.neovide;
    settings = {
      font = {
        normal = [
          {
            family = "JetBrainsMono Nerd Font Mono";
            style = "W100";
          }
        ];
        size = 9.0;
      };
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  home.file."./.config/nvim/" = {
    source = ./config;
    recursive = true;
  };

}
