{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    git
    neovim
    fastfetch
    ripgrep
    fd
    gcc
    nodejs
    gh
    vscode
  ];
}