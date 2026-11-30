{ config, lib, pkgs, ... }:
{
  imports = [
    ./window-manager
    ./shell
    ./wallpaper
    ./browser
    ./terminal
    ./files
    ./theme
    ./editor
    ./apps
    ./audio
    ./cursor
    ./fonts
    ./bluetooth
    ./clipboard
    ./controls
  ];

  hardware.graphics.enable = true;
  security.polkit.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.upower.enable = true;
}
