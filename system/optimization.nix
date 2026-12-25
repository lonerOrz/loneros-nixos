{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  config = {
    services = {
      # auto-cpufreq.enable = true; # - 自动优化 CPU 频率和电源管理
      thermald.enable = true; # - Intel 官方的温控服务，可防止 CPU 过热
      power-profiles-daemon.enable = true;
      tlp = {
        enable = false;
        settings = {
          # 控制最大 CPU 性能（降低功耗）
          CPU_SCALING_GOVERNOR_ON_AC = "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
          RUNTIME_PM_ALL = true; # 启用所有设备的运行时电源管理
          START_CHARGE_THRESH_BAT0 = 75; # 电池低于 75% 时开始充电
          STOP_CHARGE_THRESH_BAT0 = 80; # 充电到 80% 时停止充电
          TLP_MONITOR_BATTERY_STATUS = true;
          TLP_MONITOR_AC_STATUS = true;
          BATT_LOAD_THRESH = 5; # 电池电量低于 5% 时执行特定操作（例如，关闭电源）
        };
      };
    };

    environment.systemPackages = with pkgs; [
      # lenovo-legion # Lenovo Legion 系列笔记本的额外支持工具
    ];

    powerManagement = {
      enable = true; # 启用电源管理
      cpuFreqGovernor = "schedutil"; # - 基于 CPU 任务负载动态调整频率 配合我的boot.nix: scx_lavd
      # - 通常比 `performance` 和 `powersave` 更智能，适合大多数场景
    };

    # done https://github.com/NixOS/nixpkgs/pull/465161
    zramSwap = {
      enable = true; # 启用 ZRAM 交换空间（在内存中创建压缩 swap）
      priority = 100; # 设置 ZRAM swap 优先级（高于物理 swap）
      memoryPercent = 100; # 使用总内存的 100% 作为 ZRAM 交换空间
      swapDevices = 1; # 仅创建一个 ZRAM 交换设备
      algorithm = "zstd"; # 使用 `zstd` 压缩算法（高压缩比 & 低 CPU 负担）
    };

    boot.kernelParams = [
      # - `intel_pstate=active`：启用 Intel P-State 驱动，并设置为 `active` 模式
      # - 该模式通常适用于 Intel CPU，可提高性能和功耗管理效率
      "intel_pstate=active"
      # 开启了 zramswap，避免 zswap 重复压缩
      "zswap.enabled=0"
    ];

    # 可选值：none（极致性能）、kyber（NVMe 推荐）、mq-deadline（通用）、bfq（公平优先）
    hardware.block.scheduler = {
      "nvme[0-9]*" = "kyber";
    };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # 上次选择的电源模式（省电/均衡/性能）
      preserveAt."/persist".directories = [ "/var/lib/power-profiles-daemon" ];
    };
  };
}
