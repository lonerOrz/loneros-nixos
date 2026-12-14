{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.rex;
in
{
  options.services.rex = {
    enable = lib.mkEnableOption "Rex terminal server";

    package = lib.mkOption {
      type = lib.types.package;
      description = ''
        Rex package. Not in nixpkgs.
      '';
      example = lib.literalExpression ''
        inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.default
      '';
    };

    tailscale.enable = lib.mkEnableOption "expose Rex server over Tailscale";

    linger = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        User to enable lingering for. Set to a username to match
        `rex server install`, which keeps the server running after logout.
      '';
      example = "alice";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.sockets.rex = {
      wantedBy = [ "sockets.target" ];
      socketConfig = {
        ListenStream = "%t/rex/server.sock";
        SocketMode = "0600";
      };
    };

    systemd.user.services.rex = {
      wantedBy = [ "rex.socket" ];
      partOf = [ "rex.socket" ];
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} server run${lib.optionalString cfg.tailscale.enable " --tailscale"}";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };

    environment.systemPackages = [ cfg.package ];

    users.users = lib.mkIf (cfg.linger != null) {
      ${cfg.linger}.linger = true;
    };
  };
}
