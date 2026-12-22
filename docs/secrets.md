# Credentials stay on each Mac

This repository is public. Keep private keys, credentials, login sessions and
encrypted secret files outside the checkout. Nix installs age and SOPS.
It does not provision credentials, sign into 1Password or enroll the Mac in
a tailnet. Removing a credential from a configuration does not revoke it.

## Git

A fresh setup has no default author or signing key. In a project, use
`git config --local user.name` and `git config --local user.email` with
your chosen values. To set defaults across projects on this Mac instead,
create `~/.config/git/local`, which the managed Git config includes.

```sh
mkdir -p ~/.config/git
git config --file ~/.config/git/local user.name "Your Name"
git config --file ~/.config/git/local user.email "you@example.com"
```

Use a separate signing key on each trusted Mac. If you already have one,
point Git at its public key and keep the matching key available to your SSH
agent. For a new key, choose an unused filename and run the following on
that Mac.

```sh
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/git_signing
ssh-add ~/.ssh/git_signing
git config --file ~/.config/git/local user.signingkey "$HOME/.ssh/git_signing.pub"
git config --file ~/.config/git/local commit.gpgsign true
```

Register only the public key as a signing key with GitHub. Local verification
uses `~/.ssh/allowed_signers`. Signing and push access are independent.
An unattended job needs its own approved credentials and access to the
signing agent if it signs commits.

## Optional machine secrets

The SOPS module expects a locally provisioned, root-owned age identity at
`/var/db/sops-nix/age.key` with mode `0600`. No keys or secret entries are
configured by default. Leave it empty on untrusted machines.

Keep a separate recovery identity in 1Password on trusted devices only.
For each machine that needs credentials, encrypt a separate file for its
public age recipient and the recovery recipient. Store it privately and
read secrets at runtime. A recipient can decrypt every value in its file.
Use a dedicated service account for jobs that require isolation.
