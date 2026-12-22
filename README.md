# Brian’s Macs

One nix-darwin and Home Manager configuration for Apple Silicon Macs with
the local account `brian`. Choose a [profile](hosts/default.nix) explicitly.
The names select a configuration and leave macOS hostnames alone.

| Profile | Apps | Git identity | SOPS |
| --- | --- | --- | --- |
| Gigabook | Desktop and CLI | Work identity and SSH signing | Ready, empty |
| Burner | Desktop and CLI | Set per repository | Disabled |
| MacMini | CLI | Work identity and SSH signing | Ready, empty |

All profiles include [developer tools](home/features/development.nix),
[Zsh and aliases](home/features/zsh.nix), [Git](home/features/git.nix) and
[Homebrew](modules/homebrew.nix). Desktop profiles add Chrome, Slack, VS Code,
T3 Code Beta, Maccy and [Mac preferences](modules/macos.nix).
Only Gigabook includes the AWS SSO helper. It keeps its [existing mise
installation](docs/inventory.md). The other Macs get mise through Nix for
project-specific tool versions.

## One-command setup

On Gigabook, package the committed configuration from the private repo.

```sh
cd ~/nix-config
./scripts/package-installer > ~/Downloads/setup-mac.sh
```

Transfer that file directly to Downloads on the new Apple Silicon Mac.
Sign in as the local administrator `brian`, back up any existing settings,
and run **one** of these commands in Terminal.

```sh
bash ~/Downloads/setup-mac.sh Burner
bash ~/Downloads/setup-mac.sh MacMini
```

The installer copies the snapshot to `~/nix-config`, installs missing
Homebrew, Command Line Tools and upstream Nix, then builds, activates and
verifies the selected profile. Follow the password and macOS prompts.
If interrupted, rerun the same command. A different existing configuration
is left untouched. From a trusted checkout at `~/nix-config`, run
`~/nix-config/scripts/setup MacMini` or substitute the appropriate profile.

The snapshot has no Git remote. It includes the work email and all committed
files, so keep it private. Tailscale enrollment, signing keys and
[machine secrets](docs/secrets.md) are separate.

## Manual setup

Use a reviewed checkout at `~/nix-config`, [upstream Nix](https://github.com/nix-darwin/nix-darwin#prerequisites)
and Homebrew at `/opt/homebrew`. On a new machine, use read-only access to this
repo or transfer a reviewed snapshot. Keep credentials and browser profiles separate.
The Mini profile does not start an agent, enable remote login or change sleep settings.

For [commit signing](home/features/git.nix), Gigabook uses `~/.ssh/id_ed25519.pub`
and MacMini uses its own `~/.ssh/id_ed25519_macmini.pub`. Provision the Mini’s key
on that machine. Make the matching key available through an SSH agent to the
process that commits, including any unattended job. Register the public key
as a GitHub signing key and add it to `~/.ssh/allowed_signers` for local
verification. Signing does not grant push access.

Set `target` to the appropriate profile in a fresh terminal.

```sh
cd ~/nix-config
target=Burner  # Gigabook, Burner or MacMini
./scripts/doctor "$target"
nix --extra-experimental-features 'nix-command flakes' build --no-update-lock-file ".#darwinConfigurations.$target.system"
```

Review `result/activate` and back up the Mac. Home Manager backs up existing
`.zshrc`, `.zprofile`, `.zshenv` and `.gitconfig` as `*.before-nix`.
Homebrew Bundle can adopt existing apps and install missing ones.
Automatic upgrades and cleanup are disabled. The desktop profiles may restart the Dock.

## Activate

Use the build above for review. Avoid `darwin-rebuild check` with this
revision. Its activation script clears the check flag and can apply changes.
When ready, switch to the chosen profile.

```sh
sudo ./result/sw/bin/darwin-rebuild switch --no-update-lock-file --flake ".#$target"
```

Open a fresh terminal. The `rebuild` alias always uses the activated profile.
Run `~/nix-config/scripts/doctor MacMini` with your profile to verify the setup.
See [machine secrets](docs/secrets.md) before enabling credentials.

## Tailscale

Choose the same tailnet at sign-in on each Mac. No Nix rebuild is needed.
Get approval before connecting either new Mac to a shared tailnet.
Ask the tailnet admin to allow the burner to initiate connections only to
Gigabook and MacMini on approved service ports. Allow replies, but block new
connections to the burner from every peer. Have the admin test both directions
and verify that other destinations are denied. [Grants are additive](https://tailscale.com/docs/features/access-control/grants/grants-explained),
so broader rules covering the burner or its user must be narrowed first.
Keep it disconnected if the admin cannot isolate it.

- **Gigabook** keeps its existing standalone Tailscale app and sign-in.
- **Burner** uses the standalone app. Open it, approve the macOS extension and
  run `tailnet-check --policy-only` before signing in. If it passes and access
  is approved, use the sign-in method the admin designated for the burner.
- **MacMini** runs `tailscaled` at boot. After approval, run `sudo tailscale up`
  once and follow the sign-in link. Avoid running the GUI client alongside it.

Run `tailnet-check` on each Mac and compare the reported tailnet names.
On the burner it also checks the [local policies](modules/tailscale.nix)
that block incoming connections and ignore advertised subnet routes.
These preferences can be changed locally. The check cannot verify the admin’s
access rules. This setup leaves LAN traffic and macOS Remote Login unchanged.

## Maintenance

Use `nix flake update` for Nix inputs and review the lock diff. Keep state
versions unchanged. Update the [AWS CLI](packages/awscli2.nix) version and
SHA-256 together after checking Amazon’s signature with `pkgutil --check-signature`.

With flakes enabled, verify all profiles without activating them.

```sh
nix flake check --all-systems --no-build --no-update-lock-file
nix eval --json --no-update-lock-file .#darwinConfigurations --apply 'builtins.mapAttrs (_: host: host.system.drvPath)'
```
