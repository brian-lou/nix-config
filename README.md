# nix-config

Brian Lou's Apple Silicon Mac configuration, prepared from Gigabook.
Nothing has been installed or activated on the source Mac.

Uses [nix-darwin](https://github.com/nix-darwin/nix-darwin) and
[Home Manager](https://nix-community.github.io/home-manager/), with matching
26.05 release branches. The lock file still needs to be generated and
committed after the first successful validation run. Homebrew remains
responsible for existing Homebrew tools and casks.

## What lives where

- `flake.nix`: inputs and the `Gigabook` machine configuration.
- `hosts/gigabook.nix`: architecture, user, and imported modules.
- `modules/homebrew.nix`: installed tools, taps, and casks.
- `modules/macos.nix`: observed Dock and Finder settings.
- `home/brian.nix`: user files, AWS CLI, and Bun.
- `dotfiles/`: Zsh startup, prompt, aliases, and Git signing configuration.
- [Inventory and exclusions](docs/inventory.md): captured software and what needs separate setup.

The initial draft covers shell/tools plus selected Mac settings and existing
Homebrew casks. Additional manually installed GUI apps are inventoried but
not automatically adopted. To omit the explicit macOS preferences, remove
`../modules/macos.nix` from the host imports. A strictly user-only setup
would instead use standalone Home Manager, without nix-darwin activation.

## Validate without activation

The prepared GitHub Actions workflow resolves the inputs and evaluates the Darwin configuration
on a disposable Linux runner. It has not run yet and does not install or build
the Mac system. Download its `flake-lock` artifact and commit `flake.lock`
before activation. After that, the committed lock file pins the inputs.
Once Nix is installed on a development machine, the equivalent commands are:

```sh
cd ~/nix-config
nix flake lock
git add flake.lock
nix flake check --all-systems --no-build --no-write-lock-file
nix eval --raw .#darwinConfigurations.Gigabook.system.drvPath
```

An evaluation check does not prove that every package builds on macOS or
that activation succeeds. Before activating, build on an Apple Silicon Mac:

```sh
nix build .#darwinConfigurations.Gigabook.system
```

## Install and activate later — manual steps

These commands have **not** been run on this Mac.

1. Review the configuration and inventory. Back up the machine and relevant
   dotfiles. Home Manager backs up existing managed files with `.before-nix`;
   an existing backup with that name must be resolved before activation.
2. Install Nix using the [nix-darwin prerequisite instructions](https://github.com/nix-darwin/nix-darwin#prerequisites).
   This configuration lets nix-darwin manage upstream Nix. If choosing an
   installer that manages its own Nix daemon, follow its integration guidance
   before activation (it may require `nix.enable = false`).
3. Homebrew must exist at `/opt/homebrew`; this repo manages packages, not
   the Homebrew installation itself. Restore credentials and signing keys
   separately. Review nix-darwin's handling of existing `/etc` shell files.
4. Run the evaluation and Mac build above. Inspect the generated system and
   [nix-darwin options](https://nix-darwin.github.io/nix-darwin/manual/).
5. Only when ready, activate the already-built system:

   ```sh
   sudo ./result/sw/bin/darwin-rebuild switch --flake ~/nix-config#Gigabook
   ```

Open a new terminal after activation. Future changes use:

```sh
sudo darwin-rebuild switch --flake ~/nix-config#Gigabook
```

Homebrew automatic update, package upgrades, and cleanup are disabled during
activation. Missing declared packages may still be installed. Nix rollbacks
do not undo Homebrew changes, macOS preferences, or user/application data.

## Updates and other machines

Run `nix flake update`, review the lock diff, validate, and commit to update
Nix inputs. Do not bump `system.stateVersion` or `home.stateVersion` just to
update packages; these track compatibility behavior.

For another Mac, add a host module and another `darwinConfigurations` entry.
Share modules where settings match and use a separate home module if its
username or home path differs. Linux requires a separate Home Manager or
NixOS output; this initial configuration targets macOS only.
