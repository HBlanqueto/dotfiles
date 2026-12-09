{ pkgs, ... }:

{
  boot = {
    loader.efi.canTouchEfiVariables = true;

    # Secure Boot with own keys.
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 4;
      autoGenerateKeys.enable = true;
      autoEnrollKeys = {
        enable = true;
        autoReboot = false;
      };
    };

    consoleLogLevel = 3;

    initrd.systemd.emergencyAccess = true;

    plymouth = {
      enable = true;
      theme = "spinner";
    };

    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    kernel.sysctl = {
      "kernel.nmi_watchdog" = 0;
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "net.core.default_qdisc" = "cake";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
  };

  environment = {
    persistence."/persist".directories = [ "/var/lib/sbctl" ];

    systemPackages = with pkgs; [
      sbctl
      efibootmgr
    ];
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
    enableUserSlices = true;
    enableSystemSlice = true;
    settings.OOM.DefaultMemoryPressureDurationSec = "20s";
  };
}
