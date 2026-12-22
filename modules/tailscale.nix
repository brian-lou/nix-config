{ config, lib, pkgs, useTailscaleApp, ... }:
let
  appCli = pkgs.writeShellScriptBin "tailscale" ''
    export TAILSCALE_BE_CLI=1
    exec /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"
  '';
  cli = if useTailscaleApp then appCli else config.services.tailscale.package;
in
{
  services.tailscale.enable = !useTailscaleApp;

  # The first brew pass precedes removal of an older Nix daemon during activation.
  homebrew.extraConfig = lib.mkIf useTailscaleApp ''
    unless File.directory?("/Applications/Tailscale.app") || File.exist?("/Library/LaunchDaemons/com.tailscale.tailscaled.plist")
      cask "tailscale-app"
    end
  '';
  system.defaults.CustomUserPreferences = lib.mkIf useTailscaleApp {
    "io.tailscale.ipn.macsys".TailscaleStartOnLogin = true;
  };

  environment.systemPackages = lib.optional useTailscaleApp appCli ++ [
    (pkgs.writeShellApplication {
      name = "tailnet-check";
      runtimeInputs = [ cli pkgs.jq ];
      text = ''
        status=$(tailscale status --json --peers=false)
        if ! tailnet=$(jq -er '
          select(.BackendState == "Running" and .Self.Online) | .CurrentTailnet.Name
        ' <<< "$status"); then
          echo "No active Tailscale connection." >&2
          exit 1
        fi
        echo "Online on $tailnet."
      '';
    })
  ];
}
