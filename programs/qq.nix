{
  pkgs,
  ...
}:
let
  # 字体变体：SC = 简体中文字形，CL = 传统旧字形
  # 其他可选：TC / HC / J / K
  sarasaVariant = "SC";
  sarasaFont = pkgs.sarasa-gothic;
  sarasaFamily = "Sarasa Gothic ${sarasaVariant}";

  nerdFont = pkgs.nerd-fonts.jetbrains-mono;

  qqFonts = {
    package = sarasaFont;
    family = sarasaFamily;
    # Sarasa-Regular.ttc 内含全部字重变体，路径不随 Variant 变化
    file = "${sarasaFont}/share/fonts/truetype/Sarasa-Regular.ttc";
    # 补齐 Nerd 图标 glyph
    extraPackages = [ nerdFont ];

    # 把以下字体名重定向到主字体
    # aliases = [ "DIN" "Arial" ];
    # 使用精简 fontconfig
    # minimal = false;
  };

  qqExtraModules = [
    ({ sloth, ... }: {
      # 让 QQ 以只读方式访问 ~/Pictures
      bubblewrap.bind.ro = [ (sloth.concat' sloth.homeDir "/Pictures") ];
      # 其它 module 可继续往列表里加，例如改主题：
      # bubblewrap.env.GTK_THEME = lib.mkForce "Adwaita:dark";
    })
  ];
in
{
  environment.systemPackages = [
    (pkgs.nur.repos.lonerOrz.qq-sandbox.override {
      fonts = qqFonts;
      extraModules = qqExtraModules;

      # 禁止 QQ 访问摄像头
      # enableCamera = false;
      # 完全保留 QQ 原版字体
      # replaceBundledFonts = false;

      # 若需向内层 qq 传命令行参数，override qq-sandbox 内部的 qq：
      # qq = pkgs.nur.repos.lonerOrz.qq.override {
      #   commandLineArgs    = "--disable-gpu";  # 多个参数用空格分隔
      #   # disableAutoUpdate = false;           # 默认 true，防止自更新覆盖补丁
      # };
    })
  ];
}
