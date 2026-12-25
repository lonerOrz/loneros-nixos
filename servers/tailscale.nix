{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  config = {
    services.tailscale.enable = true;

    environment.systemPackages = [
      pkgs.tailscale
    ];
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # Tailscale 节点私钥与登录状态，丢了要重新登录账号
      preserveAt."/persist".directories = [ "/var/lib/tailscale" ];
    };
  };
}
