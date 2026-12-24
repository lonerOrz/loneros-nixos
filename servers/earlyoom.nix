{
  services.earlyoom = {
    enable = true;
    enableNotifications = true; # 桌面通知，被杀进程时能立刻知道

    # 可用内存低于 5% 时开始干预（16G 的 5% ≈ 800MB）
    freeMemThreshold = 5;
    # 可用 Swap 低于 15% 时开始干预（16G swapfile 的 15% ≈ 2.4G）
    freeSwapThreshold = 15;

    # 显式指定 SIGKILL 阈值，比 SIGTERM 更果断，避免构建进程卡死不响应
    freeMemKillThreshold = 2; # 内存低于 2% 直接 SIGKILL
    freeSwapKillThreshold = 5; # Swap 低于 5% 直接 SIGKILL

    extraArgs = [
      # 优先牺牲：构建进程
      "--prefer"
      "^(rustc|cargo|gcc|cc1|ld|mold|lld|clang)$"
      # 尽量保护：桌面与系统服务
      "--avoid"
      "^(systemd|sshd|Xorg|gnome-shell|plasmashell|kwin|pipewire|wireplumber)$"
    ];
  };
}
