# Git recovery on trusted Macs

Plain `./scripts/setup` installs the tools and leaves 1Password alone.
Use that on the burner. Keep the personal vault off that Mac.

## Restore once on a trusted Mac

Sign into your personal 1Password account. In **Settings → Developer**, enable
[Integrate with 1Password CLI](https://developer.1password.com/docs/cli/app-integration/).
After setup, open a new terminal and run

```sh
cd ~/nix-config && ./scripts/git-secrets restore
```

If 1Password is already configured before setup, use
`./scripts/setup --restore-git` instead. Approve the 1Password prompt locally.
Gigabook already has the original key and needs no restore.

If the CLI offers to add an account manually, decline. Check that the
personal account is signed in to the desktop app and CLI integration is
enabled. Run `op account list` locally in Terminal as `brian` without
`sudo`. Once `my.1password.com` appears, retry just the restore command.

The [script](../scripts/git-secrets) passes the **Master decryption key**
document from the **Personal** vault on `my.1password.com` directly to SOPS.
It restores the Git author and enables SSH commit signing in
`~/.config/git/local`. It installs
`~/.ssh/git_signing` with mode 0600, its public key and `~/.ssh/allowed_signers`.
If a matching Git config was migrated from an older setup, the key goes
to its existing path under `~/.ssh` instead. The script refuses to overwrite
different files. Review conflicts before retrying.

Home Manager configures SSH for GitHub with
[GitHub's published Ed25519 host key](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints).
On each activation it links `~/.ssh/github_identity` to the private key
named by `user.signingkey` in `~/.config/git/local`, stripping a trailing
`.pub`. Before the first restore the link points to `~/.ssh/git_signing`
so restoring that key works immediately. If you change the key path by
hand, run `rebuild` to refresh the link. GitHub must have the public key
registered for authentication.

The restored private key has no passphrase. Anyone who can read it can sign
as you and use any SSH access granted to that key. GitHub CLI, AWS,
Tailscale and app sessions require separate sign-in.

## Update the bundle

On the trusted source Mac, run

```sh
./scripts/git-secrets save
./scripts/git-secrets check
git add secrets/git.enc.json
```

Review and commit only the encrypted bundle. The save command encrypts the
global Git name, email and local SSH signing key, then tests decryption before
replacing the bundle. The check command inspects the ciphertext without
accessing 1Password.

SOPS encrypts each value with AES-256-GCM. The data key has one
[hybrid ML-KEM-768 + X25519 recipient](https://github.com/FiloSottile/age/blob/main/doc/age-keygen.1.ronn).
The Git signature algorithm remains Ed25519. Anyone with the master
decryption key can decrypt the public bundle. Keep the document out of the
checkout and the Nix store.

If the master decryption key or a trusted Mac is compromised, revoke the
shared SSH key everywhere it is authorized and replace it. The old master
decryption key can still decrypt previous bundles in Git history.
