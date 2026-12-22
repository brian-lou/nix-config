# Brian’s Mac setup

One nix-darwin and Home Manager configuration for Apple Silicon Macs.
Use the local administrator account `brian` on macOS 15 or newer.
Back up your settings before the first switch.
If Tailscale.app is installed, [migrate it locally](#switching-from-the-app)
before running setup.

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

On trusted Macs, [restore Git signing from 1Password](docs/secrets.md)
with `~/nix-config/scripts/git-secrets restore`. If 1Password CLI integration
is already enabled, you can pass `--restore-git` to setup. Skip both on the burner.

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
settings on the Mac that used them. New Macs start without a Git identity
unless you opt into recovery. Other logins remain local. The configuration
does not enable Remote Login, start an agent or change sleep settings.

## Tailscale

Every Mac runs `tailscaled` as a launch daemon before login. There is no
Dock or menu bar icon. Setup checks the daemon without enrolling the Mac.

In a new terminal, run `tailscale status --peers=false`. If already
connected, use `tailnet-check` to confirm the network. Otherwise, after
approval, use **one** of these commands and open the login link.

- On a trusted Mac, run `sudo tailscale up`.
- On the burner, run `sudo tailscale up --shields-up --accept-routes=false`
  for the first connection. Verify the local preferences with
  `tailnet-check --policy-only`.

Keep the burner disconnected until
the tailnet admin confirms that the burner can initiate connections only to
the approved two Macs and ports, and that no peer can initiate a connection
to the burner. The local check cannot verify the tailnet policy.

### Switching from the app

Work at the Mac itself. Quitting the app disconnects Tailscale and can
interrupt remote access. Setup stops if it detects the app or its extension.

1. Quit Tailscale. [Remove the app in Finder](https://tailscale.com/docs/features/client/uninstall)
   and approve removal of its network extension when prompted.
2. Permanently delete Tailscale.app from the Trash and
   [restart the Mac](https://tailscale.com/docs/concepts/macos-variants).
3. Run setup, then sign in as above. The daemon may need fresh device approval.
   If an old app wrapper still shadows the CLI, use
   `/run/current-system/sw/bin/tailscale` directly.

## Review without activating

```sh
nix flake check --no-build --no-update-lock-file
nix build --no-update-lock-file .#darwinConfigurations.mac.system
```
