{ config, lib, target, ... }:
let
  home = config.home.homeDirectory;
  profileBin = "${config.home.profileDirectory}/bin";
  brewEnv = ''
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
    typeset -U path
    path=("${profileBin}" "$HOME/.local/bin" $path)
  '';
in
{
  programs.zsh = {
    enable = true;
    dotDir = home;
    # nix-darwin runs compinit in /etc/zshrc.
    enableCompletion = false;
    history = {
      size = 100000;
      save = 200000;
      path = "${home}/.zsh_history";
      ignoreSpace = false;
    };

    shellAliases = {
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      "....." = "cd ../../../..";
      dl = "cd ~/Downloads";
      dt = "cd ~/Desktop";
      dc = "cd ~/Documents";
      p = "cd ~/Documents/projects";
      home = "cd ~";
      force-pull = "git fetch origin && git reset --hard origin/$(git branch --show-current)";
      rebuild = "sudo darwin-rebuild switch --no-update-lock-file --flake ~/nix-config#${target}";
    };

    sessionVariables = {
      NVM_DIR = "${home}/.nvm";
      PNPM_HOME = "${home}/Library/pnpm";
      PYENV_ROOT = "${home}/.pyenv";
      BUN_INSTALL = "${home}/.bun";
      CLICOLOR = "1";
      LSCOLORS = "ExFxBxDxCxegedabagacad";
    };

    envExtra = ''
      [[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
    '';
    profileExtra = brewEnv;
    initContent = ''
      ulimit -n 65536
      if [[ ! -o login ]]; then
        ${brewEnv}
      fi

      if [[ -s /opt/homebrew/opt/nvm/nvm.sh ]]; then
        source /opt/homebrew/opt/nvm/nvm.sh --no-use
        # Keep global CLIs such as pi behind the Nix toolchain.
        if legacy_node=$(nvm which default 2>/dev/null); then
          path+=("''${legacy_node:h}")
        fi
        unset legacy_node
      fi

      [[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
      eval "$(pyenv init - zsh)"
      path=("${profileBin}" "$HOME/.local/bin" /opt/homebrew/opt/libpq/bin "$BUN_INSTALL/bin" "$PNPM_HOME" $path)

      if [[ -s "$HOME/.daytona.completion_script.zsh" ]]; then
        source "$HOME/.daytona.completion_script.zsh"
      fi

      ${builtins.readFile ../../dotfiles/zsh_prompt}
      ${lib.optionalString (target == "Gigabook") (builtins.readFile ../../dotfiles/aws-login.zsh)}
    '';
  };
}
