{ pkgs, ... }:

{
  hardware.graphics.enable = true;

  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  services = {
    desktopManager.gnome.enable = true;

    gnome = {
      core-apps.enable = false;
      core-developer-tools.enable = false;
      games.enable = false;
    };

    displayManager.gdm.enable = true;
  };

  # Claude Desktop downloads a generic Claude Code binary into the user profile.
  programs.nix-ld.enable = true;

  environment = {
    gnome.excludePackages = [ pkgs.gnome-tour ];

    sessionVariables.NIXOS_OZONE_WL = "1";

    systemPackages = with pkgs; [
      libnotify
      playerctl
      wl-clipboard

      desktop-file-utils
      libinput

      claude-desktop
    ];
  };
}
