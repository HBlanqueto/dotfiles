{ config, pkgs, ... }:

{
  imports = [
    ./shell.nix
    ./git.nix
    ./apps.nix
    ./terminal.nix
    ./ai.nix
  ];

  home = {
    stateVersion = "26.05";
    packages = [ pkgs.adw-gtk3 ];

    sessionVariables = {
      BROWSER = "${pkgs.firefox}/bin/firefox";
      TERMINAL = "wezterm";
      EDITOR = "code --wait";
    };
  };

  # GNOME starts apps from the systemd user manager, which never reads hm-session-vars.sh.
  systemd.user.sessionVariables = config.home.sessionVariables;

  fonts.fontconfig.enable = true;

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "adw-gtk3-dark";
    accent-color = "blue";
  };

  xdg = {
    enable = true;
    mimeApps.enable = true;

    userDirs = {
      enable = true;
      createDirectories = true;

      projects = "${config.home.homeDirectory}/Proyectos";
      publicShare = "${config.home.homeDirectory}/Público";
      templates = "${config.home.homeDirectory}/Plantillas";
      desktop = "${config.home.homeDirectory}/Escritorio";
      documents = "${config.home.homeDirectory}/Documentos";
      music = "${config.home.homeDirectory}/Música";
      pictures = "${config.home.homeDirectory}/Imágenes";
      videos = "${config.home.homeDirectory}/Videos";
      download = "${config.home.homeDirectory}/Descargas";
    };
  };
}
