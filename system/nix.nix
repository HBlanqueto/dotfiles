{
  lib,
  inputs,
  ...
}:

{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      allowed-users = [ "@users" ];
    };

    channel.enable = false;

    optimise.automatic = true;

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  system.extraDependencies = lib.mapAttrsToList (_: i: i.outPath) (
    lib.filterAttrs (n: _: n != "self") inputs
  );

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [ inputs.claude-desktop.overlays.default ];
  };

  documentation.nixos.enable = false;

  system.stateVersion = "26.05";
}
