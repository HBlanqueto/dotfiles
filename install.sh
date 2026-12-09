#!/usr/bin/env bash
# Install this system from the NixOS live ISO. It erases the disk you choose.
set -euo pipefail

self=$(readlink -f -- "$0")
[ "$(id -u)" -eq 0 ] || exec sudo -- "$self" "$@"
cd "$(dirname -- "$self")"
export NIX_CONFIG="experimental-features = nix-command flakes"

lsblk -d -o NAME,SIZE,MODEL,TRAN
read -rp "Disk to erase (e.g. nvme0n1): " disk
disk="/dev/${disk#/dev/}"
[ -b "$disk" ] || { echo "$disk is not a disk." >&2; exit 1; }
read -rp "Type the name again to erase ALL of $disk: " again
[ "/dev/${again#/dev/}" = "$disk" ] || { echo "Names differ, nothing done." >&2; exit 1; }

# The installed system uses the latam layout; type the passwords with the same one.
loadkeys la-latin1 2>/dev/null || echo "Could not set the latam layout: use only letters and digits." >&2

read -rsp "User password: " pw; echo
read -rsp "User password again: " pw2; echo
[ -n "$pw" ] && [ "$pw" = "$pw2" ] || { echo "Passwords are empty or differ, nothing done." >&2; exit 1; }
hash=$(nix run nixpkgs#mkpasswd -- -m yescrypt --stdin <<<"$pw")
unset pw pw2

read -rsp "Disk passphrase (asked at every boot): " luks; echo
read -rsp "Disk passphrase again: " luks2; echo
[ -n "$luks" ] && [ "$luks" = "$luks2" ] || { echo "Passphrases are empty or differ, nothing done." >&2; exit 1; }
keyfile=$(umask 077; mktemp -p /dev/shm)
trap 'rm -f "$keyfile"' EXIT
printf %s "$luks" >"$keyfile"
unset luks luks2

sed -i 's/encrypted = false;/encrypted = true;/' system/storage.nix
grep -q 'encrypted = true;' system/storage.nix || { echo "Could not enable LUKS in system/storage.nix." >&2; exit 1; }

nix run github:nix-community/disko/v1.13.0 -- \
  --mode destroy,format,mount --argstr device "$disk" --argstr luksPasswordFile "$keyfile" disko.nix
rm -f "$keyfile"

install -d -m 711 /mnt/persist/secrets
install -m 600 /dev/stdin /mnt/persist/secrets/passwd.hash <<<"$hash"

nixos-install --root /mnt --flake .#ThinkPad-L14-Gen2 --no-root-passwd
echo "Done. Remove the USB and reboot."
