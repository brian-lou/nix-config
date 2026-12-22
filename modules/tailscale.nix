{ config, pkgs, ... }:
{
  services.tailscale.enable = true;

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "tailnet-check";
      runtimeInputs = [ config.services.tailscale.package pkgs.jq ];
      text = ''
        if [[ "''${1:-}" == --policy-only ]]; then
          if ! tailscale debug prefs | jq -e '.ShieldsUp == true and .RouteAll == false' >/dev/null; then
            echo "Incoming connections and subnet routes must both be disabled." >&2
            exit 1
          fi
          echo "Incoming Tailscale connections and subnet routes are disabled."
          exit 0
        fi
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
