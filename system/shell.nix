{ pkgs, inputs, ... }:

{
  programs = {
    fish = {
      enable = true;
      shellAliases = {
        delgen = "sudo nix-collect-garbage --delete-older-than 1d";
        rebuild-now = "rebuild-nixos sw";
        rebuild-boot = "rebuild-nixos rb";
        update-switch = "rebuild-nixos update-sw";
        update-boot = "rebuild-nixos update-rb";
      };
    };

    nix-index-database.comma.enable = true;
  };

  environment = {
    binsh = "${pkgs.dash}/bin/dash";

    systemPackages = with pkgs; [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.rebuild-nixos

      wget
      curl

      unzip
      tree
      jq
    ];
  };
}
