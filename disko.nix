# Standalone disko disk layout: ESP + LUKS2 + btrfs subvolumes.
{
  device,
  luksPasswordFile,
  ...
}:
let
  subvolume = mountpoint: {
    inherit mountpoint;
    mountOptions = [
      "noatime"
      "compress=zstd"
    ];
  };
in
{
  disko.devices.disk.main = {
    type = "disk";
    inherit device;

    content = {
      type = "gpt";

      partitions = {
        ESP = {
          type = "EF00";
          size = "1G";

          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            extraArgs = [
              "-n"
              "BOOT"
            ];
            mountOptions = [
              "fmask=0077"
              "dmask=0077"
            ];
          };
        };

        luks = {
          size = "100%";
          # GPT partition name; storage.nix opens /dev/disk/by-partlabel/luks.
          label = "luks";

          content = {
            type = "luks";
            name = "cryptroot";
            passwordFile = luksPasswordFile;
            settings.allowDiscards = true;
            extraFormatArgs = [
              "--type"
              "luks2"
            ];

            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos"
              ];

              subvolumes = {
                "@rootfs" = subvolume "/";
                "@nix" = subvolume "/nix";
                "@home" = subvolume "/home";
                "@persist" = subvolume "/persist";
                "@log" = subvolume "/var/log";
              };

              postCreateHook = ''
                MNTPOINT=$(mktemp -d)
                mount "$device" "$MNTPOINT" -o subvol=/
                btrfs subvolume snapshot -r "$MNTPOINT/@rootfs" "$MNTPOINT/@rootfs-blank"
                umount "$MNTPOINT"
                rmdir "$MNTPOINT"
              '';
            };
          };
        };
      };
    };
  };
}
