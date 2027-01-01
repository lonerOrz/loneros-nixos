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
        pr = 607940;
        hash = "sha256-YNKf30IXxA4OKTu+m3NA4KxGLs5VVgOxUAmKl3cIjcU=";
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
