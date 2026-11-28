{ config, lib, pkgs, ... }:
{
  imports = [
    ./nodejs
    ./c
  ];

  environment.systemPackages = with pkgs; [
    git
    neovim
    gh
    opencode
  ];
}
