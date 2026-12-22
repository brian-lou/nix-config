{ config, lib, pkgs, ... }:
let
  daemon = config.services.tailscale.enable;
  cli = if daemon then "${config.services.tailscale.package}/bin/tailscale"
        else "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
in
{
  # Preserve a running daemon across upgrades without installing a second client.
  services.tailscale.enable = builtins.pathExists "/Library/LaunchDaemons/com.tailscale.tailscaled.plist";
  homebrew.extraConfig = lib.optionalString (!daemon) ''
    cask "tailscale-app" unless File.directory?("/Applications/Tailscale.app")
  '';

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "tailnet-check";
      runtimeInputs = [ pkgs.jq ];
      text = ''
        export TAILSCALE_BE_CLI=1
        if [[ "''${1:-}" == --policy-only ]]; then
          policy=$("${cli}" syspolicy list --json)
          if ! jq -e '
            .Settings.AllowIncomingConnections.Value == "never" and
            .Settings.UseTailscaleSubnets.Value == "never"
          ' <<< "$policy" >/dev/null; then
            echo "Incoming connections and subnet routes must both be disabled." >&2
            exit 1
          fi
          echo "Incoming Tailscale connections and subnet routes are disabled."
          exit 0
        fi
        status=$("${cli}" status --json --peers=false)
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
