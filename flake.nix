{
  description = "Brian's Apple Silicon Macs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, nix-darwin, home-manager, sops-nix, ... }:
    let
      inherit (nixpkgs) lib;
      mkMac = target: host: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit target host; };
        modules = [
          ./modules/mac.nix
          ./modules/homebrew.nix
          ./modules/tailscale.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-nix";
            home-manager.extraSpecialArgs = {
              inherit target;
              gitSigningKey = host.gitSigningKey or null;
            };
            home-manager.users.brian = import ./home/brian.nix;
          }
        ] ++ lib.optional host.desktop ./modules/macos.nix
          ++ lib.optionals (host ? secrets) [
            sops-nix.darwinModules.sops
            ./modules/secrets.nix
          ];
      };
    in {
      darwinConfigurations = builtins.mapAttrs mkMac (import ./hosts);
    };
}
