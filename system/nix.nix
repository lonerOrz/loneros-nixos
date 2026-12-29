{
  pkgs,
  inputs,
  username,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;

  # 统一选择 Nix 实现："iets" | "nix" | "lix"
  nixImpl = "iets";

  nixImplementations = {
    iets = {
      imports = [ inputs.iets.nixosModules.default ];

      config = {
        iets.classic = {
          enable = true;
          nix = pkgs.lix;
        };
      };
    };

    nix = {
      config = {
        nix.package = pkgs.nixVersions.latest;
      };
    };

    lix = {
      config = {
        nix.package = pkgs.lix;
      };
    };
  };

  selected = nixImplementations.${nixImpl};
in
{
  imports = (selected.imports or [ ]) ++ [ selected.config ];

  nixpkgs = {
    config.allowUnfree = true;
    config.allowBroken = true;
  };
  # Cachix, Optimization settings and garbage collection automation
  nix = {
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
    channel.enable = false;
    extraOptions = ''
      warn-dirty = false
    '';
    settings = {
      auto-optimise-store = true;
      system-features = [
        "gccarch-x86-64-v3" # for chaotic-nyx pkgsx86_64-v3
      ];
      experimental-features = [
        "nix-command" # 启用 nix build, nix run, nix flake 等新命令
        "flakes"
        # "ca-derivations" # 启用内容寻址 derivation（Content Addressed Derivations）! lix 不再支持 ca-derivations 这个实验性特性
      ];
      substituters = [
        "https://nix-community.cachix.org"
        "https://loneros.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "loneros.cachix.org-1:dVCECfW25sOY3PBHGBUwmQYrhRRK2+p37fVtycnedDU="
      ];
      trusted-users = [
        "root"
        "${username}"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };
  chaotic.nyx.cache.enable = true;
}
