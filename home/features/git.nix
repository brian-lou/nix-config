{ config, lib, pkgs, ... }:
let
  # https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints
  githubHosts = pkgs.writeText "github-known-hosts" ''
    github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
  '';
in
{
  programs.git = {
    enable = true;
    settings = {
      user.useConfigOnly = true;
      gpg.format = "ssh";
      gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
      include.path = "~/.config/git/local";
    };
  };

  xdg.configFile."git/config".target = "${config.home.homeDirectory}/.gitconfig";

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      IdentityFile = "~/.ssh/github_identity";
      IdentitiesOnly = true;
      GlobalKnownHostsFile = [
        "/etc/ssh/ssh_known_hosts"
        "/etc/ssh/ssh_known_hosts2"
        githubHosts
      ];
    };
  };

  # git-secrets preserves migrated key names and can run after activation.
  # Resolve the path locally so no private key enters the Nix store.
  home.activation.githubIdentity = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    localGit="$HOME/.config/git/local"
    if signingKey=$(${config.programs.git.package}/bin/git config --file "$localGit" --path --get user.signingkey); then
      githubKey=''${signingKey%.pub}
    else
      githubKey="$HOME/.ssh/git_signing"
    fi
    githubLink="$HOME/.ssh/github_identity"
    if [[ ! $githubKey =~ ^"$HOME/.ssh/"[a-zA-Z0-9_-]+$ || $githubKey == "$githubLink" ]]; then
      echo "Expected a Git signing key directly under ~/.ssh." >&2
      exit 1
    fi
    if [[ -e $githubLink && ! -L $githubLink ]]; then
      echo "Refusing to overwrite $githubLink." >&2
      exit 1
    fi
    run ln -sfnT "$githubKey" "$githubLink"
  '';
}
