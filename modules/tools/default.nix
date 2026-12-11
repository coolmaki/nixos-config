{ config, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    unzip
    fastfetch
    ripgrep
    fd
    ffmpeg
    btop
  ];
}
