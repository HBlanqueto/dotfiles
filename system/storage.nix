# Btrfs subvolumes by label (inside LUKS when `encrypted`), root rollback on every boot and the persisted state.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # This laptop was installed without LUKS. install.sh creates LUKS and sets this to true.
  encrypted = false;

  btrfs = {
    device = "/dev/disk/by-label/nixos";
    fsType = "btrfs";
  };

  subvol =
    name: extra:
    [
      "subvol=${name}"
      "noatime"
      "compress=zstd"
      # The label only appears once the passphrase is typed; the default gives up after 90 s.
      "x-systemd.device-timeout=0"
    ]
    ++ extra;
in
{
  boot.initrd = {
    # Not pulled in by default; without it dm-crypt binds the slow generic AES at unlock.
    availableKernelModules = lib.optional encrypted "aesni_intel";

    luks.devices.cryptroot = lib.mkIf encrypted {
      device = "/dev/disk/by-partlabel/luks";
      allowDiscards = true;
    };

    systemd = {
      initrdBin = with pkgs; [
        coreutils
        btrfs-progs
        findutils
        util-linux
        gawk
        e2fsprogs
      ];

      services.rollback = {
        wantedBy = [ "initrd.target" ];
        before = [ "sysroot.mount" ];
        requires = [ "dev-disk-by\\x2dlabel-nixos.device" ];
        after = [
          "dev-disk-by\\x2dlabel-nixos.device"
          "systemd-cryptsetup@cryptroot.service"
        ];
        unitConfig.DefaultDependencies = "no";
        serviceConfig.Type = "oneshot";
        script = builtins.readFile ./snapshot.sh;
      };
    };
  };

  fileSystems = {
    "/" = btrfs // {
      options = subvol "@rootfs" [ ];
    };
    "/nix" = btrfs // {
      options = subvol "@nix" [ ];
    };
    "/home" = btrfs // {
      options = subvol "@home" [
        "nodev"
        "nosuid"
      ];
    };
    "/persist" = btrfs // {
      neededForBoot = true;
      options = subvol "@persist" [
        "nodev"
        "nosuid"
      ];
    };
    "/var/log" = btrfs // {
      options = subvol "@log" [
        "nodev"
        "nosuid"
        "noexec"
      ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/BOOT";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  environment.persistence."/persist" = {
    hideMounts = true;

    directories = [
      "/var/lib/bluetooth"
      "/var/lib/nixos"
      "/var/lib/systemd/timers"
      "/var/lib/systemd/backlight"
      "/var/lib/NetworkManager"
      "/var/lib/power-profiles-daemon"
      "/etc/NetworkManager/system-connections"
      "/var/lib/AccountsService"
    ];

    files = [
      "/etc/machine-id"
      "/var/lib/systemd/credential.secret"
    ];
  };

  system.activationScripts = {
    systemCredentialSecret = {
      deps = [ "specialfs" ];
      text = ''
        # systemd-creds needs a regular 4112-byte file; let `systemd-creds setup` create it.
        if [ -L /var/lib/systemd/credential.secret ]; then
            rm -f /var/lib/systemd/credential.secret
        fi
        if [ ! -e /persist/var/lib/systemd/credential.secret ]; then
            mkdir -p /persist/var/lib/systemd
            SYSTEMD_CREDENTIAL_SECRET=/persist/var/lib/systemd/credential.secret \
                ${config.systemd.package}/bin/systemd-creds setup
        fi
      '';
    };

    persist-files.deps = [ "systemCredentialSecret" ];
  };
}
