{
  inputs,
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    # firefox
    firefox_nightly # chaotic-nyx firefox

    # zen
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight # default beta twilight

    # vim style browser
    qutebrowser
  ];
}
