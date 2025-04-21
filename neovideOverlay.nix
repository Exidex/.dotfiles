final: prev: {
  neovide = prev.neovide.overrideAttrs (oldAttrs: {
    postInstall = let
      libPath = final.lib.makeLibraryPath ([
        final.libglvnd
        final.libxkbcommon
        final.xorg.libXcursor
        final.xorg.libXext
        final.xorg.libXrandr
        final.xorg.libXi
        final.xorg.libX11 # this fixes neovide not working on x11
      ]);
    in ''
        # library skia embeds the path to its sources
        remove-references-to -t "$SKIA_SOURCE_DIR" \
          $out/bin/neovide

        wrapProgram $out/bin/neovide \
          --prefix LD_LIBRARY_PATH : ${libPath}
      '';
  });
}
