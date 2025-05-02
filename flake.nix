{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixgl.url = "github:nix-community/nixGL";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, nixgl, ... }:
    let
      neovideOverlay = import ./neovideOverlay.nix;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system}.appendOverlays [ neovideOverlay ];
    in
    {
      homeConfigurations.exidex = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit nixgl; };
        modules = [
            ./home.nix
            ./neovim
         ];
      };
    };
}
