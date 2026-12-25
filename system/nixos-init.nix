{
  config,
  lib,
  options,
  ...
}:
{
  config = {
    # https://github.com/NixOS/nixpkgs/blob/master/pkgs/by-name/ni/nixos-init/README.md
    # 先决条件
    # 1. systemd initrd — nixos-init 基于 systemd service 机制
    # 2. etc overlay — nixos-init 依赖 bootspec 提供的 etc 路径信息
    # 3. userborn/sysusers — 替代传统的 activationScripts 用户管理
    # 4. 禁用 postBootCommands — nixos-init 遵循"最小工作"原则，不在 initrd 执行多余命令
    # 5. 禁用 powerUpCommands — 同上，电源管理命令应该在 systemd 服务中执行
    system = {
      nixos-init.enable = true;
      etc.overlay = {
        enable = true;
        mutable = true;
      };
    };
    services.userborn = {
      enable = true;
      # root on tmpfs 时把 passwd/group/shadow/subuid/subgid 存到已持久化的 /var/lib/nixos，再映射回 /etc
      passwordFilesLocation = "/var/lib/nixos";
    };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # userborn 自身的配置快照（previous-userborn.json），区分声明式变更与手动改密
      preserveAt."/persist".directories = [ "/var/lib/userborn" ];
    };
  };
}
