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

  # Builds yield the CPU to the desktop. The weight only counts against user.slice from a top-level slice.
  systemd = {
    slices.nix.sliceConfig.CPUWeight = "idle";
    services.nix-daemon.serviceConfig.Slice = "nix.slice";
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
