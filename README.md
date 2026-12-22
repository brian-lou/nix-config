# Brian’s Mac setup

One nix-darwin and Home Manager configuration for Apple Silicon Macs.
Use the local administrator account `brian` on macOS 15 or newer.
Back up your settings before the first switch.
Setup selects the Tailscale client from the Mac model. Work locally when
[switching clients](#tailscale) because the connection can drop.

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
- [VS Code settings, keyboard shortcuts and extensions](dotfiles/vscode) for the default profile

Home Manager backs up existing shell startup files, Git config and VS Code
settings and shortcuts as `*.before-nix`. It links both VS Code files to
`~/nix-config/dotfiles/vscode`, so edits in VS Code show up in `git diff`.
Review them for private values before committing.

Setup installs missing [VS Code extensions](dotfiles/vscode/extensions.txt)
from the Marketplace. VS Code handles updates. Removing an ID from the list
leaves installed copies in place. To install just the missing extensions,
run `~/nix-config/scripts/vscode-extensions`.

Setup preserves the previous Home Manager author and signing
settings on the Mac that used them. New Macs start without a Git identity
unless you opt into recovery. Other logins remain local. The configuration
does not enable Remote Login, start an agent or change sleep settings.

## Tailscale

The same setup command detects the model with [mac-target](scripts/mac-target).
Both clients support direct connections to your other Macs. Setup leaves
exit-node settings alone. By default, every Mac uses its own internet
connection and none routes internet traffic for the others.

- **MacBooks** use the standalone Tailscale app. Setup keeps the existing
  app or installs it, enables launch at login, and opens it. Approve any
  network extension prompts and sign in from the menu bar. Switching from
  the previous Nix daemon can disconnect Tailscale and require a new login.
- **Mac mini and other desktops** run `tailscaled` as a system service. After
  setup, open a new terminal and run `tailscale status --peers=false`.
  If signed out, run `sudo tailscale up`. FileVault can require unlocking
  the disk before macOS starts the service.

Sign into the same tailnet. Run `tailnet-check` to confirm the connection.
If you previously enabled Shields Up, `sudo tailscale set --shields-up=false`
allows incoming connections permitted by the tailnet policy.

### Switching a desktop from the app to the daemon

Work at the Mac itself. Quitting the app disconnects Tailscale and can
interrupt remote access. Setup checks for the app and its network extension.

1. Quit Tailscale. [Remove the app in Finder](https://tailscale.com/docs/features/client/uninstall)
   and approve removal of its network extension when prompted.
2. Permanently delete Tailscale.app from the Trash and
   [restart the Mac](https://tailscale.com/docs/concepts/macos-variants).
3. Run setup, then sign in as above. The daemon may need fresh device approval.
   If an old app wrapper still shadows the CLI, use
   `/run/current-system/sw/bin/tailscale` directly.

If setup still stops after restarting, run `./scripts/doctor --preflight`.
It reports the remaining app path or extension state. If the extension is
still enabled, turn off Tailscale under **System Settings → General →
Login Items & Extensions → Network Extensions**. Setup ignores terminated
and disabled extension records.

## Review without activating

```sh
nix flake check --no-build --no-update-lock-file
nix build --no-update-lock-file ".#darwinConfigurations.$(./scripts/mac-target).system"
```
