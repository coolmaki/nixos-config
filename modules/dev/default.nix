{ config, lib, pkgs, ... }:
{
  imports = [
    ./c
    ./dotnet
    ./editor
    ./markdown
    ./nodejs
    ./zig
  ];

  environment.systemPackages = with pkgs; [
    git
    gh
    opencode
    lldb
  ];
}
