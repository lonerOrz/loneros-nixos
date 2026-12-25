{
  lib,
  options,
  pkgs,
  config,
  username,
  ...
}:
let
  portH2 = "2026";
  portH3 = "2026";
in
{
  config = {
    users.users.${username}.extraGroups = [ "caddy" ];

    environment.systemPackages = with pkgs; [
      caddy
    ];

    services.caddy = {
      enable = true;
      enableReload = true;

      settings = {
        apps = {
          # HTTP
          http = {
            servers = {
              internal = {
                listen = [ ":2026" ];
                routes = [
                  {
                    "match" = [
                      {
                        "path" = [ "/*" ];
                      }
                    ];
                    handle = [
                      {
                        handler = "reverse_proxy";
                        upstreams = [
                          {
                            dial = "127.0.0.1:18900";
                          }
                        ];
                      }
                    ];
                  }
                ];
              };
            };
          };
        };
      };
    };

    # systemd socket 激活方案（让 systemd 托管监听端口，caddy 重启不断连）：
    # 取消注释后，把上方 listen 改为 [ "fd/3" ]（不要保留 ":2026"）
    # 注意 Caddy 2.11.9 只支持 fd/N，不支持 fdname/
    # 若同时启用 caddy-h3，需把 "caddy-h3.socket" 加入 Sockets，并用 "fdgram/4"（多 socket 时 fd 顺序不保证，报错先查实际 fd）
    # systemd.services.caddy.unitConfig.Sockets = [ "caddy-h2.socket" ];
    # systemd.sockets.caddy-h2 = {
    #   socketConfig = {
    #     ListenStream = [ "${portH2}" ]; # TCP
    #     Service = "caddy.service";
    #   };
    #   wantedBy = [ "sockets.target" ];
    # };
    #
    # systemd.sockets.caddy-h3 = {
    #   socketConfig = {
    #     ListenDatagram = [ "${portH3}" ]; # UDP（HTTP/3）
    #     Service = "caddy.service";
    #   };
    #   wantedBy = [ "sockets.target" ];
    # };
  }
  // lib.optionalAttrs (options ? preservation) {
    preservation = lib.mkIf (config.preservation.enable or false) {
      preserveAt."/persist".directories = [
        {
          # Caddy 的 ACME 证书与私钥，丢了重启后要重新申请证书
          directory = "/var/lib/caddy";
          mode = "0700";
          user = "caddy";
          group = "caddy";
        }
      ];
    };
  };
}
