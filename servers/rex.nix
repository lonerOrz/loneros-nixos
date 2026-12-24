{
  inputs,
  pkgs,
  username,
  ...
}:

{
  services.rex = {
    enable = true;
    package = inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.default;
    linger = "${username}"; # 启用 linger
    # tailscale.enable = true;         # 可选
  };
}
