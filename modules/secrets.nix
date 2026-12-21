{ host, target, lib, pkgs, ... }:
{
  environment.systemPackages = [ pkgs.age pkgs.sops ];

  sops = {
    age.keyFile = "/var/db/sops-nix/age.key";
    age.generateKey = false;
    age.sshKeyPaths = [ ];
    gnupg.sshKeyPaths = [ ];

    secrets = lib.genAttrs host.secrets (name: {
      sopsFile = ../secrets + "/${target}.enc.yaml";
      owner = "brian";
      mode = "0400";
    });
  };
}
