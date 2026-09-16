# Source machine inventory

Captured 2026-09-16 from Gigabook: macOS 15.7.4, Apple Silicon,
user `brian`. This is a configuration baseline, not a disk backup.

## Package sources

`modules/homebrew.nix` lists explicitly requested Homebrew formulae and
installed casks. Dependency-only formulae are resolved by Homebrew.
Daytona and Stripe were recovered from their installed tap receipts.
An empty old Codex formula directory was omitted; the installed Codex cask
is included. AWS CLI and Bun are declared through Nix in `home/brian.nix`.
Homebrew versions are not pinned by `flake.lock`.

## Language toolchains

Observed versions: Node 24.13.0, pnpm 10.20.0, Bun 1.3.5, pyenv Python
3.13.3, and Rust's `stable-aarch64-apple-darwin` toolchain. Nix supplies its
pinned AWS CLI and Bun versions; these may differ from the current machine.
NVM and pyenv remain Homebrew-managed. Their installed runtimes, pnpm,
Rust/rustup, global packages, and generated completion files are not copied.
On a new Mac, install the required runtimes separately, for example:

```sh
nvm install 24.13.0
nvm alias default 24.13.0
npm install -g pnpm@10.20.0
pyenv install 3.13.3
pyenv global 3.13.3
```

Existing `~/.bun/bin` precedes Nix in the captured shell setup. Remove that
legacy Bun installation/path manually when you want to use the Nix copy.
The same consideration applies to the existing AWS installer in `/usr/local`.

## Applications observed in /Applications

Only apps already tracked by Homebrew casks are declared automatically.
The following inventory includes manually installed, licensed, built-in,
and managed applications; it does not turn them into managed casks:

- 1Password.app
- Beekeeper Studio.app
- ChatGPT.app
- Claude.app
- Comp AI Device Agent.app
- Conductor.app
- Cursor.app
- DBeaver.app
- Discord.app
- Docker.app
- GarageBand.app
- Google Chrome.app
- Grok Bot.app
- Keynote.app
- Maccy.app
- Numbers.app
- Obsidian.app
- Pages.app
- Postico 2.app
- Postman.app
- ProtonVPN.app
- Rectangle.app
- Safari.app
- Screen Studio.app
- Slack.app
- Spotify.app
- T3 Code (Alpha).app
- Tailscale.app
- Tusk.app
- iMovie.app
- pgAdmin 4.app
- zoom.us.app

## Deliberate exclusions

SSH private/public key contents, allowed-signers contents, AWS profiles,
cloud credentials, GitHub authentication, application sessions, browser
profiles, local databases, Docker/Colima volumes, and work repositories
are not copied. Git configuration retains paths to the existing signing
key and allowed-signers file, which must exist for signing on a new Mac.

Only explicitly stored Dock size and Finder view preferences were captured.
Unspecified macOS settings follow nix-darwin/macOS defaults and should be
reviewed before activation. Nix does not reproduce all macOS state.
