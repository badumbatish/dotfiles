{
  description = "jjasmine home-manager config";

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Separate, newer nixpkgs pin used only for fast-moving packages (currently
    # claude-code), so they can be bumped with `nix flake update nixpkgs-claude`
    # without rebuilding the whole profile.
    # Tracks nixpkgs master (not nixos-unstable) since claude-code is unfree, so
    # Hydra never caches it anyway, and master gets version bumps days earlier.
    nixpkgs-claude.url = "github:NixOS/nixpkgs/master";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Discord + Vencord with plugins declared in Nix (modules/common/discord.nix).
    # It packages its own Discord build rather than nixpkgs' `discord`.
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-packages.follows = "nixpkgs";
      inputs.nixpkgs-ci.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # One base16 palette, wallpaper and font set for the Linux desktop
    # (modules/linux/stylix.nix). Linux-only: imported for jjasmine-linux.
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixpkgs-claude, home-manager, nur, nixcord, stylix, ... }:
    let
      # `platformModules` are added on top of the modules every machine gets.
      mkHome =
        system: homeDirectory: platformModules:
        let
          # claude-code is unfree, so the secondary nixpkgs needs its own
          # allowUnfree; home.nix's `nixpkgs.config` only applies to `pkgs`.
          pkgsClaude = import nixpkgs-claude {
            inherit system;
            config.allowUnfree = true;
          };
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              nur.overlays.default
              (final: prev: { inherit (pkgsClaude) claude-code; })
            ];
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./home.nix
            ./modules/common
            nixcord.homeModules.nixcord
            { home.homeDirectory = homeDirectory; }
          ] ++ platformModules;
        };
    in
    {
      homeConfigurations = {
        # The MacBook gets only the everyday essentials (modules/common): dev
        # work happens on Linux, so toolchains and the desktop stay out of it.
        "jjasmine-darwin" = mkHome "aarch64-darwin" "/Users/jjasmine" [ ];
        "jjasmine-linux" = mkHome "x86_64-linux" "/home/jjasmine" [
          ./modules/linux
          stylix.homeModules.stylix
        ];
      };

      nixosConfigurations."nixos" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./nixos/configuration.nix
          # Safe to import unconditionally: the mounts are guarded by systemd
          # conditions and are skipped on a host without the second NVMe.
          ./nixos/build-cache.nix
        ];
      };
    };
}
