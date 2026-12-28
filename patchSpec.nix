{ pkgs, ... }:
let
  mkPrPatches =
    repo: specs:
    map (
      p:
      pkgs.fetchpatch {
        url = "https://github.com/${repo}/pull/${toString p.pr}.diff";
        inherit (p) hash;
      }
    ) specs;
in
{
  nixpkgs.patches =
    # NixOS/nixpkgs
    mkPrPatches "NixOS/nixpkgs" [
      {
        pr = 607351;
        hash = "sha256-znSnMLzsz6dGBKoGb2QVwFEU6kyRCm7DC4vz5/Bh95M=";
      }
      {
        pr = 607648;
        hash = "sha256-uoSL9AJ/nYPWvsruf8/s7M5i/xmLBvnyIXZykZaEaeE=";
      }
      {
        pr = 607720;
        hash = "sha256-Xrxj1IHUbH5ZHDuPfLCgJXnbjYcXOL9xSQrWj3yzcH8=";
      }
      {
        pr = 607160;
        hash = "sha256-rW+EHg+pF9FHnlC6W4dgQdcuIpBtwPHJzu6yEbLOjag=";
      }
      {
        pr = 607940;
        hash = "sha256-J99G62wLi4UtZ45r/+kPWvyfM65LeQ/3vfOuw4DdTcw=";
      }
    ]

    # 以后加别的仓库时
    # ++ mkPrPatches "someorg/somerepo" [
    #   { pr = 123; hash = "sha256-..."; }
    # ]

    # 不规则的 patch
    ++ [
      # ./patches/fix-something.patch
      # (pkgs.fetchpatch {
      #   url = "https://example.com/foo.diff";
      #   hash = "sha256-...";
      # })
    ];
}
