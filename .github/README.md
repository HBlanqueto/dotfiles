# nixdots

Install from the NixOS live ISO. The script asks for the disk to erase, the user password and the
disk passphrase (LUKS, asked at every boot).

```shell
nix-shell -p git --run "git clone --depth 1 https://github.com/HBlanqueto/dotfiles"
./dotfiles/install.sh
```

The system lives in `system/` and the user in `home/`. On other hardware, regenerate the hardware
report first:
`sudo nix --extra-experimental-features "nix-command flakes" run nixpkgs#nixos-facter -- -o dotfiles/hardware/facter.json`.
Apply changes with `rebuild-nixos sw`. The password hash is `/persist/secrets/passwd.hash`.

The installer sets `encrypted = true` in `system/storage.nix`; commit that change on the new machine.
