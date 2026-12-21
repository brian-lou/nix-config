# Machine secrets

[Gigabook and MacMini](../hosts/default.nix) start with empty secret lists.
No keys are generated. Burner has no SOPS integration. A checkout still contains
the configuration source, including the work email, and any future encrypted files.
A profile does not remove existing logins or isolate an already signed-in account.

## Before the first secret

Use interactive sign-in for personal accounts. Give an unattended job a dedicated,
limited credential. Keep company secrets in approved storage.

- Store a separate age recovery identity in 1Password. Keep its private key off
  the Mini and Burner. Keep a way to recover 1Password independently.
- For each Mac that needs secrets, provision its own age identity locally at
  `/var/db/sops-nix/age.key` with root ownership and mode `0600`. Never reuse
  Git signing keys. Verify the public recipients on a trusted device.
- Keep the burner and Mini from pushing to the configuration repo. Review changes
  before running a privileged rebuild on any Mac.

## Enroll a credential later

For MacMini, set `RECOVERY_PUBLIC` and `MINI_PUBLIC` to the two public age
recipients. On a trusted machine with SOPS, create the encrypted file.

```sh
mkdir -p secrets
sops edit --age "${RECOVERY_PUBLIC:?},${MINI_PUBLIC:?}" secrets/MacMini.enc.yaml
sops filestatus secrets/MacMini.enc.yaml
```

Use a top-level YAML string for each selected credential. Verify the encrypted
file and its recipients before staging it. Add the matching names to
`MacMini.secrets` in [hosts/default.nix](../hosts/default.nix). Git must track
the encrypted file for the flake to see it. Gigabook uses its own file and recipients.

The machine key can decrypt **every value in its file**. The list controls
which values [sops-nix](../modules/secrets.nix) installs at `/run/secrets/<name>`
with mode `0400` for `brian`. Any process running as that user can read them.
Use a separate service account for jobs requiring isolation. Read secret files
at runtime. Keep plaintext out of Nix expressions, shell startup files and Git.

If a device is lost, revoke its access, rotate exposed credentials with their
providers and re-encrypt for the remaining recipients. Old ciphertext remains
in Git history.
