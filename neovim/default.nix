{ config, pkgs, nixgl, ... }: {
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    # nix
    nixd
    # rust
    rustc
    rust-analyzer
    cargo
    clippy
    ripgrep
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
            style = "W300";
          }
        ];
        size = 9.0;
        features = {
          "JetBrainsMono Nerd Font Mono" = ["-calt"]; # disable ligatures
        };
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

  home.file."./.local/share/nvim/treesitter-parsers" = {
    source = pkgs.vimPlugins.nvim-treesitter.withAllGrammars;
  };
}
