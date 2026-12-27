{
  config,
  lib,
  options,
  pkgs,
  ...
}:

{
  imports = [
    ../modules/btrfs-auto-scrub.nix
    ../modules/btrfs-auto-balance.nix
  ];

  config = {
    environment.systemPackages = with pkgs; [
      btrfs-progs # Btrfs 文件系统工具
    ];

    services.btrfs.autoScrub = {
      enable = true;
      fileSystems = [
        "/"
      ];
      interval = "monthly";
      limit = "25M";
    };

    services.btrfs.autoBalance = {
      enable = true;
      fileSystems = [ "/" ];
      interval = "weekly";
      dataUsageThreshold = 0.75;
      metadataUsageThreshold = 0.80;
      dusage = 60;
      metadataUsage = 60; # 60，让 metadata balance 真正有 chunk 可整理
      minFreePercent = 0.05;
    };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # btrfs-scrub@ 服务的状态目录
      preserveAt."/persist".directories = [ "/var/lib/btrfs" ];
    };
  };
}
