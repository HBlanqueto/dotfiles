{
  stdenvNoCC,
  meson,
  ninja,
  gtk4,
  adwaita-icon-theme,
  hicolor-icon-theme,
  src,
}:

stdenvNoCC.mkDerivation {
  pname = "malaysia-icon-theme";
  version = "0.1.0";
  inherit src;

  nativeBuildInputs = [
    meson
    ninja
    gtk4
  ];

  propagatedBuildInputs = [
    adwaita-icon-theme
    hicolor-icon-theme
  ];

  dontDropIconThemeCache = true;
}
