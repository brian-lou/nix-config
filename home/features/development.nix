{ pkgs, lib, target, ... }:
{
  home.packages = with pkgs; [
    nodejs_24
    pnpm_10
    gh
    uv
    (pkgs.callPackage ../../packages/awscli2.nix { })
    bun
  ] ++ lib.optional (target != "Gigabook") pkgs.mise;
}
