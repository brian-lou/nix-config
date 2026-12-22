{ config, lib, pkgs, useTailscaleApp, ... }:
let
  port = "2222";
  # Tailscale.app starts its GUI when launchd is its direct parent.
  serve = {
    script = ''
      /run/current-system/sw/bin/tailscale serve --tcp=22 tcp://127.0.0.1:${port}
      exit $?
    '';
    serviceConfig = {
      KeepAlive = true;
      ThrottleInterval = 15;
    };
  };
  sshdConfig = pkgs.writeText "tailnet-sshd_config" ''
    UsePAM yes
    Include /etc/ssh/crypto.conf
    AllowUsers ${config.system.primaryUser}
    PermitRootLogin no
    AuthenticationMethods publickey
    PubkeyAuthentication yes
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthorizedKeysFile .ssh/authorized_keys_tailnet
    Subsystem sftp internal-sftp
  '';
in
{
  services.openssh.enable = false;

  launchd.user.agents.tailnet-ssh = lib.mkIf useTailscaleApp serve;
  launchd.daemons.tailnet-ssh = lib.mkIf (!useTailscaleApp) serve;

  # launchd owns the listening socket when sshd runs in inetd mode.
  launchd.daemons.tailnet-sshd.serviceConfig = {
    ProgramArguments = [ "/usr/sbin/sshd" "-i" "-f" "${sshdConfig}" ];
    inetdCompatibility.Wait = false;
    Sockets.Listeners = {
      SockNodeName = "127.0.0.1";
      SockServiceName = port;
    };
  };
}
