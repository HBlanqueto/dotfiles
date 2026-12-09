# This laptop (ThinkPad L14 Gen 2a) and its peripherals.
# Regenerate the report with `sudo nixos-facter -o hardware/facter.json`.
{ pkgs, ... }:

let
  amixer = "-${pkgs.alsa-utils}/bin/amixer -c 1 sset";
in
{
  hardware.facter = {
    reportPath = ../hardware/facter.json;
    detected.dhcp.enable = false;
    detected.fingerprint.enable = false;
  };

  # trezor-udev-rules assigns the device to this group, which only services.trezord creates.
  users.groups.trezord = { };

  services = {
    fwupd.enable = true;
    ucodenix.enable = true;

    # Epson L3250 printer.
    printing = {
      enable = true;
      drivers = [ pkgs.epson-escpr ];
    };

    # iPhone USB tethering.
    usbmuxd.enable = true;

    udev.packages = [
      pkgs.brightnessctl
      # Trezor Suite bundles its own bridge and only needs USB access.
      pkgs.trezor-udev-rules
    ];
  };

  boot = {
    kernelModules = [ "ipheth" ];

    # L14 quirks from nixos-hardware (lenovo/thinkpad/l14/amd).
    kernelParams = [
      "microcode.amd_sha_check=off"
      "acpi_backlight=native"
    ];
  };

  systemd.services.chime = {
    description = "Boot chime";
    wants = [ "sound.target" ];
    after = [ "sound.target" ];
    wantedBy = [ "multi-user.target" ];
    restartIfChanged = false;

    serviceConfig = {
      Type = "oneshot";
      # Stays active after boot, so a switch does not play it again.
      RemainAfterExit = true;
      ExecStartPre = [
        "${amixer} Master 100% unmute"
        "${amixer} Speaker 100% unmute"
      ];
      ExecStart = "${pkgs.alsa-utils}/bin/aplay -c 2 -D plughw:1,0 ${./chime.wav}";
    };
  };

  environment = {
    persistence."/persist".directories = [
      "/var/lib/cups"
      "/var/lib/fwupd"
    ];

    systemPackages = with pkgs; [
      brightnessctl
      libimobiledevice
      ifuse
      radeontop
      libva-utils
    ];
  };
}
