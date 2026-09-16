{ pkgs, ... }:
{
  home.username = "brian";
  home.homeDirectory = "/Users/brian";
  home.stateVersion = "26.05";

  home.packages = [
    pkgs.awscli2
    pkgs.bun
  ];

  home.file = {
    ".zshrc".source = ../dotfiles/zshrc;
    ".zprofile".source = ../dotfiles/zprofile;
    ".zshenv".source = ../dotfiles/zshenv;
    ".zsh_prompt".source = ../dotfiles/zsh_prompt;
    ".aliases".source = ../dotfiles/aliases;
    ".gitconfig".source = ../dotfiles/gitconfig;
  };
}
