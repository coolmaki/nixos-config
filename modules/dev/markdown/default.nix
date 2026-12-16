{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    glow # reader
  ];
}
