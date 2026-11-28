{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    playerctl
  ];
}
