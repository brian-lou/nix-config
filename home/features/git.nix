{ config, ... }:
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
}
