inputs: {
  nixpkgs.overlays =
    let
      permanent = [
        "lib.nix"

        "code-cursor-wrapper.nix"
        "vscodium-wrapper.nix"
        "spotify-wrapper.nix"
        "obsidian-wrapper.nix"
        "sparkle-wrapper.nix"
      ];

      temporary = [
        "nixd"
      ];

      overlayImport = files: map (f: import (./. + "/${f}")) files;

    in
    overlayImport permanent ++ overlayImport temporary;
}
