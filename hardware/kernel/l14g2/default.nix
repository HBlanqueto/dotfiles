# On the ThinkPad L14 Gen 2a (AMD) the custom kernel is the only kernel. Any other machine keeps
# the NixOS kernel: this one has no Intel CPU support and only this laptop's drivers.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  isL14Gen2a = (config.hardware.facter.report.smbios.system.version or "") == "ThinkPad L14 Gen 2a";
  kernel = import ./kernel.nix {
    pkgs = inputs.nixpkgs-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    inherit lib;
  };
in
{
  config = lib.mkIf isL14Gen2a {
    boot.kernelPackages = lib.mkForce (pkgs.linuxPackagesFor kernel);
    # linuxManualConfig exports `features`, so kernel.nix skips these checks; run them here.
    assertions = map (a: {
      assertion = a.assertion kernel.config;
      inherit (a) message;
    }) config.system.requiredKernelConfig;

    # scx_lavd in Auto mode (--autopilot): it moves between powersave and performance with the load.
    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };
  };
}
