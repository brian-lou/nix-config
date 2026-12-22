{ lib, target, ... }:
{
  system.defaults = {
    dock = {
      tilesize = 42;
    } // lib.optionalAttrs (target == "Gigabook") {
      autohide = false;
      show-recents = true;
      persistent-apps = [
        "/Applications/1Password.app"
        "/Applications/Google Chrome.app"
        "/Applications/Slack.app"
        "/Applications/Discord.app"
        "/System/Applications/Messages.app"
        "/System/Applications/Utilities/Terminal.app"
        "/Applications/Visual Studio Code.app"
        "/Applications/T3 Code (Beta).app"
        "/Applications/Spotify.app"
        "/System/Applications/System Settings.app"
        "/Applications/Tailscale.app"
      ];
    };
    finder.FXPreferredViewStyle = "clmv";
  };
}
