{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
    taps = [ "daytonaio/cli" "stripe/stripe-cli" ];
    brews = [
      "cloudflared"
      "colima"
      "daytonaio/cli/daytona"
      "direnv"
      "docker"
      "docker-buildx"
      "docker-compose"
      "gh"
      "htop"
      "libb2"
      "libpq"
      "nvm"
      "openssl@3"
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
      "codex"
      "gcloud-cli"
      "maccy"
      "ngrok"
      "session-manager-plugin"
    ];
  };
}
