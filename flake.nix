{
  description = "Brian's Apple Silicon Mac setup";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nix-darwin, home-manager, sops-nix, ... }:
    let
      mkMac = useTailscaleApp: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit useTailscaleApp; };
        modules = [
          ./modules/mac.nix
          ./modules/macos.nix
          ./modules/homebrew.nix
          ./modules/tailscale.nix
          sops-nix.darwinModules.sops
          ./modules/secrets.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-nix";
            home-manager.users.brian = import ./home/brian.nix;
          }
        ];
      };
    in {
      darwinConfigurations = rec {
        mac = mkMac false;
        macbook = mkMac true;
        mac-ssh = mac.extendModules { modules = [ ./modules/tailnet-ssh.nix ]; };
        macbook-ssh = macbook.extendModules { modules = [ ./modules/tailnet-ssh.nix ]; };
      };
    };
}
