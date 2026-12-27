{ pkgs, ... }:
{
  nixpkgs.patches = [
    # https://github.com/NixOS/nixpkgs/pull/607351
    (pkgs.fetchpatch {
      url = "https://github.com/NixOS/nixpkgs/pull/607351.diff";
      hash = "sha256-znSnMLzsz6dGBKoGb2QVwFEU6kyRCm7DC4vz5/Bh95M=";
    })
    # https://github.com/NixOS/nixpkgs/pull/607648
    (pkgs.fetchpatch {
      url = "https://github.com/NixOS/nixpkgs/pull/607648.diff";
      hash = "sha256-uoSL9AJ/nYPWvsruf8/s7M5i/xmLBvnyIXZykZaEaeE=";
    })
    # https://github.com/NixOS/nixpkgs/pull/607720
    (pkgs.fetchpatch {
      url = "https://github.com/NixOS/nixpkgs/pull/607720.diff";
      hash = "sha256-Xrxj1IHUbH5ZHDuPfLCgJXnbjYcXOL9xSQrWj3yzcH8=";
    })
    # https://github.com/NixOS/nixpkgs/pull/607160
    (pkgs.fetchpatch {
      url = "https://github.com/NixOS/nixpkgs/pull/607160.diff";
      hash = "sha256-rW+EHg+pF9FHnlC6W4dgQdcuIpBtwPHJzu6yEbLOjag=";
    })
    # https://github.com/NixOS/nixpkgs/pull/607940
    (pkgs.fetchpatch {
      url = "https://github.com/NixOS/nixpkgs/pull/607940.diff";
      hash = "sha256-J99G62wLi4UtZ45r/+kPWvyfM65LeQ/3vfOuw4DdTcw=";
    })
  ];
}
