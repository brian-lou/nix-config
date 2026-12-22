{ config, ... }:
let
  userDir = "Library/Application Support/Code/User";
  dotfiles = "${config.home.homeDirectory}/nix-config/dotfiles/vscode";
in
{
  # Keep both files writable from VS Code.
  home.file = {
    "${userDir}/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/settings.json";
    "${userDir}/keybindings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/keybindings.json";
  };
}
