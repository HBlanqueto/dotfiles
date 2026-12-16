{
  inputs,
  pkgs,
  config,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) system;
in
{
  imports = [ inputs.malaysia.nixosModules.default ];

  programs.malaysia = {
    enable = true;
    fushi.package = inputs.fushi.packages.${system}.default;
    iconTheme.package = pkgs.callPackage ../packages/malaysia-icon-theme.nix {
      src = inputs.malaysia-icon-theme;
    };
  };

  environment.sessionVariables = {
    MALAYSIA_WALLPAPER = "${config.users.users.humbe.home}/.local/share/backgrounds/2026-12-09-09-09-21-bg-3.jpg";
    CLAUDE_PASSWORD_STORE = "gnome-libsecret";
    XKB_DEFAULT_LAYOUT = "es";
  };
}
