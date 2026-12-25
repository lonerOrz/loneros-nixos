{
  lib,
  options,
  pkgs,
  config,
  username,
  ...
}:
let
  polkitAgents = [
    "polkit-agent.service"
    "polkit-gnome-authentication-agent-1.service"
  ];
  existingAgents = lib.filter (
    s: config.systemd.user.services ? "${lib.removeSuffix ".service" s}"
  ) polkitAgents;
in
{
  config = {
    # devices input seatd 服务，用于改进多设备输入支持
    # services.seatd.enable = true;
    # users.users.${username}.extraGroups = [ "seat" ];

    # Extra Logitech Support
    hardware.logitech.wireless.enable = true;
    programs.solaar.enable = true;

    # 扫描仪驱动程序
    #hardware.sane = {
    #  enable = true;
    #  extraBackends = [ pkgs.sane-airscan ];
    #  disabledDefaultBackends = [ "escl" ];
    #};

    services = {
      udev.enable = true; # 设备管理器
      libinput.enable = true; # 输入设备驱动
      fwupd.enable = true; # 管理和更新硬件固件
      upower.enable = true; # 管理电池、能源和电源管理的守护进程

      # 系统启动时控制 RGB 灯光效果
      hardware.openrgb = {
        enable = true;
        motherboard = "intel";
      };

      # 打印机支持的配置
      # printing = {
      #   enable = false;
      #   drivers = [
      #  pkgs.hplipWithPlugin
      #   ];
      # };

      # 启用 IPP-over-USB 服务，它允许打印机通过 USB 连接使用
      # ipp-usb.enable = true;

      # 局域网内设备发现的服务
      # avahi = {
      #   enable = true;
      #   nssmdns4 = true;
      #   openFirewall = true;
      # };
    };

    # 自动挂载
    services.udisks2 = {
      enable = true;
      settings = lib.mkIf config.zramSwap.enable {
        "udisks2.conf" = {
          udisks2 = {
            ignore_devices = [
              "/dev/zram0" # 忽略 zram 设备，防止系统卡顿
            ];
          };
        };
      };
    };

    systemd.user.services.udiskie = {
      description = "Automatic disk mounting (udiskie)";
      wantedBy = [ "graphical-session.target" ];
      after = [
        "graphical-session.target"
      ]
      ++ existingAgents;

      serviceConfig = {
        ExecStart = "${pkgs.udiskie}/bin/udiskie --no-notify";
        Restart = "on-failure";
      };
    };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      preserveAt."/persist".directories = [
        "/var/lib/OpenRGB" # 主板 RGB 灯效配置
        "/var/lib/upower" # UPower 电源管理状态与电池历史
        "/var/lib/fwupd" # 固件更新元数据与历史记录
        # /var/lib/udisks2 # 重启后由 udev/udisks2 重建，udiskie 自动挂载不依赖其历史状态
      ];
    };
  };
}
