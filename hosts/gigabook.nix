{ ... }:
{
  imports = [
    ../modules/homebrew.nix
    ../modules/macos.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = 6;
  system.primaryUser = "brian";
  users.users.brian.home = "/Users/brian";
  programs.zsh.enable = true;
}
