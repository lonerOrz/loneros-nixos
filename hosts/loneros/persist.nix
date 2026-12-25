{
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.preservation.nixosModules.default
  ];

  environment.systemPackages = [
    pkgs.ncdu
  ];

  preservation = {
    enable = true;

    preserveAt."/persist" = {
      directories = [
        "/etc/nix/inputs" # nix flake 输入源的持久化目录

        # 系统核心状态
        "/var/lib/nixos" # 用户和用户组数据库
        "/var/lib/systemd" # systemd 状态
        {
          directory = "/var/lib/private"; # DynamicUser 服务的私有状态目录
          mode = "0700";
        }
      ];

      files = [
        # 机器唯一 ID
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }

        # SSH 主机密钥
        # https://nix-community.github.io/preservation/impermanence-migration.html#handling-of-existing-state
        {
          file = "/etc/ssh/ssh_host_rsa_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
          how = "symlink";
          configureParent = true;
        }

        # logrotate 轮转记录，避免每次开机全量重转日志
        "/var/lib/logrotate.status"

        # systemd-random-seed：它需要在关机时保存一个随机种子，供下次启动时加载到内核 RNG，以改善早期启动的熵质量
        # Preservation 文档特别提醒，random-seed 这个文件在服务运行前可能不存在，因此推荐使用 symlink 方式
        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
        }
      ];
    };
  };

  # 抑制默认的 machine-id 提交服务
  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

  # 将生成的 machine-id 提交至持久化位置 /persist
  systemd.services.systemd-machine-id-commit = {
    unitConfig.ConditionPathIsMountPoint = [
      ""
      "/persist/etc/machine-id"
    ];
    serviceConfig.ExecStart = [
      ""
      "systemd-machine-id-setup --commit --root /persist"
    ];
  };

  # 在 initrd 阶段同样屏蔽此服务以避免报错 [3.1.4, 3.4.6]
  boot.initrd.systemd.suppressedUnits = [ "systemd-machine-id-commit.service" ];
}
