{ config, pkgs, ... }:
{
  services.tailscale.enable = true;

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "tailnet-check";
      runtimeInputs = [ config.services.tailscale.package pkgs.jq ];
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
