{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.age pkgs.sops ];

  sops = {
    age.keyFile = "/var/db/sops-nix/age.key";
    age.generateKey = false;
    age.sshKeyPaths = [ ];
    gnupg.sshKeyPaths = [ ];
  };
}
