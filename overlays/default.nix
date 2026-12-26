inputs: {
  nixpkgs.overlays =
    let
      permanent = [
        "code-cursor-wrapper.nix"
        "vscodium-wrapper.nix"
        "spotify-wrapper.nix"
        "obsidian-wrapper.nix"
        "sparkle-wrapper.nix"
        "mpv.nix"
        "lib.nix"
        "niri"
        "nixd"
        "conan.nix"
      ];

      temporary = [
        "ruby.nix"
        "bun.nix"
      ];

      overlayImport = files: map (f: import (./. + "/${f}")) files;

    in
    overlayImport permanent ++ overlayImport temporary;
}
