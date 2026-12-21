{ config, gitSigningKey, ... }:
let
  home = config.home.homeDirectory;
in
{
  programs.git = {
    enable = true;
    settings = if gitSigningKey != null then {
      user = {
        name = "Brian Lou";
        email = "brian@generaltranslation.com";
        signingKey = "${home}/.ssh/${gitSigningKey}";
      };
      commit.gpgSign = true;
      gpg = {
        format = "ssh";
        ssh = {
          program = "ssh-keygen";
          allowedSignersFile = "${home}/.ssh/allowed_signers";
        };
      };
    } else {
      user.useConfigOnly = true;
    };
  };

  xdg.configFile."git/config".target = "${home}/.gitconfig";
}
