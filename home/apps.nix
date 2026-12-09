# Browsers, GUI apps and their MIME defaults.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    firefox
    nautilus
    karere
    onlyoffice-desktopeditors
    vscode
    trezor-suite
    telegram-desktop
    bitwarden-desktop
  ];

  programs.brave-origin = {
    enable = true;
    # Native Wayland + VA-API. Chromium keeps only the last --enable-features,
    # so this list must carry every feature the wrapper sets.
    commandLineArgs = [
      "--ozone-platform=wayland"
      "--enable-wayland-ime=true"
      "--wayland-text-input-version=3"
      "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,AcceleratedVideoEncoder,WaylandWindowDecorations"
    ];
  };

  xdg.mimeApps.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "x-scheme-handler/about" = "firefox.desktop";
    "x-scheme-handler/unknown" = "firefox.desktop";
    "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
    "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
    "x-scheme-handler/trezorsuite" = "trezor-suite.desktop";
    "x-scheme-handler/bitcoin" = "trezor-suite.desktop";
    "x-scheme-handler/litecoin" = "trezor-suite.desktop";
    "x-scheme-handler/bitcoincash" = "trezor-suite.desktop";
    "x-scheme-handler/bitcoingold" = "trezor-suite.desktop";
    "x-scheme-handler/dash" = "trezor-suite.desktop";
    "x-scheme-handler/digibyte" = "trezor-suite.desktop";
    "x-scheme-handler/dogecoin" = "trezor-suite.desktop";
    "x-scheme-handler/namecoin" = "trezor-suite.desktop";
    "x-scheme-handler/vertcoin" = "trezor-suite.desktop";
    "x-scheme-handler/zcash" = "trezor-suite.desktop";
    "x-scheme-handler/bitwarden" = "bitwarden.desktop";
    "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    "text/css" = "code.desktop";
    "text/x-lua" = "code.desktop";
    "text/plain" = "code.desktop";
    "text/markdown" = "code.desktop";
    "application/pdf" = "onlyoffice-desktopeditors.desktop";
    "image/png" = "firefox.desktop";
  };
}
