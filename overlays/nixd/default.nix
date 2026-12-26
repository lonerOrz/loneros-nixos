# https://github.com/nix-community/nixd/issues/948
self: super: {
  nixd = super.nixd.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./fix-parse-command-line-options-llvm22.patch
    ];
  });
}
