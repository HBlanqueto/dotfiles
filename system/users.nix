# The only user and their home-manager config.
{ pkgs, theme, ... }:

let
  passwdHash = "/persist/secrets/passwd.hash";
in
{
  # NixOS only warns when the file is missing and leaves the account without a password.
  system.preSwitchChecks.passwdHash = ''
    if [ ! -s ${passwdHash} ]; then
      echo "Missing ${passwdHash}: create it with mkpasswd -m yescrypt before rebuilding." >&2
      exit 1
    fi
  '';

  security.sudo-rs = {
    enable = true;
    execWheelOnly = true;
  };

  users = {
    defaultUserShell = pkgs.fish;
    mutableUsers = false;

    users.humbe = {
      isNormalUser = true;
      description = "H. Blanqueto";
      extraGroups = [
        "networkmanager"
        "video"
        "wheel"
      ];
      hashedPasswordFile = passwdHash;
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # The old standalone home-manager left these files behind; keep them instead of failing.
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit theme; };
    users.humbe = ../home;
  };
}
