{ config, lib, pkgs, ... }:
{
  imports = [
    ./c
    ./dotnet
    ./nodejs
    ./editor
    ./zig
  ];

  environment.systemPackages = with pkgs; [
    git
    gh
    opencode
    lldb
  ];
}
