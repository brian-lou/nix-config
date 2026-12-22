# Brian’s Mac setup

One nix-darwin and Home Manager configuration for Apple Silicon Macs.
Use the local administrator account `brian` on macOS 15 or newer.
Back up your settings before the first switch.

## Install

If Git is unavailable, run `xcode-select --install` and finish the Apple
installer first. Then run this in Terminal.

```sh
git clone https://github.com/brian-lou/nix-config.git ~/nix-config && ~/nix-config/scripts/setup
```

The public clone needs no GitHub login. Setup installs missing Homebrew and
upstream Nix, builds the locked configuration, installs missing apps,
activates it and checks a fresh login shell. Follow the administrator and
macOS prompts. The Dock restarts. Open a new terminal when setup finishes.

If an earlier installer copied a snapshot into `~/nix-config`, move that
folder aside before cloning. Keep a backup of local edits. If the folder is
already a Git clone, update it in place.

```sh
cd ~/nix-config && git pull --ff-only && ./scripts/setup
```

The `rebuild` alias reapplies the current checkout. It does not pull
updates. Use `./scripts/doctor` for local checks. Avoid `darwin-rebuild check`
with this pinned release because it can activate the system.

## What it manages

- [Nix developer tools](home/features/development.nix), Git, [Zsh and aliases](home/features/zsh.nix)
- [Homebrew packages and apps](modules/homebrew.nix), [Dock and Finder](modules/macos.nix)
- [Tailscale](modules/tailscale.nix) and the SOPS tools

Home Manager backs up existing shell startup files and Git config as
`*.before-nix`. Setup preserves the previous Home Manager author and signing
settings on the Mac that used them. New Macs start without a Git identity.
[Signing, logins and secrets](docs/secrets.md) stay local. The configuration
does not enable Remote Login, start an agent or change sleep settings.

## Tailscale

A fresh Mac gets the standalone app. Setup preserves an existing nix-darwin
`tailscaled` service so an always-on Mac keeps its pre-login connection.
Use the setup script for rebuilds. It checks for the existing launch daemon
with `--impure`. A pure build only sees the default app configuration.

After approval, sign in from the app, or run `sudo tailscale up` on a Mac
with the background service. Verify the connected network with `tailnet-check`.

On a burner, **before signing in**, restrict the standalone app locally.
Open it and approve the extension, then verify the policies.

```sh
defaults write ~/Library/Preferences/io.tailscale.ipn.macsys.plist AllowIncomingConnections -string never
defaults write ~/Library/Preferences/io.tailscale.ipn.macsys.plist UseTailscaleSubnets -string never
tailnet-check --policy-only
```

These preferences apply only to the current Mac. Stay disconnected until
the tailnet admin confirms that the burner can initiate connections only to
the approved two Macs and ports, and that no peer can initiate a connection
to the burner. The local check cannot verify the tailnet policy.

## Review without activating

```sh
nix flake check --no-build --no-update-lock-file
nix build --impure --no-update-lock-file .#darwinConfigurations.mac.system
```
