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
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, nur, ... }:
    let
      mkHome =
        system: homeDirectory:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ nur.overlays.default ];
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./home.nix
            { home.homeDirectory = homeDirectory; }
          ];
        };
    in
    {
      homeConfigurations = {
        "jjasmine-darwin" = mkHome "aarch64-darwin" "/Users/jjasmine";
        "jjasmine-linux" = mkHome "x86_64-linux" "/home/jjasmine";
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
