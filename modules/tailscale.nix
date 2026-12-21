{ config, host, lib, pkgs, target, ... }:
let
  burner = target == "Burner";
  home = config.users.users.${config.system.primaryUser}.home;
  cli = if host.desktop then "/Applications/Tailscale.app/Contents/MacOS/Tailscale"
        else "${config.services.tailscale.package}/bin/tailscale";
in
{
  # The standalone app uses a pkg installer, so skip it when already present.
  homebrew.extraConfig = lib.optionalString host.desktop ''
    cask "tailscale-app" unless File.directory?("/Applications/Tailscale.app")
  '';

  services.tailscale.enable = !host.desktop;

  system.defaults.CustomUserPreferences = lib.mkIf burner {
    "${home}/Library/Preferences/io.tailscale.ipn.macsys.plist" = {
      AllowIncomingConnections = "never";
      UseTailscaleSubnets = "never";
    };
  };

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "tailnet-check";
      runtimeInputs = [ pkgs.jq ];
      text = ''
        export TAILSCALE_BE_CLI=1
        ${lib.optionalString burner ''
          policy=$("${cli}" syspolicy list --json)
          if ! jq -e '
            .Settings.AllowIncomingConnections.Value == "never" and
            .Settings.UseTailscaleSubnets.Value == "never"
          ' <<< "$policy" >/dev/null; then
            echo "Burner restrictions missing. Stay disconnected and check Tailscale system policies." >&2
            exit 1
          fi
          echo "Burner blocks incoming Tailscale connections and subnet routes."
          if [[ "''${1:-}" == --policy-only ]]; then
            exit 0
          fi
        ''}
        status=$("${cli}" status --json --peers=false)
        if ! tailnet=$(jq -er '
          select(.BackendState == "Running" and .Self.Online) | .CurrentTailnet.Name
        ' <<< "$status"); then
          echo "No active Tailscale connection." >&2
          exit 1
        fi
        echo "${target} is online on $tailnet."
      '';
    })
  ];
}
