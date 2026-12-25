{
  config,
  lib,
  pkgs,
  options,
  username,
  ...
}:

{
  imports = [
    ./quadlet
  ];

  config = lib.mkMerge (
    [
      {
        virtualisation = {
          containers = {
            enable = true;
            containersConf.settings.engine = {
              # "storage" selects graphroot/tmp on disk; default /var/tmp is root tmpfs.
              image_copy_tmp_dir = "storage";
            };
            registries.settings = {
              # Configure Docker Hub mirrors for China
              registry = [
                {
                  location = "docker.io";
                  mirror = [
                    { location = "docker-0.unsee.tech"; }
                    { location = "registry.cn-hangzhou.aliyuncs.com"; }
                    { location = "docker.1ms.run"; }
                  ];
                }
              ];
              search = [
                "docker.1ms.run"
                "docker.io"
              ]; # 镜像的仓库列表
              insecure = [ ]; # 仓库不支持 TLS
              block = [ ]; # 屏蔽的仓库
            };
          };

          podman = {
            enable = true;
            package = pkgs.podman;
            dockerCompat = true; # 提供 Docker CLI 兼容层
            defaultNetwork.settings = {
              dns_enabled = true; # podman-compose 内部容器互通
              dns = [
                "8.8.8.8"
                "114.114.114.114"
              ];
              ipv6_enabled = true; # 启用 IPv6
            };

            # 自动清理所有未使用的容器、镜像、网络和卷，每周清理一次
            autoPrune = {
              enable = true;
              flags = [
                "--all"
                "--force"
                "--volumes"
              ];
              dates = "Sun *-*-* 03:00:00"; # 每周日凌晨3点
            };
          };
        };

        environment.systemPackages = with pkgs; [
          podman
          podman-compose # Compose 替代 Docker Compose
          dive # 镜像分析工具
          podman-tui # 命令行查看容器状态
          podlet # 生成 Podman Quadlet 配置
        ];

        users.users.${username}.extraGroups = [ "podman" ];

        # done https://github.com/NixOS/nixpkgs/pull/463702
        hardware.nvidia-container-toolkit.enable = true; # 直通 NVIDIA GPU

        # systemd 容器管理示例（可选）
        # virtualisation.oci-containers = {
        #   backend = "podman";
        #   containers = {
        #     mycontainer = {
        #       image = "alpine";
        #       restart = "unless-stopped";
        #       environment = { MY_VAR = "value"; };
        #     };
        #   };
        # };
      }
    ]
    ++ lib.optional (options ? wsl) {
      hardware.nvidia-container-toolkit = {
        mount-nvidia-executables = false;
        suppressNvidiaDriverAssertion = true;
      };

      wsl.docker-desktop.enable = true;
      wsl.useWindowsDriver = true;
    }
    ++ lib.optional (options ? preservation) {
      preservation = lib.mkIf (config.preservation.enable or false) {
        preserveAt."/persist".directories = [
          "/var/lib/containers" # Podman 系统级镜像、容器与存储卷
        ];
      };
    }
  );
}
