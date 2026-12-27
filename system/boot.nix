{
  lib,
  host,
  pkgs,
  config,
  variables,
  ...
}:
let
  inherit (variables) lto native;

  v4l2loopbackPackage =
    (
      if config.boot.kernelPackages.v4l2loopback.version == "0.15.1-6.18.0" then
        # done https://github.com/NixOS/nixpkgs/pull/467572
        (config.boot.kernelPackages.v4l2loopback.overrideAttrs (old: rec {
          version = "0.15.3";
          src = pkgs.fetchFromGitHub {
            owner = "umlaeute";
            repo = "v4l2loopback";
            rev = "v${version}";
            sha256 = "sha256-KXJgsEJJTr4TG4Ww5HlF42v2F1J+AsHwrllUP1n/7g8=";
          };
        }))
      else
        config.boot.kernelPackages.v4l2loopback
    )
    # v4l2loopback 安装时会跑 depmod，写出顶层 modules.dep，与基础内核冲突
    .overrideAttrs
      (old: {
        postInstall = ''
          ${old.postInstall or ""}
          rm -f $out/lib/modules/*/modules.dep* \
                $out/lib/modules/*/modules.alias* \
                $out/lib/modules/*/modules.symbols* \
                $out/lib/modules/*/modules.builtin* \
                $out/lib/modules/*/modules.softdep \
                $out/lib/modules/*/modules.devname
        '';
      });
in
{
  # BOOT related stuff
  boot = {
    # Kernel
    # kernelPackages = pkgs.linuxPackages_latest;
    # kernelPackages = pkgs.linuxPackages_zen;
    # https://github.com/chaotic-cx/nyx/pull/1176
    kernelPackages =
      let
        kp = if lto then pkgs.linuxPackages_cachyos-lto else pkgs.linuxPackages_cachyos-gcc;
      in
      kp.cachyOverride (
        lib.optionalAttrs native {
          cachyVars = kp.kernel.cachyConfig.cachyVars // {
            "_processor_opt" = "GENERIC_V3";
          };
        }
      );
    # if nvidia driver broken, try this:
    # .extend (
    #   lpself: lpsuper: {
    #     inherit (pkgs.linuxPackages_cachyos-gcc) evdi nvidiaPackages; # 引入 CachyOS-GCC 的 NVIDIA 和 EVDI 驱动模块
    #   }
    # );

    kernelParams = [
      "systemd.mask=systemd-vconsole-setup.service"
      "systemd.mask=dev-tpmrm0.device" # this is to mask that stupid 1.5 mins systemd bug
      "nowatchdog"
      "modprobe.blacklist=sp5100_tco" # watchdog for AMD
      "modprobe.blacklist=iTCO_wdt" # watchdog for Intel
      "modprobe.blacklist=intel_oc_wdt"
      "i2c_hid.ignore_duplicate_id=1" # 忽略重复注册的 I2C HID 设备
    ];

    # This is for OBS Virtual Cam Support
    kernelModules = [ "v4l2loopback" ];
    extraModulePackages = [
      v4l2loopbackPackage
    ];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
    '';

    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "ahci"
        "nvme"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "btrfs"
        #"hid_cherry"
        #"hid_logitech_hidpp"
        #"hid_logitech_dj"
      ];
      kernelModules = [ ];
    };

    ## BOOT LOADERS: NOT USE ONLY 1. either systemd or grub
    # Bootloader SystemD
    loader.systemd-boot.enable = false;

    loader.efi = {
      efiSysMountPoint = "/boot"; # this is if you have separate /efi partition
      canTouchEfiVariables = true;
    };

    # Bootloader GRUB
    loader.grub = {
      enable = true;
      devices = [ "nodev" ];
      efiSupport = true;
      gfxmodeBios = "auto";
      #memtest86.enable = true;
      # useOSProber = true;
      extraGrubInstallArgs = [ "--bootloader-id=${host}" ];
      configurationName = "${host}";
      extraConfig = ''
        insmod kbd
        set keymap=us
      '';
      extraEntries = ''
        menuentry "UEFI Firmware Settings" {
          fwsetup
        }
      '';

      theme = pkgs.nur.repos.lonerOrz.minegrub-theme.override {
        splash = "Hello NixOS";
      };
    };

    ## -end of BOOTLOADERS----- ##

    # Make /tmp a tmpfs
    tmp = {
      useTmpfs = false;
      tmpfsSize = "30%";
    };

    # Root and /dev/shm each default to 50% RAM; keep their sum below RAM.
    devShmSize = "4G";

    # Appimage Support
    binfmt.registrations.appimage = {
      wrapInterpreterInShell = false;
      interpreter = "${pkgs.appimage-run}/bin/appimage-run";
      recognitionType = "magic";
      offset = 0;
      mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
      magicOrExtension = ''\x7fELF....AI\x02'';
    };

    # 启动动画
    plymouth.enable = false;
  };
  # GRUB Bootloader theme. Of course you need to enable GRUB above.. duh!
  distro-grub-themes = {
    enable = false;
    theme = "nixos"; # arch-liunx debain deppin gentoo fedora ...
  };
  honkai-railway-grub-theme = {
    enable = false;
    theme = "Huohuo"; # Kafka Huohuo March7th-TheHunt
  };
  # kernel 调度规则
  services.scx-loader = {
    enable = true;
    schedsPackages = [ pkgs.scx.full ];

    config = {
      default_sched = "scx_lavd"; # 偏重延迟感知，保桌面/游戏响应
      default_mode = "Auto"; # 按负载自动切换模式

      scheds.scx_lavd.auto_mode = [
        "--autopilot" # 自动平衡性能与功耗
        "--no-core-compaction" # 强制全核参与，避免编译过渡期的核心争抢
        "--preempt-shift"
        "4" # 略偏激进，保护桌面交互响应
      ];
    };
  };
}
