{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    (mpv.override {
      scripts = with mpvScripts; [
        mpris
        # autoload # https://github.com/zydezu/mpvconfig/issues/19#issuecomment-2998201292
      ];
    })
    mpv-handler
  ];
}
