{
  config,
  lib,
  options,
  pkgs,
  username,
  ...
}:

{
  config = {
    services.flatpak.enable = true;
    xdg.portal.enable = true;

    systemd.services.flatpak-user-update = {
      description = "Update ${username}'s Flatpaks";

      serviceConfig = {
        Type = "oneshot";
        User = username;
        ExecStart = "${pkgs.flatpak}/bin/flatpak --user update --noninteractive";
      };
    };

    systemd.timers.flatpak-user-update = {
      wantedBy = [ "timers.target" ];

      timerConfig = {
        OnCalendar = "weekly";
        Persistent = true;
      };
    };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # 日常只用用户级 flatpak（数据在 ~/.local/share/flatpak，随 /home 持久）
      # 系统级规则保留备用但不启用
      # preserveAt."/persist".directories = [ "/var/lib/flatpak" ];
    };
  };
}
