{
  description = "NixOS dotfiles.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Toolchain of the custom kernel. `rebuild-nixos update-*` leaves it alone so the kernel is not
    # rebuilt on every nixpkgs bump; refresh it with `nix flake update nixpkgs-kernel`.
    nixpkgs-kernel.url = "github:nixos/nixpkgs/nixos-unstable";

    home.url = "github:nix-community/home-manager";
    home.inputs.nixpkgs.follows = "nixpkgs";

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home";
    };

    ucodenix.url = "github:e-tho/ucodenix";

    lanzaboote.url = "github:nix-community/lanzaboote";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs";

    claude-desktop.url = "github:aaddrick/claude-desktop-debian";
    claude-desktop.inputs.nixpkgs.follows = "nixpkgs";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    malaysia.url = "github:HBlanqueto/malaysia/the-culling-branch";
    malaysia.inputs.nixpkgs.follows = "nixpkgs";

    fushi.url = "github:HBlanqueto/fushi";
    fushi.inputs.nixpkgs.follows = "nixpkgs";

    malaysia-icon-theme.url = "github:HBlanqueto/malaysia-icon-theme";
    malaysia-icon-theme.flake = false;
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      nixosConfigurations.ThinkPad-L14-Gen2 = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          theme = import ./theme.nix;
        };
        modules = [
          inputs.impermanence.nixosModules.impermanence
          inputs.ucodenix.nixosModules.default
          inputs.lanzaboote.nixosModules.lanzaboote
          inputs.home.nixosModules.home-manager
          inputs.nix-index-database.nixosModules.default
          ./system/boot.nix
          ./system/storage.nix
          ./hardware/kernel/l14g2
          ./system/nix.nix
          ./system/desktop.nix
          ./system/malaysia.nix
          ./system/fonts.nix
          ./system/audio.nix
          ./system/network.nix
          ./system/devices.nix
          ./system/shell.nix
          ./system/locale.nix
          ./system/users.nix
        ];
      };

      packages.x86_64-linux.rebuild-nixos = pkgs.callPackage ./packages/rebuild-nixos.nix { };

      formatter.x86_64-linux = pkgs.nixfmt;

      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          nixfmt
          statix
          deadnix
          nil
        ];
      };
    };
}
