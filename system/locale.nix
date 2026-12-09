{ theme, ... }:

{
  time.timeZone = "America/Merida";

  i18n = {
    defaultLocale = "es_MX.UTF-8";
    supportedLocales = [
      "es_MX.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "C.UTF-8/UTF-8"
    ];
  };

  services.xserver.xkb.layout = "latam";

  console = {
    earlySetup = true;
    colors = with theme.colors; [
      bg
      c1
      c2
      c3
      c4
      c5
      c6
      c7
      lbg
      c9
      c10
      c11
      c12
      c13
      c14
      c15
    ];
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };
}
