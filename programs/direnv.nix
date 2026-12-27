{
  pkgs,
  ...
}:
{
  programs.direnv = {
    enable = true;
    loadInNixShell = true; # nix develop 中启用 direnv 的加载
    enableFishIntegration = true; # 启用 direnv 在 fish 中的集成
    # enableBashIntegration = true;
    nix-direnv.enable = true; # 启用 nix-direnv 以与 nix 环境配合使用
    silent = false; # 是否隐藏 direnv 的日志输出

    # angrr 集成：加载 .envrc 前自动清理旧的 .direnv GC root
    angrr = {
      enable = true;
      autoUse = true;
    };
  };

  # 定期清理 Nix GC root（.direnv/、result*、system/user profile 旧代）
  services.angrr = {
    enable = true;
    period = "7d"; # 统一保留最近 7 天；精细策略用 services.angrr.settings 覆盖
    timer.enable = true; # 每天 03:00 跑一次
  };

  # angrr 挂到 nix-gc.service 前面：先清 GC root，再 nix-collect-garbage
  nix.gc.automatic = true;

  environment.systemPackages = [
    pkgs.devbox # 配合 direnv
  ];
}
