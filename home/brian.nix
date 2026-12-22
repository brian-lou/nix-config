{
  imports = [
    ./features/development.nix
    ./features/zsh.nix
    ./features/git.nix
    ./features/vscode.nix
  ];

  home.stateVersion = "26.05";
}
