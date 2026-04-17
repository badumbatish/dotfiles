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
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      mkHome =
        system: homeDirectory:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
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
    };
}
