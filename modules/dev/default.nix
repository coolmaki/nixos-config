{ config, lib, pkgs, ... }:
{
  imports = [
    ./c
    ./dotnet
    ./nodejs
    ./zig
  ];

  environment.systemPackages = with pkgs; [
    git
    neovim
    gh
    opencode
  ];
}
