{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
    taps = [ "stripe/stripe-cli" ];
    brews = [
      "cloudflared"
      "colima"
      "direnv"
      "docker"
      "docker-buildx"
      "docker-compose"
      "ffmpeg"
      "htop"
      "libb2"
      "libpq"
      "mole"
      "nvm"
      "openssl@3"
      "opentofu"
      "pscale"
      "pyenv"
      "ripgrep"
      "sqlite"
      "stripe/stripe-cli/stripe"
      "tcl-tk@8"
      "temporal"
      "watch"
      "xz"
      "zlib"
    ];
    casks = [
      "1password-cli"
      "codex"
      "gcloud-cli"
      "ngrok"
      "session-manager-plugin"
      "maccy"
      "t3-code"
    ];
    # macOS can block Homebrew from adopting manually installed app bundles.
    extraConfig = ''
      cask "google-chrome" unless File.directory?("/Applications/Google Chrome.app")
      cask "slack" unless File.directory?("/Applications/Slack.app")
      cask "visual-studio-code" unless File.directory?("/Applications/Visual Studio Code.app")
      cask "1password" unless File.directory?("/Applications/1Password.app")
      cask "discord" unless File.directory?("/Applications/Discord.app")
      cask "spotify" unless File.directory?("/Applications/Spotify.app")
    '';
  };
}
