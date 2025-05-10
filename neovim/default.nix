{ config, pkgs, nixgl, ... }:
let
  treesitterWithGrammars = (pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
#    p.bash
#    p.comment
#    p.css
#    p.dockerfile
#    p.fish
#    p.gitattributes
#    p.gitignore
#    p.go
#    p.gomod
#    p.gowork
#    p.hcl
#    p.javascript
#    p.jq
#    p.json5
#    p.json
#    p.lua
#    p.make
#    p.markdown
    p.nix
#    p.python
#    p.rust
#    p.toml
#    p.typescript
#    p.vue
#    p.yaml
#    p.zig
#    p.nim
  ]));
in
{
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nixd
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

  home.file."./.local/share/nvim/treesitter-parsers" = {
    source = treesitterWithGrammars;
  };
}
