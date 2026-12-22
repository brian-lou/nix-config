# Gigabook inventory

Checked December 14, 2026 on macOS 15.7.4, Apple Silicon, login `brian`.
The starting machine has Homebrew in `/opt/homebrew` and no host Nix installation.

| Tool | Before | Nix default after switching |
| --- | --- | --- |
| Node | 24.13.0 via NVM | 24.22.3 |
| pnpm | 10.23.0 via NVM | 10.34.7 |
| Git | 2.39.5 via Apple | 2.56.1 |
| GitHub CLI | 2.99.0 via Homebrew | 2.107.0 |
| uv | 0.13.8 via Homebrew | 0.13.10 |
| AWS CLI | 2.40.0 in `~/.local/bin` | 2.44.0 |
| Bun | 1.3.5 in `~/.bun/bin` | 1.4.5 |

The original AWS CLI remains available at
`~/.local/bin/aws`. Python 3.13.3 stays with pyenv and mise 2026.8.12
stays in `~/.local/bin`.

The gt-cloud checkout pins Node 24.22.1 and pnpm 10.20.0. Both are already
installed under mise. Use `mise exec -- node -v` and `mise exec -- pnpm -v`
inside that checkout to verify project versions.

Docker Desktop is the active Docker context. Colima and the Homebrew Docker
CLI are also installed. The Dock uses 42-point icons and Finder uses column view.

## State to preserve separately

- SSH keys and allowed signers, 1Password, cloud credentials and app sessions
- Local databases, Docker and Colima volumes, repositories and shell history
- Installed runtimes, global packages and locally generated completions
- VS Code snippets, additional profiles and extensions outside the shared list
- App settings, extensions and profiles for Slack, Chrome and T3 Code
- Manually installed apps and their licenses, including Cursor, Docker Desktop
  and Adobe apps

Git signs commits with SSH. The Git config references
`~/.ssh/id_ed25519.pub` and `~/.ssh/allowed_signers`. Keep the matching
private key or signing agent available. Key material stays outside the flake.
