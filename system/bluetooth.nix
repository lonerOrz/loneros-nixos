{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  config = {
    environment.systemPackages = with pkgs; [
      bluez
      bluez-experimental
      bluez-tools
      bluez-alsa
      blueman
    ];
    hardware = {
      bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          General = {
            Enable = "Source,Sink,Media,Socket";
            Experimental = true;
          };
        };
      };
    };
    services.blueman.enable = true;
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      # 蓝牙配对设备信息，丢了已配对的耳机/外设要重新配对
      preserveAt."/persist".directories = [ "/var/lib/bluetooth" ];
    };
  };
}
